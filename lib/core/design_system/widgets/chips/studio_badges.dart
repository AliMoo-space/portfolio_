import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/motion/motion_tokens.dart';
import 'package:portfolio/core/design_system/motion/studio_interactions.dart';
import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/media/app_icon.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';

/// Compact studio chip used for technology tags, skills, and architecture labels.
class StudioTagChip extends StatelessWidget {
  const StudioTagChip({
    super.key,
    required this.label,
    this.mono = true,
    this.fontSize = 11.5,
    this.padding = const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    this.radius = AppRadius.radius6,
    this.usePrimaryInk = false,
  });

  final String label;
  final bool mono;
  final double fontSize;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool usePrimaryInk;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    final textColor = usePrimaryInk ? studio.ink : studio.inkMuted;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: studio.panel,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: studio.hairline),
      ),
      child: AppText(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: mono
            ? AppTextStyles.monoMeta(fontSize: fontSize, color: textColor)
            : AppTextStyles.labelSmall.copyWith(
                fontSize: fontSize,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
      ),
    );
  }
}

/// Interactive or static pill badge used for store links and category tags
/// across both project cards and the case-study modal.
class StudioPillBadge extends StatefulWidget {
  const StudioPillBadge({
    super.key,
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.tooltip,
    this.iconColor,
    this.borderColor,
    this.hoverBackgroundColor,
    this.hoverBorderColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    this.radius = AppRadius.radius8,
    this.showShadow = false,
    this.onTap,
  });

  /// Tinted outline badge style used inside modal headers.
  factory StudioPillBadge.tinted({
    Key? key,
    required IconData icon,
    required String label,
    required Color accentColor,
    required bool isDark,
    String? tooltip,
    VoidCallback? onTap,
  }) {
    return StudioPillBadge(
      key: key,
      icon: icon,
      label: label,
      tooltip: tooltip,
      backgroundColor: accentColor.withValues(alpha: isDark ? 0.16 : 0.10),
      hoverBackgroundColor: accentColor.withValues(alpha: isDark ? 0.28 : 0.18),
      foregroundColor: accentColor,
      borderColor: accentColor.withValues(alpha: 0.30),
      hoverBorderColor: accentColor.withValues(alpha: 0.60),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      radius: AppRadius.radius6,
      onTap: onTap,
    );
  }

  final IconData icon;
  final String label;
  final String? tooltip;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? iconColor;
  final Color? borderColor;
  final Color? hoverBackgroundColor;
  final Color? hoverBorderColor;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool showShadow;
  final VoidCallback? onTap;

  @override
  State<StudioPillBadge> createState() => _StudioPillBadgeState();
}

class _StudioPillBadgeState extends State<StudioPillBadge> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isInteractive = widget.onTap != null;
    final resolvedBg = (_isHovered && isInteractive)
        ? (widget.hoverBackgroundColor ??
            widget.backgroundColor.withValues(alpha: 0.90))
        : widget.backgroundColor;

    final Border? resolvedBorder;
    if (widget.borderColor != null) {
      resolvedBorder = Border.all(
        color: (_isHovered && isInteractive && widget.hoverBorderColor != null)
            ? widget.hoverBorderColor!
            : widget.borderColor!,
      );
    } else if (isInteractive) {
      resolvedBorder = Border.all(
        color: AppColors.white.withValues(alpha: _isHovered ? 0.55 : 0.22),
      );
    } else {
      resolvedBorder = null;
    }

    final badge = AnimatedContainer(
      duration: StudioMotion.duration(
        context,
        const Duration(milliseconds: 140),
      ),
      padding: widget.padding,
      decoration: BoxDecoration(
        color: resolvedBg,
        borderRadius: BorderRadius.circular(widget.radius),
        border: resolvedBorder,
        boxShadow: (widget.showShadow && isInteractive)
            ? [
                BoxShadow(
                  color: AppColors.black.withValues(
                    alpha: _isHovered ? 0.34 : 0.22,
                  ),
                  blurRadius: _isHovered ? 10 : 6,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            widget.icon,
            size: 12.5,
            color: widget.iconColor ?? widget.foregroundColor,
          ),
          const Gap(5),
          AppText(
            widget.label,
            style: AppTextStyles.labelSmall.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: widget.foregroundColor,
            ),
          ),
          if (isInteractive) ...[
            const Gap(3),
            Icon(
              Icons.north_east_rounded,
              size: 11,
              color: widget.foregroundColor.withValues(alpha: 0.85),
            ),
          ],
        ],
      ),
    );

    if (!isInteractive) return badge;

    final interactive = StudioPressScale(
      pressedScale: 0.94,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: badge,
        ),
      ),
    );

    return widget.tooltip != null
        ? Tooltip(message: widget.tooltip!, child: interactive)
        : interactive;
  }
}

/// Editorial monospace sub-section label with optional leading icon & meta count.
class StudioSectionLabel extends StatelessWidget {
  const StudioSectionLabel({
    super.key,
    required this.label,
    this.icon,
    this.meta,
  });

  final String label;
  final IconData? icon;
  final String? meta;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;

    final labelRow = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 15, color: studio.brand),
          const Gap(AppSpacing.space8),
        ],
        Flexible(
          child: AppText(
            label,
            style: AppTextStyles.monoMeta(
              fontSize: 12.0,
              color: studio.brand,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    if (meta == null) return labelRow;

    return Wrap(
      spacing: AppSpacing.space12,
      runSpacing: AppSpacing.space4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        labelRow,
        AppText(
          meta!,
          style: AppTextStyles.monoMeta(
            fontSize: 12.0,
            color: studio.inkSubtle,
          ),
        ),
      ],
    );
  }
}

/// Live green pulsing dot + availability copy shared between Hero & Contact.
class StudioAvailabilityBadge extends StatelessWidget {
  const StudioAvailabilityBadge({
    super.key,
    required this.label,
    this.disableAnimations = false,
  });

  final String label;
  final bool disableAnimations;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        StudioLiveDot(
          disableAnimations: disableAnimations,
          color: AppColors.liveIndicator,
        ),
        const Gap(AppSpacing.space8),
        Flexible(
          child: AppText(
            label,
            style: AppTextStyles.labelMedium.copyWith(
              fontSize: 13.0,
              fontWeight: FontWeight.w500,
            ),
            color: studio.inkMuted,
            maxLines: 2,
          ),
        ),
      ],
    );
  }
}

/// Rounded square icon container with subtle hover scale & brand tinting,
/// shared by Pillars, Featured Skills, Skill Categories, and Contact Channels.
class StudioIconBadge extends StatelessWidget {
  const StudioIconBadge({
    super.key,
    required this.icon,
    this.isHovered = false,
    this.size = 34,
    this.iconSize = 17,
    this.useCardSurfaceWhenIdle = false,
    this.alwaysBrandIcon = false,
    this.idleIconColor,
  });

  final AppIconData icon;
  final bool isHovered;
  final double size;
  final double iconSize;
  final bool useCardSurfaceWhenIdle;
  final bool alwaysBrandIcon;
  final Color? idleIconColor;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    final reduce = context.disableAnimations;

    final resolvedIconColor = (alwaysBrandIcon || isHovered)
        ? studio.brand
        : (idleIconColor ?? studio.ink);

    return AnimatedScale(
      scale: (isHovered && !reduce) ? 1.08 : 1.0,
      duration: StudioMotion.duration(context, StudioMotion.fast),
      curve: StudioMotion.easeOut,
      child: AnimatedContainer(
        duration: StudioMotion.duration(context, StudioMotion.fast),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: isHovered
              ? studio.brandTint
              : (useCardSurfaceWhenIdle ? studio.card : studio.panel),
          borderRadius: BorderRadius.circular(AppRadius.radius8),
          border: Border.all(
            color: isHovered ? studio.brandBorder : studio.hairline,
          ),
        ),
        child: Center(
          child: AppIcon(
            icon,
            size: iconSize,
            color: resolvedIconColor,
          ),
        ),
      ),
    );
  }
}
