import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/motion/motion_tokens.dart';
import 'package:portfolio/core/design_system/motion/studio_interactions.dart';
import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/theme/theme_cubit.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';

class ResumeNavButton extends StatefulWidget {
  const ResumeNavButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  State<ResumeNavButton> createState() => _ResumeNavButtonState();
}

class _ResumeNavButtonState extends State<ResumeNavButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    return StudioPressScale(
      pressedScale: 0.96,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: StudioMotion.duration(context, StudioMotion.fast),
            curve: StudioMotion.easeOut,
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: _isHovered ? studio.elevated : studio.card,
              borderRadius: BorderRadius.circular(AppRadius.radius8),
              border: Border.all(
                color: _isHovered ? studio.brand : studio.hairline,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.description_outlined,
                  size: 15,
                  color: _isHovered ? studio.brand : studio.inkMuted,
                ),
                const Gap(6),
                AppText(
                  'Resume',
                  style: AppTextStyles.navItem(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: _isHovered ? studio.brand : studio.ink,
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

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key, required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    final switchDuration = StudioMotion.duration(context, StudioMotion.normal);

    return StudioPressScale(
      pressedScale: 0.92,
      child: AnimatedContainer(
        duration: switchDuration,
        curve: StudioMotion.easeOut,
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: studio.card,
          borderRadius: BorderRadius.circular(AppRadius.radius8),
          border: Border.all(color: studio.hairline),
        ),
        child: IconButton(
          icon: AnimatedSwitcher(
            duration: switchDuration,
            switchInCurve: StudioMotion.easeOut,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) => RotationTransition(
              turns: Tween<double>(begin: 0.78, end: 1.0).animate(animation),
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.7, end: 1.0).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              ),
            ),
            child: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              key: ValueKey<bool>(isDark),
              size: 18,
              color: studio.ink,
            ),
          ),
          onPressed: () => context.read<ThemeCubit>().toggleTheme(),
          tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
        ),
      ),
    );
  }
}
