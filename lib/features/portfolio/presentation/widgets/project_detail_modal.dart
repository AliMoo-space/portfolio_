import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/design_system/colors/app_colors.dart';
import '../../../../core/design_system/spacing/app_radius.dart';
import '../../../../core/design_system/spacing/app_spacing.dart';
import '../../../../core/design_system/typography/app_text_styles.dart';
import '../../../../core/design_system/widgets/buttons/app_button.dart';
import '../../../../core/design_system/widgets/feedback/app_loader.dart';
import '../../../../core/design_system/widgets/media/profile_photo_viewer.dart';
import '../../../../core/design_system/widgets/text/app_text.dart';
import '../../data/models/project_model.dart';

const String _defaultCoverAsset = 'assets/default_project_cover.jpg';

/// Opens a responsive case-study view for [project]:
/// centered editorial dialog on desktop/tablet, smooth sheet on mobile.
Future<void> showProjectDetailModal(
  BuildContext context,
  ProjectModel project,
) {
  final width = MediaQuery.sizeOf(context).width;
  final isMobile = width < 680;

  if (isMobile) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (ctx) => _ProjectDetailSheet(project: project, isSheet: true),
    );
  }

  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (ctx) => Dialog(
      backgroundColor: AppColors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760, maxHeight: 760),
        child: _ProjectDetailSheet(project: project, isSheet: false),
      ),
    ),
  );
}

class _ProjectDetailSheet extends StatelessWidget {
  final ProjectModel project;
  final bool isSheet;

  const _ProjectDetailSheet({
    required this.project,
    required this.isSheet,
  });

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (e) {
      debugPrint('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenHeight = MediaQuery.sizeOf(context).height;

    final content = Container(
      constraints: isSheet
          ? BoxConstraints(maxHeight: screenHeight * 0.88)
          : const BoxConstraints(),
      decoration: BoxDecoration(
        color: AppColors.card(isDark),
        borderRadius: isSheet
            ? const BorderRadius.vertical(
                top: Radius.circular(AppRadius.radius20),
              )
            : BorderRadius.circular(AppRadius.radius20),
        border: Border.all(color: AppColors.hairline(isDark)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.16),
            blurRadius: 36,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: isSheet
            ? const BorderRadius.vertical(
                top: Radius.circular(AppRadius.radius20),
              )
            : BorderRadius.circular(AppRadius.radius20),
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
                    color: AppColors.hairlineStrong(isDark),
                    borderRadius: BorderRadius.circular(AppRadius.radiusFull),
                  ),
                ),
              ),
            // Top Header Bar
            Padding(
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
                                color: AppColors.brand(isDark),
                              ),
                            ),
                            if (project.playStoreUrl != null)
                              _ModalBadge(
                                label: 'Google Play',
                                icon: Icons.shop_rounded,
                                color: AppColors.playStoreEmerald,
                                isDark: isDark,
                              ),
                            if (project.fork)
                              _ModalBadge(
                                label: 'Forked Repo',
                                icon: Icons.fork_right_rounded,
                                color: AppColors.inkMuted(isDark),
                                isDark: isDark,
                              ),
                          ],
                        ),
                        const Gap(6),
                        AppText(
                          project.displayTitle ?? project.name,
                          style: AppTextStyles.cardHeading(
                            fontSize: isSheet ? 22.0 : 26.0,
                            color: AppColors.ink(isDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Close details',
                    icon: Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: AppColors.inkMuted(isDark),
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.panel(isDark),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.radius8),
                        side: BorderSide(color: AppColors.hairline(isDark)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(height: 1, color: AppColors.hairline(isDark)),

            // Scrollable Case Study Body
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isSheet ? 20 : 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPreviewImage(context, isDark),
                    const Gap(AppSpacing.space24),

                    AppText(
                      'Overview',
                      style: AppTextStyles.titleSmall.copyWith(
                        fontSize: 14.0,
                        fontWeight: FontWeight.w700,
                      ),
                      color: AppColors.ink(isDark),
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
                      color: AppColors.inkMuted(isDark),
                    ),

                    if (project.highlights.isNotEmpty) ...[
                      const Gap(AppSpacing.space24),
                      AppText(
                        'Key engineering highlights',
                        style: AppTextStyles.titleSmall.copyWith(
                          fontSize: 14.0,
                          fontWeight: FontWeight.w700,
                        ),
                        color: AppColors.ink(isDark),
                      ),
                      const Gap(AppSpacing.space12),
                      ...project.highlights.map(
                        (point) => Padding(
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
                                    color: AppColors.brand(isDark),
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
                                  color: AppColors.inkMuted(isDark),
                                ),
                              ),
                            ],
                          ),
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
                      color: AppColors.ink(isDark),
                    ),
                    const Gap(AppSpacing.space12),
                    Wrap(
                      spacing: AppSpacing.space8,
                      runSpacing: AppSpacing.space8,
                      children: project.resolvedTechStack.map((tech) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.panel(isDark),
                            borderRadius:
                                BorderRadius.circular(AppRadius.radius8),
                            border: Border.all(
                              color: AppColors.hairline(isDark),
                            ),
                          ),
                          child: AppText(
                            tech,
                            style: AppTextStyles.monoMeta(
                              fontSize: 12.0,
                              color: AppColors.ink(isDark),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

            // Footer Actions
            Container(height: 1, color: AppColors.hairline(isDark)),
            SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isSheet ? 20 : 28,
                  vertical: 16,
                ),
                child: _buildActionRow(isDark),
              ),
            ),
          ],
        ),
      ),
    );

    return content;
  }

  Widget _buildPreviewImage(BuildContext context, bool isDark) {
    final bool hasCustomAsset = project.imageAsset != null;
    final bool hasCustomNetwork =
        !hasCustomAsset &&
        project.imageUrl != null &&
        project.imageUrl!.startsWith('http');

    Widget buildDefaultCover() => Image.asset(
      _defaultCoverAsset,
      width: double.infinity,
      fit: BoxFit.cover,
      cacheWidth: 1200,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
    );

    final Widget imageWidget;
    if (hasCustomAsset) {
      imageWidget = Image.asset(
        project.imageAsset!,
        width: double.infinity,
        fit: BoxFit.cover,
        cacheWidth: 1200,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) => buildDefaultCover(),
      );
    } else if (hasCustomNetwork) {
      imageWidget = CachedNetworkImage(
        imageUrl: project.imageUrl!,
        width: double.infinity,
        fit: BoxFit.cover,
        memCacheWidth: 1200,
        placeholder: (context, url) => const Center(child: AppLoader()),
        errorWidget: (context, url, error) => buildDefaultCover(),
      );
    } else {
      imageWidget = buildDefaultCover();
    }

    final previewAsset = hasCustomAsset
        ? project.imageAsset
        : (hasCustomNetwork ? null : _defaultCoverAsset);
    final previewUrl = hasCustomNetwork ? project.imageUrl : null;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => showProfilePhotoViewer(
          context,
          imageAsset: previewAsset,
          imageUrl: previewUrl,
        ),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.panel(isDark),
              borderRadius: BorderRadius.circular(AppRadius.radius12),
              border: Border.all(color: AppColors.hairline(isDark)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.radius12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  imageWidget,
                  Positioned(
                    right: 10,
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.62),
                        borderRadius: BorderRadius.circular(AppRadius.radius8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.zoom_in_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                          const Gap(5),
                          AppText(
                            'Inspect preview',
                            style: AppTextStyles.labelSmall.copyWith(
                              fontSize: 11.5,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionRow(bool isDark) {
    final hasPlayStore = project.playStoreUrl != null;
    final hasGitHub = project.htmlUrl.isNotEmpty;

    if (hasPlayStore && hasGitHub) {
      return LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 420) {
            return Column(
              children: [
                AppButton(
                  text: 'Open on Google Play',
                  height: 46,
                  leading: const FaIcon(
                    FontAwesomeIcons.googlePlay,
                    size: 15,
                  ),
                  onPressed: () => _launchURL(project.playStoreUrl!),
                ),
                const Gap(AppSpacing.space8),
                AppButton(
                  text: 'View Source on GitHub',
                  height: 46,
                  variant: AppButtonVariant.outlined,
                  leading: FaIcon(
                    FontAwesomeIcons.github,
                    size: 16,
                    color: AppColors.ink(isDark),
                  ),
                  onPressed: () => _launchURL(project.htmlUrl),
                ),
              ],
            );
          }

          return Row(
            children: [
              Expanded(
                child: AppButton(
                  text: 'Open on Google Play',
                  height: 46,
                  leading: const FaIcon(
                    FontAwesomeIcons.googlePlay,
                    size: 15,
                  ),
                  onPressed: () => _launchURL(project.playStoreUrl!),
                ),
              ),
              const Gap(AppSpacing.space12),
              Expanded(
                child: AppButton(
                  text: 'View Source on GitHub',
                  height: 46,
                  variant: AppButtonVariant.outlined,
                  leading: FaIcon(
                    FontAwesomeIcons.github,
                    size: 16,
                    color: AppColors.ink(isDark),
                  ),
                  onPressed: () => _launchURL(project.htmlUrl),
                ),
              ),
            ],
          );
        },
      );
    }

    if (hasGitHub) {
      return AppButton(
        text: 'View Source on GitHub',
        height: 46,
        leading: const FaIcon(
          FontAwesomeIcons.github,
          size: 16,
        ),
        onPressed: () => _launchURL(project.htmlUrl),
      );
    }

    return const SizedBox.shrink();
  }
}

class _ModalBadge extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isDark;

  const _ModalBadge({
    required this.label,
    required this.icon,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.16 : 0.1),
        borderRadius: BorderRadius.circular(AppRadius.radius6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const Gap(4),
          AppText(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
