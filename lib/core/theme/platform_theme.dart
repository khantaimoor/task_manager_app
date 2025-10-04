import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../utils/platform_utils.dart';
import 'app_theme.dart';

/// Platform-specific theme configurations
class PlatformTheme {
  PlatformTheme._();

  /// Get platform-specific theme data
  static ThemeData getThemeData() {
    if (PlatformUtils.isIOS) {
      return _getIOSTheme();
    } else if (PlatformUtils.isAndroid) {
      return _getAndroidTheme();
    } else {
      return _getWebDesktopTheme();
    }
  }

  /// iOS-specific theme
  static ThemeData _getIOSTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppTheme.primaryColor,
        brightness: Brightness.light,
      ),
      primaryColor: AppTheme.primaryColor,
      scaffoldBackgroundColor: AppTheme.backgroundColor,
      fontFamily: 'SF Pro Display', // iOS system font
      
      // iOS-style app bar
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.primaryTextColor,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppTheme.primaryTextColor,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),

      // iOS-style cards
      cardTheme: CardTheme(
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PlatformUtils.getBorderRadius()),
        ),
        color: Colors.white,
      ),

      // iOS-style buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PlatformUtils.getBorderRadius()),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      ),

      // iOS-style input decoration
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PlatformUtils.getBorderRadius()),
          borderSide: const BorderSide(color: Colors.grey, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PlatformUtils.getBorderRadius()),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PlatformUtils.getBorderRadius()),
          borderSide: const BorderSide(color: Colors.blue, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),

      // iOS-style page transitions
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          TargetPlatform.iOS: PlatformUtils.getPageTransition(),
        },
      ),

      // iOS-style text selection
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppTheme.primaryColor,
        selectionColor: AppTheme.primaryColor.withValues(alpha: 0.3),
        selectionHandleColor: AppTheme.primaryColor,
      ),
    );
  }

  /// Android-specific theme
  static ThemeData _getAndroidTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppTheme.primaryColor,
        brightness: Brightness.light,
      ),
      primaryColor: AppTheme.primaryColor,
      scaffoldBackgroundColor: AppTheme.backgroundColor,
      fontFamily: 'Roboto', // Android system font
      
      // Material Design app bar
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.primaryTextColor,
        elevation: PlatformUtils.getElevation(),
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppTheme.primaryTextColor,
          fontSize: 20,
          fontWeight: FontWeight.w500,
        ),
      ),

      // Material Design cards
      cardTheme: CardTheme(
        elevation: PlatformUtils.getElevation(),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PlatformUtils.getBorderRadius()),
        ),
        color: Colors.white,
      ),

      // Material Design buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: PlatformUtils.getElevation(),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PlatformUtils.getBorderRadius()),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      ),

      // Material Design input decoration
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PlatformUtils.getBorderRadius()),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PlatformUtils.getBorderRadius()),
          borderSide: BorderSide(color: Colors.grey.shade400, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PlatformUtils.getBorderRadius()),
          borderSide: const BorderSide(color: Colors.blue, width: 2),
        ),
      ),

      // Material Design page transitions
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PlatformUtils.getPageTransition(),
        },
      ),

      // Material Design text selection
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppTheme.primaryColor,
        selectionColor: AppTheme.primaryColor.withValues(alpha: 0.4),
        selectionHandleColor: AppTheme.primaryColor,
      ),
    );
  }

  /// Web/Desktop-specific theme
  static ThemeData _getWebDesktopTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppTheme.primaryColor,
        brightness: Brightness.light,
      ),
      primaryColor: AppTheme.primaryColor,
      scaffoldBackgroundColor: AppTheme.backgroundColor,
      fontFamily: 'Inter', // Modern web font
      
      // Web/Desktop app bar
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.primaryTextColor,
        elevation: PlatformUtils.getElevation(),
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppTheme.primaryTextColor,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),

      // Web/Desktop cards
      cardTheme: CardTheme(
        elevation: PlatformUtils.getElevation(),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PlatformUtils.getBorderRadius()),
        ),
        color: Colors.white,
      ),

      // Web/Desktop buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: PlatformUtils.getElevation(),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PlatformUtils.getBorderRadius()),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        ),
      ),

      // Web/Desktop input decoration
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PlatformUtils.getBorderRadius()),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PlatformUtils.getBorderRadius()),
          borderSide: BorderSide(color: Colors.grey.shade400, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PlatformUtils.getBorderRadius()),
          borderSide: const BorderSide(color: Colors.blue, width: 2),
        ),
      ),

      // Web/Desktop page transitions
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          TargetPlatform.linux: PlatformUtils.getPageTransition(),
          TargetPlatform.macOS: PlatformUtils.getPageTransition(),
          TargetPlatform.windows: PlatformUtils.getPageTransition(),
        },
      ),

      // Web/Desktop text selection
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppTheme.primaryColor,
        selectionColor: AppTheme.primaryColor.withValues(alpha: 0.3),
        selectionHandleColor: AppTheme.primaryColor,
      ),
    );
  }

  /// Get platform-specific Cupertino theme for iOS
  static CupertinoThemeData getCupertinoTheme() {
    return CupertinoThemeData(
      primaryColor: AppTheme.primaryColor,
      scaffoldBackgroundColor: AppTheme.backgroundColor,
      textTheme: CupertinoTextThemeData(
        primaryColor: AppTheme.primaryTextColor,
      ),
    );
  }
}