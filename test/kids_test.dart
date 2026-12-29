import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upasona/app/router.dart';
import 'package:upasona/data/models/user.dart';
import 'package:upasona/features/auth/auth_controller.dart';
import 'package:upasona/features/kids/kids_data.dart';

import 'support/test_app.dart';

Map<String, dynamic> lt(String s) => {'en': s};

void main() {
  test('time left, gate pass, kid-mode redirect', () {
    expect(minutesLeft(null, '2026-12-14', null), isNull);
    expect(minutesLeft((date: '2026-12-14', seconds: 600), '2026-12-14', 30), 20);
    expect(minutesLeft((date: '2026-12-13', seconds: 6000), '2026-12-14', 30), 30);
    expect(minutesLeft((date: '2026-12-14', seconds: 6000), '2026-12-14', 30), 0);
    final now = DateTime(2026, 1, 1, 12);
    expect(passValid((token: 't', expiresAt: now.add(const Duration(minutes: 1))), now), isTrue);
    expect(passValid((token: 't', expiresAt: now.add(const Duration(seconds: 5))), now), isFalse);
    const me = SignedIn(Me(id: 'u', role: 'user'));
    expect(redirectFor('/', onboarded: true, auth: me, kidMode: true), '/kids');
    expect(redirectFor('/kids/parents', onboarded: true, auth: me, kidMode: true), isNull);
  });

  testWidgets('stories → read pages → lesson + quiz; parents gate → kid mode on/off', (tester) async {
    final app = await pumpApp(tester, handler: (k) async => switch (k.key) {
          'GET /me/kids/settings' => (200, {'hasPin': false, 'childAge': null, 'dailyLimitMinutes': null}),
          'GET /me/kids/progress' => (200, []),
          'GET /kids/stories' => (200, [
              {'id': 's1', 'slug': 's1', 'title': lt('Brave Prahlad'), 'summary': null, 'coverUrl': null, 'ageMin': 4, 'ageMax': 8, 'readingMinutes': 5, 'tags': [], 'hasAudio': true, 'questions': 1},
            ]),
          'GET /kids/stories/s1' => (200, {
              'id': 's1',
              'slug': 's1',
              'title': lt('Brave Prahlad'),
              'ageMin': 4,
              'ageMax': 8,
              'pages': [
                {'text': lt('Once upon a time'), 'imageUrl': null},
                {'text': lt('Prahlad prayed'), 'imageUrl': null},
              ],
              'audio': {'bn': 'https://cdn/s1.mp3'},
              'moral': lt('Faith gives courage'),
              'quiz': [
                {'index': 0, 'prompt': lt('Who prayed?'), 'options': [lt('Prahlad'), lt('Ravana')]},
              ],
            }),
          'PUT /me/kids/progress/s1' => (200, {}),
          'POST /kids/stories/s1/quiz' => (200, {
              'score': 1,
              'total': 1,
              'results': [
                {'index': 0, 'correct': true, 'correctIndex': 0},
              ],
              'moral': lt('Faith gives courage'),
            }),
          'GET /kids/gate/challenge' => (200, {'challengeId': 'c1', 'question': lt('What is 7 × 8?'), 'expiresIn': 120}),
          'POST /kids/gate/challenge/verify' => (k.body as Map)['answer'] == 56
              ? (200, {'gateToken': 'g1', 'expiresAt': DateTime.now().add(const Duration(minutes: 5)).toUtc().toIso8601String()})
              : (403, {'message': 'wrong'}),
          _ => null,
        });
    await app.go(tester, '/kids');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('Brave Prahlad'), findsOneWidget);
    await tester.tap(find.text('Brave Prahlad'));
    await tester.pumpAndSettle();
    expect(find.text('Once upon a time'), findsOneWidget);
    await tester.tap(find.byTooltip('Listen to the story'));
    await tester.pumpAndSettle();
    expect(app.audio.sources.single.toString(), 'https://cdn/s1.mp3');
    await tester.tap(find.byTooltip('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Page 2 of 2'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Faith gives courage'), findsOneWidget);
    expect(app.adapter.calls.lastWhere((o) => o.path == '/me/kids/progress/s1').data, {'lastPage': 1, 'completed': true});
    await tester.tap(find.text('Prahlad'));
    await tester.pump();
    await tester.tap(find.text('Check my answers'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 1 right!'), findsOneWidget);
    await tester.tap(find.text('More stories'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('For parents'));
    await tester.pumpAndSettle();
    expect(find.text('What is 7 × 8?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '54');
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(find.text('That is not right. Here is a new question.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '56');
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start kid mode'));
    await tester.pumpAndSettle();
    expect(app.container.read(kidModeProvider), isTrue);
    await app.go(tester, '/scripture', push: false);
    await tester.pumpAndSettle();
    expect(find.text('Kids corner'), findsOneWidget);

    await tester.tap(find.byTooltip('For parents'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '56');
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave kid mode'));
    await tester.pumpAndSettle();
    expect(app.container.read(kidModeProvider), isFalse);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
