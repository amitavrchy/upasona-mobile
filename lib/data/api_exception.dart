import 'package:dio/dio.dart';

/// One error type for every API failure. [statusCode] is 0 when the network is down.
class ApiException implements Exception {
  const ApiException(this.statusCode, this.message, {this.errorCode, this.details, this.retryAfter});

  final int statusCode;
  final String message;
  final String? errorCode;
  final Object? details;
  final Duration? retryAfter;

  bool get isNetwork => statusCode == 0;
  bool get isAuth => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;
  bool get isRateLimited => statusCode == 429;
  bool get isServer => statusCode >= 500;

  /// Validation errors arrive as a list of messages; others as one string.
  static String messageOf(Object? body, int status) {
    if (body is Map) {
      final m = body['message'];
      if (m is String && m.isNotEmpty) return m;
      if (m is List && m.isNotEmpty) return m.map((e) => '$e').join('\n');
    }
    if (status == 0) return 'No connection';
    return status >= 500 ? 'Something went wrong' : 'Request failed ($status)';
  }

  factory ApiException.fromDio(DioException e) {
    final res = e.response;
    if (res == null) {
      if (e.error is ApiException) return e.error! as ApiException;
      return ApiException(0, messageOf(null, 0));
    }
    final status = res.statusCode ?? 0;
    final body = res.data;
    final ra = int.tryParse(res.headers.value('retry-after') ?? '');
    return ApiException(
      status,
      messageOf(body, status),
      errorCode: body is Map ? body['errorCode'] as String? : null,
      details: body is Map ? body['details'] : null,
      retryAfter: ra != null && ra > 0 ? Duration(seconds: ra) : null,
    );
  }

  @override
  String toString() => 'ApiException($statusCode${errorCode != null ? ' $errorCode' : ''}): $message';
}
