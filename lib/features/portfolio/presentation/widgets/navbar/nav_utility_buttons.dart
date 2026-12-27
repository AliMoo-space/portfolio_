import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/motion/motion_tokens.dart';
import 'package:portfolio/core/design_system/motion/studio_interactions.dart';
import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/theme/theme_cubit.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';

/// High-contrast studio Resume / CV button for the top navigation bar.
class ResumeNavButton extends StatefulWidget {
  const ResumeNavButton({
    super.key,
    required this.onTap,
    this.compact = false,
  });

  final VoidCallback onTap;
  final bool compact;

  @override
  State<ResumeNavButton> createState() => _ResumeNavButtonState();
}

class _ResumeNavButtonState extends State<ResumeNavButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;

    final Color backgroundColor = _isHovered
        ? studio.brand
        : studio.brand.withValues(alpha: studio.isDark ? 0.16 : 0.11);
    final Color borderColor = _isHovered
        ? studio.brand
        : studio.brand.withValues(alpha: studio.isDark ? 0.52 : 0.42);
    final Color foregroundColor = _isHovered ? studio.onBrand : studio.ink;
    final Color iconColor = _isHovered ? studio.onBrand : studio.brand;

    return Tooltip(
      message: 'Open Resume / CV',
      child: StudioPressScale(
        pressedScale: 0.96,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: AnimatedContainer(
            duration: StudioMotion.duration(context, StudioMotion.fast),
            curve: StudioMotion.easeOut,
            height: 40,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(AppRadius.radius12),
              border: Border.all(color: borderColor, width: 1.25),
              boxShadow: _isHovered
                  ? [
                      BoxShadow(
                        color: studio.brand.withValues(
                          alpha: studio.isDark ? 0.28 : 0.22,
                        ),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : (studio.isDark
                      ? const []
                      : [
                          BoxShadow(
                            color: AppColors.black.withValues(alpha: 0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]),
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
                    horizontal: widget.compact ? 12 : 15,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.description_rounded,
                        size: 16,
                        color: iconColor,
                      ),
                      const Gap(7),
                      AppText(
                        'Resume',
                        style: AppTextStyles.navItem(
                          fontSize: 13.8,
                          fontWeight: FontWeight.w600,
                          color: foregroundColor,
                        ),
                      ),
                      if (!widget.compact) ...[
                        const Gap(5),
                        StudioIconNudge(
                          active: _isHovered,
                          offset: const Offset(2.0, -2.0),
                          child: Icon(
                            Icons.north_east_rounded,
                            size: 13.5,
                            color: iconColor,
                          ),
                        ),
                      ],
                    ],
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

/// High-contrast Dark / Light mode toggle button with warm sun / crisp moon
/// cues, elevated border separation, and smooth hover & rotation transitions.
class ThemeToggleButton extends StatefulWidget {
  const ThemeToggleButton({super.key, required this.isDark});

  final bool isDark;

  @override
  State<ThemeToggleButton> createState() => _ThemeToggleButtonState();
}

class _ThemeToggleButtonState extends State<ThemeToggleButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    final isDark = widget.isDark;
    final switchDuration = StudioMotion.duration(context, StudioMotion.normal);
    final accent = isDark ? AppColors.studioBrass : studio.brand;

    final Color backgroundColor = _isHovered
        ? accent.withValues(alpha: isDark ? 0.20 : 0.12)
        : (isDark ? studio.elevated : studio.card);
    final Color borderColor = _isHovered
        ? accent.withValues(alpha: isDark ? 0.72 : 0.60)
        : studio.hairlineStrong;
    final Color iconColor =
        isDark ? AppColors.studioBrass : (_isHovered ? studio.brand : studio.ink);

    return Tooltip(
      message: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
      child: Semantics(
        button: true,
        label: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
        child: StudioPressScale(
          pressedScale: 0.92,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (_) => setState(() => _isHovered = true),
            onExit: (_) => setState(() => _isHovered = false),
            child: AnimatedContainer(
              duration: switchDuration,
              curve: StudioMotion.easeOut,
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(AppRadius.radius12),
                border: Border.all(color: borderColor, width: 1.25),
                boxShadow: _isHovered
                    ? [
                        BoxShadow(
                          color: accent.withValues(
                            alpha: isDark ? 0.24 : 0.16,
                          ),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : (isDark
                        ? [
                            BoxShadow(
                              color: AppColors.black.withValues(alpha: 0.28),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: AppColors.black.withValues(alpha: 0.07),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]),
              ),
              child: Material(
                color: AppColors.transparent,
                child: InkWell(
                  onTap: () => context.read<ThemeCubit>().toggleTheme(),
                  borderRadius: BorderRadius.circular(AppRadius.radius12),
                  hoverColor: AppColors.transparent,
                  highlightColor: AppColors.transparent,
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: switchDuration,
                      switchInCurve: StudioMotion.easeOut,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) =>
                          RotationTransition(
                        turns: Tween<double>(begin: 0.78, end: 1.0)
                            .animate(animation),
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.7, end: 1.0)
                              .animate(animation),
                          child:
                              FadeTransition(opacity: animation, child: child),
                        ),
                      ),
                      child: Icon(
                        isDark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                        key: ValueKey<bool>(isDark),
                        size: 19.5,
                        color: iconColor,
                      ),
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
