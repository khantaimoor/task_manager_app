import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'dart:developer' as developer;
import '../../domain/entities/task.dart';
import '../../../../core/error/error_handler.dart';

// Events
abstract class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object> get props => [];
}

class LoadTasks extends TaskEvent {
  final DateTime date;

  const LoadTasks(this.date);

  @override
  List<Object> get props => [date];
}

class AddTask extends TaskEvent {
  final Task task;

  const AddTask(this.task);

  @override
  List<Object> get props => [task];
}

class UpdateTask extends TaskEvent {
  final Task task;

  const UpdateTask(this.task);

  @override
  List<Object> get props => [task];
}

class DeleteTask extends TaskEvent {
  final String taskId;

  const DeleteTask(this.taskId);

  @override
  List<Object> get props => [taskId];
}

class ToggleTaskCompletion extends TaskEvent {
  final String taskId;

  const ToggleTaskCompletion(this.taskId);

  @override
  List<Object> get props => [taskId];
}

// States
abstract class TaskState extends Equatable {
  const TaskState();

  @override
  List<Object> get props => [];
}

class TaskInitial extends TaskState {}

class TasksLoading extends TaskState {}

class TasksLoaded extends TaskState {
  final List<Task> tasks;
  final DateTime selectedDate;

  const TasksLoaded(this.tasks, this.selectedDate);

  @override
  List<Object> get props => [tasks, selectedDate];
}

class TasksError extends TaskState {
  final String message;

  const TasksError(this.message);

  @override
  List<Object> get props => [message];
}

// Bloc
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  // Mock data for demo purposes
  final List<Task> _mockTasks = [
    Task(
      id: '1',
      title: 'Programming',
      description: 'Create a unique emotional story that describes better than words',
      date: DateTime.now(),
      startTime: '10:30 AM',
      endTime: '11:30 AM',
      isCompleted: false,
      priority: 'high',
      category: 'Programming',
    ),
    Task(
      id: '2',
      title: 'Math',
      description: 'Create a unique emotional story that describes better than words',
      date: DateTime.now(),
      startTime: '11:30 AM',
      endTime: '12:30 PM',
      isCompleted: false,
      priority: 'medium',
      category: 'Math',
    ),
    Task(
      id: '3',
      title: 'Geometry',
      description: 'Create a unique emotional story that describes better than words',
      date: DateTime.now().add(const Duration(days: 1)),
      startTime: '11:30 AM',
      endTime: '12:30 PM',
      isCompleted: false,
      priority: 'low',
      category: 'Geometry',
    ),
    Task(
      id: '4',
      title: 'Geometry',
      description: 'Create a unique emotional story that describes better than words',
      date: DateTime.now().add(const Duration(days: 1)),
      startTime: '11:30 AM',
      endTime: '12:30 PM',
      isCompleted: false,
      priority: 'low',
      category: 'Geometry',
    ),
    Task(
      id: '5',
      title: 'English Essay',
      description: 'Write literature analysis',
      date: DateTime.now().add(const Duration(days: 2)),
      startTime: '2:00 PM',
      endTime: '3:00 PM',
      isCompleted: true,
      priority: 'medium',
      category: 'English',
    ),
  ];

  TaskBloc() : super(TaskInitial()) {
    on<LoadTasks>(_onLoadTasks);
    on<AddTask>(_onAddTask);
    on<UpdateTask>(_onUpdateTask);
    on<DeleteTask>(_onDeleteTask);
    on<ToggleTaskCompletion>(_onToggleTaskCompletion);
  }

  void _onLoadTasks(
    LoadTasks event,
    Emitter<TaskState> emit,
  ) {
    emit(TasksLoading());
    try {
      // Validate input date
      ErrorHandler.validateDate(event.date, 'Selected date');

      // Filter tasks for today and upcoming days (next 7 days)
      final today = DateTime.now();
      final endDate = today.add(const Duration(days: 7));
      
      final tasksForPeriod = _mockTasks.where((task) {
        if (task.date == null) return false;
        final taskDate = DateTime(task.date.year, task.date.month, task.date.day);
        final todayDate = DateTime(today.year, today.month, today.day);
        final endDateOnly = DateTime(endDate.year, endDate.month, endDate.day);
        
        return taskDate.isAtSameMomentAs(todayDate) || 
               (taskDate.isAfter(todayDate) && taskDate.isBefore(endDateOnly));
      }).toList();

      emit(TasksLoaded(tasksForPeriod, event.date));
    } catch (e, stackTrace) {
      ErrorHandler.logError(
        'Failed to load tasks',
        e,
        stackTrace,
        'TaskBloc._onLoadTasks',
      );
      emit(TasksError(ErrorHandler.getDisplayMessage(e)));
    }
  }

  void _onAddTask(
    AddTask event,
    Emitter<TaskState> emit,
  ) {
    // Always persist to the in-memory source, regardless of current state
    try {
      // Validate task input
      ErrorHandler.validateTask(event.task);

      // Check if task with same ID already exists in mock data
      final existingTaskIndex = _mockTasks.indexWhere((t) => t.id == event.task.id);
      if (existingTaskIndex >= 0) {
        _mockTasks[existingTaskIndex] = event.task;
      } else {
        _mockTasks.add(event.task);
      }

      // If tasks are currently loaded for a specific date, update that view too
      final currentState = state;
      if (currentState is TasksLoaded) {
        final shouldAppear = event.task.date != null &&
            event.task.date.year == currentState.selectedDate.year &&
            event.task.date.month == currentState.selectedDate.month &&
            event.task.date.day == currentState.selectedDate.day;

        List<Task> updatedTasks;
        if (shouldAppear) {
          // Check if task already exists in current view
          final viewIndex = currentState.tasks.indexWhere((t) => t.id == event.task.id);
          if (viewIndex >= 0) {
            updatedTasks = List<Task>.from(currentState.tasks);
            updatedTasks[viewIndex] = event.task;
          } else {
            updatedTasks = List<Task>.from(currentState.tasks)..add(event.task);
          }
        } else {
          updatedTasks = currentState.tasks;
        }

        emit(TasksLoaded(updatedTasks, currentState.selectedDate));
      }
    } catch (e, stackTrace) {
      ErrorHandler.logError(
        'Failed to add task',
        e,
        stackTrace,
        'TaskBloc._onAddTask',
      );
      emit(TasksError(ErrorHandler.getDisplayMessage(e)));
    }
  }

  void _onUpdateTask(
    UpdateTask event,
    Emitter<TaskState> emit,
  ) {
    final currentState = state;
    if (currentState is TasksLoaded) {
      try {
        // Create a new list with the updated task
        final updatedTasks = currentState.tasks.map((task) {
          return task.id == event.task.id ? event.task : task;
        }).toList();

        // Update the task in the mock data source
        final index = _mockTasks.indexWhere((task) => task.id == event.task.id);
        if (index != -1) {
          _mockTasks[index] = event.task;
        } else {
          // If task doesn't exist in mock data, add it
          _mockTasks.add(event.task);
        }

        // Filter tasks if the date has changed
        final filteredTasks = updatedTasks.where((task) {
          return task.date.year == currentState.selectedDate.year &&
              task.date.month == currentState.selectedDate.month &&
              task.date.day == currentState.selectedDate.day;
        }).toList();

        emit(TasksLoaded(filteredTasks, currentState.selectedDate));
      } catch (e, stackTrace) {
        ErrorHandler.logError(
          'Failed to update task',
          e,
          stackTrace,
          'TaskBloc._onUpdateTask',
        );
        emit(TasksError(ErrorHandler.getDisplayMessage(e)));
      }
    }
  }

  void _onDeleteTask(
    DeleteTask event,
    Emitter<TaskState> emit,
  ) {
    final currentState = state;
    if (currentState is TasksLoaded) {
      try {
        // Remove the task with the specified ID
        final updatedTasks = currentState.tasks
            .where((task) => task.id != event.taskId)
            .toList();
        // Also remove from the mock data source
        _mockTasks.removeWhere((task) => task.id == event.taskId);
        emit(TasksLoaded(updatedTasks, currentState.selectedDate));
      } catch (e, stackTrace) {
        ErrorHandler.logError(
          'Failed to delete task',
          e,
          stackTrace,
          'TaskBloc._onDeleteTask',
        );
        emit(TasksError(ErrorHandler.getDisplayMessage(e)));
      }
    }
  }

  void _onToggleTaskCompletion(
    ToggleTaskCompletion event,
    Emitter<TaskState> emit,
  ) {
    final currentState = state;
    if (currentState is TasksLoaded) {
      try {
        // Find the task to toggle in the current state
        final updatedTasks = currentState.tasks.map((task) {
          if (task.id == event.taskId) {
            return task.copyWith(isCompleted: !task.isCompleted);
          }
          return task;
        }).toList();

        // Update the task in the mock data source as well
        final index = _mockTasks.indexWhere((task) => task.id == event.taskId);
        if (index != -1) {
          final task = _mockTasks[index];
          _mockTasks[index] = task.copyWith(isCompleted: !task.isCompleted);
        }

        emit(TasksLoaded(updatedTasks, currentState.selectedDate));
      } catch (e, stackTrace) {
        ErrorHandler.logError(
          'Failed to toggle task completion',
          e,
          stackTrace,
          'TaskBloc._onToggleTaskCompletion',
        );
        emit(TasksError(ErrorHandler.getDisplayMessage(e)));
      }
    }
  }
}
