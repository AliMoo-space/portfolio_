import 'package:flutter/material.dart';

import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/colors/studio_theme_colors.dart';
import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';

@immutable
final class AppTheme {
  const AppTheme._();

  static ThemeData get light => _buildTheme(
        brightness: Brightness.light,
        studio: StudioColors.light,
        colorScheme: const ColorScheme.light(
          primary: AppColors.studioTeal,
          onPrimary: AppColors.white,
          secondary: AppColors.secondary,
          onSecondary: AppColors.white,
          tertiary: AppColors.studioBrassLight,
          onTertiary: AppColors.white,
          surface: AppColors.surface,
          onSurface: AppColors.textPrimary,
          error: AppColors.error,
          onError: AppColors.onError,
          outline: AppColors.outline,
          outlineVariant: AppColors.outlineVariant,
        ),
      );

  static ThemeData get dark => _buildTheme(
        brightness: Brightness.dark,
        studio: StudioColors.dark,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.studioTealBright,
          onPrimary: AppColors.onBrandDark,
          secondary: AppColors.studioTeal,
          onSecondary: AppColors.white,
          tertiary: AppColors.studioBrass,
          onTertiary: AppColors.onTertiaryDark,
          surface: AppColors.darkSurface,
          onSurface: AppColors.darkTextPrimary,
          error: AppColors.error,
          onError: AppColors.onError,
          outline: AppColors.darkBorder,
          outlineVariant: AppColors.darkCardContainer,
        ),
      );

  static ThemeData get lightTheme => light;

  static ThemeData get darkTheme => dark;

  static ThemeData _buildTheme({
    required Brightness brightness,
    required StudioColors studio,
    required ColorScheme colorScheme,
  }) {
    final isDark = brightness == Brightness.dark;
    final bodyMediumColor = isDark ? studio.inkMuted : studio.ink;
    final secondaryTextColor = isDark ? studio.inkSubtle : studio.inkMuted;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: studio.canvas,
      colorScheme: colorScheme,
      extensions: [studio],
      textTheme: TextTheme(
        displayLarge: AppTextStyles.displayLarge.copyWith(color: studio.ink),
        displayMedium: AppTextStyles.displayMedium.copyWith(color: studio.ink),
        displaySmall: AppTextStyles.displaySmall.copyWith(color: studio.ink),
        headlineLarge: AppTextStyles.headlineLarge.copyWith(color: studio.ink),
        headlineMedium:
            AppTextStyles.headlineMedium.copyWith(color: studio.ink),
        headlineSmall: AppTextStyles.headlineSmall.copyWith(color: studio.ink),
        titleLarge: AppTextStyles.titleLarge.copyWith(color: studio.ink),
        titleMedium: AppTextStyles.titleMedium.copyWith(color: studio.ink),
        titleSmall: AppTextStyles.titleSmall.copyWith(color: studio.ink),
        bodyLarge: AppTextStyles.bodyLarge.copyWith(color: studio.ink),
        bodyMedium:
            AppTextStyles.bodyMedium.copyWith(color: bodyMediumColor),
        bodySmall: AppTextStyles.bodySmall.copyWith(color: secondaryTextColor),
        labelLarge: AppTextStyles.labelLarge.copyWith(color: studio.ink),
        labelMedium:
            AppTextStyles.labelMedium.copyWith(color: studio.inkMuted),
        labelSmall:
            AppTextStyles.labelSmall.copyWith(color: secondaryTextColor),
      ),
      dividerColor: studio.hairline,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: studio.panel,
        foregroundColor: studio.ink,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: studio.brand,
          foregroundColor: studio.onBrand,
          minimumSize: const Size.fromHeight(48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space24,
            vertical: AppSpacing.space12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.radius12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          foregroundColor: studio.ink,
          side: BorderSide(color: studio.hairlineStrong),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.radius12),
          ),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: studio.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.radius16),
          side: BorderSide(color: studio.hairline),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: studio.brand,
      ),
      iconTheme: IconThemeData(color: studio.inkMuted),
    );
  }
}
