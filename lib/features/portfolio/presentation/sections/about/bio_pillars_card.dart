import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/motion/motion_tokens.dart';
import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/chips/studio_badges.dart';
import 'package:portfolio/core/design_system/widgets/layout/app_card.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_layout.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_responsive_grid.dart';
import 'package:portfolio/core/design_system/widgets/media/app_icon.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/features/portfolio/data/catalog/portfolio_catalog.dart';
import 'package:portfolio/features/portfolio/data/models/about_models.dart';

class BioPillarsCard extends StatelessWidget {
  const BioPillarsCard({
    super.key,
    required this.isMobile,
    required this.twoColumnPillars,
  });

  final bool isMobile;
  final bool twoColumnPillars;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    const pillars = PortfolioCatalog.pillars;

    return AppCard(
      padding: EdgeInsets.all(
        isMobile ? AppSpacing.space20 : AppSpacing.space24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const StudioSectionLabel(
            icon: Icons.layers_outlined,
            label: 'Engineering philosophy',
          ),
          const Gap(AppSpacing.space16),
          AppText(
            PortfolioCatalog.profile.aboutBio,
            style: isMobile
                ? AppTextStyles.bodyMedium.copyWith(fontSize: 14.5, height: 1.65)
                : AppTextStyles.bodyLarge.copyWith(fontSize: 15.8, height: 1.68),
            color: studio.ink,
          ),
          Gap(isMobile ? AppSpacing.space20 : AppSpacing.space24),
          const StudioDividerLine(),
          Gap(isMobile ? AppSpacing.space20 : AppSpacing.space24),
          StudioResponsiveGrid(
            itemCount: pillars.length,
            fixedColumns: twoColumnPillars ? 2 : 1,
            spacing: AppSpacing.space16,
            runSpacing:
                twoColumnPillars ? AppSpacing.space16 : AppSpacing.space12,
            itemBuilder: (_, index, _, _) => _PillarTile(
              pillar: pillars[index],
              fixedHeight: twoColumnPillars,
            ),
          ),
        ],
      ),
    );
  }
}

class _PillarTile extends StatefulWidget {
  const _PillarTile({
    required this.pillar,
    required this.fixedHeight,
  });

  final EngineeringPillar pillar;
  final bool fixedHeight;

  @override
  State<_PillarTile> createState() => _PillarTileState();
}

class _PillarTileState extends State<_PillarTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: StudioMotion.duration(context, StudioMotion.fast),
        curve: StudioMotion.easeOut,
        constraints: BoxConstraints(minHeight: widget.fixedHeight ? 128 : 0),
        padding: const EdgeInsets.all(AppSpacing.space16),
        decoration: BoxDecoration(
          color: studio.panel,
          borderRadius: BorderRadius.circular(AppRadius.radius12),
          border: Border.all(
            color: _isHovered ? studio.brandBorder : studio.hairline,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StudioIconBadge(
                  icon: AppIconData.material(widget.pillar.icon),
                  isHovered: _isHovered,
                  useCardSurfaceWhenIdle: true,
                  alwaysBrandIcon: true,
                ),
                const Gap(AppSpacing.space12),
                Expanded(
                  child: AppText(
                    widget.pillar.title,
                    style: AppTextStyles.titleSmall.copyWith(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                    color: studio.ink,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const Gap(AppSpacing.space12),
            AppText(
              widget.pillar.description,
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: 13.0,
                height: 1.5,
              ),
              color: studio.inkMuted,
            ),
          ],
        ),
      ),
    );
  }
}
