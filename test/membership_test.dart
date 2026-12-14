import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upasona/features/community/membership.dart';

import 'support/test_app.dart';

Map<String, dynamic> options({bool open = true}) => {
      'applicationsOpen': open,
      'tiers': [
        {'id': 't1', 'code': 'general', 'name': {'en': 'General member'}, 'description': null, 'monthlyFee': 20000, 'currency': 'BDT', 'openForApplication': true},
        {'id': 't2', 'code': 'life', 'name': {'en': 'Life member'}, 'description': null, 'monthlyFee': 0, 'currency': 'BDT', 'openForApplication': false},
      ],
      'roles': [],
      'paymentAccounts': [
        {'method': 'bkash', 'label': 'bKash (temple)', 'account': '01700000000', 'accountType': 'Personal'},
      ],
      'dueDay': 10,
      'maxAdvanceMonths': 2,
      'currentPeriod': '2026-12',
    };

Map<String, dynamic> mine({String status = 'active', List<Map<String, dynamic>> payments = const []}) => {
      'membership': {
        'id': 'm1',
        'status': status,
        'memberNo': status == 'pending' ? null : 'M-00007',
        'fullName': 'Anika Roy',
        'monthlyFee': 20000,
        'currency': 'BDT',
        'approvedAt': '2026-10-02T10:00:00Z',
        'tier': {'id': 't1', 'code': 'general', 'name': {'en': 'General member'}},
        'role': {'id': 'r1', 'code': 'treasurer', 'name': {'en': 'Treasurer'}},
      },
      'summary': {'currentPeriod': '2026-12', 'owedMonths': 2, 'owedAmount': 40000, 'pendingPayments': 0, 'pendingAmount': 0, 'paidThrough': '2026-10'},
      'dues': [
        {'period': '2026-12', 'amount': 20000, 'currency': 'BDT', 'status': 'due'},
        {'period': '2026-11', 'amount': 20000, 'currency': 'BDT', 'status': 'due'},
        {'period': '2026-10', 'amount': 20000, 'currency': 'BDT', 'status': 'paid'},
      ],
      'payments': payments,
    };

void main() {
  group('helpers', () {
    test('addMonths crosses years', () {
      expect(addMonths('2026-12', 1), '2027-01');
      expect(addMonths('2027-01', -1), '2026-12');
      expect(addMonths('2026-03', 14), '2027-05');
    });

    test('payable months: owed first, months in review left out, then advance months', () {
      const dues = [
        Dues(period: '2026-10', amount: 15000, currency: 'BDT', status: 'due'),
        Dues(period: '2026-11', amount: 20000, currency: 'BDT', status: 'due'),
        Dues(period: '2026-12', amount: 20000, currency: 'BDT', status: 'due'),
        Dues(period: '2026-09', amount: 20000, currency: 'BDT', status: 'paid'),
      ];
      const payments = [MemberPayment(id: 'p', amount: 20000, currency: 'BDT', method: 'bkash', periods: ['2026-11'], status: 'submitted')];
      final m = payableMonths(20000, dues, payments, '2026-12', 2);
      expect([for (final x in m) x.period], ['2026-10', '2026-12', '2027-01', '2027-02']);
      expect([for (final x in m) x.owed], [true, true, false, false]);
      expect(m.first.amount, 15000);
      expect(payableMonths(0, dues, const [], '2026-12', 2).length, 3);
    });

    test('transaction IDs', () {
      expect(needsTransactionId('bkash'), isTrue);
      expect(needsTransactionId('cash'), isFalse);
      expect(trxPattern.hasMatch('9JK2X7Q1'), isTrue);
      expect(trxPattern.hasMatch('ab'), isFalse);
      expect(trxPattern.hasMatch('has space'), isFalse);
    });
  });

  testWidgets('apply for membership, then the pending view', (tester) async {
    var applied = false;
    final app = await pumpApp(
      tester,
      handler: (k) async => switch (k.key) {
        'GET /membership/options' => (200, options()),
        'GET /me/membership' => (200, applied ? mine(status: 'pending') : {'membership': null}),
        'POST /me/membership/apply' => () {
            applied = true;
            return (201, {'id': 'm1', 'status': 'pending'});
          }(),
        _ => null,
      },
    );
    await app.go(tester, '/membership');
    expect(find.text('General member'), findsOneWidget);
    // A type the committee gives (not open for application) isn't offered.
    expect(find.text('Life member'), findsNothing);
    await tester.enterText(find.byKey(const Key('member-name')), 'Anika Roy');
    await tester.tap(find.byKey(const Key('member-apply')));
    await tester.pumpAndSettle();
    final body = app.adapter.calls.firstWhere((o) => o.method == 'POST').data as Map;
    expect((body['tierId'], body['fullName']), ('t1', 'Anika Roy'));
    expect(find.byKey(const Key('member-pending')), findsOneWidget);
  });

  testWidgets('applications closed', (tester) async {
    final app = await pumpApp(
      tester,
      handler: (k) async => switch (k.key) {
        'GET /membership/options' => (200, options(open: false)),
        'GET /me/membership' => (200, {'membership': null}),
        _ => null,
      },
    );
    await app.go(tester, '/membership');
    expect(find.byKey(const Key('member-apply')), findsNothing);
  });

  testWidgets('member card, owed dues and paying with a transaction ID', (tester) async {
    final app = await pumpApp(
      tester,
      handler: (k) async => switch (k.key) {
        'GET /membership/options' => (200, options()),
        'GET /me/membership' => (200, mine(payments: [
            {'id': 'p0', 'amount': 20000, 'currency': 'BDT', 'method': 'bkash', 'transactionId': 'OLD1234', 'periods': ['2026-10'], 'status': 'verified', 'receiptNo': 'MD-2026-000001'},
          ])),
        'POST /me/membership/payments' => (201, {'id': 'p1', 'status': 'submitted'}),
        _ => null,
      },
    );
    await app.go(tester, '/membership');
    expect(find.byKey(const Key('member-card')), findsOneWidget);
    expect(find.text('Member no. M-00007'), findsOneWidget);
    expect(find.text('Treasurer'), findsOneWidget);
    expect(find.textContaining('2 months'), findsOneWidget);
    expect(find.text('Receipt'), findsOneWidget);

    await tester.tap(find.byKey(const Key('member-pay')));
    await tester.pumpAndSettle();
    expect(find.text('bKash (temple)'), findsOneWidget);
    // Both owed months are ticked; advance months are offered but not ticked.
    expect(tester.widget<CheckboxListTile>(find.byKey(const Key('pay-2026-11'))).value, isTrue);
    expect(tester.widget<CheckboxListTile>(find.byKey(const Key('pay-2027-01'))).value, isFalse);
    expect(find.byKey(const Key('pay-2027-03')), findsNothing);

    await tester.scrollUntilVisible(find.byKey(const Key('pay-submit')), 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.byKey(const Key('pay-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid transaction ID (4 or more letters/digits)'), findsOneWidget);
    expect(app.adapter.calls.where((o) => o.method == 'POST'), isEmpty);

    await tester.enterText(find.byKey(const Key('pay-trx')), '9JK2X7Q1');
    await tester.tap(find.byKey(const Key('pay-submit')));
    await tester.pumpAndSettle();
    final body = app.adapter.calls.firstWhere((o) => o.method == 'POST').data as Map;
    expect(body['periods'], ['2026-11', '2026-12']);
    expect((body['amount'], body['method'], body['transactionId']), (40000, 'bkash', '9JK2X7Q1'));
    expect(find.byKey(const Key('member-card')), findsOneWidget);
  });

  testWidgets('donation appeal from the donations screen', (tester) async {
    final appeal = {
      'id': 'a1',
      'title': {'en': 'Durga Puja appeal'},
      'message': {'en': 'Help us light the mandap this year.'},
      'suggestedAmount': 100000,
      'currency': 'BDT',
      'deadline': null,
      'campaign': {'id': 'c1', 'slug': 'c1', 'title': {'en': 'Puja fund'}},
    };
    final app = await pumpApp(
      tester,
      handler: (k) async => switch (k.key) {
        'GET /donations/campaigns' => (200, []),
        'GET /donations/appeals' => (200, [appeal]),
        'GET /donations/appeals/a1' => (200, appeal),
        _ => null,
      },
    );
    await app.go(tester, '/donate');
    // Appeals show even when there's no campaign running.
    expect(find.text('Durga Puja appeal'), findsOneWidget);
    await tester.tap(find.text('Durga Puja appeal'));
    await tester.pumpAndSettle();
    expect(find.text('Help us light the mandap this year.'), findsOneWidget);
    expect(find.textContaining('Give now'), findsOneWidget);
  });
}
