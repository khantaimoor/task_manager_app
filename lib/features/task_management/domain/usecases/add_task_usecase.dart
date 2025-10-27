import '../repositories/task_repository.dart';
import '../entities/task.dart';

class AddTaskUseCase {
  final TaskRepository repository;
  const AddTaskUseCase(this.repository);

  Future<void> call(Task task) => repository.addTask(task);
}