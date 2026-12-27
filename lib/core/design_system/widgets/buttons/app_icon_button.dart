import 'package:flutter/material.dart';

import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';

enum AppIconButtonVariant { filled, outlined, ghost, danger }

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.variant = AppIconButtonVariant.filled,
    this.size = 44,
    this.iconSize = 20,
    this.borderRadius = AppRadius.radius12,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final AppIconButtonVariant variant;
  final double size;
  final double iconSize;
  final double borderRadius;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;

    final (defaultBg, defaultFg, defaultBorder) = switch (variant) {
      AppIconButtonVariant.filled => (
          studio.brand,
          studio.onBrand,
          AppColors.transparent,
        ),
      AppIconButtonVariant.outlined => (
          studio.panel,
          studio.inkMuted,
          studio.hairline,
        ),
      AppIconButtonVariant.ghost => (
          AppColors.transparent,
          studio.ink,
          AppColors.transparent,
        ),
      AppIconButtonVariant.danger => (
          AppColors.error,
          AppColors.onError,
          AppColors.transparent,
        ),
    };

    final resolvedBg = backgroundColor ?? defaultBg;
    final resolvedFg = foregroundColor ?? defaultFg;
    final resolvedBorder = borderColor ?? defaultBorder;

    final button = Material(
      color: resolvedBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        side: BorderSide(
          color: resolvedBorder,
          width: resolvedBorder == AppColors.transparent ? 0 : 1,
        ),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(borderRadius),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            size: iconSize,
            color: resolvedFg,
          ),
        ),
      ),
    );

    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}
