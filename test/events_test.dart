import 'package:flutter_test/flutter_test.dart';
import 'package:upasona/features/community/events.dart';

import 'support/test_app.dart';

Map<String, dynamic> ev({String? my}) {
  final start = DateTime.now().add(const Duration(days: 2)).toUtc();
  return {
    'id': 'e1',
    'slug': 'e1',
    'title': {'en': 'Evening satsang'},
    'description': {'en': 'Bhajans and talk'},
    'kind': 'satsang',
    'organizer': 'ISKCON',
    'startsAt': start.toIso8601String(),
    'endsAt': start.add(const Duration(hours: 2)).toIso8601String(),
    'timezone': 'Asia/Dhaka',
    'venue': 'Temple hall',
    'address': null,
    'onlineUrl': null,
    'capacity': 50,
    'coverUrl': null,
    'cancelledAt': null,
    'cancelReason': null,
    'going': my == 'going' ? 11 : 10,
    'interested': 3,
    'seatsLeft': 40,
    'myRsvp': my == null ? null : {'status': my, 'guests': 0, 'reminderMinutes': 120},
  };
}

void main() {
  test('groups by day', () {
    final a = CommunityEvent.fromJson(ev());
    expect(byDay([a, a]).single.$2.length, 2);
  });

  testWidgets('list by day → detail → RSVP going', (tester) async {
    String? my;
    final app = await pumpApp(tester, handler: (k) async => switch (k.key) {
          'GET /events' => (200, [ev()]),
          'GET /events/e1' => (200, ev(my: my)),
          'PUT /events/e1/rsvp' => () {
              my = (k.body as Map)['status'] as String;
              return (200, {'status': my});
            }(),
          _ => null,
        });
    await app.go(tester, '/events');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Evening satsang'));
    await tester.pumpAndSettle();
    expect(find.text('10 going · 3 interested · 40 seats left'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Going'), 200);
    await tester.tap(find.text('Going'));
    await tester.pumpAndSettle();
    expect(app.adapter.calls.lastWhere((o) => o.method == 'PUT').data, {'status': 'going', 'guests': 0, 'reminderMinutes': 120});
    await tester.scrollUntilVisible(find.text('Guests'), 200);
    expect(find.text('Guests'), findsOneWidget);
  });
}
