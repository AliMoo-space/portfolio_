import 'package:flutter/material.dart';

import 'package:portfolio/core/design_system/colors/studio_theme_colors.dart';

extension StudioThemeContext on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// Resolves the active [StudioColors] extension, safely falling back to
  /// [StudioColors.dark] or [StudioColors.light] when a widget is pumped in
  /// isolation with a bare [MaterialApp] in tests.
  StudioColors get studio =>
      Theme.of(this).extension<StudioColors>() ??
      (isDark ? StudioColors.dark : StudioColors.light);

  bool get disableAnimations => MediaQuery.maybeDisableAnimationsOf(this) ?? false;

  double get viewportWidth => MediaQuery.sizeOf(this).width;
}
