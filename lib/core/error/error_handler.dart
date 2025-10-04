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
      return 'An error occurred: ${error.toString()}';
    } else {
      return 'An unexpected error occurred';
    }
  }

  /// Show error dialog to user
  static void showErrorDialog(
    BuildContext context,
    String title,
    String message, {
    VoidCallback? onRetry,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          if (onRetry != null)
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onRetry();
              },
              child: const Text('Retry'),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Show error snackbar
  static void showErrorSnackBar(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 4),
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: duration,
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

  /// Validate task input data
  static void validateTask(dynamic task) {
    if (task == null) {
      throw ArgumentError('Task cannot be null');
    }
    
    // Use reflection-like approach to check properties
    try {
      final id = task.id;
      final title = task.title;
      
      if (id == null || id.isEmpty) {
        throw ArgumentError('Task ID cannot be null or empty');
      }
      if (title == null || title.isEmpty) {
        throw ArgumentError('Task title cannot be null or empty');
      }
    } catch (e) {
      throw ArgumentError('Invalid task structure: $e');
    }
  }

  /// Validate date input
  static void validateDate(DateTime? date, [String? fieldName]) {
    if (date == null) {
      throw ArgumentError('${fieldName ?? 'Date'} cannot be null');
    }
  }

  /// Validate string input
  static void validateString(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      throw ArgumentError('$fieldName cannot be null or empty');
    }
  }
}