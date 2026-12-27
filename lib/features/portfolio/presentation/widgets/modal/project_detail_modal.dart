import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/motion/motion_tokens.dart';
import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/buttons/app_icon_button.dart';
import 'package:portfolio/core/design_system/widgets/chips/studio_badges.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_layout.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/core/utils/external_url_launcher.dart';
import 'package:portfolio/features/portfolio/data/models/project_model.dart';
import 'package:portfolio/features/portfolio/presentation/widgets/modal/project_gallery_preview.dart';
import 'package:portfolio/features/portfolio/presentation/widgets/modal/project_modal_actions.dart';

/// Opens a responsive case-study view for [project]:
/// centered editorial dialog on desktop/tablet, bottom sheet on mobile.
Future<void> showProjectDetailModal(
  BuildContext context,
  ProjectModel project,
) {
  final isMobile = context.viewportWidth < 680;
  final disableAnimations = context.disableAnimations;

  if (isMobile) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      sheetAnimationStyle: AnimationStyle(
        duration: disableAnimations ? Duration.zero : StudioMotion.modal,
        reverseDuration: disableAnimations ? Duration.zero : StudioMotion.fast,
        curve: StudioMotion.easeOut,
      ),
      builder: (_) => _ProjectDetailSheet(project: project, isSheet: true),
    );
  }

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close details',
    barrierColor: AppColors.black.withValues(alpha: 0.65),
    transitionDuration: disableAnimations ? Duration.zero : StudioMotion.modal,
    transitionBuilder: (ctx, animation, secondaryAnimation, child) {
      if (disableAnimations) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: StudioMotion.easeOut,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: Transform.translate(
          offset: Offset(0, (1.0 - curved.value) * 14.0),
          child: Transform.scale(
            scale: 0.955 + (curved.value * 0.045),
            child: child,
          ),
        ),
      );
    },
    pageBuilder: (_, _, _) => Dialog(
      backgroundColor: AppColors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780, maxHeight: 780),
        child: _ProjectDetailSheet(project: project, isSheet: false),
      ),
    ),
  );
}

class _ProjectDetailSheet extends StatelessWidget {
  const _ProjectDetailSheet({
    required this.project,
    required this.isSheet,
  });

  final ProjectModel project;
  final bool isSheet;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final borderRadius = isSheet
        ? const BorderRadius.vertical(top: Radius.circular(AppRadius.radius20))
        : BorderRadius.circular(AppRadius.radius20);

    return Container(
      constraints: isSheet
          ? BoxConstraints(maxHeight: screenHeight * 0.90)
          : const BoxConstraints(),
      decoration: BoxDecoration(
        color: studio.card,
        borderRadius: borderRadius,
        border: Border.all(color: studio.hairline),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: studio.isDark ? 0.50 : 0.16),
            blurRadius: 36,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSheet)
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 4),
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: studio.hairlineStrong,
                    borderRadius: BorderRadius.circular(AppRadius.radiusFull),
                  ),
                ),
              ),
            _buildHeader(context),
            const StudioDividerLine(),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isSheet ? 20 : 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProjectGalleryPreview(project: project),
                    const Gap(AppSpacing.space24),
                    AppText(
                      'Overview',
                      style: AppTextStyles.titleSmall.copyWith(
                        fontSize: 14.0,
                        fontWeight: FontWeight.w700,
                      ),
                      color: studio.ink,
                    ),
                    const Gap(AppSpacing.space8),
                    AppText(
                      project.description.isNotEmpty
                          ? project.description
                          : 'A dedicated Flutter application engineered with Clean Architecture and reactive state management.',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontSize: 15.0,
                        height: 1.65,
                      ),
                      color: studio.inkMuted,
                    ),
                    if (project.highlights.isNotEmpty) ...[
                      const Gap(AppSpacing.space24),
                      AppText(
                        'Key engineering highlights',
                        style: AppTextStyles.titleSmall.copyWith(
                          fontSize: 14.0,
                          fontWeight: FontWeight.w700,
                        ),
                        color: studio.ink,
                      ),
                      const Gap(AppSpacing.space12),
                      for (final point in project.highlights)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: studio.brand,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              const Gap(AppSpacing.space12),
                              Expanded(
                                child: AppText(
                                  point,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    fontSize: 14.5,
                                    height: 1.55,
                                  ),
                                  color: studio.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                    const Gap(AppSpacing.space20),
                    AppText(
                      'Architecture & stack',
                      style: AppTextStyles.titleSmall.copyWith(
                        fontSize: 14.0,
                        fontWeight: FontWeight.w700,
                      ),
                      color: studio.ink,
                    ),
                    const Gap(AppSpacing.space12),
                    Wrap(
                      spacing: AppSpacing.space8,
                      runSpacing: AppSpacing.space8,
                      children: [
                        for (final tech in project.resolvedTechStack)
                          StudioTagChip(
                            label: tech,
                            fontSize: 12.0,
                            radius: AppRadius.radius8,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 6,
                            ),
                            usePrimaryInk: true,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (project.hasExternalLinks) ...[
              const StudioDividerLine(),
              SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isSheet ? 20 : 28,
                    vertical: 16,
                  ),
                  child: ProjectModalActions(project: project),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final studio = context.studio;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        isSheet ? 20 : 28,
        isSheet ? 10 : 20,
        isSheet ? 12 : 18,
        14,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.space8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    AppText(
                      project.resolvedCategory,
                      style: AppTextStyles.monoMeta(
                        fontSize: 12.0,
                        color: studio.brand,
                      ),
                    ),
                    if (project.appStoreUrl != null)
                      StudioPillBadge.tinted(
                        label: 'App Store',
                        tooltip: 'Open on App Store',
                        icon: Icons.apple_rounded,
                        accentColor: studio.storeBlue,
                        isDark: studio.isDark,
                        onTap: () => openExternalUrl(project.appStoreUrl!),
                      ),
                    if (project.playStoreUrl != null)
                      StudioPillBadge.tinted(
                        label: 'Google Play',
                        tooltip: 'Open on Google Play',
                        icon: Icons.shop_rounded,
                        accentColor: AppColors.playStoreEmerald,
                        isDark: studio.isDark,
                        onTap: () => openExternalUrl(project.playStoreUrl!),
                      ),
                  ],
                ),
                const Gap(6),
                AppText(
                  project.title,
                  style: AppTextStyles.cardHeading(
                    fontSize: isSheet ? 22.0 : 26.0,
                    color: studio.ink,
                  ),
                ),
              ],
            ),
          ),
          AppIconButton(
            variant: AppIconButtonVariant.outlined,
            size: 38,
            iconSize: 20,
            borderRadius: AppRadius.radius8,
            tooltip: 'Close details',
            icon: Icons.close_rounded,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
