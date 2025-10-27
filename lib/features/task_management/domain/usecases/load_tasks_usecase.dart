import '../repositories/task_repository.dart';
import '../entities/task.dart';

class LoadTasksUseCase {
  final TaskRepository repository;
  const LoadTasksUseCase(this.repository);

  Future<List<Task>> call() => repository.getAllTasks();
}