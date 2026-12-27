import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/constants/app_assets.dart';
import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_layout.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/core/utils/app_environment.dart';
import 'package:portfolio/features/portfolio/data/catalog/portfolio_catalog.dart';

/// Architectural Monogram (`AM`) + Hairline Sweep studio intro preloader.
///
/// Warms up hero portrait & project cover assets in the background, then
/// smoothly reveals the hero and unmounts itself.
class StudioIntroOverlay extends StatefulWidget {
  const StudioIntroOverlay({
    super.key,
    this.onExitStart,
    this.onFinished,
    this.forceShowInTests = false,
  });

  final VoidCallback? onExitStart;
  final VoidCallback? onFinished;
  final bool forceShowInTests;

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

    final skipForTest = AppEnvironment.isTest && !widget.forceShowInTests;
    _dismissed = skipForTest;

    // Snappy handoff on Web since the HTML preloader already covered boot time.
    final totalDuration = kIsWeb
        ? const Duration(milliseconds: 780)
        : const Duration(milliseconds: 1450);

    _controller = AnimationController(vsync: this, duration: totalDuration);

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
      unawaited(_controller.forward());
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

    if (!_precached && !AppEnvironment.isTest) {
      _precached = true;
      final viewportWidth = context.viewportWidth;
      final portraitWidth = StudioLayout.portraitCacheWidth(viewportWidth);
      final coverWidth = StudioLayout.coverCacheWidth(viewportWidth);

      unawaited(
        precacheImage(
          ResizeImage(
            const AssetImage(AppAssets.portraitFormal),
            width: portraitWidth,
          ),
          context,
        ).whenComplete(() {
          if (!mounted) return;
          for (final asset in AppAssets.introPrecacheCovers) {
            unawaited(
              precacheImage(
                ResizeImage(AssetImage(asset), width: coverWidth),
                context,
              ),
            );
          }
        }),
      );
    }

    if (!_dismissed && context.disableAnimations) {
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
    if (_dismissed) return const SizedBox.shrink();

    final studio = context.studio;
    const profile = PortfolioCatalog.profile;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;

        final enterCurve =
            Curves.easeOutQuart.transform((t / 0.26).clamp(0.0, 1.0));
        final enterOpacity = enterCurve;
        final enterOffsetY = (1.0 - enterCurve) * 12.0;
        final enterScale = 0.96 + (enterCurve * 0.04);

        final sweepProgress = Curves.easeInOutQuart
            .transform(((t - 0.06) / 0.68).clamp(0.0, 1.0));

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
              color: studio.canvas,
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
                          SizedBox(
                            width: 78,
                            height: 78,
                            child: CustomPaint(
                              painter: _MonogramSweepPainter(
                                progress: sweepProgress,
                                borderRadius: AppRadius.radius16,
                                baseBorderColor: studio.hairline,
                                accentColor: studio.brand,
                                fillColor: studio.card,
                              ),
                              child: Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    AppText(
                                      profile.monogram,
                                      style: AppTextStyles.cardHeading(
                                        fontSize: 24.0,
                                        color: studio.ink,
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
                                          color: studio.brand,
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
                            profile.name,
                            style: AppTextStyles.navLogo(
                              fontSize: 17.5,
                              color: studio.ink,
                            ),
                          ),
                          const Gap(4),
                          AppText(
                            profile.shortRole,
                            style: AppTextStyles.monoMeta(
                              fontSize: 11.5,
                              color: studio.inkSubtle,
                            ),
                          ),
                          const Gap(AppSpacing.space24),
                          Container(
                            width: 156,
                            height: 3,
                            decoration: BoxDecoration(
                              color: studio.hairline,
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
                                  color: studio.brand,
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
  const _MonogramSweepPainter({
    required this.progress,
    required this.borderRadius,
    required this.baseBorderColor,
    required this.accentColor,
    required this.fillColor,
  });

  final double progress;
  final double borderRadius;
  final Color baseBorderColor;
  final Color accentColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(1.0),
      Radius.circular(borderRadius),
    );

    canvas.drawRRect(
      rrect,
      Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill,
    );

    canvas.drawRRect(
      rrect,
      Paint()
        ..color = baseBorderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    if (progress <= 0.0) return;

    final path = Path()..addRRect(rrect);
    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;

    final metric = metrics.first;
    final totalLength = metric.length;
    final drawLength = totalLength * progress.clamp(0.0, 1.0);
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

    canvas.drawPath(
      sweptPath,
      Paint()
        ..color = accentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    if (progress > 0.02 && progress < 0.98) {
      final tipDistance = (startOffset + drawLength) % totalLength;
      final tangent = metric.getTangentForOffset(tipDistance);
      if (tangent != null) {
        canvas.drawCircle(
          tangent.position,
          math.min(4.0, 3.5),
          Paint()
            ..color = accentColor.withValues(alpha: 0.35)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0),
        );
        canvas.drawCircle(tangent.position, 2.2, Paint()..color = accentColor);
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
