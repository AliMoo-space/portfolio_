import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/constants/app_assets.dart';
import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/motion/motion_tokens.dart';
import 'package:portfolio/core/design_system/motion/studio_cursor_sheen.dart';
import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/buttons/studio_square_action_button.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_layout.dart';
import 'package:portfolio/core/design_system/widgets/media/app_image_viewer.dart';
import 'package:portfolio/core/design_system/widgets/media/studio_fade_image.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/core/utils/external_url_launcher.dart';
import 'package:portfolio/features/portfolio/data/catalog/portfolio_catalog.dart';

/// Editorial studio portrait frame showcasing the formal portrait with
/// clean architectural bezel and integrated social quick-links on desktop.
class ProfilePhotoHero extends StatefulWidget {
  const ProfilePhotoHero({
    super.key,
    required this.size,
    required this.isMobile,
    this.disableAnimations,
    this.onSocialTap,
  });

  final Size size;
  final bool isMobile;
  final bool? disableAnimations;
  final ValueChanged<String>? onSocialTap;

  @override
  State<ProfilePhotoHero> createState() => _ProfilePhotoHeroState();
}

class _ProfilePhotoHeroState extends State<ProfilePhotoHero> {
  bool _isHovered = false;

  void _openUrl(String url) {
    final handler = widget.onSocialTap;
    if (handler != null) {
      handler(url);
      return;
    }
    openExternalUrl(url);
  }

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    final disableAnimations =
        widget.disableAnimations ?? context.disableAnimations;

    if (widget.isMobile) {
      return _buildMobileThumbnail(context);
    }

    final isDesktop = StudioLayout.isDesktop(widget.size.width);
    final double frameWidth =
        isDesktop ? (widget.size.width * 0.28).clamp(350.0, 440.0) : 240.0;
    final double photoHeight =
        isDesktop ? (frameWidth * 1.12).clamp(390.0, 485.0) : 278.0;
    const profile = PortfolioCatalog.profile;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.radius20),
      child: StudioCursorSheen(
        sheenColor: studio.isDark ? AppColors.white : studio.brand,
        maxAlpha: studio.isDark ? 0.06 : 0.05,
        radius: 260,
        child: Container(
          width: frameWidth,
          padding: const EdgeInsets.all(AppSpacing.space12),
          decoration: BoxDecoration(
            color: studio.card,
            borderRadius: BorderRadius.circular(AppRadius.radius20),
            border: Border.all(
              color: _isHovered ? studio.hairlineStrong : studio.hairline,
            ),
            boxShadow: studio.isDark
                ? [
                    BoxShadow(
                      color: AppColors.black.withValues(alpha: 0.32),
                      blurRadius: 28,
                      offset: const Offset(0, 14),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: AppColors.black.withValues(alpha: 0.06),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildInteractivePhoto(context, photoHeight, disableAnimations),
              if (isDesktop) ...[
                const Gap(AppSpacing.space12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              profile.portraitTitle,
                              style: AppTextStyles.labelMedium.copyWith(
                                fontSize: 13.0,
                                fontWeight: FontWeight.w600,
                              ),
                              color: studio.ink,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const Gap(2),
                            AppText(
                              profile.portraitSubtitle,
                              style: AppTextStyles.labelSmall.copyWith(
                                fontSize: 12.0,
                              ),
                              color: studio.inkSubtle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const Gap(AppSpacing.space8),
                      for (int i = 0; i < profile.heroSocials.length; i++) ...[
                        if (i > 0) const Gap(6),
                        StudioSquareActionButton(
                          icon: profile.heroSocials[i].icon,
                          tooltip: profile.heroSocials[i].label,
                          onTap: () => _openUrl(profile.heroSocials[i].url),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobileThumbnail(BuildContext context) {
    final studio = context.studio;
    final double w = widget.size.width < 360 ? 102.0 : 112.0;
    final double h = widget.size.width < 360 ? 124.0 : 136.0;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => showAppImageViewer(
          context,
          imageAsset: AppAssets.portraitFormal,
        ),
        child: Container(
          width: w,
          height: h,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: studio.card,
            borderRadius: BorderRadius.circular(AppRadius.radius16),
            border: Border.all(color: studio.hairline),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.radius12),
            child: const StudioFadeAssetImage(
              assetPath: AppAssets.portraitFormal,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              cacheWidth: 360,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInteractivePhoto(
    BuildContext context,
    double photoHeight,
    bool disableAnimations,
  ) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () => showAppImageViewer(
          context,
          imageAsset: AppAssets.portraitFormal,
        ),
        child: SizedBox(
          width: double.infinity,
          height: photoHeight,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.radius12),
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedScale(
                  scale: (_isHovered && !disableAnimations) ? 1.028 : 1.0,
                  duration: StudioMotion.duration(
                    context,
                    const Duration(milliseconds: 300),
                  ),
                  curve: StudioMotion.easeOut,
                  child: const StudioFadeAssetImage(
                    assetPath: AppAssets.portraitFormal,
                    fit: BoxFit.cover,
                    alignment: Alignment(0, -0.35),
                    cacheWidth: 880,
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: AnimatedOpacity(
                    opacity: _isHovered ? 1.0 : 0.0,
                    duration: StudioMotion.duration(context, StudioMotion.fast),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: AppColors.black.withValues(alpha: 0.58),
                        borderRadius: BorderRadius.circular(AppRadius.radius8),
                        border: Border.all(
                          color: AppColors.white.withValues(alpha: 0.20),
                        ),
                      ),
                      child: const Icon(
                        Icons.open_in_full_rounded,
                        size: 15,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
