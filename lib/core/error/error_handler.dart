import 'dart:developer' as developer;
import 'package:flutter/material.dart';

/// Centralized error handling utility class
class ErrorHandler {
  static const String _loggerName = 'TaskManager';

  /// Log an error with context information
  static void logError(
    String message,
    dynamic error, [
    StackTrace? stackTrace,
    String? context,
  ]) {
    developer.log(
      context != null ? '$context: $message' : message,
      name: _loggerName,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Handle and format error messages for user display
  static String getDisplayMessage(dynamic error) {
    if (error is ArgumentError) {
      return 'Invalid input: ${error.message}';
    } else if (error is StateError) {
      return 'Application state error: ${error.message}';
    } else if (error is FormatException) {
      return 'Data format error: ${error.message}';
    } else if (error is Exception) {
      return error.toString().replaceAll('Exception: ', '');
    } else {
      return 'An unexpected error occurred';
    }
  }

  /// Show error in UI using SnackBar
  static void showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.red[700],
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'Dismiss',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  /// Show success message in UI using SnackBar
  static void showSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.green[700],
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Validate task input data
  static void validateTask(dynamic task) {
    if (task == null) {
      throw ArgumentError('Task cannot be null');
    }

    try {
      // Required fields
      if (task.id == null || task.id.isEmpty) {
        throw ArgumentError('Task ID cannot be null or empty');
      }
      if (task.title == null || task.title.isEmpty) {
        throw ArgumentError('Task title cannot be null or empty');
      }
      if (task.date == null) {
        throw ArgumentError('Task date cannot be null');
      }
      if (task.startTime == null || task.startTime.isEmpty) {
        throw ArgumentError('Task start time cannot be null or empty');
      }
      if (task.endTime == null || task.endTime.isEmpty) {
        throw ArgumentError('Task end time cannot be null or empty');
      }

      // Optional fields with defaults
      if (task.description == null) {
        throw ArgumentError('Task description cannot be null');
      }
      if (task.priority == null || task.priority.isEmpty) {
        throw ArgumentError('Task priority cannot be null or empty');
      }
      if (task.category == null || task.category.isEmpty) {
        throw ArgumentError('Task category cannot be null or empty');
      }

      // Validate date is not in the past
      final now = DateTime.now();
      final taskDate = DateTime(task.date.year, task.date.month, task.date.day);
      final today = DateTime(now.year, now.month, now.day);
      if (taskDate.isBefore(today)) {
        throw ArgumentError('Task date cannot be in the past');
      }
    } catch (e) {
      throw ArgumentError(e.toString().replaceAll('Exception: ', ''));
    }
  }

  /// Validate date input
  static void validateDate(DateTime? date, [String? fieldName]) {
    if (date == null) {
      throw ArgumentError('${fieldName ?? 'Date'} cannot be null');
    }

    final now = DateTime.now();
    if (date.isBefore(DateTime(now.year, now.month, now.day))) {
      throw ArgumentError('${fieldName ?? 'Date'} cannot be in the past');
    }
  }

  /// Validate string input with custom validation
  static void validateString(
    String? value,
    String fieldName, {
    bool allowEmpty = false,
    int? minLength,
    int? maxLength,
    Pattern? pattern,
    String? patternErrorMessage,
  }) {
    if (value == null) {
      throw ArgumentError('$fieldName cannot be null');
    }

    if (!allowEmpty && value.isEmpty) {
      throw ArgumentError('$fieldName cannot be empty');
    }

    if (minLength != null && value.length < minLength) {
      throw ArgumentError('$fieldName must be at least $minLength characters');
    }

    if (maxLength != null && value.length > maxLength) {
      throw ArgumentError('$fieldName cannot exceed $maxLength characters');
    }

    if (pattern != null && !RegExp(pattern.toString()).hasMatch(value)) {
      throw ArgumentError(
          patternErrorMessage ?? '$fieldName has an invalid format');
    }
  }
}
