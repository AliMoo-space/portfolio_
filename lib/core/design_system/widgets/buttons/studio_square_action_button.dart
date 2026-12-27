import 'package:flutter/material.dart';

import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/motion/motion_tokens.dart';
import 'package:portfolio/core/design_system/motion/studio_interactions.dart';
import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/widgets/media/app_icon.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';

/// Compact square icon action button with hover tinting, press scale, and tooltip.
///
/// Shared across Hero social links, Project card action icons, and NavBar controls.
class StudioSquareActionButton extends StatefulWidget {
  const StudioSquareActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.size = 34,
    this.iconSize = 14.5,
    this.hoverAccentColor,
    this.useCardSurface = false,
    this.prominent = false,
  });

  final AppIconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final double size;
  final double iconSize;
  final Color? hoverAccentColor;
  final bool useCardSurface;
  final bool prominent;

  @override
  State<StudioSquareActionButton> createState() =>
      _StudioSquareActionButtonState();
}

class _StudioSquareActionButtonState extends State<StudioSquareActionButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    final accent = widget.hoverAccentColor ?? studio.brand;
    final idleBg = widget.prominent
        ? (studio.isDark ? studio.elevated : studio.card)
        : (widget.useCardSurface ? studio.card : studio.panel);
    final idleBorder =
        widget.prominent ? studio.hairlineStrong : studio.hairline;
    final idleIconColor = widget.prominent ? studio.ink : studio.inkMuted;
    final radius = widget.prominent ? AppRadius.radius12 : AppRadius.radius8;

    final hoverBg = widget.hoverAccentColor != null
        ? accent.withValues(alpha: studio.isDark ? 0.18 : 0.12)
        : studio.brandTint;
    final hoverBorder = widget.hoverAccentColor != null
        ? accent.withValues(alpha: 0.55)
        : studio.brandBorder;

    return Tooltip(
      message: widget.tooltip,
      child: StudioPressScale(
        pressedScale: 0.92,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: StudioMotion.duration(context, StudioMotion.fast),
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                color: _isHovered ? hoverBg : idleBg,
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(
                  color: _isHovered ? hoverBorder : idleBorder,
                  width: widget.prominent ? 1.25 : 1.0,
                ),
                boxShadow: widget.prominent
                    ? [
                        BoxShadow(
                          color: AppColors.black.withValues(
                            alpha: studio.isDark ? 0.28 : 0.07,
                          ),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: AppIcon(
                  widget.icon,
                  size: widget.iconSize,
                  color: _isHovered ? accent : idleIconColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
