import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/chips/studio_badges.dart';
import 'package:portfolio/core/design_system/widgets/layout/app_card.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_layout.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/features/portfolio/data/catalog/portfolio_catalog.dart';
import 'package:portfolio/features/portfolio/data/models/about_models.dart';

class CredentialsCard extends StatelessWidget {
  const CredentialsCard({super.key, required this.isMobile});

  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    const education = PortfolioCatalog.education;
    const trainings = PortfolioCatalog.trainings;
    const languages = PortfolioCatalog.languages;

    return AppCard(
      padding: EdgeInsets.all(
        isMobile ? AppSpacing.space20 : AppSpacing.space24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const StudioSectionLabel(
            icon: Icons.school_outlined,
            label: 'Education',
          ),
          const Gap(AppSpacing.space12),
          AppText(
            education.degree,
            style: AppTextStyles.titleSmall.copyWith(
              fontSize: 15.0,
              fontWeight: FontWeight.w700,
            ),
            color: studio.ink,
          ),
          const Gap(4),
          AppText(
            education.institution,
            style: AppTextStyles.bodyMedium.copyWith(
              fontSize: 14.0,
              fontWeight: FontWeight.w500,
            ),
            color: studio.inkMuted,
          ),
          const Gap(4),
          AppText(
            education.periodAndLocation,
            style: AppTextStyles.monoMeta(
              fontSize: 12.0,
              color: studio.inkSubtle,
            ),
          ),
          const Gap(AppSpacing.space20),
          const StudioDividerLine(),
          const Gap(AppSpacing.space20),
          const StudioSectionLabel(
            icon: Icons.workspace_premium_outlined,
            label: 'Training & certifications',
          ),
          const Gap(AppSpacing.space12),
          for (int i = 0; i < trainings.length; i++) ...[
            if (i > 0) const Gap(10),
            _TrainingTile(entry: trainings[i]),
          ],
          const Gap(AppSpacing.space20),
          const StudioDividerLine(),
          const Gap(AppSpacing.space16),
          const StudioSectionLabel(
            icon: Icons.translate_rounded,
            label: 'Languages',
          ),
          const Gap(AppSpacing.space12),
          Row(
            children: [
              for (int i = 0; i < languages.length; i++) ...[
                if (i > 0) const Gap(AppSpacing.space12),
                Expanded(child: _LanguageChip(item: languages[i])),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _TrainingTile extends StatelessWidget {
  const _TrainingTile({required this.entry});

  final TrainingEntry entry;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: studio.panel,
        borderRadius: BorderRadius.circular(AppRadius.radius12),
        border: Border.all(color: studio.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            entry.title,
            style: AppTextStyles.bodyMedium.copyWith(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
            color: studio.ink,
          ),
          const Gap(3),
          AppText(
            entry.period,
            style: AppTextStyles.monoMeta(
              fontSize: 11.5,
              color: studio.inkSubtle,
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({required this.item});

  final LanguageProficiency item;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: studio.panel,
        borderRadius: BorderRadius.circular(AppRadius.radius12),
        border: Border.all(color: studio.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            item.language,
            style: AppTextStyles.titleSmall.copyWith(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
            color: studio.ink,
          ),
          const Gap(2),
          AppText(
            item.level,
            style: AppTextStyles.labelSmall.copyWith(fontSize: 12.0),
            color: studio.inkSubtle,
          ),
        ],
      ),
    );
  }
}
