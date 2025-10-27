import '../repositories/task_repository.dart';

class ToggleTaskCompletionUseCase {
  final TaskRepository repository;
  const ToggleTaskCompletionUseCase(this.repository);

  Future<void> call(String id) => repository.toggleTaskCompletion(id);
}