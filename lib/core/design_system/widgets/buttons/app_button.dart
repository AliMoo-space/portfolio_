import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final style = _style(isDark);
    final resolvedForeground =
        foregroundColor ?? style.foregroundColor?.resolve({}) ?? AppColors.ink(isDark);

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: ElevatedButton(
        style: style,
        onPressed: enabled && !isLoading ? onPressed : null,
        child: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: resolvedForeground,
                ),
              )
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

  ButtonStyle _style(bool isDark) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius),
    );

    switch (variant) {
      case AppButtonVariant.primary:
        final bg = backgroundColor ?? AppColors.brand(isDark);
        final fg = foregroundColor ??
            (backgroundColor != null ? Colors.white : AppColors.onBrand(isDark));
        return ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space20),
          shape: shape,
        );

      case AppButtonVariant.secondary:
        return ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? AppColors.elevated(isDark),
          foregroundColor: foregroundColor ?? AppColors.ink(isDark),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space20),
          shape: shape,
        );

      case AppButtonVariant.outlined:
        return ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? AppColors.transparent,
          foregroundColor: foregroundColor ?? AppColors.ink(isDark),
          elevation: 0,
          shadowColor: AppColors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space20),
          side: BorderSide(color: AppColors.hairlineStrong(isDark)),
          shape: shape,
        );

      case AppButtonVariant.text:
        return ElevatedButton.styleFrom(
          backgroundColor: AppColors.transparent,
          foregroundColor: foregroundColor ?? AppColors.brand(isDark),
          elevation: 0,
          shadowColor: AppColors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space12),
          shape: shape,
        );

      case AppButtonVariant.danger:
        return ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? AppColors.error,
          foregroundColor: foregroundColor ?? Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space20),
          shape: shape,
        );
    }
  }
}
