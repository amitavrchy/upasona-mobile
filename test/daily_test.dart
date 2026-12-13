import 'package:flutter_test/flutter_test.dart';
import 'package:upasona/features/daily/daily.dart';

import 'support/test_app.dart';

Map<String, dynamic> day(String date, String s) => {
      'date': date,
      'mantra': {'id': 'm$s', 'sanskrit': 'ॐ नमः शिवाय $s', 'transliteration': {'en': 'om namah shivaya'}, 'meaning': {'en': 'Salutations to Shiva $s'}, 'audioUrl': 'https://cdn/m.mp3'},
      'motivation': {'kind': 'quote', 'body': {'en': 'Be steady $s'}, 'author': 'Vivekananda'},
    };

void main() {
  test('share text and local date', () {
    final d = DailyEntry.fromJson(day('2026-12-13', '1'));
    expect(dailyShareText(d, 'en', 'Upasona'), 'ॐ नमः शिवाय 1\nom namah shivaya\nSalutations to Shiva 1\n\nBe steady 1 — Vivekananda\n\nUpasona');
    expect(localDate(DateTime(2026, 3, 5)), '2026-03-05');
  });

  testWidgets('Today card from the widget feed → /daily with audio and day navigation; offline cache', (tester) async {
    final today = localDate();
    final tomorrow = localDate(DateTime.now().add(const Duration(days: 1)));
    final yesterday = localDate(DateTime.now().subtract(const Duration(days: 1)));
    var online = true;
    final app = await pumpApp(tester, handler: (k) async => switch (k.key) {
          'GET /daily/widget' => online ? (200, {'generatedAt': 'x', 'days': [day(today, '1'), day(tomorrow, '2')]}) : (503, {'message': 'down'}),
          'GET /daily/today' => (200, day(k.query['date'] as String, '0')),
          _ => null,
        });
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('ॐ नमः शिवाय 1'), findsOneWidget);
    expect(find.text('“Be steady 1” — Vivekananda'), findsOneWidget);
    await tester.tap(find.text('ॐ नमः शिवाय 1'));
    await tester.pumpAndSettle();
    expect(find.text('Salutations to Shiva 1'), findsOneWidget);
    await tester.tap(find.text('Listen'));
    await tester.pumpAndSettle();
    expect(app.audio.sources.last.toString(), 'https://cdn/m.mp3');
    await tester.tap(find.byTooltip('Next day'));
    await tester.pumpAndSettle();
    expect(find.text('ॐ नमः शिवाय 2'), findsOneWidget);
    await tester.tap(find.byTooltip('Previous day'));
    await tester.tap(find.byTooltip('Previous day'));
    await tester.pumpAndSettle();
    expect(find.text('ॐ नमः शिवाय 0'), findsOneWidget);
    expect(app.adapter.calls.where((o) => o.path == '/daily/today').single.queryParameters['date'], yesterday);

    online = false;
    app.container.invalidate(dailyFeedProvider);
    await tester.pageBack();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('Salutations to Shiva 1'), findsOneWidget);
  });
}
