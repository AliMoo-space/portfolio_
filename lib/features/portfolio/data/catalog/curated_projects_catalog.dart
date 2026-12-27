import 'package:flutter/foundation.dart';

import 'package:portfolio/core/constants/app_assets.dart';
import 'package:portfolio/features/portfolio/data/models/project_model.dart';

@immutable
class CuratedProjectMeta {
  const CuratedProjectMeta({
    required this.repoName,
    required this.displayTitle,
    required this.category,
    required this.description,
    required this.htmlUrl,
    this.fork = false,
    this.playStoreUrl,
    this.appStoreUrl,
    this.imageAsset,
    this.highlights = const [],
    this.techStack = const [],
    this.gallery = const [],
  });

  final String repoName;
  final String displayTitle;
  final String category;
  final String description;
  final String htmlUrl;
  final bool fork;
  final String? playStoreUrl;
  final String? appStoreUrl;
  final String? imageAsset;
  final List<String> highlights;
  final List<String> techStack;
  final List<ProjectScreenshot> gallery;

  ProjectModel toStandaloneModel() {
    return ProjectModel(
      name: repoName,
      displayTitle: displayTitle,
      category: category,
      description: description,
      language: 'Dart',
      htmlUrl: htmlUrl,
      fork: fork,
      appStoreUrl: appStoreUrl,
      playStoreUrl: playStoreUrl,
      imageAsset: imageAsset,
      gallery: gallery,
      highlights: highlights,
      techStack: techStack,
    );
  }

  ProjectModel mergeInto(ProjectModel rawModel) {
    return rawModel.copyWith(
      description:
          rawModel.description.isNotEmpty ? rawModel.description : description,
      language: rawModel.language ?? 'Dart',
      playStoreUrl: playStoreUrl,
      appStoreUrl: appStoreUrl,
      imageAsset: imageAsset,
      category: category,
      displayTitle: displayTitle,
      highlights: highlights,
      techStack: techStack,
      gallery: gallery,
    );
  }
}

/// Curated showcase definitions, exclusion rules, and offline local fallbacks.
abstract final class CuratedProjectsCatalog {
  const CuratedProjectsCatalog._();

  static const CuratedProjectMeta amizan = CuratedProjectMeta(
    repoName: 'AMizan',
    displayTitle: 'AMizan',
    category: 'Personal Finance App',
    htmlUrl: 'https://github.com/AliMoo-space/AMizan',
    description:
        'Offline-First Personal Finance & Freelance Projects Tracker: Manual salary/financial periods that preserve real balance, daily expense & income tracking, fl_chart analytics, isolated client project vaults (receivables & team payouts), budgets, savings goals, recurring rules, JSON backup/restore, Arabic CSV export, and biometric lock.',
    imageAsset: AppAssets.amizanCover,
    gallery: [
      ProjectScreenshot(
        assetPath: AppAssets.amizanCover,
        label: 'Overview',
        isCover: true,
      ),
      ProjectScreenshot(
        assetPath: AppAssets.amizanHome,
        label: 'Dashboard',
      ),
      ProjectScreenshot(
        assetPath: AppAssets.amizanAnalytics,
        label: 'Analytics',
      ),
      ProjectScreenshot(
        assetPath: AppAssets.amizanProjects,
        label: 'Projects Vault',
      ),
      ProjectScreenshot(
        assetPath: AppAssets.amizanAddTransaction,
        label: 'Add Entry',
      ),
    ],
    highlights: [
      'Manual financial periods (e.g. salary cycles) with atomic DB reset carrying over the real accumulated balance',
      'Isolated Freelance Projects Vault tracking client receivables, team/partner payouts, and net profit separately from personal balance',
      'Interactive fl_chart donut charts, category spending progress bars, and period-over-period comparisons',
      'Offline-first Drift (SQLite) database storing money in integer minor units (piasters) with zero backend dependency',
      'Custom categories, period budgets with 80%/100% alerts, savings goals, and idempotent recurring transaction rules',
      'Schema-validated JSON backup/restore, Excel-ready Arabic UTF-8 BOM CSV export, and optional biometric lock (local_auth)',
    ],
    techStack: [
      'Flutter',
      'Drift / SQLite',
      'BLoC / Cubit',
      'Clean Architecture',
      'fl_chart',
      'GetIt',
      'Biometrics',
      'Arabic RTL & EN',
    ],
  );

  static const CuratedProjectMeta discoverIslam = CuratedProjectMeta(
    repoName: 'islamic_app',
    displayTitle: 'Discover Islam',
    category: 'Islamic Learning App',
    htmlUrl: '',
    description:
        'Islam.app — Step-by-step Islamic learning & companion app published on App Store and Google Play. Includes a respectful AI smart assistant for Q&A, full Holy Quran with translations, offline reading, audio recitations & bookmarks, plus a 10-lesson New Muslim Journey.',
    appStoreUrl:
        'https://apps.apple.com/eg/app/discover-islam/id6844071323?l=ar',
    playStoreUrl:
        'https://play.google.com/store/apps/details?id=com.app.islamicappp&hl=ar',
    imageAsset: AppAssets.discoverIslamCover,
    gallery: [
      ProjectScreenshot(
        assetPath: AppAssets.discoverIslamCover,
        label: 'Overview',
        isCover: true,
      ),
      ProjectScreenshot(
        assetPath: AppAssets.discoverIslamHome,
        label: 'Home',
      ),
      ProjectScreenshot(
        assetPath: AppAssets.discoverIslamAiAssistant,
        label: 'AI Assistant',
      ),
      ProjectScreenshot(
        assetPath: AppAssets.discoverIslamQuran,
        label: 'Holy Quran',
      ),
      ProjectScreenshot(
        assetPath: AppAssets.discoverIslamJourney,
        label: 'New Muslim Journey',
      ),
    ],
    highlights: [
      'Smart AI Assistant for asking any question about Islam with clear, respectful answers and guided prompts',
      'Full Holy Quran reader with translations, offline package downloads, audio recitations, and bookmarks',
      'Structured 10-lesson New Muslim Journey tracking progress from Shahada fundamentals to daily practice',
      'Mentor guidance and nearby Islamic center discovery, shipped live on both Apple App Store and Google Play',
    ],
    techStack: [
      'Flutter',
      'Clean Architecture',
      'BLoC / Cubit',
      'AI Assistant',
      'Offline Quran & Audio',
      'iOS & Android',
      'Arabic RTL',
    ],
  );

  static const CuratedProjectMeta serv5Hub = CuratedProjectMeta(
    repoName: 'serv5-hub',
    displayTitle: 'Serv5 Hub',
    category: 'Workforce & HR Platform',
    htmlUrl: 'https://github.com/AliMoo-space/serv5-hub',
    description:
        'Enterprise Workforce & HR Management app published on the App Store. Unifies GPS-verified attendance check-in/out, real-time shift timers, attendance history & analytics, leave/permission requests, priority task tracking, and Arabic/English dark & light themes.',
    appStoreUrl: 'https://apps.apple.com/eg/app/serv5-hub/id6846438142?l=ar',
    imageAsset: AppAssets.serv5HubCover,
    gallery: [
      ProjectScreenshot(
        assetPath: AppAssets.serv5HubCover,
        label: 'Overview',
        isCover: true,
      ),
      ProjectScreenshot(
        assetPath: AppAssets.serv5HubHome,
        label: 'Home',
      ),
      ProjectScreenshot(
        assetPath: AppAssets.serv5HubAttendanceDetails,
        label: 'Attendance',
      ),
      ProjectScreenshot(
        assetPath: AppAssets.serv5HubAttendanceHistory,
        label: 'History',
      ),
      ProjectScreenshot(
        assetPath: AppAssets.serv5HubTasks,
        label: 'Tasks',
      ),
      ProjectScreenshot(
        assetPath: AppAssets.serv5HubLogin,
        label: 'Login',
      ),
    ],
    highlights: [
      'Geofenced GPS check-in & check-out with live shift timer, branch distance verification, and device/network validation',
      'Daily attendance timeline and filterable historical attendance analytics across presence, delays, leaves, and work hours',
      'Leave and permission request workflows plus priority-based task workspace (Urgent, High, Medium, Low)',
      'Bilingual Arabic RTL & English localization, animated Dark/Light themes, FCM push notifications, and PDF reporting',
    ],
    techStack: [
      'Flutter',
      'BLoC / Cubit',
      'Clean Architecture',
      'GoRouter',
      'Dio',
      'Geolocator',
      'FCM',
      'Arabic RTL & EN',
    ],
  );

  static const CuratedProjectMeta workwise = CuratedProjectMeta(
    repoName: 'workwise',
    displayTitle: 'WorkWise',
    category: 'Enterprise HR App',
    htmlUrl: 'https://github.com/AliMoo-space/workwise',
    fork: true,
    description:
        'HR Management Application: Authentication, attendance, leave management, performance tracking, and AI assistant. Includes location-based attendance, Dio token refresh, FCM/local notifications, Clean Architecture, BLoC/Cubit, and GoRouter.',
    playStoreUrl:
        'https://play.google.com/store/apps/details?id=com.alimohamed.workwise',
    imageAsset: AppAssets.workwiseCover,
    highlights: [
      'Geofenced GPS check-in & check-out with shift and attendance history tracking',
      'Automated Dio auth interceptor with seamless JWT token refresh and error mapping',
      'Leave requests, balance tracking, performance goals, and AI policy assistant',
      'Real-time Firebase Cloud Messaging (FCM) and scheduled local notifications',
    ],
    techStack: [
      'Flutter',
      'Clean Architecture',
      'BLoC / Cubit',
      'Dio',
      'GoRouter',
      'FCM',
      'GPS Location',
      'GetIt',
    ],
  );

  static const CuratedProjectMeta rentalHub = CuratedProjectMeta(
    repoName: 'rental_hub',
    displayTitle: 'Rental Hub',
    category: 'Sharing Platform',
    htmlUrl: 'https://github.com/AliMoo-space/rental_hub',
    description:
        'Community Sharing Platform: Peer-to-peer item/property rental, REST API integration, secure token storage, and loading/error handling.',
    imageAsset: AppAssets.rentalHubCover,
    highlights: [
      'Peer-to-peer item and property listing, browsing, and community feed',
      'Wallet balance overview, transaction tracking, and card management UI',
      'Encrypted token persistence with Flutter Secure Storage and REST API layer',
      'Full Arabic RTL interface with structured loading and failure state handling',
    ],
    techStack: [
      'Flutter',
      'Dart',
      'BLoC / Cubit',
      'REST API',
      'Secure Storage',
      'Arabic RTL',
    ],
  );

  /// Lookup map keyed by lowercase repo name (including legacy aliases).
  static const Map<String, CuratedProjectMeta> byRepoName = {
    'amizan': amizan,
    'personal_expense_tracker': amizan,
    'islamic_app': discoverIslam,
    'discover_islam': discoverIslam,
    'serv5-hub': serv5Hub,
    'serv5_hub': serv5Hub,
    'workwise': workwise,
    'rental_hub': rentalHub,
  };

  /// Excluded repositories that must never be displayed in the portfolio.
  static const Set<String> excludedRepoNames = {
    'cinema_booking',
    'el-hamaky_store',
    'trendora',
    'cosmetics_app',
    'portfolio_',
    'test',
    'alimo8',
  };

  /// Canonical showcase ordering for flagship projects.
  static const List<String> showcaseOrder = [
    'amizan',
    'personal_expense_tracker',
    'islamic_app',
    'discover_islam',
    'serv5-hub',
    'serv5_hub',
    'workwise',
    'rental_hub',
  ];

  /// Curated showcases merged into online results even if not public on GitHub.
  static List<ProjectModel> get standaloneCuratedProjects => [
        discoverIslam.toStandaloneModel(),
        serv5Hub.toStandaloneModel(),
        amizan.toStandaloneModel(),
      ];

  /// Full 5-project offline/error fallback so flagship work always renders even
  /// when GitHub API is unreachable or rate-limited.
  static List<ProjectModel> get localFallbackProjects => [
        amizan.toStandaloneModel(),
        discoverIslam.toStandaloneModel(),
        serv5Hub.toStandaloneModel(),
        workwise.toStandaloneModel(),
        rentalHub.toStandaloneModel(),
      ];

  /// Single source of truth for sorting projects across repository and UI.
  static int priorityOf(ProjectModel project) {
    final key = project.name.toLowerCase().trim();
    final explicitRank = showcaseOrder.indexOf(key);
    if (explicitRank != -1) return explicitRank;

    final hasBothStores =
        project.playStoreUrl != null && project.appStoreUrl != null;
    final hasAnyStore = project.hasStoreLinks;
    if (hasBothStores && project.imageAsset != null) return 100;
    if (hasAnyStore && project.imageAsset != null) return 101;
    if (hasAnyStore) return 102;
    if (project.imageAsset != null) return 103;
    if (project.highlights.isNotEmpty) return 104;
    return 105;
  }
}
