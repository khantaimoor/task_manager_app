import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../core/utils/platform_utils.dart';
import '../../../../core/utils/performance_utils.dart';
import '../bloc/task_bloc.dart';
import '../../domain/entities/task.dart';
import 'create_task_page.dart';
import 'enhanced_task_detail_page.dart';
import '../../../profile/presentation/pages/enhanced_profile_page.dart';

class EnhancedTasksPage extends StatefulWidget {
  const EnhancedTasksPage({super.key});

  @override
  State<EnhancedTasksPage> createState() => _EnhancedTasksPageState();
}

class _EnhancedTasksPageState extends State<EnhancedTasksPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _fabAnimationController;
  late Animation<double> _fabAnimation;
  String _selectedFilter = 'To Do';
  int _currentIndex = 1;
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fabAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fabAnimationController, curve: Curves.easeInOut),
    );

    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          switch (_tabController.index) {
            case 0:
              _selectedFilter = 'To Do';
              break;
            case 1:
              _selectedFilter = 'In Progress';
              break;
            case 2:
              _selectedFilter = 'Completed';
              break;
          }
        });
        _fabAnimationController.forward();
      }
    });

    // Load tasks for today and upcoming days
    context.read<TaskBloc>().add(LoadTasks(DateTime.now()));
    _fabAnimationController.forward();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _fabAnimationController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    PlatformUtils.provideFeedback(HapticFeedbackType.light);
    context.read<TaskBloc>().add(LoadTasks(DateTime.now()));
    await Future.delayed(const Duration(milliseconds: 500));
  }

  List<Task> _filterTasks(List<Task> tasks) {
    switch (_selectedFilter) {
      case 'To Do':
        return tasks.where((task) => !task.isCompleted).toList();
      case 'In Progress':
        // For demo purposes, we'll consider high priority incomplete tasks as "In Progress"
        return tasks.where((task) => !task.isCompleted && task.priority == 'high').toList();
      case 'Completed':
        return tasks.where((task) => task.isCompleted).toList();
      default:
        return tasks;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return const Color(0xFF10B981); // Green for Programming
      case 'medium':
        return const Color(0xFFFF6B6B); // Red for Math
      case 'low':
        return const Color(0xFF20B2AA); // Teal for Geometry
      default:
        return AppTheme.primaryColor;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'programming':
        return Icons.code;
      case 'math':
        return Icons.calculate_outlined;
      case 'geometry':
        return Icons.architecture;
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
      case 'english':
        return Icons.book_outlined;
      case 'history':
        return Icons.history_edu_outlined;
      default:
        return Icons.task_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildTabBar(),
          Expanded(
            child: RefreshIndicator(
              key: _refreshIndicatorKey,
              onRefresh: _onRefresh,
              color: AppTheme.primaryColor,
              backgroundColor: Colors.white,
              child: BlocBuilder<TaskBloc, TaskState>(
                builder: (context, state) {
                  if (state is TasksLoading) {
                    return _buildLoadingState();
                  } else if (state is TasksLoaded) {
                    final filteredTasks = _filterTasks(state.tasks);
                    if (filteredTasks.isEmpty) {
                      return _buildEmptyState();
                    }
                    return _buildTasksList(filteredTasks);
                  } else if (state is TasksError) {
                    return _buildErrorState(state.message);
                  }
                  return _buildEmptyState();
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: null,
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: PlatformUtils.getElevation(),
      toolbarHeight: PlatformUtils.getAppBarHeight(context),
      automaticallyImplyLeading: false,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back, 
          color: AppTheme.primaryTextColor,
          size: ResponsiveUtils.getResponsiveIconSize(context, 24),
        ),
        onPressed: () {
          Navigator.of(context).pop();
        },
      ),
      title: Text(
        'Tasks',
        style: GoogleFonts.poppins(
          fontSize: ResponsiveUtils.getResponsiveFontSize(context, 20),
          fontWeight: FontWeight.w600,
          color: AppTheme.primaryTextColor,
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(
            Icons.menu, 
            color: AppTheme.primaryTextColor,
            size: ResponsiveUtils.getResponsiveIconSize(context, 24),
          ),
          onPressed: () {
            // TODO: Open menu
          },
        ),
        SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, 8)),
      ],
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    );
  }

  Widget _buildTabBar() {
    final borderRadius = ResponsiveUtils.getResponsiveBorderRadiusValue(context, 25);
    return Container(
      margin: ResponsiveUtils.getResponsiveMargin(context),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(borderRadius),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: ResponsiveUtils.getResponsiveElevation(context, 10),
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(borderRadius),
                  color: AppTheme.primaryColor,
                ),
                labelColor: Colors.white,
                unselectedLabelColor: AppTheme.secondaryTextColor,
                labelStyle: GoogleFonts.poppins(
                  fontSize: ResponsiveUtils.getResponsiveFontSize(context, 14),
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: GoogleFonts.poppins(
                  fontSize: ResponsiveUtils.getResponsiveFontSize(context, 14),
                  fontWeight: FontWeight.w500,
                ),
                tabs: ResponsiveUtils.isMobile(context) 
                  ? const [
                      Tab(text: 'To Do'),
                      Tab(text: 'Progress'),
                      Tab(text: 'Done'),
                    ]
                  : const [
                      Tab(text: 'To Do'),
                      Tab(text: 'In Progress'),
                      Tab(text: 'Completed'),
                    ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          GestureDetector(
            onTap: _navigateToCreateTask,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor,
                borderRadius: BorderRadius.circular(borderRadius),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.add,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'New Task',
                    style: GoogleFonts.poppins(
                      fontSize: ResponsiveUtils.getResponsiveFontSize(context, 14),
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.6,
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.task_outlined,
                size: 60,
                color: AppTheme.primaryColor.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No ${_selectedFilter.toLowerCase()} tasks',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryTextColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pull down to refresh or add a new task',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppTheme.secondaryTextColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _navigateToCreateTask(),
              icon: const Icon(Icons.add),
              label: const Text('Add New Task'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.6,
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: PlatformUtils.getColorWithOpacity(AppTheme.errorColor, 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                size: 60,
                color: AppTheme.errorColor.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Something went wrong',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryTextColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppTheme.secondaryTextColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _onRefresh(),
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTasksList(List<Task> tasks) {
    // Group tasks by date
    final Map<String, List<Task>> groupedTasks = {};
    for (final task in tasks) {
      final dateKey = _formatDateKey(task.date);
      if (groupedTasks[dateKey] == null) {
        groupedTasks[dateKey] = [];
      }
      groupedTasks[dateKey]!.add(task);
    }

    final sortedKeys = groupedTasks.keys.toList()
      ..sort((a, b) => DateTime.parse(a).compareTo(DateTime.parse(b)));

    // Use responsive layout for larger screens
    if (ResponsiveUtils.isTablet(context) || ResponsiveUtils.isDesktop(context)) {
      return _buildResponsiveTaskGrid(sortedKeys, groupedTasks);
    }

    return PerformanceUtils.optimizedListView(
      physics: PlatformUtils.getScrollPhysics(),
      padding: ResponsiveUtils.getResponsivePadding(context),
      itemCount: sortedKeys.length,
      itemBuilder: (context, index) {
        final dateKey = sortedKeys[index];
        final tasksForDate = groupedTasks[dateKey]!;
        
        return PerformanceUtils.optimizedRepaintBoundary(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDateHeader(DateTime.parse(dateKey)),
              ...tasksForDate.map((task) => _buildTaskCard(task)).toList(),
              SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 16)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildResponsiveTaskGrid(List<String> sortedKeys, Map<String, List<Task>> groupedTasks) {
    final columns = ResponsiveUtils.getResponsiveGridColumns(context);
    
    return PerformanceUtils.optimizedGridView(
      padding: ResponsiveUtils.getResponsivePadding(context),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: ResponsiveUtils.getResponsiveSpacing(context, 16),
        mainAxisSpacing: ResponsiveUtils.getResponsiveSpacing(context, 16),
        childAspectRatio: 1.2,
      ),
      itemCount: sortedKeys.length,
      itemBuilder: (context, index) {
        final dateKey = sortedKeys[index];
        final tasksForDate = groupedTasks[dateKey]!;
        
        return PerformanceUtils.optimizedRepaintBoundary(
          child: Card(
            elevation: ResponsiveUtils.getResponsiveElevation(context, 4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                ResponsiveUtils.getResponsiveBorderRadiusValue(context, 16),
              ),
            ),
            child: Padding(
              padding: ResponsiveUtils.getResponsivePadding(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDateHeader(DateTime.parse(dateKey)),
                  Expanded(
                    child: ListView(
                      children: tasksForDate.map((task) => _buildCompactTaskCard(task)).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDateHeader(DateTime date) {
    final isToday = _isToday(date);
    final isTomorrow = _isTomorrow(date);
    
    String dateText;
    if (isToday) {
      dateText = 'Today, ${_formatDate(date)}';
    } else if (isTomorrow) {
      dateText = 'Tomorrow, ${_formatDate(date)}';
    } else {
      dateText = _formatDate(date);
    }

    return Padding(
      padding: EdgeInsets.only(
        left: ResponsiveUtils.getResponsiveSpacing(context, 4),
        bottom: ResponsiveUtils.getResponsiveSpacing(context, 12),
        top: ResponsiveUtils.getResponsiveSpacing(context, 8),
      ),
      child: Text(
        dateText,
        style: GoogleFonts.poppins(
          fontSize: ResponsiveUtils.getResponsiveFontSize(context, 16),
          fontWeight: FontWeight.w600,
          color: AppTheme.secondaryTextColor,
        ),
      ),
    );
  }

  Widget _buildTaskCard(Task task) {
    final priorityColor = _getPriorityColor(task.priority);
    final categoryIcon = _getCategoryIcon(task.category);
    final borderRadius = ResponsiveUtils.getResponsiveBorderRadiusValue(context, 16);

    return Container(
      margin: EdgeInsets.only(
        bottom: ResponsiveUtils.getResponsiveSpacing(context, 12),
      ),
      child: Dismissible(
        key: Key(task.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: EdgeInsets.only(
            right: ResponsiveUtils.getResponsiveSpacing(context, 20),
          ),
          decoration: BoxDecoration(
            color: AppTheme.errorColor,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: Icon(
            Icons.delete_outline,
            color: Colors.white,
            size: ResponsiveUtils.getResponsiveIconSize(context, 28),
          ),
        ),
        confirmDismiss: (direction) async {
          return await _showDeleteConfirmation(task);
        },
        onDismissed: (direction) {
          _deleteTask(task);
        },
        child: GestureDetector(
          onTap: () => _navigateToTaskDetail(task),
          child: Container(
            padding: ResponsiveUtils.getResponsivePadding(context),
            decoration: PlatformUtils.getCardDecoration(
              context,
              borderColor: priorityColor.withValues(alpha: 0.3),
            ),
            child: Row(
              children: [
                Container(
                  width: ResponsiveUtils.getResponsiveSpacing(context, 4),
                  height: ResponsiveUtils.getResponsiveSpacing(context, 60),
                  decoration: BoxDecoration(
                    color: priorityColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: PlatformUtils.getColorWithOpacity(priorityColor, 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    categoryIcon,
                    color: priorityColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '${task.startTime} - ${task.endTime}',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.secondaryTextColor,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: priorityColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              task.category,
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: priorityColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        task.title,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryTextColor,
                          decoration: task.isCompleted
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        task.description,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppTheme.secondaryTextColor,
                          decoration: task.isCompleted
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  children: [
                    GestureDetector(
                      onTap: () => _toggleTaskCompletion(task),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: task.isCompleted
                              ? AppTheme.primaryColor
                              : Colors.transparent,
                          border: Border.all(
                            color: task.isCompleted
                                ? AppTheme.primaryColor
                                : AppTheme.secondaryTextColor.withValues(alpha: 0.3),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          task.isCompleted ? Icons.check : Icons.play_arrow,
                          color: task.isCompleted
                              ? Colors.white
                              : AppTheme.primaryColor,
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () => _showDeleteConfirmation(task).then((confirmed) {
                        if (confirmed == true) {
                          _deleteTask(task);
                        }
                      }),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppTheme.errorColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: AppTheme.errorColor,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactTaskCard(Task task) {
    final priorityColor = _getPriorityColor(task.priority);
    final categoryIcon = _getCategoryIcon(task.category);
    final borderRadius = ResponsiveUtils.getResponsiveBorderRadiusValue(context, 12);

    return Container(
      margin: EdgeInsets.only(
        bottom: ResponsiveUtils.getResponsiveSpacing(context, 8),
      ),
      child: GestureDetector(
        onTap: () => _navigateToTaskDetail(task),
        child: Container(
          padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context, 12)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: priorityColor.withValues(alpha: 0.3),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: ResponsiveUtils.getResponsiveElevation(context, 6),
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: ResponsiveUtils.getResponsiveIconSize(context, 32),
                    height: ResponsiveUtils.getResponsiveIconSize(context, 32),
                    decoration: BoxDecoration(
                      color: PlatformUtils.getColorWithOpacity(priorityColor, 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      categoryIcon,
                      color: priorityColor,
                      size: ResponsiveUtils.getResponsiveIconSize(context, 18),
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => _toggleTaskCompletion(task),
                    child: Container(
                      width: ResponsiveUtils.getResponsiveIconSize(context, 24),
                      height: ResponsiveUtils.getResponsiveIconSize(context, 24),
                      decoration: BoxDecoration(
                        color: task.isCompleted
                            ? AppTheme.primaryColor
                            : Colors.transparent,
                        border: Border.all(
                          color: task.isCompleted
                              ? AppTheme.primaryColor
                              : AppTheme.secondaryTextColor.withValues(alpha: 0.3),
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        task.isCompleted ? Icons.check : null,
                        color: Colors.white,
                        size: ResponsiveUtils.getResponsiveIconSize(context, 14),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 8)),
              Text(
                task.title,
                style: GoogleFonts.poppins(
                  fontSize: ResponsiveUtils.getResponsiveFontSize(context, 14),
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryTextColor,
                  decoration: task.isCompleted
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, 4)),
              Text(
                '${task.startTime} - ${task.endTime}',
                style: GoogleFonts.poppins(
                  fontSize: ResponsiveUtils.getResponsiveFontSize(context, 10),
                  fontWeight: FontWeight.w500,
                  color: AppTheme.secondaryTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return ScaleTransition(
      scale: _fabAnimation,
      child: FloatingActionButton(
        onPressed: _navigateToCreateTask,
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 8,
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }



  // Helper methods
  String _formatDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime date) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    const weekdays = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
    ];
    
    return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  bool _isTomorrow(DateTime date) {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return date.year == tomorrow.year && date.month == tomorrow.month && date.day == tomorrow.day;
  }

  // Action methods
  void _navigateToCreateTask() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreateTaskPage(selectedDate: DateTime.now()),
      ),
    ).then((_) {
      context.read<TaskBloc>().add(LoadTasks(DateTime.now()));
    });
  }

  void _navigateToTaskDetail(Task task) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EnhancedTaskDetailPage(task: task),
      ),
    );
  }

  void _toggleTaskCompletion(Task task) {
    HapticFeedback.lightImpact();
    context.read<TaskBloc>().add(ToggleTaskCompletion(task.id));
  }

  void _deleteTask(Task task) {
    HapticFeedback.mediumImpact();
    context.read<TaskBloc>().add(DeleteTask(task.id));
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Task "${task.title}" deleted',
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: AppTheme.errorColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        action: SnackBarAction(
          label: 'Undo',
          textColor: Colors.white,
          onPressed: () {
            context.read<TaskBloc>().add(AddTask(task));
          },
        ),
      ),
    );
  }

  Future<bool?> _showDeleteConfirmation(Task task) {
    return PlatformUtils.showPlatformDialog<bool>(
      context: context,
      title: 'Delete Task',
      content: 'Are you sure you want to delete "${task.title}"?',
      confirmText: 'Delete',
      cancelText: 'Cancel',
      onConfirm: () {
        PlatformUtils.provideFeedback(HapticFeedbackType.medium);
        Navigator.of(context).pop(true);
      },
      onCancel: () => Navigator.of(context).pop(false),
    );
  }

  void _showFilterBottomSheet() {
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Filter Options',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryTextColor,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Coming soon...',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: AppTheme.secondaryTextColor,
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}