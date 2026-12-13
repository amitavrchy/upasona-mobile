import 'package:flutter_test/flutter_test.dart';
import 'package:upasona/data/models/localized.dart';
import 'package:upasona/features/quiz/quiz_data.dart';

import 'support/test_app.dart';

Map<String, dynamic> lt(String s) => {'en': s};

void main() {
  test('levels and payload', () {
    expect(levelOf(0), 1);
    expect(levelOf(50), 2);
    expect(levelProgress(100), (level: 2, ratio: 0.3333333333333333, toNext: 100));
    expect(percent(2, 3), 67);
    final qs = [Question('a', const LocalizedText({'en': 'x'}), const []), Question('b', const LocalizedText({'en': 'y'}), const [])];
    expect(answersPayload(qs, {'b': 1}), [
      {'questionId': 'a', 'choice': null},
      {'questionId': 'b', 'choice': 1},
    ]);
  });

  testWidgets('home → daily quiz → answer, submit, review; badges and leaderboard', (tester) async {
    final app = await pumpApp(tester, handler: (k) async => switch (k.key) {
          'GET /me/gamification' => (200, {
              'xp': {'total': 120, 'quiz': 100, 'sanskrit': 20},
              'level': 2,
              'streaks': {'quiz': {'current': 3, 'longest': 5}, 'sanskrit': {'current': 0, 'longest': 0}},
              'badges': [
                {'id': 'b1', 'slug': 'first', 'name': lt('First quiz'), 'description': null, 'earned': true, 'awardedAt': '2026-12-01T00:00:00Z'},
                {'id': 'b2', 'slug': 'ten', 'name': lt('Ten quizzes'), 'description': null, 'earned': false},
              ],
            }),
          'GET /quiz/daily' => (200, {'id': 'q1', 'slug': 'd', 'title': lt('Gita basics'), 'date': '2026-12-14', 'questionCount': 2, 'timeLimitSeconds': null}),
          'GET /quiz/categories' => (200, []),
          'GET /quiz/topics' => (200, []),
          'POST /quiz/q1/start' => (200, {
              'attemptId': 'at1',
              'quiz': {'id': 'q1', 'slug': 'd', 'kind': 'daily', 'title': lt('Gita basics'), 'timeLimitSeconds': null, 'xpPerCorrect': 10},
              'questions': [
                {'id': 'x1', 'type': 'mcq', 'question': lt('Who spoke the Gita?'), 'options': [lt('Krishna'), lt('Arjuna')]},
                {'id': 'x2', 'type': 'true_false', 'question': lt('The Gita has 18 chapters'), 'options': [lt('True'), lt('False')]},
              ],
            }),
          'POST /quiz/attempts/at1/submit' => (200, {
              'attemptId': 'at1',
              'correct': 1,
              'total': 2,
              'late': false,
              'xp': 10,
              'results': [
                {'questionId': 'x1', 'choice': 0, 'correctIndex': 0, 'correct': true, 'explanation': null},
                {'questionId': 'x2', 'choice': null, 'correctIndex': 0, 'correct': false, 'explanation': lt('It has 18.')},
              ],
              'newBadges': [
                {'id': 'b1', 'slug': 'first', 'name': lt('First quiz'), 'description': null},
              ],
              'streak': {'current': 4, 'longest': 5},
            }),
          'GET /leaderboards/quiz' => (200, {
              'source': 'quiz',
              'period': 'week',
              'entries': [
                {'rank': 1, 'name': 'Asha', 'xp': 300, 'isMe': false},
                {'rank': 2, 'name': 'Me', 'xp': 120, 'isMe': true},
              ],
              'me': {'rank': 2, 'xp': 120},
            }),
          _ => null,
        });
    await app.go(tester, '/quiz');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('Level 2'), findsOneWidget);
    expect(find.text('3-day streak'), findsOneWidget);
    expect(find.text('1/2 badges'), findsOneWidget);
    await tester.tap(find.text('Start quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 2'), findsOneWidget);
    await tester.tap(find.text('Krishna'));
    await tester.pump();
    expect(find.text('1/2 answered'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('See results'));
    await tester.pumpAndSettle();
    expect(app.adapter.calls.last.data, {
      'answers': [
        {'questionId': 'x1', 'choice': 0},
        {'questionId': 'x2', 'choice': null},
      ],
    });
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('+10 XP'), findsOneWidget);
    expect(find.text('New badges!'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('It has 18.'), 200);
    expect(find.textContaining('Correct answer: True'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Leaderboards'));
    await tester.pumpAndSettle();
    expect(find.text('Your rank: #2 · 120 XP'), findsOneWidget);
    expect(find.text('Me (You)'), findsOneWidget);
  });
}
