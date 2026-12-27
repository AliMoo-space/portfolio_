import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/constants/app_assets.dart';
import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/motion/motion_tokens.dart';
import 'package:portfolio/core/design_system/motion/studio_interactions.dart';
import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/media/app_image_viewer.dart';
import 'package:portfolio/core/design_system/widgets/media/studio_fade_image.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/features/portfolio/data/models/project_model.dart';

/// Interactive project media stage with structured screenshot gallery tabs.
class ProjectGalleryPreview extends StatefulWidget {
  const ProjectGalleryPreview({super.key, required this.project});

  final ProjectModel project;

  @override
  State<ProjectGalleryPreview> createState() => _ProjectGalleryPreviewState();
}

class _ProjectGalleryPreviewState extends State<ProjectGalleryPreview> {
  int _selectedIndex = 0;

  Widget _buildDefaultCover() {
    return const StudioFadeAssetImage(
      assetPath: AppAssets.defaultProjectCover,
      width: double.infinity,
      fit: BoxFit.cover,
      cacheWidth: 1200,
    );
  }

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    final project = widget.project;
    final gallery = project.gallery;
    final bool hasGallery = gallery.length > 1;
    final ProjectScreenshot? activeShot = hasGallery
        ? gallery[_selectedIndex.clamp(0, gallery.length - 1)]
        : null;

    final bool hasCustomAsset =
        activeShot != null || project.imageAsset != null;
    final bool hasCustomNetwork = !hasCustomAsset &&
        project.imageUrl != null &&
        project.imageUrl!.startsWith('http');

    final String? effectiveAsset = activeShot?.assetPath ??
        project.imageAsset ??
        (hasCustomNetwork ? null : AppAssets.defaultProjectCover);
    final String? effectiveUrl = hasCustomNetwork ? project.imageUrl : null;

    // Portrait app screenshots use BoxFit.contain on dark stage so text/charts
    // are never cropped; 16:9 cover assets fill edge-to-edge.
    final bool isPortraitScreen = activeShot != null && !activeShot.isCover;

    final Widget imageWidget;
    if (effectiveAsset != null) {
      imageWidget = StudioFadeAssetImage(
        assetPath: effectiveAsset,
        width: double.infinity,
        fit: isPortraitScreen ? BoxFit.contain : BoxFit.cover,
        cacheWidth: isPortraitScreen ? 900 : 1200,
        errorBuilder: (_, _, _) => _buildDefaultCover(),
      );
    } else if (effectiveUrl != null) {
      imageWidget = StudioFadeNetworkImage(
        imageUrl: effectiveUrl,
        width: double.infinity,
        fit: BoxFit.cover,
        cacheWidth: 1200,
        errorBuilder: (_, _, _) => _buildDefaultCover(),
      );
    } else {
      imageWidget = _buildDefaultCover();
    }

    final mediaKey =
        ValueKey<String>(effectiveAsset ?? effectiveUrl ?? 'default');
    final switchDuration = StudioMotion.duration(context, StudioMotion.normal);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => showAppImageViewer(
              context,
              imageAsset: effectiveAsset,
              imageUrl: effectiveUrl,
            ),
            child: AnimatedSize(
              duration: switchDuration,
              curve: StudioMotion.easeOut,
              alignment: Alignment.topCenter,
              child: AspectRatio(
                aspectRatio: isPortraitScreen ? 4 / 3 : 16 / 9,
                child: AnimatedContainer(
                  duration: switchDuration,
                  curve: StudioMotion.easeOut,
                  decoration: BoxDecoration(
                    color:
                        isPortraitScreen ? AppColors.darkCanvas : studio.panel,
                    borderRadius: BorderRadius.circular(AppRadius.radius12),
                    border: Border.all(color: studio.hairline),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.radius12),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AnimatedSwitcher(
                          duration: switchDuration,
                          switchInCurve: StudioMotion.easeOut,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (child, animation) {
                            if (context.disableAnimations) return child;
                            return FadeTransition(
                              opacity: animation,
                              child: ScaleTransition(
                                scale: Tween<double>(begin: 0.985, end: 1.0)
                                    .animate(animation),
                                child: child,
                              ),
                            );
                          },
                          child: SizedBox.expand(
                            key: mediaKey,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: isPortraitScreen ? 10 : 0,
                              ),
                              child: imageWidget,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 10,
                          bottom: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.black.withValues(alpha: 0.68),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.radius8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.zoom_in_rounded,
                                  size: 14,
                                  color: AppColors.white,
                                ),
                                const Gap(5),
                                AppText(
                                  'Inspect preview',
                                  style: AppTextStyles.labelSmall.copyWith(
                                    fontSize: 11.5,
                                    color: AppColors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (hasGallery) ...[
          const Gap(AppSpacing.space12),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: gallery.length,
              separatorBuilder: (_, _) => const Gap(8),
              itemBuilder: (context, index) {
                final selected = index == _selectedIndex;
                return StudioPressScale(
                  pressedScale: 0.95,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedIndex = index),
                      child: AnimatedContainer(
                        duration: StudioMotion.duration(
                          context,
                          StudioMotion.fast,
                        ),
                        curve: StudioMotion.easeOut,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? studio.brandTint : studio.panel,
                          borderRadius:
                              BorderRadius.circular(AppRadius.radius8),
                          border: Border.all(
                            color: selected ? studio.brand : studio.hairline,
                          ),
                        ),
                        child: Center(
                          child: AppText(
                            gallery[index].label,
                            style: AppTextStyles.labelSmall.copyWith(
                              fontSize: 12.0,
                              fontWeight:
                                  selected ? FontWeight.w600 : FontWeight.w500,
                              color: selected ? studio.brand : studio.inkMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
