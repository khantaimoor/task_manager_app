import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../bloc/task_bloc.dart';
import '../../domain/entities/task.dart';
import 'create_task_page.dart';

class EnhancedTaskDetailPage extends StatefulWidget {
  final Task task;

  const EnhancedTaskDetailPage({
    super.key,
    required this.task,
  });

  @override
  State<EnhancedTaskDetailPage> createState() => _EnhancedTaskDetailPageState();
}

class _EnhancedTaskDetailPageState extends State<EnhancedTaskDetailPage>
    with TickerProviderStateMixin {
  late AnimationController _progressAnimationController;
  late AnimationController _fabAnimationController;
  late Animation<double> _progressAnimation;
  late Animation<double> _fabAnimation;
  late Task _currentTask;
  double _currentProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _currentTask = widget.task;
    _currentProgress = _currentTask.isCompleted ? 1.0 : 0.48; // Demo progress

    _progressAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: _currentProgress,
    ).animate(CurvedAnimation(
      parent: _progressAnimationController,
      curve: Curves.easeInOut,
    ));

    _fabAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fabAnimationController,
      curve: Curves.easeInOut,
    ));

    // Start animations
    Future.delayed(const Duration(milliseconds: 300), () {
      _progressAnimationController.forward();
      _fabAnimationController.forward();
    });
  }

  @override
  void dispose() {
    _progressAnimationController.dispose();
    _fabAnimationController.dispose();
    super.dispose();
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return const Color(0xFFFF6B6B);
      case 'medium':
        return const Color(0xFFFFA500);
      case 'low':
        return AppTheme.primaryColor;
      default:
        return AppTheme.primaryColor;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'work':
        return Icons.work_outline;
      case 'personal':
        return Icons.person_outline;
      case 'study':
        return Icons.school_outlined;
      case 'health':
        return Icons.health_and_safety_outlined;
      case 'shopping':
        return Icons.shopping_bag_outlined;
      case 'meeting':
        return Icons.meeting_room_outlined;
      case 'exercise':
        return Icons.fitness_center_outlined;
      case 'math':
        return Icons.calculate_outlined;
      case 'english':
        return Icons.book_outlined;
      case 'history':
        return Icons.history_edu_outlined;
      default:
        return Icons.task_outlined;
    }
  }

  String _getTimeRemaining() {
    final now = DateTime.now();
    final taskDateTime = DateTime(
      _currentTask.date.year,
      _currentTask.date.month,
      _currentTask.date.day,
      int.parse(_currentTask.endTime.split(':')[0]),
      int.parse(_currentTask.endTime.split(' ')[0].split(':')[1]),
    );
    
    if (taskDateTime.isBefore(now)) {
      return 'Overdue';
    }
    
    final difference = taskDateTime.difference(now);
    if (difference.inDays > 0) {
      return '${difference.inDays}d ${difference.inHours % 24}h';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ${difference.inMinutes % 60}m';
    } else {
      return '${difference.inMinutes}m';
    }
  }

  @override
  Widget build(BuildContext context) {
    final priorityColor = _getPriorityColor(_currentTask.priority);
    final categoryIcon = _getCategoryIcon(_currentTask.category);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: OrientationBuilder(
        builder: (context, orientation) {
          return SafeArea(
            child: CustomScrollView(
              slivers: [
                _buildSliverAppBar(priorityColor),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: ResponsiveUtils.getResponsivePadding(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTaskHeader(priorityColor, categoryIcon),
                        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 24)),
                        _buildProgressSection(priorityColor),
                        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 24)),
                        _buildTimeSection(),
                        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 24)),
                        _buildDescriptionSection(),
                        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 24)),
                        _buildDetailsSection(priorityColor),
                        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 100)), // Space for FAB
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: _buildFloatingActionButtons(),
    );
  }

  Widget _buildSliverAppBar(Color priorityColor) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: Colors.white,
      foregroundColor: AppTheme.primaryTextColor,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        _currentTask.title,
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.more_vert),
          onPressed: () => _showOptionsBottomSheet(),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                priorityColor.withValues(alpha: 0.1),
                Colors.white,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTaskHeader(Color priorityColor, IconData categoryIcon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: priorityColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  categoryIcon,
                  color: priorityColor,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _currentTask.title,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryTextColor,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: priorityColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _currentTask.category,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: priorityColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _getPriorityColor(_currentTask.priority).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${_currentTask.priority} Priority',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _getPriorityColor(_currentTask.priority),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.backgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.access_time,
                  color: AppTheme.secondaryTextColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  '${_currentTask.startTime} - ${_currentTask.endTime}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryTextColor,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _currentTask.isCompleted
                        ? AppTheme.primaryColor.withValues(alpha: 0.1)
                        : Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _currentTask.isCompleted ? 'Completed' : _getTimeRemaining(),
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _currentTask.isCompleted
                          ? AppTheme.primaryColor
                          : Colors.orange,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection(Color priorityColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progress',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryTextColor,
                ),
              ),
              Text(
                '${(_currentProgress * 100).toInt()}%',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: priorityColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Center(
            child: SizedBox(
              width: 150,
              height: 150,
              child: AnimatedBuilder(
                animation: _progressAnimation,
                builder: (context, child) {
                  return CustomPaint(
                    painter: CircularProgressPainter(
                      progress: _progressAnimation.value,
                      progressColor: priorityColor,
                      backgroundColor: AppTheme.backgroundColor,
                      strokeWidth: 12,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${(_progressAnimation.value * 100).toInt()}%',
                            style: GoogleFonts.poppins(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primaryTextColor,
                            ),
                          ),
                          Text(
                            'Complete',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppTheme.secondaryTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.backgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Adjust Progress',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.primaryTextColor,
                    ),
                  ),
                ),
                SizedBox(
                  width: 120,
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: priorityColor,
                      inactiveTrackColor: priorityColor.withValues(alpha: 0.3),
                      thumbColor: priorityColor,
                      overlayColor: priorityColor.withValues(alpha: 0.2),
                      trackHeight: 6,
                    ),
                    child: Slider(
                      value: _currentProgress,
                      onChanged: (value) {
                        setState(() {
                          _currentProgress = value;
                        });
                        _progressAnimationController.animateTo(value);
                        HapticFeedback.lightImpact();
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Time Tracking',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.primaryTextColor,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildTimeCard(
                  'Start Time',
                  _currentTask.startTime,
                  Icons.play_circle_outline,
                  AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTimeCard(
                  'End Time',
                  _currentTask.endTime,
                  Icons.stop_circle_outlined,
                  Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildTimeCard(
            'Duration',
            _calculateDuration(),
            Icons.timer_outlined,
            AppTheme.secondaryTextColor,
            isFullWidth: true,
          ),
        ],
      ),
    );
  }

  Widget _buildTimeCard(
    String label,
    String value,
    IconData icon,
    Color color, {
    bool isFullWidth = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: isFullWidth
          ? Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppTheme.secondaryTextColor,
                      ),
                    ),
                    Text(
                      value,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryTextColor,
                      ),
                    ),
                  ],
                ),
              ],
            )
          : Column(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppTheme.secondaryTextColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryTextColor,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildDescriptionSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Description',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.primaryTextColor,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _currentTask.description.isNotEmpty
                ? _currentTask.description
                : 'No description provided for this task.',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: _currentTask.description.isNotEmpty
                  ? AppTheme.primaryTextColor
                  : AppTheme.secondaryTextColor,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsSection(Color priorityColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Task Details',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.primaryTextColor,
            ),
          ),
          const SizedBox(height: 16),
          _buildDetailRow('Date', _formatDate(_currentTask.date), Icons.calendar_today),
          const SizedBox(height: 12),
          _buildDetailRow('Category', _currentTask.category, Icons.category),
          const SizedBox(height: 12),
          _buildDetailRow('Priority', '${_currentTask.priority} Priority', Icons.flag),
          const SizedBox(height: 12),
          _buildDetailRow(
            'Status',
            _currentTask.isCompleted ? 'Completed' : 'In Progress',
            _currentTask.isCompleted ? Icons.check_circle : Icons.schedule,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: AppTheme.primaryColor,
            size: 20,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppTheme.secondaryTextColor,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryTextColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFloatingActionButtons() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        ScaleTransition(
          scale: _fabAnimation,
          child: FloatingActionButton(
            heroTag: "edit",
            onPressed: _editTask,
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
            child: const Icon(Icons.edit),
          ),
        ),
        const SizedBox(height: 16),
        ScaleTransition(
          scale: _fabAnimation,
          child: FloatingActionButton.extended(
            heroTag: "toggle",
            onPressed: _toggleTaskCompletion,
            backgroundColor: _currentTask.isCompleted
                ? Colors.orange
                : AppTheme.primaryColor,
            foregroundColor: Colors.white,
            icon: Icon(
              _currentTask.isCompleted ? Icons.refresh : Icons.check,
            ),
            label: Text(
              _currentTask.isCompleted ? 'Mark Incomplete' : 'Mark Complete',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  // Helper methods
  String _formatDate(DateTime date) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _calculateDuration() {
    try {
      // Parse start and end times
      final startParts = _currentTask.startTime.split(' ');
      final endParts = _currentTask.endTime.split(' ');
      
      if (startParts.length != 2 || endParts.length != 2) {
        return '1 hour 30 minutes'; // Default fallback
      }
      
      final startTime = startParts[0].split(':');
      final endTime = endParts[0].split(':');
      
      if (startTime.length != 2 || endTime.length != 2) {
        return '1 hour 30 minutes'; // Default fallback
      }
      
      int startHour = int.parse(startTime[0]);
      int startMinute = int.parse(startTime[1]);
      int endHour = int.parse(endTime[0]);
      int endMinute = int.parse(endTime[1]);
      
      // Convert to 24-hour format if needed
      if (startParts[1].toUpperCase() == 'PM' && startHour != 12) {
        startHour += 12;
      } else if (startParts[1].toUpperCase() == 'AM' && startHour == 12) {
        startHour = 0;
      }
      
      if (endParts[1].toUpperCase() == 'PM' && endHour != 12) {
        endHour += 12;
      } else if (endParts[1].toUpperCase() == 'AM' && endHour == 12) {
        endHour = 0;
      }
      
      // Calculate duration
      int totalStartMinutes = startHour * 60 + startMinute;
      int totalEndMinutes = endHour * 60 + endMinute;
      
      if (totalEndMinutes < totalStartMinutes) {
        totalEndMinutes += 24 * 60; // Add 24 hours if end time is next day
      }
      
      int durationMinutes = totalEndMinutes - totalStartMinutes;
      int hours = durationMinutes ~/ 60;
      int minutes = durationMinutes % 60;
      
      if (hours > 0 && minutes > 0) {
        return '$hours hour${hours > 1 ? 's' : ''} $minutes minute${minutes > 1 ? 's' : ''}';
      } else if (hours > 0) {
        return '$hours hour${hours > 1 ? 's' : ''}';
      } else {
        return '$minutes minute${minutes > 1 ? 's' : ''}';
      }
    } catch (e) {
      return '1 hour 30 minutes'; // Default fallback
    }
  }

  // Action methods
  void _editTask() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreateTaskPage(
          selectedDate: _currentTask.date,
          existingTask: _currentTask,
        ),
      ),
    ).then((result) {
      if (result != null) {
        setState(() {
          _currentTask = result;
        });
      }
    });
  }

  void _toggleTaskCompletion() {
    HapticFeedback.mediumImpact();
    context.read<TaskBloc>().add(ToggleTaskCompletion(_currentTask.id));
    
    setState(() {
      _currentTask = _currentTask.copyWith(isCompleted: !_currentTask.isCompleted);
      _currentProgress = _currentTask.isCompleted ? 1.0 : 0.48;
    });
    
    _progressAnimationController.animateTo(_currentProgress);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _currentTask.isCompleted
              ? 'Task marked as completed!'
              : 'Task marked as incomplete',
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: _currentTask.isCompleted
            ? AppTheme.primaryColor
            : Colors.orange,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void _showOptionsBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit, color: AppTheme.primaryColor),
                title: Text(
                  'Edit Task',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _editTask();
                },
              ),
              ListTile(
                leading: Icon(
                  _currentTask.isCompleted ? Icons.refresh : Icons.check,
                  color: AppTheme.primaryColor,
                ),
                title: Text(
                  _currentTask.isCompleted ? 'Mark Incomplete' : 'Mark Complete',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _toggleTaskCompletion();
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: AppTheme.errorColor),
                title: Text(
                  'Delete Task',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showDeleteConfirmation();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Delete Task',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
          content: Text(
            'Are you sure you want to delete "${_currentTask.title}"?',
            style: GoogleFonts.poppins(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(color: AppTheme.secondaryTextColor),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                context.read<TaskBloc>().add(DeleteTask(_currentTask.id));
                Navigator.of(context).pop();
                Navigator.of(context).pop();
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Task deleted successfully',
                      style: GoogleFonts.poppins(),
                    ),
                    backgroundColor: AppTheme.errorColor,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorColor,
                foregroundColor: Colors.white,
              ),
              child: Text(
                'Delete',
                style: GoogleFonts.poppins(),
              ),
            ),
          ],
        );
      },
    );
  }
}

// Custom painter for circular progress indicator
class CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color progressColor;
  final Color backgroundColor;
  final double strokeWidth;

  CircularProgressPainter({
    required this.progress,
    required this.progressColor,
    required this.backgroundColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Background circle
    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = progressColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}