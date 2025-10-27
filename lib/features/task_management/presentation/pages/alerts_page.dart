import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../core/utils/platform_utils.dart';
import '../../domain/entities/task.dart';
import '../cubit/task_cubit.dart';
import '../cubit/task_state.dart';

class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  bool _doNotDisturb = false;
  Timer? _dndTimer;

  @override
  void dispose() {
    _dndTimer?.cancel();
    super.dispose();
  }

  DateTime _parseDateTime(Task task, {bool useEndTime = false}) {
    final baseDate = DateTime(task.date.year, task.date.month, task.date.day);
    final timeStr = useEndTime ? task.endTime : task.startTime;
    final parts = timeStr.split(' ');
    String hhmm = parts[0];
    String meridiem = parts.length > 1 ? parts[1].toUpperCase() : '';
    final hm = hhmm.split(':');
    int hour = int.tryParse(hm[0]) ?? 0;
    int minute = hm.length > 1 ? int.tryParse(hm[1]) ?? 0 : 0;

    if (meridiem == 'PM' && hour != 12) hour += 12;
    if (meridiem == 'AM' && hour == 12) hour = 0;

    return DateTime(baseDate.year, baseDate.month, baseDate.day, hour, minute);
  }

  bool _isDueSoon(Task task) {
    final now = DateTime.now();
    final start = _parseDateTime(task);
    final diff = start.difference(now);
    return !task.isCompleted && diff.inHours >= 0 && diff.inHours <= 24;
  }

  bool _isOverdue(Task task) {
    final now = DateTime.now();
    final end = _parseDateTime(task, useEndTime: true);
    return !task.isCompleted && end.isBefore(now);
  }

  void _toggleCompletion(Task task) {
    PlatformUtils.provideFeedback(HapticFeedbackType.light);
    context.read<TaskCubit>().toggleTaskCompletion(task.id);
  }

  void _snooze(Task task) {
    if (_doNotDisturb) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Do Not Disturb is active', style: GoogleFonts.poppins()),
          backgroundColor: AppTheme.secondaryTextColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Snooze', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                children: [
                  _snoozeChip(ctx, '15m'),
                  _snoozeChip(ctx, '30m'),
                  _snoozeChip(ctx, '1h'),
                  _snoozeChip(ctx, '2h'),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _snoozeChip(BuildContext ctx, String label) {
    return ActionChip(
      label: Text(label, style: GoogleFonts.poppins()),
      onPressed: () {
        Navigator.pop(ctx);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Snoozed for $label', style: GoogleFonts.poppins()),
            backgroundColor: AppTheme.primaryColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      },
    );
  }

  void _toggleDnd(bool value) {
    setState(() => _doNotDisturb = value);
    if (value) {
      _dndTimer?.cancel();
      _dndTimer = Timer(const Duration(hours: 1), () {
        if (mounted) setState(() => _doNotDisturb = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final padding = ResponsiveUtils.getResponsivePadding(context);

    return SafeArea(
      child: BlocBuilder<TaskCubit, TaskState>(
        builder: (context, state) {
          if (state is TasksLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is TasksError) {
            return Center(
              child: Text(state.message, style: GoogleFonts.poppins()),
            );
          }
          final tasks = state is TasksLoaded ? state.tasks : <Task>[];
          final dueSoon = tasks.where(_isDueSoon).toList();
          final overdue = tasks.where(_isOverdue).toList();

          return SingleChildScrollView(
            padding: padding,
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                const SizedBox(height: 12),
                _buildDndTile(context),
                const SizedBox(height: 20),
                _buildSectionTitle(context, 'Due Soon'),
                const SizedBox(height: 8),
                if (dueSoon.isEmpty)
                  _buildEmptyState('No tasks due in the next 24h')
                else
                  ...dueSoon.map((t) => _buildAlertCard(context, t, isOverdue: false)),
                const SizedBox(height: 20),
                _buildSectionTitle(context, 'Overdue'),
                const SizedBox(height: 8),
                if (overdue.isEmpty)
                  _buildEmptyState('No overdue tasks — great job!')
                else
                  ...overdue.map((t) => _buildAlertCard(context, t, isOverdue: true)),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Text(
          'Alerts',
          style: GoogleFonts.poppins(
            fontSize: ResponsiveUtils.getResponsiveFontSize(context, 20),
            fontWeight: FontWeight.w700,
            color: AppTheme.primaryTextColor,
          ),
        ),
        const Spacer(),
        Icon(Icons.notifications_none, color: AppTheme.primaryTextColor),
      ],
    );
  }

  Widget _buildDndTile(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.do_not_disturb_on_outlined, color: Colors.orange),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Do Not Disturb',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryTextColor,
                  ),
                ),
                Text(
                  _doNotDisturb
                      ? 'Alerts muted for 1 hour'
                      : 'Receive alert notifications',
                  style: GoogleFonts.poppins(color: AppTheme.secondaryTextColor),
                ),
              ],
            ),
          ),
          Switch(
            value: _doNotDisturb,
            onChanged: _toggleDnd,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: ResponsiveUtils.getResponsiveFontSize(context, 16),
        fontWeight: FontWeight.w600,
        color: AppTheme.primaryTextColor,
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.08),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline, color: Colors.green),
          const SizedBox(width: 12),
          Expanded(child: Text(message, style: GoogleFonts.poppins())),
        ],
      ),
    );
  }

  Widget _buildAlertCard(BuildContext context, Task task, {required bool isOverdue}) {
    final now = DateTime.now();
    final reference = isOverdue ? _parseDateTime(task, useEndTime: true) : _parseDateTime(task);
    final duration = reference.difference(now);
    final timeLabel = isOverdue
        ? '${duration.abs().inHours}h ${duration.abs().inMinutes % 60}m overdue'
        : 'Due in ${duration.inHours}h ${duration.inMinutes % 60}m';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: (isOverdue ? Colors.red : Colors.orange).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isOverdue ? Icons.error_outline : Icons.access_time,
              color: isOverdue ? Colors.red : Colors.orange,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        task.title,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryTextColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isOverdue ? Colors.red.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        timeLabel,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isOverdue ? Colors.red : Colors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  task.description,
                  style: GoogleFonts.poppins(color: AppTheme.secondaryTextColor),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _toggleCompletion(task),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.check),
                      label: Text('Complete', style: GoogleFonts.poppins()),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () => _snooze(task),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.primaryColor,
                        side: BorderSide(color: AppTheme.primaryColor.withValues(alpha: 0.6)),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.snooze),
                      label: Text('Snooze', style: GoogleFonts.poppins()),
                    ),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}