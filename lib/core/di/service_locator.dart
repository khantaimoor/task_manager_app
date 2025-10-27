import 'package:get_it/get_it.dart';

import '../../features/task_management/domain/repositories/task_repository.dart';
import '../../features/task_management/data/repositories/in_memory_task_repository.dart';
import '../../features/task_management/domain/usecases/load_tasks_usecase.dart';
import '../../features/task_management/domain/usecases/add_task_usecase.dart';
import '../../features/task_management/domain/usecases/update_task_usecase.dart';
import '../../features/task_management/domain/usecases/delete_task_usecase.dart';
import '../../features/task_management/domain/usecases/toggle_task_completion_usecase.dart';
import '../../features/task_management/domain/usecases/get_task_by_id_usecase.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/data/repositories/mock_auth_repository.dart';
import '../../features/auth/domain/usecases/sign_in_with_google_usecase.dart';
import '../../features/auth/domain/usecases/sign_in_with_apple_usecase.dart';
import '../../features/auth/domain/usecases/sign_in_with_email_usecase.dart';
import '../../features/auth/domain/usecases/sign_out_usecase.dart';

final GetIt getIt = GetIt.instance;

void setupLocator() {
  // Repositories
  getIt.registerLazySingleton<TaskRepository>(() => InMemoryTaskRepository());
  getIt.registerLazySingleton<AuthRepository>(() => MockAuthRepository());

  // Usecases for Task feature
  getIt.registerFactory<LoadTasksUseCase>(() => LoadTasksUseCase(getIt()));
  getIt.registerFactory<AddTaskUseCase>(() => AddTaskUseCase(getIt()));
  getIt.registerFactory<UpdateTaskUseCase>(() => UpdateTaskUseCase(getIt()));
  getIt.registerFactory<DeleteTaskUseCase>(() => DeleteTaskUseCase(getIt()));
  getIt.registerFactory<ToggleTaskCompletionUseCase>(() => ToggleTaskCompletionUseCase(getIt()));
  getIt.registerFactory<GetTaskByIdUseCase>(() => GetTaskByIdUseCase(getIt()));

  // Usecases for Auth feature
  getIt.registerFactory<SignInWithGoogleUseCase>(() => SignInWithGoogleUseCase(getIt()));
  getIt.registerFactory<SignInWithAppleUseCase>(() => SignInWithAppleUseCase(getIt()));
  getIt.registerFactory<SignInWithEmailUseCase>(() => SignInWithEmailUseCase(getIt()));
  getIt.registerFactory<SignOutUseCase>(() => SignOutUseCase(getIt()));
}