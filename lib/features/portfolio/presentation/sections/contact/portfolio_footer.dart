import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/motion/studio_interactions.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/features/portfolio/data/catalog/portfolio_catalog.dart';

class PortfolioFooter extends StatefulWidget {
  const PortfolioFooter({
    super.key,
    required this.isMobile,
    this.onBackToTop,
  });

  final bool isMobile;
  final VoidCallback? onBackToTop;

  @override
  State<PortfolioFooter> createState() => _PortfolioFooterState();
}

class _PortfolioFooterState extends State<PortfolioFooter> {
  bool _backToTopHovered = false;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;

    final copyright = AppText(
      PortfolioCatalog.profile.copyrightText,
      style: AppTextStyles.bodySmall.copyWith(fontSize: 13.0),
      color: studio.inkSubtle,
    );

    final backToTop = widget.onBackToTop == null
        ? const SizedBox.shrink()
        : StudioPressScale(
            pressedScale: 0.96,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              onEnter: (_) => setState(() => _backToTopHovered = true),
              onExit: (_) => setState(() => _backToTopHovered = false),
              child: GestureDetector(
                onTap: widget.onBackToTop,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppText(
                      'Back to top',
                      style: AppTextStyles.labelMedium.copyWith(
                        fontSize: 13.0,
                        fontWeight: FontWeight.w500,
                      ),
                      color:
                          _backToTopHovered ? studio.brand : studio.inkMuted,
                    ),
                    const Gap(6),
                    StudioIconNudge(
                      active: _backToTopHovered,
                      offset: const Offset(0, -2.5),
                      child: Icon(
                        Icons.north_rounded,
                        size: 14,
                        color:
                            _backToTopHovered ? studio.brand : studio.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );

    if (widget.isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          copyright,
          if (widget.onBackToTop != null) ...[
            const Gap(AppSpacing.space12),
            backToTop,
          ],
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [copyright, backToTop],
    );
  }
}
