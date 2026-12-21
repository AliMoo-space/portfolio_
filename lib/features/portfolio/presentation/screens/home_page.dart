import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/app_colors.dart';
import '../sections/about_section.dart';
import '../sections/contact_section.dart';
import '../sections/hero_section.dart';
import '../sections/projects_section.dart';
import '../sections/skills_section.dart';
import '../widgets/navbar.dart';
import '../widgets/studio_intro_loader.dart';
import '../widgets/studio_layout.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _heroKey = GlobalKey();
  final GlobalKey _projectsKey = GlobalKey();
  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _skillsKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();

  PortfolioSection _activeSection = PortfolioSection.hero;
  bool _isScrolled = false;
  bool _introComplete = false;
  Timer? _scrollThrottleTimer;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;

    final scrolled = _scrollController.offset > 12;
    if (scrolled != _isScrolled) {
      setState(() => _isScrolled = scrolled);
    }

    // Coalesce active-section geometry checks so scrolling stays 60/120fps on Web.
    if (_scrollThrottleTimer?.isActive ?? false) return;
    _scrollThrottleTimer = Timer(const Duration(milliseconds: 90), () {
      if (!mounted || !_scrollController.hasClients) return;
      final nextSection = _detectActiveSection();
      if (nextSection != _activeSection) {
        setState(() => _activeSection = nextSection);
      }
    });
  }

  PortfolioSection _detectActiveSection() {
    const double triggerLine = 180.0;
    final entries = <(PortfolioSection, GlobalKey)>[
      (PortfolioSection.contact, _contactKey),
      (PortfolioSection.skills, _skillsKey),
      (PortfolioSection.about, _aboutKey),
      (PortfolioSection.projects, _projectsKey),
    ];

    for (final (section, key) in entries) {
      final ctx = key.currentContext;
      if (ctx == null) continue;
      final box = ctx.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) continue;
      final top = box.localToGlobal(Offset.zero).dy;
      if (top <= triggerLine) {
        return section;
      }
    }
    return PortfolioSection.hero;
  }

  void _scrollTo(GlobalKey key) {
    if (key == _heroKey) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 520),
          curve: Curves.easeOutCubic,
        );
      }
      return;
    }

    final targetContext = key.currentContext;
    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        alignment: 0.0,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _scrollThrottleTimer?.cancel();
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mediaPadding = MediaQuery.paddingOf(context);
    final isMobile = StudioLayout.isMobile(MediaQuery.sizeOf(context).width);
    final navHeight =
        isMobile ? StudioLayout.mobileNavHeight : StudioLayout.desktopNavHeight;

    return Scaffold(
      backgroundColor: AppColors.canvas(isDark),
      body: Stack(
        children: [
          Scrollbar(
            controller: _scrollController,
            interactive: true,
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  RepaintBoundary(
                    child: HeroSection(
                      key: _heroKey,
                      topOffset: mediaPadding.top + navHeight,
                      onCheckOutTap: () => _scrollTo(_projectsKey),
                    ),
                  ),
                  const StudioSectionDivider(),
                  RepaintBoundary(
                    child: ProjectsSection(key: _projectsKey),
                  ),
                  const StudioSectionDivider(),
                  RepaintBoundary(
                    child: AboutSection(key: _aboutKey),
                  ),
                  const StudioSectionDivider(),
                  RepaintBoundary(
                    child: SkillsSection(key: _skillsKey),
                  ),
                  const StudioSectionDivider(),
                  RepaintBoundary(
                    child: ContactSection(
                      key: _contactKey,
                      onBackToTop: () => _scrollTo(_heroKey),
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
                activeSection: _activeSection,
                isScrolled: _isScrolled,
                onHeroTap: () => _scrollTo(_heroKey),
                onProjectsTap: () => _scrollTo(_projectsKey),
                onAboutTap: () => _scrollTo(_aboutKey),
                onSkillsTap: () => _scrollTo(_skillsKey),
                onContactTap: () => _scrollTo(_contactKey),
              ),
            ),
          ),
          if (!_introComplete)
            Positioned.fill(
              child: RepaintBoundary(
                child: StudioIntroOverlay(
                  onFinished: () {
                    if (mounted) {
                      setState(() => _introComplete = true);
                    }
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
