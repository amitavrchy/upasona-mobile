import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upasona/features/names/names_data.dart';

import 'support/test_app.dart';

Map<String, dynamic> nm(String id, String latin, String bn, {String gender = 'boy'}) => {
      'id': id,
      'latin': latin,
      'bengali': bn,
      'devanagari': null,
      'gender': gender,
      'meaning': {'en': 'Meaning of $latin'},
      'origin': 'sanskrit',
      'nakshatras': [4],
      'rashis': [2],
      'tags': [],
    };

void main() {
  test('filters and spellings', () {
    final f = (script: 'bn', letter: 'অ', gender: 'girl', nakshatra: 4, rashi: null, origin: '', q: 'a');
    expect(filterQuery(f), {'script': 'bn', 'letter': 'অ', 'gender': 'girl', 'nakshatra': 4});
    expect(activeFilters(f), 3);
    final n = BabyName.fromJson(nm('n1', 'Arjun', 'অর্জুন'));
    expect(n.native('bn'), 'অর্জুন');
    expect(n.native('hi'), 'Arjun');
    expect(n.others('bn'), ['Arjun']);
  });

  testWidgets('browse with filters, detail, favorite, favorites list share', (tester) async {
    final app = await pumpApp(tester, handler: (k) async => switch (k.key) {
          'GET /names/meta' => (200, {
              'nakshatras': [
                {'number': 4, 'name': {'en': 'Rohini'}, 'syllables': ['O', 'Va'], 'rashis': [2]},
              ],
              'rashis': [
                {'number': 2, 'name': {'en': 'Vrishabha'}},
              ],
              'genders': ['boy', 'girl', 'unisex'],
              'origins': ['sanskrit'],
            }),
          'GET /names/letters' => (200, [
              {'letter': 'A', 'count': 2},
            ]),
          'GET /names' => (200, {
              'items': [if (k.query['gender'] != 'girl') nm('n1', 'Arjun', 'অর্জুন'), nm('n2', 'Ananya', 'অনন্যা', gender: 'girl')],
              'nextCursor': null,
            }),
          'GET /names/n1' => (200, nm('n1', 'Arjun', 'অর্জুন')),
          'GET /me/names/favorites' => (200, []),
          'POST /sync' => (503, {'message': 'offline'}),
          _ => null,
        });
    await app.go(tester, '/names');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('Arjun'), findsOneWidget);
    await tester.tap(find.text('Girl'));
    await tester.pumpAndSettle();
    expect(find.text('Arjun'), findsNothing);
    expect(app.adapter.calls.last.queryParameters['gender'], 'girl');
    await tester.tap(find.text('Nakshatra'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rohini'));
    await tester.pumpAndSettle();
    expect(app.adapter.calls.last.queryParameters['nakshatra'], 4);
    expect(find.text('Traditional starting sounds: O, Va'), findsOneWidget);
    await tester.tap(find.text('Clear filters (2)'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Arjun'));
    await tester.pumpAndSettle();
    expect(find.text('Meaning of Arjun'), findsOneWidget);
    expect(find.text('Nakshatra: Rohini'), findsOneWidget);
    await tester.tap(find.byTooltip('Add to favorites'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Favorites'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Arjun'), findsOneWidget);
    expect(find.byTooltip('Share my favorites'), findsOneWidget);
  });
}
