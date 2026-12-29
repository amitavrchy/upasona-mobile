import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upasona/core/audio/audio_handler.dart';
import 'package:upasona/core/home_widget/home_widget_sync.dart';
import 'package:upasona/core/notifications/local_notifications.dart';
import 'package:upasona/core/settings/settings.dart';
import 'package:upasona/core/tts/tts.dart';
import 'package:upasona/features/settings/notification_prefs.dart';
import 'package:upasona/features/upasona/alarm_help.dart';
import 'package:upasona/features/upasona/upasona_data.dart';
import 'package:upasona/features/upasona/upasona_models.dart';
import 'package:upasona/features/upasona/upasona_status.dart';
import 'package:upasona/l10n/app_localizations.dart';

import 'audio_test.dart' show FakeEngine;
import 'support/test_app.dart';
import 'upasona_test.dart' show schedule, session;

String _d(DateTime t) => '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

Map<String, dynamic> _slot(String slot, DateTime start, {String? log, Map<String, dynamic>? sun}) => {
      'slot': slot,
      'state': log == null ? 'upcoming' : 'completed',
      'schedule': {'time': '06:00:00', 'startsAt': start.toUtc().toIso8601String(), 'windowMinutes': 60, 'sessionId': 's1', 'sun': sun},
      'alarmAt': null,
      'session': session,
      'log': log == null ? null : {'id': log, 'date': _d(start), 'slot': slot, 'status': 'completed', 'completedAt': null, 'durationSeconds': 300},
    };

UpasonaToday _today(DateTime morning, DateTime evening, {bool morningDone = false, bool eveningDone = false}) => UpasonaToday.fromJson({
      'date': '2026-12-14',
      'region': {'id': 'r1', 'name': {'en': 'Dhaka'}, 'timezone': 'Asia/Dhaka'},
      'slots': [_slot('morning', morning, log: morningDone ? 'm' : null), _slot('evening', evening, log: eveningDone ? 'e' : null)],
    });

void main() {
  group('upasona phase', () {
    final m = DateTime.utc(2026, 12, 14, 0), e = DateTime.utc(2026, 12, 14, 12, 30);

    test('upcoming, open, then the next slot', () {
      final t = _today(m, e);
      expect(upasonaPhase(t, m.subtract(const Duration(hours: 1))), isA<PhaseUpcoming>().having((p) => p.slot, 'slot', Slot.morning));
      final open = upasonaPhase(t, m.add(const Duration(minutes: 20)));
      expect(open, isA<PhaseOpen>().having((p) => p.endsAt, 'endsAt', m.add(const Duration(minutes: 60))));
      // Morning window passed without a log: evening is next.
      expect(upasonaPhase(t, m.add(const Duration(hours: 2))), isA<PhaseUpcoming>().having((p) => p.slot, 'slot', Slot.evening));
    });

    test('done slots are skipped; the day ends complete or not', () {
      expect(upasonaPhase(_today(m, e, morningDone: true), m.add(const Duration(minutes: 5))), isA<PhaseUpcoming>().having((p) => p.slot, 'slot', Slot.evening));
      final next = (slot: Slot.morning, at: m.add(const Duration(days: 1)));
      final done = upasonaPhase(_today(m, e, morningDone: true, eveningDone: true), m.add(const Duration(hours: 1)), next: next);
      expect(done, isA<PhaseDayOver>().having((p) => p.allDone, 'allDone', true).having((p) => p.next, 'next', next));
      expect(upasonaPhase(_today(m, e, morningDone: true), e.add(const Duration(hours: 2))), isA<PhaseDayOver>().having((p) => p.allDone, 'allDone', false));
    });

    test('no schedule', () {
      final t = UpasonaToday.fromJson({
        'date': '2026-12-14',
        'region': {'id': 'r1', 'name': {'en': 'Dhaka'}},
        'slots': [
          {'slot': 'morning', 'state': 'unscheduled'},
          {'slot': 'evening', 'state': 'unscheduled'},
        ],
      });
      expect(upasonaPhase(t, m), isA<PhaseNoSchedule>());
    });

    test('countdown text', () {
      expect(countdownText(const Duration(hours: 2, minutes: 5, seconds: 9)), '2:05:09');
      expect(countdownText(const Duration(minutes: 4, seconds: 3)), '04:03');
      expect(countdownText(const Duration(seconds: -5)), '00:00');
      final l = lookupAppLocalizations(const Locale('en'));
      expect(countdownSpoken(l, const Duration(hours: 1, minutes: 4, seconds: 1)), '1 h 5 min');
    });
  });

  test('home widget data carries both slots, the next day and the mantra', () {
    final m = DateTime.utc(2026, 12, 14, 0), e = DateTime.utc(2026, 12, 14, 12, 30);
    final l = lookupAppLocalizations(const Locale('bn'));
    final d = homeWidgetData(l: l, lang: 'bn', today: _today(m, e, morningDone: true), next: (slot: Slot.morning, at: m.add(const Duration(days: 1))));
    expect(d['m_done'], true);
    expect(d['e_done'], false);
    expect(d['m_start'], '${m.millisecondsSinceEpoch}');
    expect(d['e_end'], '${e.add(const Duration(minutes: 60)).millisecondsSinceEpoch}');
    expect(d['next_start'], '${m.add(const Duration(days: 1)).millisecondsSinceEpoch}');
    expect(widgetRefreshTimes(_today(m, e), null), [m, m.add(const Duration(hours: 1)), e, e.add(const Duration(hours: 1))]);
    expect(d['m_label'], l.upasonaMorning);
    expect(d['lbl_starts_in'], l.widgetStartsIn);
  });

  test('upasona alarms carry the chosen sound; pre-reminders stay soft', () {
    final s = UpasonaSchedule.fromJson(schedule(['2026-12-14']));
    const prefs = UpasonaPrefs(morning: SlotPrefs(sound: 'flute', preReminder: true), evening: SlotPrefs(enabled: false));
    final plan = planUpasonaAlarms(s, prefs, (title: (x) => x.name, body: 'b', preTitle: 'pre'));
    expect(plan.length, 2);
    expect(plan.first.alarm, isTrue);
    expect(plan.first.sound, 'flute');
    expect(plan.last.alarm, isFalse);
    expect(alarmChannelId('flute'), 'upasona_alarm_flute');
    expect(alarmChannelId('unknown'), 'upasona_alarm_default');
  });

  test('text scale snaps to the offered steps', () {
    expect(SettingsNotifier.nearestScale(null), 1.0);
    expect(SettingsNotifier.nearestScale(1.2), 1.15);
    expect(SettingsNotifier.nearestScale(2), 1.3);
  });

  test('notification prefs payload', () {
    final p = NotificationPrefs.fromJson({
      'pushEnabled': true,
      'emailEnabled': false,
      'categories': {'quiz': false},
      'quietHoursStart': '22:00:00',
      'quietHoursEnd': null,
      'windows': [
        {'start': '07:00:00', 'end': '21:00:00'},
      ],
      'dailyMantraTime': '06:30:00',
      'maxPerDay': 99,
    });
    final j = p.toJson();
    expect(p.on('quiz'), isFalse);
    expect(p.on('festival'), isTrue);
    expect((j['categories'] as Map).length, notificationCategories.length);
    expect(j['quietHoursStart'], isNull, reason: 'half-filled quiet hours are dropped');
    expect(j['windows'], [
      {'start': '07:00', 'end': '21:00'},
    ]);
    expect(j['dailyMantraTime'], '06:30');
    expect(j['maxPerDay'], 30);
    expect(p.copyWith(dailyMantraTime: (null,)).toJson()['dailyMantraTime'], isNull);
  });

  testWidgets('sleep timer pauses after the time, or at the end of the track', (tester) async {
    final e = FakeEngine();
    final h = UpasonaAudioHandler(e);
    await h.playTracks([const AudioTrack(id: 'a', url: 'https://x/a.mp3', title: 'A'), const AudioTrack(id: 'b', url: 'https://x/b.mp3', title: 'B')]);
    expect(e.playing, isTrue);
    h.setSleepTimer(const Duration(minutes: 15));
    expect(h.sleepTimer.value?.at, isNotNull);
    await tester.pump(const Duration(minutes: 14));
    expect(e.playing, isTrue);
    await tester.pump(const Duration(minutes: 1));
    expect(e.playing, isFalse);
    expect(h.sleepTimer.value, isNull);

    await h.play();
    h.setSleepTimer(null, endOfTrack: true);
    expect(h.sleepTimer.value?.endOfTrack, isTrue);
    await h.skipToNext();
    await tester.pump();
    expect(e.playing, isFalse);
    expect(h.sleepTimer.value, isNull);
  });

  testWidgets('Today shows the upasona status card with a live countdown and what is done', (tester) async {
    // A fixed clock (mid-morning, same day for both slots) the test moves by hand: no wall clock, no flake.
    var now = DateTime(2026, 12, 14, 10, 30);
    await withClock(Clock(() => now), () async {
      final morning = now.subtract(const Duration(hours: 3));
      final evening = now.add(const Duration(hours: 2));
      final app = await pumpApp(tester, handler: (k) async => switch (k.key) {
            'GET /upasona/today' => (200, {
                'date': _d(now),
                'region': {'id': 'r1', 'name': {'en': 'Dhaka'}, 'timezone': 'Asia/Dhaka'},
                'slots': [
                  _slot('morning', morning, log: 'm'),
                  _slot('evening', evening, sun: {'event': 'sunset', 'at': evening.subtract(const Duration(minutes: 15)).toUtc().toIso8601String(), 'offsetMinutes': 15}),
                ],
              }),
            _ => null,
          });
      final card = find.byKey(const Key('upasona-status'));
      expect(card, findsOneWidget);
      // Above everything else on the page, the greeting included.
      expect(tester.getTopLeft(card).dy, lessThan(tester.getTopLeft(find.byWidgetPredicate((w) => w is Text && (w.data ?? '').startsWith('Good '))).dy));
      expect(find.descendant(of: card, matching: find.textContaining(RegExp(r'^Sunset .* · 15 min after$'))), findsOneWidget);
      expect(find.descendant(of: card, matching: find.text('Evening upasona starts in')), findsOneWidget);
      expect(find.descendant(of: card, matching: find.text('1/2 done')), findsOneWidget);
      expect(find.descendant(of: card, matching: find.text('Morning upasona · Done')), findsOneWidget);
      expect(find.descendant(of: card, matching: find.text('Evening upasona · Pending')), findsOneWidget);
      String countdown() => (tester.widget(find.byKey(const Key('upasona-countdown'))) as Text).data!;
      expect(countdown(), '2:00:00');
      // The card ticks every second, and the home-screen widget got the same data.
      now = now.add(const Duration(seconds: 3));
      await tester.pump(const Duration(seconds: 1));
      expect(countdown(), '1:59:57');
      final widget = app.container.read(homeWidgetProvider) as MemoryHomeWidget;
      expect(widget.publishes, greaterThan(0));
      expect(widget.last['m_done'], isTrue);
      expect(widget.last['e_start'], '${evening.millisecondsSinceEpoch}');
      expect(widget.refreshAt.map((t) => t.millisecondsSinceEpoch), contains(evening.millisecondsSinceEpoch));
    });
  });

  testWidgets('settings: text size, consent, notification prefs center and alarm help', (tester) async {
    Object? patched;
    Object? putPrefs;
    final app = await pumpApp(tester, handler: (k) async => switch (k.key) {
          'PATCH /me' => () {
              patched = k.body;
              return (200, {'id': 'u1', 'role': 'user', 'email': 'a@b.co', 'analyticsConsent': (k.body as Map)['analyticsConsent'] ?? false});
            }(),
          'GET /notifications/prefs' => (200, {'pushEnabled': true, 'emailEnabled': true, 'categories': {}, 'windows': [], 'maxPerDay': 6}),
          'PUT /notifications/prefs' => () {
              putPrefs = k.body;
              return (200, k.body);
            }(),
          _ => null,
        });
    await app.go(tester, '/settings');
    await tester.tap(find.text('Large'));
    await tester.pumpAndSettle();
    expect(app.container.read(settingsProvider).textScale, 1.15);
    expect(MediaQuery.textScalerOf(tester.element(find.text('Large'))).scale(10), closeTo(11.5, 0.001));
    expect((patched as Map)['fontScale'], 1.15);

    await tester.scrollUntilVisible(find.byKey(const Key('analytics-consent')), 200);
    await tester.tap(find.byKey(const Key('analytics-consent')));
    await tester.pumpAndSettle();
    expect((patched as Map)['analyticsConsent'], isTrue);

    await tester.scrollUntilVisible(find.byKey(const Key('notif-prefs-link')), -200);
    await tester.tap(find.byKey(const Key('notif-prefs-link')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('cat-quiz')), 200);
    await tester.tap(find.byKey(const Key('cat-quiz')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('save-prefs')), 200);
    await tester.tap(find.byKey(const Key('save-prefs')));
    await tester.pumpAndSettle();
    expect(((putPrefs as Map)['categories'] as Map)['quiz'], isFalse);

    await app.go(tester, '/upasona/alarm-help');
    // Tests run as Android: exact alarms, full screen and battery steps are shown.
    expect(find.byKey(const Key('alarm-exact')), findsOneWidget);
    expect(find.byKey(const Key('alarm-battery')), findsOneWidget);
    expect(find.text('Battery optimization'), findsOneWidget);
  });

  testWidgets('alarm help lists the iOS limits', (tester) async {
    await pumpApp(tester, handler: (k) async => null);
    unawaited(Navigator.of(tester.element(find.byType(Scaffold).first)).push(MaterialPageRoute<void>(builder: (_) => const AlarmHelpScreen(platform: TargetPlatform.iOS))));
    await tester.pumpAndSettle();
    final l = lookupAppLocalizations(const Locale('en'));
    expect(find.text(l.iosLimitSound), findsOneWidget);
    expect(find.text(l.iosLimitFocus), findsOneWidget);
    expect(find.byKey(const Key('alarm-battery')), findsNothing);
  });

  testWidgets('read aloud speaks the daily mantra meaning', (tester) async {
    final app = await pumpApp(tester, handler: (k) async => switch (k.key) {
          'GET /daily/widget' => (200, {
              'days': [
                {
                  'date': _d(DateTime.now()),
                  'mantra': {'id': 'm1', 'sanskrit': 'ॐ शान्तिः', 'meaning': {'en': 'Peace'}},
                },
              ],
            }),
          _ => null,
        });
    await app.go(tester, '/daily');
    await tester.tap(find.byKey(const Key('tts-mantra-meaning:m1')));
    await tester.pumpAndSettle();
    final speaker = app.container.read(speakerProvider) as MemorySpeaker;
    expect(speaker.spoken.last, ('Peace', 'en'));
    expect(find.byTooltip('Stop reading'), findsOneWidget);
    expect(ttsLocale('bn'), 'bn-IN');
    expect(ttsLocale('sa'), 'hi-IN');
  });

  test('alarm sound names cover every bundled sound', () {
    final l = lookupAppLocalizations(const Locale('bn'));
    expect({for (final s in alarmSounds) alarmSoundName(l, s)}.length, alarmSounds.length);
  });

  test('memory notifications allow full screen', () async {
    final n = MemoryLocalNotifications()..fullScreen = false;
    expect(await n.requestFullScreen(), isTrue);
  });
}
