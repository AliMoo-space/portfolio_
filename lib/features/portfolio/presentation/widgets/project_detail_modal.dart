import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';

import '../../../../core/design_system/colors/app_colors.dart';
import '../../../../core/design_system/spacing/app_radius.dart';
import '../../../../core/design_system/spacing/app_spacing.dart';
import '../../../../core/design_system/typography/app_text_styles.dart';
import '../../../../core/design_system/widgets/buttons/app_button.dart';
import '../../../../core/design_system/widgets/feedback/app_loader.dart';
import '../../../../core/design_system/widgets/media/profile_photo_viewer.dart';
import '../../../../core/design_system/widgets/text/app_text.dart';
import '../../../../core/utils/external_url_launcher.dart';
import '../../data/models/project_model.dart';

import 'studio_fade_image.dart';
import 'studio_motion.dart';

const String _defaultCoverAsset = 'assets/default_project_cover.webp';

/// Opens a responsive case-study view for [project]:
/// centered editorial dialog with crisp fade/scale on desktop/tablet,
/// smooth bottom sheet on mobile.
Future<void> showProjectDetailModal(
  BuildContext context,
  ProjectModel project,
) {
  final width = MediaQuery.sizeOf(context).width;
  final isMobile = width < 680;
  final disableAnimations = MediaQuery.of(context).disableAnimations;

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
      builder: (ctx) => _ProjectDetailSheet(project: project, isSheet: true),
    );
  }

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close details',
    barrierColor: Colors.black.withValues(alpha: 0.65),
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
    pageBuilder: (ctx, animation, secondaryAnimation) => Dialog(
      backgroundColor: AppColors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780, maxHeight: 780),
        child: _ProjectDetailSheet(project: project, isSheet: false),
      ),
    ),
  );
}

class _ProjectDetailSheet extends StatefulWidget {
  final ProjectModel project;
  final bool isSheet;

  const _ProjectDetailSheet({
    required this.project,
    required this.isSheet,
  });

  @override
  State<_ProjectDetailSheet> createState() => _ProjectDetailSheetState();
}

class _ProjectDetailSheetState extends State<_ProjectDetailSheet> {
  int _selectedGalleryIndex = 0;

  ProjectModel get project => widget.project;
  bool get isSheet => widget.isSheet;

  Future<void> _launchURL(String url) => openExternalUrl(url);

  bool _isCoverAsset(String assetPath) {
    final fileName = assetPath.split('/').last.toLowerCase();
    return fileName.contains('cover');
  }

  String _galleryLabel(String assetPath, int index) {
    final lower = assetPath.toLowerCase();
    final fileName = lower.split('/').last;
    if (fileName.contains('cover')) return 'Overview';
    if (fileName.contains('ai_assistant')) return 'AI Assistant';
    if (fileName.contains('quran')) return 'Holy Quran';
    if (fileName.contains('journey')) return 'New Muslim Journey';
    if (fileName.contains('attendance_details')) return 'Attendance';
    if (fileName.contains('attendance_history')) return 'History';
    if (fileName.contains('tasks')) return 'Tasks';
    if (fileName.contains('login')) return 'Login';
    if ((lower.contains('discover_islam') || lower.contains('serv5_hub')) &&
        fileName.contains('home')) {
      return 'Home';
    }
    if (fileName.contains('home')) return 'Dashboard';
    if (fileName.contains('analytics')) return 'Analytics';
    if (fileName.contains('projects')) return 'Projects Vault';
    if (fileName.contains('add_transaction')) return 'Add Entry';
    return 'Screen ${index + 1}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Container(
      constraints: isSheet
          ? BoxConstraints(maxHeight: screenHeight * 0.90)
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
                            if (project.appStoreUrl != null)
                              _ModalBadge(
                                label: 'App Store',
                                tooltip: 'Open on App Store',
                                icon: Icons.apple_rounded,
                                color: AppColors.storeBlue(isDark),
                                isDark: isDark,
                                onTap: () => _launchURL(project.appStoreUrl!),
                              ),
                            if (project.playStoreUrl != null)
                              _ModalBadge(
                                label: 'Google Play',
                                tooltip: 'Open on Google Play',
                                icon: Icons.shop_rounded,
                                color: AppColors.playStoreEmerald,
                                isDark: isDark,
                                onTap: () => _launchURL(project.playStoreUrl!),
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
                    _buildPreviewSection(context, isDark),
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

            // Footer Actions (only shown when external links are configured)
            if (project.appStoreUrl != null ||
                project.playStoreUrl != null ||
                project.htmlUrl.isNotEmpty) ...[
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
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewSection(BuildContext context, bool isDark) {
    final gallery = project.galleryAssets;
    final bool hasGallery = gallery.length > 1;
    final String? activeGalleryAsset =
        hasGallery ? gallery[_selectedGalleryIndex.clamp(0, gallery.length - 1)] : null;

    final bool hasCustomAsset = activeGalleryAsset != null || project.imageAsset != null;
    final bool hasCustomNetwork =
        !hasCustomAsset &&
        project.imageUrl != null &&
        project.imageUrl!.startsWith('http');

    final String? effectiveAsset = activeGalleryAsset ??
        project.imageAsset ??
        (hasCustomNetwork ? null : _defaultCoverAsset);
    final String? effectiveUrl = hasCustomNetwork ? project.imageUrl : null;

    // Portrait mobile screenshots in gallery use BoxFit.contain on dark studio stage
    // so zero Arabic text or charts are ever cropped; 16:9 covers fill edge-to-edge.
    final bool isPortraitScreen =
        activeGalleryAsset != null && !_isCoverAsset(activeGalleryAsset);

    Widget buildDefaultCover() => const StudioFadeAssetImage(
      assetPath: _defaultCoverAsset,
      width: double.infinity,
      fit: BoxFit.cover,
      cacheWidth: 1200,
    );

    final Widget imageWidget;
    if (effectiveAsset != null) {
      imageWidget = StudioFadeAssetImage(
        assetPath: effectiveAsset,
        width: double.infinity,
        fit: isPortraitScreen ? BoxFit.contain : BoxFit.cover,
        cacheWidth: isPortraitScreen ? 900 : 1200,
        errorBuilder: (context, error, stackTrace) => buildDefaultCover(),
      );
    } else if (effectiveUrl != null) {
      imageWidget = CachedNetworkImage(
        imageUrl: effectiveUrl,
        width: double.infinity,
        fit: BoxFit.cover,
        memCacheWidth: 1200,
        placeholder: (context, url) => const Center(child: AppLoader()),
        errorWidget: (context, url, error) => buildDefaultCover(),
      );
    } else {
      imageWidget = buildDefaultCover();
    }

    final mediaKey = ValueKey<String>(effectiveAsset ?? effectiveUrl ?? 'default');
    final switchDuration = StudioMotion.duration(context, StudioMotion.normal);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => showProfilePhotoViewer(
              context,
              imageAsset: effectiveAsset,
              imageUrl: effectiveUrl,
            ),
            child: AnimatedSize(
              duration: switchDuration,
              curve: StudioMotion.easeOut,
              alignment: Alignment.topCenter,
              child: AspectRatio(
                aspectRatio: isPortraitScreen ? 4 / 3 : 16 / 9,
                child: AnimatedContainer(
                  duration: switchDuration,
                  curve: StudioMotion.easeOut,
                  decoration: BoxDecoration(
                    color: isPortraitScreen
                        ? AppColors.darkCanvas
                        : AppColors.panel(isDark),
                    borderRadius: BorderRadius.circular(AppRadius.radius12),
                    border: Border.all(color: AppColors.hairline(isDark)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.radius12),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AnimatedSwitcher(
                          duration: switchDuration,
                          switchInCurve: StudioMotion.easeOut,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (child, animation) {
                            if (MediaQuery.of(context).disableAnimations) {
                              return child;
                            }
                            return FadeTransition(
                              opacity: animation,
                              child: ScaleTransition(
                                scale: Tween<double>(begin: 0.985, end: 1.0)
                                    .animate(animation),
                                child: child,
                              ),
                            );
                          },
                          child: SizedBox.expand(
                            key: mediaKey,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: isPortraitScreen ? 10 : 0,
                              ),
                              child: imageWidget,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 10,
                          bottom: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.68),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.radius8),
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
          ),
        ),
        if (hasGallery) ...[
          const Gap(AppSpacing.space12),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: gallery.length,
              separatorBuilder: (_, _) => const Gap(8),
              itemBuilder: (context, index) {
                final selected = index == _selectedGalleryIndex;
                final label = _galleryLabel(gallery[index], index);
                return StudioPressScale(
                  pressedScale: 0.95,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedGalleryIndex = index),
                      child: AnimatedContainer(
                        duration: StudioMotion.duration(
                          context,
                          StudioMotion.fast,
                        ),
                        curve: StudioMotion.easeOut,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.brandTint(isDark)
                              : AppColors.panel(isDark),
                          borderRadius: BorderRadius.circular(AppRadius.radius8),
                          border: Border.all(
                            color: selected
                                ? AppColors.brand(isDark)
                                : AppColors.hairline(isDark),
                          ),
                        ),
                        child: Center(
                          child: AppText(
                            label,
                            style: AppTextStyles.labelSmall.copyWith(
                              fontSize: 12.0,
                              fontWeight:
                                  selected ? FontWeight.w600 : FontWeight.w500,
                              color: selected
                                  ? AppColors.brand(isDark)
                                  : AppColors.inkMuted(isDark),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildActionRow(bool isDark) {
    final actions = <_ModalActionSpec>[
      if (project.appStoreUrl != null)
        _ModalActionSpec(
          label: 'Open on App Store',
          icon: FontAwesomeIcons.appStoreIos,
          iconSize: 16,
          url: project.appStoreUrl!,
        ),
      if (project.playStoreUrl != null)
        _ModalActionSpec(
          label: 'Open on Google Play',
          icon: FontAwesomeIcons.googlePlay,
          iconSize: 15,
          url: project.playStoreUrl!,
        ),
      if (project.htmlUrl.isNotEmpty)
        _ModalActionSpec(
          label: 'View Source on GitHub',
          icon: FontAwesomeIcons.github,
          iconSize: 16,
          url: project.htmlUrl,
        ),
    ];

    if (actions.isEmpty) return const SizedBox.shrink();

    Widget buildButton(_ModalActionSpec spec, {required bool isPrimary}) {
      return AppButton(
        text: spec.label,
        height: 46,
        variant:
            isPrimary ? AppButtonVariant.primary : AppButtonVariant.outlined,
        leading: FaIcon(
          spec.icon,
          size: spec.iconSize,
          color: isPrimary ? null : AppColors.ink(isDark),
        ),
        onPressed: () => _launchURL(spec.url),
      );
    }

    if (actions.length == 1) {
      return buildButton(actions.first, isPrimary: true);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackVertically = actions.length >= 3
            ? constraints.maxWidth < 580
            : constraints.maxWidth < 420;

        if (stackVertically) {
          return Column(
            children: [
              for (int i = 0; i < actions.length; i++) ...[
                if (i > 0) const Gap(AppSpacing.space8),
                buildButton(actions[i], isPrimary: i == 0),
              ],
            ],
          );
        }

        return Row(
          children: [
            for (int i = 0; i < actions.length; i++) ...[
              if (i > 0) const Gap(AppSpacing.space12),
              Expanded(child: buildButton(actions[i], isPrimary: i == 0)),
            ],
          ],
        );
      },
    );
  }
}

class _ModalActionSpec {
  final String label;
  final dynamic icon;
  final double iconSize;
  final String url;

  const _ModalActionSpec({
    required this.label,
    required this.icon,
    required this.iconSize,
    required this.url,
  });
}

class _ModalBadge extends StatefulWidget {
  final String label;
  final String? tooltip;
  final IconData icon;
  final Color color;
  final bool isDark;
  final VoidCallback? onTap;

  const _ModalBadge({
    required this.label,
    required this.icon,
    required this.color,
    required this.isDark,
    this.tooltip,
    this.onTap,
  });

  @override
  State<_ModalBadge> createState() => _ModalBadgeState();
}

class _ModalBadgeState extends State<_ModalBadge> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isInteractive = widget.onTap != null;
    final badge = AnimatedContainer(
      duration: StudioMotion.duration(context, const Duration(milliseconds: 140)),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: widget.color.withValues(
          alpha: _isHovered && isInteractive
              ? (widget.isDark ? 0.28 : 0.18)
              : (widget.isDark ? 0.16 : 0.10),
        ),
        borderRadius: BorderRadius.circular(AppRadius.radius6),
        border: Border.all(
          color: widget.color.withValues(
            alpha: _isHovered && isInteractive ? 0.60 : 0.30,
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(widget.icon, size: 12, color: widget.color),
          const Gap(4),
          AppText(
            widget.label,
            style: AppTextStyles.labelSmall.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: widget.color,
            ),
          ),
          if (isInteractive) ...[
            const Gap(3),
            Icon(
              Icons.north_east_rounded,
              size: 10.5,
              color: widget.color.withValues(alpha: 0.85),
            ),
          ],
        ],
      ),
    );

    if (!isInteractive) return badge;

    final interactive = StudioPressScale(
      pressedScale: 0.94,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: badge,
        ),
      ),
    );

    if (widget.tooltip != null) {
      return Tooltip(message: widget.tooltip!, child: interactive);
    }
    return interactive;
  }
}
