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
import '../widgets/studio_motion.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _heroScrollOffsetNotifier = ValueNotifier(0.0);
  final ValueNotifier<double> _scrollProgressNotifier = ValueNotifier(0.0);
  final GlobalKey _heroKey = GlobalKey();
  final GlobalKey _projectsKey = GlobalKey();
  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _skillsKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();

  PortfolioSection _activeSection = PortfolioSection.hero;
  bool _isScrolled = false;
  bool _introReleased = StudioMotion.isInTest;
  bool _introComplete = StudioMotion.isInTest;
  Timer? _scrollThrottleTimer;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;
    final offset = position.pixels;

    // Clamp hero parallax range so scrolling lower sections fires ZERO hero rebuilds.
    final clampedHero = offset.clamp(0.0, 600.0);
    if ((clampedHero - _heroScrollOffsetNotifier.value).abs() >= 0.5) {
      _heroScrollOffsetNotifier.value = clampedHero;
    }

    final maxScroll = position.maxScrollExtent;
    final nextProgress =
        maxScroll > 0 ? (offset / maxScroll).clamp(0.0, 1.0) : 0.0;
    if ((nextProgress - _scrollProgressNotifier.value).abs() >= 0.002 ||
        nextProgress == 0.0 ||
        nextProgress == 1.0) {
      _scrollProgressNotifier.value = nextProgress;
    }

    final scrolled = offset > 12;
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
    _heroScrollOffsetNotifier.dispose();
    _scrollProgressNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mediaPadding = MediaQuery.paddingOf(context);
    final isMobile = StudioLayout.isMobile(MediaQuery.sizeOf(context).width);
    final navHeight =
        isMobile ? StudioLayout.mobileNavHeight : StudioLayout.desktopNavHeight;

    return StudioScrollScope(
      scrollOffset: _heroScrollOffsetNotifier,
      scrollProgress: _scrollProgressNotifier,
      child: Scaffold(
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
                        introReleased: _introReleased,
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
                  scrollProgress: _scrollProgressNotifier,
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
    );
  }
}
