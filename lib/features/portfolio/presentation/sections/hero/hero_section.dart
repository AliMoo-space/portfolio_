import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/motion/studio_motion.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/buttons/studio_square_action_button.dart';
import 'package:portfolio/core/design_system/widgets/chips/studio_badges.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_layout.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/core/utils/external_url_launcher.dart';
import 'package:portfolio/features/portfolio/data/catalog/portfolio_catalog.dart';
import 'package:portfolio/features/portfolio/presentation/sections/hero/hero_cta_buttons.dart';
import 'package:portfolio/features/portfolio/presentation/sections/hero/hero_portrait_frame.dart';
import 'package:portfolio/features/portfolio/presentation/sections/hero/hero_proof_strip.dart';

export 'hero_cta_buttons.dart' show DownloadCvButton;
export 'hero_portrait_frame.dart' show ProfilePhotoHero;

class HeroSection extends StatelessWidget {
  const HeroSection({
    super.key,
    required this.onCheckOutTap,
    this.topOffset = 0,
    this.introReleased = true,
  });

  final VoidCallback onCheckOutTap;
  final double topOffset;
  final bool introReleased;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final studio = context.studio;
    final isMobile = StudioLayout.isMobile(size.width);
    final isDesktop = StudioLayout.isDesktop(size.width);
    final reduceAmbient = StudioMotion.shouldReduceAmbient(context);
    final scrollOffset = StudioScrollScope.maybeOf(context)?.scrollOffset;

    final topInset = topOffset + (isMobile ? 20.0 : 32.0);
    final bottomInset = isMobile ? 44.0 : 56.0;
    final double desktopMinHeight =
        isDesktop ? size.height.clamp(620.0, 960.0) : 0.0;

    final radialBackdrop = DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(-0.75, -0.85),
          radius: 1.15,
          colors: [
            studio.brand.withValues(alpha: studio.isDark ? 0.065 : 0.045),
            studio.canvas,
          ],
        ),
      ),
    );

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: desktopMinHeight),
      color: studio.canvas,
      child: Stack(
        alignment: isDesktop ? Alignment.center : Alignment.topCenter,
        children: [
          Positioned.fill(
            child: ClipRect(
              child: IgnorePointer(
                child: (isDesktop && scrollOffset != null && !reduceAmbient)
                    ? ValueListenableBuilder<double>(
                        valueListenable: scrollOffset,
                        builder: (context, offset, child) {
                          final shift = (offset * 0.08).clamp(0.0, 28.0);
                          return Transform.translate(
                            offset: Offset(0, -shift),
                            child: child,
                          );
                        },
                        child: radialBackdrop,
                      )
                    : radialBackdrop,
              ),
            ),
          ),
          StudioContainer(
            padding: EdgeInsets.fromLTRB(
              StudioLayout.horizontalPadding(size.width),
              topInset,
              StudioLayout.horizontalPadding(size.width),
              bottomInset,
            ),
            child: isDesktop
                ? _buildDesktopLayout(context, size, reduceAmbient, scrollOffset)
                : _buildCompactLayout(context, size, isMobile),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(
    BuildContext context,
    Size size,
    bool reduceAmbient,
    ValueListenable<double>? scrollOffset,
  ) {
    final studio = context.studio;
    const profile = PortfolioCatalog.profile;
    final released = introReleased || reduceAmbient;

    final leftColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        StudioEntrance(
          released: released,
          offsetY: 12,
          child: StudioAvailabilityBadge(
            label: profile.availabilityLabel,
            disableAnimations: context.disableAnimations,
          ),
        ),
        const Gap(AppSpacing.space24),
        StudioEntrance(
          released: released,
          delay: const Duration(milliseconds: 70),
          offsetY: 20,
          child: Semantics(
            header: true,
            child: AppText(
              profile.name,
              style: AppTextStyles.heroName(
                fontSize: size.width >= 1400
                    ? 72.0
                    : (size.width >= 1200 ? 64.0 : 54.0),
                color: studio.ink,
              ),
            ),
          ),
        ),
        const Gap(AppSpacing.space12),
        StudioEntrance(
          released: released,
          delay: const Duration(milliseconds: 130),
          offsetY: 18,
          child: AppText(
            profile.roleTitle,
            style: AppTextStyles.heroSubtitle(
              fontSize: size.width >= 1400
                  ? 34.0
                  : (size.width >= 1200 ? 30.0 : 26.0),
              color: studio.inkMuted,
            ),
          ),
        ),
        const Gap(AppSpacing.space24),
        StudioEntrance(
          released: released,
          delay: const Duration(milliseconds: 190),
          offsetY: 16,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: AppText(
              profile.heroBio,
              style: AppTextStyles.heroBio(
                fontSize: size.width >= 1400 ? 17.5 : 16.5,
                color: studio.inkMuted,
              ),
            ),
          ),
        ),
        const Gap(AppSpacing.space32),
        StudioEntrance(
          released: released,
          delay: const Duration(milliseconds: 250),
          offsetY: 14,
          child: _buildActionButtons(isMobile: false),
        ),
        const Gap(AppSpacing.space40),
        StudioEntrance(
          released: released,
          delay: const Duration(milliseconds: 310),
          offsetY: 12,
          child: HeroProofStrip(
            metrics: profile.proofMetrics,
            isMobile: false,
          ),
        ),
      ],
    );

    final heroPhoto = ProfilePhotoHero(
      size: size,
      isMobile: false,
      onSocialTap: openExternalUrl,
    );

    final rightColumn = Align(
      alignment: Alignment.centerRight,
      child: StudioEntrance(
        released: released,
        delay: const Duration(milliseconds: 110),
        offsetY: 16,
        startScale: 0.97,
        child: (scrollOffset != null && !reduceAmbient)
            ? ValueListenableBuilder<double>(
                valueListenable: scrollOffset,
                builder: (context, offset, child) {
                  final shift = (offset * 0.05).clamp(0.0, 20.0);
                  return Transform.translate(
                    offset: Offset(0, -shift),
                    child: child,
                  );
                },
                child: heroPhoto,
              )
            : heroPhoto,
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(flex: 7, child: leftColumn),
        const Gap(AppSpacing.space48),
        Expanded(flex: 5, child: rightColumn),
      ],
    );
  }

  Widget _buildCompactLayout(
    BuildContext context,
    Size size,
    bool isMobile,
  ) {
    final studio = context.studio;
    const profile = PortfolioCatalog.profile;
    final bool isTablet = !isMobile;
    final double nameSize =
        size.width < 360 ? 34.0 : (isMobile ? 40.0 : 48.0);
    final double roleSize =
        size.width < 360 ? 19.0 : (isMobile ? 21.0 : 25.0);

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isTablet)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StudioAvailabilityBadge(
                      label: profile.availabilityLabel,
                      disableAnimations: context.disableAnimations,
                    ),
                    const Gap(AppSpacing.space20),
                    Semantics(
                      header: true,
                      child: AppText(
                        profile.name,
                        style: AppTextStyles.heroName(
                          fontSize: nameSize,
                          color: studio.ink,
                        ),
                      ),
                    ),
                    const Gap(AppSpacing.space8),
                    AppText(
                      profile.roleTitle,
                      style: AppTextStyles.heroSubtitle(
                        fontSize: roleSize,
                        color: studio.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(AppSpacing.space24),
              ProfilePhotoHero(
                size: size,
                isMobile: false,
                onSocialTap: openExternalUrl,
              ),
            ],
          )
        else ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ProfilePhotoHero(
                size: size,
                isMobile: true,
                onSocialTap: openExternalUrl,
              ),
              const Gap(AppSpacing.space16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StudioAvailabilityBadge(
                      label: profile.availabilityLabel,
                      disableAnimations: context.disableAnimations,
                    ),
                    const Gap(AppSpacing.space12),
                    Wrap(
                      spacing: AppSpacing.space8,
                      runSpacing: AppSpacing.space8,
                      children: [
                        for (final social in profile.heroSocials)
                          StudioSquareActionButton(
                            icon: social.icon,
                            tooltip: social.label,
                            onTap: () => openExternalUrl(social.url),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Gap(AppSpacing.space24),
          Semantics(
            header: true,
            child: AppText(
              profile.name,
              style: AppTextStyles.heroName(
                fontSize: nameSize,
                color: studio.ink,
              ),
            ),
          ),
          const Gap(AppSpacing.space8),
          AppText(
            profile.roleTitle,
            style: AppTextStyles.heroSubtitle(
              fontSize: roleSize,
              color: studio.inkMuted,
            ),
          ),
        ],
        const Gap(AppSpacing.space16),
        AppText(
          profile.heroBio,
          style: AppTextStyles.heroBio(
            fontSize: isMobile ? 14.5 : 16.0,
            color: studio.inkMuted,
          ),
        ),
        const Gap(AppSpacing.space24),
        _buildActionButtons(isMobile: isMobile),
        const Gap(AppSpacing.space32),
        HeroProofStrip(metrics: profile.proofMetrics, isMobile: isMobile),
      ],
    );

    return StudioEntrance(
      released: introReleased,
      offsetY: 14,
      child: content,
    );
  }

  Widget _buildActionButtons({required bool isMobile}) {
    final double height = isMobile ? 48.0 : 54.0;
    return Wrap(
      spacing: AppSpacing.space12,
      runSpacing: AppSpacing.space12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        HeroPrimaryWorkButton(
          height: height,
          isMobile: isMobile,
          onTap: onCheckOutTap,
        ),
        DownloadCvButton(
          onTap: () => openExternalUrl(PortfolioCatalog.profile.cvUrl),
          isMobile: isMobile,
        ),
      ],
    );
  }
}
