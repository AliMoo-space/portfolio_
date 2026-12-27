import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/widgets/layout/app_card.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_layout.dart';
import 'package:portfolio/core/design_system/widgets/media/studio_fade_image.dart';

/// Geometry-matched skeleton card shown while projects load.
class ProjectCardSkeleton extends StatelessWidget {
  const ProjectCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final radius6 = BorderRadius.circular(AppRadius.radius6);
    final radius8 = BorderRadius.circular(AppRadius.radius8);

    return AppCard(
      boxShadow: const [],
      padding: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AspectRatio(
            aspectRatio: 16 / 9,
            child: StudioShimmerBox(),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.space16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: StudioShimmerBox(height: 20, borderRadius: radius6),
                    ),
                    const Gap(AppSpacing.space16),
                    StudioShimmerBox(
                      width: 34,
                      height: 34,
                      borderRadius: radius8,
                    ),
                  ],
                ),
                const Gap(12),
                StudioShimmerBox(
                  width: double.infinity,
                  height: 14,
                  borderRadius: radius6,
                ),
                const Gap(8),
                StudioShimmerBox(width: 210, height: 14, borderRadius: radius6),
                const Gap(14),
                Row(
                  children: [
                    StudioShimmerBox(
                      width: 68,
                      height: 24,
                      borderRadius: radius6,
                    ),
                    const Gap(6),
                    StudioShimmerBox(
                      width: 82,
                      height: 24,
                      borderRadius: radius6,
                    ),
                  ],
                ),
                const Gap(12),
                const StudioDividerLine(),
                const Gap(12),
                Row(
                  children: [
                    StudioShimmerBox(
                      width: 56,
                      height: 14,
                      borderRadius: radius6,
                    ),
                    const Spacer(),
                    StudioShimmerBox(
                      width: 84,
                      height: 14,
                      borderRadius: radius6,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
