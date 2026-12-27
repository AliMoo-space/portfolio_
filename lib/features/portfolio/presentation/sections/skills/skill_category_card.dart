import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/chips/studio_badges.dart';
import 'package:portfolio/core/design_system/widgets/layout/app_card.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_layout.dart';
import 'package:portfolio/core/design_system/widgets/media/app_icon.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/features/portfolio/data/models/skill_models.dart';

class SkillCategoryCard extends StatefulWidget {
  const SkillCategoryCard({
    super.key,
    required this.category,
    this.minHeight,
  });

  final SkillCategory category;
  final double? minHeight;

  @override
  State<SkillCategoryCard> createState() => _SkillCategoryCardState();
}

class _SkillCategoryCardState extends State<SkillCategoryCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    final category = widget.category;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AppCard(
        animate: true,
        isHovered: _isHovered,
        duration: const Duration(milliseconds: 170),
        constraints: BoxConstraints(minHeight: widget.minHeight ?? 0),
        padding: const EdgeInsets.all(AppSpacing.space20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StudioIconBadge(
                  icon: AppIconData.material(category.icon),
                  isHovered: _isHovered,
                  alwaysBrandIcon: true,
                ),
                const Gap(AppSpacing.space12),
                Expanded(
                  child: AppText(
                    category.title,
                    style: AppTextStyles.titleSmall.copyWith(
                      fontSize: 15.0,
                      fontWeight: FontWeight.w700,
                    ),
                    color: studio.ink,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Gap(AppSpacing.space8),
                StudioTagChip(
                  label: '${category.skills.length}',
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                ),
              ],
            ),
            const Gap(AppSpacing.space16),
            const StudioDividerLine(),
            const Gap(AppSpacing.space16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final skillName in category.skills)
                  StudioTagChip(
                    label: skillName,
                    mono: false,
                    fontSize: 12.8,
                    radius: AppRadius.radius8,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    usePrimaryInk: true,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
