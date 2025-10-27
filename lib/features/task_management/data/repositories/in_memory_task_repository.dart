import 'dart:collection';
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';

/// Simple in-memory implementation to support development and testing.
class InMemoryTaskRepository implements TaskRepository {
  final List<Task> _tasks = [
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
      description: "Write literature analysis on Shakespeare's Hamlet",
      date: DateTime.now().add(const Duration(days: 2)),
      startTime: '2:00 PM',
      endTime: '4:00 PM',
      isCompleted: true,
      priority: 'medium',
      category: 'English',
    ),
  ];

  @override
  Future<void> addTask(Task task) async {
    _tasks.add(task);
  }

  @override
  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
  }

  @override
  Future<List<Task>> getAllTasks() async {
    return UnmodifiableListView(_tasks);
  }

  @override
  Future<Task?> getTaskById(String id) async {
    try {
      return _tasks.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> toggleTaskCompletion(String id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      _tasks[index] = _tasks[index].copyWith(
        isCompleted: !_tasks[index].isCompleted,
      );
    }
  }

  @override
  Future<void> updateTask(Task task) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
    }
  }
}