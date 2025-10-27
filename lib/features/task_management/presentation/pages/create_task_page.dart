import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';
import '../../domain/entities/task.dart';
import '../cubit/task_cubit.dart';

class CreateTaskPage extends StatefulWidget {
  final DateTime selectedDate;
  final Task? existingTask; // For editing existing tasks

  const CreateTaskPage({
    super.key,
    required this.selectedDate,
    this.existingTask,
  });

  @override
  State<CreateTaskPage> createState() => _CreateTaskPageState();
}

class _CreateTaskPageState extends State<CreateTaskPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _detailsController = TextEditingController();
  final _categoryController = TextEditingController();
  final _collaborateController = TextEditingController();

  DateTime _startTime = DateTime.now().copyWith(hour: 9, minute: 0);
  DateTime _endTime = DateTime.now().copyWith(hour: 10, minute: 0);
  Color _selectedColor = const Color(0xFF20B2AA); // Teal color
  String? _selectedCategory;

  final List<String> _categories = [
    'Work',
    'Personal',
    'Study',
    'Health',
    'Shopping',
    'Meeting',
    'Exercise',
    'Other'
  ];

  final List<Color> _colorOptions = [
    const Color(0xFF20B2AA), // Teal
    const Color(0xFF1E3A8A), // Dark Blue
    const Color(0xFF3B82F6), // Medium Blue
    const Color(0xFF06B6D4), // Turquoise
    const Color(0xFF10B981), // Light Green
    const Color(0xFFFF6B6B), // Coral
    const Color(0xFFF59E0B), // Orange
    const Color(0xFF8B5CF6), // Lavender
  ];

  @override
  void initState() {
    super.initState();
    if (widget.existingTask != null) {
      _populateFields();
    }
  }

  void _populateFields() {
    final task = widget.existingTask!;
    _nameController.text = task.title;
    _detailsController.text = task.description;
    _categoryController.text = task.category;
    _selectedCategory = task.category;

    // Parse existing times
    _startTime = _parseTimeString(task.startTime);
    _endTime = _parseTimeString(task.endTime);
  }

  DateTime _parseTimeString(String timeString) {
    try {
      final parts = timeString.split(' ');
      final timePart = parts[0];
      final period = parts.length > 1 ? parts[1] : 'AM';

      final timeComponents = timePart.split(':');
      int hour = int.parse(timeComponents[0]);
      final minute = int.parse(timeComponents[1]);

      if (period == 'PM' && hour != 12) {
        hour += 12;
      } else if (period == 'AM' && hour == 12) {
        hour = 0;
      }

      return DateTime(2024, 1, 1, hour, minute);
    } catch (e) {
      return DateTime.now();
    }
  }

  String _formatTime(DateTime time) {
    final hour = time.hour > 12 ? time.hour - 12 : time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '${hour == 0 ? 12 : hour}:$minute $period';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _detailsController.dispose();
    _categoryController.dispose();
    _collaborateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get screen size for responsive design
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 360;
    final isVerySmallScreen = screenSize.width < 320;

    return Scaffold(
      // Ensure layout adjusts when keyboard opens
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.existingTask != null ? 'Edit Task' : 'Create a Task',
          style: GoogleFonts.poppins(
            fontSize: isVerySmallScreen ? 16 : (isSmallScreen ? 17 : 20),
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              CupertinoIcons.line_horizontal_3,
              color: Colors.black87,
              size: isSmallScreen ? 20 : 24,
            ),
            onPressed: () {
              // Menu action
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
                horizontal:
                    isVerySmallScreen ? 12.0 : (isSmallScreen ? 14.0 : 16.0),
                vertical: isSmallScreen ? 6.0 : 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name Field
                _buildTextField(
                  controller: _nameController,
                  label: 'Name',
                  hint: 'Task name',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a task name';
                    }
                    return null;
                  },
                ),
                SizedBox(height: isSmallScreen ? 10 : 14),

                // Time Fields
                isSmallScreen
                    ? Column(
                        children: [
                          _buildTimeField(
                            label: 'Start Time',
                            time: _startTime,
                            icon: CupertinoIcons.flag,
                            onTap: () => _selectTime(context, true),
                          ),
                          SizedBox(height: isSmallScreen ? 8 : 12),
                          _buildTimeField(
                            label: 'End Time',
                            time: _endTime,
                            icon: CupertinoIcons.play,
                            onTap: () => _selectTime(context, false),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: _buildTimeField(
                              label: 'Start Time',
                              time: _startTime,
                              icon: CupertinoIcons.flag,
                              onTap: () => _selectTime(context, true),
                            ),
                          ),
                          SizedBox(width: isSmallScreen ? 8 : 12),
                          Expanded(
                            child: _buildTimeField(
                              label: 'End Time',
                              time: _endTime,
                              icon: CupertinoIcons.play,
                              onTap: () => _selectTime(context, false),
                            ),
                          ),
                        ],
                      ),
                SizedBox(height: isSmallScreen ? 10 : 14),

                // Category Field
                _buildDropdownField(
                  controller: _categoryController,
                  label: 'Task Category',
                  hint: 'Select category',
                  items: _categories,
                  onChanged: (value) {
                    setState(() {
                      _selectedCategory = value;
                      _categoryController.text = value ?? '';
                    });
                  },
                ),
                SizedBox(height: isSmallScreen ? 10 : 14),

                // Collaborate Field
                _buildTextField(
                  controller: _collaborateController,
                  label: 'Collaborate with',
                  hint: 'Enter email or name',
                  icon: CupertinoIcons.person_add,
                ),
                SizedBox(height: isSmallScreen ? 10 : 14),

                // Details Field
                _buildTextField(
                  controller: _detailsController,
                  label: 'Details',
                  hint: 'Task description',
                  maxLines: isSmallScreen ? 3 : 4,
                  isResizable: true,
                ),
                SizedBox(height: isSmallScreen ? 16 : 20),

                // Color Picker
                Text(
                  'Select Color',
                  style: GoogleFonts.poppins(
                    fontSize:
                        isVerySmallScreen ? 13 : (isSmallScreen ? 14 : 15),
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: isSmallScreen ? 8 : 10),
                _buildColorPicker(),
                SizedBox(height: isSmallScreen ? 20 : 24),

                // Create Button
                SizedBox(
                  width: double.infinity,
                  height: isSmallScreen ? 45 : 50,
                  child: ElevatedButton(
                    onPressed: _saveTask,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedColor,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(isSmallScreen ? 8 : 12),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      widget.existingTask != null ? 'Update Task' : 'Create',
                      style: GoogleFonts.poppins(
                        fontSize:
                            isVerySmallScreen ? 13 : (isSmallScreen ? 14 : 15),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                // Extra bottom space to avoid being covered by keyboard
                SizedBox(
                    height: MediaQuery.of(context).viewInsets.bottom +
                        (isSmallScreen ? 8 : 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    IconData? icon,
    int maxLines = 1,
    bool isResizable = false,
    String? Function(String?)? validator,
  }) {
    // Get screen size for responsive design
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 360;
    final isVerySmallScreen = screenSize.width < 320;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: isVerySmallScreen ? 12 : (isSmallScreen ? 13 : 15),
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: isSmallScreen ? 4 : 6),
        Container(
          constraints: BoxConstraints(
            minHeight: isSmallScreen ? 45 : 50,
            maxHeight: maxLines > 1
                ? (isSmallScreen ? 100 : 120)
                : (isSmallScreen ? 45 : 50),
          ),
          child: TextFormField(
            controller: controller,
            validator: validator,
            maxLines: maxLines,
            style: GoogleFonts.poppins(
              fontSize: isVerySmallScreen ? 12 : (isSmallScreen ? 13 : 14),
              height: 1.2,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.poppins(
                fontSize: isVerySmallScreen ? 12 : (isSmallScreen ? 13 : 14),
                color: Colors.grey.shade400,
              ),
              prefixIcon: icon != null
                  ? SizedBox(
                      width: isSmallScreen ? 35 : 40,
                      child: Icon(
                        icon,
                        color: _selectedColor,
                        size:
                            isVerySmallScreen ? 16 : (isSmallScreen ? 18 : 20),
                      ),
                    )
                  : null,
              suffixIcon: isResizable
                  ? SizedBox(
                      width: isSmallScreen ? 30 : 35,
                      child: Icon(
                        CupertinoIcons.resize,
                        color: Colors.grey.shade400,
                        size:
                            isVerySmallScreen ? 12 : (isSmallScreen ? 14 : 16),
                      ),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(isSmallScreen ? 8 : 12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(isSmallScreen ? 8 : 12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(isSmallScreen ? 8 : 12),
                borderSide: BorderSide(color: _selectedColor, width: 1.5),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(
                horizontal: isVerySmallScreen ? 8 : (isSmallScreen ? 10 : 14),
                vertical: isVerySmallScreen ? 8 : (isSmallScreen ? 10 : 14),
              ),
              isDense: true,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeField({
    required String label,
    required DateTime time,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 360;
    final isVerySmallScreen = screenSize.width < 320;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: isVerySmallScreen ? 12 : (isSmallScreen ? 13 : 15),
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: isSmallScreen ? 4 : 6),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: isSmallScreen ? 45 : 50,
            padding: EdgeInsets.symmetric(
                horizontal: isVerySmallScreen ? 8 : (isSmallScreen ? 10 : 14)),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(isSmallScreen ? 8 : 12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                Icon(icon,
                    color: _selectedColor,
                    size: isVerySmallScreen ? 16 : (isSmallScreen ? 18 : 20)),
                SizedBox(width: isSmallScreen ? 6 : 10),
                Expanded(
                  child: Text(
                    _formatTime(time),
                    style: GoogleFonts.poppins(
                      fontSize:
                          isVerySmallScreen ? 12 : (isSmallScreen ? 13 : 14),
                      color: Colors.black87,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 360;
    final isVerySmallScreen = screenSize.width < 320;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: isVerySmallScreen ? 12 : (isSmallScreen ? 13 : 15),
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: isSmallScreen ? 4 : 6),
        SizedBox(
          height: isSmallScreen ? 45 : 50,
          child: DropdownButtonFormField<String>(
            value: (items.contains(_selectedCategory) && _selectedCategory != null)
                ? _selectedCategory
                : items.first,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.poppins(
                fontSize: isVerySmallScreen ? 12 : (isSmallScreen ? 13 : 14),
                color: Colors.grey.shade400,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(isSmallScreen ? 8 : 12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(isSmallScreen ? 8 : 12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(isSmallScreen ? 8 : 12),
                borderSide: BorderSide(color: _selectedColor, width: 1.5),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(
                horizontal: isVerySmallScreen ? 8 : (isSmallScreen ? 10 : 14),
                vertical: isVerySmallScreen ? 8 : (isSmallScreen ? 10 : 14),
              ),
              isDense: true,
            ),
            items: [
              ...items,
              if (_selectedCategory != null) _selectedCategory!,
            ].toSet().map((String item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: screenSize.width - 100,
                  ),
                  child: Text(
                    item,
                    style: GoogleFonts.poppins(
                      fontSize:
                          isVerySmallScreen ? 12 : (isSmallScreen ? 13 : 14),
                      color: Colors.black87,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildColorPicker() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: _colorOptions.map((color) {
        final isSelected = color == _selectedColor;
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedColor = color;
            });
          },
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? Colors.white : Colors.transparent,
                width: 3,
              ),
            ),
            child: isSelected
                ? const Icon(
                    CupertinoIcons.checkmark,
                    color: Colors.white,
                    size: 18,
                  )
                : null,
          ),
        );
      }).toList(),
    );
  }

  Future<void> _selectTime(BuildContext context, bool isStartTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(isStartTime ? _startTime : _endTime),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: _selectedColor,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        final now = DateTime.now();
        final selectedDateTime = DateTime(
          now.year,
          now.month,
          now.day,
          picked.hour,
          picked.minute,
        );

        if (isStartTime) {
          _startTime = selectedDateTime;
          // Ensure end time is after start time
          if (_endTime.isBefore(_startTime)) {
            _endTime = _startTime.add(const Duration(hours: 1));
          }
        } else {
          _endTime = selectedDateTime;
          // Ensure start time is before end time
          if (_startTime.isAfter(_endTime)) {
            _startTime = _endTime.subtract(const Duration(hours: 1));
          }
        }
      });
    }
  }
  String _getPriorityFromColor(Color color) {
    if (color == const Color(0xFFFF6B6B) || color == const Color(0xFFF59E0B)) {
      return 'high';
    } else if (color == const Color(0xFF10B981) ||
        color == const Color(0xFF06B6D4)) {
      return 'medium';
    } else {
      return 'low';
    }
  }

  void _saveTask() {
    if (_formKey.currentState!.validate()) {
      final task = Task(
        id: widget.existingTask?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        title: _nameController.text,
        description: _detailsController.text,
        date: widget.selectedDate,
        startTime: _formatTime(_startTime),
        endTime: _formatTime(_endTime),
        isCompleted: widget.existingTask?.isCompleted ?? false,
        priority: _getPriorityFromColor(_selectedColor),
        category: _selectedCategory ?? 'Work',
      );

      // Use a try-catch block to handle any potential errors
      try {
        final taskCubit = context.read<TaskCubit>();
        if (widget.existingTask != null) {
          taskCubit.updateTask(task);
        } else {
          taskCubit.addTask(task);
        }

        Navigator.of(context).pop();

        HapticFeedback.lightImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.existingTask != null
                  ? 'Task updated successfully!'
                  : 'Task created successfully!',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: _selectedColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      } catch (e) {
        // Show an error message if something goes wrong
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error: ${e.toString()}',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
}





