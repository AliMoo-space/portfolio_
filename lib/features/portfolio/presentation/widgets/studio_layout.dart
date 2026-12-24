import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../core/design_system/colors/app_colors.dart';
import '../../../../core/design_system/spacing/app_spacing.dart';
import '../../../../core/design_system/typography/app_text_styles.dart';
import '../../../../core/design_system/widgets/text/app_text.dart';
import 'studio_motion.dart';

enum PortfolioSection { hero, projects, about, skills, contact }

/// Shared responsive layout metrics and full-bleed editorial containers.
abstract final class StudioLayout {
  static const double desktopNavHeight = 72.0;
  static const double mobileNavHeight = 64.0;

  static bool isMobile(double width) => width < 640;
  static bool isTablet(double width) => width >= 640 && width < 1024;
  static bool isDesktop(double width) => width >= 1024;

  /// Full-width fluid horizontal gutters spanning 100% of the viewport cleanly.
  static double horizontalPadding(double width) {
    if (width < 360) return 16.0;
    if (width < 640) return 20.0;
    if (width < 1024) return 32.0;
    return (width * 0.045).clamp(40.0, 72.0);
  }

  static double sectionVerticalPadding(double width) {
    if (width < 640) return 56.0;
    if (width < 1024) return 72.0;
    return 88.0;
  }

  /// Shared decode widths so [StudioIntroOverlay] precache and [ProjectCard]
  /// share identical `ResizeImage` keys and guarantee an `ImageCache` hit.
  static int portraitCacheWidth(double width) => isMobile(width) ? 360 : 880;
  static int coverCacheWidth(double width) => isMobile(width) ? 540 : 720;
}

/// Full-width (100%) responsive container with balanced architectural gutters.
class StudioContainer extends StatelessWidget {
  final Widget child;
  final double? maxWidth;
  final EdgeInsetsGeometry? padding;

  const StudioContainer({
    super.key,
    required this.child,
    this.maxWidth,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = StudioLayout.horizontalPadding(width);

    final inner = Padding(
      padding: padding ?? EdgeInsets.symmetric(horizontal: horizontal),
      child: child,
    );

    if (maxWidth != null) {
      return Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth!),
          child: inner,
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: inner,
    );
  }
}

/// Editorial section heading with optional short description and trailing control.
class StudioSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const StudioSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = StudioLayout.isMobile(width);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          title,
          style: AppTextStyles.sectionTitle(
            context,
            color: AppColors.ink(isDark),
          ),
        ),
        if (subtitle != null) ...[
          const Gap(AppSpacing.space8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: AppText(
              subtitle!,
              style: isMobile
                  ? AppTextStyles.bodyMedium.copyWith(fontSize: 14.5)
                  : AppTextStyles.bodyLarge.copyWith(fontSize: 16.0),
              color: AppColors.inkMuted(isDark),
            ),
          ),
        ],
      ],
    );

    final Widget headerContent;
    if (trailing == null) {
      headerContent = titleBlock;
    } else if (isMobile) {
      headerContent = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          titleBlock,
          const Gap(AppSpacing.space16),
          trailing!,
        ],
      );
    } else {
      headerContent = Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(child: titleBlock),
          const Gap(AppSpacing.space24),
          trailing!,
        ],
      );
    }

    return StudioScrollReveal(
      offsetY: 14,
      duration: const Duration(milliseconds: 460),
      child: headerContent,
    );
  }
}

/// Subtle hairline divider aligned with the full-width studio container.
class StudioSectionDivider extends StatelessWidget {
  const StudioSectionDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return StudioContainer(
      child: StudioDividerDraw(color: AppColors.hairline(isDark)),
    );
  }
}
