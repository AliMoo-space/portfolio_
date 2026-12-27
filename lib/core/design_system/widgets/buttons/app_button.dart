import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/colors/studio_theme_colors.dart';
import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/feedback/app_loader.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';

enum AppButtonVariant { primary, secondary, outlined, text, danger }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.enabled = true,
    this.leading,
    this.trailing,
    this.width,
    this.height = 50,
    this.backgroundColor,
    this.foregroundColor,
    this.borderRadius = AppRadius.radius12,
    this.textStyle,
  });

  final Color? backgroundColor;
  final Color? foregroundColor;
  final double borderRadius;
  final String text;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool enabled;
  final bool isLoading;
  final Widget? leading;
  final Widget? trailing;
  final double? width;
  final double height;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    final style = _style(studio);
    final resolvedForeground =
        foregroundColor ?? style.foregroundColor?.resolve({}) ?? studio.ink;

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: ElevatedButton(
        style: style,
        onPressed: enabled && !isLoading ? onPressed : null,
        child: isLoading
            ? AppLoader.small(color: resolvedForeground)
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (leading != null) ...[
                    leading!,
                    const Gap(AppSpacing.space8),
                  ],
                  Flexible(
                    child: AppText(
                      text,
                      style: (textStyle ?? AppTextStyles.titleSmall).copyWith(
                        fontWeight: FontWeight.w600,
                        color: resolvedForeground,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                  if (trailing != null) ...[
                    const Gap(AppSpacing.space8),
                    trailing!,
                  ],
                ],
              ),
      ),
    );
  }

  ButtonStyle _style(StudioColors studio) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius),
    );

    switch (variant) {
      case AppButtonVariant.primary:
        final bg = backgroundColor ?? studio.brand;
        final fg = foregroundColor ??
            (backgroundColor != null ? AppColors.white : studio.onBrand);
        return ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space20),
          shape: shape,
        );

      case AppButtonVariant.secondary:
        return ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? studio.elevated,
          foregroundColor: foregroundColor ?? studio.ink,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space20),
          shape: shape,
        );

      case AppButtonVariant.outlined:
        return ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? AppColors.transparent,
          foregroundColor: foregroundColor ?? studio.ink,
          elevation: 0,
          shadowColor: AppColors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space20),
          side: BorderSide(color: studio.hairlineStrong),
          shape: shape,
        );

      case AppButtonVariant.text:
        return ElevatedButton.styleFrom(
          backgroundColor: AppColors.transparent,
          foregroundColor: foregroundColor ?? studio.brand,
          elevation: 0,
          shadowColor: AppColors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space12),
          shape: shape,
        );

      case AppButtonVariant.danger:
        return ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? AppColors.error,
          foregroundColor: foregroundColor ?? AppColors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space20),
          shape: shape,
        );
    }
  }
}
