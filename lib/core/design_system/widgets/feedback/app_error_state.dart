import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/buttons/app_button.dart';
import 'package:portfolio/core/design_system/widgets/layout/app_card.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';

class AppErrorState extends StatelessWidget {
  const AppErrorState({
    super.key,
    required this.message,
    this.onRetry,
    this.buttonText,
    this.secondaryButtonText,
    this.onSecondaryPressed,
  });

  final String message;
  final VoidCallback? onRetry;
  final String? buttonText;
  final String? secondaryButtonText;
  final VoidCallback? onSecondaryPressed;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resolvedButtonText = buttonText ?? 'Try Again';

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: AppCard(
          backgroundColor: AppColors.card(isDark),
          borderRadius: AppRadius.radius16,
          border: Border.all(color: AppColors.hairline(isDark)),
          boxShadow: const [],
          padding: const EdgeInsets.all(AppSpacing.space24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: isDark ? 0.16 : 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.radius12),
                ),
                child: const Icon(
                  Icons.cloud_off_rounded,
                  size: 22,
                  color: AppColors.error,
                ),
              ),
              const Gap(AppSpacing.space16),
              AppText(
                'Could not load repositories',
                style: AppTextStyles.titleMedium,
                color: AppColors.ink(isDark),
                textAlign: TextAlign.center,
              ),
              const Gap(AppSpacing.space8),
              AppText(
                message,
                style: AppTextStyles.bodySmall,
                color: AppColors.inkMuted(isDark),
                textAlign: TextAlign.center,
              ),
              if (onRetry != null) ...[
                const Gap(AppSpacing.space20),
                AppButton(
                  text: resolvedButtonText,
                  width: 180,
                  height: 44,
                  onPressed: onRetry,
                ),
              ],
              if (onSecondaryPressed != null &&
                  secondaryButtonText != null &&
                  secondaryButtonText!.isNotEmpty) ...[
                const Gap(AppSpacing.space12),
                AppButton(
                  text: secondaryButtonText!,
                  width: 180,
                  height: 44,
                  variant: AppButtonVariant.outlined,
                  onPressed: onSecondaryPressed,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
