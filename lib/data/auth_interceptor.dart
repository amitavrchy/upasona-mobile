import 'dart:async';

import 'package:dio/dio.dart';

import 'token_store.dart';

/// Adds the bearer token, refreshes it (single flight, rotation-safe) before expiry or after a 401,
/// and retries the request once. Only a rejected refresh token (401/403) ends the session;
/// network trouble or a server error during refresh keeps the tokens for the next try.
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
    if (tokens != null && tokens.expiresSoon()) {
      try {
        tokens = await refresh(tokens.refreshToken);
      } on DioException {
        // Offline: send the current token; the server decides and a 401 retries the refresh.
      }
    }
    if (tokens != null && tokens.accessToken.isNotEmpty) options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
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
    final TokenPair? fresh;
    if (current.accessToken.isNotEmpty && sent != 'Bearer ${current.accessToken}') {
      fresh = current;
    } else {
      try {
        fresh = await refresh(current.refreshToken);
      } on DioException catch (e) {
        // Not a rejection: report the refresh failure (offline / 5xx), not a 401, so the user stays signed in.
        return handler.next(DioException(requestOptions: req, response: e.response, type: e.type, error: e.error, message: e.message));
      }
    }
    if (fresh == null) return handler.next(err);
    try {
      req.extra[_retried] = true;
      req.headers['Authorization'] = 'Bearer ${fresh.accessToken}';
      handler.resolve(await dio.fetch<dynamic>(req));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  /// Refreshes now when the stored access token is missing or about to expire (app start / resume).
  /// Returns the current pair, or null when signed out. Throws [DioException] when offline.
  Future<TokenPair?> ensureFresh() async {
    final tokens = await store.read();
    if (tokens == null || !tokens.expiresSoon()) return tokens;
    return refresh(tokens.refreshToken);
  }

  /// Exchanges [refreshToken] once even when many requests ask at the same time.
  /// Returns null when the refresh token was rejected (the session ended); throws [DioException]
  /// on transient failures (no connection, timeout, 5xx) and keeps the stored tokens.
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
      if (status != 401 && status != 403) rethrow;
      // Our token may have been rotated by a parallel refresh in another isolate; only end the
      // session when the stored token is still the one that was rejected.
      final stored = await store.read();
      if (stored != null && stored.refreshToken != refreshToken) return stored;
      await store.clear();
      onSessionEnded?.call();
      return null;
    }
  }
}
