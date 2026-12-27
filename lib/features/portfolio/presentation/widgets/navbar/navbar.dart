import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/motion/motion_tokens.dart';
import 'package:portfolio/core/design_system/motion/studio_scroll_progress_rail.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/theme/theme_cubit.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/buttons/studio_square_action_button.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_layout.dart';
import 'package:portfolio/core/design_system/widgets/media/app_icon.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/core/utils/external_url_launcher.dart';
import 'package:portfolio/features/portfolio/data/catalog/portfolio_catalog.dart';
import 'package:portfolio/features/portfolio/presentation/widgets/navbar/mobile_nav_sheet.dart';
import 'package:portfolio/features/portfolio/presentation/widgets/navbar/nav_utility_buttons.dart';
import 'package:portfolio/features/portfolio/presentation/widgets/navbar/sliding_nav_group.dart';

class NavBar extends StatelessWidget {
  const NavBar({
    super.key,
    required this.onSectionTap,
    this.activeSection = PortfolioSection.hero,
    this.isScrolled = false,
    this.scrollProgress,
  });

  final ValueChanged<PortfolioSection> onSectionTap;
  final PortfolioSection activeSection;
  final bool isScrolled;
  final ValueListenable<double>? scrollProgress;

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().state;
    final studio = context.studio;
    final width = context.viewportWidth;
    final topSafePadding = MediaQuery.paddingOf(context).top;
    final isDesktopNav = width >= 860;
    final navHeight = StudioLayout.navHeight(width);

    // High-opacity matte surface on Web avoids heavy per-frame BackdropFilter
    // GPU readbacks while scrolling; subtle frosted glass on native platforms.
    final backgroundColor = isScrolled
        ? studio.canvas.withValues(
            alpha: kIsWeb ? 0.96 : (studio.isDark ? 0.88 : 0.90),
          )
        : studio.canvas.withValues(alpha: 0.0);

    final barContent = AnimatedContainer(
      duration: StudioMotion.duration(
        context,
        const Duration(milliseconds: 220),
      ),
      curve: StudioMotion.easeOut,
      padding: EdgeInsets.only(top: topSafePadding),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border(
          bottom: BorderSide(
            color: isScrolled ? studio.hairline : AppColors.transparent,
            width: 1,
          ),
        ),
      ),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          SizedBox(
            height: navHeight,
            child: StudioContainer(
              child: Row(
                children: [
                  Flexible(
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () => onSectionTap(PortfolioSection.hero),
                        behavior: HitTestBehavior.opaque,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: studio.brand,
                                borderRadius: BorderRadius.circular(2.5),
                              ),
                            ),
                            const Gap(AppSpacing.space8),
                            Flexible(
                              child: AppText(
                                PortfolioCatalog.profile.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.navLogo(
                                  fontSize: width < 360 ? 16.5 : 18.5,
                                  color: studio.ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (isDesktopNav) ...[
                    const Spacer(),
                    SlidingNavGroup(
                      activeSection: activeSection,
                      onSectionTap: onSectionTap,
                    ),
                    const Spacer(),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ResumeNavButton(
                          onTap: () =>
                              openExternalUrl(PortfolioCatalog.profile.cvUrl),
                        ),
                        const Gap(AppSpacing.space12),
                        ThemeToggleButton(isDark: isDark),
                      ],
                    ),
                  ] else ...[
                    const Spacer(),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (width >= 520) ...[
                          ResumeNavButton(
                            compact: true,
                            onTap: () =>
                                openExternalUrl(PortfolioCatalog.profile.cvUrl),
                          ),
                          const Gap(AppSpacing.space8),
                        ],
                        ThemeToggleButton(isDark: isDark),
                        const Gap(AppSpacing.space8),
                        StudioSquareActionButton(
                          icon: const AppIconData.material(Icons.menu_rounded),
                          tooltip: 'Open navigation menu',
                          size: 40,
                          iconSize: 20,
                          prominent: true,
                          onTap: () => showMobileNavSheet(
                            context,
                            activeSection: activeSection,
                            onSectionTap: onSectionTap,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (scrollProgress != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: StudioScrollProgressRail(
                progress: scrollProgress!,
                color: studio.brand,
              ),
            ),
        ],
      ),
    );

    if (!isScrolled || kIsWeb) return barContent;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: barContent,
      ),
    );
  }
}
