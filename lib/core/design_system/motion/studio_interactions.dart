import 'dart:async';

import 'package:flutter/material.dart';

import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/motion/motion_tokens.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';

/// Pulsing availability status indicator shared between Hero and Contact.
class StudioLiveDot extends StatefulWidget {
  const StudioLiveDot({
    super.key,
    this.disableAnimations = false,
    this.color = AppColors.liveIndicator,
  });

  final bool disableAnimations;
  final Color color;

  @override
  State<StudioLiveDot> createState() => _StudioLiveDotState();
}

class _StudioLiveDotState extends State<StudioLiveDot>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    _syncController();
  }

  @override
  void didUpdateWidget(covariant StudioLiveDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.disableAnimations != widget.disableAnimations) {
      _syncController();
    }
  }

  void _syncController() {
    if (widget.disableAnimations || StudioMotion.isInTest) {
      _controller?.stop();
      return;
    }
    _controller ??= AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    if (!_controller!.isAnimating) {
      unawaited(_controller!.repeat());
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = widget.disableAnimations ||
        context.disableAnimations ||
        StudioMotion.isInTest;

    if (reduce || _controller == null) {
      return Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: widget.color,
          shape: BoxShape.circle,
        ),
      );
    }

    return RepaintBoundary(
      child: SizedBox(
        width: 12,
        height: 12,
        child: AnimatedBuilder(
          animation: _controller!,
          builder: (context, _) {
            final v = _controller!.value;
            return Stack(
              alignment: Alignment.center,
              children: [
                Transform.scale(
                  scale: 1.0 + (v * 0.9),
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.color.withValues(alpha: (1.0 - v) * 0.45),
                    ),
                  ),
                ),
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: widget.color,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Tactile press feedback that scales slightly on pointer-down without
/// affecting layout dimensions or competing in the gesture arena.
class StudioPressScale extends StatefulWidget {
  const StudioPressScale({
    super.key,
    required this.child,
    this.pressedScale = 0.985,
    this.enabled = true,
  });

  final Widget child;
  final double pressedScale;
  final bool enabled;

  @override
  State<StudioPressScale> createState() => _StudioPressScaleState();
}

class _StudioPressScaleState extends State<StudioPressScale> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (!widget.enabled || _isPressed == value) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduce = context.disableAnimations;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: (_isPressed && !reduce) ? widget.pressedScale : 1.0,
        duration: StudioMotion.duration(context, StudioMotion.micro),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

/// Subtle directional nudge for trailing action icons (e.g. `↗`, `↓`, `↑`)
/// driven by parent hover state.
class StudioIconNudge extends StatelessWidget {
  const StudioIconNudge({
    super.key,
    required this.active,
    required this.offset,
    required this.child,
  });

  final bool active;
  final Offset offset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduce = context.disableAnimations;
    return TweenAnimationBuilder<Offset>(
      tween: Tween<Offset>(
        begin: Offset.zero,
        end: (active && !reduce) ? offset : Offset.zero,
      ),
      duration: StudioMotion.duration(context, StudioMotion.fast),
      curve: StudioMotion.easeOut,
      builder: (context, value, child) {
        return Transform.translate(offset: value, child: child);
      },
      child: child,
    );
  }
}
