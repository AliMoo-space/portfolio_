import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/core/utils/app_environment.dart';

/// Shared architectural motion tokens & helpers for the portfolio studio.
///
/// Design intent: calm, precise hardware-like motion ("Anodized Graphite" /
/// "Matte Ceramic") — GPU-composited (`Transform` / `Opacity`), zero bounce,
/// respectful of `disableAnimations`, and safe for widget tests.
abstract final class StudioMotion {
  const StudioMotion._();

  static const Duration micro = Duration(milliseconds: 120);
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration normal = Duration(milliseconds: 260);
  static const Duration modal = Duration(milliseconds: 300);
  static const Duration reveal = Duration(milliseconds: 540);
  static const Duration divider = Duration(milliseconds: 680);

  static const Curve easeOut = Curves.easeOutQuart;
  static const Curve easeExpo = Curves.easeOutExpo;
  static const Curve easeInOut = Curves.easeInOutCubic;

  static bool get isInTest => AppEnvironment.isTest;

  static bool get isDesktopPointerPlatform {
    if (kIsWeb) return true;
    return switch (defaultTargetPlatform) {
      TargetPlatform.macOS ||
      TargetPlatform.windows ||
      TargetPlatform.linux => true,
      _ => false,
    };
  }

  /// Returns `true` when ambient/entrance motion should be bypassed entirely
  /// (either user accessibility setting or automated widget tests).
  static bool shouldReduceAmbient(BuildContext context) {
    return context.disableAnimations || AppEnvironment.isTest;
  }

  /// Returns [base] unless the user explicitly requested reduced motion.
  /// Keeps explicit hover/press transitions verifiable inside widget tests.
  static Duration duration(BuildContext context, Duration base) {
    return context.disableAnimations ? Duration.zero : base;
  }
}

/// Provides live scroll state (offset + normalized 0..1 progress) down the
/// portfolio tree via [ValueNotifier]s so scroll-linked effects never trigger
/// full-page `setState` rebuilds.
class StudioScrollScope extends InheritedWidget {
  const StudioScrollScope({
    super.key,
    required this.scrollOffset,
    required this.scrollProgress,
    required super.child,
  });

  final ValueListenable<double> scrollOffset;
  final ValueListenable<double> scrollProgress;

  static StudioScrollScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<StudioScrollScope>();
  }

  @override
  bool updateShouldNotify(StudioScrollScope oldWidget) {
    return oldWidget.scrollOffset != scrollOffset ||
        oldWidget.scrollProgress != scrollProgress;
  }
}
