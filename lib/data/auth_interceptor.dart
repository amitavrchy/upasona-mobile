import 'dart:async';

import 'package:dio/dio.dart';

import 'token_store.dart';

/// Adds the bearer token, refreshes it (single flight, rotation-safe) before expiry or after a 401,
/// and retries the request once. When the refresh token is rejected the session ends.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this.dio, required this.refreshDio, required this.store, this.onSessionEnded});

  /// The client whose requests are retried.
  final Dio dio;

  /// A bare client (no interceptors) used only for /auth/refresh.
  final Dio refreshDio;
  final TokenStore store;
  final void Function()? onSessionEnded;

  Future<TokenPair?>? _refreshing;
  static const _retried = 'auth_retried';
  static const skipAuth = 'skip_auth';

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (options.extra[skipAuth] == true) return handler.next(options);
    var tokens = await store.read();
    if (tokens != null && tokens.expiresSoon()) tokens = await refresh(tokens.refreshToken);
    if (tokens != null) options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final req = err.requestOptions;
    if (err.response?.statusCode != 401 || req.extra[_retried] == true || req.extra[skipAuth] == true) return handler.next(err);
    final current = await store.read();
    if (current == null) return handler.next(err);
    // Another request may already have rotated the pair while this one was in flight.
    final sent = req.headers['Authorization'];
    final fresh = sent != 'Bearer ${current.accessToken}' ? current : await refresh(current.refreshToken);
    if (fresh == null) return handler.next(err);
    try {
      req.extra[_retried] = true;
      req.headers['Authorization'] = 'Bearer ${fresh.accessToken}';
      handler.resolve(await dio.fetch<dynamic>(req));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  /// Exchanges [refreshToken] once even when many requests ask at the same time.
  Future<TokenPair?> refresh(String refreshToken) {
    return _refreshing ??= _doRefresh(refreshToken).whenComplete(() => _refreshing = null);
  }

  Future<TokenPair?> _doRefresh(String refreshToken) async {
    try {
      final res = await refreshDio.post<Map<String, dynamic>>('/auth/refresh', data: {'refreshToken': refreshToken});
      final pair = TokenPair.fromJson(res.data!);
      await store.write(pair);
      return pair;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      // Only a definite rejection ends the session; network trouble keeps the tokens for later.
      if (status == 400 || status == 401 || status == 403) {
        await store.clear();
        onSessionEnded?.call();
      }
      return null;
    }
  }
}
