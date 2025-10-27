import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
// flutter services import not required here

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/platform_utils.dart';
import '../../domain/entities/task.dart';
import '../cubit/task_cubit.dart';
import '../cubit/task_state.dart';
import 'create_task_page.dart';
import '../../../profile/presentation/pages/enhanced_profile_page.dart';

class AgendaPage extends StatefulWidget {
  const AgendaPage({super.key});

  @override
  State<AgendaPage> createState() => _AgendaPageState();
}

class _AgendaPageState extends State<AgendaPage> {
  DateTime _selectedDate = DateTime.now();
  final ScrollController _dateScrollController = ScrollController();
  // int _currentIndex = 0; // Agenda page index (unused)
  // PageController removed: not used in this page (avoids unused-field error)

  // For editing tasks
  // For editing tasks
  // Task? _editingTask; // unused
  // editing controllers kept for dialog use
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String _selectedCategory = 'Work';
  String _selectedPriority = 'High';

  // Dummy tasks for demonstration
  final List<Task> _dummyTasks = [
    Task(
      id: 'dummy1',
      title: 'Team Meeting',
      description: 'Weekly team standup and project review',
      date: DateTime.now(),
      startTime: '9:00 AM',
      endTime: '10:00 AM',
      isCompleted: false,
      priority: 'High',
      category: 'Work',
    ),
    Task(
      id: 'dummy2',
      title: 'Math Assignment',
      description: 'Complete algebra homework and practice problems',
      date: DateTime.now(),
      startTime: '9:00 AM',
      endTime: '10:00 AM',
      isCompleted: false,
      priority: 'Medium',
      category: 'Shopping',
    ),
    Task(
      id: 'dummy3',
      title: 'Grocery Shopping',
      description: 'Buy essentials and cook dinner',
      date: DateTime.now(),
      startTime: '11:30 AM',
      endTime: '12:30 PM',
      isCompleted: true,
      priority: 'Low',
      category: 'Personal',
    ),
  ];

  @override
  void initState() {
    super.initState();
    context.read<TaskCubit>().loadTasks(_selectedDate);
  }

  @override
  void dispose() {
    _dateScrollController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          automaticallyImplyLeading: false,
          titleSpacing: 0,
          title: Row(
            children: [
              IconButton(
                padding: const EdgeInsets.all(8.0),
                icon: const Icon(CupertinoIcons.back, color: Colors.black87, size: 22),
                onPressed: () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  } else {
                    Navigator.pushReplacementNamed(context, '/home');
                  }
                },
              ),
              const SizedBox(width: 8),
              Text(
                'Agenda',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              padding: const EdgeInsets.all(8.0),
              icon: const Icon(CupertinoIcons.line_horizontal_3,
                  color: Colors.black87, size: 22),
              onPressed: () {},
            ),
            IconButton(
              padding: const EdgeInsets.all(8.0),
              icon: const Icon(CupertinoIcons.person,
                  color: Colors.black87, size: 22),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EnhancedProfilePage(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildMonthNavigation(),
            _buildHorizontalDatePicker(),
            Expanded(
              child: BlocBuilder<TaskCubit, TaskState>(
                builder: (context, state) {
                  if (state is TasksLoading) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32.0),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  } else if (state is TasksLoaded) {
                    if (state.tasks.isEmpty) {
                      return _buildDummyTaskContainers();
                    }
                    return _buildTimelineTaskList(state.tasks);
                  } else if (state is TasksError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Text(state.message),
                      ),
                    );
                  } else {
                    return _buildDummyTaskContainers();
                  }
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: null,
    );
  }

  Widget _buildMonthNavigation() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                _selectedDate =
                    DateTime(_selectedDate.year, _selectedDate.month - 1);
              });
              context.read<TaskCubit>().loadTasks(_selectedDate);
            },
            child: Text(
              'Sep',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppTheme.primaryColor,
              ),
            ),
          ),
          Row(
            children: [
              Text(
                DateFormat('MMMM').format(_selectedDate),
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: const Icon(CupertinoIcons.calendar, size: 18, color: AppTheme.primaryColor),
              ),
            ],
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                _selectedDate =
                    DateTime(_selectedDate.year, _selectedDate.month + 1);
              });
              context.read<TaskCubit>().loadTasks(_selectedDate);
            },
            child: Text(
              'Nov',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppTheme.primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalDatePicker() {
    final now = DateTime.now();
    final days = List.generate(14, (i) => now.add(Duration(days: i - 2)));
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SingleChildScrollView(
        controller: _dateScrollController,
        scrollDirection: Axis.horizontal,
        physics: PlatformUtils.getScrollPhysics(),
        child: Row(
          children: days.map((d) {
            final isSelected = DateUtils.isSameDay(d, _selectedDate);
            return GestureDetector(
              onTap: () {
                setState(() => _selectedDate = d);
                context.read<TaskCubit>().loadTasks(d);
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 10),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.accentColor : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      DateFormat('EEE').format(d).toUpperCase(),
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      DateFormat('d').format(d),
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTimelineTaskList(List<Task> tasks) {
    // Group tasks by time
    final Map<String, List<Task>> groupedTasks = {};
    for (final task in tasks) {
      final timeKey = '${task.startTime} - ${task.endTime}';
      groupedTasks.putIfAbsent(timeKey, () => []);
      groupedTasks[timeKey]!.add(task);
    }

    final entries = groupedTasks.entries.toList();

    // Use a ListView to avoid vertical overflow and enable scrolling
    return ListView.builder(
      physics: PlatformUtils.getScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 120), // space for bottom nav/FAB
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        return _buildTimelineGroup(entry.key, entry.value);
      },
    );
  }

  Widget _buildDummyTaskContainers() {
    // Render dummy tasks using the same timeline list builder to keep UI uniform
    return _buildTimelineTaskList(_dummyTasks);
  }

  Widget _buildTimelineGroup(String timeRange, List<Task> tasks) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline indicator
          Column(
            children: [
              Container(
                width: 60,
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  timeRange.split(' - ')[0],
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          // Tasks
          Expanded(
            child: Column(
              children: tasks.map(_buildTimelineCard).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineCard(Task task) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _editTask(task),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      task.category,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ),
                  Text(
                    '${task.startTime} - ${task.endTime}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                task.title,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                task.description,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: AppTheme.accentColor,
                    child: const Icon(Icons.person, size: 14, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Saber & Team',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.more_horiz, color: Colors.black45),
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToCreateTask() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreateTaskPage(selectedDate: _selectedDate),
      ),
    );
  }

  void _editTask(Task task) {
    showDialog(
      context: context,
      builder: (ctx) {
        final titleController = TextEditingController(text: task.title);
        final descriptionController = TextEditingController(text: task.description);
        String localCategory = task.category;
        String localPriority = task.priority;

        final baseCategories = [
          'Work', 'Personal', 'Study', 'Health', 'Shopping', 'Meeting', 'Exercise',
          'Programming', 'Math', 'Geometry', 'English', 'History', 'Other'
        ];
        final categories = {
          ...baseCategories,
          localCategory,
        }.toList();

        final priorities = {
          'High', 'Medium', 'Low', localPriority,
        }.toList();

        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Edit Task', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: categories.contains(localCategory) ? localCategory : categories.first,
                  items: categories
                      .toSet()
                      .map((c) => DropdownMenuItem<String>(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    localCategory = v;
                  },
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: priorities.contains(localPriority) ? localPriority : priorities.first,
                  items: priorities
                      .toSet()
                      .map((p) => DropdownMenuItem<String>(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    localPriority = v;
                  },
                  decoration: const InputDecoration(labelText: 'Priority'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
              onPressed: () {
                // TODO: Wire up update to cubit
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}
