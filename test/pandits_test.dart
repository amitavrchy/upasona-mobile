import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upasona/features/community/pandits_data.dart';

import 'support/test_app.dart';

Map<String, dynamic> pandit() => {
      'id': 'p1',
      'slug': 'p1',
      'name': {'en': 'Haridas Sharma'},
      'bio': {'en': 'Vedic priest'},
      'photoUrl': null,
      'tradition': 'general',
      'languages': ['bn', 'en'],
      'services': [
        {'key': 'griha', 'name': {'en': 'Griha pravesh'}, 'durationMinutes': 120},
      ],
      'city': 'Dhaka',
      'country': 'BD',
      'timezone': 'Asia/Dhaka',
      'weeklyHours': [],
      'acceptingBookings': true,
      'verified': true,
      'ratingAvg': 4.5,
      'ratingCount': 2,
      'reviews': [],
    };

void main() {
  test('free slots respect hours, lead time and busy', () {
    final a = (timezone: 'Asia/Dhaka', weeklyHours: <WeeklyHours>[(day: 1, start: '09:00', end: '12:00')], accepting: true, busy: [(DateTime.utc(2027, 1, 4, 4), DateTime.utc(2027, 1, 4, 5))]);
    // 2027-01-04 is a Monday; 10:00-11:00 Dhaka (04:00-05:00 UTC) is busy.
    expect(freeSlots(a, '2027-01-04', 60, now: DateTime.utc(2027, 1, 1)), ['09:00', '11:00']);
    expect(freeSlots(a, '2027-01-05', 60, now: DateTime.utc(2027, 1, 1)), isEmpty);
    expect(ratingLabel(4.46, 3), '★ 4.5 (3)');
  });

  testWidgets('list → detail → book a slot → my bookings', (tester) async {
    final app = await pumpApp(tester, handler: (k) async => switch (k.key) {
          'GET /pandits' => (200, [pandit()]),
          'GET /pandits/p1' => (200, pandit()),
          'GET /pandits/p1/availability' => (200, {'timezone': 'Asia/Dhaka', 'weeklyHours': [], 'acceptingBookings': true, 'busy': []}),
          'POST /pandits/p1/bookings' => (201, {'id': 'b1'}),
          'GET /me/pandit-bookings' => (200, [
              {
                'id': 'b1',
                'panditId': 'p1',
                'serviceKey': 'griha',
                'serviceName': {'en': 'Griha pravesh'},
                'date': '2030-01-02',
                'startTime': '09:00',
                'startsAt': '2030-01-02T03:00:00Z',
                'endsAt': '2030-01-02T05:00:00Z',
                'mode': 'in_person',
                'status': 'requested',
                'pandit': {'id': 'p1', 'slug': 'p1', 'name': {'en': 'Haridas Sharma'}},
              },
            ]),
          _ => null,
        });
    await app.go(tester, '/pandits');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.textContaining('★ 4.5 (2)'), findsOneWidget);
    await tester.tap(find.text('Haridas Sharma'));
    await tester.pumpAndSettle();
    expect(find.text('Vedic priest'), findsOneWidget);
    await tester.tap(find.text('Request a booking'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('09:00'));
    await tester.pump();
    await tester.scrollUntilVisible(find.widgetWithText(FilledButton, 'Request a booking').last, 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.widgetWithText(FilledButton, 'Request a booking').last);
    await tester.pumpAndSettle();
    final body = app.adapter.calls.firstWhere((o) => o.method == 'POST').data as Map;
    expect(body['serviceKey'], 'griha');
    expect(body['startTime'], '09:00');
    expect(body['date'], DateFormat('yyyy-MM-dd').format(DateTime.now().add(const Duration(days: 1))));
    expect(find.text('My bookings'), findsOneWidget);
    expect(find.text('Requested'), findsOneWidget);
  });
}
