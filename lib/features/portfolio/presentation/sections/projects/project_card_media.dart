import 'package:flutter/material.dart';

import 'package:portfolio/core/constants/app_assets.dart';
import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/motion/motion_tokens.dart';
import 'package:portfolio/core/design_system/widgets/chips/studio_badges.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_layout.dart';
import 'package:portfolio/core/design_system/widgets/media/studio_fade_image.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/core/utils/external_url_launcher.dart';
import 'package:portfolio/features/portfolio/data/models/project_model.dart';

IconData iconForProject(String name) {
  final lower = name.toLowerCase();
  if (lower.contains('trendora') ||
      lower.contains('store') ||
      lower.contains('shop') ||
      lower.contains('cosmetics')) {
    return Icons.shopping_bag_outlined;
  }
  if (lower.contains('rental') || lower.contains('home')) {
    return Icons.home_work_outlined;
  }
  if (lower.contains('etihad') || lower.contains('bus')) {
    return Icons.directions_bus_rounded;
  }
  if (lower.contains('amizan') ||
      lower.contains('expense') ||
      lower.contains('finance')) {
    return Icons.account_balance_wallet_outlined;
  }
  if (lower.contains('serv5') || lower.contains('workwise')) {
    return Icons.badge_outlined;
  }
  if (lower.contains('islam') || lower.contains('discover')) {
    return Icons.mosque_outlined;
  }
  if (lower.contains('primo') || lower.contains('tv')) {
    return Icons.live_tv_rounded;
  }
  return Icons.devices_rounded;
}

/// 16:9 project cover stage with subtle zoom on hover, tonal vignette,
/// and clickable store badges or category pill.
class ProjectCardMedia extends StatelessWidget {
  const ProjectCardMedia({
    super.key,
    required this.project,
    required this.isHovered,
    required this.cacheWidth,
  });

  final ProjectModel project;
  final bool isHovered;
  final int cacheWidth;

  Widget _buildDefaultCover() {
    return StudioFadeAssetImage(
      assetPath: AppAssets.defaultProjectCover,
      width: double.infinity,
      fit: BoxFit.cover,
      cacheWidth: cacheWidth,
    );
  }

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    final disableAnimations = context.disableAnimations;

    final bool hasCustomAsset = project.imageAsset != null;
    final bool hasCustomNetwork = !hasCustomAsset &&
        project.imageUrl != null &&
        project.imageUrl!.startsWith('http');
    final bool usingDefaultCover = !hasCustomAsset && !hasCustomNetwork;

    final Widget visual;
    if (hasCustomAsset) {
      visual = StudioFadeAssetImage(
        assetPath: project.imageAsset!,
        width: double.infinity,
        fit: BoxFit.cover,
        cacheWidth: cacheWidth,
        errorBuilder: (_, _, _) => _buildDefaultCover(),
      );
    } else if (hasCustomNetwork) {
      visual = StudioFadeNetworkImage(
        imageUrl: project.imageUrl!,
        width: double.infinity,
        fit: BoxFit.cover,
        cacheWidth: cacheWidth,
        errorBuilder: (_, _, _) => _buildDefaultCover(),
      );
    } else {
      visual = _buildDefaultCover();
    }

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: studio.panel,
            child: AnimatedScale(
              scale: (isHovered && !disableAnimations) ? 1.035 : 1.0,
              duration: StudioMotion.duration(
                context,
                const Duration(milliseconds: 300),
              ),
              curve: StudioMotion.easeOut,
              child: visual,
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.55, 1.0],
                    colors: [
                      AppColors.transparent,
                      AppColors.black.withValues(
                        alpha: usingDefaultCover ? 0.35 : 0.16,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: StudioDividerLine(),
          ),
          if (project.hasStoreLinks)
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (project.appStoreUrl != null)
                    StudioPillBadge(
                      icon: Icons.apple_rounded,
                      label: 'App Store',
                      tooltip: 'Open on App Store',
                      backgroundColor: AppColors.appStoreBlue,
                      foregroundColor: AppColors.white,
                      showShadow: true,
                      onTap: () => openExternalUrl(project.appStoreUrl!),
                    ),
                  if (project.playStoreUrl != null)
                    StudioPillBadge(
                      icon: Icons.shop_rounded,
                      label: 'Google Play',
                      tooltip: 'Open on Google Play',
                      backgroundColor: AppColors.playStoreEmerald,
                      foregroundColor: AppColors.white,
                      showShadow: true,
                      onTap: () => openExternalUrl(project.playStoreUrl!),
                    ),
                ],
              ),
            )
          else
            Positioned(
              top: 12,
              left: 12,
              child: StudioPillBadge(
                icon: iconForProject(project.name),
                label: project.resolvedCategory,
                backgroundColor: AppColors.darkCanvas.withValues(alpha: 0.80),
                foregroundColor: AppColors.darkTextPrimary,
                iconColor: AppColors.studioTealBright,
                borderColor: AppColors.white.withValues(alpha: 0.14),
              ),
            ),
          if (project.gallery.length > 1)
            Positioned(
              right: 12,
              bottom: 12,
              child: StudioPillBadge(
                icon: Icons.photo_library_outlined,
                label: '${project.gallery.length} screens',
                backgroundColor: AppColors.darkCanvas.withValues(alpha: 0.82),
                foregroundColor: AppColors.darkTextPrimary,
                iconColor: AppColors.studioTealBright,
                borderColor: AppColors.white.withValues(alpha: 0.16),
              ),
            ),
        ],
      ),
    );
  }
}
