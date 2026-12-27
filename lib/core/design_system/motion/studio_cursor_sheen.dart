import 'dart:async';

import 'package:flutter/material.dart';

import 'package:portfolio/core/design_system/motion/motion_tokens.dart';

/// Subtle cursor-reactive anodized-metal sheen for desktop cards & frames.
///
/// Driven by a [ValueNotifier] + pointer-delta throttling inside a
/// [RepaintBoundary], and mounts its [CustomPaint] layer **only** while
/// actively hovered/fading so idle cards carry zero extra shader cost.
class StudioCursorSheen extends StatefulWidget {
  const StudioCursorSheen({
    super.key,
    required this.child,
    required this.sheenColor,
    this.maxAlpha = 0.06,
    this.radius = 220.0,
  });

  final Widget child;
  final Color sheenColor;
  final double maxAlpha;
  final double radius;

  @override
  State<StudioCursorSheen> createState() => _StudioCursorSheenState();
}

class _StudioCursorSheenState extends State<StudioCursorSheen>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<Offset> _cursorNotifier = ValueNotifier(Offset.zero);
  AnimationController? _fadeController;
  CurvedAnimation? _opacityAnimation;
  bool _layerActive = false;

  void _ensureController() {
    if (_fadeController != null) return;
    _fadeController = AnimationController(
      vsync: this,
      duration: StudioMotion.normal,
    )..addStatusListener((status) {
        if (status == AnimationStatus.dismissed && mounted && _layerActive) {
          setState(() => _layerActive = false);
        }
      });
    _opacityAnimation = CurvedAnimation(
      parent: _fadeController!,
      curve: StudioMotion.easeOut,
    );
  }

  void _onEnter(Offset position) {
    _ensureController();
    _cursorNotifier.value = position;
    if (!_layerActive) {
      setState(() => _layerActive = true);
    }
    unawaited(_fadeController!.forward());
  }

  void _onHover(Offset position) {
    // Skip sub-3px cursor jitter to cut gradient shader repaints substantially.
    if ((position - _cursorNotifier.value).distanceSquared < 9.0) return;
    _cursorNotifier.value = position;
  }

  void _onExit() {
    unawaited(_fadeController?.reverse());
  }

  @override
  void dispose() {
    _opacityAnimation?.dispose();
    _fadeController?.dispose();
    _cursorNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = StudioMotion.isDesktopPointerPlatform &&
        !StudioMotion.shouldReduceAmbient(context);

    if (!enabled) return widget.child;

    return MouseRegion(
      opaque: false,
      onEnter: (event) => _onEnter(event.localPosition),
      onHover: (event) => _onHover(event.localPosition),
      onExit: (_) => _onExit(),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          widget.child,
          if (_layerActive && _opacityAnimation != null)
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: FadeTransition(
                    opacity: _opacityAnimation!,
                    child: ValueListenableBuilder<Offset>(
                      valueListenable: _cursorNotifier,
                      builder: (context, pos, _) {
                        return CustomPaint(
                          willChange: true,
                          painter: _CursorSheenPainter(
                            position: pos,
                            color: widget.sheenColor,
                            maxAlpha: widget.maxAlpha,
                            radius: widget.radius,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CursorSheenPainter extends CustomPainter {
  const _CursorSheenPainter({
    required this.position,
    required this.color,
    required this.maxAlpha,
    required this.radius,
  });

  final Offset position;
  final Color color;
  final double maxAlpha;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final paint = Paint()
      ..shader = RadialGradient(
        center: Alignment(
          ((position.dx / size.width) * 2.0) - 1.0,
          ((position.dy / size.height) * 2.0) - 1.0,
        ),
        radius: (radius / (size.shortestSide <= 0 ? 1.0 : size.shortestSide))
            .clamp(0.45, 1.4),
        colors: [
          color.withValues(alpha: maxAlpha),
          color.withValues(alpha: maxAlpha * 0.35),
          color.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
  }

  @override
  bool shouldRepaint(covariant _CursorSheenPainter oldDelegate) {
    return oldDelegate.position != position ||
        oldDelegate.color != color ||
        oldDelegate.maxAlpha != maxAlpha ||
        oldDelegate.radius != radius;
  }
}
