import 'dart:async';

import 'package:flutter/material.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_layout.dart';

/// Encapsulates portfolio scroll progress, hero parallax clamping, throttled
/// active-section detection, and programmatic smooth scrolling.
class PortfolioScrollCoordinator {
  PortfolioScrollCoordinator({required this.onNavStateChanged}) {
    scrollController.addListener(_handleScroll);
  }

  final VoidCallback onNavStateChanged;

  final ScrollController scrollController = ScrollController();
  final ValueNotifier<double> heroScrollOffset = ValueNotifier(0.0);
  final ValueNotifier<double> scrollProgress = ValueNotifier(0.0);

  final Map<PortfolioSection, GlobalKey> sectionKeys = {
    for (final section in PortfolioSection.values) section: GlobalKey(),
  };

  PortfolioSection _activeSection = PortfolioSection.hero;
  bool _isScrolled = false;
  Timer? _throttleTimer;

  PortfolioSection get activeSection => _activeSection;
  bool get isScrolled => _isScrolled;

  GlobalKey keyFor(PortfolioSection section) => sectionKeys[section]!;

  void _handleScroll() {
    if (!scrollController.hasClients) return;

    final position = scrollController.position;
    final offset = position.pixels;

    // Clamp hero parallax so scrolling lower sections fires zero hero rebuilds.
    final clampedHero = offset.clamp(0.0, 600.0);
    if ((clampedHero - heroScrollOffset.value).abs() >= 0.5) {
      heroScrollOffset.value = clampedHero;
    }

    final maxScroll = position.maxScrollExtent;
    final nextProgress =
        maxScroll > 0 ? (offset / maxScroll).clamp(0.0, 1.0) : 0.0;
    if ((nextProgress - scrollProgress.value).abs() >= 0.002 ||
        nextProgress == 0.0 ||
        nextProgress == 1.0) {
      scrollProgress.value = nextProgress;
    }

    final scrolled = offset > 12;
    if (scrolled != _isScrolled) {
      _isScrolled = scrolled;
      onNavStateChanged();
    }

    // Coalesce active-section geometry checks so scrolling stays 60/120fps.
    if (_throttleTimer?.isActive ?? false) return;
    _throttleTimer = Timer(const Duration(milliseconds: 90), () {
      if (!scrollController.hasClients) return;
      final nextSection = _detectActiveSection();
      if (nextSection != _activeSection) {
        _activeSection = nextSection;
        onNavStateChanged();
      }
    });
  }

  PortfolioSection _detectActiveSection() {
    const double triggerLine = 180.0;
    const orderedSections = [
      PortfolioSection.contact,
      PortfolioSection.skills,
      PortfolioSection.about,
      PortfolioSection.projects,
    ];

    for (final section in orderedSections) {
      final ctx = sectionKeys[section]?.currentContext;
      if (ctx == null) continue;
      final box = ctx.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) continue;
      if (box.localToGlobal(Offset.zero).dy <= triggerLine) {
        return section;
      }
    }
    return PortfolioSection.hero;
  }

  void scrollTo(PortfolioSection section) {
    if (section == PortfolioSection.hero) {
      if (scrollController.hasClients) {
        unawaited(
          scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 520),
            curve: Curves.easeOutCubic,
          ),
        );
      }
      return;
    }

    final targetContext = sectionKeys[section]?.currentContext;
    if (targetContext != null) {
      unawaited(
        Scrollable.ensureVisible(
          targetContext,
          alignment: 0.0,
          duration: const Duration(milliseconds: 550),
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  void dispose() {
    _throttleTimer?.cancel();
    scrollController.removeListener(_handleScroll);
    scrollController.dispose();
    heroScrollOffset.dispose();
    scrollProgress.dispose();
  }
}
