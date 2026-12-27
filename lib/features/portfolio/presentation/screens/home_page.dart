import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:portfolio/core/design_system/motion/motion_tokens.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_layout.dart';
import 'package:portfolio/core/di/service_locator.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/features/portfolio/presentation/cubit/projects_cubit.dart';
import 'package:portfolio/features/portfolio/presentation/screens/portfolio_scroll_coordinator.dart';
import 'package:portfolio/features/portfolio/presentation/sections/about/about_section.dart';
import 'package:portfolio/features/portfolio/presentation/sections/contact/contact_section.dart';
import 'package:portfolio/features/portfolio/presentation/sections/hero/hero_section.dart';
import 'package:portfolio/features/portfolio/presentation/sections/projects/projects_section.dart';
import 'package:portfolio/features/portfolio/presentation/sections/skills/skills_section.dart';
import 'package:portfolio/features/portfolio/presentation/widgets/intro/studio_intro_loader.dart';
import 'package:portfolio/features/portfolio/presentation/widgets/navbar/navbar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final PortfolioScrollCoordinator _scrollCoordinator;

  bool _introReleased = StudioMotion.isInTest;
  bool _introComplete = StudioMotion.isInTest;

  @override
  void initState() {
    super.initState();
    _scrollCoordinator = PortfolioScrollCoordinator(
      onNavStateChanged: () {
        if (mounted) setState(() {});
      },
    );
  }

  @override
  void dispose() {
    _scrollCoordinator.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaPadding = MediaQuery.paddingOf(context);
    final navHeight = StudioLayout.navHeight(context.viewportWidth);

    return BlocProvider<ProjectsCubit>(
      create: (_) => sl<ProjectsCubit>()..fetchProjects(),
      child: StudioScrollScope(
        scrollOffset: _scrollCoordinator.heroScrollOffset,
        scrollProgress: _scrollCoordinator.scrollProgress,
        child: Scaffold(
          backgroundColor: context.studio.canvas,
          body: Stack(
            children: [
              Scrollbar(
                controller: _scrollCoordinator.scrollController,
                interactive: true,
                child: SingleChildScrollView(
                  controller: _scrollCoordinator.scrollController,
                  child: Column(
                    children: [
                      RepaintBoundary(
                        child: HeroSection(
                          key: _scrollCoordinator.keyFor(PortfolioSection.hero),
                          topOffset: mediaPadding.top + navHeight,
                          introReleased: _introReleased,
                          onCheckOutTap: () => _scrollCoordinator
                              .scrollTo(PortfolioSection.projects),
                        ),
                      ),
                      const StudioSectionDivider(),
                      RepaintBoundary(
                        child: ProjectsSection(
                          key: _scrollCoordinator
                              .keyFor(PortfolioSection.projects),
                        ),
                      ),
                      const StudioSectionDivider(),
                      RepaintBoundary(
                        child: AboutSection(
                          key: _scrollCoordinator.keyFor(PortfolioSection.about),
                        ),
                      ),
                      const StudioSectionDivider(),
                      RepaintBoundary(
                        child: SkillsSection(
                          key: _scrollCoordinator
                              .keyFor(PortfolioSection.skills),
                        ),
                      ),
                      const StudioSectionDivider(),
                      RepaintBoundary(
                        child: ContactSection(
                          key: _scrollCoordinator
                              .keyFor(PortfolioSection.contact),
                          onBackToTop: () => _scrollCoordinator
                              .scrollTo(PortfolioSection.hero),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: RepaintBoundary(
                  child: NavBar(
                    activeSection: _scrollCoordinator.activeSection,
                    isScrolled: _scrollCoordinator.isScrolled,
                    scrollProgress: _scrollCoordinator.scrollProgress,
                    onSectionTap: _scrollCoordinator.scrollTo,
                  ),
                ),
              ),
              if (!_introComplete)
                Positioned.fill(
                  child: RepaintBoundary(
                    child: StudioIntroOverlay(
                      onExitStart: () {
                        if (mounted && !_introReleased) {
                          setState(() => _introReleased = true);
                        }
                      },
                      onFinished: () {
                        if (mounted) {
                          setState(() {
                            _introReleased = true;
                            _introComplete = true;
                          });
                        }
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
