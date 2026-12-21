import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:portfolio/core/storage/local_storage.dart';

class DioInterceptors extends Interceptor {
  DioInterceptors({
    this.getToken,
    required this.localStorage,
    required this.baseUrl,
  });

  final Future<String?> Function()? getToken;
  final LocalStorage localStorage;
  final String baseUrl;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final token = await getToken?.call();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }

      options.headers['Accept-Language'] = localStorage.getLocale();
    } catch (e) {
      debugPrint('[NETWORK][REQUEST][ERROR] $e');
    }
    super.onRequest(options, handler);
  }
}
