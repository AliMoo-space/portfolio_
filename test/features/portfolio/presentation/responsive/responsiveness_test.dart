import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/design_system/theme/theme_cubit.dart';
import 'package:portfolio/core/di/service_locator.dart';
import 'package:portfolio/features/portfolio/presentation/screens/home_page.dart';
import 'package:portfolio/features/portfolio/presentation/sections/about/about_section.dart';
import 'package:portfolio/features/portfolio/presentation/sections/contact/contact_section.dart';
import 'package:portfolio/features/portfolio/presentation/sections/hero/hero_section.dart';
import 'package:portfolio/features/portfolio/presentation/sections/projects/projects_section.dart';
import 'package:portfolio/features/portfolio/presentation/sections/skills/skills_section.dart';
import 'package:portfolio/features/portfolio/presentation/widgets/navbar/navbar.dart';
import 'package:portfolio/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await initServiceLocator(preferences: prefs);
  });

  Widget buildTestApp() {
    return BlocProvider<ThemeCubit>.value(
      value: sl<ThemeCubit>(),
      child: const PortfolioApp(),
    );
  }

  testWidgets(
      'Portfolio app renders full shell and falls back to local projects when offline',
      (tester) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.byType(PortfolioApp), findsOneWidget);
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(NavBar), findsOneWidget);
    expect(find.byType(HeroSection), findsOneWidget);
    expect(find.byType(ProjectsSection), findsOneWidget);
    expect(find.byType(AboutSection), findsOneWidget);
    expect(find.byType(SkillsSection), findsOneWidget);
    expect(find.byType(ContactSection), findsOneWidget);

    // Offline API in test environment gracefully displays the 7 curated local projects.
    expect(find.byType(ProjectCard), findsNWidgets(7));
    expect(find.text('Etihad Bus'), findsOneWidget);
    expect(find.text('AMizan'), findsOneWidget);
    expect(find.text('Discover Islam'), findsOneWidget);
    expect(find.text('Serv5 Hub'), findsOneWidget);
    expect(find.text('Primo TV'), findsOneWidget);
  });

  testWidgets('Reduced-motion accessibility renders cleanly without errors',
      (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  const testViewports = [
    Size(320, 640),
    Size(360, 780),
    Size(375, 812),
    Size(414, 896),
    Size(768, 1024),
    Size(820, 1180),
    Size(1200, 800),
    Size(1440, 900),
    Size(1920, 1080),
  ];

  for (final size in testViewports) {
    for (final isDark in const [false, true]) {
      final modeLabel = isDark ? 'dark' : 'light';
      testWidgets(
          'Renders without overflow at ${size.width}x${size.height} in $modeLabel theme',
          (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await sl<ThemeCubit>().setDarkMode(isDark);
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        expect(find.byType(HomePage), findsOneWidget);
        expect(tester.takeException(), isNull);

        final cvButtonFinder = find.byType(DownloadCvButton);
        if (cvButtonFinder.evaluate().isNotEmpty) {
          final buttonSize = tester.getSize(cvButtonFinder);
          expect(buttonSize.height, equals(size.width < 640 ? 48.0 : 54.0));
        }

        final heroPhotoFinder = find.byType(ProfilePhotoHero);
        if (heroPhotoFinder.evaluate().isNotEmpty) {
          final photoSize = tester.getSize(heroPhotoFinder);
          if (size.width < 640) {
            expect(photoSize.width, greaterThanOrEqualTo(100.0));
            expect(photoSize.height, greaterThanOrEqualTo(100.0));
          } else if (size.width >= 1024) {
            expect(photoSize.width, greaterThanOrEqualTo(200.0));
            expect(photoSize.height, greaterThanOrEqualTo(200.0));
          }
        }
      });
    }
  }
}
