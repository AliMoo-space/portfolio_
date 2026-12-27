import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/widgets/chips/studio_badges.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_layout.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_responsive_grid.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/features/portfolio/data/catalog/portfolio_catalog.dart';
import 'package:portfolio/features/portfolio/presentation/sections/skills/skill_card.dart';
import 'package:portfolio/features/portfolio/presentation/sections/skills/skill_category_card.dart';

export 'skill_card.dart' show SkillCard;

class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final width = context.viewportWidth;
    final isMobile = StudioLayout.isMobile(width);
    final verticalPad = StudioLayout.sectionVerticalPadding(width);
    const featured = PortfolioCatalog.featuredSkills;
    const categories = PortfolioCatalog.skillCategories;

    return Container(
      width: double.infinity,
      color: context.studio.canvas,
      padding: EdgeInsets.symmetric(vertical: verticalPad),
      child: StudioContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const StudioSectionHeader(
              title: 'Technical Stack',
              subtitle:
                  'Core frameworks, architecture patterns, and production tools I work with daily.',
            ),
            Gap(isMobile ? AppSpacing.space24 : AppSpacing.space40),
            const StudioSectionLabel(label: 'Core stack'),
            const Gap(AppSpacing.space12),
            StudioResponsiveGrid(
              itemCount: featured.length,
              columnsForWidth: (w) => w >= 920 ? 4 : (w >= 480 ? 2 : 1),
              spacing: AppSpacing.space12,
              runSpacing: AppSpacing.space12,
              itemBuilder: (_, index, _, columns) => SizedBox(
                height: columns == 1 ? 64 : 70,
                child: SkillCard(skill: featured[index]),
              ),
            ),
            Gap(isMobile ? AppSpacing.space32 : AppSpacing.space40),
            StudioSectionLabel(
              label: 'Domains & competencies',
              meta: '${PortfolioCatalog.totalTechnologiesCount} technologies',
            ),
            const Gap(AppSpacing.space12),
            StudioResponsiveGrid(
              itemCount: categories.length,
              columnsForWidth: (w) => w >= 960 ? 3 : (w >= 600 ? 2 : 1),
              spacing: AppSpacing.space16,
              runSpacing: AppSpacing.space16,
              itemBuilder: (_, index, _, columns) => RepaintBoundary(
                child: SkillCategoryCard(
                  category: categories[index],
                  minHeight: columns == 1
                      ? null
                      : (columns == 3 ? 216.0 : 204.0),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
