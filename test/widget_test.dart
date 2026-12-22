import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:portfolio/main.dart';
import 'package:portfolio/core/theme/theme_cubit.dart';
import 'package:portfolio/core/di/injection.dart' as di;
import 'package:portfolio/features/portfolio/presentation/screens/home_page.dart';
import 'package:portfolio/features/portfolio/presentation/widgets/navbar.dart';
import 'package:portfolio/features/portfolio/presentation/widgets/studio_intro_loader.dart';
import 'package:portfolio/features/portfolio/presentation/sections/hero_section.dart';
import 'package:portfolio/features/portfolio/presentation/sections/about_section.dart';
import 'package:portfolio/features/portfolio/presentation/sections/skills_section.dart';
import 'package:portfolio/features/portfolio/presentation/sections/projects_section.dart';
import 'package:portfolio/features/portfolio/presentation/sections/contact_section.dart';
import 'package:portfolio/core/design_system/widgets/feedback/app_error_state.dart';
import 'package:portfolio/features/portfolio/data/models/project_model.dart';
import 'package:portfolio/core/design_system/theme/app_theme.dart';
import 'package:portfolio/core/utils/external_url_launcher.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await di.init(preferences: prefs);
  });

  Widget buildTestApp() {
    return BlocProvider.value(
      value: di.sl<ThemeCubit>(),
      child: const PortfolioApp(),
    );
  }

  testWidgets('Portfolio app renders basic shell and HomePage', (WidgetTester tester) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.byType(PortfolioApp), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(NavBar), findsOneWidget);
    expect(find.byType(HeroSection), findsOneWidget);
    expect(find.byType(AboutSection), findsOneWidget);
    expect(find.byType(SkillsSection), findsOneWidget);
    expect(find.byType(ProjectsSection), findsOneWidget);
    expect(find.byType(ContactSection), findsOneWidget);
  });

  testWidgets('Renders properly on Mobile breakpoint (375x812)', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Renders properly on Tablet breakpoint (768x1024)', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Renders properly on Desktop breakpoint (1440x900)', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Theme switching toggles light and dark modes', (WidgetTester tester) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    final themeCubit = di.sl<ThemeCubit>();
    final initialTheme = themeCubit.state;

    // Toggle theme
    themeCubit.toggleTheme();
    await tester.pumpAndSettle();

    expect(themeCubit.state, equals(!initialTheme));

    // Toggle back
    themeCubit.toggleTheme();
    await tester.pumpAndSettle();

    expect(themeCubit.state, equals(initialTheme));
  });

  testWidgets('Reduced-motion accessibility renders without animation errors', (WidgetTester tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ProjectsSection displays error state when API fails in test environment', (WidgetTester tester) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.byType(AppErrorState), findsOneWidget);
  });

  testWidgets('ProjectCard renders project with image asset and Google Play badge', (WidgetTester tester) async {
    const projectWithImage = ProjectModel(
      name: 'workwise',
      description: 'HR Management Application',
      language: 'Dart',
      htmlUrl: 'https://github.com/AliMoo-space/workwise',
      fork: true,
      playStoreUrl: 'https://play.google.com/store/apps/details?id=com.alimohamed.workwise',
      imageAsset: 'assets/workwise.webp',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 420,
            child: ProjectCard(project: projectWithImage),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('workwise'), findsOneWidget);
    expect(find.text('Google Play'), findsWidgets);
    expect(find.text('Forked Repo'), findsNothing);
    expect(find.text('Dart'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('ProjectCard renders default studio cover for project without custom image', (WidgetTester tester) async {
    const projectWithoutImage = ProjectModel(
      name: 'Trendora',
      description: 'E-Commerce Application',
      language: 'Dart',
      htmlUrl: 'https://github.com/AliMoo-space/Trendora',
      fork: false,
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            child: ProjectCard(project: projectWithoutImage),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Trendora'), findsOneWidget);
    expect(find.text('E-Commerce App'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.byIcon(Icons.shopping_bag_outlined), findsOneWidget);
  });

  testWidgets('SkillsSection renders all featured skill cards and category groups', (WidgetTester tester) async {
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

    // Featured skills
    expect(find.text('Flutter'), findsOneWidget);
    expect(find.text('Dart'), findsWidgets);
    expect(find.text('BLoC / Cubit'), findsOneWidget);
    expect(find.text('Clean Architecture'), findsWidgets);

    // Categories
    expect(find.text('Architecture & Principles'), findsOneWidget);
    expect(find.text('State Management & Routing'), findsOneWidget);
    expect(find.text('Networking & APIs'), findsOneWidget);
    expect(find.text('Cloud & Local Storage'), findsOneWidget);
    expect(find.text('UI & Native Capabilities'), findsOneWidget);
    expect(find.text('Tools & Development'), findsOneWidget);
  });

  testWidgets('Tapping ProjectCard opens the Case Study Detail Modal', (WidgetTester tester) async {
    const project = ProjectModel(
      name: 'workwise',
      displayTitle: 'WorkWise',
      category: 'Enterprise HR App',
      description: 'HR Management Application',
      language: 'Dart',
      htmlUrl: 'https://github.com/AliMoo-space/workwise',
      fork: true,
      playStoreUrl: 'https://play.google.com/store/apps/details?id=com.alimohamed.workwise',
      imageAsset: 'assets/workwise.webp',
      highlights: [
        'Geofenced GPS attendance check-in',
        'Dio auth interceptor with token refresh',
      ],
      techStack: ['Flutter', 'Clean Architecture', 'BLoC / Cubit'],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 420,
            child: ProjectCard(project: project),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(ProjectCard));
    await tester.pumpAndSettle();

    expect(find.text('WorkWise'), findsWidgets);
    expect(find.text('Key engineering highlights'), findsOneWidget);
    expect(find.text('Geofenced GPS attendance check-in'), findsOneWidget);
    expect(find.text('Open on Google Play'), findsOneWidget);
    expect(find.text('View Source on GitHub'), findsOneWidget);
  });

  testWidgets('ProjectDetailModal renders AMizan screenshot gallery tabs cleanly', (WidgetTester tester) async {
    const amizanProject = ProjectModel(
      name: 'personal_expense_tracker',
      displayTitle: 'AMizan',
      category: 'Personal Finance App',
      description: 'Offline-first personal finance & freelance projects tracker.',
      language: 'Dart',
      htmlUrl: 'https://github.com/AliMoo-space/personal_expense_tracker',
      fork: false,
      imageAsset: 'assets/amizan_cover.webp',
      galleryAssets: [
        'assets/amizan_cover.webp',
        'assets/amizan/home.webp',
        'assets/amizan/analytics.webp',
        'assets/amizan/projects.webp',
        'assets/amizan/add_transaction.webp',
      ],
      highlights: ['Offline-first Drift (SQLite) database'],
      techStack: ['Flutter', 'Drift / SQLite', 'BLoC / Cubit'],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            child: ProjectCard(project: amizanProject),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(ProjectCard));
    await tester.pumpAndSettle();

    expect(find.text('Overview'), findsWidgets);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Analytics'), findsOneWidget);
    expect(find.text('Projects Vault'), findsOneWidget);

    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Discover Islam card and modal display clickable App Store and Google Play links and gallery', (WidgetTester tester) async {
    final launchedUrls = <String>[];
    debugExternalUrlLauncherOverride = (url) async {
      launchedUrls.add(url);
      return true;
    };
    addTearDown(() => debugExternalUrlLauncherOverride = null);

    const appStoreUrl =
        'https://apps.apple.com/eg/app/discover-islam/id6844071323?l=ar';
    const playStoreUrl =
        'https://play.google.com/store/apps/details?id=com.app.islamicappp&hl=ar';

    const discoverIslam = ProjectModel(
      name: 'islamic_app',
      displayTitle: 'Discover Islam',
      category: 'Islamic Learning App',
      description: 'Islam.app — Step-by-step Islamic learning & companion app.',
      language: 'Dart',
      htmlUrl: '',
      fork: false,
      appStoreUrl: appStoreUrl,
      playStoreUrl: playStoreUrl,
      imageAsset: 'assets/discover_islam_cover.webp',
      galleryAssets: [
        'assets/discover_islam_cover.webp',
        'assets/discover_islam/home.webp',
        'assets/discover_islam/ai_assistant.webp',
        'assets/discover_islam/quran.webp',
        'assets/discover_islam/journey.webp',
      ],
      highlights: ['Smart AI Assistant for asking any question about Islam'],
      techStack: ['Flutter', 'Clean Architecture', 'AI Assistant'],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 420,
            child: ProjectCard(project: discoverIslam),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Discover Islam'), findsOneWidget);
    expect(find.text('App Store'), findsOneWidget);
    expect(find.text('Google Play'), findsOneWidget);

    // 1. Tapping cover App Store & Google Play pills opens the stores directly without opening modal
    await tester.tap(find.text('App Store'));
    await tester.pumpAndSettle();
    expect(launchedUrls, equals([appStoreUrl]));
    expect(find.text('Open on App Store'), findsNothing);

    await tester.tap(find.text('Google Play'));
    await tester.pumpAndSettle();
    expect(launchedUrls, equals([appStoreUrl, playStoreUrl]));
    expect(find.text('Open on Google Play'), findsNothing);

    // 2. Tapping title App Store & Google Play action icons opens the stores directly
    await tester.tap(find.byTooltip('View on App Store'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('View on Google Play'));
    await tester.pumpAndSettle();
    expect(launchedUrls, equals([appStoreUrl, playStoreUrl, appStoreUrl, playStoreUrl]));

    // 3. Tapping card title opens the modal, where header badges & footer buttons also work
    await tester.tap(find.text('Discover Islam'));
    await tester.pumpAndSettle();

    expect(find.text('Open on App Store'), findsOneWidget);
    expect(find.text('Open on Google Play'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('AI Assistant'), findsWidgets);
    expect(find.text('Holy Quran'), findsOneWidget);
    expect(find.text('New Muslim Journey'), findsOneWidget);

    await tester.tap(find.text('Open on App Store'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open on Google Play'));
    await tester.pumpAndSettle();
    expect(launchedUrls.length, equals(6));
    expect(launchedUrls[4], equals(appStoreUrl));
    expect(launchedUrls[5], equals(playStoreUrl));

    await tester.tap(find.text('Holy Quran'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('WorkWise Google Play cover pill and card button launch Play Store directly', (WidgetTester tester) async {
    final launchedUrls = <String>[];
    debugExternalUrlLauncherOverride = (url) async {
      launchedUrls.add(url);
      return true;
    };
    addTearDown(() => debugExternalUrlLauncherOverride = null);

    const workwisePlayUrl =
        'https://play.google.com/store/apps/details?id=com.alimohamed.workwise';
    const workwise = ProjectModel(
      name: 'workwise',
      displayTitle: 'WorkWise',
      description: 'HR Management Application',
      language: 'Dart',
      htmlUrl: 'https://github.com/AliMoo-space/workwise',
      fork: true,
      playStoreUrl: workwisePlayUrl,
      imageAsset: 'assets/workwise.webp',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 420,
            child: ProjectCard(project: workwise),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Google Play'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('View on Google Play'));
    await tester.pumpAndSettle();

    expect(launchedUrls, equals([workwisePlayUrl, workwisePlayUrl]));
    expect(find.text('Open on Google Play'), findsNothing);
  });

  testWidgets('Serv5 Hub card and modal display clickable App Store & GitHub links and gallery', (WidgetTester tester) async {
    final launchedUrls = <String>[];
    debugExternalUrlLauncherOverride = (url) async {
      launchedUrls.add(url);
      return true;
    };
    addTearDown(() => debugExternalUrlLauncherOverride = null);

    const appStoreUrl =
        'https://apps.apple.com/eg/app/serv5-hub/id6846438142?l=ar';
    const githubUrl = 'https://github.com/AliMoo-space/serv5-hub';

    const serv5Hub = ProjectModel(
      name: 'serv5-hub',
      displayTitle: 'Serv5 Hub',
      category: 'Workforce & HR Platform',
      description: 'Enterprise Workforce & HR Management app published on the App Store.',
      language: 'Dart',
      htmlUrl: githubUrl,
      fork: false,
      appStoreUrl: appStoreUrl,
      imageAsset: 'assets/serv5_hub_cover.webp',
      galleryAssets: [
        'assets/serv5_hub_cover.webp',
        'assets/serv5_hub/home.webp',
        'assets/serv5_hub/attendance_details.webp',
        'assets/serv5_hub/attendance_history.webp',
        'assets/serv5_hub/tasks.webp',
        'assets/serv5_hub/login.webp',
      ],
      highlights: ['Geofenced GPS check-in & check-out with live shift timer'],
      techStack: ['Flutter', 'BLoC / Cubit', 'GoRouter'],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 420,
            child: ProjectCard(project: serv5Hub),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Serv5 Hub'), findsOneWidget);
    expect(find.text('App Store'), findsOneWidget);

    await tester.tap(find.text('App Store'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('View on App Store'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('View on GitHub'));
    await tester.pumpAndSettle();
    expect(launchedUrls, equals([appStoreUrl, appStoreUrl, githubUrl]));

    await tester.tap(find.text('Serv5 Hub'));
    await tester.pumpAndSettle();

    expect(find.text('Open on App Store'), findsOneWidget);
    expect(find.text('View Source on GitHub'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Attendance'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Tasks'), findsOneWidget);

    await tester.tap(find.text('Open on App Store'));
    await tester.pumpAndSettle();
    expect(launchedUrls.last, equals(appStoreUrl));
    expect(tester.takeException(), isNull);
  });

  testWidgets('StudioIntroOverlay renders AM monogram sweep and dismisses cleanly', (WidgetTester tester) async {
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

    // Mid-sweep: monogram and identity are visible
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('AM'), findsOneWidget);
    expect(find.text('Ali Mohamed'), findsOneWidget);
    expect(finished, isFalse);

    // Complete sequence: overlay dismisses and notifies callback
    await tester.pumpAndSettle();
    expect(finished, isTrue);
    expect(find.text('AM'), findsNothing);
    expect(find.text('Hero Content'), findsOneWidget);
  });

  testWidgets('DownloadCvButton maintains identical dimensions between Light and Dark themes', (WidgetTester tester) async {
    // 1. Measure in Light Theme
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Center(
            child: DownloadCvButton(
              onTap: () {},
              isDarkMode: false,
              disableAnimations: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final lightButtonFinder = find.byType(DownloadCvButton);
    expect(lightButtonFinder, findsOneWidget);
    final lightSize = tester.getSize(lightButtonFinder);

    // 2. Measure in Dark Theme
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: Center(
            child: DownloadCvButton(
              onTap: () {},
              isDarkMode: true,
              disableAnimations: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final darkButtonFinder = find.byType(DownloadCvButton);
    expect(darkButtonFinder, findsOneWidget);
    final darkSize = tester.getSize(darkButtonFinder);

    // Dimensions must be 100% identical
    expect(lightSize.height, equals(darkSize.height));
    expect(lightSize.width, equals(darkSize.width));
    expect(lightSize.height, equals(54.0));
  });

  testWidgets('DownloadCvButton maintains identical dimensions on mobile breakpoint', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Center(
            child: DownloadCvButton(
              onTap: () {},
              isMobile: true,
              isDarkMode: false,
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
              isDarkMode: true,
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

  testWidgets('DownloadCvButton maintains identical dimensions when hovered and triggers onTap', (WidgetTester tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Center(
            child: DownloadCvButton(
              onTap: () => tapped = true,
              isDarkMode: false,
              disableAnimations: false,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final buttonFinder = find.byType(DownloadCvButton);
    final initialSize = tester.getSize(buttonFinder);

    // Simulate mouse hover
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);

    await gesture.moveTo(tester.getCenter(buttonFinder));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    // Size must not shift on hover
    final hoveredSize = tester.getSize(buttonFinder);
    expect(hoveredSize.height, equals(initialSize.height));
    expect(hoveredSize.width, equals(initialSize.width));

    // Test tap
    await tester.tap(buttonFinder);
    await tester.pumpAndSettle();
    expect(tapped, isTrue);
  });
}

