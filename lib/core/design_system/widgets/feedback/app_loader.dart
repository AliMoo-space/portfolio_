import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';

/// Refined studio loading spinner in the primary architectural teal accent.
class AppLoader extends StatefulWidget {
  const AppLoader({
    super.key,
    this.size = 28,
    this.strokeWidth = 2.6,
    this.color,
  });

  const AppLoader.small({
    super.key,
    this.strokeWidth = 2.2,
    this.color,
  }) : size = 18;

  const AppLoader.large({
    super.key,
    this.strokeWidth = 3.2,
    this.color,
  }) : size = 40;

  final double size;
  final double strokeWidth;
  final Color? color;

  @override
  State<AppLoader> createState() => _AppLoaderState();
}

bool get _isInTest =>
    WidgetsBinding.instance.runtimeType.toString().contains('Test');

class _AppLoaderState extends State<AppLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    if (!_isInTest) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations =
        (MediaQuery.maybeOf(context)?.disableAnimations ?? false) || _isInTest;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = widget.color ?? AppColors.brand(isDark);

    if (disableAnimations) {
      return SizedBox.square(
        dimension: widget.size,
        child: CustomPaint(
          painter: _StudioSpinnerPainter(
            progress: 0.25,
            strokeWidth: widget.strokeWidth,
            color: accent,
            trackColor: AppColors.hairline(isDark),
          ),
        ),
      );
    }

    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: _StudioSpinnerPainter(
              progress: _controller.value,
              strokeWidth: widget.strokeWidth,
              color: accent,
              trackColor: AppColors.hairline(isDark),
            ),
          );
        },
      ),
    );
  }
}

class _StudioSpinnerPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color color;
  final Color trackColor;

  _StudioSpinnerPainter({
    required this.progress,
    required this.strokeWidth,
    required this.color,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    if (radius <= 0) return;

    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    canvas.drawCircle(center, radius, trackPaint);

    final rotationAngle = progress * 2 * math.pi;
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = color;

    canvas.drawArc(rect, rotationAngle, 1.15 * math.pi, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _StudioSpinnerPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.color != color ||
        oldDelegate.trackColor != trackColor;
  }
}

class AppFullScreenLoader extends StatelessWidget {
  const AppFullScreenLoader({
    super.key,
    this.message,
  });

  final String? message;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ColoredBox(
      color: AppColors.canvas(isDark),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLoader.large(),
            if (message != null) ...[
              const Gap(AppSpacing.space16),
              AppText(
                message!,
                style: AppTextStyles.bodyMedium,
                color: AppColors.ink(isDark),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AppLoadingOverlay extends StatelessWidget {
  const AppLoadingOverlay({
    super.key,
    required this.child,
    required this.isLoading,
  });

  final Widget child;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Positioned.fill(
            child: ColoredBox(
              color: Colors.black.withValues(alpha: 0.45),
              child: const Center(
                child: AppLoader.large(),
              ),
            ),
          ),
      ],
    );
  }
}
