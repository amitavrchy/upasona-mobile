import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upasona/features/scripture/scripture_models.dart';

import 'support/test_app.dart';

Map<String, dynamic> verse(int n, {String? audio}) => {
      'id': 'v$n',
      'textId': 't1',
      'chapter': 2,
      'number': n,
      'devanagari': 'कर्मण्येवाधिकारस्ते $n',
      'transliteration': {'en': 'karmaṇy evādhikāras te'},
      'translation': {'bn': 'কর্মেই তোমার অধিকার', 'en': 'You have a right to action alone'},
      'wordMeanings': [
        {'word': 'karmaṇi', 'meaning': {'en': 'in action'}},
      ],
      'commentaries': [
        {'id': 'c1', 'verseId': 'v$n', 'author': 'Shankara', 'tradition': 'advaita', 'body': {'en': 'Detachment from fruits.'}},
      ],
      'audioUrl': audio,
    };

void main() {
  test('bookmark toggle ops and newest note per verse', () {
    var n = 0;
    String id() => 'b${n++}';
    expect(bookmarkOps([], 'v1', id), [
      {'id': 'b0', 'verseId': 'v1'},
    ]);
    expect(bookmarkOps([
      {'id': 'x', 'verseId': 'v1'},
    ], 'v1', id), [
      {'id': 'x', 'verseId': 'v1', 'deleted': true},
    ]);
    final notes = notesByVerse([
      {'id': 'a', 'verseId': 'v1', 'body': 'old', 'clientUpdatedAt': '2026-01-01'},
      {'id': 'b', 'verseId': 'v1', 'body': 'new', 'clientUpdatedAt': '2026-02-01'},
      {'id': 'c', 'verseId': 'v2', 'body': 'x', 'deleted': true},
    ]);
    expect(notes['v1']?['body'], 'new');
    expect(notes.containsKey('v2'), isFalse);
  });

  testWidgets('texts → chapter reader: bookmark, note, audio, reads; plan day', (tester) async {
    final app = await pumpApp(tester, handler: (k) async => switch (k.key) {
          'GET /scripture/texts' => (200, [
              {'id': 't1', 'slug': 'gita', 'kind': 'gita', 'title': {'en': 'Bhagavad Gita'}, 'description': null, 'tradition': 'x', 'verseCount': 700, 'chapterCount': 18, 'coverUrl': null},
            ]),
          'GET /scripture/texts/gita' => (200, {
              'id': 't1', 'slug': 'gita', 'title': {'en': 'Bhagavad Gita'}, 'verseCount': 700, 'chapterCount': 18,
              'chapters': [{'id': 'ch2', 'number': 2, 'title': {'en': 'Sankhya Yoga'}, 'summary': null, 'verseCount': 72}],
              'plans': [{'id': 'p1', 'slug': 'gita-30', 'textId': 't1', 'title': {'en': 'Gita in 30 days'}, 'description': null, 'days': 30}],
            }),
          'GET /scripture/texts/gita/chapters/2' => (200, {
              'text': {'id': 't1', 'slug': 'gita', 'title': {'en': 'Bhagavad Gita'}},
              'chapter': {'id': 'ch2', 'number': 2, 'title': {'en': 'Sankhya Yoga'}, 'summary': {'en': 'The yoga of knowledge.'}},
              'verses': [verse(47, audio: 'https://cdn/247.mp3'), verse(48)],
            }),
          'GET /scripture/enrollments' => (200, [
              {'id': 'e1', 'planId': 'p0', 'status': 'active', 'plan': {'id': 'p0', 'title': {'en': 'Upanishad week'}, 'days': 7}, 'currentDay': 2, 'todayDone': false, 'progress': 0.14},
            ]),
          'POST /scripture/enrollments' => (200, {}),
          'GET /scripture/progress' => (200, {'lastRead': null, 'texts': [{'textId': 't1', 'read': 12}]}),
          'GET /scripture/enrollments/e1/reading' => (200, {
              'enrollment': {'id': 'e1', 'status': 'active', 'plan': {'title': {'en': 'Upanishad week'}, 'days': 7}, 'currentDay': 2, 'todayDone': false, 'progress': 0.14},
              'day': 2,
              'parts': [{'textId': 't1', 'title': {'en': 'Isha 1'}, 'verses': [verse(1)]}],
            }),
          'POST /scripture/enrollments/e1/days/2/complete' => (200, {}),
          _ => null,
        });
    await app.go(tester, '/scripture');
    expect(find.text('Upanishad week'), findsOneWidget);
    expect(find.text('700 verses · 12/700 read'), findsOneWidget);
    await tester.tap(find.text('Bhagavad Gita'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start plan'));
    await tester.pumpAndSettle();
    expect(app.adapter.calls.any((o) => o.method == 'POST' && o.path == '/scripture/enrollments'), isTrue);
    await tester.tap(find.text('Sankhya Yoga'));
    await tester.pumpAndSettle();
    expect(find.text('कर्मण्येवाधिकारस्ते 47'), findsOneWidget);
    expect(find.text('You have a right to action alone'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Bookmark').first);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove bookmark'), findsOneWidget);
    await tester.tap(find.byTooltip('Add a note').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Nishkama karma');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Nishkama karma'), findsOneWidget);

    await tester.tap(find.text('Word meanings · Commentary').first);
    await tester.pumpAndSettle();
    expect(find.text('Shankara'), findsOneWidget);

    await tester.tap(find.byTooltip('Play').first);
    await tester.pumpAndSettle();
    expect(app.audio.sources.single.toString(), 'https://cdn/247.mp3');

    await tester.pageBack();
    await tester.pumpAndSettle();
    // Edits go through the outbox; the scheduler may already have pushed them.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    final pushed = <String, Set<String>>{};
    for (final o in app.adapter.calls.where((o) => o.method == 'POST' && o.path == '/sync')) {
      for (final e in ((o.data as Map)['changes'] as Map).entries) {
        (pushed[e.key as String] ??= {}).addAll([for (final r in e.value as List) (r as Map)['verseId'] as String]);
      }
    }
    for (final o in await app.store.outbox()) {
      (pushed[o.domain] ??= {}).add(o.record['verseId'] as String);
    }
    expect(pushed.keys.toSet(), {'scripture_bookmarks', 'scripture_notes', 'scripture_reads'});
    expect(pushed['scripture_reads'], {'v47', 'v48'});

    await app.go(tester, '/scripture/plan/e1');
    expect(find.text('Isha 1'), findsOneWidget);
    await tester.tap(find.text("Mark today's reading done"));
    await tester.pumpAndSettle();
    expect(app.adapter.calls.any((o) => o.path == '/scripture/enrollments/e1/days/2/complete'), isTrue);
  });
}
