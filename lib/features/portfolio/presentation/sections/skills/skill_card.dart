import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/chips/studio_badges.dart';
import 'package:portfolio/core/design_system/widgets/layout/app_card.dart';
import 'package:portfolio/core/design_system/widgets/media/app_icon.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/features/portfolio/data/models/skill_models.dart';

class SkillCard extends StatefulWidget {
  const SkillCard({
    super.key,
    required this.skill,
  });

  final FeaturedSkill skill;

  @override
  State<SkillCard> createState() => _SkillCardState();
}

class _SkillCardState extends State<SkillCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    final isFa = widget.skill.icon is FontAwesomeAppIconData;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AppCard(
        animate: true,
        isHovered: _isHovered,
        borderRadius: AppRadius.radius12,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space16,
          vertical: AppSpacing.space12,
        ),
        boxShadow: studio.cardShadow(
          isHovered: _isHovered,
          blurRadius: 10,
          hoverBlurRadius: 16,
          offsetY: 3,
          hoverOffsetY: 6,
        ),
        child: Row(
          children: [
            StudioIconBadge(
              icon: widget.skill.icon,
              isHovered: _isHovered,
              size: 38,
              iconSize: isFa ? 16 : 18,
            ),
            const Gap(AppSpacing.space12),
            Expanded(
              child: AppText(
                widget.skill.name,
                style: AppTextStyles.titleSmall.copyWith(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
                color: _isHovered ? studio.brand : studio.ink,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
