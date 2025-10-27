import 'dart:developer' as developer;
import '../config/app_config.dart';

class Logger {
  static const String _defaultTag = 'TaskManager';

  static void d(String message, {String tag = _defaultTag}) {
    if (!AppConfig.isProduction) {
      developer.log(message, name: tag);
     
    }
  }

  static void i(String message, {String tag = _defaultTag}) {
    developer.log(message, name: tag);
  }

  static void w(String message, {Object? error, StackTrace? stackTrace, String tag = _defaultTag}) {
    developer.log(message, name: tag, error: error, stackTrace: stackTrace);
  }

  static void e(String message, {Object? error, StackTrace? stackTrace, String tag = _defaultTag}) {
    developer.log(message, name: tag, error: error, stackTrace: stackTrace);
  }

  static void logFlutterError(Object exception, StackTrace? stackTrace) {
    e('Flutter Error: $exception', error: exception, stackTrace: stackTrace);
  }

  static void logUncaught(Object error, StackTrace stackTrace) {
    e('Uncaught Error: $error', error: error, stackTrace: stackTrace);
  }
}