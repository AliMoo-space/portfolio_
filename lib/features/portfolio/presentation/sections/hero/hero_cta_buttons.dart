import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/motion/motion_tokens.dart';
import 'package:portfolio/core/design_system/motion/studio_interactions.dart';
import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_layout.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';

class HeroPrimaryWorkButton extends StatefulWidget {
  const HeroPrimaryWorkButton({
    super.key,
    required this.height,
    required this.isMobile,
    required this.onTap,
  });

  final double height;
  final bool isMobile;
  final VoidCallback onTap;

  @override
  State<HeroPrimaryWorkButton> createState() => _HeroPrimaryWorkButtonState();
}

class _HeroPrimaryWorkButtonState extends State<HeroPrimaryWorkButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;

    return StudioPressScale(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: AnimatedContainer(
          duration: StudioMotion.duration(context, StudioMotion.fast),
          curve: StudioMotion.easeOut,
          height: widget.height,
          decoration: BoxDecoration(
            color: _isHovered
                ? studio.brand.withValues(alpha: 0.90)
                : studio.brand,
            borderRadius: BorderRadius.circular(AppRadius.radius12),
          ),
          child: Material(
            color: AppColors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(AppRadius.radius12),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.isMobile ? 18.0 : 24.0,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppText(
                      'Selected Work',
                      style: AppTextStyles.titleSmall.copyWith(
                        fontSize: widget.isMobile ? 14.5 : 15.5,
                        fontWeight: FontWeight.w600,
                        color: studio.onBrand,
                      ),
                    ),
                    const Gap(AppSpacing.space8),
                    StudioIconNudge(
                      active: _isHovered,
                      offset: const Offset(0, 2.5),
                      child: Icon(
                        Icons.south_rounded,
                        size: 16,
                        color: studio.onBrand,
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

/// Download CV button engineered to preserve identical dimensions across
/// light theme, dark theme, and hover states without layout shift.
class DownloadCvButton extends StatefulWidget {
  const DownloadCvButton({
    super.key,
    required this.onTap,
    this.isMobile,
    this.isDarkMode,
    this.disableAnimations,
  });

  final VoidCallback onTap;
  final bool? isMobile;
  final bool? isDarkMode;
  final bool? disableAnimations;

  @override
  State<DownloadCvButton> createState() => _DownloadCvButtonState();
}

class _DownloadCvButtonState extends State<DownloadCvButton> {
  bool _isHovered = false;
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    final isMobile =
        widget.isMobile ?? StudioLayout.isMobile(context.viewportWidth);
    final disableAnimations =
        widget.disableAnimations ?? context.disableAnimations;
    final active = _isHovered || _isFocused;

    final double height = isMobile ? 48.0 : 54.0;
    final Color backgroundColor = active ? studio.elevated : studio.card;
    final Color borderColor = active ? studio.brand : studio.hairlineStrong;
    final Color foregroundColor = active ? studio.brand : studio.ink;

    return Semantics(
      button: true,
      label: 'Download CV',
      enabled: true,
      child: StudioPressScale(
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: Focus(
            onFocusChange: (focused) => setState(() => _isFocused = focused),
            child: AnimatedContainer(
              duration: disableAnimations
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              height: height,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(AppRadius.radius12),
                border: Border.all(color: borderColor, width: 1.2),
              ),
              child: Material(
                color: AppColors.transparent,
                child: InkWell(
                  onTap: widget.onTap,
                  borderRadius: BorderRadius.circular(AppRadius.radius12),
                  hoverColor: AppColors.transparent,
                  highlightColor: AppColors.transparent,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 18.0 : 24.0,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        StudioIconNudge(
                          active: active,
                          offset: const Offset(0, 1.8),
                          child: Icon(
                            Icons.download_rounded,
                            size: isMobile ? 16.0 : 17.5,
                            color: foregroundColor,
                          ),
                        ),
                        const Gap(AppSpacing.space8),
                        AppText(
                          'Download CV',
                          style: AppTextStyles.titleSmall.copyWith(
                            fontSize: isMobile ? 14.5 : 15.5,
                            fontWeight: FontWeight.w600,
                            color: foregroundColor,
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
      ),
    );
  }
}
