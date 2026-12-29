
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upasona/data/api_client.dart';
import 'package:upasona/data/api_exception.dart';
import 'package:upasona/data/models/localized.dart';
import 'package:upasona/data/pagination.dart';
import 'package:upasona/data/token_store.dart';

import 'support/fake_adapter.dart';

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

  test('concurrent 401s on a forbidden refresh end the session once', () async {
    var ended = 0, refreshes = 0;
    final adapter = FakeAdapter((o) async {
      if (o.path == '/auth/refresh') {
        refreshes++;
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return (403, {'message': 'revoked'});
      }
      return (401, {'message': 'expired'});
    });
    final store = MemoryTokenStore(TokenPair.fromJson(pair('a1')));
    final api = ApiClient(baseUrl: 'http://api', tokens: store, adapter: adapter, onSessionEnded: () => ended++);
    final results = await Future.wait([api.get<Object?>('/one'), api.get<Object?>('/two')].map((f) => f.then<Object?>((v) => v, onError: (Object e) => e)));
    expect(results, everyElement(isA<ApiException>().having((e) => e.isAuth, 'isAuth', true)));
    expect(refreshes, 1);
    expect(ended, 1);
    expect(await store.read(), isNull);
  });

  test('no connection while refreshing after a 401 keeps the tokens', () async {
    var ended = 0;
    final adapter = FakeAdapter((o) async {
      if (o.path == '/auth/refresh') throw DioException(requestOptions: o, type: DioExceptionType.connectionError);
      return (401, {'message': 'expired'});
    });
    final store = MemoryTokenStore(TokenPair.fromJson(pair('a1')));
    final api = ApiClient(baseUrl: 'http://api', tokens: store, adapter: adapter, onSessionEnded: () => ended++);
    await expectLater(api.get<Object?>('/me'), throwsA(isA<ApiException>().having((e) => e.isNetwork, 'isNetwork', true)));
    expect(ended, 0);
    expect((await store.read())!.accessToken, 'a1');
  });

  test('a server error or timeout while refreshing is not a sign-out', () async {
    var ended = 0, n = 0;
    final adapter = FakeAdapter((o) async {
      if (o.path == '/auth/refresh') {
        if (n++ == 0) return (502, {'message': 'bad gateway'});
        throw DioException(requestOptions: o, type: DioExceptionType.receiveTimeout);
      }
      return (200, {'auth': o.headers['Authorization']});
    });
    final store = MemoryTokenStore(TokenPair(accessToken: 'a1', refreshToken: 'r1', expiresAt: DateTime.now().subtract(const Duration(minutes: 1))));
    final api = ApiClient(baseUrl: 'http://api', tokens: store, adapter: adapter, onSessionEnded: () => ended++);
    // The request still goes out with the current token; the server decides.
    expect((await api.get<Map<String, dynamic>>('/a'))['auth'], 'Bearer a1');
    expect((await api.get<Map<String, dynamic>>('/b'))['auth'], 'Bearer a1');
    expect(ended, 0);
    expect(await store.read(), isNotNull);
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
