import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upasona/features/premium/premium.dart';

import 'support/test_app.dart';

String ymd(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

Map<String, dynamic> invite(String id, String title, DateTime startsAt, {bool owes = false}) => {
      'event': {
        'id': id,
        'title': {'en': title},
        'kind': 'onusthan',
        'startsAt': startsAt.toUtc().toIso8601String(),
        'endsAt': startsAt.add(const Duration(hours: 3)).toUtc().toIso8601String(),
        'venue': 'Dhaka Math',
        'currency': 'BDT',
      },
      'invite': {'status': 'accepted', 'contributionAmount': owes ? 50000 : null, 'contributionStatus': 'none'},
      'needsContribution': owes,
    };

Future<(int, Object?)?> home(RequestKey k, {required bool premiumActive}) async {
  final today = ymd(DateTime.now());
  return switch (k.key) {
    'GET /me/conduct/summary' => (200, {
        'today': today,
        'items': [
          {'key': 'brahma', 'name': {'en': 'Brahma yajna'}},
          {'key': 'deva', 'name': {'en': 'Deva yajna'}},
        ],
        'todayDone': ['brahma'],
        'month': {'month': today.substring(0, 7), 'percent': 64},
        'last7': [
          {'date': today, 'done': 1, 'total': 2},
        ],
        'streak': {'current': 4, 'longest': 9},
      }),
    'GET /me/invites' => (200, [
        invite('e1', 'Gita Jayanti', DateTime.now().add(const Duration(days: 3, hours: 5))),
        invite('e2', 'Annual Yajna', DateTime.now().add(const Duration(days: 10)), owes: true),
      ]),
    'GET /me/premium' => (200, {
        'active': premiumActive,
        'reason': premiumActive ? 'member' : 'dues_overdue',
        'daysLeft': premiumActive ? 20 : null,
        'features': ['panjika', 'videos'],
        'benefits': [],
      }),
    _ => null,
  };
}

void main() {
  testWidgets('Home: the conduct outcome on top, then invitations (countdown or pay) and premium status', (tester) async {
    await pumpApp(tester, size: const Size(420, 2600), handler: (k) => home(k, premiumActive: false));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    // The conduct tracker's outcome.
    expect(find.text('Daily conduct'), findsWidgets);
    expect(find.text('1 of 2 done today'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);

    // Invitations: a countdown for the one with nothing to pay, a pay button for the other.
    expect(find.text('Your invitations'), findsOneWidget);
    expect(find.text('Gita Jayanti'), findsOneWidget);
    expect(find.text('Starts in'), findsOneWidget);
    expect(find.text('Annual Yajna'), findsOneWidget);
    expect(find.text('Pay contribution'), findsOneWidget);

    // Premium is off (dues overdue): the status card shows.
    expect(find.byType(PremiumStatusCard), findsOneWidget);
    expect(find.text('Premium is off'), findsOneWidget);

    // The tracker sits above the invitations.
    final trackerY = tester.getTopLeft(find.text('1 of 2 done today')).dy;
    final invitesY = tester.getTopLeft(find.text('Your invitations')).dy;
    expect(trackerY < invitesY, isTrue);
  });

  testWidgets('Home: no premium card while premium is on and not ending soon', (tester) async {
    await pumpApp(tester, size: const Size(420, 2600), handler: (k) => home(k, premiumActive: true));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.byType(PremiumStatusCard), findsNothing);
    expect(find.byType(PremiumBadge), findsNothing);
  });
}
