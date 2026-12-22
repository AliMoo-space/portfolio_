import 'package:portfolio/core/errors/exception.dart';
import 'package:portfolio/core/network/api_consumer.dart';
import 'package:portfolio/core/network/endpoints/api_endpoints.dart';
import '../models/project_model.dart';

class _CuratedProjectMeta {
  final String displayTitle;
  final String category;
  final String description;
  final String? playStoreUrl;
  final String? appStoreUrl;
  final String? imageAsset;
  final List<String> highlights;
  final List<String> techStack;
  final List<String> galleryAssets;

  const _CuratedProjectMeta({
    required this.displayTitle,
    required this.category,
    required this.description,
    this.playStoreUrl,
    this.appStoreUrl,
    this.imageAsset,
    this.highlights = const [],
    this.techStack = const [],
    this.galleryAssets = const [],
  });
}

const _discoverIslamMeta = _CuratedProjectMeta(
  displayTitle: 'Discover Islam',
  category: 'Islamic Learning App',
  description:
      'Islam.app — Step-by-step Islamic learning & companion app published on App Store and Google Play. Includes a respectful AI smart assistant for Q&A, full Holy Quran with translations, offline reading, audio recitations & bookmarks, plus a 10-lesson New Muslim Journey.',
  appStoreUrl:
      'https://apps.apple.com/eg/app/discover-islam/id6844071323?l=ar',
  playStoreUrl:
      'https://play.google.com/store/apps/details?id=com.app.islamicappp&hl=ar',
  imageAsset: 'assets/discover_islam_cover.webp',
  galleryAssets: [
    'assets/discover_islam_cover.webp',
    'assets/discover_islam/home.webp',
    'assets/discover_islam/ai_assistant.webp',
    'assets/discover_islam/quran.webp',
    'assets/discover_islam/journey.webp',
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

const _serv5HubMeta = _CuratedProjectMeta(
  displayTitle: 'Serv5 Hub',
  category: 'Workforce & HR Platform',
  description:
      'Enterprise Workforce & HR Management app published on the App Store. Unifies GPS-verified attendance check-in/out, real-time shift timers, attendance history & analytics, leave/permission requests, priority task tracking, and Arabic/English dark & light themes.',
  appStoreUrl: 'https://apps.apple.com/eg/app/serv5-hub/id6846438142?l=ar',
  imageAsset: 'assets/serv5_hub_cover.webp',
  galleryAssets: [
    'assets/serv5_hub_cover.webp',
    'assets/serv5_hub/home.webp',
    'assets/serv5_hub/attendance_details.webp',
    'assets/serv5_hub/attendance_history.webp',
    'assets/serv5_hub/tasks.webp',
    'assets/serv5_hub/login.webp',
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

const _amizanMeta = _CuratedProjectMeta(
  displayTitle: 'AMizan',
  category: 'Personal Finance App',
  description:
      'Offline-First Personal Finance & Freelance Projects Tracker: Manual salary/financial periods that preserve real balance, daily expense & income tracking, fl_chart analytics, isolated client project vaults (receivables & team payouts), budgets, savings goals, recurring rules, JSON backup/restore, Arabic CSV export, and biometric lock.',
  imageAsset: 'assets/amizan_cover.webp',
  galleryAssets: [
    'assets/amizan_cover.webp',
    'assets/amizan/home.webp',
    'assets/amizan/analytics.webp',
    'assets/amizan/projects.webp',
    'assets/amizan/add_transaction.webp',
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

const Map<String, _CuratedProjectMeta> _curatedMeta = {
  'serv5-hub': _serv5HubMeta,
  'serv5_hub': _serv5HubMeta,
  'amizan': _amizanMeta,
  'personal_expense_tracker': _amizanMeta,
  'workwise': _CuratedProjectMeta(
    displayTitle: 'WorkWise',
    category: 'Enterprise HR App',
    description:
        'HR Management Application: Authentication, attendance, leave management, performance tracking, and AI assistant. Includes location-based attendance, Dio token refresh, FCM/local notifications, Clean Architecture, BLoC/Cubit, and GoRouter.',
    playStoreUrl:
        'https://play.google.com/store/apps/details?id=com.alimohamed.workwise',
    imageAsset: 'assets/workwise.webp',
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
  ),
  'rental_hub': _CuratedProjectMeta(
    displayTitle: 'Rental Hub',
    category: 'Sharing Platform',
    description:
        'Community Sharing Platform: Peer-to-peer item/property rental, REST API integration, secure token storage, and loading/error handling.',
    imageAsset: 'assets/rental_hub.webp',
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
  ),
  'islamic_app': _discoverIslamMeta,
  'discover_islam': _discoverIslamMeta,
};

/// Curated showcase projects that are included even if not yet published as a
/// public GitHub repository (automatically merged if a matching repo appears).
final List<ProjectModel> _standaloneCuratedProjects = [
  ProjectModel(
    name: 'islamic_app',
    displayTitle: _discoverIslamMeta.displayTitle,
    category: _discoverIslamMeta.category,
    description: _discoverIslamMeta.description,
    language: 'Dart',
    htmlUrl: '',
    fork: false,
    appStoreUrl: _discoverIslamMeta.appStoreUrl,
    playStoreUrl: _discoverIslamMeta.playStoreUrl,
    imageAsset: _discoverIslamMeta.imageAsset,
    galleryAssets: _discoverIslamMeta.galleryAssets,
    highlights: _discoverIslamMeta.highlights,
    techStack: _discoverIslamMeta.techStack,
  ),
  ProjectModel(
    name: 'serv5-hub',
    displayTitle: _serv5HubMeta.displayTitle,
    category: _serv5HubMeta.category,
    description: _serv5HubMeta.description,
    language: 'Dart',
    htmlUrl: 'https://github.com/AliMoo-space/serv5-hub',
    fork: false,
    appStoreUrl: _serv5HubMeta.appStoreUrl,
    playStoreUrl: _serv5HubMeta.playStoreUrl,
    imageAsset: _serv5HubMeta.imageAsset,
    galleryAssets: _serv5HubMeta.galleryAssets,
    highlights: _serv5HubMeta.highlights,
    techStack: _serv5HubMeta.techStack,
  ),
  ProjectModel(
    name: 'AMizan',
    displayTitle: _amizanMeta.displayTitle,
    category: _amizanMeta.category,
    description: _amizanMeta.description,
    language: 'Dart',
    htmlUrl: 'https://github.com/AliMoo-space/AMizan',
    fork: false,
    appStoreUrl: _amizanMeta.appStoreUrl,
    playStoreUrl: _amizanMeta.playStoreUrl,
    imageAsset: _amizanMeta.imageAsset,
    galleryAssets: _amizanMeta.galleryAssets,
    highlights: _amizanMeta.highlights,
    techStack: _amizanMeta.techStack,
  ),
];

class ProjectsRepository {
  final ApiConsumer apiConsumer;

  /// Excluded repositories that must never be displayed in the portfolio.
  /// Matched case-insensitively using repository name.
  static const Set<String> _excludedRepoNames = {
    'cinema_booking',
    'el-hamaky_store',
    'trendora',
    'cosmetics_app',
    'portfolio_',
    'test',
    'alimo8',
  };

  /// Explicit curated showcase order for flagship projects.
  static const List<String> _curatedOrder = [
    'amizan',
    'personal_expense_tracker',
    'islamic_app',
    'discover_islam',
    'serv5-hub',
    'serv5_hub',
    'workwise',
    'rental_hub',
  ];

  ProjectsRepository({required this.apiConsumer});

  Future<List<ProjectModel>> fetchProjects() async {
    try {
      final response = await apiConsumer.get(ApiEndpoints.githubUserRepos);
      final data = response.data;
      if (data is List) {
        final parsedProjects = data
            .whereType<Map<String, dynamic>>()
            .map((json) {
              final rawModel = ProjectModel.fromJson(json);
              final meta = _curatedMeta[rawModel.name.toLowerCase().trim()];
              if (meta != null) {
                return rawModel.copyWith(
                  description: rawModel.description.isNotEmpty
                      ? rawModel.description
                      : meta.description,
                  language: rawModel.language ?? 'Dart',
                  playStoreUrl: meta.playStoreUrl,
                  appStoreUrl: meta.appStoreUrl,
                  imageAsset: meta.imageAsset,
                  category: meta.category,
                  displayTitle: meta.displayTitle,
                  highlights: meta.highlights,
                  techStack: meta.techStack,
                  galleryAssets: meta.galleryAssets,
                );
              }
              return rawModel;
            })
            .toList();

        // Filtering: exclude explicitly disallowed repos and repos without language.
        final relevantProjects = parsedProjects.where((project) {
          final nameLower = project.name.toLowerCase().trim();

          if (_excludedRepoNames.contains(nameLower)) {
            return false;
          }

          final isCurated = _curatedMeta.containsKey(nameLower);
          if (isCurated) return true;

          if (project.language == null) {
            return false;
          }
          return true;
        }).toList();

        // Fix: Deduplicate standalone fallbacks by both repo name and displayTitle
        // so renamed repos (e.g. personal_expense_tracker -> AMizan) never disappear or duplicate.
        final existingNames = relevantProjects
            .map((p) => p.name.toLowerCase().trim())
            .toSet();
        final existingTitles = relevantProjects
            .map((p) => (p.displayTitle ?? p.name).toLowerCase().trim())
            .toSet();
        final missingStandalone = _standaloneCuratedProjects.where((p) {
          final nameKey = p.name.toLowerCase().trim();
          final titleKey = (p.displayTitle ?? p.name).toLowerCase().trim();
          return !existingNames.contains(nameKey) &&
              !existingTitles.contains(titleKey);
        }).toList();

        final combinedRelevant = [...relevantProjects, ...missingStandalone];

        final curatedProjects = combinedRelevant
            .where((p) => _curatedMeta.containsKey(p.name.toLowerCase()))
            .toList()
          ..sort((a, b) {
            final idxA = _curatedOrder.indexOf(a.name.toLowerCase().trim());
            final idxB = _curatedOrder.indexOf(b.name.toLowerCase().trim());
            final rankA = idxA == -1 ? _curatedOrder.length : idxA;
            final rankB = idxB == -1 ? _curatedOrder.length : idxB;
            return rankA.compareTo(rankB);
          });

        if (curatedProjects.isNotEmpty) {
          return curatedProjects;
        }

        return combinedRelevant.take(6).toList();
      } else {
        throw const ServerException(
          'Unexpected response format from GitHub API.',
        );
      }
    } catch (e) {
      rethrow;
    }
  }
}
