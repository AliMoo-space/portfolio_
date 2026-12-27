import 'package:flutter/widgets.dart';

/// Runtime environment helpers shared across design system and motion widgets.
abstract final class AppEnvironment {
  const AppEnvironment._();

  /// True when executing inside Flutter's widget test harness.
  static bool get isTest =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');
}
