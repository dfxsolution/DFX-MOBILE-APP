import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../config/env.dart';
import '../storage/token_storage.dart';
import 'api_exception.dart';

// ============================================================================
// API CLIENT — the single transport used by every repository
// ============================================================================
// Responsibilities, in order of execution:
//   1. Prefix the configured base URL and attach the Bearer access token.
//   2. On 401, refresh the session ONCE (single-flight) and replay the request.
//   3. Normalise every failure into an ApiException before it reaches a screen.
//
// Screens and providers never see Dio types.

/// Paths that must never trigger the refresh-and-retry path, because a 401
/// from them means "these credentials are wrong", not "this token is stale".
const _noRetryPaths = <String>{
  '/auth/login',
  '/auth/signup',
  '/auth/refresh',
  '/auth/forgot-password',
  '/auth/reset-password',
};

class ApiClient {
  final Dio _dio;
  final TokenStorage _tokenStorage;

  /// Invoked when the session cannot be recovered (refresh missing/rejected).
  /// The auth provider hooks this to drop the user back to the login screen.
  VoidCallback? onSessionExpired;

  /// Guards against a refresh storm: if N requests 401 concurrently, only the
  /// first performs the refresh and the rest await that same future.
  Future<bool>? _refreshInFlight;

  ApiClient({TokenStorage? tokenStorage, Dio? dio})
      : _tokenStorage = tokenStorage ?? TokenStorage(),
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: Env.apiBaseUrl,
                connectTimeout: Env.connectTimeout,
                receiveTimeout: Env.receiveTimeout,
                contentType: Headers.jsonContentType,
                // Let non-2xx flow into the error interceptor rather than
                // throwing raw, so all mapping happens in one place.
                validateStatus: (status) => status != null && status < 400,
              ),
            ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _onRequest,
        onError: _onError,
      ),
    );

    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          request: false,
          requestHeader: false,
          requestBody: false,
          responseHeader: false,
          // Bodies can contain profile data; log status lines only.
          responseBody: false,
          error: true,
        ),
      );
    }
  }

  Dio get raw => _dio;

  // -- Interceptors ---------------------------------------------------------

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokenStorage.readAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  Future<void> _onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final status = err.response?.statusCode;
    final path = err.requestOptions.path;

    final isRetryable = status == 401 &&
        !_noRetryPaths.any(path.contains) &&
        err.requestOptions.extra['__retried'] != true;

    if (!isRetryable) {
      return handler.next(err);
    }

    final refreshed = await _refreshSession();
    if (!refreshed) {
      await _tokenStorage.clear();
      onSessionExpired?.call();
      return handler.next(err);
    }

    // Replay the original request once, with the new token.
    try {
      final options = err.requestOptions;
      options.extra['__retried'] = true;
      final token = await _tokenStorage.readAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      final response = await _dio.fetch(options);
      return handler.resolve(response);
    } on DioException catch (e) {
      return handler.next(e);
    }
  }

  /// Performs the refresh exactly once even under concurrent 401s.
  Future<bool> _refreshSession() {
    return _refreshInFlight ??= _performRefresh().whenComplete(() {
      _refreshInFlight = null;
    });
  }

  Future<bool> _performRefresh() async {
    final refreshToken = await _tokenStorage.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return false;

    try {
      // A bare Dio deliberately bypasses this class's interceptors so the
      // refresh call itself can never recurse into another refresh.
      final bare = Dio(
        BaseOptions(
          baseUrl: Env.apiBaseUrl,
          connectTimeout: Env.connectTimeout,
          receiveTimeout: Env.receiveTimeout,
          contentType: Headers.jsonContentType,
        ),
      );
      final res = await bare.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
      );

      final data = res.data?['data'] as Map<String, dynamic>?;
      final newAccess = data?['access_token'] as String?;
      final newRefresh = data?['refresh_token'] as String?;
      if (newAccess == null || newRefresh == null) return false;

      await _tokenStorage.saveTokens(
        accessToken: newAccess,
        refreshToken: newRefresh,
      );
      return true;
    } on DioException {
      return false;
    }
  }

  // -- Verbs ----------------------------------------------------------------
  // Each returns the decoded `data` object from the response envelope, since
  // every DFX-Backend endpoint wraps its payload in {success, message, data}.

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
  }) =>
      _send(() => _dio.get<Map<String, dynamic>>(path, queryParameters: query));

  Future<Map<String, dynamic>> post(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
  }) =>
      _send(() => _dio.post<Map<String, dynamic>>(
            path,
            data: body,
            queryParameters: query,
          ));

  Future<Map<String, dynamic>> put(
    String path, {
    Object? body,
  }) =>
      _send(() => _dio.put<Map<String, dynamic>>(path, data: body));

  Future<Map<String, dynamic>> delete(
    String path, {
    Object? body,
  }) =>
      _send(() => _dio.delete<Map<String, dynamic>>(path, data: body));

  /// Like [get], but also returns the envelope's `meta` object — used for
  /// paginated endpoints, where `meta.pagination` is a sibling of `data`,
  /// not nested inside it. Every other verb ignores `meta` since nothing
  /// else in this app has needed it yet.
  Future<(Map<String, dynamic> data, Map<String, dynamic> meta)> getPage(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: query,
      );
      final body = res.data;
      if (body == null) return (const <String, dynamic>{}, const <String, dynamic>{});
      final data = body['data'];
      final meta = body['meta'];
      return (
        data is Map<String, dynamic> ? data : <String, dynamic>{},
        meta is Map<String, dynamic> ? meta : <String, dynamic>{},
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Map<String, dynamic>> _send(
    Future<Response<Map<String, dynamic>>> Function() request,
  ) async {
    try {
      final res = await request();
      final body = res.data;
      if (body == null) return const {};
      final data = body['data'];
      return data is Map<String, dynamic> ? data : <String, dynamic>{};
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
