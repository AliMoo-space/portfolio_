import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';

import '../../../../core/design_system/colors/app_colors.dart';
import '../../../../core/design_system/spacing/app_radius.dart';
import '../../../../core/design_system/spacing/app_spacing.dart';
import '../../../../core/design_system/typography/app_text_styles.dart';
import '../../../../core/design_system/widgets/buttons/app_button.dart';
import '../../../../core/design_system/widgets/empty_view/empty_view.dart';
import '../../../../core/design_system/widgets/feedback/app_error_state.dart';
import '../../../../core/design_system/widgets/feedback/app_loader.dart';
import '../../../../core/design_system/widgets/layout/app_card.dart';
import '../../../../core/design_system/widgets/text/app_text.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/utils/external_url_launcher.dart';
import '../../data/models/project_model.dart';
import '../cubit/projects_cubit.dart';
import '../cubit/projects_state.dart';
import '../widgets/project_detail_modal.dart';
import '../widgets/studio_fade_image.dart';
import '../widgets/studio_layout.dart';
import '../widgets/studio_motion.dart';

const String defaultProjectCoverAsset = 'assets/default_project_cover.webp';

class ProjectsSection extends StatefulWidget {
  const ProjectsSection({super.key});

  @override
  State<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection> {
  late final ProjectsCubit _projectsCubit;

  @override
  void initState() {
    super.initState();
    _projectsCubit = sl<ProjectsCubit>()..fetchProjects();
  }

  @override
  void dispose() {
    _projectsCubit.close();
    super.dispose();
  }

  Future<void> _openAllProjects() =>
      openExternalUrl('https://github.com/AliMoo-space?tab=repositories');

  int _projectPriority(ProjectModel project) {
    final key = project.name.toLowerCase().trim();
    switch (key) {
      case 'amizan':
      case 'personal_expense_tracker':
        return 0;
      case 'islamic_app':
      case 'discover_islam':
        return 1;
      case 'serv5-hub':
      case 'serv5_hub':
        return 2;
      case 'workwise':
        return 3;
      case 'rental_hub':
        return 4;
    }

    final hasBothStores =
        project.playStoreUrl != null && project.appStoreUrl != null;
    final hasAnyStore =
        project.playStoreUrl != null || project.appStoreUrl != null;
    if (hasBothStores && project.imageAsset != null) return 10;
    if (hasAnyStore && project.imageAsset != null) return 11;
    if (hasAnyStore) return 12;
    if (project.imageAsset != null) return 13;
    if (project.highlights.isNotEmpty) return 14;
    return 15;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = StudioLayout.isMobile(width);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final verticalPad = StudioLayout.sectionVerticalPadding(width);

    return BlocProvider.value(
      value: _projectsCubit,
      child: Container(
        width: double.infinity,
        color: AppColors.canvas(isDark),
        padding: EdgeInsets.symmetric(vertical: verticalPad),
        child: StudioContainer(
          child: BlocBuilder<ProjectsCubit, ProjectsState>(
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const StudioSectionHeader(
                    title: 'Selected Work',
                    subtitle:
                        'Shipped mobile applications and open-source Flutter repositories. Select any project to inspect architecture and details.',
                  ),
                  Gap(isMobile ? AppSpacing.space24 : AppSpacing.space40),
                  AnimatedSwitcher(
                    duration: StudioMotion.duration(context, StudioMotion.normal),
                    switchInCurve: StudioMotion.easeOut,
                    switchOutCurve: Curves.easeInCubic,
                    child: switch (state) {
                      ProjectsLoading() => KeyedSubtree(
                          key: const ValueKey('projects-loading'),
                          child: _buildLoadingState(isDark, isMobile),
                        ),
                      ProjectsError(:final message) => KeyedSubtree(
                          key: const ValueKey('projects-error'),
                          child: AppErrorState(
                            message: message,
                            buttonText: 'Try Again',
                            onRetry: () =>
                                context.read<ProjectsCubit>().fetchProjects(),
                          ),
                        ),
                      ProjectsLoaded(:final projects) => KeyedSubtree(
                          key: const ValueKey('projects-loaded'),
                          child: _buildProjectsGrid(
                            context,
                            projects,
                            isMobile,
                            isDark,
                          ),
                        ),
                      _ => const SizedBox.shrink(
                          key: ValueKey('projects-idle'),
                        ),
                    },
                  ),
                  Gap(isMobile ? AppSpacing.space32 : AppSpacing.space40),
                  Align(
                    alignment: isMobile ? Alignment.center : Alignment.centerLeft,
                    child: AppButton(
                      text: 'Explore all repositories on GitHub',
                      variant: AppButtonVariant.outlined,
                      width: isMobile ? double.infinity : 310,
                      height: 46,
                      leading: FaIcon(
                        FontAwesomeIcons.github,
                        size: 16,
                        color: AppColors.ink(isDark),
                      ),
                      onPressed: _openAllProjects,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState(bool isDark, bool isMobile) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final int columns = width >= 1040 ? 3 : (width >= 600 ? 2 : 1);
        final double gap = width >= 1040 ? AppSpacing.space24 : AppSpacing.space20;
        final int count = columns == 1 ? 2 : columns;

        if (columns == 1) {
          return Column(
            children: List.generate(
              count,
              (index) => Padding(
                padding: EdgeInsets.only(bottom: index == count - 1 ? 0 : gap),
                child: _ProjectCardSkeleton(isDark: isDark),
              ),
            ),
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int col = 0; col < columns; col++) ...[
              if (col > 0) Gap(gap),
              Expanded(child: _ProjectCardSkeleton(isDark: isDark)),
            ],
          ],
        );
      },
    );
  }

  /// Lightweight, zero-shrinkWrap responsive row grid:
  /// 1 col on mobile (< 640), 2 cols on tablet (640–1079), 3 cols on desktop (>= 1080).
  Widget _buildProjectsGrid(
    BuildContext context,
    List<ProjectModel> rawProjects,
    bool isMobile,
    bool isDark,
  ) {
    if (rawProjects.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.space48),
        child: EmptyView(
          title: 'No projects found',
          message: 'Check back soon for new repositories.',
        ),
      );
    }

    final sorted = List<ProjectModel>.from(rawProjects)
      ..sort((a, b) => _projectPriority(a).compareTo(_projectPriority(b)));

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final int columns =
            width >= 1040 ? 3 : (width >= 600 ? 2 : 1);
        final double gap = width >= 1040 ? AppSpacing.space24 : AppSpacing.space20;

        if (columns == 1) {
          return Column(
            children: sorted.asMap().entries.map((entry) {
              final isLast = entry.key == sorted.length - 1;
              return Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.space20),
                child: StudioScrollReveal(
                  offsetY: 16,
                  delay: Duration(milliseconds: (entry.key.clamp(0, 2)) * 45),
                  child: RepaintBoundary(
                    child: ProjectCard(
                      key: ValueKey(entry.value.name),
                      project: entry.value,
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        }

        final List<Widget> rows = [];
        for (int i = 0; i < sorted.length; i += columns) {
          final isLastRow = i + columns >= sorted.length;
          rows.add(
            Padding(
              padding: EdgeInsets.only(bottom: isLastRow ? 0 : gap),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int col = 0; col < columns; col++) ...[
                    if (col > 0) Gap(gap),
                    Expanded(
                      child: (i + col) < sorted.length
                          ? StudioScrollReveal(
                              offsetY: 18,
                              delay: Duration(milliseconds: col * 55),
                              child: RepaintBoundary(
                                child: ProjectCard(
                                  key: ValueKey(sorted[i + col].name),
                                  project: sorted[i + col],
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          );
        }

        return Column(children: rows);
      },
    );
  }
}

IconData _iconForProject(String name) {
  final lower = name.toLowerCase();
  if (lower.contains('trendora') ||
      lower.contains('store') ||
      lower.contains('shop') ||
      lower.contains('cosmetics')) {
    return Icons.shopping_bag_outlined;
  }
  if (lower.contains('rental') || lower.contains('home')) {
    return Icons.home_work_outlined;
  }
  if (lower.contains('tranqulity') || lower.contains('meditat')) {
    return Icons.spa_outlined;
  }
  if (lower.contains('fit') || lower.contains('scale')) {
    return Icons.fitness_center_outlined;
  }
  if (lower.contains('amizan') ||
      lower.contains('expense') ||
      lower.contains('finance')) {
    return Icons.account_balance_wallet_outlined;
  }
  if (lower.contains('serv5') || lower.contains('workwise')) {
    return Icons.badge_outlined;
  }
  if (lower.contains('islam') || lower.contains('discover')) {
    return Icons.mosque_outlined;
  }
  if (lower.contains('design') || lower.contains('ui')) {
    return Icons.design_services_outlined;
  }
  if (lower.contains('news')) {
    return Icons.newspaper_outlined;
  }
  return Icons.devices_rounded;
}

/// Unified, pixel-aligned project showcase card.
/// Displays custom screenshots when available and gracefully falls back to
/// the studio default cover (`assets/default_project_cover.webp`) with a
/// distinct category icon pill so every project card feels cohesive.
class ProjectCard extends StatefulWidget {
  final ProjectModel project;

  const ProjectCard({
    super.key,
    required this.project,
  });

  @override
  State<ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<ProjectCard> {
  bool _isHovered = false;

  Future<void> _launchURL(String url) => openExternalUrl(url);

  List<Widget> _buildActionButtons(bool isDark) {
    final buttons = <Widget>[
      if (widget.project.appStoreUrl != null)
        _ProjectActionButton(
          icon: FontAwesomeIcons.appStoreIos,
          tooltip: 'View on App Store',
          isDark: isDark,
          hoverAccentColor: AppColors.storeBlue(isDark),
          onTap: () => _launchURL(widget.project.appStoreUrl!),
        ),
      if (widget.project.playStoreUrl != null)
        _ProjectActionButton(
          icon: FontAwesomeIcons.googlePlay,
          tooltip: 'View on Google Play',
          isDark: isDark,
          hoverAccentColor: AppColors.playStoreEmerald,
          onTap: () => _launchURL(widget.project.playStoreUrl!),
        ),
      if (widget.project.htmlUrl.isNotEmpty)
        _ProjectActionButton(
          icon: FontAwesomeIcons.github,
          tooltip: 'View on GitHub',
          isDark: isDark,
          onTap: () => _launchURL(widget.project.htmlUrl),
        ),
    ];

    if (buttons.isEmpty) return const [];

    return [
      for (int i = 0; i < buttons.length; i++) ...[
        if (i > 0) const Gap(6),
        buttons[i],
      ],
    ];
  }

  Widget _buildDefaultCoverImage(int cacheWidth) {
    return StudioFadeAssetImage(
      assetPath: defaultProjectCoverAsset,
      width: double.infinity,
      fit: BoxFit.cover,
      cacheWidth: cacheWidth,
    );
  }

  Widget _buildCoverMedia(
    bool isDark,
    bool disableAnimations,
    int cacheWidth,
  ) {
    final bool hasCustomAsset = widget.project.imageAsset != null;
    final bool hasCustomNetwork =
        !hasCustomAsset &&
        widget.project.imageUrl != null &&
        widget.project.imageUrl!.startsWith('http');
    final bool usingDefaultCover = !hasCustomAsset && !hasCustomNetwork;

    final Widget visual;
    if (hasCustomAsset) {
      visual = StudioFadeAssetImage(
        assetPath: widget.project.imageAsset!,
        width: double.infinity,
        fit: BoxFit.cover,
        cacheWidth: cacheWidth,
        errorBuilder: (context, error, stackTrace) =>
            _buildDefaultCoverImage(cacheWidth),
      );
    } else if (hasCustomNetwork) {
      visual = CachedNetworkImage(
        imageUrl: widget.project.imageUrl!,
        width: double.infinity,
        fit: BoxFit.cover,
        memCacheWidth: cacheWidth,
        placeholder: (context, url) => Container(
          color: AppColors.panel(isDark),
          child: const Center(child: AppLoader.small()),
        ),
        errorWidget: (context, url, error) =>
            _buildDefaultCoverImage(cacheWidth),
      );
    } else {
      visual = _buildDefaultCoverImage(cacheWidth);
    }

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: AppColors.panel(isDark),
            child: AnimatedScale(
              scale: (_isHovered && !disableAnimations) ? 1.035 : 1.0,
              duration: StudioMotion.duration(
                context,
                const Duration(milliseconds: 300),
              ),
              curve: StudioMotion.easeOut,
              child: visual,
            ),
          ),

          // Subtle tonal vignette at the bottom edge for clean card separation
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.55, 1.0],
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: usingDefaultCover ? 0.35 : 0.16),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Bottom hairline divider
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(height: 1, color: AppColors.hairline(isDark)),
          ),

          // Top-left clickable store badges (App Store / Google Play) or Category pill
          if (widget.project.appStoreUrl != null ||
              widget.project.playStoreUrl != null)
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (widget.project.appStoreUrl != null)
                    _FloatingPillBadge(
                      icon: Icons.apple_rounded,
                      label: 'App Store',
                      tooltip: 'Open on App Store',
                      backgroundColor: AppColors.appStoreBlue,
                      foregroundColor: Colors.white,
                      onTap: () => _launchURL(widget.project.appStoreUrl!),
                    ),
                  if (widget.project.playStoreUrl != null)
                    _FloatingPillBadge(
                      icon: Icons.shop_rounded,
                      label: 'Google Play',
                      tooltip: 'Open on Google Play',
                      backgroundColor: AppColors.playStoreEmerald,
                      foregroundColor: Colors.white,
                      onTap: () => _launchURL(widget.project.playStoreUrl!),
                    ),
                ],
              ),
            )
          else
            Positioned(
              top: 12,
              left: 12,
              child: _FloatingPillBadge(
                icon: _iconForProject(widget.project.name),
                label: widget.project.resolvedCategory,
                backgroundColor: AppColors.darkCanvas.withValues(alpha: 0.80),
                foregroundColor: AppColors.darkTextPrimary,
                iconColor: AppColors.studioTealBright,
                borderColor: Colors.white.withValues(alpha: 0.14),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewportWidth = MediaQuery.sizeOf(context).width;
    final isMobile = StudioLayout.isMobile(viewportWidth);
    final coverCacheWidth = StudioLayout.coverCacheWidth(viewportWidth);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnimations = MediaQuery.of(context).disableAnimations;

    final stackTags = widget.project.resolvedTechStack
        .where(
          (tag) =>
              tag.toLowerCase() != widget.project.language?.toLowerCase(),
        )
        .take(3)
        .toList();

    return StudioPressScale(
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => showProjectDetailModal(context, widget.project),
          child: AnimatedContainer(
            duration: StudioMotion.duration(context, const Duration(milliseconds: 200)),
            curve: StudioMotion.easeOut,
            transform: Matrix4.translationValues(
              0,
              (_isHovered && !disableAnimations) ? -4.0 : 0.0,
              0,
            ),
            decoration: BoxDecoration(
              color: AppColors.card(isDark),
              borderRadius: BorderRadius.circular(AppRadius.radius16),
              border: Border.all(
                color: _isHovered
                    ? AppColors.brand(isDark)
                    : AppColors.hairline(isDark),
                width: 1,
              ),
              boxShadow: _isHovered
                  ? [
                      BoxShadow(
                        color: AppColors.brand(isDark).withValues(
                          alpha: isDark ? 0.14 : 0.09,
                        ),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ]
                  : (isDark
                      ? const []
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.radius16),
              child: StudioCursorSheen(
                sheenColor: isDark ? Colors.white : AppColors.brand(isDark),
                maxAlpha: isDark ? 0.055 : 0.045,
                radius: 220,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCoverMedia(isDark, disableAnimations, coverCacheWidth),
                    Padding(
                      padding: EdgeInsets.all(isMobile ? 16.0 : 16.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title + Action Icons
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: AppText(
                                  widget.project.displayTitle ??
                                      widget.project.name,
                                  style: AppTextStyles.cardHeading(
                                    fontSize: isMobile ? 17.5 : 18.0,
                                    color: _isHovered
                                        ? AppColors.brand(isDark)
                                        : AppColors.ink(isDark),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const Gap(AppSpacing.space8),
                              ..._buildActionButtons(isDark),
                            ],
                          ),

                          const Gap(AppSpacing.space8),

                          // Consistent 2-line description slot for aligned sibling cards
                          SizedBox(
                            height: 40,
                            child: AppText(
                              widget.project.description.isNotEmpty
                                  ? widget.project.description
                                  : 'A dedicated Flutter project focusing on clean architecture and reliable UX.',
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontSize: 13.5,
                                height: 1.45,
                              ),
                              color: AppColors.inkMuted(isDark),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),

                          const Gap(10),

                          // Single-row compact tech stack chips (no Scrollable/ListView overhead)
                          SizedBox(
                            height: 24,
                            child: ClipRect(
                              child: Row(
                                children: [
                                  for (int i = 0; i < stackTags.length; i++) ...[
                                    if (i > 0) const Gap(6),
                                    Flexible(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                        ),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: AppColors.panel(isDark),
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.radius6,
                                          ),
                                          border: Border.all(
                                            color: AppColors.hairline(isDark),
                                          ),
                                        ),
                                        child: AppText(
                                          stackTags[i],
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.monoMeta(
                                            fontSize: 11.0,
                                            color: AppColors.inkMuted(isDark),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),

                          const Gap(10),
                          Container(height: 1, color: AppColors.hairline(isDark)),
                          const Gap(10),

                          // Footer: Language + Case Study Trigger
                          Row(
                            children: [
                              if (widget.project.language != null) ...[
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: AppColors.brand(isDark),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const Gap(6),
                                AppText(
                                  widget.project.language!,
                                  style: AppTextStyles.monoMeta(
                                    fontSize: 12.0,
                                    color: AppColors.inkMuted(isDark),
                                  ),
                                ),
                              ],
                              const Spacer(),
                              AppText(
                                'View details',
                                style: AppTextStyles.labelSmall.copyWith(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                                color: _isHovered
                                    ? AppColors.brand(isDark)
                                    : AppColors.inkSubtle(isDark),
                              ),
                              const Gap(4),
                              StudioIconNudge(
                                active: _isHovered,
                                offset: const Offset(2.5, -2.5),
                                child: Icon(
                                  Icons.north_east_rounded,
                                  size: 13.5,
                                  color: _isHovered
                                      ? AppColors.brand(isDark)
                                      : AppColors.inkSubtle(isDark),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FloatingPillBadge extends StatefulWidget {
  final IconData icon;
  final String label;
  final String? tooltip;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? iconColor;
  final Color? borderColor;
  final VoidCallback? onTap;

  const _FloatingPillBadge({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.tooltip,
    this.iconColor,
    this.borderColor,
    this.onTap,
  });

  @override
  State<_FloatingPillBadge> createState() => _FloatingPillBadgeState();
}

class _FloatingPillBadgeState extends State<_FloatingPillBadge> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isInteractive = widget.onTap != null;
    final badge = AnimatedContainer(
      duration: StudioMotion.duration(context, const Duration(milliseconds: 140)),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: _isHovered && isInteractive
            ? widget.backgroundColor.withValues(alpha: 0.90)
            : widget.backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.radius8),
        border: widget.borderColor != null
            ? Border.all(color: widget.borderColor!)
            : (isInteractive
                ? Border.all(
                    color: Colors.white.withValues(
                      alpha: _isHovered ? 0.55 : 0.22,
                    ),
                  )
                : null),
        boxShadow: isInteractive
            ? [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: _isHovered ? 0.34 : 0.22,
                  ),
                  blurRadius: _isHovered ? 10 : 6,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            widget.icon,
            size: 12.5,
            color: widget.iconColor ?? widget.foregroundColor,
          ),
          const Gap(5),
          AppText(
            widget.label,
            style: AppTextStyles.labelSmall.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: widget.foregroundColor,
            ),
          ),
          if (isInteractive) ...[
            const Gap(3),
            Icon(
              Icons.north_east_rounded,
              size: 11,
              color: widget.foregroundColor.withValues(alpha: 0.85),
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

class _ProjectActionButton extends StatefulWidget {
  final dynamic icon;
  final String tooltip;
  final bool isDark;
  final Color? hoverAccentColor;
  final VoidCallback onTap;

  const _ProjectActionButton({
    required this.icon,
    required this.tooltip,
    required this.isDark,
    required this.onTap,
    this.hoverAccentColor,
  });

  @override
  State<_ProjectActionButton> createState() => _ProjectActionButtonState();
}

class _ProjectActionButtonState extends State<_ProjectActionButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final accent = widget.hoverAccentColor ?? AppColors.brand(widget.isDark);
    return Tooltip(
      message: widget.tooltip,
      child: StudioPressScale(
        pressedScale: 0.92,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: StudioMotion.duration(
                context,
                const Duration(milliseconds: 150),
              ),
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: _isHovered
                    ? accent.withValues(alpha: widget.isDark ? 0.18 : 0.12)
                    : AppColors.panel(widget.isDark),
                borderRadius: BorderRadius.circular(AppRadius.radius8),
                border: Border.all(
                  color: _isHovered
                      ? accent.withValues(alpha: 0.55)
                      : AppColors.hairline(widget.isDark),
                ),
              ),
              child: Center(
                child: FaIcon(
                  widget.icon,
                  size: 14.0,
                  color: _isHovered
                      ? accent
                      : AppColors.inkMuted(widget.isDark),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Geometry-matched skeleton card shown while GitHub projects load.
class _ProjectCardSkeleton extends StatelessWidget {
  final bool isDark;

  const _ProjectCardSkeleton({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final radius6 = BorderRadius.circular(AppRadius.radius6);
    final radius8 = BorderRadius.circular(AppRadius.radius8);

    return AppCard(
      backgroundColor: AppColors.card(isDark),
      borderRadius: AppRadius.radius16,
      border: Border.all(color: AppColors.hairline(isDark)),
      boxShadow: const [],
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.radius16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: StudioShimmerBox(isDark: isDark),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: StudioShimmerBox(
                          isDark: isDark,
                          height: 20,
                          borderRadius: radius6,
                        ),
                      ),
                      const Gap(AppSpacing.space16),
                      StudioShimmerBox(
                        isDark: isDark,
                        width: 34,
                        height: 34,
                        borderRadius: radius8,
                      ),
                    ],
                  ),
                  const Gap(12),
                  StudioShimmerBox(
                    isDark: isDark,
                    width: double.infinity,
                    height: 14,
                    borderRadius: radius6,
                  ),
                  const Gap(8),
                  StudioShimmerBox(
                    isDark: isDark,
                    width: 210,
                    height: 14,
                    borderRadius: radius6,
                  ),
                  const Gap(14),
                  Row(
                    children: [
                      StudioShimmerBox(
                        isDark: isDark,
                        width: 68,
                        height: 24,
                        borderRadius: radius6,
                      ),
                      const Gap(6),
                      StudioShimmerBox(
                        isDark: isDark,
                        width: 82,
                        height: 24,
                        borderRadius: radius6,
                      ),
                    ],
                  ),
                  const Gap(12),
                  Container(height: 1, color: AppColors.hairline(isDark)),
                  const Gap(12),
                  Row(
                    children: [
                      StudioShimmerBox(
                        isDark: isDark,
                        width: 56,
                        height: 14,
                        borderRadius: radius6,
                      ),
                      const Spacer(),
                      StudioShimmerBox(
                        isDark: isDark,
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
      ),
    );
  }
}
