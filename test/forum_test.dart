import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upasona/features/community/forum.dart';

import 'support/test_app.dart';

Map<String, dynamic> author(String id) => {'id': id, 'name': 'User $id'};

void main() {
  test('tags and votes', () {
    expect(parseTags('Ab, ab ,x,,cd'), ['ab', 'cd']);
    expect(nextVote(1, 1), 0);
    expect(nextVote(0, -1), -1);
  });

  testWidgets('list → post → vote, answer, report; new post', (tester) async {
    final app = await pumpApp(tester, handler: (k) async => switch (k.key) {
          'GET /forum/categories' => (200, [
              {'id': 'cat1', 'slug': 'gita', 'name': {'en': 'Gita'}, 'description': null, 'locked': false, 'posts': 1},
            ]),
          'GET /forum/posts' => (200, [
              {
                'id': 'p1', 'categoryId': 'cat1', 'title': 'What is dharma?', 'excerpt': 'Asking', 'tags': ['dharma'], 'answerCount': 1, 'score': 2,
                'accepted': false, 'pinned': false, 'locked': false, 'createdAt': '2026-12-01T00:00:00Z', 'lastActivityAt': '2026-12-02T00:00:00Z', 'author': author('u2'),
              },
            ]),
          'GET /forum/posts/p1' => (200, {
              'id': 'p1', 'categoryId': 'cat1', 'userId': 'u2', 'title': 'What is dharma?', 'body': 'Please explain dharma.', 'tags': ['dharma'], 'status': 'published',
              'answerCount': 1, 'score': 2, 'acceptedAnswerId': null, 'pinned': false, 'lockedAt': null, 'editedAt': null, 'createdAt': '2026-12-01T00:00:00Z',
              'author': author('u2'), 'myVote': 0,
              'answers': [
                {'id': 'a1', 'postId': 'p1', 'userId': 'u3', 'body': 'Righteous duty.', 'status': 'published', 'score': 0, 'editedAt': null, 'createdAt': '2026-12-02T00:00:00Z', 'author': author('u3'), 'accepted': false, 'myVote': 0},
              ],
            }),
          'PUT /forum/post/p1/vote' => (200, {'score': 3, 'myVote': 1}),
          'POST /forum/posts/p1/answers' => (201, {'id': 'a2', 'moderation': 'held_for_review'}),
          'POST /forum/answer/a1/report' => (201, {}),
          'POST /forum/posts' => (201, {'id': 'p1', 'moderation': 'approved'}),
          _ => null,
        });
    await app.go(tester, '/forum');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    await tester.tap(find.text('What is dharma?'));
    await tester.pumpAndSettle();
    expect(find.text('Righteous duty.'), findsOneWidget);
    await tester.tap(find.byTooltip('Upvote').first);
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);
    await tester.tap(find.text('Report').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Off topic'));
    await tester.tap(find.widgetWithText(FilledButton, 'Report'));
    await tester.pumpAndSettle();
    expect(app.adapter.calls.lastWhere((o) => o.path.endsWith('/report')).data, {'reason': 'off_topic'});
    await tester.scrollUntilVisible(find.widgetWithText(TextField, 'Your answer'), 200, scrollable: find.byType(Scrollable).last);
    await tester.enterText(find.widgetWithText(TextField, 'Your answer'), 'Dharma sustains.');
    await tester.tap(find.text('Post answer'));
    await tester.pumpAndSettle();
    expect(app.adapter.calls.lastWhere((o) => o.path == '/forum/posts/p1/answers').data, {'body': 'Dharma sustains.'});
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Your post is waiting for a moderator.'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ask the community'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gita').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Karma and bhakti');
    await tester.enterText(find.widgetWithText(TextField, 'Details'), 'How do these paths relate?');
    await tester.enterText(find.widgetWithText(TextField, 'Tags (comma separated)'), 'Karma, Bhakti');
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    final body = app.adapter.calls.lastWhere((o) => o.method == 'POST' && o.path == '/forum/posts').data as Map;
    expect(body['tags'], ['karma', 'bhakti']);
    expect(body['categoryId'], 'cat1');
  });
}
