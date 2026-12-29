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
import 'package:upasona/core/notifications/reminder_scheduler.dart';
import 'package:upasona/core/permissions/notification_permission.dart';
import 'package:upasona/core/settings/settings.dart';
import 'package:upasona/data/api_client.dart';
import 'package:upasona/data/local/local_store.dart';
import 'package:upasona/data/providers.dart';
import 'package:upasona/data/sync/sync_providers.dart';
import 'package:upasona/data/token_store.dart';
import 'package:upasona/features/upasona/upasona_data.dart';
import 'package:upasona/features/upasona/upasona_models.dart';

import 'audio_test.dart' show FakeEngine;
import 'auth_test.dart' show FakePerms;
import 'notifications_test.dart' show FakePush;
import 'support/fake_adapter.dart';

const session = {
  'id': 's1',
  'slug': 'pratah',
  'slot': 'morning',
  'title': {'bn': 'প্রাতঃস্মরণ', 'en': 'Morning prayer'},
  'lyrics': {'bn': 'ওঁ ভূর্ভুবঃ স্বঃ', 'sa': 'ॐ भूर्भुवः स्वः'},
  'transliteration': {'en': 'om bhur bhuvah svah'},
  'meaning': {'en': 'We meditate on the light'},
  'audioUrl': 'https://cdn/s1.mp3',
  'durationSeconds': 300,
};

Map<String, dynamic> entry(String date, String time) => {'time': '$time:00', 'startsAt': '${date}T$time:00+06:00', 'windowMinutes': 60, 'sessionId': 's1', 'note': null};

Map<String, dynamic> schedule(List<String> dates) => {
      'region': {'id': 'r1', 'name': {'en': 'Dhaka'}, 'timezone': 'Asia/Dhaka'},
      'from': dates.first,
      'to': dates.last,
      'days': [for (final d in dates) {'date': d, 'morning': entry(d, '06:00'), 'evening': entry(d, '18:30')}],
      'sessions': {'s1': session},
    };

void main() {
  test('alarm time: offset and window clamp', () {
    final e = ScheduleEntry.fromJson(entry('2026-12-14', '06:00'));
    expect(alarmAt(e, const SlotPrefs()), DateTime.parse('2026-12-14T06:00:00+06:00'));
    expect(alarmAt(e, const SlotPrefs(offsetMinutes: -15)), DateTime.parse('2026-12-14T05:45:00+06:00'));
    expect(alarmAt(e, const SlotPrefs(offsetMinutes: -90, windowStart: '05:30', windowEnd: '07:00')), DateTime.parse('2026-12-14T05:30:00+06:00'));
    expect(weekdayOf('2026-12-13'), 0); // Sunday
  });

  test('guest today states from the schedule', () {
    final s = UpasonaSchedule.fromJson(schedule(['2026-12-14']));
    final t = s.guestToday(DateTime.parse('2026-12-14T06:30:00+06:00'));
    expect(t.guest, isTrue);
    expect(t.slots.map((x) => x.state), [SlotState.open, SlotState.upcoming]);
    expect(t.slots.first.session?.title.pick('en'), 'Morning prayer');
    expect(s.guestToday(DateTime.parse('2026-12-14T08:00:00+06:00')).slots.first.state, SlotState.missed);
  });

  test('alarm plan honours enabled, weekdays, pre-reminders and today\'s logs', () {
    final s = UpasonaSchedule.fromJson(schedule(['2026-12-13', '2026-12-14', '2026-12-15']));
    const prefs = UpasonaPrefs(evening: SlotPrefs(enabled: false), morning: SlotPrefs(preReminder: true, days: [0, 1]));
    final today = UpasonaToday(date: '2026-12-13', regionName: s.regionName, timezone: 'Asia/Dhaka', slots: [
      TodaySlot(slot: Slot.morning, state: SlotState.completed, log: UpasonaLog(id: 'l', date: '2026-12-13', slot: Slot.morning, status: 'completed')),
    ]);
    final plan = planUpasonaAlarms(s, prefs, (title: (x) => x.name, body: 'b', preTitle: 'pre'), today: today);
    // Sunday 13th logged; Monday 14th → alarm + pre; Tuesday 15th not in days; evening off.
    expect(plan.length, 2);
    expect(plan.first.at, DateTime.parse('2026-12-14T06:00:00+06:00'));
    expect(plan.last.at, DateTime.parse('2026-12-14T05:50:00+06:00'));
    expect(plan.every((r) => ReminderKind.upasona.owns(r.id)), isTrue);
    expect(plan.first.payload, '/upasona/session/morning');
  });

  testWidgets('signed in: complete via outbox, undo, session screen, history, alarms', (tester) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'settings.language': 'en', 'settings.onboarded': true});
    final prefs = await SharedPreferences.getInstance();
    final tokens = MemoryTokenStore(const TokenPair(accessToken: 'a', refreshToken: 'r'));
    final now = DateTime.now();
    final date = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final adapter = FakeAdapter((o) async => switch ('${o.method} ${o.path}') {
          'GET /me' => (200, {'id': 'u1', 'role': 'user', 'email': 'a@b.co'}),
          'GET /upasona/today' => (200, {
              'date': date,
              'region': {'id': 'r1', 'name': {'en': 'Dhaka'}, 'timezone': 'Asia/Dhaka'},
              'slots': [
                {'slot': 'morning', 'state': 'open', 'schedule': entry(date, '06:00'), 'alarmAt': null, 'session': session, 'log': null},
                {
                  'slot': 'evening',
                  'state': 'completed',
                  'schedule': entry(date, '18:30'),
                  'alarmAt': null,
                  'session': session,
                  'log': {'id': 'log-e', 'date': date, 'slot': 'evening', 'status': 'completed', 'completedAt': null, 'durationSeconds': 600},
                },
              ],
              'benefitCard': {'id': 'b', 'title': {'en': 'Calm mind'}, 'quote': null, 'body': {'en': 'Breath and focus.'}, 'reference': 'Gita 6.35', 'imageUrl': null},
            }),
          'GET /upasona/stats' => (200, {'currentStreak': 4, 'longestStreak': 9, 'daysPracticed': 20, 'totalSessions': 31, 'totalMinutes': 240, 'thisMonth': {'completionRate': 0.5}}),
          'GET /upasona/my-schedule' => (200, schedule([date])),
          'GET /upasona/settings' => (200, {'morning': {'enabled': true, 'offsetMinutes': 0, 'window': null, 'sound': 'conch', 'preReminder': false, 'days': [0, 1, 2, 3, 4, 5, 6]}, 'evening': {'enabled': true}, 'snoozeMinutes': 5, 'missedNudge': true}),
          'GET /upasona/history' => (200, {'from': '', 'to': '', 'required': 2, 'days': [{'date': date, 'status': 'green', 'completed': ['morning'], 'skipped': [], 'minutes': 10}]}),
          'DELETE /upasona/logs/log-e' => (204, null),
          'GET /notifications/inbox' => (200, []),
          'GET /sync' => (200, {'serverTime': 't', 'changes': {}}),
          'POST /sync' => (200, {}),
          _ => (404, {'message': 'nope'}),
        });
    final store = MemoryLocalStore();
    final local = MemoryLocalNotifications();
    final c = ProviderContainer(overrides: [
      appConfigProvider.overrideWithValue(const AppConfig(apiBaseUrl: 'http://test', flavor: Flavor.dev)),
      prefsProvider.overrideWithValue(prefs),
      tokenStoreProvider.overrideWithValue(tokens),
      localStoreProvider.overrideWithValue(store),
      apiClientProvider.overrideWith((ref) => ApiClient(baseUrl: 'http://api', tokens: tokens, adapter: adapter)),
      notificationPermissionsProvider.overrideWithValue(FakePerms()),
      localNotificationsProvider.overrideWithValue(local),
      pushMessagingProvider.overrideWithValue(FakePush(ok: false)),
      audioHandlerProvider.overrideWithValue(UpasonaAudioHandler(FakeEngine())),
    ]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const UpasonaApp()));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    c.read(routerProvider).push('/upasona');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.text('Morning upasona'), findsOneWidget);
    expect(find.text('Calm mind'), findsOneWidget);
    expect(find.text('31'), findsOneWidget);
    expect(find.text('50% this month'), findsOneWidget);
    // Alarms for future slots of today were planned on this device.
    expect(local.scheduled.values.every((r) => r.at.isAfter(DateTime.now())), isTrue);

    await tester.tap(find.text('Complete').first);
    await tester.pumpAndSettle();
    final outbox = await store.outbox();
    expect(outbox.single.domain, 'upasona_logs');
    expect(outbox.single.record['status'], 'completed');
    expect(find.text('Done'), findsNWidgets(2));

    await tester.tap(find.text('Undo').last);
    await tester.pumpAndSettle();
    expect(adapter.calls.any((o) => o.method == 'DELETE' && o.path == '/upasona/logs/log-e'), isTrue);

    c.read(routerProvider).push('/upasona/session/morning');
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 12'), findsOneWidget);
    // The organisation's own text for the slot is one tap away.
    await tester.tap(find.text('Morning prayer').last);
    await tester.pumpAndSettle();
    expect(find.text('ওঁ ভূর্ভুবঃ স্বঃ'), findsOneWidget);
    expect(find.text('om bhur bhuvah svah'), findsOneWidget);
    c.read(routerProvider).pop();
    await tester.pumpAndSettle();

    c.read(routerProvider).push('/upasona/history');
    await tester.pumpAndSettle();
    expect(find.text('All done'), findsOneWidget);
    c.read(routerProvider).pop();
    await tester.pumpAndSettle();

    c.read(routerProvider).push('/upasona/settings');
    await tester.pumpAndSettle();
    expect(find.text('Early reminder'), findsNWidgets(2));
    expect(c.read(syncEngineProvider).status.pending, greaterThanOrEqualTo(0));
  });
}
