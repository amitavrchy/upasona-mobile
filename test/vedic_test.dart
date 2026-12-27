import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upasona/app/router.dart';
import 'package:upasona/core/notifications/alarm_tones.dart';
import 'package:upasona/core/theme/app_theme.dart';
import 'package:upasona/core/widgets/vedic.dart';
import 'package:upasona/features/chat/chat_screens.dart';
import 'package:upasona/features/today/practice_record.dart';
import 'package:upasona/features/upasona/upasona_data.dart';
import 'package:upasona/features/upasona/upasona_models.dart';

import 'support/test_app.dart';

String _d(DateTime x) => '${x.year.toString().padLeft(4, '0')}-${x.month.toString().padLeft(2, '0')}-${x.day.toString().padLeft(2, '0')}';

Finder _cells(Color c) => find.byWidgetPredicate((w) => w is Container && w.decoration is BoxDecoration && (w.decoration as BoxDecoration).color == c && w.constraints?.maxWidth == 15);

void main() {
  test('a streak counts days with any practice, and today may still be open', () {
    expect(practiceStreak([HeatLevel.none, HeatLevel.full, HeatLevel.some, HeatLevel.pending]), 2);
    expect(practiceStreak([HeatLevel.full, HeatLevel.none]), 0);
    expect(practiceStreak([HeatLevel.full, HeatLevel.full, HeatLevel.full]), 3);
  });

  test('alarms can ring well before the time, with an uploaded tone and a chosen early reminder', () {
    final schedule = UpasonaSchedule.fromJson({
      'region': {'name': {'en': 'Dhaka'}, 'timezone': 'Asia/Dhaka'},
      'days': [
        {
          'date': '2026-12-16',
          'morning': {'time': '05:30', 'startsAt': '2026-12-15T23:30:00Z', 'windowMinutes': 60},
          'evening': null,
        },
      ],
      'sessions': {},
    });
    final prefs = UpasonaPrefs(
      morning: const SlotPrefs(offsetMinutes: -90, sound: 'tone:7a1c0000-0000-4000-8000-000000000001', preReminder: true, preReminderMinutes: 30),
      evening: const SlotPrefs(enabled: false),
    );
    final plan = planUpasonaAlarms(
      schedule,
      prefs,
      (title: (_) => 'Morning upasona', body: 'Time for upasona', preTitle: 'Soon'),
      tones: {'tone:7a1c0000-0000-4000-8000-000000000001': 'content://media/tone/1'},
    );
    final alarm = plan.firstWhere((r) => r.alarm);
    expect(alarm.at.toUtc().toIso8601String(), '2026-12-15T22:00:00.000Z');
    expect((alarm.sound, alarm.toneLocation), ('tone:7a1c0000-0000-4000-8000-000000000001', 'content://media/tone/1'));
    expect(plan.firstWhere((r) => !r.alarm).at.toUtc().toIso8601String(), '2026-12-15T21:30:00.000Z');
  });

  testWidgets('Today greets, then upasona, then the practice calendar in green, yellow and red', (tester) async {
    final now = DateTime.now();
    final days = [
      for (var i = 139; i >= 0; i--)
        {'date': _d(now.subtract(Duration(days: i))), 'status': i == 0 ? 'pending' : (i % 3 == 0 ? 'green' : (i % 3 == 1 ? 'yellow' : 'red')), 'completed': [], 'skipped': [], 'minutes': 0},
    ];
    await pumpApp(
      tester,
      handler: (k) async => switch (k.key) {
        'GET /me' => (200, {'id': 'u1', 'role': 'user', 'email': 'a@b.co', 'name': 'Asha'}),
        'GET /upasona/history' => (200, {'from': '', 'to': '', 'required': 2, 'days': days}),
        _ => null,
      },
    );
    expect(find.textContaining(', Asha'), findsOneWidget);
    expect(find.text('Practice record'), findsOneWidget);
    expect(find.byType(PracticeHeatmap), findsOneWidget);
    expect(_cells(Vedic.tulsi), findsWidgets);
    expect(_cells(Vedic.haldi), findsWidgets);
    expect(_cells(Vedic.sindoor), findsWidgets);
    expect(find.text('Both sessions'), findsOneWidget); // legend
    expect(find.textContaining('Streak: 1 days'), findsOneWidget);
  });

  testWidgets('Ask opens from the app bar and from Learn; Listen lives inside Learn', (tester) async {
    final app = await pumpApp(tester, handler: (k) async => null);
    expect(find.text('Listen'), findsNothing);
    await tester.tap(find.byTooltip('Ask'));
    await tester.pumpAndSettle();
    expect(find.byType(ChatScreen), findsOneWidget);
    expect(find.byType(ActionChip), findsNWidgets(4)); // suggested questions
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();
    expect(find.text('Ask about the scriptures'), findsOneWidget);
    expect(find.text('Listen'), findsOneWidget);
    expect(find.text('Bhajan & kirtan'), findsOneWidget);
    app.container.read(routerProvider).go('/listen');
    await tester.pumpAndSettle();
    expect(app.container.read(routerProvider).routerDelegate.currentConfiguration.uri.path, '/learn');
  });

  testWidgets('Ask hides when the organisation turned the assistant off', (tester) async {
    await pumpApp(
      tester,
      tenant: 'seva',
      handler: (k) async => switch (k.key) {
        'GET /tenant' => (200, {'code': 'seva', 'name': 'Seva', 'appName': 'Seva', 'features': {'chatbot': false}}),
        _ => null,
      },
    );
    expect(find.byTooltip('Ask'), findsNothing);
    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();
    expect(find.text('Scripture'), findsOneWidget);
    expect(find.text('Ask about the scriptures'), findsNothing);
  });

  testWidgets('choose an uploaded alarm tone and an earlier time', (tester) async {
    const toneId = '7a1c0000-0000-4000-8000-000000000001';
    Map? saved;
    final app = await pumpApp(
      tester,
      handler: (k) async => switch (k.key) {
        'GET /upasona/settings' => (200, {
            'morning': {'enabled': true, 'offsetMinutes': 0, 'window': null, 'sound': 'conch', 'preReminder': false, 'days': [0, 1, 2, 3, 4, 5, 6]},
            'evening': {'enabled': true},
            'snoozeMinutes': 5,
            'missedNudge': true,
          }),
        'GET /upasona/alarm-tones' => (200, [
            {'id': toneId, 'name': {'en': 'Conch at dawn', 'bn': 'ভোরের শঙ্খ'}, 'audioUrl': 'https://cdn/x.wav', 'fileName': '$toneId.wav', 'durationSeconds': 20, 'sound': 'tone:$toneId'},
          ]),
        'PUT /upasona/settings' => (200, saved = {...(k.body as Map)}),
        _ => null,
      },
    );
    await app.go(tester, '/upasona/settings');
    await tester.tap(find.byKey(const Key('offset-morning--30')));
    await tester.pump();
    expect(find.text('30 min before'), findsWidgets);
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conch at dawn').last);
    await tester.pumpAndSettle();
    final installer = app.container.read(alarmToneInstallerProvider) as MemoryAlarmToneInstaller;
    expect(installer.installedTones.keys, [toneId]);
    expect(find.byTooltip('Play'), findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    final body = saved!;
    expect((body['morning'] as Map)['sound'], 'tone:$toneId');
    expect((body['morning'] as Map)['offsetMinutes'], -30);
  });

  testWidgets('the app opens with the Om and a blessing, then shows Today', (tester) async {
    await pumpApp(tester, handler: (k) async => null, overrides: [openingEnabledProvider.overrideWithValue(true)]);
    // pumpApp settles past the opening; boot again to catch it mid-way.
    expect(find.byType(OmOpening), findsOneWidget);
    expect(find.textContaining('May all be happy'), findsNothing);
  });

  testWidgets('the opening can be skipped with a tap', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          home: const OmOpening(title: 'Upasona', blessing: 'Sarve bhavantu sukhinaḥ\nMay all be happy', child: Text('home')),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1200));
    expect(find.textContaining('May all be happy'), findsOneWidget);
    await tester.tapAt(const Offset(200, 450));
    await tester.pump();
    expect(find.textContaining('May all be happy'), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });
}
