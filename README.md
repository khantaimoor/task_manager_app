# Task Manager App

A modern Flutter application for managing tasks with a clean architecture, dependency injection, and feature-first organization.

## Architecture Overview

- Feature-first folders under `lib/features` (e.g., `task_management`, `auth`, `scanner`).
- Shared core utilities under `lib/core`:
  - `core/di/service_locator.dart` for dependency injection using GetIt.
  - `core/config/app_config.dart` for environment and app settings.
  - `core/utils/logger.dart` for centralized logging.
  - `core/error/error_handler.dart` for validation and user-facing error messages.
  - `core/theme/` for app and platform theme helpers.
- Repositories and Use Cases decouple UI/Bloc from data sources.

## Dependency Injection

GetIt provides a lightweight service locator:
- Repositories:
  - `TaskRepository` → `InMemoryTaskRepository`
  - `AuthRepository` → `MockAuthRepository`
- Use Cases (Task feature):
  - `LoadTasksUseCase`, `AddTaskUseCase`, `UpdateTaskUseCase`, `DeleteTaskUseCase`, `ToggleTaskCompletionUseCase`

Initialized in `main.dart` via `setupLocator()`.

## State Management

- `flutter_bloc` manages feature state:
  - `TaskBloc` loads, adds, updates, deletes, and toggles tasks via `TaskRepository`.
  - `AuthBloc` signs in/out via `AuthRepository` (Google, Apple, Email).

## Logging & Error Handling

- Use `Logger` for info/debug/error logs and global error reporting.
- `ErrorHandler` centralizes validation and user-friendly messages.

## Getting Started

1. Ensure Flutter SDK is installed and configured.
2. Run the app:
   - `flutter pub get`
   - `flutter run`
3. The app starts at the login page, then navigates to education flow and home.

## Tests

- The default sample test has been removed. Add targeted unit/widget tests aligned with features and repositories.

## Production Notes

- Data layer currently uses in-memory/mock repositories. Replace with real implementations (e.g., REST/GraphQL/Firebase) behind repository interfaces.
- Keep UI and business logic decoupled via use cases and repositories.
- Do not import `core/` from features except via intended contracts to maintain separation of concerns.

## Project Structure

- `lib/core/` shared utilities, DI, config, error handling, theme, and helpers.
- `lib/features/auth/` authentication domain/data/presentation.
- `lib/features/task_management/` tasks domain/data/presentation.
- `lib/features/scanner/` QR/Barcode scanner page.
- `lib/main.dart` app entry and providers.
