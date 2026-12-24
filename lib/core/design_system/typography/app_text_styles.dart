import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../colors/app_colors.dart';

bool get _isRunningInTest =>
    WidgetsBinding.instance.runtimeType.toString().contains('Test');

@immutable
final class AppTextStyles {
  const AppTextStyles._();

  // ============================================================
  // Font Families
  // ============================================================

  static const String headingFontFamily = 'Bricolage Grotesque';
  static const String bodyFontFamily = 'Plus Jakarta Sans';
  static const String monoFontFamily = 'JetBrains Mono';

  // Cached base TextStyles per weight so rebuilds skip repeated GoogleFonts
  // manifest lookups and allocations.
  static final Map<FontWeight, TextStyle> _displayCache = {};
  static final Map<FontWeight, TextStyle> _bodyCache = {};
  static final Map<FontWeight, TextStyle> _monoCache = {};

  static TextStyle _display({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w700,
    double? height,
    double? letterSpacing,
    Color? color,
  }) {
    if (_isRunningInTest) {
      return TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: height,
        letterSpacing: letterSpacing,
        color: color ?? AppColors.textPrimary,
      );
    }
    final cached = _displayCache.putIfAbsent(
      fontWeight,
      () => GoogleFonts.bricolageGrotesque(fontWeight: fontWeight),
    );
    return cached.copyWith(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      color: color ?? AppColors.textPrimary,
    );
  }

  static TextStyle _body({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w400,
    double? height,
    double? letterSpacing,
    Color? color,
  }) {
    if (_isRunningInTest) {
      return TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: height,
        letterSpacing: letterSpacing,
        color: color ?? AppColors.textPrimary,
      );
    }
    final cached = _bodyCache.putIfAbsent(
      fontWeight,
      () => GoogleFonts.plusJakartaSans(fontWeight: fontWeight),
    );
    return cached.copyWith(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      color: color ?? AppColors.textPrimary,
    );
  }

  static TextStyle _mono({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w500,
    double? height,
    double? letterSpacing,
    Color? color,
  }) {
    if (_isRunningInTest) {
      return TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: height,
        letterSpacing: letterSpacing,
        color: color ?? AppColors.textSecondary,
      );
    }
    final cached = _monoCache.putIfAbsent(
      fontWeight,
      () => GoogleFonts.jetBrainsMono(fontWeight: fontWeight),
    );
    return cached.copyWith(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      color: color ?? AppColors.textSecondary,
    );
  }

  // ============================================================
  // Display
  // ============================================================

  static TextStyle get displayLarge => _display(
        fontSize: 44.sp,
        fontWeight: FontWeight.w700,
        height: 1.1,
        letterSpacing: -1.2,
      );

  static TextStyle get displayMedium => _display(
        fontSize: 34.sp,
        fontWeight: FontWeight.w700,
        height: 1.15,
        letterSpacing: -0.9,
      );

  static TextStyle get displaySmall => _display(
        fontSize: 28.sp,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.6,
      );

  // ============================================================
  // Headline
  // ============================================================

  static TextStyle get headlineLarge => _display(
        fontSize: 28.sp,
        fontWeight: FontWeight.w700,
        height: 1.22,
        letterSpacing: -0.6,
      );

  static TextStyle get headlineMedium => _display(
        fontSize: 24.sp,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.5,
      );

  static TextStyle get headlineSmall => _display(
        fontSize: 20.sp,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.3,
      );

  // ============================================================
  // Title
  // ============================================================

  static TextStyle get titleLarge => _display(
        fontSize: 20.sp,
        fontWeight: FontWeight.w700,
        height: 1.3,
        letterSpacing: -0.3,
      );

  static TextStyle get titleMedium => _body(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        height: 1.4,
      );

  static TextStyle get titleSmall => _body(
        fontSize: 14.5.sp,
        fontWeight: FontWeight.w600,
        height: 1.4,
      );

  // ============================================================
  // Body
  // ============================================================

  static TextStyle get bodyLarge => _body(
        fontSize: 16.sp,
        fontWeight: FontWeight.w400,
        height: 1.62,
      );

  static TextStyle get bodyMedium => _body(
        fontSize: 14.5.sp,
        fontWeight: FontWeight.w400,
        height: 1.58,
      );

  static TextStyle get bodySmall => _body(
        fontSize: 13.5.sp,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AppColors.textSecondary,
      );

  // ============================================================
  // Label & Technical Monospace
  // ============================================================

  static TextStyle get labelLarge => _body(
        fontSize: 14.5.sp,
        fontWeight: FontWeight.w600,
        height: 1.35,
      );

  static TextStyle get labelMedium => _body(
        fontSize: 13.sp,
        fontWeight: FontWeight.w500,
        height: 1.35,
        color: AppColors.textSecondary,
      );

  static TextStyle get labelSmall => _body(
        fontSize: 12.sp,
        fontWeight: FontWeight.w500,
        height: 1.35,
        color: AppColors.textSecondary,
      );

  static TextStyle monoMeta({
    double fontSize = 12.5,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
  }) =>
      _mono(
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: 1.4,
        letterSpacing: -0.1,
        color: color,
      );

  // ============================================================
  // Custom & Semantic States
  // ============================================================

  static TextStyle get hint => _body(
        fontSize: 14.5.sp,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: AppColors.textHint,
      );

  static TextStyle get disabled => _body(
        fontSize: 14.5.sp,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: AppColors.textDisabled,
      );

  static TextStyle get inverse => _body(
        fontSize: 14.5.sp,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: AppColors.textInverse,
      );

  // ============================================================
  // Responsive Editorial & Studio Typography Helpers
  // ============================================================

  static TextStyle sectionTitle(BuildContext context, {Color? color}) {
    final width = MediaQuery.sizeOf(context).width;
    final double size = width < 360
        ? 25.0
        : (width < 640 ? 28.0 : (width < 1024 ? 32.0 : 38.0));
    return _display(
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: 1.14,
      letterSpacing: width < 640 ? -0.6 : -1.0,
      color: color,
    );
  }

  static TextStyle heroName({
    double? fontSize,
    Color? color,
  }) =>
      _display(
        fontSize: fontSize ?? 64.0,
        fontWeight: FontWeight.w800,
        height: 1.05,
        letterSpacing: (fontSize ?? 64.0) >= 48 ? -1.8 : -1.0,
        color: color ?? AppColors.darkTextPrimary,
      );

  static TextStyle heroSubtitle({
    double? fontSize,
    Color? color,
  }) =>
      _display(
        fontSize: fontSize ?? 30.0,
        fontWeight: FontWeight.w500,
        height: 1.22,
        letterSpacing: -0.6,
        color: color ?? AppColors.textSecondary,
      );

  static TextStyle heroBio({
    double? fontSize,
    Color? color,
  }) =>
      _body(
        fontSize: fontSize ?? 17.0,
        fontWeight: FontWeight.w400,
        height: 1.65,
        color: color ?? AppColors.textSecondary,
      );

  static TextStyle cardHeading({
    double fontSize = 20.0,
    Color? color,
  }) =>
      _display(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        height: 1.22,
        letterSpacing: -0.4,
        color: color,
      );

  static TextStyle navLogo({
    double? fontSize,
    Color? color,
  }) =>
      _display(
        fontSize: fontSize ?? 19.0,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: color ?? AppColors.darkTextPrimary,
      );

  static TextStyle navItem({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
  }) =>
      _body(
        fontSize: fontSize ?? 14.5,
        fontWeight: fontWeight ?? FontWeight.w500,
        height: 1.2,
        color: color ?? AppColors.textSecondary,
      );
}
