import 'package:flutter_test/flutter_test.dart';
import 'package:upasona/core/location/location.dart';
import 'package:upasona/features/community/temples_data.dart';

import 'support/test_app.dart';

Map<String, dynamic> temple(String id, String name, {double? d}) => {
      'id': id,
      'slug': id,
      'name': {'en': name},
      'description': {'en': 'Old temple'},
      'tradition': 'general',
      'address': 'Road 1',
      'city': 'Dhaka',
      'country': 'BD',
      'latitude': 23.7,
      'longitude': 90.4,
      'aratiTimes': [
        {'time': '18:30', 'label': {'en': 'Sandhya arati'}},
        {'time': '06:00', 'label': {'en': 'Mangala arati'}},
      ],
      'openingHours': null,
      'phone': '+8801700000000',
      'email': null,
      'website': null,
      'coverUrl': null,
      'photoUrls': [],
      'verified': true,
      'distanceM': ?d,
    };

void main() {
  test('distance label and arati order', () {
    expect(distanceLabel(850), '850 m');
    expect(distanceLabel(12345), '12 km');
    expect(distanceLabel(2345), '2.3 km');
    expect(Temple.fromJson(temple('t', 'x')).arati.first.time, '06:00');
  });

  testWidgets('search, near me, detail, favorite', (tester) async {
    var favs = <Map<String, dynamic>>[];
    final app = await pumpApp(tester, handler: (k) async => switch (k.key) {
          'GET /temples' => (200, {'items': [temple('t1', 'Dhakeshwari')], 'nextCursor': null}),
          'GET /temples/nearby' => (200, [temple('t2', 'Ramna Kali', d: 1500)]),
          'GET /temples/t2' => (200, temple('t2', 'Ramna Kali')),
          'GET /me/temples/favorites' => (200, favs),
          'PUT /me/temples/favorites/t2' => () {
              favs = [temple('t2', 'Ramna Kali')];
              return (200, {});
            }(),
          _ => null,
        });
    (app.container.read(deviceLocationProvider) as FakeLocation).value = (lat: 23.7, lng: 90.4);
    await app.go(tester, '/temples');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('Dhakeshwari'), findsOneWidget);
    await tester.tap(find.text('Near me'));
    await tester.pumpAndSettle();
    expect(find.text('Ramna Kali'), findsOneWidget);
    expect(find.text('Dhaka · 1.5 km'), findsOneWidget);
    expect(app.adapter.calls.last.queryParameters, containsPair('radiusKm', 25));
    await tester.tap(find.text('Ramna Kali'));
    await tester.pumpAndSettle();
    expect(find.text('Mangala arati'), findsOneWidget);
    await tester.tap(find.byTooltip('Add to favorites'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove from favorites'), findsOneWidget);
  });
}
