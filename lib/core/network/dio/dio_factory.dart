import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:portfolio/core/constants/app_constants.dart';
import 'package:portfolio/core/utils/app_environment.dart';

class DioFactory {
  const DioFactory({this.baseUrl = AppConstants.githubApiBaseUrl});

  final String baseUrl;

  Dio create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: AppConstants.networkTimeout,
        receiveTimeout: AppConstants.networkTimeout,
        sendTimeout: AppConstants.networkTimeout,
        headers: const {
          'Accept': 'application/vnd.github+json',
        },
      ),
    );

    if (kDebugMode && !AppEnvironment.isTest) {
      dio.interceptors.add(
        LogInterceptor(
          requestHeader: false,
          responseHeader: false,
          responseBody: false,
          logPrint: (object) => debugPrint(object.toString()),
        ),
      );
    }

    return dio;
  }
}
