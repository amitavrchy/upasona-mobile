import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Step;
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
import 'package:upasona/features/pranayam/pranayam_models.dart';

import 'audio_test.dart' show FakeEngine;
import 'auth_test.dart' show FakePerms;
import 'notifications_test.dart' show FakePush;
import 'support/fake_adapter.dart';

const ratio = LevelConfig(level: Level.beginner, inhale: 4, holdIn: 2, exhale: 6, holdOut: 0, rounds: 3, restSeconds: 5);

final types = {
  'disclaimer': {'en': 'Consult a teacher if unsure.'},
  'types': [
    {
      'id': 'ty1',
      'slug': 'bhastrika',
      'name': {'en': 'Bhastrika'},
      'summary': {'en': 'Bellows breath'},
      'warningLevel': 'strong',
      'technique': 'rapid',
      'contraindications': {'en': 'Not in pregnancy'},
      'levels': [
        {'level': 'beginner', 'inhale': 0, 'holdIn': 0, 'exhale': 0, 'holdOut': 0, 'rounds': 3, 'restSeconds': 10, 'strokesPerRound': 15},
      ],
    },
    {
      'id': 'ty2',
      'slug': 'anulom-vilom',
      'name': {'en': 'Anulom Vilom'},
      'warningLevel': 'normal',
      'technique': 'ratio',
      'levels': [
        {'level': 'beginner', 'inhale': 4, 'holdIn': 0, 'exhale': 4, 'holdOut': 0, 'rounds': 5, 'restSeconds': 0},
      ],
    },
  ],
};

void main() {
  test('steps, totals, position and rounds done', () {
    final steps = buildSteps(false, ratio);
    expect(steps.map((s) => s.phase).take(4), [Phase.inhale, Phase.holdIn, Phase.exhale, Phase.rest]);
    expect(steps.where((s) => s.phase == Phase.rest).length, 2); // no rest after the last round
    expect(totalSeconds(steps), 3 * 12 + 2 * 5);
    final at = stepAt(steps, 5);
    expect(at.step?.phase, Phase.holdIn);
    expect(at.remaining, 1);
    expect(roundsDone(steps, 11), 0);
    expect(roundsDone(steps, 12.5), 1); // in round 1's rest
    expect(roundsDone(steps, 1000), 3);
    expect(stepAt(steps, 1000).done, isTrue);
    final rapid = buildSteps(true, const LevelConfig(level: Level.beginner, rounds: 2, strokesPerRound: 30));
    expect(rapid.map((s) => s.seconds), [30, 30]);
    expect(rapid.first.strokes, 30);
    expect(scaleFor(Phase.inhale), greaterThan(scaleFor(Phase.exhale)));
  });

  test('strong techniques need their own acknowledgement', () {
    final t = PranayamType.fromJson((types['types'] as List).first as Map<String, dynamic>);
    expect(t.requiredAcks, ['general', 'ty1']);
    expect(t.rapid, isTrue);
  });

  testWidgets('list → detail → safety gate → breathing → finish', (tester) async {
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'settings.language': 'en', 'settings.onboarded': true});
    final prefs = await SharedPreferences.getInstance();
    final tokens = MemoryTokenStore();
    final adapter = FakeAdapter((o) async => switch (o.path) {
          '/pranayam/types' => (200, types),
          _ => (404, {'message': 'nope'}),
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
    await tester.pumpAndSettle();
    c.read(routerProvider).push('/pranayam');
    await tester.pumpAndSettle();
    expect(find.text('Consult a teacher if unsure.'), findsOneWidget);
    await tester.tap(find.text('Bhastrika'));
    await tester.pumpAndSettle();
    expect(find.text('3 rounds · 1:05'), findsOneWidget);
    await tester.tap(find.byTooltip('+'));
    await tester.pump();
    expect(find.text('4 rounds · 1:30'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.textContaining('strong practice'), findsOneWidget);
    final startInDialog = find.descendant(of: find.byType(AlertDialog), matching: find.widgetWithText(FilledButton, 'Start'));
    expect(tester.widget<FilledButton>(startInDialog).onPressed, isNull);
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    await tester.tap(startInDialog);
    await tester.pumpAndSettle();
    expect(prefs.getStringList('pranayam.acks'), containsAll(['general', 'ty1']));
    expect(find.text('Round 1 of 4'), findsOneWidget);
    expect(find.text('Exhale sharply'), findsOneWidget);

    await tester.tap(find.text('Pause'));
    await tester.pump();
    expect(find.text('Resume'), findsOneWidget);
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(find.text('Practice complete'), findsOneWidget);
    expect(find.text('Sign in to save your practice'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    // Already acknowledged: Start goes straight to the session.
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Round 1 of 4'), findsOneWidget);
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
  });
}
