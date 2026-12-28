import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show VoidCallback, kDebugMode;

import 'package:vide/services/auth_interceptor_service.dart';
import 'package:vide/services/token_manager_service.dart';

/// App-wide Dio HTTP client with auth handling.
///
/// Usage:
/// ```dart
/// final client = DioClientService(baseUrl: 'https://api.vide.app');
/// final response = await client.dio.get('/courses');
/// ```
class DioClientService {
  DioClientService({
    required String baseUrl,
    required TokenManagerService tokenManager,
    VoidCallback? onForceLogout,
  }) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _authInterceptor = AuthInterceptorService(
      tokenManager: tokenManager,
      dio: _dio,
      onForceLogout: onForceLogout,
    );

    _dio.interceptors.add(_authInterceptor);
    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          requestHeader: false,
          requestBody: false,
          responseHeader: false,
          responseBody: false,
        ),
      );
    }
  }

  late final Dio _dio;
  late final AuthInterceptorService _authInterceptor;

  /// The raw [Dio] instance – use for direct requests.
  Dio get dio => _dio;

  void setOnForceLogout(VoidCallback callback) {
    _authInterceptor.onForceLogout = callback;
  }

  Future<void> refreshAccessToken() => _authInterceptor.refreshAccessToken();
}
