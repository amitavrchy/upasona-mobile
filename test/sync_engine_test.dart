import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:upasona/data/api_client.dart';
import 'package:upasona/data/local/local_store.dart';
import 'package:upasona/data/local/sqlite_store.dart';
import 'package:upasona/data/sync/sync_engine.dart';
import 'package:upasona/data/token_store.dart';

import 'support/fake_adapter.dart';

ApiClient client(FakeAdapter a) =>
    ApiClient(baseUrl: 'http://api', tokens: MemoryTokenStore(const TokenPair(accessToken: 'a', refreshToken: 'r')), adapter: a);

Map<String, dynamic> pullBody(String time, [Map<String, dynamic> changes = const {}]) => {'serverTime': time, 'changes': changes};

void main() {
  late int clock;
  DateTime now() => DateTime.utc(2026, 1, 1, 0, 0, clock++);
  setUp(() => clock = 0);

  for (final kind in ['memory', 'sqlite']) {
    group('$kind store', () {
      late LocalStore store;
      setUp(() async {
        if (kind == 'memory') {
          store = MemoryLocalStore();
        } else {
          sqfliteFfiInit();
          store = await SqliteLocalStore.open(inMemoryDatabasePath, factory: databaseFactoryFfiNoIsolate);
        }
      });
      tearDown(() => store.close());

      test('queues offline edits, pushes once with idempotency key, then pulls', () async {
        var online = false;
        final pushes = <(String?, Object?)>[];
        final adapter = FakeAdapter((o) async {
          if (!online) throw Exception('offline');
          if (o.method == 'POST') {
            pushes.add((o.headers['Idempotency-Key'] as String?, o.data));
            return (200, {'upasona_logs': {'applied': 2, 'stale': [], 'rejected': []}});
          }
          return (200, pullBody('2026-01-01T00:01:00Z', {
            'upasona_logs': {'upserts': [{'id': 'srv', 'slot': 'morning'}], 'deletes': []},
          }));
        });
        final engine = SyncEngine(store: store, api: client(adapter), newKey: () => 'key-123456', now: now);
        final changes = <SyncChange>[];
        engine.changes.listen(changes.add);

        final a = await engine.enqueue('upasona_logs', {'slot': 'morning', 'status': 'completed'});
        await engine.enqueue('upasona_logs', {'id': 'b', 'slot': 'evening'});
        await engine.enqueue('upasona_logs', {'id': 'b', 'slot': 'evening', 'status': 'skipped'});
        expect(a['id'], isA<String>());
        expect(engine.status.pending, 2);
        expect((await engine.records('upasona_logs')).length, 2);

        await engine.sync(); // offline: kept
        expect(engine.status.error, isNotNull);
        expect((await store.outbox()).length, 2);

        online = true;
        await engine.sync();
        expect(pushes.single.$1, 'key-123456');
        final body = pushes.single.$2 as Map;
        expect((body['changes']['upasona_logs'] as List).length, 2);
        expect(engine.status.pending, 0);
        expect(engine.status.error, isNull);
        expect((await engine.records('upasona_logs')).map((r) => r['id']), ['srv']);
        expect(await store.getValue('sync.cursor'), '2026-01-01T00:01:00Z');
        await Future<void>.delayed(Duration.zero);
        expect(changes.any((c) => c.remote && c.domains.contains('upasona_logs')), isTrue);
      });

      test('a retried batch reuses its key; newer edits made during a push stay queued', () async {
        final keys = <String>[];
        var fail = true;
        late SyncEngine engine;
        final adapter = FakeAdapter((o) async {
          if (o.method == 'GET') return (200, pullBody('t1'));
          keys.add(o.headers['Idempotency-Key'] as String);
          if (fail) {
            fail = false;
            await engine.enqueue('name_favorites', {'id': 'x', 'v': 2});
            return (503, {'message': 'down'});
          }
          return (200, <String, dynamic>{});
        });
        var n = 0;
        engine = SyncEngine(store: store, api: client(adapter), newKey: () => 'key-${n++}-abcdef', now: now);
        await engine.enqueue('name_favorites', {'id': 'x', 'v': 1});
        await expectLater(engine.sync(), throwsA(anything));
        await engine.sync();
        expect(keys.take(2), ['key-0-abcdef', 'key-0-abcdef']);
        expect(keys.length, 3); // the edit made mid-push went in its own batch
        expect(await store.outbox(), isEmpty);
      });

      test('deletes, keyed domains, rejected records and whole-batch 4xx', () async {
        final adapter = FakeAdapter((o) async {
          if (o.method == 'GET') {
            return (200, pullBody('t2', {
              'scripture_reads': {'upserts': [{'verseId': 'v1'}, {'verseId': 'v2'}], 'deletes': []},
              'audio_favorites': {'upserts': [], 'deletes': ['f1']},
            }));
          }
          final changes = (o.data as Map)['changes'] as Map;
          if (changes.containsKey('bad')) return (400, {'message': 'Invalid'});
          if (!changes.containsKey('audio_favorites')) return (200, <String, dynamic>{});
          return (200, {'audio_favorites': {'applied': 0, 'stale': [], 'rejected': [{'id': 'f2', 'reason': 'nope'}]}});
        });
        await store.putRows('audio_favorites', {'f1': {'id': 'f1'}});
        final engine = SyncEngine(store: store, api: client(adapter), pushSize: 1, now: now);
        await engine.enqueue('bad', {'id': 'z'});
        await engine.enqueue('audio_favorites', {'id': 'f2'});
        await engine.remove('scripture_reads', 'v2');
        await engine.sync();
        expect((await engine.records('scripture_reads')).map((r) => r['verseId']), ['v1', 'v2']);
        expect(await engine.records('audio_favorites'), isEmpty);
        final rejected = await engine.rejected();
        expect(rejected.map((r) => r['id']), ['z', 'f2']);
        expect(jsonEncode(rejected), contains('Invalid'));

        await engine.reset();
        expect(await store.getValue('sync.cursor'), isNull);
        expect(engine.status.pending, 0);
      });
    });
  }
}
