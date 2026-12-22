import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/app_colors.dart';

bool get _isInTest =>
    WidgetsBinding.instance.runtimeType.toString().contains('Test');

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
                child: _StudioImageShimmer(isDark: isDark),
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

class _StudioImageShimmer extends StatefulWidget {
  final bool isDark;

  const _StudioImageShimmer({required this.isDark});

  @override
  State<_StudioImageShimmer> createState() => _StudioImageShimmerState();
}

class _StudioImageShimmerState extends State<_StudioImageShimmer>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (!_isInTest) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1200),
      )..repeat();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = AppColors.panel(widget.isDark);
    final highlightColor = AppColors.hairline(widget.isDark).withValues(
      alpha: widget.isDark ? 0.45 : 0.65,
    );

    final controller = _controller;
    if (controller == null) {
      return ColoredBox(color: baseColor);
    }

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final slide = (controller.value * 2.4) - 1.2;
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
    );
  }
}
