import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:upasona/app/offline_warmup.dart';
import 'package:upasona/core/audio/audio_handler.dart';
import 'package:upasona/core/audio/saved_audio.dart';
import 'package:upasona/core/settings/settings.dart';
import 'package:upasona/data/api_client.dart';
import 'package:upasona/data/api_exception.dart';
import 'package:upasona/data/cache/connection.dart';
import 'package:upasona/data/cache/disk_media_cache.dart';
import 'package:upasona/data/cache/media_cache.dart';
import 'package:upasona/data/cache/response_cache.dart';
import 'package:upasona/data/cache/sqlite_response_cache.dart';
import 'package:upasona/data/providers.dart';
import 'package:upasona/data/token_store.dart';
import 'package:upasona/features/auth/auth_controller.dart';
import 'package:upasona/features/community/events.dart';
import 'package:upasona/features/daily/daily.dart' show localDate;
import 'package:upasona/features/upasona/upasona_data.dart';
import 'package:upasona/features/upasona/upasona_models.dart';

import 'support/fake_adapter.dart';
import 'support/test_app.dart';
import 'upasona_test.dart' show entry, schedule, session;

Never noInternet(String path) => throw DioException(requestOptions: RequestOptions(path: path), type: DioExceptionType.connectionError);

const tokens = TokenPair(accessToken: 'a', refreshToken: 'r');
final isOffline = throwsA(isA<ApiException>().having((e) => e.isNetwork, 'isNetwork', true));

void main() {
  group('saved answers', () {
    late MemoryResponseCache cache;
    late Connection connection;
    late Future<(int, Object?)> Function(RequestOptions o) server;
    late FakeAdapter adapter;

    ApiClient client({TokenStore? store, String lang = 'bn', String? tenant}) => ApiClient(
          baseUrl: 'http://api',
          tokens: store ?? MemoryTokenStore(tokens),
          locale: () => lang,
          tenant: () => tenant,
          adapter: adapter,
          cache: cache,
          connection: connection,
        );

    setUp(() {
      cache = MemoryResponseCache();
      connection = Connection();
      adapter = FakeAdapter((o) => server(o));
      server = (o) async => (200, {'v': 1});
    });

    test('online: fresh and saved; offline: the saved copy; back online: fresh again', () async {
      final api = client();
      final first = await api.fetch<Map<String, dynamic>>('/events', query: {'b': 2, 'a': 1});
      expect(first.savedAt, isNull);
      first.data['v'] = 'changed by the page'; // must not reach the copy

      server = (o) async => noInternet(o.path);
      final saved = await api.fetch<Map<String, dynamic>>('/events', query: {'a': 1, 'b': 2});
      expect(saved.data, {'v': 1});
      expect(saved.savedAt, isNotNull);
      expect(connection.offline, isTrue);
      await expectLater(api.get<Map<String, dynamic>>('/never-opened'), isOffline);

      // Known to be offline: answered without waiting for the network.
      final calls = adapter.calls.length;
      await api.get<Map<String, dynamic>>('/events', query: {'a': 1, 'b': 2});
      expect(adapter.calls.length, calls);

      server = (o) async => (200, {'v': 2});
      expect(await api.ping(), isTrue);
      expect(connection.offline, isFalse);
      expect(await api.get<Map<String, dynamic>>('/events', query: {'a': 1, 'b': 2}), {'v': 2});
    });

    test('a copy is only for the same account state, organisation and language', () async {
      await client(tenant: 'one').get<Map<String, dynamic>>('/events');
      server = (o) async => noInternet(o.path);
      await expectLater(client(tenant: 'two').get<Object?>('/events'), isOffline);
      await expectLater(client(tenant: 'one', lang: 'en').get<Object?>('/events'), isOffline);
      await expectLater(client(tenant: 'one', store: MemoryTokenStore()).get<Object?>('/events'), isOffline);
      expect(await client(tenant: 'one').get<Object?>('/events'), {'v': 1});
    });

    test('private, one-time and separately kept answers are not saved', () async {
      final api = client();
      for (final p in ['/sync', '/me', '/me/exports', '/kids/gate/challenge', '/ashtanga/journal', '/admin/people', '/settings']) {
        await api.get<Object?>(p);
      }
      expect(cache.entries, isEmpty);
      expect(canSaveResponse('/admin/rbac/me'), isTrue);
      expect(canSaveResponse('/me/events'), isTrue);
    });

    test('an answer that arrives after sign-out is not saved', () async {
      final gate = Completer<void>();
      server = (o) async {
        await gate.future;
        return (200, {'v': 1});
      };
      final pending = client().get<Object?>('/me/donations');
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await cache.clear();
      gate.complete();
      await pending;
      expect(cache.entries, isEmpty);
    });

    test('server down shows the copy; its own errors do not; removed things are forgotten', () async {
      final api = client();
      await api.get<Object?>('/events/1');
      server = (o) async => (503, {'message': 'down'});
      expect(await api.get<Object?>('/events/1'), {'v': 1});
      expect(connection.offline, isFalse); // one endpoint only, so far
      server = (o) async => (500, {'message': 'bug'});
      await expectLater(api.get<Object?>('/events/1'), throwsA(isA<ApiException>()));
      server = (o) async => (404, {'message': 'gone'});
      await expectLater(api.get<Object?>('/events/1'), throwsA(isA<ApiException>()));
      expect(cache.entries, isEmpty);
    });

    test('a Wi-Fi sign-in page counts as no internet', () async {
      final api = client();
      await api.get<Map<String, dynamic>>('/events');
      server = (o) async => (200, const RawBody('<html>Sign in</html>', 'text/html'));
      expect(await api.get<Map<String, dynamic>>('/events'), {'v': 1});
      expect(await api.get<Object?>('/events'), {'v': 1});
      expect(await api.ping(), isFalse);
      expect(connection.offline, isTrue);
    });

    test('keys: order, exact times and small moves do not matter', () {
      String k(Map<String, dynamic> q, [String? as]) => responseKey(scope: 's', locale: 'bn', path: '/p', query: q, savedAs: as);
      expect(k({'a': 1, 'b': 2}), k({'b': 2, 'a': 1}));
      expect(k({'from': '2026-12-28T10:00:00.000Z'}), k({'from': '2026-12-28T11:30:00.000Z'}));
      expect(k({'lat': 23.8103, 'lng': 90.4125}), k({'lat': 23.8111, 'lng': 90.4119}));
      expect(k({'q': 'a'}), isNot(k({'q': 'b'})));
      expect(k({'from': '2026-12-27'}), isNot(k({'from': '2026-12-28'})));
      expect(k({'from': '2026-12-27'}, 'weeks'), k({'from': '2026-12-28'}, 'weeks'));
    });
  });

  group('on disk', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('upasona_offline'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('SQLite: survives a restart, drops old and too much, cleared at sign-out', () async {
      sqfliteFfiInit();
      final path = '${dir.path}/r.db';
      var now = DateTime(2026, 9, 1);
      Future<SqliteResponseCache> open({int maxBytes = 1 << 20}) => SqliteResponseCache.open(path, factory: databaseFactoryFfi, now: () => now, maxBytes: maxBytes);
      var c = await open();
      await c.write('old', {'v': 'পুরোনো'}, generation: 0);
      now = DateTime(2026, 12, 27);
      await c.write('a', {'v': 'ওঁ'}, generation: 0);
      now = DateTime(2026, 12, 28);
      await c.write('b', [1, null], generation: 0);
      await c.write('none', null, generation: 0);
      await c.close();

      c = await open();
      expect(await c.read('old'), isNull);
      expect((await c.read('a'))!.data, {'v': 'ওঁ'});
      expect((await c.read('a'))!.at, DateTime(2026, 12, 27));
      expect((await c.read('none'))!.data, isNull);
      await c.close();

      c = await open(maxBytes: 60);
      expect(await c.read('a'), isNull); // the oldest goes first
      expect((await c.read('b'))!.data, [1, null]);
      await c.clear();
      expect(await c.read('b'), isNull);
      await c.write('late', 1, generation: 0);
      expect(await c.read('late'), isNull);
      await c.close();
    });

    test('files: same file under a new signature, extension kept, least used dropped', () async {
      final c = DiskMediaCache(Directory('${dir.path}/m'), maxBytes: 40);
      await c.write('https://s3/img/a.JPG?X-Amz-Signature=1', List.filled(8, 1));
      expect(await c.read('https://s3/img/a.JPG?X-Amz-Signature=2'), List.filled(8, 1));
      expect((await c.file('https://s3/img/a.JPG'))!.path, endsWith('.jpg'));
      expect(await c.read('https://s3/other.jpg?v=1'), isNull);
      expect(mediaKey('https://x/i.jpg?w=100'), 'https://x/i.jpg?w=100');
      for (var i = 0; i < 5; i++) {
        await c.write('https://s3/$i.mp3', List.filled(9, i));
      }
      await File.fromUri((await c.file('https://s3/3.mp3'))!).setLastModified(DateTime(2020));
      await c.prune();
      expect(await c.read('https://s3/3.mp3'), isNull);
      expect(await c.read('https://s3/4.mp3'), isNotNull);
      await c.clear();
      expect(await c.read('https://s3/4.mp3'), isNull);
    });

    test('a file is downloaded once', () async {
      final c = MemoryMediaCache();
      var n = 0;
      Future<List<int>> load() => loadMedia(c, (u) async {
            n++;
            return (await File('test/offline_test.dart').readAsBytes());
          }, 'https://s3/book.pdf');
      await load();
      await load();
      expect(n, 1);
    });
  });

  final now = DateTime.now();
  final today = localDate(now), yesterday = localDate(DateTime(now.year, now.month, now.day - 1)), tomorrow = localDate(DateTime(now.year, now.month, now.day + 1));
  Map<String, dynamic> event(String title) => {'id': 'e1', 'title': {'en': title}, 'kind': 'festival', 'startsAt': now.add(const Duration(days: 2)).toUtc().toIso8601String(), 'endsAt': now.add(const Duration(days: 2, hours: 2)).toUtc().toIso8601String()};
  Map<String, dynamic> upasonaToday(String date) => {
        'date': date,
        'region': {'id': 'r1', 'name': {'en': 'Dhaka'}, 'timezone': 'Asia/Dhaka'},
        'slots': [
          for (final (slot, time) in [('morning', '06:00'), ('evening', '18:30')])
            {'slot': slot, 'state': 'completed', 'schedule': entry(date, time), 'alarmAt': null, 'session': session, 'log': {'id': 'l-$slot', 'date': date, 'slot': slot, 'status': 'completed'}},
        ],
      };

  testWidgets('no internet: strip, saved pages, today from the timetable; back online: fresh', (tester) async {
    var online = true, title = 'Old name';
    final app = await pumpApp(tester, handler: (k) async {
      if (!online) noInternet(k.key);
      return switch (k.key) {
        'GET /events' => (200, [event(title)]),
        // Saved yesterday, with both sessions done.
        'GET /upasona/today' => (200, upasonaToday(yesterday)),
        'GET /upasona/my-schedule' => (200, schedule([yesterday, today, tomorrow])),
        _ => null,
      };
    });
    expect(find.byKey(const Key('offline-strip')), findsNothing);
    expect(app.container.read(eventsProvider('')).value!.single.title.pick('en'), 'Old name');

    online = false;
    app.container.invalidate(eventsProvider(''));
    app.container.invalidate(upasonaTodayProvider);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('offline-strip')), findsOneWidget);
    expect(find.textContaining('No internet, showing saved data'), findsOneWidget);
    expect(find.textContaining('last online'), findsOneWidget);
    expect(app.container.read(prefsProvider)!.getString('offline.lastOnline'), isNotNull);
    expect(app.container.read(eventsProvider('')).value!.single.title.pick('en'), 'Old name');
    final t = app.container.read(upasonaTodayProvider).value!;
    expect(t.date, today);
    expect(t.guest, isFalse);
    expect(t.slots.map((s) => s.log), [null, null]); // yesterday's are not today's
    expect(t.slots.first.schedule!.startsAt, DateTime.parse('${today}T06:00:00+06:00'));
    expect(find.byKey(const Key('upasona-status')), findsOneWidget);

    // Done offline: still done after the page loads again.
    await app.container.read(upasonaTodayProvider.notifier).log(Slot.morning, 'completed');
    app.container.invalidate(upasonaTodayProvider);
    await tester.pumpAndSettle();
    expect(app.container.read(upasonaTodayProvider).value!.slots.first.state, SlotState.completed);

    online = true;
    title = 'New name';
    app.adapter.calls.clear();
    await tester.pump(const Duration(seconds: 11));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('offline-strip')), findsNothing);
    expect(app.container.read(eventsProvider('')).value!.single.title.pick('en'), 'New name');
    // What was done offline goes up before the pages are loaded again.
    final order = [for (final o in app.adapter.calls) '${o.method} ${o.path}'];
    expect(order.indexOf('POST /sync'), allOf(greaterThanOrEqualTo(0), lessThan(order.indexOf('GET /upasona/today'))));
  });

  testWidgets('a page never opened says there is no internet at once', (tester) async {
    var online = true;
    final app = await pumpApp(tester, handler: (k) async {
      if (!online) noInternet(k.key);
      return null;
    });
    online = false;
    await app.go(tester, '/videos');
    expect(find.text('No internet connection'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('sign-out forgets everything saved', (tester) async {
    final app = await pumpApp(tester, handler: (k) async => switch (k.key) {
          'GET /events' => (200, [event('x')]),
          'POST /auth/logout' => (204, null),
          _ => null,
        });
    final cache = app.container.read(responseCacheProvider) as MemoryResponseCache;
    final media = app.container.read(mediaCacheProvider) as MemoryMediaCache;
    await media.write('https://s3/a.pdf', [1]);
    expect(cache.entries.keys.where((k) => k.contains('account')), isNotEmpty);
    unawaited(app.container.read(authProvider.notifier).signOut());
    await tester.pumpAndSettle();
    expect(cache.entries.keys.where((k) => k.contains('account')), isEmpty);
    expect(media.files, isEmpty);
  });

  testWidgets('warm-up saves pages and today\'s audio once, then rests', (tester) async {
    final app = await pumpApp(tester, handler: (k) async => switch (k.key) {
          'GET /upasona/my-schedule' => (200, schedule([today, tomorrow])),
          'GET /scripture/texts' => (200, [{'id': 't', 'slug': 'gita', 'title': {'en': 'Gita'}}]),
          'GET /scripture/texts/gita' => (200, {'id': 't', 'slug': 'gita', 'title': {'en': 'Gita'}, 'chapters': [{'number': 1}, {'number': 2}]}),
          'GET /scripture/texts/gita/chapters/1' || 'GET /scripture/texts/gita/chapters/2' => (200, {'n': 1}),
          'GET /videos' => (200, {'items': []}),
          _ => null,
        }, fetchMedia: (_) async => File('test/offline_test.dart').readAsBytesSync());
    Future<void> run() async {
      var done = false;
      unawaited(warmUpOffline(app.container, alive: () => true, gap: const Duration(milliseconds: 10)).whenComplete(() => done = true));
      for (var i = 0; i < 200 && !done; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
      expect(done, isTrue);
    }

    await run();
    final keys = (app.container.read(responseCacheProvider) as MemoryResponseCache).entries.keys.join('\n');
    for (final p in ['/videos', '/scripture/texts/gita/chapters/1', '/scripture/texts/gita/chapters/2']) {
      expect(keys, contains('|$p?'));
    }
    expect((app.container.read(mediaCacheProvider) as MemoryMediaCache).files.keys, ['https://cdn/s1.mp3']);
    app.adapter.calls.clear();
    await run();
    expect(app.adapter.calls, isEmpty);
  });

  test('audio: streamed the first time, from the phone after; bhajans keep to their download button', () async {
    final media = MemoryMediaCache();
    T read<T>(Object? p) => (p == mediaCacheProvider ? media : (String url) async => File('test/offline_test.dart').readAsBytes()) as T;
    final a = SavedAudio(<T>(p) => read<T>(p));
    const verse = AudioTrack(id: 'v', url: 'https://cdn/v.mp3', title: 'v', kind: AudioSourceKind.scripture);
    const bhajan = AudioTrack(id: 'b', url: 'https://cdn/b.mp3', title: 'b', kind: AudioSourceKind.bhajan);
    expect((await a.source(verse)).toString(), verse.url);
    a.played([verse, bhajan]);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect((await a.source(verse)).scheme, 'file');
    expect((await a.source(bhajan)).toString(), bhajan.url);
    expect(media.files.length, 1);
  });
}
