import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upasona/features/sanskrit/recorder.dart';
import 'package:upasona/features/sanskrit/sanskrit_models.dart';

import 'support/test_app.dart';

class FakeRecorder implements PronunciationRecorder {
  bool recording = false;
  @override
  Future<bool> start() async => recording = true;
  @override
  Future<Recording?> stop() async {
    recording = false;
    return (bytes: Uint8List.fromList([1, 2, 3]), contentType: 'audio/webm', source: 'blob:x');
  }

  @override
  Future<void> dispose() async {}
}

Map<String, dynamic> ex(String id, String type, Map<String, dynamic> data) => {'id': id, 'type': type, 'prompt': {'en': 'Prompt $id'}, 'data': data, 'xp': 5};

void main() {
  test('pairUp, answerFor, canCheck', () {
    var p = pairUp({}, 'a', '1');
    p = pairUp(p, 'b', '1');
    expect(p, {'b': '1'});
    final m = Exercise.fromJson(ex('m', 'matching', {'left': ['a', 'b'], 'right': ['1', '2']}));
    expect(canCheck(m, p), isFalse);
    expect(canCheck(m, {'a': '2', 'b': '1'}), isTrue);
    expect(answerFor(m, {'a': '2'}), {
      'pairs': [
        {'left': 'a', 'right': '2'},
      ],
    });
    final f = Exercise.fromJson(ex('f', 'fill_blank', {'text': 'रामः ___ गच्छति ___'}));
    expect(f.blanks, 2);
    expect(canCheck(f, ['वनं', ' ']), isFalse);
    expect(answerFor(Exercise.fromJson(ex('q', 'mcq', {})), 1), {'choice': 1});
  });

  testWidgets('home → course → lesson exercises → complete; review; test + certificate', (tester) async {
    final app = await pumpApp(tester, overrides: [recorderFactoryProvider.overrideWithValue(FakeRecorder.new)], handler: (k) async => switch (k.key) {
          'GET /sanskrit/courses' => (200, [
              {'id': 'c1', 'slug': 'basics', 'title': {'en': 'Sanskrit basics'}, 'description': {'en': 'Start here'}, 'level': 1, 'lessons': 2},
            ]),
          'GET /sanskrit/word-of-the-day' => (200, {'devanagari': 'धर्मः', 'transliteration': 'dharmaḥ', 'meaning': {'en': 'duty'}}),
          'GET /sanskrit/progress' => (200, {
              'courses': [
                {'courseId': 'c1', 'completed': 1, 'total': 2, 'next': {'id': 'l1'}},
              ],
            }),
          'GET /sanskrit/srs/summary' => (200, {'due': 1, 'total': 3}),
          'GET /sanskrit/srs/due' => (200, [
              {'cardId': 'k1', 'front': 'गजः', 'back': {'en': 'elephant'}},
            ]),
          'POST /sanskrit/srs/review' => (200, {}),
          'GET /sanskrit/courses/basics' => (200, {
              'id': 'c1', 'slug': 'basics', 'title': {'en': 'Sanskrit basics'},
              'units': [
                {'title': {'en': 'Unit 1'}, 'lessons': [{'id': 'l1', 'title': {'en': 'Nouns'}, 'xp': 10}]},
              ],
              'tests': [
                {'id': 't1', 'title': {'en': 'Final test'}, 'passingScore': 70, 'certificate': true},
              ],
            }),
          'GET /sanskrit/lessons/l1' => (200, {
              'id': 'l1', 'title': {'en': 'Nouns'}, 'xp': 10,
              'blocks': [
                {'type': 'text', 'body': {'en': 'Nouns decline by case.'}},
                {'type': 'example', 'devanagari': 'रामः', 'transliteration': 'rāmaḥ', 'meaning': {'en': 'Rama'}},
              ],
              'exercises': [
                ex('e1', 'mcq', {'options': [{'en': 'Nominative'}, {'en': 'Accusative'}]}),
                ex('e2', 'matching', {'left': ['गजः'], 'right': ['elephant']}),
                ex('e3', 'fill_blank', {'text': 'रामः ___'}),
                ex('e4', 'pronunciation', {'text': 'ॐ', 'audioUrl': 'https://cdn/om.mp3'}),
              ],
            }),
          'POST /sanskrit/exercises/e1/answer' || 'POST /sanskrit/exercises/e2/answer' || 'POST /sanskrit/exercises/e3/answer' || 'POST /sanskrit/exercises/e4/answer' =>
            (200, {'correct': k.path.contains('e1'), 'score': 100, 'explanation': {'en': 'Explained'}, 'xp': 5}),
          'POST /sanskrit/recordings/upload-url' => (400, {'message': 'storage not configured'}),
          'POST /sanskrit/lessons/l1/complete' => (200, {'xp': 30}),
          'GET /sanskrit/tests/t1' => (200, {
              'id': 't1', 'title': {'en': 'Final test'}, 'passingScore': 70,
              'exercises': [ex('q1', 'mcq', {'options': [{'en': 'A'}, {'en': 'B'}]})],
            }),
          'POST /sanskrit/tests/t1/submit' => (200, {
              'score': 100, 'passed': true, 'xp': 50,
              'certificate': {'code': 'ABC123', 'title': 'Sanskrit basics', 'recipientName': 'Ananya', 'score': 100, 'issuedAt': '2026-12-01T00:00:00Z'},
            }),
          _ => null,
        });
    await app.go(tester, '/sanskrit');
    expect(find.text('धर्मः'), findsOneWidget);
    expect(find.text('Sanskrit basics'), findsOneWidget);
    expect(find.text('1 due'), findsOneWidget);

    // SRS review
    await tester.tap(find.text('Review cards'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show answer'));
    await tester.pumpAndSettle();
    expect(find.text('elephant'), findsOneWidget);
    await tester.tap(find.text('Good'));
    await tester.pumpAndSettle();
    final review = app.adapter.calls.singleWhere((o) => o.path == '/sanskrit/srs/review');
    expect((review.data as Map)['grade'], 4);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Course → lesson
    await tester.tap(find.text('Sanskrit basics'));
    await tester.pumpAndSettle();
    expect(find.text('Final test'), findsOneWidget);
    await tester.tap(find.text('Nouns'));
    await tester.pumpAndSettle();
    expect(find.text('Nouns decline by case.'), findsOneWidget);
    await tester.tap(find.text('Start lesson'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nominative'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('गजः'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('elephant'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(find.text('Not quite'), findsOneWidget);
    expect((app.adapter.calls.last.data as Map)['answer'], {
      'pairs': [
        {'left': 'गजः', 'right': 'elephant'},
      ],
    });
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('blank0')), 'वनं');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Listen'));
    await tester.pumpAndSettle();
    expect(app.audio.sources.last.toString(), 'https://cdn/om.mp3');
    await tester.tap(find.text('Record'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stop'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sounded right'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    final pron = app.adapter.calls.lastWhere((o) => o.path == '/sanskrit/exercises/e4/answer');
    expect(pron.data, {'answer': {'score': 90}});
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Lesson complete'), findsOneWidget);
    expect(find.text('+30 XP'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Test → certificate
    await tester.tap(find.text('Final test'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check (1/1)'));
    await tester.pumpAndSettle();
    expect(find.text('Passed'), findsOneWidget);
    expect(find.textContaining('http://localhost:3002/certificates/ABC123'), findsWidgets);
    final submit = app.adapter.calls.singleWhere((o) => o.path == '/sanskrit/tests/t1/submit');
    expect(((submit.data as Map)['answers'] as List).single, {'exerciseId': 'q1', 'answer': {'choice': 1}});
  });
}
