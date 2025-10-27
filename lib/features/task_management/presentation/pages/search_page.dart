import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../domain/entities/task.dart';
import '../cubit/task_cubit.dart';
import '../cubit/task_state.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _queryController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  Timer? _debounce;
  String _query = '';
  Set<String> _selectedCategories = {};
  bool _onlyIncomplete = false;

  @override
  void dispose() {
    _queryController.dispose();
    _focusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      setState(() => _query = value.trim());
    });
  }

  void _toggleCategory(String category) {
    setState(() {
      if (_selectedCategories.contains(category)) {
        _selectedCategories.remove(category);
      } else {
        _selectedCategories.add(category);
      }
    });
  }

  List<Task> _filterTasks(List<Task> tasks) {
    final lowerQuery = _query.toLowerCase();

    return tasks.where((t) {
      // Status filter
      if (_onlyIncomplete && t.isCompleted) return false;

      // Category filter
      if (_selectedCategories.isNotEmpty && !_selectedCategories.contains(t.category)) {
        return false;
      }

      // Text query filter
      if (lowerQuery.isEmpty) return true;
      final haystack = '${t.title} ${t.description} ${t.category}'.toLowerCase();
      return haystack.contains(lowerQuery);
    }).toList();
  }

  TextSpan _highlightSpan(String text, String query) {
    if (query.isEmpty) {
      return TextSpan(text: text, style: GoogleFonts.poppins(color: AppTheme.primaryTextColor));
    }
    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final spans = <TextSpan>[];

    int start = 0;
    while (true) {
      final index = lowerText.indexOf(lowerQuery, start);
      if (index == -1) {
        spans.add(TextSpan(text: text.substring(start), style: GoogleFonts.poppins(color: AppTheme.primaryTextColor)));
        break;
      }
      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index), style: GoogleFonts.poppins(color: AppTheme.primaryTextColor)));
      }
      spans.add(TextSpan(
        text: text.substring(index, index + lowerQuery.length),
        style: GoogleFonts.poppins(
          color: AppTheme.primaryColor,
          fontWeight: FontWeight.w700,
        ),
      ));
      start = index + lowerQuery.length;
    }

    return TextSpan(children: spans);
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
          final categories = tasks.map((t) => t.category).toSet().toList()..sort();
          final results = _filterTasks(tasks);

          return SingleChildScrollView(
            padding: padding,
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                const SizedBox(height: 12),
                _buildSearchField(context),
                const SizedBox(height: 12),
                _buildFilters(context, categories),
                const SizedBox(height: 20),
                _buildResultsHeader(context, results.length),
                const SizedBox(height: 8),
                if (results.isEmpty)
                  _buildEmptyState('No matching tasks found')
                else
                  ...results.map((t) => _buildResultCard(context, t)),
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
          'Search',
          style: GoogleFonts.poppins(
            fontSize: ResponsiveUtils.getResponsiveFontSize(context, 20),
            fontWeight: FontWeight.w700,
            color: AppTheme.primaryTextColor,
          ),
        ),
        const Spacer(),
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            setState(() {
              _queryController.clear();
              _query = '';
              _selectedCategories.clear();
              _onlyIncomplete = false;
            });
          },
        )
      ],
    );
  }

  Widget _buildSearchField(BuildContext context) {
    return TextField(
      controller: _queryController,
      focusNode: _focusNode,
      onChanged: _onQueryChanged,
      decoration: InputDecoration(
        hintText: 'Search tasks...',
        hintStyle: GoogleFonts.poppins(color: AppTheme.secondaryTextColor),
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppTheme.primaryColor),
        ),
      ),
    );
  }

  Widget _buildFilters(BuildContext context, List<String> categories) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilterChip(
              label: Text('Only incomplete', style: GoogleFonts.poppins()),
              selected: _onlyIncomplete,
              onSelected: (v) => setState(() => _onlyIncomplete = v),
            ),
            ...categories.map((c) => FilterChip(
                  label: Text(c, style: GoogleFonts.poppins()),
                  selected: _selectedCategories.contains(c),
                  onSelected: (_) => _toggleCategory(c),
                )),
          ],
        ),
      ],
    );
  }

  Widget _buildResultsHeader(BuildContext context, int count) {
    return Row(
      children: [
        Text(
          '$count result${count == 1 ? '' : 's'}',
          style: GoogleFonts.poppins(
            fontSize: ResponsiveUtils.getResponsiveFontSize(context, 16),
            fontWeight: FontWeight.w600,
            color: AppTheme.primaryTextColor,
          ),
        ),
      ],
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
          const Icon(Icons.search_off, color: Colors.orange),
          const SizedBox(width: 12),
          Expanded(child: Text(message, style: GoogleFonts.poppins())),
        ],
      ),
    );
  }

  Widget _buildResultCard(BuildContext context, Task task) {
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
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.task_alt, color: Colors.green),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: _highlightSpan(task.title, _query),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                RichText(
                  text: _highlightSpan(task.description, _query),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        task.category,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppTheme.secondaryTextColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${task.startTime} - ${task.endTime}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppTheme.secondaryTextColor,
                      ),
                    )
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