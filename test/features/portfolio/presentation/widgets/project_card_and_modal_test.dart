import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:portfolio/core/constants/app_assets.dart';
import 'package:portfolio/core/design_system/widgets/feedback/app_error_state.dart';
import 'package:portfolio/core/utils/external_url_launcher.dart';
import 'package:portfolio/features/portfolio/data/catalog/curated_projects_catalog.dart';
import 'package:portfolio/features/portfolio/data/models/project_model.dart';
import 'package:portfolio/features/portfolio/data/repositories/projects_repository.dart';
import 'package:portfolio/features/portfolio/presentation/cubit/projects_cubit.dart';
import 'package:portfolio/features/portfolio/presentation/sections/projects/projects_section.dart';

class _ThrowingProjectsRepository implements ProjectsRepository {
  @override
  Future<ProjectsFetchResult> fetchProjects() async {
    throw Exception('Forced failure');
  }
}

void main() {
  testWidgets('ProjectCard renders image asset and Google Play badge',
      (tester) async {
    final workwise = CuratedProjectsCatalog.workwise.toStandaloneModel();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 440,
            child: ProjectCard(project: workwise),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('WorkWise'), findsOneWidget);
    expect(find.text('Google Play'), findsWidgets);
    expect(find.text('Dart'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('ProjectCard renders default cover for project without custom image',
      (tester) async {
    const projectWithoutImage = ProjectModel(
      name: 'MyStore',
      description: 'E-Commerce Application',
      language: 'Dart',
      htmlUrl: 'https://github.com/AliMoo-space/MyStore',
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

    expect(find.text('MyStore'), findsOneWidget);
    expect(find.text('E-Commerce App'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.byIcon(Icons.shopping_bag_outlined), findsOneWidget);
  });

  testWidgets('Tapping ProjectCard opens Case Study Modal with highlights',
      (tester) async {
    final workwise = CuratedProjectsCatalog.workwise.toStandaloneModel();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 440,
            child: ProjectCard(project: workwise),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(ProjectCard));
    await tester.pumpAndSettle();

    expect(find.text('WorkWise'), findsWidgets);
    expect(find.text('Key engineering highlights'), findsOneWidget);
    expect(find.text('Open on Google Play'), findsOneWidget);
    expect(find.text('View Source on GitHub'), findsOneWidget);
  });

  testWidgets('ProjectDetailModal renders AMizan structured gallery tabs cleanly',
      (tester) async {
    final amizan = CuratedProjectsCatalog.amizan.toStandaloneModel();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            child: ProjectCard(project: amizan),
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

    await tester.ensureVisible(find.text('Analytics'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Discover Islam card and modal launch App Store & Google Play links directly',
      (tester) async {
    final launchedUrls = <String>[];
    debugExternalUrlLauncherOverride = (url) async {
      launchedUrls.add(url);
      return true;
    };
    addTearDown(() => debugExternalUrlLauncherOverride = null);

    final discoverIslam =
        CuratedProjectsCatalog.discoverIslam.toStandaloneModel();
    final appStoreUrl = discoverIslam.appStoreUrl!;
    final playStoreUrl = discoverIslam.playStoreUrl!;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 440,
            child: ProjectCard(project: discoverIslam),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('App Store'));
    await tester.pumpAndSettle();
    expect(launchedUrls, equals([appStoreUrl]));
    expect(find.text('Open on App Store'), findsNothing);

    await tester.tap(find.text('Google Play'));
    await tester.pumpAndSettle();
    expect(launchedUrls, equals([appStoreUrl, playStoreUrl]));

    await tester.tap(find.byTooltip('View on App Store'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('View on Google Play'));
    await tester.pumpAndSettle();
    expect(
      launchedUrls,
      equals([appStoreUrl, playStoreUrl, appStoreUrl, playStoreUrl]),
    );

    await tester.tap(find.text('Discover Islam'));
    await tester.pumpAndSettle();

    expect(find.text('Open on App Store'), findsOneWidget);
    expect(find.text('Open on Google Play'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Holy Quran'), findsOneWidget);
    expect(find.text('New Muslim Journey'), findsOneWidget);

    await tester.tap(find.text('Open on App Store'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open on Google Play'));
    await tester.pumpAndSettle();
    expect(launchedUrls.length, equals(6));
    expect(launchedUrls[4], equals(appStoreUrl));
    expect(launchedUrls[5], equals(playStoreUrl));

    await tester.ensureVisible(find.text('Holy Quran'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Holy Quran'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Serv5 Hub card and modal launch App Store & GitHub links',
      (tester) async {
    final launchedUrls = <String>[];
    debugExternalUrlLauncherOverride = (url) async {
      launchedUrls.add(url);
      return true;
    };
    addTearDown(() => debugExternalUrlLauncherOverride = null);

    final serv5Hub = CuratedProjectsCatalog.serv5Hub.toStandaloneModel();
    expect(serv5Hub.imageAsset, equals(AppAssets.serv5HubCover));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 440,
            child: ProjectCard(project: serv5Hub),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('App Store'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('View on App Store'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('View on GitHub'));
    await tester.pumpAndSettle();
    expect(
      launchedUrls,
      equals([serv5Hub.appStoreUrl!, serv5Hub.appStoreUrl!, serv5Hub.htmlUrl]),
    );

    await tester.tap(find.text('Serv5 Hub'));
    await tester.pumpAndSettle();
    expect(find.text('Attendance'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Tasks'), findsOneWidget);
  });

  testWidgets('Primo TV card and modal render TV framed gallery tabs cleanly',
      (tester) async {
    final primoTv = CuratedProjectsCatalog.primoTv.toStandaloneModel();
    expect(primoTv.imageAsset, equals(AppAssets.primoCover));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 440,
            child: ProjectCard(project: primoTv),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Primo TV'), findsOneWidget);
    expect(find.text('TV Streaming App'), findsOneWidget);
    expect(find.text('5 screens'), findsOneWidget);
    expect(find.byIcon(Icons.live_tv_rounded), findsOneWidget);

    await tester.tap(find.text('Primo TV'));
    await tester.pumpAndSettle();

    expect(find.text('1 / 5'), findsOneWidget);
    expect(find.text('Overview'), findsWidgets);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Live Channels'), findsOneWidget);
    expect(find.text('Movies'), findsOneWidget);
    expect(find.text('Kids & Anime'), findsOneWidget);

    await tester.tap(find.byTooltip('Next screen'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 5'), findsOneWidget);

    await tester.ensureVisible(find.text('Live Channels'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Live Channels'));
    await tester.pumpAndSettle();
    expect(find.text('3 / 5'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Etihad Bus card and modal render dashboard and mobile gallery tabs',
      (tester) async {
    final etihadBus = CuratedProjectsCatalog.etihadBus.toStandaloneModel();
    expect(etihadBus.imageAsset, equals(AppAssets.etihadBusCover));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 440,
            child: ProjectCard(project: etihadBus),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Etihad Bus'), findsOneWidget);
    expect(find.text('University Transport Suite'), findsOneWidget);

    await tester.tap(find.text('Etihad Bus'));
    await tester.pumpAndSettle();

    expect(find.text('Overview'), findsWidgets);
    expect(find.text('Admin Dashboard'), findsWidgets);
    expect(find.text('Student Plans'), findsOneWidget);
    expect(find.text('QR Scanner'), findsOneWidget);

    await tester.ensureVisible(find.text('Admin Dashboard').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Admin Dashboard').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('ProjectsSection renders AppErrorState when Cubit emits Error',
      (tester) async {
    final cubit = ProjectsCubit(repository: _ThrowingProjectsRepository());
    addTearDown(cubit.close);
    await cubit.fetchProjects();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: BlocProvider<ProjectsCubit>.value(
              value: cubit,
              child: const ProjectsSection(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppErrorState), findsOneWidget);
    expect(find.text('Could not load repositories'), findsOneWidget);
  });
}
