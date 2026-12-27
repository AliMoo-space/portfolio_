import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Hairline 2px scroll-progress rail scaled purely on the compositor via
/// `Transform.scale(scaleX: ...)` from a [ValueListenable].
class StudioScrollProgressRail extends StatelessWidget {
  const StudioScrollProgressRail({
    super.key,
    required this.progress,
    required this.color,
  });

  final ValueListenable<double> progress;
  final Color color;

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
