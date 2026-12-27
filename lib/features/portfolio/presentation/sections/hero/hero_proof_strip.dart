import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/features/portfolio/data/models/portfolio_profile.dart';

class HeroProofStrip extends StatelessWidget {
  const HeroProofStrip({
    super.key,
    required this.metrics,
    required this.isMobile,
  });

  final List<ProofMetric> metrics;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: AppSpacing.space20),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: studio.hairline)),
      ),
      child: Wrap(
        spacing: isMobile ? AppSpacing.space20 : AppSpacing.space40,
        runSpacing: AppSpacing.space16,
        children: [
          for (final item in metrics)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AppText(
                  item.label,
                  style: AppTextStyles.labelSmall.copyWith(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w500,
                  ),
                  color: studio.inkSubtle,
                ),
                const Gap(4),
                AppText(
                  item.value,
                  style: AppTextStyles.titleSmall.copyWith(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w600,
                  ),
                  color: studio.ink,
                ),
              ],
            ),
        ],
      ),
    );
  }
}
