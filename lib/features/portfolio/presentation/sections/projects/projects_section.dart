import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/motion/motion_tokens.dart';
import 'package:portfolio/core/design_system/motion/viewport_reveal.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/widgets/buttons/app_button.dart';
import 'package:portfolio/core/design_system/widgets/empty_view/empty_view.dart';
import 'package:portfolio/core/design_system/widgets/feedback/app_error_state.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_layout.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_responsive_grid.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/core/utils/external_url_launcher.dart';
import 'package:portfolio/features/portfolio/data/catalog/portfolio_catalog.dart';
import 'package:portfolio/features/portfolio/data/models/project_model.dart';
import 'package:portfolio/features/portfolio/presentation/cubit/projects_cubit.dart';
import 'package:portfolio/features/portfolio/presentation/cubit/projects_state.dart';
import 'package:portfolio/features/portfolio/presentation/sections/projects/project_card.dart';
import 'package:portfolio/features/portfolio/presentation/sections/projects/project_card_skeleton.dart';

export 'project_card.dart' show ProjectCard;

class ProjectsSection extends StatelessWidget {
  const ProjectsSection({super.key});

  int _columnsForWidth(double width) =>
      width >= 1040 ? 3 : (width >= 600 ? 2 : 1);

  double _gapForWidth(double width) =>
      width >= 1040 ? AppSpacing.space24 : AppSpacing.space20;

  @override
  Widget build(BuildContext context) {
    final width = context.viewportWidth;
    final isMobile = StudioLayout.isMobile(width);
    final studio = context.studio;
    final verticalPad = StudioLayout.sectionVerticalPadding(width);

    return Container(
      width: double.infinity,
      color: studio.canvas,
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
                    ProjectsInitial() => const SizedBox.shrink(
                        key: ValueKey('projects-idle'),
                      ),
                    ProjectsLoading() => KeyedSubtree(
                        key: const ValueKey('projects-loading'),
                        child: _buildLoadingSkeletons(),
                      ),
                    ProjectsError(:final message) => KeyedSubtree(
                        key: const ValueKey('projects-error'),
                        child: AppErrorState(
                          title: 'Could not load repositories',
                          message: message,
                          buttonText: 'Try Again',
                          onRetry: () =>
                              context.read<ProjectsCubit>().fetchProjects(),
                        ),
                      ),
                    ProjectsLoaded(:final projects) => KeyedSubtree(
                        key: const ValueKey('projects-loaded'),
                        child: _buildProjectsGrid(projects),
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
                      color: studio.ink,
                    ),
                    onPressed: () =>
                        openExternalUrl(PortfolioCatalog.profile.githubReposUrl),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoadingSkeletons() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = _columnsForWidth(constraints.maxWidth);
        final count = cols == 1 ? 2 : cols;
        return StudioResponsiveGrid(
          itemCount: count,
          columnsForWidth: _columnsForWidth,
          spacingForWidth: _gapForWidth,
          runSpacingForWidth: _gapForWidth,
          itemBuilder: (_, _, _, _) => const ProjectCardSkeleton(),
        );
      },
    );
  }

  Widget _buildProjectsGrid(List<ProjectModel> projects) {
    if (projects.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.space48),
        child: EmptyView(
          title: 'No projects found',
          message: 'Check back soon for new repositories.',
        ),
      );
    }

    return StudioResponsiveGrid(
      itemCount: projects.length,
      columnsForWidth: _columnsForWidth,
      spacingForWidth: _gapForWidth,
      runSpacingForWidth: _gapForWidth,
      itemBuilder: (context, index, column, columns) {
        final project = projects[index];
        final delayMs = columns == 1 ? (index.clamp(0, 2)) * 45 : column * 55;
        return StudioScrollReveal(
          offsetY: columns == 1 ? 16 : 18,
          delay: Duration(milliseconds: delayMs),
          child: RepaintBoundary(
            child: ProjectCard(
              key: ValueKey(project.name),
              project: project,
            ),
          ),
        );
      },
    );
  }
}
