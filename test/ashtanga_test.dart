import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upasona/app/app.dart';
import 'package:upasona/app/router.dart';
import 'package:upasona/core/audio/audio_handler.dart';
import 'package:upasona/core/audio/audio_providers.dart';
import 'package:upasona/core/config/app_config.dart';
import 'package:upasona/core/config/providers.dart';
import 'package:upasona/core/notifications/local_notifications.dart';
import 'package:upasona/core/notifications/notification_service.dart';
import 'package:upasona/core/permissions/notification_permission.dart';
import 'package:upasona/core/settings/settings.dart';
import 'package:upasona/data/api_client.dart';
import 'package:upasona/data/providers.dart';
import 'package:upasona/data/token_store.dart';
import 'package:upasona/features/ashtanga/ashtanga_models.dart';

import 'audio_test.dart' show FakeEngine;
import 'auth_test.dart' show FakePerms;
import 'notifications_test.dart' show FakePush;
import 'support/fake_adapter.dart';

Map<String, dynamic> limb(String l, String practice, [List<String> items = const []]) => {
      'limb': l,
      'practice': practice,
      'id': l,
      'name': {'en': l[0].toUpperCase() + l.substring(1)},
      'sanskrit': l,
      'summary': null,
      'items': [for (final i in items) {'id': i, 'limb': l, 'key': i, 'name': {'en': i}, 'description': null}],
      'prompts': [],
    };

void main() {
  test('values, targets, toggle, radar geometry', () {
    const d = AshtangaDay(date: '2026-12-13', yama: ['ahimsa'], dhyanaSeconds: 610, samadhiReflected: true, asanaMinutes: 20);
    expect(d.valueOf(Limb.yama), 1);
    expect(d.valueOf(Limb.dhyana), 10);
    expect(d.valueOf(Limb.samadhi), 1);
    const t = Targets({'asanaMinutes': 30, 'dhyanaMinutes': 15});
    expect(dailyTarget(t, Limb.asana), 30);
    expect(dailyTarget(t, Limb.niyama, itemCount: 5), 5);
    expect(dailyTarget(t, Limb.samadhi), 1);
    expect(toggleKey(['a', 'b'], 'a'), ['b']);
    expect(toggleKey(['b'], 'a'), ['b', 'a']);
    final pts = radarPoints([1, 0.5, 2, -1], 100);
    expect(pts[0].x, closeTo(0, 1e-9));
    expect(pts[0].y, closeTo(-100, 1e-9)); // top
    expect(pts[1].x, closeTo(50, 1e-9)); // right, half
    expect(pts[2].y, closeTo(100, 1e-9)); // clamped to 1
    expect(pts[3].x, closeTo(0, 1e-9)); // clamped to 0
  });

  testWidgets('limbs: checklist, duration, timer save, reflection, radar, journal', (tester) async {
    tester.view.physicalSize = const Size(420, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'settings.language': 'en', 'settings.onboarded': true});
    final prefs = await SharedPreferences.getInstance();
    final tokens = MemoryTokenStore(const TokenPair(accessToken: 'a', refreshToken: 'r'));
    var day = <String, dynamic>{'id': null, 'date': 'x', 'yama': <String>[], 'niyama': <String>[], 'asanaMinutes': 0, 'pratyaharaSeconds': 0, 'dharanaSeconds': 0, 'dhyanaSeconds': 0, 'samadhiReflected': false, 'pranayamaMinutes': 12};
    final journal = <Map<String, dynamic>>[];
    final adapter = FakeAdapter((o) async {
      final key = '${o.method} ${o.path}';
      if (key == 'GET /me') return (200, {'id': 'u1', 'role': 'user'});
      if (key == 'GET /ashtanga/limbs') {
        return (200, {
          'targets': {'asanaMinutes': 30, 'pranayamaMinutes': 10, 'pratyaharaMinutes': 10, 'dharanaMinutes': 10, 'dhyanaMinutes': 15},
          'limbs': [limb('yama', 'checklist', ['ahimsa', 'satya']), limb('asana', 'duration'), limb('pranayama', 'auto'), limb('dhyana', 'timer'), limb('samadhi', 'reflection')],
        });
      }
      if (o.method == 'GET' && o.path.startsWith('/ashtanga/days/')) return (200, day);
      if (o.method == 'PUT' && o.path.startsWith('/ashtanga/days/')) return (200, day = {...day, ...(o.data as Map).cast<String, dynamic>()});
      if (key == 'POST /ashtanga/timers') return (200, day = {...day, 'dhyanaSeconds': (day['dhyanaSeconds'] as int) + ((o.data as Map)['seconds'] as int)});
      if (key == 'GET /ashtanga/counters') return (200, {'today': 'x', 'overallStreak': {'current': 3, 'longest': 7}, 'limbs': []});
      if (key == 'GET /ashtanga/radar') {
        return (200, {'period': 'week', 'scores': [for (final l in ['yama', 'asana', 'pranayama', 'dhyana', 'samadhi']) {'limb': l, 'score': 0.5}], 'previous': null});
      }
      if (key == 'GET /ashtanga/prompts/today') return (200, {'id': 'p1', 'limb': 'samadhi', 'text': {'en': 'When did you feel still?'}});
      if (key == 'GET /ashtanga/journal') return (200, {'items': journal, 'nextCursor': null});
      if (key == 'POST /ashtanga/journal') {
        journal.insert(0, {...(o.data as Map).cast<String, dynamic>()});
        return (200, journal.first);
      }
      if (o.method == 'DELETE' && o.path.startsWith('/ashtanga/journal/')) {
        journal.clear();
        return (204, null);
      }
      if (key == 'GET /notifications/inbox') return (200, []);
      if (key == 'GET /sync') return (200, {'serverTime': 't', 'changes': {}});
      return (404, {'message': 'nope'});
    });
    final c = ProviderContainer(overrides: [
      appConfigProvider.overrideWithValue(const AppConfig(apiBaseUrl: 'http://test', flavor: Flavor.dev)),
      prefsProvider.overrideWithValue(prefs),
      tokenStoreProvider.overrideWithValue(tokens),
      apiClientProvider.overrideWith((ref) => ApiClient(baseUrl: 'http://api', tokens: tokens, adapter: adapter)),
      notificationPermissionsProvider.overrideWithValue(FakePerms()),
      localNotificationsProvider.overrideWithValue(MemoryLocalNotifications()),
      pushMessagingProvider.overrideWithValue(FakePush(ok: false)),
      audioHandlerProvider.overrideWithValue(UpasonaAudioHandler(FakeEngine())),
    ]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const UpasonaApp()));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    c.read(routerProvider).push('/ashtanga');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.text('Overall streak: 3-day streak'), findsOneWidget);
    expect(find.text('When did you feel still?'), findsOneWidget);
    expect(find.text('pranayama  ·  12/10 min'), findsOneWidget);

    await tester.tap(find.text('Yama'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ahimsa'));
    await tester.pumpAndSettle();
    expect(day['yama'], ['ahimsa']);
    expect(find.text('yama  ·  1/2'), findsOneWidget);

    await tester.tap(find.text('Asana'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('+5'));
    await tester.pumpAndSettle();
    expect(day['asanaMinutes'], 5);

    await tester.tap(find.text('Dhyana'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Start timer').first);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text('5 min')));
    await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text('Start timer')));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 1100))); // real Stopwatch time
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Stop and save'));
    await tester.pumpAndSettle();
    expect(adapter.calls.any((o) => o.path == '/ashtanga/timers'), isTrue);
    expect(find.text('Practice added'), findsOneWidget);

    await tester.tap(find.text('Samadhi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('I reflected today'));
    await tester.pumpAndSettle();
    expect(day['samadhiReflected'], isTrue);
    expect(find.byType(CustomPaint), findsWidgets);

    c.read(routerProvider).push('/ashtanga/journal');
    await tester.pumpAndSettle();
    expect(find.text('Nothing here yet'), findsOneWidget);
    await tester.tap(find.text('New entry'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'What did you notice today?'), 'Calm after dhyana');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Calm after dhyana'), findsOneWidget);
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Calm after dhyana'), findsNothing);
  });
}
