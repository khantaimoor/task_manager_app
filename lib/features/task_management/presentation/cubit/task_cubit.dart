import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_handler.dart';
import '../../domain/entities/task.dart';
import '../../domain/usecases/load_tasks_usecase.dart';
import '../../domain/usecases/add_task_usecase.dart';
import '../../domain/usecases/update_task_usecase.dart';
import '../../domain/usecases/delete_task_usecase.dart';
import '../../domain/usecases/toggle_task_completion_usecase.dart';
import '../../domain/usecases/get_task_by_id_usecase.dart';
import 'task_state.dart';

class TaskCubit extends Cubit<TaskState> {
  final LoadTasksUseCase _loadTasksUseCase;
  final AddTaskUseCase _addTaskUseCase;
  final UpdateTaskUseCase _updateTaskUseCase;
  final DeleteTaskUseCase _deleteTaskUseCase;
  final ToggleTaskCompletionUseCase _toggleTaskCompletionUseCase;
  final GetTaskByIdUseCase _getTaskByIdUseCase;

  TaskCubit(
    this._loadTasksUseCase,
    this._addTaskUseCase,
    this._updateTaskUseCase,
    this._deleteTaskUseCase,
    this._toggleTaskCompletionUseCase,
    this._getTaskByIdUseCase,
  ) : super(TaskInitial());

  Future<void> loadTasks(DateTime selectedDate) async {
    emit(TasksLoading());
    try {
      ErrorHandler.validateDate(selectedDate, 'Selected date');

      final allTasks = await _loadTasksUseCase();
      final today = DateTime.now();
      final endDate = today.add(const Duration(days: 7));

      final tasksForPeriod = allTasks.where((task) {
        final taskDate = DateTime(task.date.year, task.date.month, task.date.day);
        final todayDate = DateTime(today.year, today.month, today.day);
        final endDateOnly = DateTime(endDate.year, endDate.month, endDate.day);

        return taskDate.isAtSameMomentAs(todayDate) ||
            (taskDate.isAfter(todayDate) && taskDate.isBefore(endDateOnly));
      }).toList();

      emit(TasksLoaded(tasksForPeriod, selectedDate));
    } catch (e, stackTrace) {
      ErrorHandler.logError('Failed to load tasks', e, stackTrace, 'TaskCubit.loadTasks');
      emit(TasksError(ErrorHandler.getDisplayMessage(e)));
    }
  }

  Future<void> addTask(Task task) async {
    try {
      ErrorHandler.validateTask(task);

      final existing = await _getTaskByIdUseCase(task.id);
      if (existing != null) {
        throw StateError('A task with this ID already exists');
      }

      await _addTaskUseCase(task);

      final currentState = state;
      if (currentState is TasksLoaded) {
        final shouldAppear = _isSameDay(task.date, currentState.selectedDate);
        if (shouldAppear) {
          final updatedTasks = List<Task>.from(currentState.tasks)..add(task);
          emit(TasksLoaded(updatedTasks, currentState.selectedDate));
        }
      }
    } catch (e, stackTrace) {
      ErrorHandler.logError('Failed to add task', e, stackTrace, 'TaskCubit.addTask');
      emit(TasksError(ErrorHandler.getDisplayMessage(e)));
    }
  }

  Future<void> updateTask(Task task) async {
    try {
      ErrorHandler.validateTask(task);

      final existing = await _getTaskByIdUseCase(task.id);
      if (existing == null) {
        throw StateError('Task not found');
      }

      await _updateTaskUseCase(task);

      final currentState = state;
      if (currentState is TasksLoaded) {
        final updatedTasks = currentState.tasks.map((t) => t.id == task.id ? task : t).toList();
        final filteredTasks = updatedTasks
            .where((t) => _isSameDay(t.date, currentState.selectedDate))
            .toList();
        emit(TasksLoaded(filteredTasks, currentState.selectedDate));
      }
    } catch (e, stackTrace) {
      ErrorHandler.logError('Failed to update task', e, stackTrace, 'TaskCubit.updateTask');
      emit(TasksError(ErrorHandler.getDisplayMessage(e)));
    }
  }

  Future<void> deleteTask(String taskId) async {
    try {
      ErrorHandler.validateString(taskId, 'Task ID');

      await _deleteTaskUseCase(taskId);

      final currentState = state;
      if (currentState is TasksLoaded) {
        final updatedTasks = currentState.tasks.where((t) => t.id != taskId).toList();
        emit(TasksLoaded(updatedTasks, currentState.selectedDate));
      }
    } catch (e, stackTrace) {
      ErrorHandler.logError('Failed to delete task', e, stackTrace, 'TaskCubit.deleteTask');
      emit(TasksError(ErrorHandler.getDisplayMessage(e)));
    }
  }

  Future<void> toggleTaskCompletion(String taskId) async {
    try {
      ErrorHandler.validateString(taskId, 'Task ID');

      await _toggleTaskCompletionUseCase(taskId);

      final currentState = state;
      if (currentState is TasksLoaded) {
        final updatedTasks = currentState.tasks.map((t) {
          if (t.id == taskId) {
            return t.copyWith(isCompleted: !t.isCompleted);
          }
          return t;
        }).toList();
        emit(TasksLoaded(updatedTasks, currentState.selectedDate));
      }
    } catch (e, stackTrace) {
      ErrorHandler.logError('Failed to toggle task completion', e, stackTrace, 'TaskCubit.toggleTaskCompletion');
      emit(TasksError(ErrorHandler.getDisplayMessage(e)));
    }
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}