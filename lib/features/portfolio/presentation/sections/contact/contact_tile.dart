import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/motion/motion_tokens.dart';
import 'package:portfolio/core/design_system/motion/studio_interactions.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/chips/studio_badges.dart';
import 'package:portfolio/core/design_system/widgets/media/app_icon.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';

class ContactTile extends StatefulWidget {
  const ContactTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final AppIconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  State<ContactTile> createState() => _ContactTileState();
}

class _ContactTileState extends State<ContactTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;

    return StudioPressScale(
      pressedScale: 0.99,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: Material(
          color: AppColors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            hoverColor: AppColors.transparent,
            child: AnimatedContainer(
              duration: StudioMotion.duration(
                context,
                const Duration(milliseconds: 150),
              ),
              color: _isHovered ? studio.elevated : AppColors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: Row(
                children: [
                  StudioIconBadge(
                    icon: widget.icon,
                    isHovered: _isHovered,
                    size: 36,
                    iconSize: 14.5,
                    useCardSurfaceWhenIdle: true,
                    idleIconColor: studio.inkMuted,
                  ),
                  const Gap(AppSpacing.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          widget.label,
                          style: AppTextStyles.labelSmall.copyWith(
                            fontSize: 11.5,
                          ),
                          color: studio.inkSubtle,
                        ),
                        const Gap(2),
                        AppText(
                          widget.value,
                          style: AppTextStyles.titleSmall.copyWith(
                            fontSize: 14.2,
                            fontWeight: FontWeight.w600,
                          ),
                          color: _isHovered ? studio.brand : studio.ink,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const Gap(AppSpacing.space8),
                  StudioIconNudge(
                    active: _isHovered,
                    offset: const Offset(2.0, -2.0),
                    child: Icon(
                      Icons.north_east_rounded,
                      size: 15,
                      color: _isHovered ? studio.brand : studio.inkSubtle,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
