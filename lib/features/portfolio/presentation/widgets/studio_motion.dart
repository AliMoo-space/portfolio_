import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Shared architectural motion tokens & helpers for the portfolio studio.
///
/// Design intent: calm, precise hardware-like motion ("Anodized Graphite" /
/// "Matte Ceramic") — GPU-composited (`Transform` / `Opacity`), zero bounce,
/// respectful of `disableAnimations`, and safe for widget tests.
abstract final class StudioMotion {
  static const Duration micro = Duration(milliseconds: 120);
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration normal = Duration(milliseconds: 260);
  static const Duration modal = Duration(milliseconds: 300);
  static const Duration reveal = Duration(milliseconds: 540);
  static const Duration divider = Duration(milliseconds: 680);

  static const Curve easeOut = Curves.easeOutQuart;
  static const Curve easeExpo = Curves.easeOutExpo;
  static const Curve easeInOut = Curves.easeInOutCubic;

  static bool get isInTest =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  static bool get isDesktopPointerPlatform {
    if (kIsWeb) return true;
    return switch (defaultTargetPlatform) {
      TargetPlatform.macOS ||
      TargetPlatform.windows ||
      TargetPlatform.linux => true,
      _ => false,
    };
  }

  /// Returns `true` when ambient/entrance motion should be bypassed entirely
  /// (either user accessibility setting or automated widget tests).
  static bool shouldReduceAmbient(BuildContext context) {
    return MediaQuery.of(context).disableAnimations || isInTest;
  }

  /// Returns [base] unless the user explicitly requested reduced motion.
  /// Keeps explicit hover/press transitions verifiable inside widget tests.
  static Duration duration(BuildContext context, Duration base) {
    return MediaQuery.of(context).disableAnimations ? Duration.zero : base;
  }
}

/// Provides live scroll state (offset + normalized 0..1 progress) down the
/// portfolio tree via [ValueNotifier]s so scroll-linked effects never trigger
/// full-page `setState` rebuilds.
class StudioScrollScope extends InheritedWidget {
  final ValueListenable<double> scrollOffset;
  final ValueListenable<double> scrollProgress;

  const StudioScrollScope({
    super.key,
    required this.scrollOffset,
    required this.scrollProgress,
    required super.child,
  });

  static StudioScrollScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<StudioScrollScope>();
  }

  @override
  bool updateShouldNotify(StudioScrollScope oldWidget) {
    return oldWidget.scrollOffset != scrollOffset ||
        oldWidget.scrollProgress != scrollProgress;
  }
}

/// Pulsing availability status indicator shared between Hero and Contact.
class StudioLiveDot extends StatefulWidget {
  final bool disableAnimations;
  final Color color;

  const StudioLiveDot({
    super.key,
    this.disableAnimations = false,
    this.color = const Color(0xFF22C55E),
  });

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
      _controller!.repeat();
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
        MediaQuery.of(context).disableAnimations ||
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
  final Widget child;
  final double pressedScale;
  final bool enabled;

  const StudioPressScale({
    super.key,
    required this.child,
    this.pressedScale = 0.985,
    this.enabled = true,
  });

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
    final disableAnimations = MediaQuery.of(context).disableAnimations;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: (_isPressed && !disableAnimations) ? widget.pressedScale : 1.0,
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
  final bool active;
  final Offset offset;
  final Widget child;

  const StudioIconNudge({
    super.key,
    required this.active,
    required this.offset,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<Offset>(
      tween: Tween<Offset>(
        begin: Offset.zero,
        end: (active && !disableAnimations) ? offset : Offset.zero,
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

/// One-shot scroll-triggered reveal. Checks viewport visibility via the
/// nearest [Scrollable] position (or [StudioScrollScope] offset) and detaches
/// its listener immediately after firing once.
class StudioScrollReveal extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Duration delay;
  final double offsetY;
  final double startScale;
  final Curve curve;
  final double triggerFraction;

  const StudioScrollReveal({
    super.key,
    required this.child,
    this.duration = StudioMotion.reveal,
    this.delay = Duration.zero,
    this.offsetY = 18.0,
    this.startScale = 1.0,
    this.curve = StudioMotion.easeOut,
    this.triggerFraction = 0.92,
  });

  @override
  State<StudioScrollReveal> createState() => _StudioScrollRevealState();
}

class _StudioScrollRevealState extends State<StudioScrollReveal>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  ScrollPosition? _scrollPosition;
  bool _revealed = false;
  bool _checkScheduled = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      if (StudioMotion.shouldReduceAmbient(context)) {
        _revealed = true;
        return;
      }
      _controller = AnimationController(
        vsync: this,
        duration: widget.duration,
      );
    }

    if (!_revealed) {
      final nextPosition = Scrollable.maybeOf(context)?.position;
      if (nextPosition != _scrollPosition) {
        _scrollPosition?.removeListener(_scheduleCheck);
        _scrollPosition = nextPosition;
        _scrollPosition?.addListener(_scheduleCheck);
      }
      _scheduleCheck();
    }
  }

  void _scheduleCheck() {
    if (_revealed || _checkScheduled || !mounted) return;
    _checkScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScheduled = false;
      _evaluateVisibility();
    });
  }

  void _evaluateVisibility() {
    if (!mounted || _revealed) return;
    if (StudioMotion.shouldReduceAmbient(context)) {
      _revealNow(instant: true);
      return;
    }

    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return;

    final viewportHeight = MediaQuery.sizeOf(context).height;
    final top = renderObject.localToGlobal(Offset.zero).dy;
    final bottom = top + renderObject.size.height;

    final inView = top <= viewportHeight * widget.triggerFraction && bottom >= 0;
    if (inView) {
      _revealNow(instant: false);
    }
  }

  void _revealNow({required bool instant}) {
    if (_revealed) return;
    _revealed = true;
    _scrollPosition?.removeListener(_scheduleCheck);
    _scrollPosition = null;

    final controller = _controller;
    if (controller == null) return;

    if (instant) {
      controller.value = 1.0;
      return;
    }

    if (widget.delay > Duration.zero) {
      Future<void>.delayed(widget.delay, () {
        if (mounted && _controller != null) {
          _controller!.forward();
        }
      });
    } else {
      controller.forward();
    }
  }

  @override
  void dispose() {
    _scrollPosition?.removeListener(_scheduleCheck);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null || StudioMotion.shouldReduceAmbient(context)) {
      return widget.child;
    }

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final t = widget.curve.transform(controller.value);
        final opacity = t.clamp(0.0, 1.0);
        final dy = (1.0 - t) * widget.offsetY;
        final scale = widget.startScale + ((1.0 - widget.startScale) * t);

        Widget result = Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, dy),
            child: widget.startScale == 1.0
                ? child
                : Transform.scale(scale: scale, child: child),
          ),
        );
        return result;
      },
      child: widget.child,
    );
  }
}

/// One-shot hairline divider reveal that draws symmetrically from center.
class StudioDividerDraw extends StatefulWidget {
  final Color color;
  final double height;

  const StudioDividerDraw({
    super.key,
    required this.color,
    this.height = 1.0,
  });

  @override
  State<StudioDividerDraw> createState() => _StudioDividerDrawState();
}

class _StudioDividerDrawState extends State<StudioDividerDraw>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  ScrollPosition? _scrollPosition;
  bool _drawn = false;
  bool _checkScheduled = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      if (StudioMotion.shouldReduceAmbient(context)) {
        _drawn = true;
        return;
      }
      _controller = AnimationController(
        vsync: this,
        duration: StudioMotion.divider,
      );
    }

    if (!_drawn) {
      final nextPosition = Scrollable.maybeOf(context)?.position;
      if (nextPosition != _scrollPosition) {
        _scrollPosition?.removeListener(_scheduleCheck);
        _scrollPosition = nextPosition;
        _scrollPosition?.addListener(_scheduleCheck);
      }
      _scheduleCheck();
    }
  }

  void _scheduleCheck() {
    if (_drawn || _checkScheduled || !mounted) return;
    _checkScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScheduled = false;
      if (!mounted || _drawn) return;
      final renderObject = context.findRenderObject();
      if (renderObject is! RenderBox || !renderObject.hasSize) return;
      final viewportHeight = MediaQuery.sizeOf(context).height;
      final top = renderObject.localToGlobal(Offset.zero).dy;
      if (top <= viewportHeight * 0.94) {
        _drawn = true;
        _scrollPosition?.removeListener(_scheduleCheck);
        _scrollPosition = null;
        _controller?.forward();
      }
    });
  }

  @override
  void dispose() {
    _scrollPosition?.removeListener(_scheduleCheck);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final line = Container(height: widget.height, color: widget.color);
    final controller = _controller;
    if (controller == null || StudioMotion.shouldReduceAmbient(context)) {
      return line;
    }

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final t = StudioMotion.easeExpo.transform(controller.value);
        return Transform.scale(
          scaleX: t,
          alignment: Alignment.center,
          child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
        );
      },
      child: line,
    );
  }
}

/// Subtle cursor-reactive anodized-metal sheen for desktop cards & frames.
///
/// Driven by a [ValueNotifier] + pointer-delta throttling inside a
/// [RepaintBoundary], and mounts its [CustomPaint] layer **only** while
/// actively hovered/fading so idle cards carry zero extra shader cost.
class StudioCursorSheen extends StatefulWidget {
  final Widget child;
  final Color sheenColor;
  final double maxAlpha;
  final double radius;

  const StudioCursorSheen({
    super.key,
    required this.child,
    required this.sheenColor,
    this.maxAlpha = 0.06,
    this.radius = 220.0,
  });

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
    _fadeController!.forward();
  }

  void _onHover(Offset position) {
    // Skip sub-3px cursor jitter to cut gradient shader repaints substantially.
    if ((position - _cursorNotifier.value).distanceSquared < 9.0) return;
    _cursorNotifier.value = position;
  }

  void _onExit() {
    _fadeController?.reverse();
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
  final Offset position;
  final Color color;
  final double maxAlpha;
  final double radius;

  const _CursorSheenPainter({
    required this.position,
    required this.color,
    required this.maxAlpha,
    required this.radius,
  });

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

/// Hairline 2px scroll-progress rail scaled purely on the compositor via
/// `Transform.scale(scaleX: ...)` from a [ValueListenable].
class StudioScrollProgressRail extends StatelessWidget {
  final ValueListenable<double> progress;
  final Color color;

  const StudioScrollProgressRail({
    super.key,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ValueListenableBuilder<double>(
        valueListenable: progress,
        builder: (context, value, _) {
          final clamped = value.clamp(0.0, 1.0);
          return Opacity(
            opacity: clamped > 0.005 ? 1.0 : 0.0,
            child: Transform.scale(
              scaleX: clamped,
              alignment: Alignment.centerLeft,
              child: Container(
                height: 2.0,
                width: double.infinity,
                color: color,
              ),
            ),
          );
        },
      ),
    );
  }
}
