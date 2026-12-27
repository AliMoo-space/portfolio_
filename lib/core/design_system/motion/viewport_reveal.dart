import 'dart:async';

import 'package:flutter/material.dart';

import 'package:portfolio/core/design_system/motion/motion_tokens.dart';

/// Shared one-shot viewport visibility observer used by [StudioScrollReveal]
/// and [StudioDividerDraw], avoiding duplicated [ScrollPosition] listener logic.
class _ViewportOnceTrigger extends StatefulWidget {
  const _ViewportOnceTrigger({
    required this.duration,
    required this.triggerFraction,
    required this.builder,
    required this.child,
    this.delay = Duration.zero,
  });

  final Duration duration;
  final Duration delay;
  final double triggerFraction;
  final Widget Function(BuildContext context, double value, Widget child)
      builder;
  final Widget child;

  @override
  State<_ViewportOnceTrigger> createState() => _ViewportOnceTriggerState();
}

class _ViewportOnceTriggerState extends State<_ViewportOnceTrigger>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  ScrollPosition? _scrollPosition;
  Timer? _delayTimer;
  bool _triggered = false;
  bool _checkScheduled = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      if (StudioMotion.shouldReduceAmbient(context)) {
        _triggered = true;
        return;
      }
      _controller = AnimationController(
        vsync: this,
        duration: widget.duration,
      );
    }

    if (!_triggered) {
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
    if (_triggered || _checkScheduled || !mounted) return;
    _checkScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScheduled = false;
      _evaluateVisibility();
    });
  }

  void _evaluateVisibility() {
    if (!mounted || _triggered) return;
    if (StudioMotion.shouldReduceAmbient(context)) {
      _fire(instant: true);
      return;
    }

    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return;

    final viewportHeight = MediaQuery.sizeOf(context).height;
    final top = renderObject.localToGlobal(Offset.zero).dy;
    final bottom = top + renderObject.size.height;

    if (top <= viewportHeight * widget.triggerFraction && bottom >= 0) {
      _fire(instant: false);
    }
  }

  void _fire({required bool instant}) {
    if (_triggered) return;
    _triggered = true;
    _scrollPosition?.removeListener(_scheduleCheck);
    _scrollPosition = null;

    final controller = _controller;
    if (controller == null) return;

    if (instant) {
      controller.value = 1.0;
      return;
    }

    if (widget.delay > Duration.zero) {
      _delayTimer = Timer(widget.delay, () {
        if (mounted) unawaited(_controller?.forward());
      });
    } else {
      unawaited(controller.forward());
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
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
      builder: (context, child) =>
          widget.builder(context, controller.value, child!),
      child: widget.child,
    );
  }
}

/// One-shot scroll-triggered reveal with vertical glide, fade, and optional scale.
class StudioScrollReveal extends StatelessWidget {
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

  final Widget child;
  final Duration duration;
  final Duration delay;
  final double offsetY;
  final double startScale;
  final Curve curve;
  final double triggerFraction;

  @override
  Widget build(BuildContext context) {
    return _ViewportOnceTrigger(
      duration: duration,
      delay: delay,
      triggerFraction: triggerFraction,
      child: child,
      builder: (context, value, child) {
        final t = curve.transform(value);
        final opacity = t.clamp(0.0, 1.0);
        final dy = (1.0 - t) * offsetY;
        final scale = startScale + ((1.0 - startScale) * t);

        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, dy),
            child: startScale == 1.0
                ? child
                : Transform.scale(scale: scale, child: child),
          ),
        );
      },
    );
  }
}

/// One-shot hairline divider reveal that draws symmetrically from center.
class StudioDividerDraw extends StatelessWidget {
  const StudioDividerDraw({
    super.key,
    required this.color,
    this.height = 1.0,
  });

  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return _ViewportOnceTrigger(
      duration: StudioMotion.divider,
      triggerFraction: 0.94,
      child: Container(height: height, color: color),
      builder: (context, value, line) {
        final t = StudioMotion.easeExpo.transform(value);
        return Transform.scale(
          scaleX: t,
          alignment: Alignment.center,
          child: Opacity(opacity: t.clamp(0.0, 1.0), child: line),
        );
      },
    );
  }
}

/// Controlled entrance animation (replaces `flutter_animate` in HeroSection)
/// that triggers once [released] becomes `true`, respecting reduced motion.
class StudioEntrance extends StatefulWidget {
  const StudioEntrance({
    super.key,
    required this.child,
    this.released = true,
    this.delay = Duration.zero,
    this.duration = StudioMotion.reveal,
    this.offsetY = 16.0,
    this.startScale = 1.0,
    this.curve = StudioMotion.easeOut,
  });

  final Widget child;
  final bool released;
  final Duration delay;
  final Duration duration;
  final double offsetY;
  final double startScale;
  final Curve curve;

  @override
  State<StudioEntrance> createState() => _StudioEntranceState();
}

class _StudioEntranceState extends State<StudioEntrance>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Timer? _delayTimer;
  bool _started = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      if (StudioMotion.shouldReduceAmbient(context)) {
        _started = true;
        return;
      }
      _controller = AnimationController(
        vsync: this,
        duration: widget.duration,
      );
      if (widget.released) {
        _start();
      }
    }
  }

  @override
  void didUpdateWidget(covariant StudioEntrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.released && !_started) {
      _start();
    }
  }

  void _start() {
    if (_started) return;
    _started = true;
    final controller = _controller;
    if (controller == null) return;

    if (widget.delay > Duration.zero) {
      _delayTimer = Timer(widget.delay, () {
        if (mounted) unawaited(_controller?.forward());
      });
    } else {
      unawaited(controller.forward());
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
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

        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, dy),
            child: widget.startScale == 1.0
                ? child
                : Transform.scale(scale: scale, child: child),
          ),
        );
      },
      child: widget.child,
    );
  }
}
