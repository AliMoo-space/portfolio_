import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:portfolio/core/constants/app_constants.dart';
import 'package:portfolio/core/design_system/motion/motion_tokens.dart';
import 'package:portfolio/core/design_system/theme/app_theme.dart';
import 'package:portfolio/core/design_system/theme/theme_cubit.dart';
import 'package:portfolio/core/di/service_locator.dart';
import 'package:portfolio/features/portfolio/presentation/screens/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initServiceLocator();
  runApp(
    BlocProvider<ThemeCubit>.value(
      value: sl<ThemeCubit>(),
      child: const PortfolioApp(),
    ),
  );
}

class _PortfolioScrollBehavior extends MaterialScrollBehavior {
  const _PortfolioScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.unknown,
      };
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, bool>(
      builder: (context, isDarkMode) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          scrollBehavior: const _PortfolioScrollBehavior(),
          themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeAnimationDuration: StudioMotion.normal,
          themeAnimationCurve: StudioMotion.easeOut,
          home: const HomePage(),
        );
      },
    );
  }
}
