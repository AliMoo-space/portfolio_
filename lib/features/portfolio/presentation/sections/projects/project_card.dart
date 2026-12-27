import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/motion/motion_tokens.dart';
import 'package:portfolio/core/design_system/motion/studio_cursor_sheen.dart';
import 'package:portfolio/core/design_system/motion/studio_interactions.dart';
import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/buttons/studio_square_action_button.dart';
import 'package:portfolio/core/design_system/widgets/chips/studio_badges.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_layout.dart';
import 'package:portfolio/core/design_system/widgets/media/app_icon.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/core/utils/external_url_launcher.dart';
import 'package:portfolio/features/portfolio/data/models/project_model.dart';
import 'package:portfolio/features/portfolio/presentation/sections/projects/project_card_media.dart';
import 'package:portfolio/features/portfolio/presentation/widgets/modal/project_detail_modal.dart';

/// Unified, pixel-aligned project showcase card.
class ProjectCard extends StatefulWidget {
  const ProjectCard({
    super.key,
    required this.project,
  });

  final ProjectModel project;

  @override
  State<ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<ProjectCard> {
  bool _isHovered = false;

  List<Widget> _buildActionButtons(BuildContext context) {
    final studio = context.studio;
    final project = widget.project;
    final buttons = <Widget>[
      if (project.appStoreUrl != null)
        StudioSquareActionButton(
          icon: const AppIconData.fa(FontAwesomeIcons.appStoreIos),
          tooltip: 'View on App Store',
          iconSize: 14.0,
          hoverAccentColor: studio.storeBlue,
          onTap: () => openExternalUrl(project.appStoreUrl!),
        ),
      if (project.playStoreUrl != null)
        StudioSquareActionButton(
          icon: const AppIconData.fa(FontAwesomeIcons.googlePlay),
          tooltip: 'View on Google Play',
          iconSize: 14.0,
          hoverAccentColor: AppColors.playStoreEmerald,
          onTap: () => openExternalUrl(project.playStoreUrl!),
        ),
      if (project.htmlUrl.isNotEmpty)
        StudioSquareActionButton(
          icon: const AppIconData.fa(FontAwesomeIcons.github),
          tooltip: 'View on GitHub',
          iconSize: 14.0,
          onTap: () => openExternalUrl(project.htmlUrl),
        ),
    ];

    if (buttons.isEmpty) return const [];

    return [
      for (int i = 0; i < buttons.length; i++) ...[
        if (i > 0) const Gap(6),
        buttons[i],
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    final viewportWidth = context.viewportWidth;
    final isMobile = StudioLayout.isMobile(viewportWidth);
    final coverCacheWidth = StudioLayout.coverCacheWidth(viewportWidth);
    final disableAnimations = context.disableAnimations;
    final project = widget.project;

    final stackTags = project.resolvedTechStack
        .where((tag) => tag.toLowerCase() != project.language?.toLowerCase())
        .take(3)
        .toList();

    return StudioPressScale(
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => showProjectDetailModal(context, project),
          child: AnimatedContainer(
            duration: StudioMotion.duration(
              context,
              const Duration(milliseconds: 200),
            ),
            curve: StudioMotion.easeOut,
            transform: Matrix4.translationValues(
              0,
              (_isHovered && !disableAnimations) ? -4.0 : 0.0,
              0,
            ),
            decoration: studio.cardDecoration(
              radius: AppRadius.radius16,
              isHovered: _isHovered,
              boxShadow: studio.cardShadow(
                isHovered: _isHovered,
                hoverBlurRadius: 24,
                hoverOffsetY: 12,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.radius16),
              child: StudioCursorSheen(
                sheenColor: studio.isDark ? AppColors.white : studio.brand,
                maxAlpha: studio.isDark ? 0.055 : 0.045,
                radius: 220,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProjectCardMedia(
                      project: project,
                      isHovered: _isHovered,
                      cacheWidth: coverCacheWidth,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.space16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: AppText(
                                  project.title,
                                  style: AppTextStyles.cardHeading(
                                    fontSize: isMobile ? 17.5 : 18.0,
                                    color: _isHovered
                                        ? studio.brand
                                        : studio.ink,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const Gap(AppSpacing.space8),
                              ..._buildActionButtons(context),
                            ],
                          ),
                          const Gap(AppSpacing.space8),
                          ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 40),
                            child: AppText(
                              project.description.isNotEmpty
                                  ? project.description
                                  : 'A dedicated Flutter project focusing on clean architecture and reliable UX.',
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontSize: 13.5,
                                height: 1.45,
                              ),
                              color: studio.inkMuted,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const Gap(10),
                          SizedBox(
                            height: 26,
                            child: ClipRect(
                              child: Row(
                                children: [
                                  for (int i = 0; i < stackTags.length; i++) ...[
                                    if (i > 0) const Gap(6),
                                    Flexible(
                                      child: StudioTagChip(
                                        label: stackTags[i],
                                        fontSize: 11.0,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const Gap(10),
                          const StudioDividerLine(),
                          const Gap(10),
                          Row(
                            children: [
                              if (project.language != null) ...[
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: studio.brand,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const Gap(6),
                                AppText(
                                  project.language!,
                                  style: AppTextStyles.monoMeta(
                                    fontSize: 12.0,
                                    color: studio.inkMuted,
                                  ),
                                ),
                              ],
                              const Spacer(),
                              AppText(
                                'View details',
                                style: AppTextStyles.labelSmall.copyWith(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                                color: _isHovered
                                    ? studio.brand
                                    : studio.inkSubtle,
                              ),
                              const Gap(4),
                              StudioIconNudge(
                                active: _isHovered,
                                offset: const Offset(2.5, -2.5),
                                child: Icon(
                                  Icons.north_east_rounded,
                                  size: 13.5,
                                  color: _isHovered
                                      ? studio.brand
                                      : studio.inkSubtle,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
