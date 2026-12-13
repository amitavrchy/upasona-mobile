import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upasona/data/api_client.dart';
import 'package:upasona/data/api_exception.dart';
import 'package:upasona/data/models/localized.dart';
import 'package:upasona/data/pagination.dart';
import 'package:upasona/data/token_store.dart';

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
    return ResponseBody.fromString(jsonEncode(body), status, headers: {
      Headers.contentTypeHeader: ['application/json'],
      if (status == 429) 'retry-after': ['7'],
    });
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> pair(String a) => {'accessToken': a, 'refreshToken': 'refresh-$a', 'expiresIn': 900};

void main() {
  test('adds bearer, locale and idempotency headers', () async {
    final adapter = FakeAdapter((o) async => (200, {'ok': true}));
    final api = ApiClient(baseUrl: 'http://api', tokens: MemoryTokenStore(TokenPair.fromJson(pair('a1'))), locale: () => 'en', adapter: adapter);
    await api.post<Map<String, dynamic>>('/x', body: {'a': 1}, idempotencyKey: 'k1');
    final h = adapter.calls.single.headers;
    expect(h['Authorization'], 'Bearer a1');
    expect(h['Accept-Language'], 'en');
    expect(h['Idempotency-Key'], 'k1');
  });

  test('refreshes once for concurrent 401s and retries', () async {
    var refreshes = 0;
    final adapter = FakeAdapter((o) async {
      if (o.path == '/auth/refresh') {
        refreshes++;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return (200, pair('a2'));
      }
      return o.headers['Authorization'] == 'Bearer a2' ? (200, {'path': o.path}) : (401, {'statusCode': 401, 'message': 'expired'});
    });
    final store = MemoryTokenStore(TokenPair.fromJson(pair('a1')));
    final api = ApiClient(baseUrl: 'http://api', tokens: store, adapter: adapter);
    final results = await Future.wait([api.get<Map<String, dynamic>>('/one'), api.get<Map<String, dynamic>>('/two')]);
    expect(results.map((r) => r['path']), ['/one', '/two']);
    expect(refreshes, 1);
    expect((await store.read())!.accessToken, 'a2');
  });

  test('a rejected refresh token ends the session', () async {
    var ended = 0;
    final adapter = FakeAdapter((o) async => o.path == '/auth/refresh' ? (401, {'message': 'reused'}) : (401, {'message': 'expired'}));
    final store = MemoryTokenStore(TokenPair.fromJson(pair('a1')));
    final api = ApiClient(baseUrl: 'http://api', tokens: store, adapter: adapter, onSessionEnded: () => ended++);
    await expectLater(api.get<Object?>('/me'), throwsA(isA<ApiException>().having((e) => e.isAuth, 'isAuth', true)));
    expect(ended, 1);
    expect(await store.read(), isNull);
  });

  test('refreshes proactively before expiry', () async {
    final adapter = FakeAdapter((o) async => o.path == '/auth/refresh' ? (200, pair('a2')) : (200, {'auth': o.headers['Authorization']}));
    final store = MemoryTokenStore(TokenPair(accessToken: 'a1', refreshToken: 'r1', expiresAt: DateTime.now().add(const Duration(seconds: 5))));
    final api = ApiClient(baseUrl: 'http://api', tokens: store, adapter: adapter);
    expect((await api.get<Map<String, dynamic>>('/me'))['auth'], 'Bearer a2');
  });

  test('maps error bodies', () async {
    final adapter = FakeAdapter((o) async => switch (o.path) {
          '/v' => (400, {'statusCode': 400, 'message': ['title: too short', 'body: required']}),
          '/c' => (409, {'statusCode': 409, 'message': 'Taken', 'errorCode': 'slot_taken', 'details': {'a': 1}}),
          _ => (429, {'message': 'Slow down'}),
        });
    final api = ApiClient(baseUrl: 'http://api', tokens: MemoryTokenStore(), adapter: adapter);
    await expectLater(api.get<Object?>('/v'), throwsA(isA<ApiException>().having((e) => e.message, 'message', 'title: too short\nbody: required')));
    await expectLater(api.get<Object?>('/c'), throwsA(isA<ApiException>().having((e) => e.errorCode, 'errorCode', 'slot_taken')));
    await expectLater(api.get<Object?>('/r'), throwsA(isA<ApiException>().having((e) => e.retryAfter, 'retryAfter', const Duration(seconds: 7))));
    expect(ApiException.fromDio(DioException(requestOptions: RequestOptions(path: '/x'), type: DioExceptionType.connectionError)).isNetwork, isTrue);
  });

  test('cursor pages and paged lists', () async {
    final page = CursorPage.fromJson({'items': [{'id': 'a'}], 'nextCursor': 'c1'}, (j) => j['id'] as String);
    expect(page.items, ['a']);
    expect(page.hasMore, isTrue);
    final cursors = <String?>[];
    final list = PagedList<int>((c) async {
      cursors.add(c);
      return c == null ? const CursorPage([1, 2], 'n') : const CursorPage([3], null);
    });
    await list.loadMore();
    await list.loadMore();
    await list.loadMore();
    expect(list.items, [1, 2, 3]);
    expect(list.done, isTrue);
    expect(cursors, [null, 'n']);
    expect(nextOffset(20, 1, 20), 20);
    expect(nextOffset(5, 1, 20), isNull);
  });

  test('localized text falls back', () {
    final l = LocalizedText.fromJson({'bn': 'নমস্কার', 'en': 'Hello', 'hi': ''});
    expect(l.pick('hi'), 'Hello');
    expect(l.pick('bn'), 'নমস্কার');
    expect(LocalizedText.fromJson({'bn': 'ক'}).pick('en'), 'ক');
  });
}
