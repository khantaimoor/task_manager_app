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
      description:
          'Create a unique emotional story that describes better than words',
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
      description: 'Solve calculus problems from chapter 3',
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
      description: 'Practice geometric constructions and proofs',
      date: DateTime.now().add(const Duration(days: 1)),
      startTime: '2:00 PM',
      endTime: '3:30 PM',
      isCompleted: false,
      priority: 'low',
      category: 'Geometry',
    ),
    Task(
      id: '4',
      title: 'English Essay',
      description: 'Write literature analysis on Shakespeare\'s Hamlet',
      date: DateTime.now().add(const Duration(days: 2)),
      startTime: '2:00 PM',
      endTime: '4:00 PM',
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

  Future<void> _onLoadTasks(
    LoadTasks event,
    Emitter<TaskState> emit,
  ) async {
    emit(TasksLoading());
    try {
      // Validate input date
      ErrorHandler.validateDate(event.date, 'Selected date');

      // Filter tasks for today and upcoming days (next 7 days)
      final today = DateTime.now();
      final endDate = today.add(const Duration(days: 7));

      final tasksForPeriod = _mockTasks.where((task) {
        final taskDate =
            DateTime(task.date.year, task.date.month, task.date.day);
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

  Future<void> _onAddTask(
    AddTask event,
    Emitter<TaskState> emit,
  ) async {
    try {
      ErrorHandler.validateTask(event.task);

      if (_mockTasks.any((t) => t.id == event.task.id)) {
        throw StateError('A task with this ID already exists');
      }

      _mockTasks.add(event.task);

      final currentState = state;
      if (currentState is TasksLoaded) {
        final shouldAppear =
            isSameDay(event.task.date, currentState.selectedDate);

        if (shouldAppear) {
          final updatedTasks = List<Task>.from(currentState.tasks)
            ..add(event.task);
          emit(TasksLoaded(updatedTasks, currentState.selectedDate));
        }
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

  Future<void> _onUpdateTask(
    UpdateTask event,
    Emitter<TaskState> emit,
  ) async {
    try {
      ErrorHandler.validateTask(event.task);

      final index = _mockTasks.indexWhere((task) => task.id == event.task.id);
      if (index == -1) {
        throw StateError('Task not found');
      }

      _mockTasks[index] = event.task;

      final currentState = state;
      if (currentState is TasksLoaded) {
        final updatedTasks = currentState.tasks.map((task) {
          return task.id == event.task.id ? event.task : task;
        }).toList();

        // Filter out tasks that don't belong to the selected date
        final filteredTasks = updatedTasks
            .where((task) => isSameDay(task.date, currentState.selectedDate))
            .toList();

        emit(TasksLoaded(filteredTasks, currentState.selectedDate));
      }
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

  Future<void> _onDeleteTask(
    DeleteTask event,
    Emitter<TaskState> emit,
  ) async {
    try {
      ErrorHandler.validateString(event.taskId, 'Task ID');

      _mockTasks.removeWhere((task) => task.id == event.taskId);

      final currentState = state;
      if (currentState is TasksLoaded) {
        final updatedTasks = currentState.tasks
            .where((task) => task.id != event.taskId)
            .toList();

        emit(TasksLoaded(updatedTasks, currentState.selectedDate));
      }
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

  Future<void> _onToggleTaskCompletion(
    ToggleTaskCompletion event,
    Emitter<TaskState> emit,
  ) async {
    try {
      ErrorHandler.validateString(event.taskId, 'Task ID');

      final index = _mockTasks.indexWhere((task) => task.id == event.taskId);
      if (index == -1) {
        throw StateError('Task not found');
      }

      final updatedTask = _mockTasks[index]
          .copyWith(isCompleted: !_mockTasks[index].isCompleted);
      _mockTasks[index] = updatedTask;

      final currentState = state;
      if (currentState is TasksLoaded) {
        final updatedTasks = currentState.tasks.map((task) {
          return task.id == event.taskId ? updatedTask : task;
        }).toList();

        emit(TasksLoaded(updatedTasks, currentState.selectedDate));
      }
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

  bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}
