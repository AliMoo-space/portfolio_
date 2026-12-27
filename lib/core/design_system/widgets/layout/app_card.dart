import 'package:flutter/material.dart';

import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/motion/motion_tokens.dart';
import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';

/// Theme-aware Studio surface card with optional hover border/shadow transitions
/// and consistent dark/light styling via [StudioColors].
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.borderRadius = AppRadius.radius16,
    this.border,
    this.borderColor,
    this.boxShadow,
    this.width,
    this.height,
    this.constraints,
    this.isHovered = false,
    this.animate = false,
    this.duration = StudioMotion.fast,
    this.clipBehavior = Clip.none,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final double borderRadius;
  final BoxBorder? border;
  final Color? borderColor;
  final List<BoxShadow>? boxShadow;
  final double? width;
  final double? height;
  final BoxConstraints? constraints;
  final bool isHovered;
  final bool animate;
  final Duration duration;
  final Clip clipBehavior;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    final resolvedPadding = padding ?? const EdgeInsets.all(AppSpacing.space24);
    final decoration = BoxDecoration(
      color: backgroundColor ?? studio.card,
      borderRadius: BorderRadius.circular(borderRadius),
      border: border ??
          Border.all(
            color: borderColor ?? (isHovered ? studio.brand : studio.hairline),
          ),
      boxShadow: boxShadow ?? studio.cardShadow(isHovered: isHovered),
    );

    final Widget surface = animate
        ? AnimatedContainer(
            duration: StudioMotion.duration(context, duration),
            curve: StudioMotion.easeOut,
            width: width,
            height: height,
            constraints: constraints,
            margin: margin,
            padding: resolvedPadding,
            clipBehavior: clipBehavior,
            decoration: decoration,
            child: child,
          )
        : Container(
            width: width,
            height: height,
            constraints: constraints,
            margin: margin,
            padding: resolvedPadding,
            clipBehavior: clipBehavior,
            decoration: decoration,
            child: child,
          );

    if (onTap == null) return surface;

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(borderRadius),
        onTap: onTap,
        child: surface,
      ),
    );
  }
}
