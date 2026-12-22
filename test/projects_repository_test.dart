import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/network/api_consumer.dart';
import 'package:portfolio/features/portfolio/data/repositories/projects_repository.dart';

class MockApiConsumer implements ApiConsumer {
  final dynamic mockData;

  MockApiConsumer(this.mockData);

  @override
  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return Response(
      data: mockData,
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
    );
  }

  @override
  Future<Response<dynamic>> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async => throw UnimplementedError();

  @override
  Future<Response<dynamic>> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async => throw UnimplementedError();

  @override
  Future<Response<dynamic>> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async => throw UnimplementedError();

  @override
  Future<Response<dynamic>> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async => throw UnimplementedError();
}

void main() {
  test('fetchProjects includes relevant forks and curated projects with descriptions', () async {
    final mockResponseList = [
      {
        'name': 'workwise',
        'description': null,
        'language': 'Dart',
        'html_url': 'https://github.com/AliMoo-space/workwise',
        'fork': true,
      },
      {
        'name': 'cinema_booking',
        'description': null,
        'language': 'Dart',
        'html_url': 'https://github.com/AliMoo-space/cinema_booking',
        'fork': false,
      },
      {
        'name': 'El-Hamaky_store',
        'description': null,
        'language': 'Dart',
        'html_url': 'https://github.com/AliMoo-space/El-Hamaky_store',
        'fork': false,
      },
      {
        'name': 'test',
        'description': null,
        'language': null,
        'html_url': 'https://github.com/AliMoo-space/test',
        'fork': false,
      },
      {
        'name': 'rental_hub',
        'description': null,
        'language': 'Dart',
        'html_url': 'https://github.com/AliMoo-space/rental_hub',
        'fork': false,
      },
      {
        'name': 'portfolio_',
        'description': null,
        'language': 'JavaScript',
        'html_url': 'https://github.com/AliMoo-space/portfolio_',
        'fork': false,
      },
      {
        'name': 'cosmetics_app',
        'description': null,
        'language': 'Dart',
        'html_url': 'https://github.com/AliMoo-space/cosmetics_app',
        'fork': false,
      },
      {
        'name': 'AMizan',
        'description': null,
        'language': 'Dart',
        'html_url': 'https://github.com/AliMoo-space/AMizan',
        'fork': false,
      },
      {
        'name': 'serv5-hub',
        'description': null,
        'language': null,
        'html_url': 'https://github.com/AliMoo-space/serv5-hub',
        'fork': false,
      },
      {
        'name': 'Trendora',
        'description': null,
        'language': 'Dart',
        'html_url': 'https://github.com/AliMoo-space/Trendora',
        'fork': false,
      },
    ];

    final repository = ProjectsRepository(
      apiConsumer: MockApiConsumer(mockResponseList),
    );

    final projects = await repository.fetchProjects();

    // Verification 1: Exact 5 curated flagship projects in showcase order
    expect(projects.length, equals(5));
    expect(
      projects.map((p) => p.name).toList(),
      equals([
        'AMizan',
        'islamic_app',
        'serv5-hub',
        'workwise',
        'rental_hub',
      ]),
    );

    // Verification 2: Relevant forked project 'workwise' is NOT filtered out
    final workwise = projects.firstWhere((p) => p.name == 'workwise');
    expect(workwise.fork, isTrue);
    expect(workwise.description, contains('HR Management Application'));
    expect(workwise.playStoreUrl, isNotNull);
    expect(workwise.imageAsset, equals('assets/workwise.webp'));

    // Verification 3: Irrelevant 'test' and 'portfolio_' are excluded
    expect(projects.any((p) => p.name == 'test'), isFalse);
    expect(projects.any((p) => p.name == 'portfolio_'), isFalse);

    // Verification 4: cinema_booking, El-Hamaky_store, Trendora, and cosmetics_app are strictly excluded
    expect(projects.any((p) => p.name.toLowerCase() == 'cinema_booking'), isFalse);
    expect(projects.any((p) => p.name.toLowerCase() == 'el-hamaky_store'), isFalse);
    expect(projects.any((p) => p.name.toLowerCase() == 'trendora'), isFalse);
    expect(projects.any((p) => p.name.toLowerCase() == 'cosmetics_app'), isFalse);

    // Verification 5: Curated projects are present with their descriptions and assets
    final rental = projects.firstWhere((p) => p.name == 'rental_hub');
    expect(rental.description, contains('Community Sharing Platform'));
    expect(rental.imageAsset, equals('assets/rental_hub.webp'));

    final amizan = projects.firstWhere(
      (p) => p.name == 'AMizan',
    );
    expect(amizan.displayTitle, equals('AMizan'));
    expect(amizan.category, equals('Personal Finance App'));
    expect(amizan.htmlUrl, equals('https://github.com/AliMoo-space/AMizan'));
    expect(amizan.imageAsset, equals('assets/amizan_cover.webp'));
    expect(amizan.galleryAssets.length, equals(5));
    expect(amizan.techStack, contains('Drift / SQLite'));

    final islamic = projects.firstWhere((p) => p.name == 'islamic_app');
    expect(islamic.displayTitle, equals('Discover Islam'));
    expect(islamic.category, equals('Islamic Learning App'));
    expect(
      islamic.appStoreUrl,
      equals('https://apps.apple.com/eg/app/discover-islam/id6844071323?l=ar'),
    );
    expect(
      islamic.playStoreUrl,
      equals(
        'https://play.google.com/store/apps/details?id=com.app.islamicappp&hl=ar',
      ),
    );
    expect(islamic.imageAsset, equals('assets/discover_islam_cover.webp'));
    expect(islamic.galleryAssets.length, equals(5));

    final serv5 = projects.firstWhere((p) => p.name == 'serv5-hub');
    expect(serv5.displayTitle, equals('Serv5 Hub'));
    expect(serv5.category, equals('Workforce & HR Platform'));
    expect(serv5.language, equals('Dart'));
    expect(serv5.htmlUrl, equals('https://github.com/AliMoo-space/serv5-hub'));
    expect(
      serv5.appStoreUrl,
      equals('https://apps.apple.com/eg/app/serv5-hub/id6846438142?l=ar'),
    );
    expect(serv5.imageAsset, equals('assets/serv5_hub_cover.webp'));
    expect(serv5.galleryAssets.length, equals(6));
  });
}
