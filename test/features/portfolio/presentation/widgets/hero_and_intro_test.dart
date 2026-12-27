import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:portfolio/core/design_system/theme/app_theme.dart';
import 'package:portfolio/features/portfolio/data/catalog/portfolio_catalog.dart';
import 'package:portfolio/features/portfolio/presentation/sections/hero/hero_section.dart';
import 'package:portfolio/features/portfolio/presentation/sections/skills/skills_section.dart';
import 'package:portfolio/features/portfolio/presentation/widgets/intro/studio_intro_loader.dart';

void main() {
  testWidgets(
      'StudioIntroOverlay renders AM monogram sweep and dismisses cleanly',
      (tester) async {
    var finished = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: Stack(
            children: [
              const Center(child: Text('Hero Content')),
              Positioned.fill(
                child: StudioIntroOverlay(
                  forceShowInTests: true,
                  onFinished: () => finished = true,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('AM'), findsOneWidget);
    expect(find.text('Ali Mohamed'), findsOneWidget);
    expect(finished, isFalse);

    await tester.pumpAndSettle();
    expect(finished, isTrue);
    expect(find.text('AM'), findsNothing);
    expect(find.text('Hero Content'), findsOneWidget);
  });

  testWidgets(
      'DownloadCvButton maintains identical dimensions between Light and Dark themes',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Center(
            child: DownloadCvButton(
              onTap: () {},
              disableAnimations: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final lightSize = tester.getSize(find.byType(DownloadCvButton));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: Center(
            child: DownloadCvButton(
              onTap: () {},
              disableAnimations: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final darkSize = tester.getSize(find.byType(DownloadCvButton));

    expect(lightSize.height, equals(darkSize.height));
    expect(lightSize.width, equals(darkSize.width));
    expect(lightSize.height, equals(54.0));
  });

  testWidgets('DownloadCvButton maintains identical dimensions on mobile',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Center(
            child: DownloadCvButton(
              onTap: () {},
              isMobile: true,
              disableAnimations: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final mobileLightSize = tester.getSize(find.byType(DownloadCvButton));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: Center(
            child: DownloadCvButton(
              onTap: () {},
              isMobile: true,
              disableAnimations: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final mobileDarkSize = tester.getSize(find.byType(DownloadCvButton));

    expect(mobileLightSize.height, equals(mobileDarkSize.height));
    expect(mobileLightSize.width, equals(mobileDarkSize.width));
    expect(mobileLightSize.height, equals(48.0));
  });

  testWidgets('DownloadCvButton preserves size on hover and triggers onTap',
      (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Center(
            child: DownloadCvButton(
              onTap: () => tapped = true,
              disableAnimations: false,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final buttonFinder = find.byType(DownloadCvButton);
    final initialSize = tester.getSize(buttonFinder);

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);

    await gesture.moveTo(tester.getCenter(buttonFinder));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    final hoveredSize = tester.getSize(buttonFinder);
    expect(hoveredSize.height, equals(initialSize.height));
    expect(hoveredSize.width, equals(initialSize.width));

    await tester.tap(buttonFinder);
    await tester.pumpAndSettle();
    expect(tapped, isTrue);
  });

  testWidgets(
      'SkillsSection renders all featured skills, categories, and accurate total count',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SkillsSection(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Technical Stack'), findsOneWidget);
    expect(find.text('Core stack'), findsOneWidget);
    expect(find.text('Domains & competencies'), findsOneWidget);
    expect(
      find.text('${PortfolioCatalog.totalTechnologiesCount} technologies'),
      findsOneWidget,
    );
    expect(PortfolioCatalog.totalTechnologiesCount, equals(33));

    for (final skill in PortfolioCatalog.featuredSkills) {
      expect(find.text(skill.name), findsWidgets);
    }
    for (final category in PortfolioCatalog.skillCategories) {
      expect(find.text(category.title), findsOneWidget);
    }
  });
}
