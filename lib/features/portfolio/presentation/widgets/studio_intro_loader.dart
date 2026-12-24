import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../core/design_system/colors/app_colors.dart';
import '../../../../core/design_system/spacing/app_radius.dart';
import '../../../../core/design_system/spacing/app_spacing.dart';
import '../../../../core/design_system/typography/app_text_styles.dart';
import '../../../../core/design_system/widgets/text/app_text.dart';
import 'studio_layout.dart';

bool get _isInTest =>
    WidgetsBinding.instance.runtimeType.toString().contains('Test');

/// Architectural Monogram (`AM`) + Hairline Sweep studio intro preloader.
///
/// Sits over the initial portfolio content while assets & initial API requests
/// warm up in the background, then smoothly reveals the hero and unmounts itself.
class StudioIntroOverlay extends StatefulWidget {
  final VoidCallback? onExitStart;
  final VoidCallback? onFinished;
  final bool forceShowInTests;

  const StudioIntroOverlay({
    super.key,
    this.onExitStart,
    this.onFinished,
    this.forceShowInTests = false,
  });

  @override
  State<StudioIntroOverlay> createState() => _StudioIntroOverlayState();
}

class _StudioIntroOverlayState extends State<StudioIntroOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _dismissed = false;
  bool _exitSignaled = false;
  bool _precached = false;

  @override
  void initState() {
    super.initState();

    final skipForTest = _isInTest && !widget.forceShowInTests;
    _dismissed = skipForTest;

    // Snappy handoff on Web since the HTML preloader already covered boot time.
    final totalDuration = kIsWeb
        ? const Duration(milliseconds: 780)
        : const Duration(milliseconds: 1450);

    _controller = AnimationController(
      vsync: this,
      duration: totalDuration,
    );

    if (!skipForTest) {
      _controller.addListener(_handleTick);
      _controller.addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          if (!_exitSignaled) {
            _exitSignaled = true;
            widget.onExitStart?.call();
          }
          setState(() => _dismissed = true);
          widget.onFinished?.call();
        }
      });
      _controller.forward();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_exitSignaled) {
          _exitSignaled = true;
          widget.onExitStart?.call();
        }
      });
    }
  }

  void _handleTick() {
    if (!_exitSignaled && _controller.value >= 0.78) {
      _exitSignaled = true;
      widget.onExitStart?.call();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_precached && !_isInTest) {
      _precached = true;
      final viewportWidth = MediaQuery.sizeOf(context).width;
      final portraitWidth = StudioLayout.portraitCacheWidth(viewportWidth);
      final coverWidth = StudioLayout.coverCacheWidth(viewportWidth);
      // Prioritize the hero portrait first, then warm up lightweight WebP
      // project covers using exact matching ResizeImage keys for 100% cache hit.
      precacheImage(
        ResizeImage(
          const AssetImage('assets/portrait_formal.webp'),
          width: portraitWidth,
        ),
        context,
      ).whenComplete(() {
        if (!mounted) return;
        const secondaryCovers = [
          'assets/default_project_cover.webp',
          'assets/amizan_cover.webp',
          'assets/discover_islam_cover.webp',
          'assets/serv5_hub_cover.webp',
        ];
        for (final asset in secondaryCovers) {
          precacheImage(
            ResizeImage(AssetImage(asset), width: coverWidth),
            context,
          );
        }
      });
    }

    if (!_dismissed && MediaQuery.of(context).disableAnimations) {
      _controller.stop();
      _dismissed = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_exitSignaled) {
          _exitSignaled = true;
          widget.onExitStart?.call();
        }
        widget.onFinished?.call();
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTick);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_dismissed) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;

        // 0.00 -> 0.26: Soft entrance settle with gentle scale & fade
        final enterCurve = Curves.easeOutQuart.transform(
          (t / 0.26).clamp(0.0, 1.0),
        );
        final enterOpacity = enterCurve;
        final enterOffsetY = (1.0 - enterCurve) * 12.0;
        final enterScale = 0.96 + (enterCurve * 0.04);

        // 0.06 -> 0.74: Silky perimeter sweep + linear progress rail
        final sweepProgress = Curves.easeInOutQuart.transform(
          ((t - 0.06) / 0.68).clamp(0.0, 1.0),
        );

        // 0.74 -> 0.80: Brief beat at 100% before melting away
        // 0.80 -> 1.00: Velvety exit fade revealing the Hero underneath
        final exitT = ((t - 0.80) / 0.20).clamp(0.0, 1.0);
        final exitCurve = Curves.easeInOutCubic.transform(exitT);
        final overlayOpacity = 1.0 - exitCurve;
        final exitLiftY = -exitCurve * 10.0;
        final contentScale = enterScale * (1.0 - (exitCurve * 0.02));

        return IgnorePointer(
          ignoring: exitT > 0.05,
          child: Opacity(
            opacity: overlayOpacity,
            child: ColoredBox(
              color: AppColors.canvas(isDark),
              child: Center(
                child: Transform.translate(
                  offset: Offset(0, enterOffsetY + exitLiftY),
                  child: Transform.scale(
                    scale: contentScale,
                    child: Opacity(
                      opacity: enterOpacity,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Architectural AM Monogram + Hairline Sweep Border
                          SizedBox(
                            width: 78,
                            height: 78,
                            child: CustomPaint(
                              painter: _MonogramSweepPainter(
                                progress: sweepProgress,
                                borderRadius: AppRadius.radius16,
                                baseBorderColor: AppColors.hairline(isDark),
                                accentColor: AppColors.brand(isDark),
                                fillColor: AppColors.card(isDark),
                              ),
                              child: Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    AppText(
                                      'AM',
                                      style: AppTextStyles.cardHeading(
                                        fontSize: 24.0,
                                        color: AppColors.ink(isDark),
                                      ).copyWith(
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -1.0,
                                        height: 1.0,
                                      ),
                                    ),
                                    const Gap(3),
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 3),
                                      child: Container(
                                        width: 5.5,
                                        height: 5.5,
                                        decoration: BoxDecoration(
                                          color: AppColors.brand(isDark),
                                          borderRadius:
                                              BorderRadius.circular(1.8),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const Gap(AppSpacing.space20),
                          AppText(
                            'Ali Mohamed',
                            style: AppTextStyles.navLogo(
                              fontSize: 17.5,
                              color: AppColors.ink(isDark),
                            ),
                          ),
                          const Gap(4),
                          AppText(
                            'Flutter & Mobile Engineer',
                            style: AppTextStyles.monoMeta(
                              fontSize: 11.5,
                              color: AppColors.inkSubtle(isDark),
                            ),
                          ),
                          const Gap(AppSpacing.space24),
                          // Hairline Progress Rail
                          Container(
                            width: 156,
                            height: 3,
                            decoration: BoxDecoration(
                              color: AppColors.hairline(isDark),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.radiusFull),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                width: 156 * sweepProgress,
                                height: 3,
                                decoration: BoxDecoration(
                                  color: AppColors.brand(isDark),
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.radiusFull,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MonogramSweepPainter extends CustomPainter {
  final double progress;
  final double borderRadius;
  final Color baseBorderColor;
  final Color accentColor;
  final Color fillColor;

  const _MonogramSweepPainter({
    required this.progress,
    required this.borderRadius,
    required this.baseBorderColor,
    required this.accentColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final insetRect = rect.deflate(1.0);
    final rrect = RRect.fromRectAndRadius(
      insetRect,
      Radius.circular(borderRadius),
    );

    // 1. Matte studio surface fill
    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    canvas.drawRRect(rrect, fillPaint);

    // 2. Crisp base hairline border
    final basePaint = Paint()
      ..color = baseBorderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawRRect(rrect, basePaint);

    if (progress <= 0.0) return;

    // 3. Architectural perimeter sweep starting from top-center clockwise
    final path = Path()..addRRect(rrect);
    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;

    final metric = metrics.first;
    final totalLength = metric.length;
    final drawLength = totalLength * progress.clamp(0.0, 1.0);

    // Offset start so the sweep begins smoothly from the top edge
    final startOffset = totalLength * 0.125;
    final Path sweptPath;
    if (startOffset + drawLength <= totalLength) {
      sweptPath = metric.extractPath(startOffset, startOffset + drawLength);
    } else {
      sweptPath = metric.extractPath(startOffset, totalLength)
        ..addPath(
          metric.extractPath(0, (startOffset + drawLength) - totalLength),
          Offset.zero,
        );
    }

    final sweepPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(sweptPath, sweepPaint);

    // 4. Crisp leading point highlight while actively tracing
    if (progress > 0.02 && progress < 0.98) {
      final tipDistance = (startOffset + drawLength) % totalLength;
      final tangent = metric.getTangentForOffset(tipDistance);
      if (tangent != null) {
        final glowPaint = Paint()
          ..color = accentColor.withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);
        canvas.drawCircle(tangent.position, math.min(4.0, 3.5), glowPaint);

        final dotPaint = Paint()..color = accentColor;
        canvas.drawCircle(tangent.position, 2.2, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MonogramSweepPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.baseBorderColor != baseBorderColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.fillColor != fillColor;
  }
}
