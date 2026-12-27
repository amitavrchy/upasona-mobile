import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upasona/features/community/donations.dart';
import 'package:upasona/features/manage/payment_review.dart';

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
      'recentDonors': [],
    };

final options = {
  'methods': ['bkash', 'nagad', 'rocket', 'upay', 'bank', 'other'],
  'accounts': [
    {'method': 'bkash', 'label': 'bKash (merchant)', 'account': '01700000000'},
  ],
  'minimum': {'BDT': 1000},
};

void main() {
  test('money helpers', () {
    expect(minimumMinor('BDT'), 1000);
    expect(minorFactor('JPY'), 1);
    expect(formatMoney(50000, 'BDT', 'en'), contains('500'));
    expect(methodName('bkash'), 'bKash');
  });

  testWidgets('campaign → pay to the bKash account → send the transaction ID → a moderator confirms it', (tester) async {
    var polls = 0;
    final app = await pumpApp(
      tester,
      handler: (k) async => switch (k.key) {
        'GET /donations/campaigns' => (200, [campaign()]),
        'GET /donations/campaigns/c1' => (200, campaign()),
        'GET /donations/payment-options' => (200, options),
        'POST /donations' => (201, {'id': 'd1', 'donationId': 'd1', 'status': 'pending', 'method': 'bkash', 'transactionId': '9AB3CD4EF5', 'amount': 100000, 'currency': 'BDT', 'accessToken': 'tok'}),
        'GET /donations/d1' => (200, {
            'id': 'd1',
            'campaignId': 'c1',
            'amount': 100000,
            'currency': 'BDT',
            'method': 'bkash',
            'transactionId': '9AB3CD4EF5',
            'status': ++polls > 1 ? 'succeeded' : 'pending',
            'receiptNo': polls > 1 ? 'R-1' : null,
          }),
        _ => null,
      },
    );
    await app.go(tester, '/donate');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.textContaining('12 donors'), findsOneWidget);
    await tester.tap(find.text('Temple roof'));
    await tester.pumpAndSettle();
    expect(find.text('01700000000'), findsOneWidget);
    await tester.tap(find.textContaining('1,000'));
    await tester.pump();
    await tester.scrollUntilVisible(find.byKey(const Key('donate-trx')), 200, scrollable: find.byType(Scrollable).last);
    await tester.enterText(find.byKey(const Key('donate-trx')), '9ab3cd4ef5');
    await tester.scrollUntilVisible(find.byKey(const Key('donate-send')), 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.byKey(const Key('donate-send')));
    await tester.pumpAndSettle();
    final body = app.adapter.calls.firstWhere((o) => o.method == 'POST').data as Map;
    expect((body['amount'], body['method'], body['transactionId'], body['currency']), (100000, 'bkash', '9AB3CD4EF5', 'BDT'));
    expect(body.containsKey('gateway'), isFalse);
    expect(find.textContaining('A moderator will check it'), findsOneWidget);
    expect(app.adapter.calls.last.queryParameters['token'], 'tok');
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(find.text('Thank you. Your donation was received.'), findsOneWidget);
    expect(find.text('Download receipt'), findsOneWidget);
  });

  testWidgets('a moderator marks a donation received and rejects dues with a reason', (tester) async {
    final app = await pumpApp(
      tester,
      role: 'moderator',
      handler: (k) async => switch (k.key) {
        'GET /admin/rbac/me' => (200, {
            'permissions': {
              'payments': ['read', 'review'],
            },
          }),
        'GET /admin/donations' => (200, [
            {'id': 'd1', 'amount': 50000, 'currency': 'BDT', 'method': 'nagad', 'transactionId': 'NG123456', 'donorName': 'Asha', 'donorPhone': '01711111111', 'campaignTitle': {'en': 'Temple roof'}, 'paidOn': '2026-12-13'},
          ]),
        'GET /admin/membership/payments' => (200, [
            {'id': 'p1', 'amount': 20000, 'currency': 'BDT', 'method': 'bkash', 'transactionId': 'BK999999', 'fullName': 'Ravi', 'memberNo': 'M-7', 'periods': ['2026-12'], 'paidOn': '2026-12-12'},
          ]),
        'POST /admin/donations/d1/verify' => (200, {'id': 'd1', 'status': 'succeeded'}),
        'POST /admin/membership/payments/p1/reject' => (200, {'id': 'p1', 'status': 'rejected'}),
        _ => null,
      },
    );
    await app.go(tester, '/sangathan', push: false);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Payments to review'), 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Payments to review'));
    await tester.pumpAndSettle();
    expect(find.byType(PaymentReviewScreen), findsOneWidget);
    await tester.tap(find.textContaining('NG123456'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('review-verify')));
    await tester.pumpAndSettle();
    final verify = app.adapter.calls.firstWhere((o) => o.method == 'POST' && o.path.endsWith('/d1/verify'));
    expect((verify.data as Map).containsKey('amount'), isFalse);

    await tester.tap(find.text('Membership dues'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('BK999999'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Not in the statement');
    await tester.pump();
    await tester.tap(find.byKey(const Key('review-reject')));
    await tester.pumpAndSettle();
    final reject = app.adapter.calls.firstWhere((o) => o.method == 'POST' && o.path.endsWith('/p1/reject'));
    expect(reject.data, {'reason': 'Not in the statement'});
  });
}
