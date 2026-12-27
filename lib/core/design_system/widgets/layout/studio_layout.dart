import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/motion/viewport_reveal.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';

enum PortfolioSection { hero, projects, about, skills, contact }

/// Shared responsive layout metrics and full-bleed editorial containers.
abstract final class StudioLayout {
  const StudioLayout._();

  static const double desktopNavHeight = 72.0;
  static const double mobileNavHeight = 64.0;

  static bool isMobile(double width) => width < 640;
  static bool isTablet(double width) => width >= 640 && width < 1024;
  static bool isDesktop(double width) => width >= 1024;

  static double navHeight(double width) =>
      isMobile(width) ? mobileNavHeight : desktopNavHeight;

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
  const StudioContainer({
    super.key,
    required this.child,
    this.maxWidth,
    this.padding,
  });

  final Widget child;
  final double? maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final horizontal = StudioLayout.horizontalPadding(context.viewportWidth);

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

    return SizedBox(width: double.infinity, child: inner);
  }
}

/// Editorial section heading with optional short description and trailing control.
class StudioSectionHeader extends StatelessWidget {
  const StudioSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final isMobile = StudioLayout.isMobile(context.viewportWidth);
    final studio = context.studio;

    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: AppText(
            title,
            style: AppTextStyles.sectionTitle(context, color: studio.ink),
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
              color: studio.inkMuted,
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

/// Crisp 1px studio hairline divider matching the active theme.
class StudioDividerLine extends StatelessWidget {
  const StudioDividerLine({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(height: 1, color: color ?? context.studio.hairline);
  }
}

/// Animated hairline divider aligned with the full-width studio container.
class StudioSectionDivider extends StatelessWidget {
  const StudioSectionDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return StudioContainer(
      child: StudioDividerDraw(color: context.studio.hairline),
    );
  }
}
