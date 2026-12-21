import 'package:portfolio/core/errors/exception.dart';
import 'package:portfolio/core/network/api_consumer.dart';
import 'package:portfolio/core/network/endpoints/api_endpoints.dart';
import '../models/project_model.dart';

class _CuratedProjectMeta {
  final String displayTitle;
  final String category;
  final String description;
  final String? playStoreUrl;
  final String? imageAsset;
  final List<String> highlights;
  final List<String> techStack;

  const _CuratedProjectMeta({
    required this.displayTitle,
    required this.category,
    required this.description,
    this.playStoreUrl,
    this.imageAsset,
    this.highlights = const [],
    this.techStack = const [],
  });
}

const Map<String, _CuratedProjectMeta> _curatedMeta = {
  'workwise': _CuratedProjectMeta(
    displayTitle: 'WorkWise',
    category: 'Enterprise HR App',
    description:
        'HR Management Application: Authentication, attendance, leave management, performance tracking, and AI assistant. Includes location-based attendance, Dio token refresh, FCM/local notifications, Clean Architecture, BLoC/Cubit, and GoRouter.',
    playStoreUrl:
        'https://play.google.com/store/apps/details?id=com.alimohamed.workwise',
    imageAsset: 'assets/workwise.jpg',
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
    imageAsset: 'assets/rental_hub.png',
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
  'trendora': _CuratedProjectMeta(
    displayTitle: 'Trendora',
    category: 'E-Commerce App',
    description:
        'E-Commerce Application: Product browsing, category filtering, shopping cart using Cubit, Dio, and feature-based architecture.',
    highlights: [
      'Modular feature-based codebase separating catalog, filters, and cart flows',
      'Reactive category filtering and real-time shopping cart state via Cubit',
      'Typed Dio networking layer with unified error handling and pagination support',
    ],
    techStack: [
      'Flutter',
      'Cubit',
      'Dio',
      'REST API',
      'Feature-Based',
    ],
  ),
  'cosmetics_app': _CuratedProjectMeta(
    displayTitle: 'Cosmetics App',
    category: 'Store & Delivery',
    description:
        'Store and Delivery Application: Shopping and checkout, Google Maps pickup/delivery, Dio, and BLoC.',
    highlights: [
      'End-to-end storefront browsing, cart management, and checkout workflow',
      'Interactive Google Maps integration for pickup and delivery address selection',
      'Predictable BLoC state transitions backed by Dio API integration',
    ],
    techStack: [
      'Flutter',
      'BLoC',
      'Google Maps',
      'Dio',
      'REST API',
    ],
  ),
};

class ProjectsRepository {
  final ApiConsumer apiConsumer;

  /// Excluded repositories that must never be displayed in the portfolio.
  /// Matched case-insensitively using repository name.
  static const Set<String> _excludedRepoNames = {
    'cinema_booking',
    'el-hamaky_store',
    'portfolio_',
    'test',
    'alimo8',
  };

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
                  playStoreUrl: meta.playStoreUrl,
                  imageAsset: meta.imageAsset,
                  category: meta.category,
                  displayTitle: meta.displayTitle,
                  highlights: meta.highlights,
                  techStack: meta.techStack,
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

        final curatedProjects = relevantProjects
            .where((p) => _curatedMeta.containsKey(p.name.toLowerCase()))
            .toList();
        final otherRelevant = relevantProjects
            .where((p) => !_curatedMeta.containsKey(p.name.toLowerCase()))
            .toList();

        const maxDisplayLimit = 6;
        final availableSlots = maxDisplayLimit - curatedProjects.length;
        final selectedOthers = otherRelevant
            .take(availableSlots > 0 ? availableSlots : 0)
            .toSet();

        return relevantProjects
            .where(
              (p) => curatedProjects.contains(p) || selectedOthers.contains(p),
            )
            .take(maxDisplayLimit)
            .toList();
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
