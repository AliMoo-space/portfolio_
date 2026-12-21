import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';

class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    this.icon = Icons.folder_open_rounded,
    this.title,
    this.message,
    this.iconSize = 40,
    this.iconColor,
  });

  final IconData icon;
  final String? title;
  final String? message;
  final double iconSize;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: iconSize,
              color: iconColor ?? AppColors.brand(isDark),
            ),
            const Gap(AppSpacing.space12),
            AppText(
              title ?? 'No items found',
              style: AppTextStyles.titleMedium,
              color: AppColors.ink(isDark),
            ),
            const Gap(AppSpacing.space8),
            AppText(
              message ?? 'There is nothing to display right now.',
              style: AppTextStyles.bodySmall,
              color: AppColors.inkMuted(isDark),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
