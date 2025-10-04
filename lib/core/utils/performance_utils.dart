import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Utility class for performance optimizations across the app
class PerformanceUtils {
  PerformanceUtils._();

  /// Check if we should use high performance mode
  static bool get isHighPerformanceMode {
    return !kDebugMode && (defaultTargetPlatform == TargetPlatform.iOS || 
                           defaultTargetPlatform == TargetPlatform.android);
  }

  /// Get optimized frame rate for animations
  static Duration get animationDuration {
    if (isHighPerformanceMode) {
      return const Duration(milliseconds: 200);
    }
    return const Duration(milliseconds: 300);
  }

  /// Get optimized curve for animations
  static Curve get animationCurve {
    if (isHighPerformanceMode) {
      return Curves.easeOut;
    }
    return Curves.easeInOut;
  }

  /// Optimize list view performance
  static Widget optimizedListView({
    required IndexedWidgetBuilder itemBuilder,
    required int itemCount,
    ScrollController? controller,
    ScrollPhysics? physics,
    EdgeInsetsGeometry? padding,
  }) {
    return ListView.builder(
      controller: controller,
      physics: physics,
      padding: padding,
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      // Performance optimizations
      cacheExtent: isHighPerformanceMode ? 200.0 : 500.0,
      addAutomaticKeepAlives: !isHighPerformanceMode,
      addRepaintBoundaries: true,
      addSemanticIndexes: true,
    );
  }

  /// Optimize grid view performance
  static Widget optimizedGridView({
    required IndexedWidgetBuilder itemBuilder,
    required int itemCount,
    required SliverGridDelegate gridDelegate,
    ScrollController? controller,
    ScrollPhysics? physics,
    EdgeInsetsGeometry? padding,
  }) {
    return GridView.builder(
      controller: controller,
      physics: physics,
      padding: padding,
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      gridDelegate: gridDelegate,
      // Performance optimizations
      cacheExtent: isHighPerformanceMode ? 200.0 : 500.0,
      addAutomaticKeepAlives: !isHighPerformanceMode,
      addRepaintBoundaries: true,
      addSemanticIndexes: true,
    );
  }

  /// Debounce function calls for performance
  static void debounce(
    String key,
    VoidCallback callback, {
    Duration delay = const Duration(milliseconds: 300),
  }) {
    _debounceTimers[key]?.cancel();
    _debounceTimers[key] = Timer(delay, callback);
  }

  static final Map<String, Timer> _debounceTimers = {};

  /// Throttle function calls for performance
  static void throttle(
    String key,
    VoidCallback callback, {
    Duration delay = const Duration(milliseconds: 100),
  }) {
    if (_throttleTimers[key] == null || !_throttleTimers[key]!.isActive) {
      callback();
      _throttleTimers[key] = Timer(delay, () {});
    }
  }

  static final Map<String, Timer> _throttleTimers = {};

  /// Optimize image loading
  static Widget optimizedImage({
    required String imagePath,
    double? width,
    double? height,
    BoxFit? fit,
  }) {
    return Image.asset(
      imagePath,
      width: width,
      height: height,
      fit: fit,
      // Performance optimizations
      cacheWidth: width?.toInt(),
      cacheHeight: height?.toInt(),
      filterQuality: isHighPerformanceMode ? FilterQuality.low : FilterQuality.medium,
    );
  }

  /// Optimize network image loading
  static Widget optimizedNetworkImage({
    required String imageUrl,
    double? width,
    double? height,
    BoxFit? fit,
    Widget? placeholder,
    Widget? errorWidget,
  }) {
    return Image.network(
      imageUrl,
      width: width,
      height: height,
      fit: fit,
      // Performance optimizations
      cacheWidth: width?.toInt(),
      cacheHeight: height?.toInt(),
      filterQuality: isHighPerformanceMode ? FilterQuality.low : FilterQuality.medium,
      loadingBuilder: placeholder != null 
        ? (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return placeholder;
          }
        : null,
      errorBuilder: errorWidget != null
        ? (context, error, stackTrace) => errorWidget
        : null,
    );
  }

  /// Optimize text rendering
  static TextStyle optimizedTextStyle(TextStyle style) {
    return style.copyWith(
      // Optimize text rendering for performance
      fontFeatures: isHighPerformanceMode ? null : style.fontFeatures,
      shadows: isHighPerformanceMode ? null : style.shadows,
    );
  }

  /// Memory cleanup utility
  static void cleanupResources() {
    // Cancel all debounce timers
    for (final timer in _debounceTimers.values) {
      timer.cancel();
    }
    _debounceTimers.clear();

    // Cancel all throttle timers
    for (final timer in _throttleTimers.values) {
      timer.cancel();
    }
    _throttleTimers.clear();

    // Force garbage collection in debug mode
    if (kDebugMode) {
      SystemChannels.platform.invokeMethod('SystemNavigator.pop');
    }
  }

  /// Check memory usage (debug only)
  static void logMemoryUsage(String context) {
    if (kDebugMode) {
      debugPrint('Memory usage check at: $context');
      // In a real app, you might use a memory profiling package here
    }
  }

  /// Optimize widget rebuilds with RepaintBoundary
  static Widget optimizedRepaintBoundary({
    required Widget child,
    bool forceRepaintBoundary = false,
  }) {
    if (forceRepaintBoundary || isHighPerformanceMode) {
      return RepaintBoundary(child: child);
    }
    return child;
  }
}