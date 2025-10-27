import 'package:flutter/foundation.dart';

class AppConfig {
  static const String appName = 'Task Manager Pro';
  static const String version = '1.0.0';

  static bool get isProduction => kReleaseMode;
  static String get environment => isProduction ? 'production' : 'development';

  // Placeholder for future backend integration
  static const String apiBaseUrl = '';
}