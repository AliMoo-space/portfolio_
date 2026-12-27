import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/design_system/theme/app_theme.dart';
import 'package:portfolio/core/design_system/theme/theme_cubit.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_layout.dart';
import 'package:portfolio/core/storage/local_storage.dart';
import 'package:portfolio/core/utils/external_url_launcher.dart';
import 'package:portfolio/features/portfolio/data/catalog/portfolio_catalog.dart';
import 'package:portfolio/features/portfolio/presentation/sections/contact/contact_section.dart';
import 'package:portfolio/features/portfolio/presentation/widgets/navbar/navbar.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('ContactSection launches email/WhatsApp and copies email safely',
      (tester) async {
    final launchedUrls = <String>[];
    debugExternalUrlLauncherOverride = (url) async {
      launchedUrls.add(url);
      return true;
    };
    addTearDown(() => debugExternalUrlLauncherOverride = null);

    var backToTopTapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ContactSection(
              onBackToTop: () => backToTopTapped = true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Send an Email'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('WhatsApp'));
    await tester.pumpAndSettle();

    expect(
      launchedUrls,
      equals([
        PortfolioCatalog.profile.mailtoUrl,
        PortfolioCatalog.profile.whatsAppUrl,
      ]),
    );

    String? copiedText;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        final args = call.arguments as Map<dynamic, dynamic>;
        copiedText = args['text'] as String?;
      }
      return null;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    // Copy email pill triggers state flip and cancels timer cleanly on dispose.
    await tester.tap(find.text('Copy ${PortfolioCatalog.profile.email}'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(copiedText, equals(PortfolioCatalog.profile.email));
    expect(
      find.text('Copied ${PortfolioCatalog.profile.email}'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Back to top'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Back to top'));
    await tester.pump();
    expect(backToTopTapped, isTrue);
  });

  testWidgets('NavBar switches theme and dispatches section navigation',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final themeCubit = ThemeCubit(LocalStorage(prefs));
    addTearDown(themeCubit.close);

    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final tappedSections = <PortfolioSection>[];
    await tester.pumpWidget(
      BlocProvider<ThemeCubit>.value(
        value: themeCubit,
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          home: Scaffold(
            body: NavBar(
              onSectionTap: tappedSections.add,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Work'));
    await tester.tap(find.text('About'));
    await tester.tap(find.text('Stack'));
    await tester.tap(find.text('Contact'));
    await tester.pumpAndSettle();

    expect(
      tappedSections,
      equals([
        PortfolioSection.projects,
        PortfolioSection.about,
        PortfolioSection.skills,
        PortfolioSection.contact,
      ]),
    );

    final initialTheme = themeCubit.state;
    await tester.tap(find.byTooltip('Switch to Light Mode'));
    await tester.pumpAndSettle();
    expect(themeCubit.state, equals(!initialTheme));

    final launchedUrls = <String>[];
    debugExternalUrlLauncherOverride = (url) async {
      launchedUrls.add(url);
      return true;
    };
    addTearDown(() => debugExternalUrlLauncherOverride = null);

    await tester.tap(find.text('Resume'));
    await tester.pumpAndSettle();
    expect(launchedUrls, equals([PortfolioCatalog.profile.cvUrl]));
  });
}
