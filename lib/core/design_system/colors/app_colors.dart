import 'package:flutter/material.dart';

/// Mobile Product Studio dual-theme color system.
///
/// Dark mode ("Anodized Graphite Studio") is the primary canvas.
/// Light mode ("Matte Ceramic Studio") provides an equally crisp,
/// high-contrast daylight editorial palette.
@immutable
final class AppColors {
  const AppColors._();

  // ===========================================================================
  // Signature Studio Brand Tokens
  // ===========================================================================

  /// Deep Studio Teal — Light theme primary accent (WCAG AA on white).
  static const Color studioTeal = Color(0xFF0D7A7A);

  /// Bright Glacial Teal — Dark theme primary accent (WCAG AA on graphite).
  static const Color studioTealBright = Color(0xFF14B8A6);

  /// Subtle Brushed Brass — Used sparingly for shipped product badges.
  static const Color studioBrass = Color(0xFFD9A441);
  static const Color studioBrassLight = Color(0xFF9A670E);

  /// Live availability indicator dot.
  static const Color liveIndicator = Color(0xFF22C55E);

  /// Authentic brand accents for third-party links.
  static const Color whatsAppGreen = Color(0xFF1FAF58);
  static const Color linkedInBlue = Color(0xFF0A66C2);
  static const Color playStoreEmerald = Color(0xFF0F8A64);
  static const Color appStoreBlue = Color(0xFF0071E3);
  static const Color appStoreBlueBright = Color(0xFF4DA3FF);

  // ===========================================================================
  // Dark Mode — Anodized Graphite Studio
  // ===========================================================================

  static const Color darkCanvas = Color(0xFF0C0E12);
  static const Color darkSurface = Color(0xFF13161D);
  static const Color darkCardContainer = Color(0xFF181C25);
  static const Color darkSurfaceElevated = Color(0xFF1F2532);
  static const Color darkBorder = Color(0xFF252B39);
  static const Color darkBorderStrong = Color(0xFF343D50);

  static const Color darkTextPrimary = Color(0xFFF3F5F8);
  static const Color darkTextSecondary = Color(0xFFA0A8BA);
  static const Color darkTextMuted = Color(0xFF6F788C);

  // ===========================================================================
  // Light Mode — Matte Ceramic Studio
  // ===========================================================================

  static const Color background = Color(0xFFF6F7F9);
  static const Color onBackground = Color(0xFF11151E);

  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceLowest = Color(0xFFFFFFFF);
  static const Color surfaceLow = Color(0xFFF0F2F6);
  static const Color surfaceContainer = Color(0xFFEBEEF4);
  static const Color surfaceHigh = Color(0xFFFFFFFF);
  static const Color surfaceHighest = Color(0xFFFFFFFF);

  static const Color onSurface = Color(0xFF11151E);
  static const Color onSurfaceVariant = Color(0xFF4D5668);

  static const Color textPrimary = Color(0xFF11151E);
  static const Color textSecondary = Color(0xFF4D5668);
  static const Color textHint = Color(0xFF727C91);
  static const Color textDisabled = Color(0xFF9AA3B5);
  static const Color textInverse = Color(0xFFF3F5F8);

  static const Color border = Color(0xFFDCE1EB);
  static const Color divider = Color(0xFFE2E6EF);
  static const Color outline = Color(0xFF727C91);
  static const Color outlineVariant = Color(0xFFE2E6EF);
  static const Color borderStrong = Color(0xFFC3CBD9);

  // ===========================================================================
  // Theme-Aware Studio Helpers
  // ===========================================================================

  static Color canvas(bool isDark) => isDark ? darkCanvas : background;

  static Color panel(bool isDark) => isDark ? darkSurface : surfaceLow;

  static Color card(bool isDark) => isDark ? darkCardContainer : surface;

  static Color elevated(bool isDark) =>
      isDark ? darkSurfaceElevated : surfaceContainer;

  static Color hairline(bool isDark) => isDark ? darkBorder : outlineVariant;

  static Color hairlineStrong(bool isDark) =>
      isDark ? darkBorderStrong : borderStrong;

  static Color ink(bool isDark) => isDark ? darkTextPrimary : textPrimary;

  static Color inkMuted(bool isDark) =>
      isDark ? darkTextSecondary : textSecondary;

  static Color inkSubtle(bool isDark) => isDark ? darkTextMuted : textHint;

  static Color brand(bool isDark) => isDark ? studioTealBright : studioTeal;

  static Color onBrand(bool isDark) =>
      isDark ? const Color(0xFF061B1A) : Colors.white;

  static Color brandTint(bool isDark) => brand(isDark).withValues(
        alpha: isDark ? 0.14 : 0.09,
      );

  static Color brandBorder(bool isDark) => brand(isDark).withValues(
        alpha: isDark ? 0.34 : 0.26,
      );

  static Color brass(bool isDark) => isDark ? studioBrass : studioBrassLight;

  static Color brassTint(bool isDark) => brass(isDark).withValues(
        alpha: isDark ? 0.14 : 0.10,
      );

  static Color storeBlue(bool isDark) =>
      isDark ? appStoreBlueBright : appStoreBlue;

  // ===========================================================================
  // Semantic & Core Aliases (Preserves Compatibility Across Core Widgets)
  // ===========================================================================

  static const Color primary = studioTeal;
  static const Color secondary = Color(0xFF334155);
  static const Color accent = studioTealBright;

  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color onAccent = Color(0xFF061B1A);

  static const Color electricBlue = studioTeal;
  static const Color royalViolet = Color(0xFF475569);
  static const Color brightFuchsia = studioBrass;
  static const Color cyanAccent = studioTealBright;

  static const LinearGradient heroGradient = LinearGradient(
    colors: [studioTeal, studioTealBright],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [studioTeal, studioTealBright],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const Color success = Color(0xFF1F8A5B);
  static const Color warning = Color(0xFFC58B2A);
  static const Color error = Color(0xFFC2414B);

  static const Color onSuccess = Color(0xFFFFFFFF);
  static const Color onWarning = Color(0xFFFFFFFF);
  static const Color onError = Color(0xFFFFFFFF);

  static const Color disabled = Color(0xFFE5E9F0);
  static const Color focus = studioTeal;
  static const Color hover = Color(0xFFF0F2F6);
  static const Color pressed = Color(0xFFE5E9F1);
  static const Color selected = Color(0xFFE4F4F3);

  static const Color overlay = Color(0x66000000);
  static const Color scrim = Color(0x99000000);

  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color transparent = Colors.transparent;
}
