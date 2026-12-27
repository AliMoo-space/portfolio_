import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:portfolio/core/design_system/colors/app_colors.dart';

/// Semantic theme tokens exposed via `Theme.of(context).extension<StudioColors>()`
/// (or `context.studio`) so dark/light transitions interpolate smoothly without
/// threading `bool isDark` through every widget.
@immutable
class StudioColors extends ThemeExtension<StudioColors> {
  const StudioColors({
    required this.isDark,
    required this.canvas,
    required this.panel,
    required this.card,
    required this.elevated,
    required this.hairline,
    required this.hairlineStrong,
    required this.ink,
    required this.inkMuted,
    required this.inkSubtle,
    required this.brand,
    required this.onBrand,
    required this.brandTint,
    required this.brandBorder,
    required this.brass,
    required this.brassTint,
    required this.storeBlue,
    required this.idleShadowAlpha,
    required this.hoverShadowAlpha,
  });

  final bool isDark;
  final Color canvas;
  final Color panel;
  final Color card;
  final Color elevated;
  final Color hairline;
  final Color hairlineStrong;
  final Color ink;
  final Color inkMuted;
  final Color inkSubtle;
  final Color brand;
  final Color onBrand;
  final Color brandTint;
  final Color brandBorder;
  final Color brass;
  final Color brassTint;
  final Color storeBlue;
  final double idleShadowAlpha;
  final double hoverShadowAlpha;

  static final StudioColors dark = StudioColors(
    isDark: true,
    canvas: AppColors.darkCanvas,
    panel: AppColors.darkSurface,
    card: AppColors.darkCardContainer,
    elevated: AppColors.darkSurfaceElevated,
    hairline: AppColors.darkBorder,
    hairlineStrong: AppColors.darkBorderStrong,
    ink: AppColors.darkTextPrimary,
    inkMuted: AppColors.darkTextSecondary,
    inkSubtle: AppColors.darkTextMuted,
    brand: AppColors.studioTealBright,
    onBrand: AppColors.onBrandDark,
    brandTint: AppColors.studioTealBright.withValues(alpha: 0.14),
    brandBorder: AppColors.studioTealBright.withValues(alpha: 0.34),
    brass: AppColors.studioBrass,
    brassTint: AppColors.studioBrass.withValues(alpha: 0.14),
    storeBlue: AppColors.appStoreBlueBright,
    idleShadowAlpha: 0.0,
    hoverShadowAlpha: 0.12,
  );

  static final StudioColors light = StudioColors(
    isDark: false,
    canvas: AppColors.background,
    panel: AppColors.surfaceLow,
    card: AppColors.surface,
    elevated: AppColors.surfaceContainer,
    hairline: AppColors.outlineVariant,
    hairlineStrong: AppColors.borderStrong,
    ink: AppColors.textPrimary,
    inkMuted: AppColors.textSecondary,
    inkSubtle: AppColors.textHint,
    brand: AppColors.studioTeal,
    onBrand: AppColors.white,
    brandTint: AppColors.studioTeal.withValues(alpha: 0.09),
    brandBorder: AppColors.studioTeal.withValues(alpha: 0.26),
    brass: AppColors.studioBrassLight,
    brassTint: AppColors.studioBrassLight.withValues(alpha: 0.10),
    storeBlue: AppColors.appStoreBlue,
    idleShadowAlpha: 0.03,
    hoverShadowAlpha: 0.08,
  );

  /// Standard subtle ambient shadow for studio cards (empty in dark mode).
  List<BoxShadow> cardShadow({
    bool isHovered = false,
    double blurRadius = 12,
    double hoverBlurRadius = 20,
    double offsetY = 4,
    double hoverOffsetY = 8,
  }) {
    if (isHovered) {
      return [
        BoxShadow(
          color: brand.withValues(alpha: hoverShadowAlpha),
          blurRadius: hoverBlurRadius,
          offset: Offset(0, hoverOffsetY),
        ),
      ];
    }
    if (idleShadowAlpha <= 0) return const [];
    return [
      BoxShadow(
        color: AppColors.black.withValues(alpha: idleShadowAlpha),
        blurRadius: blurRadius,
        offset: Offset(0, offsetY),
      ),
    ];
  }

  /// Standard studio card decoration supporting idle and hover borders/shadows.
  BoxDecoration cardDecoration({
    double radius = 16,
    bool isHovered = false,
    Color? backgroundColor,
    Color? borderColor,
    double borderWidth = 1,
    List<BoxShadow>? boxShadow,
  }) {
    return BoxDecoration(
      color: backgroundColor ?? card,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ?? (isHovered ? brand : hairline),
        width: borderWidth,
      ),
      boxShadow: boxShadow ?? cardShadow(isHovered: isHovered),
    );
  }

  @override
  StudioColors copyWith({
    bool? isDark,
    Color? canvas,
    Color? panel,
    Color? card,
    Color? elevated,
    Color? hairline,
    Color? hairlineStrong,
    Color? ink,
    Color? inkMuted,
    Color? inkSubtle,
    Color? brand,
    Color? onBrand,
    Color? brandTint,
    Color? brandBorder,
    Color? brass,
    Color? brassTint,
    Color? storeBlue,
    double? idleShadowAlpha,
    double? hoverShadowAlpha,
  }) {
    return StudioColors(
      isDark: isDark ?? this.isDark,
      canvas: canvas ?? this.canvas,
      panel: panel ?? this.panel,
      card: card ?? this.card,
      elevated: elevated ?? this.elevated,
      hairline: hairline ?? this.hairline,
      hairlineStrong: hairlineStrong ?? this.hairlineStrong,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      inkSubtle: inkSubtle ?? this.inkSubtle,
      brand: brand ?? this.brand,
      onBrand: onBrand ?? this.onBrand,
      brandTint: brandTint ?? this.brandTint,
      brandBorder: brandBorder ?? this.brandBorder,
      brass: brass ?? this.brass,
      brassTint: brassTint ?? this.brassTint,
      storeBlue: storeBlue ?? this.storeBlue,
      idleShadowAlpha: idleShadowAlpha ?? this.idleShadowAlpha,
      hoverShadowAlpha: hoverShadowAlpha ?? this.hoverShadowAlpha,
    );
  }

  @override
  StudioColors lerp(ThemeExtension<StudioColors>? other, double t) {
    if (other is! StudioColors) return this;
    return StudioColors(
      isDark: t < 0.5 ? isDark : other.isDark,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      panel: Color.lerp(panel, other.panel, t)!,
      card: Color.lerp(card, other.card, t)!,
      elevated: Color.lerp(elevated, other.elevated, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      hairlineStrong: Color.lerp(hairlineStrong, other.hairlineStrong, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      inkSubtle: Color.lerp(inkSubtle, other.inkSubtle, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
      onBrand: Color.lerp(onBrand, other.onBrand, t)!,
      brandTint: Color.lerp(brandTint, other.brandTint, t)!,
      brandBorder: Color.lerp(brandBorder, other.brandBorder, t)!,
      brass: Color.lerp(brass, other.brass, t)!,
      brassTint: Color.lerp(brassTint, other.brassTint, t)!,
      storeBlue: Color.lerp(storeBlue, other.storeBlue, t)!,
      idleShadowAlpha: lerpDouble(idleShadowAlpha, other.idleShadowAlpha, t)!,
      hoverShadowAlpha:
          lerpDouble(hoverShadowAlpha, other.hoverShadowAlpha, t)!,
    );
  }
}
