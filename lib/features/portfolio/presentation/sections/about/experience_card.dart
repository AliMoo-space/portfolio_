import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/chips/studio_badges.dart';
import 'package:portfolio/core/design_system/widgets/layout/app_card.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/features/portfolio/data/catalog/portfolio_catalog.dart';
import 'package:portfolio/features/portfolio/data/models/about_models.dart';

class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key, required this.isMobile});

  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    const experiences = PortfolioCatalog.experiences;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StudioSectionLabel(
          icon: Icons.work_outline_rounded,
          label: 'Work experience',
          meta: '${experiences.length} roles',
        ),
        const Gap(AppSpacing.space16),
        for (int i = 0; i < experiences.length; i++) ...[
          if (i > 0) const Gap(AppSpacing.space16),
          _ExperienceCard(item: experiences[i], isMobile: isMobile),
        ],
      ],
    );
  }
}

class _ExperienceCard extends StatefulWidget {
  const _ExperienceCard({
    required this.item,
    required this.isMobile,
  });

  final ExperienceItem item;
  final bool isMobile;

  @override
  State<_ExperienceCard> createState() => _ExperienceCardState();
}

class _ExperienceCardState extends State<_ExperienceCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AppCard(
        animate: true,
        isHovered: _isHovered,
        duration: const Duration(milliseconds: 170),
        padding: EdgeInsets.all(
          widget.isMobile ? AppSpacing.space20 : AppSpacing.space24,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool isWide = constraints.maxWidth >= 680;
            final metaColumn = _buildMetaColumn(context, item);
            final detailColumn = _buildDetailColumn(context, item, isWide);

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 210, child: metaColumn),
                  const Gap(AppSpacing.space24),
                  Expanded(child: detailColumn),
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                metaColumn,
                const Gap(AppSpacing.space12),
                detailColumn,
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildMetaColumn(BuildContext context, ExperienceItem item) {
    final studio = context.studio;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (item.isCurrent) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.liveIndicator.withValues(
                alpha: studio.isDark ? 0.14 : 0.10,
              ),
              borderRadius: BorderRadius.circular(AppRadius.radius6),
              border: Border.all(
                color: AppColors.liveIndicator.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.liveIndicator,
                    shape: BoxShape.circle,
                  ),
                ),
                const Gap(6),
                AppText(
                  'Current role',
                  style: AppTextStyles.labelSmall.copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: studio.isDark
                        ? AppColors.liveIndicator
                        : AppColors.success,
                  ),
                ),
              ],
            ),
          ),
          const Gap(AppSpacing.space8),
        ],
        AppText(
          item.period,
          style: AppTextStyles.monoMeta(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: studio.ink,
          ),
        ),
        const Gap(4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 13.5,
              color: studio.inkSubtle,
            ),
            const Gap(4),
            Flexible(
              child: AppText(
                item.location,
                style: AppTextStyles.bodySmall.copyWith(fontSize: 13.0),
                color: studio.inkSubtle,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDetailColumn(
    BuildContext context,
    ExperienceItem item,
    bool isWide,
  ) {
    final studio = context.studio;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.space8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppText(
              item.role,
              style: AppTextStyles.cardHeading(
                fontSize: isWide ? 20.0 : 18.0,
                color: studio.ink,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: studio.brandTint,
                borderRadius: BorderRadius.circular(AppRadius.radius6),
                border: Border.all(color: studio.brandBorder),
              ),
              child: AppText(
                item.company,
                style: AppTextStyles.labelSmall.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: studio.brand,
                ),
              ),
            ),
          ],
        ),
        const Gap(AppSpacing.space12),
        AppText(
          item.description,
          style: AppTextStyles.bodyMedium.copyWith(
            fontSize: 14.2,
            height: 1.62,
          ),
          color: studio.inkMuted,
        ),
        const Gap(AppSpacing.space16),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final tag in item.tags) StudioTagChip(label: tag),
          ],
        ),
      ],
    );
  }
}
