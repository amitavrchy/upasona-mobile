import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upasona/features/chat/chat_data.dart';

import 'support/fake_adapter.dart';
import 'support/test_app.dart';

String sse(String event, Object data) => 'event: $event\ndata: ${jsonEncode(data)}\n\n';

const cite = {'n': 1, 'documentId': 'd1', 'title': 'Bhagavad Gita', 'url': 'upasona:library/b1', 'page': 12, 'tradition': 'general', 'license': 'cc', 'citedText': 'You have a right to action alone'};

void main() {
  test('SSE parsing, events and segments', () {
    final p = parseSse('${sse('delta', {'text': 'Do your duty'})}event: citation\ndata: {"n":1');
    expect(p.events.single.event, 'delta');
    expect(p.rest, 'event: citation\ndata: {"n":1');
    var t = const Turn(key: 'k', question: 'q');
    t = t.apply((event: 'meta', data: {'conversationId': 'c1', 'messageId': 'm1', 'sources': []}));
    t = t.apply((event: 'delta', data: {'text': 'Do your duty'}));
    t = t.apply((event: 'citation', data: cite));
    t = t.apply((event: 'delta', data: {'text': ' without attachment.'}));
    expect(segments(t.text, t.marks), ['Do your duty', 1, ' without attachment.']);
    t = t.apply((event: 'done', data: {'status': 'answered', 'messageId': 'm1', 'conversationId': 'c1', 'citations': []}));
    expect((t.streaming, t.status, t.citations.single.title), (false, 'answered', 'Bhagavad Gita'));
    expect(sourceTarget(Citation.fromJson(cite)), '/library/b1');
    expect(sourceTarget(Citation.fromJson({'url': 'https://x.org/a'})), 'https://x.org/a');
  });

  testWidgets('ask streams an answer with citations, feedback, history; 429 message', (tester) async {
    var limited = false;
    final app = await pumpApp(tester, handler: (k) async => switch (k.key) {
          'POST /chat/ask' => limited
              ? (429, {'message': 'Too many'})
              : (200, RawBody(
                  sse('meta', {'conversationId': 'c1', 'messageId': 'm1', 'sources': []}) +
                      sse('delta', {'text': 'Do your duty'}) +
                      sse('citation', cite) +
                      sse('delta', {'text': ' without attachment.'}) +
                      sse('done', {'status': 'answered', 'messageId': 'm1', 'conversationId': 'c1', 'citations': [cite]}),
                )),
          'POST /chat/messages/m1/feedback' => (201, {}),
          'GET /chat/conversations' => (200, [
              {'id': 'c0', 'title': 'Old question', 'updatedAt': '2026-12-01T10:00:00Z'},
            ]),
          'GET /chat/conversations/c0' => (200, {
              'id': 'c0',
              'messages': [
                {'id': 'm0', 'question': 'Who is Arjuna?', 'answer': 'A Pandava prince.', 'status': 'answered', 'citations': [], 'feedback': null, 'createdAt': 'x'},
              ],
            }),
          _ => null,
        });
    await app.go(tester, '/chat');
    await tester.enterText(find.byType(TextField), 'What is karma yoga?');
    await tester.tap(find.byTooltip('Ask'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('What is karma yoga?'), findsOneWidget);
    expect(find.textContaining('Do your duty', findRichText: true), findsOneWidget);
    expect(find.text('[1] Bhagavad Gita, p. 12'), findsOneWidget);
    final body = app.adapter.calls.firstWhere((o) => o.path == '/chat/ask').data as Map;
    expect(body['stream'], true);

    await tester.tap(find.text('[1] Bhagavad Gita, p. 12'));
    await tester.pumpAndSettle();
    expect(find.text('“You have a right to action alone”'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Helpful'));
    await tester.pumpAndSettle();
    expect(app.adapter.calls.where((o) => o.path == '/chat/messages/m1/feedback').single.data, {'rating': 1});

    limited = true;
    await tester.enterText(find.byType(TextField), 'Another one');
    await tester.tap(find.byTooltip('Ask'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.textContaining('many questions'), findsOneWidget);
    expect((app.adapter.calls.lastWhere((o) => o.path == '/chat/ask').data as Map)['conversationId'], 'c1');

    await tester.tap(find.byTooltip('Past conversations'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Old question'));
    await tester.pumpAndSettle();
    expect(find.text('Who is Arjuna?'), findsOneWidget);
    expect(find.textContaining('Pandava', findRichText: true), findsOneWidget);
  });
}
