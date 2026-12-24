import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../../core/design_system/colors/app_colors.dart';

bool get _isInTest =>
    WidgetsBinding.instance.runtimeType.toString().contains('Test');

/// Single shared clock powering all mounted [StudioShimmerBox] widgets so
/// skeleton grids run off **one** ticker instead of 18+ separate controllers.
/// Stops automatically the moment the last shimmer unmounts.
final class _StudioShimmerClock extends ChangeNotifier {
  _StudioShimmerClock._();

  static final _StudioShimmerClock instance = _StudioShimmerClock._();
  static const int _periodMicros = 1200000;

  Ticker? _ticker;
  int _activeCount = 0;
  double _phase = 0.0;

  double get phase => _phase;

  void attach() {
    if (_isInTest) return;
    _activeCount++;
    _ticker ??= Ticker(_onTick)..start();
  }

  void detach() {
    if (_isInTest) return;
    if (_activeCount > 0) _activeCount--;
    if (_activeCount == 0 && _ticker != null) {
      _ticker!.stop();
      _ticker!.dispose();
      _ticker = null;
      _phase = 0.0;
    }
  }

  void _onTick(Duration elapsed) {
    final next = (elapsed.inMicroseconds % _periodMicros) / _periodMicros;
    if ((next - _phase).abs() >= 0.004) {
      _phase = next;
      notifyListeners();
    }
  }
}

/// Asset image with a subtle studio shimmer placeholder while downloading on
/// slow connections and a smooth fade-in once the first frame is ready.
///
/// Images already decoded in memory (`wasSynchronouslyLoaded == true`) render
/// immediately without flicker.
class StudioFadeAssetImage extends StatelessWidget {
  final String assetPath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final int? cacheWidth;
  final FilterQuality filterQuality;
  final ImageErrorWidgetBuilder? errorBuilder;

  const StudioFadeAssetImage({
    super.key,
    required this.assetPath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.cacheWidth,
    this.filterQuality = FilterQuality.medium,
    this.errorBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnimations = MediaQuery.of(context).disableAnimations;

    return Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      cacheWidth: cacheWidth,
      filterQuality: filterQuality,
      gaplessPlayback: true,
      errorBuilder: errorBuilder,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || disableAnimations) {
          return child;
        }
        final isLoaded = frame != null;
        return Stack(
          fit: StackFit.passthrough,
          children: [
            if (!isLoaded)
              Positioned.fill(
                child: StudioShimmerBox(isDark: isDark),
              ),
            AnimatedOpacity(
              opacity: isLoaded ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              child: child,
            ),
          ],
        );
      },
    );
  }
}

/// Reusable matte studio shimmer block shared by image placeholders and
/// project card loading skeletons. Shares a single ticker across the app.
class StudioShimmerBox extends StatefulWidget {
  final bool isDark;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const StudioShimmerBox({
    super.key,
    required this.isDark,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  State<StudioShimmerBox> createState() => _StudioShimmerBoxState();
}

class _StudioShimmerBoxState extends State<StudioShimmerBox> {
  bool _attached = false;

  void _syncClock(bool shouldAnimate) {
    if (shouldAnimate && !_attached) {
      _attached = true;
      _StudioShimmerClock.instance.attach();
    } else if (!shouldAnimate && _attached) {
      _attached = false;
      _StudioShimmerClock.instance.detach();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncClock(!_isInTest && !MediaQuery.of(context).disableAnimations);
  }

  @override
  void dispose() {
    _syncClock(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.of(context).disableAnimations;
    final baseColor = AppColors.panel(widget.isDark);
    final highlightColor = AppColors.hairline(widget.isDark).withValues(
      alpha: widget.isDark ? 0.50 : 0.45,
    );

    final Widget fill;
    if (_isInTest || disableAnimations) {
      fill = ColoredBox(color: baseColor);
    } else {
      fill = RepaintBoundary(
        child: ListenableBuilder(
          listenable: _StudioShimmerClock.instance,
          builder: (context, _) {
            final slide = (_StudioShimmerClock.instance.phase * 2.4) - 1.2;
            return DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(slide - 0.6, -0.2),
                  end: Alignment(slide + 0.6, 0.2),
                  colors: [
                    baseColor,
                    highlightColor,
                    baseColor,
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            );
          },
        ),
      );
    }

    final Widget sized = (widget.width != null || widget.height != null)
        ? SizedBox(width: widget.width, height: widget.height, child: fill)
        : fill;

    if (widget.borderRadius != null) {
      return ClipRRect(borderRadius: widget.borderRadius!, child: sized);
    }
    return sized;
  }
}
