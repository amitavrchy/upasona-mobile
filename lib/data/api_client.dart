import 'package:dio/dio.dart';

import 'api_exception.dart';
import 'auth_interceptor.dart';
import 'cache/connection.dart';
import 'cache/response_cache.dart';
import 'token_store.dart';

/// An answer, and when it was saved if it is a copy from the phone (null = just fetched).
typedef Fetched<T> = ({T data, DateTime? savedAt});

/// Thin typed wrapper over Dio: base URL, locale/timezone headers, auth, and [ApiException] errors.
/// With a [cache], every GET keeps its last good answer and gives it back when the server
/// cannot be reached.
class ApiClient {
  ApiClient({
    required String baseUrl,
    required this.tokens,
    String Function()? locale,
    String? Function()? timezone,
    String? Function()? tenant,
    void Function()? onSessionEnded,
    HttpClientAdapter? adapter,
    this.cache,
    Connection? connection,
  })  : connection = connection ?? Connection(),
        _locale = locale,
        _tenant = tenant,
        dio = Dio(_options(baseUrl)) {
    final refreshDio = Dio(_options(baseUrl));
    if (adapter != null) {
      dio.httpClientAdapter = adapter;
      refreshDio.httpClientAdapter = adapter;
    }
    // The organisation (tenant app) goes on every call, token refreshes included: the server
    // keeps each organisation's accounts and data apart and routes by this header.
    void addTenant(RequestOptions o) {
      final t = tenant?.call();
      if (t != null && t.isNotEmpty) o.headers['X-Tenant'] = t;
    }

    dio.interceptors.add(InterceptorsWrapper(onRequest: (o, h) {
      final l = locale?.call();
      final tz = timezone?.call();
      if (l != null) o.headers['Accept-Language'] = l;
      if (tz != null) o.headers['X-Timezone'] = tz;
      addTenant(o);
      h.next(o);
    }));
    refreshDio.interceptors.add(InterceptorsWrapper(onRequest: (o, h) {
      addTenant(o);
      h.next(o);
    }));
    auth = AuthInterceptor(dio: dio, refreshDio: refreshDio, store: tokens, onSessionEnded: onSessionEnded);
    dio.interceptors.add(auth);
    dio.interceptors.add(InterceptorsWrapper(
      onResponse: (r, h) {
        if (_fromServer(r)) this.connection.reached();
        h.next(r);
      },
      onError: (e, h) {
        _noteFailure(e);
        h.next(e);
      },
    ));
  }

  final Dio dio;
  final TokenStore tokens;
  final ResponseCache? cache;
  final Connection connection;
  final String Function()? _locale;
  final String? Function()? _tenant;
  late final AuthInterceptor auth;

  static BaseOptions _options(String baseUrl) => BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Accept': 'application/json'},
        responseType: ResponseType.json,
      );

  /// GET, answered with the saved copy when there is no internet.
  Future<T> get<T>(String path, {Map<String, dynamic>? query, Options? options, String? savedAs}) async =>
      (await fetch<T>(path, query: query, options: options, savedAs: savedAs)).data;

  /// GET that also tells whether the answer is a saved copy. [savedAs] names the copy when the
  /// query changes by itself every day (e.g. "the last 20 weeks").
  Future<Fetched<T>> fetch<T>(String path, {Map<String, dynamic>? query, Options? options, String? savedAs}) async {
    final cache = this.cache;
    final q = _clean(query);
    if (cache == null || options != null || !canSaveResponse(path)) {
      return (data: await _send<T>(() => dio.get<T>(path, queryParameters: q, options: options ?? _quick)), savedAt: null);
    }
    final signedIn = await tokens.read() != null;
    final key = _key(path, signedIn, query: q, savedAs: savedAs);
    // Known to be offline: don't make people wait for a call that will fail.
    if (connection.offline) {
      final hit = await _saved<T>(key);
      if (hit != null) {
        connection.check();
        return hit;
      }
    }
    final generation = cache.generation;
    try {
      final r = await dio.get<dynamic>(path, queryParameters: q, options: _quick);
      final data = r.data;
      // A Wi-Fi sign-in page answers every address with its own HTML.
      if (data is! T || (data != null && !_fromServer(r))) {
        connection.check();
        throw const ApiException(0, 'No connection');
      }
      // Only what was asked for as this account (a failed token refresh sends the call without one).
      if (signedIn == r.requestOptions.headers.containsKey('Authorization')) {
        cache.write(key, data, generation: generation).ignore();
      }
      return (data: data, savedAt: null);
    } catch (e) {
      final err = e is DioException ? ApiException.fromDio(e) : e;
      if (err is! ApiException) rethrow;
      if (err.isNetwork || _gateway.contains(err.statusCode)) {
        final hit = await _saved<T>(key);
        if (hit != null) return hit;
      } else if (err.isForbidden || err.isNotFound || err.statusCode == 410) {
        // Taken away or removed: don't bring it back offline.
        cache.remove(key).ignore();
      }
      throw err;
    }
  }

  String _key(String path, bool signedIn, {Map<String, dynamic>? query, String? savedAs}) =>
      responseKey(scope: '${_tenant?.call() ?? ''}:${signedIn ? 'account' : 'guest'}', locale: _locale?.call() ?? '', path: path, query: query, savedAs: savedAs);

  /// Whether a GET without a query already has a saved copy.
  Future<bool> isSaved(String path) async => await cache?.read(_key(path, await tokens.read() != null)) != null;

  Future<Fetched<T>?> _saved<T>(String key) async {
    final hit = await cache!.read(key);
    final data = hit?.data;
    return hit != null && data is T ? (data: data, savedAt: hit.at) : null;
  }

  /// Asks the server whether it is there; [connection] hears the answer.
  Future<bool> ping() async {
    try {
      final r = await dio.get<dynamic>('/health', options: Options(connectTimeout: const Duration(seconds: 5), receiveTimeout: const Duration(seconds: 5), extra: {AuthInterceptor.skipAuth: true}));
      if (_fromServer(r)) return true;
    } on DioException catch (e) {
      final r = e.response;
      // Any answer of its own, even "not found", means the server is up.
      if (r != null && (r.statusCode ?? 500) < 500 && _fromServer(r)) return true;
    }
    connection.lost();
    return false;
  }

  static const _gateway = {502, 503, 504};
  static final _quick = Options(connectTimeout: const Duration(seconds: 8));

  static bool _fromServer(Response<dynamic> r) => r.data == null || r.data == '' || (r.headers.value(Headers.contentTypeHeader) ?? '').contains('json');

  void _noteFailure(DioException e) {
    final r = e.response;
    if (r != null) {
      if (_gateway.contains(r.statusCode)) {
        connection.check();
      } else if (_fromServer(r)) {
        connection.reached();
      }
      return;
    }
    switch (e.type) {
      case DioExceptionType.cancel:
        return;
      case DioExceptionType.receiveTimeout || DioExceptionType.sendTimeout:
        connection.check();
      default:
        connection.lost();
    }
  }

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
