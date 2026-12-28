import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upasona/core/tenant/tenant.dart';
import 'package:upasona/features/community/events.dart';
import 'package:upasona/features/nityakarma/nityakarma_data.dart';
import 'package:upasona/features/nityakarma/nityakarma_search.dart';

import 'support/test_app.dart';

void main() {
  test('the texts are complete', () {
    expect(sandhyaSteps, hasLength(12));
    expect([for (final i in [3, 4, 7]) sandhyaSteps[i].verses.length], [10, 8, 6]);
    expect(nityakarmaRites, hasLength(34));
    expect(nityakarmaRites.expand((r) => r.verses), hasLength(77));
  });

  group('search', () {
    int? first(String q) => searchNityakarma(q).firstOrNull?.$1;

    test('nothing typed shows all, in order', () {
      expect([for (final (no, _) in searchNityakarma('  ')) no], [for (var i = 1; i <= 34; i++) i]);
      expect(searchNityakarma('qwerty'), isEmpty);
    });

    test('Bangla, whatever the spelling or keyboard', () {
      expect(first('স্নান'), 10);
      expect(first('শান্তি পাঠ'), 26);
      expect(first('শ\u09DFন'), 32); // য় as one character
      expect(first('পরিক্ষা'), 22);
      expect(first('ঔষধি'), 15);
      expect(first('গোসল'), 10); // an everyday word the text does not use
    });

    test('Banglish, in the spellings people use', () {
      const spelt = {
        1: ['gayatri', 'gaytri', 'gayotri mantra', 'Gayatri Montro'],
        3: ['mohamrittunjoy', 'mahamrityunjaya', 'moha mrittunjoy'],
        10: ['snan', 'snaan', 'gosol'],
        11: ['bostro', 'vastra'],
        13: ['ahar', 'khabar', 'khabar age'],
        14: ['aharer pore'],
        15: ['oushodh', 'osudh', 'oshudh'],
        16: ['babsha', 'bebsha', 'office'],
        20: ['jatra', 'yatra'],
        22: ['porikkha', 'pariksha'],
        24: ['krishi'],
        25: ['bhoy', 'voy'],
        26: ['shanti', 'santi', 'shantipath', 'shanti path'],
        31: ['joggopobit', 'yajnopavit', 'poita'],
        32: ['shoyon', 'sayan'],
        34: ['songothon', 'sangathan'],
      };
      for (final MapEntry(key: no, value: words) in spelt.entries) {
        for (final w in words) {
          expect(first(w), no, reason: w);
        }
      }
    });
  });

  test('a monthly sadhay is read as repeating', () {
    final e = CommunityEvent.fromJson({'id': 'e', 'title': {'en': 'Sadhay'}, 'startsAt': '2026-12-01T10:00:00Z', 'endsAt': '2026-12-01T12:00:00Z', 'recurrence': 'monthly'});
    expect((e.weekly, e.monthly), (false, true));
  });

  testWidgets('Mantras tab: the search icon finds in Banglish and Bangla, offline', (tester) async {
    final app = await pumpApp(tester, signedIn: false, size: const Size(360, 1600), handler: (_) async => (503, {'message': 'down'}));
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Mantras')));
    await tester.pumpAndSettle();
    expect(find.text('১. ${nityakarmaRites.first.title}'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'mohamrittunjoy');
    await tester.pumpAndSettle();
    expect(find.byType(ExpansionTile), findsOneWidget);
    await tester.tap(find.text('৩. ${nityakarmaRites[2].title}'));
    await tester.pumpAndSettle();
    expect(find.text(nityakarmaRites[2].verses.single.text), findsOneWidget);
    expect(find.text(nityakarmaRites[2].meaning!), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'স্নান');
    await tester.pumpAndSettle();
    expect(find.text('১০. ${nityakarmaRites[9].title}'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'qwerty');
    await tester.pumpAndSettle();
    expect(find.text('No results'), findsOneWidget);

    // Back leaves the search, not the tab.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(find.text('১. ${nityakarmaRites.first.title}'), findsOneWidget);
    // The tabs after it still open their own pages.
    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();
    expect(find.text('Scripture'), findsOneWidget);
    await app.go(tester, '/practice', push: false);
    expect(find.text('Vedic sandhya'), findsNothing);
  });

  testWidgets('upasona goes through the twelve steps, even offline', (tester) async {
    final app = await pumpApp(tester, signedIn: false, size: const Size(360, 1600), handler: (_) async => (503, {'message': 'down'}));
    await app.go(tester, '/upasona');
    await tester.tap(find.text('Vedic sandhya'));
    await tester.pumpAndSettle();
    for (final (i, step) in sandhyaSteps.indexed) {
      expect(find.text('Step ${i + 1} of 12'), findsOneWidget);
      expect(find.text(step.title), findsOneWidget);
      expect(find.text('Previous'), i == 0 ? findsNothing : findsOneWidget);
      if (i < 11) {
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
      }
    }
    expect(find.text('Next'), findsNothing);
    await tester.tap(find.text('Previous'));
    await tester.pumpAndSettle();
    expect(find.text('Step 11 of 12'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Step 12 of 12'), findsNothing);
  });

  testWidgets('signed in, the last step completes the slot', (tester) async {
    final app = await pumpApp(tester, handler: (k) async => switch (k.key) {
          'GET /upasona/today' => (200, {
              'date': '2026-12-28',
              'region': {'id': 'r1', 'name': {'en': 'Dhaka'}, 'timezone': 'Asia/Dhaka'},
              'slots': [
                // No text or audio from the organisation: the steps are enough.
                {'slot': 'morning', 'state': 'open', 'schedule': null, 'alarmAt': null, 'session': null, 'log': null},
              ],
              'benefitCard': null,
            }),
          _ => null,
        });
    await app.go(tester, '/upasona');
    await tester.tap(find.text('Begin'));
    await tester.pumpAndSettle();
    expect(find.text('Complete'), findsNothing);
    for (var i = 0; i < 11; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Complete'));
    await tester.pumpAndSettle();
    final sent = (await app.store.outbox()).where((o) => o.domain == 'upasona_logs').toList();
    expect((sent.single.record['slot'], sent.single.record['status']), ('morning', 'completed'));
    // Done, and the steps can still be read.
    expect(find.text('Vedic sandhya'), findsOneWidget);
  });

  testWidgets('without the upasona feature there is no Mantras tab, and the others still work', (tester) async {
    await pumpApp(tester, signedIn: false, handler: (_) async => null, overrides: [featureOnProvider.overrideWithValue((f) => f != 'upasona')]);
    expect(find.text('Mantras'), findsNothing);
    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();
    expect(find.text('Scripture'), findsOneWidget);
    expect(tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 2);
  });
}
