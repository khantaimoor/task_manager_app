import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:async';
import 'core/utils/logger.dart';

import 'core/theme/platform_theme.dart';
import 'core/di/service_locator.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/education/presentation/cubit/education_cubit.dart';
import 'features/education/presentation/pages/education_level_page.dart';
import 'features/task_management/presentation/cubit/task_cubit.dart';

import 'features/task_management/presentation/pages/home_page.dart';

import 'features/task_management/domain/usecases/load_tasks_usecase.dart';
import 'features/task_management/domain/usecases/add_task_usecase.dart';
import 'features/task_management/domain/usecases/update_task_usecase.dart';
import 'features/task_management/domain/usecases/delete_task_usecase.dart';
import 'features/task_management/domain/usecases/toggle_task_completion_usecase.dart';
import 'features/task_management/domain/usecases/get_task_by_id_usecase.dart';
import 'features/auth/domain/usecases/sign_in_with_google_usecase.dart';
import 'features/auth/domain/usecases/sign_in_with_apple_usecase.dart';
import 'features/auth/domain/usecases/sign_in_with_email_usecase.dart';
import 'features/auth/domain/usecases/sign_out_usecase.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize service locator
  setupLocator();

  // Set up global error handling
  FlutterError.onError = (FlutterErrorDetails details) {
    Logger.logFlutterError(details.exception, details.stack);
  };

  runZonedGuarded(
    () => runApp(const MyApp()),
    (error, stackTrace) {
      Logger.logUncaught(error, stackTrace);
    },
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (context) => AuthCubit(
            getIt<SignInWithGoogleUseCase>(),
            getIt<SignInWithAppleUseCase>(),
            getIt<SignInWithEmailUseCase>(),
            getIt<SignOutUseCase>(),
          ),
        ),
        BlocProvider<EducationCubit>(
          create: (context) => EducationCubit(),
        ),
        BlocProvider<TaskCubit>(
          create: (context) => TaskCubit(
            getIt<LoadTasksUseCase>(),
            getIt<AddTaskUseCase>(),
            getIt<UpdateTaskUseCase>(),
            getIt<DeleteTaskUseCase>(),
            getIt<ToggleTaskCompletionUseCase>(),
            getIt<GetTaskByIdUseCase>(),
          )..loadTasks(DateTime.now()),
        ),
      ],
      child: MaterialApp(
        title: 'Task Manager',
        debugShowCheckedModeBanner: false,
        theme: PlatformTheme.getThemeData().copyWith(
          textTheme: GoogleFonts.poppinsTextTheme(
            PlatformTheme.getThemeData().textTheme,
          ),
        ),
        // For demo purposes, start with the login page directly
        home: const LoginPage()
            .animate()
            .fadeIn(duration: const Duration(milliseconds: 300)),
        routes: {
          '/login': (context) => const LoginPage(),
          '/education': (context) => const EducationLevelPage(),
          '/home': (context) => const HomePage(),
        },
      ),
    );
  }
}
