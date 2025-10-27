import '../repositories/task_repository.dart';
import '../entities/task.dart';

class GetTaskByIdUseCase {
  final TaskRepository repository;
  const GetTaskByIdUseCase(this.repository);

  Future<Task?> call(String id) => repository.getTaskById(id);
}