import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// A non-JSON response (e.g. an SSE stream).
class RawBody {
  const RawBody(this.text, [this.type = 'text/event-stream']);
  final String text, type;
}

typedef Handler = Future<(int, Object?)> Function(RequestOptions o);

/// Fake transport: routes requests to [handler] and records them.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.handler);
  final Handler handler;
  final List<RequestOptions> calls = [];

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    calls.add(o);
    final (status, body) = await handler(o);
    if (body is RawBody) return ResponseBody.fromString(body.text, status, headers: {Headers.contentTypeHeader: [body.type]});
    return ResponseBody.fromString(jsonEncode(body), status, headers: {
      Headers.contentTypeHeader: ['application/json'],
      if (status == 429) 'retry-after': ['7'],
    });
  }

  @override
  void close({bool force = false}) {}
}

