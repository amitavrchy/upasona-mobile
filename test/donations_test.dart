import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:upasona/features/community/common.dart';
import 'package:upasona/features/community/donations.dart';

import 'support/test_app.dart';

Map<String, dynamic> campaign() => {
      'id': 'c1',
      'slug': 'c1',
      'title': {'en': 'Temple roof'},
      'description': {'en': 'Fix the roof'},
      'beneficiary': 'Dhakeshwari trust',
      'registrationInfo': null,
      'currency': 'BDT',
      'acceptedCurrencies': ['BDT'],
      'goalAmount': 10000000,
      'presetAmounts': [50000, 100000],
      'endsAt': null,
      'coverUrl': null,
      'raised': 2500000,
      'donors': 12,
      'progress': 0.25,
      'gateways': ['bkash'],
      'recentDonors': [],
    };

void main() {
  test('money helpers', () {
    expect(minimumMinor('BDT'), 1000);
    expect(minorFactor('JPY'), 1);
    expect(formatMoney(50000, 'BDT', 'en'), contains('500'));
  });

  testWidgets('campaign → donate via redirect checkout → status polling', (tester) async {
    final opened = <Uri>[];
    var polls = 0;
    final app = await pumpApp(
      tester,
      overrides: [
        urlOpenerProvider.overrideWithValue((uri, {mode = LaunchMode.platformDefault}) async {
          opened.add(uri);
          return true;
        }),
      ],
      handler: (k) async => switch (k.key) {
        'GET /donations/campaigns' => (200, [campaign()]),
        'GET /donations/campaigns/c1' => (200, campaign()),
        'GET /donations/gateways' => (200, [
            {'name': 'bkash', 'currencies': ['BDT'], 'flow': 'redirect'},
          ]),
        'POST /donations' => (201, {'donationId': 'd1', 'status': 'pending', 'gateway': 'bkash', 'redirectUrl': 'https://pay.example/x', 'clientData': null, 'accessToken': 'tok'}),
        'GET /donations/d1' => (200, {'id': 'd1', 'amount': 100000, 'currency': 'BDT', 'status': ++polls > 1 ? 'succeeded' : 'pending', 'receiptNo': polls > 1 ? 'R-1' : null}),
        _ => null,
      },
    );
    await app.go(tester, '/donate');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.textContaining('12 donors'), findsOneWidget);
    await tester.tap(find.text('Temple roof'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('1,000'));
    await tester.pump();
    await tester.scrollUntilVisible(find.text('Donate'), 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Donate'));
    await tester.pumpAndSettle();
    final body = app.adapter.calls.firstWhere((o) => o.method == 'POST').data as Map;
    expect((body['amount'], body['gateway'], body['currency']), (100000, 'bkash', 'BDT'));
    expect(opened.single.toString(), 'https://pay.example/x');
    expect(find.text('Waiting for the payment to be confirmed…'), findsOneWidget);
    expect(app.adapter.calls.last.queryParameters['token'], 'tok');
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Thank you. Your donation was received.'), findsOneWidget);
    expect(find.text('Download receipt'), findsOneWidget);
  });
}
