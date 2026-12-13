import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upasona/core/notifications/local_notifications.dart';
import 'package:upasona/core/notifications/notification_service.dart';
import 'package:upasona/core/notifications/reminder_scheduler.dart';
import 'package:upasona/features/panjika/panjika_data.dart';

import 'support/test_app.dart';

Map<String, dynamic> pday(String date, {bool festival = false, bool ekadashi = false}) => {
      'date': date,
      'sunrise': '${date}T00:30:00.000Z',
      'sunset': '${date}T11:20:00.000Z',
      'moonrise': null,
      'moonset': null,
      'tithi': {'number': 11, 'name': {'en': 'Ekadashi'}, 'paksha': 'shukla', 'pakshaName': {'en': 'Shukla paksha'}, 'endsAt': null},
      'tithis': [],
      'nakshatra': {'number': 4, 'name': {'en': 'Rohini'}, 'endsAt': null},
      'nakshatras': [],
      'rahuKaal': {'start': '${date}T06:00:00.000Z', 'end': '${date}T07:30:00.000Z'},
      'special': [if (ekadashi) {'key': 'ekadashi', 'name': {'en': 'Ekadashi'}}],
      'note': null,
      'festivals': [if (festival) {'id': 'f1', 'slug': 'diwali', 'name': {'en': 'Diwali'}, 'description': {'en': 'Festival of lights'}, 'date': date, 'endDate': null, 'note': null, 'kind': 'major', 'tradition': 'all', 'imageUrl': null}],
    };

const texts = (title: _title, payload: _payload);
String _title(int n) => 'in $n';
String _payload(String d) => '/panjika?date=$d';

void main() {
  test('reminder plan groups by day and follows settings', () {
    final events = [
      UpcomingEvent.fromJson({'date': '2027-01-10', 'type': 'special', 'key': 'ekadashi', 'name': {'en': 'Ekadashi'}}),
      UpcomingEvent.fromJson({'date': '2027-01-10', 'type': 'festival', 'key': 'a', 'name': {'en': 'A'}, 'festival': {'id': 'f1'}}),
      UpcomingEvent.fromJson({'date': '2027-01-12', 'type': 'festival', 'key': 'b', 'name': {'en': 'B'}, 'festival': {'id': 'f2'}}),
      UpcomingEvent.fromJson({'date': '2027-01-14', 'type': 'special', 'key': 'purnima', 'name': {'en': 'Purnima'}}),
    ];
    var plan = planPanjikaReminders(events, const PanjikaSettings(daysBefore: 2, reminderTime: '06:30'), {}, texts, 'en');
    expect(plan.map((r) => r.body), ['Ekadashi · A', 'B']);
    expect(plan.first.at, DateTime(2027, 1, 8, 6, 30));
    expect(plan.first.channel, NotifChannel.festivals);
    expect(plan.first.payload, '/panjika?date=2027-01-10');
    expect(ReminderKind.festival.owns(plan.first.id), isTrue);
    plan = planPanjikaReminders(events, const PanjikaSettings(festivals: FestivalMode.subscribed, ekadashi: false, purnima: true), {'f2'}, texts, 'en');
    expect(plan.map((r) => r.body), ['B', 'Purnima']);
    expect(PanjikaSettings.fromJson({'festivals': 'none', 'reminderTime': '08:15:00'}).reminderTime, '08:15');
  });

  testWidgets('calendar, day details, festivals follow, reminder settings and device reminders', (tester) async {
    final now = DateTime.now();
    final today = isoDay(now);
    final fday = isoDay(DateTime(now.year, now.month, now.day == 1 ? 2 : 1));
    final app = await pumpApp(tester, handler: (k) async => switch (k.key) {
          'GET /panjika/month' => (200, [pday(today, ekadashi: true), pday(fday, festival: true)]),
          'GET /panjika/upcoming' => (200, [
              {'date': isoDay(now.add(const Duration(days: 3))), 'type': 'festival', 'key': 'diwali', 'name': {'en': 'Diwali'}, 'festival': {'id': 'f1'}},
            ]),
          'GET /panjika/festivals' => (200, [
              {'id': 'f1', 'slug': 'diwali', 'name': {'en': 'Diwali'}, 'description': null, 'kind': 'major', 'tradition': 'all', 'imageUrl': null, 'nextDate': fday},
            ]),
          'GET /me/panjika/subscriptions' => (200, []),
          'PUT /panjika/festivals/f1/subscription' => (200, {'ok': true}),
          'GET /me/panjika/settings' => (200, {'festivals': 'all', 'ekadashi': true, 'purnima': false, 'amavasya': false, 'daysBefore': 1, 'reminderTime': '07:00:00'}),
          'PUT /me/panjika/settings' => (200, k.body),
          'GET /regions' => (200, []),
          _ => null,
        });
    await app.go(tester, '/panjika');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('Rohini'), findsOneWidget);
    expect(find.text('Ekadashi'), findsWidgets);
    expect(find.text('Rahu kaal'), findsOneWidget);
    expect(find.text('Diwali'), findsOneWidget); // upcoming
    final local = app.container.read(localNotificationsProvider) as MemoryLocalNotifications;
    expect(local.scheduled.values.map((r) => r.body), contains('Diwali'));

    await tester.tap(find.bySemanticsLabel(RegExp('Diwali')).first);
    await tester.pumpAndSettle();
    expect(find.text('Festival of lights'), findsOneWidget);

    await tester.tap(find.byTooltip('Festivals'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Follow'));
    await tester.pumpAndSettle();
    expect(find.text('Following'), findsOneWidget);
    expect(app.adapter.calls.where((o) => o.method == 'PUT' && o.path == '/panjika/festivals/f1/subscription'), hasLength(1));
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Festival reminders'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Purnima'));
    await tester.tap(find.text('Followed'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final put = app.adapter.calls.lastWhere((o) => o.method == 'PUT' && o.path == '/me/panjika/settings');
    expect(put.data, containsPair('purnima', true));
    expect(put.data, containsPair('festivals', 'subscribed'));
    expect(find.text('Saved'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
