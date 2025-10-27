import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Utility class for platform-specific adaptations and optimizations
class PlatformUtils {
  PlatformUtils._();

  /// Check if running on iOS
  static bool get isIOS => !kIsWeb && Platform.isIOS;

  /// Check if running on Android
  static bool get isAndroid => !kIsWeb && Platform.isAndroid;

  /// Check if running on Web
  static bool get isWeb => kIsWeb;

  /// Check if running on Desktop (Windows, macOS, Linux)
  static bool get isDesktop =>
      !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

  /// Check if running on Mobile (iOS or Android)
  static bool get isMobile => isIOS || isAndroid;

  /// Get platform-specific app bar height
  static double getAppBarHeight(BuildContext context) {
    if (isIOS) {
      return 44.0; // iOS standard navigation bar height
    } else if (isAndroid) {
      return 56.0; // Android standard app bar height
    } else {
      return 56.0; // Default for web/desktop
    }
  }

  /// Get platform-specific status bar height
  static double getStatusBarHeight(BuildContext context) {
    return MediaQuery.of(context).padding.top;
  }

  /// Get platform-specific bottom safe area
  static double getBottomSafeArea(BuildContext context) {
    return MediaQuery.of(context).padding.bottom;
  }

  /// Get platform-specific navigation bar height
  static double getNavigationBarHeight(BuildContext context) {
    if (isIOS) {
      return 83.0 + getBottomSafeArea(context); // iOS tab bar + safe area
    } else if (isAndroid) {
      return 80.0; // Android bottom navigation
    } else {
      return 80.0; // Default for web/desktop
    }
  }

  /// Get platform-specific border radius
  static double getBorderRadius() {
    if (isIOS) {
      return 12.0; // iOS prefers smaller radius
    } else if (isAndroid) {
      return 16.0; // Android Material Design
    } else {
      return 8.0; // Web/Desktop
    }
  }

  /// Get platform-specific elevation
  static double getElevation() {
    if (isIOS) {
      return 1.0; // iOS prefers subtle shadows
    } else if (isAndroid) {
      return 4.0; // Android Material Design
    } else {
      return 2.0; // Web/Desktop
    }
  }

  /// Get platform-specific haptic feedback
  static void provideFeedback(HapticFeedbackType type) {
    if (isMobile) {
      switch (type) {
        case HapticFeedbackType.light:
          HapticFeedback.lightImpact();
          break;
        case HapticFeedbackType.medium:
          HapticFeedback.mediumImpact();
          break;
        case HapticFeedbackType.heavy:
          HapticFeedback.heavyImpact();
          break;
        case HapticFeedbackType.selection:
          HapticFeedback.selectionClick();
          break;
      }
    }
  }

  /// Get platform-specific scroll physics
  static ScrollPhysics getScrollPhysics() {
    if (isIOS) {
      return const BouncingScrollPhysics();
    } else if (isAndroid) {
      return const ClampingScrollPhysics();
    } else {
      return const ClampingScrollPhysics();
    }
  }

  /// Get platform-specific page transition
  static PageTransitionsBuilder getPageTransition() {
    if (isIOS) {
      return const CupertinoPageTransitionsBuilder();
    } else if (isAndroid) {
      return const FadeUpwardsPageTransitionsBuilder();
    } else {
      return const FadeUpwardsPageTransitionsBuilder();
    }
  }

  /// Get platform-specific button style
  static ButtonStyle getPrimaryButtonStyle(BuildContext context) {
    if (isIOS) {
      return ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(getBorderRadius()),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      );
    } else if (isAndroid) {
      return ElevatedButton.styleFrom(
        elevation: getElevation(),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(getBorderRadius()),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      );
    } else {
      return ElevatedButton.styleFrom(
        elevation: getElevation(),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(getBorderRadius()),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      );
    }
  }

  /// Get platform-specific card style
  static BoxDecoration getCardDecoration(BuildContext context,
      {Color? borderColor}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(getBorderRadius()),
      border:
          borderColor != null ? Border.all(color: borderColor, width: 1) : null,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isIOS ? 0.1 : 0.15),
          blurRadius: getElevation() * 2,
          offset: Offset(0, getElevation() / 2),
        ),
      ],
    );
  }

  /// Get platform-specific text selection theme
  static TextSelectionThemeData getTextSelectionTheme(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;

    if (isIOS) {
      return TextSelectionThemeData(
        cursorColor: primaryColor,
        selectionColor: primaryColor.withValues(alpha: 0.3),
        selectionHandleColor: primaryColor,
      );
    } else {
      return TextSelectionThemeData(
        cursorColor: primaryColor,
        selectionColor: primaryColor.withValues(alpha: 0.4),
        selectionHandleColor: primaryColor,
      );
    }
  }

  /// Get platform-specific input decoration
  static InputDecoration getInputDecoration({
    required String labelText,
    String? hintText,
    IconData? prefixIcon,
    Widget? suffixIcon,
  }) {
    if (isIOS) {
      return InputDecoration(
        labelText: labelText,
        hintText: hintText,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(getBorderRadius()),
          borderSide: const BorderSide(color: Colors.grey, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(getBorderRadius()),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(getBorderRadius()),
          borderSide: const BorderSide(color: Colors.blue, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      );
    } else {
      return InputDecoration(
        labelText: labelText,
        hintText: hintText,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(getBorderRadius()),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(getBorderRadius()),
          borderSide: BorderSide(color: Colors.grey.shade400, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(getBorderRadius()),
          borderSide: const BorderSide(color: Colors.blue, width: 2),
        ),
      );
    }
  }

  /// Platform-specific opacity handling
  static Color getColorWithOpacity(Color color, double opacity) {
    if (isWeb || isDesktop) {
      // For web and desktop, use standard opacity
      return color.withValues(alpha: opacity);
    } else if (isIOS) {
      // For iOS, use slightly reduced opacity for better performance
      return color.withValues(alpha: opacity * 0.9);
    } else {
      // For Android, use standard opacity
      return color.withValues(alpha: opacity);
    }
  }

  /// Platform-specific shadow opacity
  static double getShadowOpacity() {
    if (isIOS) {
      return 0.1;
    } else if (isAndroid) {
      return 0.15;
    } else {
      return 0.12; // Web/Desktop
    }
  }

  /// Show platform-specific dialog
  static Future<T?> showPlatformDialog<T>({
    required BuildContext context,
    required String title,
    required String content,
    String? confirmText,
    String? cancelText,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) {
    if (isIOS) {
      return showDialog<T>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(content),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(getBorderRadius()),
          ),
          actions: [
            if (cancelText != null)
              TextButton(
                onPressed: onCancel ?? () => Navigator.of(context).pop(),
                child: Text(cancelText),
              ),
            if (confirmText != null)
              TextButton(
                onPressed: onConfirm ?? () => Navigator.of(context).pop(true),
                child: Text(confirmText),
              ),
          ],
        ),
      );
    } else {
      return showDialog<T>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(content),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(getBorderRadius()),
          ),
          actions: [
            if (cancelText != null)
              TextButton(
                onPressed: onCancel ?? () => Navigator.of(context).pop(),
                child: Text(cancelText.toUpperCase()),
              ),
            if (confirmText != null)
              ElevatedButton(
                onPressed: onConfirm ?? () => Navigator.of(context).pop(true),
                child: Text(confirmText.toUpperCase()),
              ),
          ],
        ),
      );
    }
  }
}

enum HapticFeedbackType {
  light,
  medium,
  heavy,
  selection,
}
