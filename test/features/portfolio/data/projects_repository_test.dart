import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:portfolio/core/constants/app_assets.dart';
import 'package:portfolio/core/errors/exception.dart';
import 'package:portfolio/core/network/api_consumer.dart';
import 'package:portfolio/features/portfolio/data/repositories/projects_repository.dart';

class _StubApiConsumer implements ApiConsumer {
  _StubApiConsumer({this.responseData, this.error});

  final dynamic responseData;
  final Object? error;

  @override
  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    if (error != null) throw error!;
    return Response<dynamic>(
      data: responseData,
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
  }) async =>
      throw UnimplementedError();

  @override
  Future<Response<dynamic>> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async =>
      throw UnimplementedError();

  @override
  Future<Response<dynamic>> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async =>
      throw UnimplementedError();

  @override
  Future<Response<dynamic>> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async =>
      throw UnimplementedError();
}

void main() {
  group('ProjectsRepositoryImpl', () {
    test('merges GitHub repos with curated metadata and excludes disallowed ones',
        () async {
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

      final repository = ProjectsRepositoryImpl(
        apiConsumer: _StubApiConsumer(responseData: mockResponseList),
      );

      final result = await repository.fetchProjects();
      final projects = result.projects;

      expect(result.isFromLocalFallback, isFalse);
      expect(projects.length, equals(7));
      expect(
        projects.map((p) => p.name).toList(),
        equals([
          'etihad_bus',
          'AMizan',
          'islamic_app',
          'serv5-hub',
          'primo_tv',
          'workwise',
          'rental_hub',
        ]),
      );

      final workwise = projects.firstWhere((p) => p.name == 'workwise');
      expect(workwise.fork, isTrue);
      expect(workwise.description, contains('HR Management Application'));
      expect(workwise.playStoreUrl, isNotNull);
      expect(workwise.imageAsset, equals(AppAssets.workwiseCover));

      for (final excluded in const [
        'test',
        'portfolio_',
        'cinema_booking',
        'el-hamaky_store',
        'trendora',
        'cosmetics_app',
      ]) {
        expect(
          projects.any((p) => p.name.toLowerCase() == excluded),
          isFalse,
        );
      }

      final amizan = projects.firstWhere((p) => p.name == 'AMizan');
      expect(amizan.displayTitle, equals('AMizan'));
      expect(amizan.gallery.length, equals(5));
      expect(amizan.gallery.first.isCover, isTrue);
      expect(amizan.techStack, contains('Drift / SQLite'));

      final islamic = projects.firstWhere((p) => p.name == 'islamic_app');
      expect(islamic.displayTitle, equals('Discover Islam'));
      expect(islamic.appStoreUrl, isNotNull);
      expect(islamic.playStoreUrl, isNotNull);
      expect(islamic.gallery.length, equals(5));

      final serv5 = projects.firstWhere((p) => p.name == 'serv5-hub');
      expect(serv5.displayTitle, equals('Serv5 Hub'));
      expect(serv5.language, equals('Dart'));
      expect(serv5.appStoreUrl, isNotNull);
      expect(serv5.gallery.length, equals(6));

      final etihad = projects.firstWhere((p) => p.name == 'etihad_bus');
      expect(etihad.displayTitle, equals('Etihad Bus'));
      expect(etihad.imageAsset, equals(AppAssets.etihadBusCover));
      expect(etihad.gallery.length, equals(7));
      expect(etihad.gallery.first.isCover, isTrue);
      expect(etihad.gallery[1].isLandscape, isTrue);
      expect(etihad.techStack, containsAll(['Camera QR Scan', 'Bluetooth (BLE)', 'Offline Sync']));

      final primo = projects.firstWhere((p) => p.name == 'primo_tv');
      expect(primo.displayTitle, equals('Primo TV'));
      expect(primo.imageAsset, equals(AppAssets.primoCover));
      expect(primo.gallery.length, equals(5));
      expect(primo.gallery.every((s) => s.isLandscape), isTrue);
    });

    test('falls back to local curated projects when GitHub API throws error',
        () async {
      final repository = ProjectsRepositoryImpl(
        apiConsumer: _StubApiConsumer(
          error: const NetworkException('Unable to connect to the server.'),
        ),
      );

      final result = await repository.fetchProjects();

      expect(result.isFromLocalFallback, isTrue);
      expect(result.projects.length, equals(7));
      expect(
        result.projects.map((p) => p.displayTitle).toList(),
        equals([
          'Etihad Bus',
          'AMizan',
          'Discover Islam',
          'Serv5 Hub',
          'Primo TV',
          'WorkWise',
          'Rental Hub',
        ]),
      );
    });

    test('falls back to local curated projects on unexpected response format',
        () async {
      final repository = ProjectsRepositoryImpl(
        apiConsumer: _StubApiConsumer(
          responseData: const {'message': 'API rate limit exceeded'},
        ),
      );

      final result = await repository.fetchProjects();

      expect(result.isFromLocalFallback, isTrue);
      expect(result.projects.length, equals(7));
    });
  });
}
