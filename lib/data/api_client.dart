import 'package:dio/dio.dart';

import 'api_exception.dart';
import 'auth_interceptor.dart';
import 'token_store.dart';

/// Thin typed wrapper over Dio: base URL, locale/timezone headers, auth, and [ApiException] errors.
class ApiClient {
  ApiClient({
    required String baseUrl,
    required this.tokens,
    String Function()? locale,
    String? Function()? timezone,
    void Function()? onSessionEnded,
    HttpClientAdapter? adapter,
  }) : dio = Dio(_options(baseUrl)) {
    final refreshDio = Dio(_options(baseUrl));
    if (adapter != null) {
      dio.httpClientAdapter = adapter;
      refreshDio.httpClientAdapter = adapter;
    }
    dio.interceptors.add(InterceptorsWrapper(onRequest: (o, h) {
      final l = locale?.call();
      final tz = timezone?.call();
      if (l != null) o.headers['Accept-Language'] = l;
      if (tz != null) o.headers['X-Timezone'] = tz;
      h.next(o);
    }));
    auth = AuthInterceptor(dio: dio, refreshDio: refreshDio, store: tokens, onSessionEnded: onSessionEnded);
    dio.interceptors.add(auth);
  }

  final Dio dio;
  final TokenStore tokens;
  late final AuthInterceptor auth;

  static BaseOptions _options(String baseUrl) => BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Accept': 'application/json'},
        responseType: ResponseType.json,
      );

  Future<T> get<T>(String path, {Map<String, dynamic>? query, Options? options}) => _send<T>(() => dio.get<T>(path, queryParameters: _clean(query), options: options));
  Future<T> post<T>(String path, {Object? body, Map<String, dynamic>? query, String? idempotencyKey}) =>
      _send<T>(() => dio.post<T>(path, data: body, queryParameters: _clean(query), options: _idem(idempotencyKey)));
  Future<T> put<T>(String path, {Object? body, String? idempotencyKey}) => _send<T>(() => dio.put<T>(path, data: body, options: _idem(idempotencyKey)));
  Future<T> patch<T>(String path, {Object? body}) => _send<T>(() => dio.patch<T>(path, data: body));
  Future<T> delete<T>(String path, {Object? body}) => _send<T>(() => dio.delete<T>(path, data: body));

  /// Calls that must not carry or refresh a token (sign-in, refresh, logout).
  Future<T> postPublic<T>(String path, {Object? body}) => _send<T>(() => dio.post<T>(path, data: body, options: Options(extra: {AuthInterceptor.skipAuth: true})));

  static Options? _idem(String? key) => key == null ? null : Options(headers: {'Idempotency-Key': key});

  static Map<String, dynamic>? _clean(Map<String, dynamic>? q) => q == null ? null : {for (final e in q.entries) if (e.value != null && e.value != '') e.key: e.value};

  Future<T> _send<T>(Future<Response<T>> Function() call) async {
    try {
      return (await call()).data as T;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
