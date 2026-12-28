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

  void _step(int delta, int total) {
    setState(() {
      _selectedIndex = (_selectedIndex + delta + total) % total;
    });
  }

  Widget _buildDefaultCover() {
    return const StudioFadeAssetImage(
      assetPath: AppAssets.defaultProjectCover,
      width: double.infinity,
      fit: BoxFit.cover,
      cacheWidth: 1200,
    );
  }

  Widget _buildArrowButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: StudioPressScale(
        pressedScale: 0.92,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.darkCanvas.withValues(alpha: 0.78),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.white.withValues(alpha: 0.18),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.black.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(
                icon,
                size: 20,
                color: AppColors.white,
              ),
            ),
          ),
        ),
      ),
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
    // are never cropped; 16:9 covers and landscape TV frames fill edge-to-edge.
    final bool isPortraitScreen =
        activeShot != null && !activeShot.isCover && !activeShot.isLandscape;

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
                        if (hasGallery) ...[
                          Positioned(
                            left: 10,
                            top: 0,
                            bottom: 0,
                            child: Center(
                              child: _buildArrowButton(
                                icon: Icons.chevron_left_rounded,
                                tooltip: 'Previous screen',
                                onTap: () => _step(-1, gallery.length),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 10,
                            top: 0,
                            bottom: 0,
                            child: Center(
                              child: _buildArrowButton(
                                icon: Icons.chevron_right_rounded,
                                tooltip: 'Next screen',
                                onTap: () => _step(1, gallery.length),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 10,
                            bottom: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.black.withValues(alpha: 0.72),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.radius8),
                                border: Border.all(
                                  color: AppColors.white.withValues(alpha: 0.12),
                                ),
                              ),
                              child: AppText(
                                '${_selectedIndex + 1} / ${gallery.length}',
                                style: AppTextStyles.monoMeta(
                                  fontSize: 11.5,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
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
            height: 82,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: gallery.length,
              separatorBuilder: (_, _) => const Gap(10),
              itemBuilder: (context, index) {
                final shot = gallery[index];
                final selected = index == _selectedIndex;
                return StudioPressScale(
                  pressedScale: 0.96,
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
                        width: 108,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: selected ? studio.brandTint : studio.panel,
                          borderRadius:
                              BorderRadius.circular(AppRadius.radius12),
                          border: Border.all(
                            color: selected ? studio.brand : studio.hairline,
                            width: selected ? 1.5 : 1.0,
                          ),
                        ),
                        child: Column(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.radius8),
                                child: Container(
                                  width: double.infinity,
                                  color: AppColors.darkCanvas,
                                  child: Image.asset(
                                    shot.assetPath,
                                    fit: (shot.isCover || shot.isLandscape)
                                        ? BoxFit.cover
                                        : BoxFit.contain,
                                    cacheWidth: 240,
                                    errorBuilder: (_, _, _) => const Icon(
                                      Icons.image_outlined,
                                      size: 18,
                                      color: AppColors.darkTextMuted,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const Gap(4),
                            AppText(
                              shot.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelSmall.copyWith(
                                fontSize: 11.0,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color:
                                    selected ? studio.brand : studio.inkMuted,
                              ),
                            ),
                          ],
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
