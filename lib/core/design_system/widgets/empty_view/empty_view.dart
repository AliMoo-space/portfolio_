import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';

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
    final studio = context.studio;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: iconSize,
              color: iconColor ?? studio.brand,
            ),
            const Gap(AppSpacing.space12),
            AppText(
              title ?? 'No items found',
              style: AppTextStyles.titleMedium,
              color: studio.ink,
            ),
            const Gap(AppSpacing.space8),
            AppText(
              message ?? 'There is nothing to display right now.',
              style: AppTextStyles.bodySmall,
              color: studio.inkMuted,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
