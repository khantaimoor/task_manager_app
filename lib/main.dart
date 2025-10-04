import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:async';
import 'dart:developer' as developer;

import 'core/theme/app_theme.dart';
import 'core/theme/platform_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/education/presentation/bloc/education_bloc.dart';
import 'features/education/presentation/pages/education_level_page.dart';
import 'features/task_management/presentation/bloc/task_bloc.dart';
import 'features/task_management/presentation/pages/home_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set up global error handling
  FlutterError.onError = (FlutterErrorDetails details) {
    developer.log(
      'Flutter Error: ${details.exception}',
      name: 'TaskManager',
      error: details.exception,
      stackTrace: details.stack,
    );
  };

  runZonedGuarded(
    () => runApp(const MyApp()),
    (error, stackTrace) {
      developer.log(
        'Uncaught Error: $error',
        name: 'TaskManager',
        error: error,
        stackTrace: stackTrace,
      );
    },
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc(),
        ),
        BlocProvider<EducationBloc>(
          create: (context) => EducationBloc(),
        ),
        BlocProvider<TaskBloc>(
          create: (context) => TaskBloc()..add(LoadTasks(DateTime.now())),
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
