import 'dart:math' as math;
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/app.dart';
import '../../core/settings/settings.dart';
import '../../data/models/localized.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import 'common.dart';
import 'donations.dart' show formatMoney, minorFactor;

// ---------- models and pure helpers ----------

const paymentMethods = ['bkash', 'nagad', 'rocket', 'upay', 'bank', 'cash', 'other'];
const methodNames = {'bkash': 'bKash', 'nagad': 'Nagad', 'rocket': 'Rocket', 'upay': 'Upay', 'bank': 'Bank', 'cash': 'Cash', 'other': 'Other'};

/// Wallet and bank payments need the transaction ID; cash handed over in person doesn't.
bool needsTransactionId(String method) => method != 'cash' && method != 'other';
final trxPattern = RegExp(r'^[A-Za-z0-9\-_/]{4,60}$');

/// 'YYYY-MM' moved by [n] months.
String addMonths(String period, int n) {
  final p = period.split('-').map(int.parse).toList();
  final total = p[0] * 12 + (p[1] - 1) + n;
  return '${total ~/ 12}-${'${total % 12 + 1}'.padLeft(2, '0')}';
}

/// "2026-12" → "December 2026" in the app language.
String periodLabel(String period, String lang, {bool short = false}) {
  final p = period.split('-').map(int.parse).toList();
  return (short ? DateFormat.yMMM(lang) : DateFormat.yMMMM(lang)).format(DateTime(p[0], p[1]));
}

class Dues {
  const Dues({required this.period, required this.amount, required this.currency, required this.status});
  final String period, currency, status;
  final int amount;
  factory Dues.fromJson(Map j) => Dues(period: j['period'] as String, amount: (j['amount'] as num).toInt(), currency: j['currency'] as String? ?? 'BDT', status: j['status'] as String? ?? 'due');
}

class MemberPayment {
  const MemberPayment({required this.id, required this.amount, required this.currency, required this.method, required this.periods, required this.status, this.transactionId, this.reviewNote, this.receiptNo});
  final String id, currency, method, status;
  final int amount;
  final List<String> periods;
  final String? transactionId, reviewNote, receiptNo;
  factory MemberPayment.fromJson(Map j) => MemberPayment(
        id: j['id'] as String,
        amount: (j['amount'] as num).toInt(),
        currency: j['currency'] as String? ?? 'BDT',
        method: j['method'] as String? ?? 'other',
        periods: [for (final p in j['periods'] as List? ?? const []) p as String],
        status: j['status'] as String? ?? 'submitted',
        transactionId: j['transactionId'] as String?,
        reviewNote: j['reviewNote'] as String?,
        receiptNo: j['receiptNo'] as String?,
      );
}

class Membership {
  const Membership({
    required this.id,
    required this.status,
    required this.fullName,
    required this.monthlyFee,
    required this.currency,
    this.memberNo,
    this.phone,
    this.statusReason,
    this.approvedAt,
    this.tier,
    this.role,
  });
  final String id, status, fullName, currency;
  final int monthlyFee;
  final String? memberNo, phone, statusReason, approvedAt;
  final LocalizedText? tier, role;
  bool get canPay => status == 'active' || status == 'suspended';
  factory Membership.fromJson(Map j) => Membership(
        id: j['id'] as String,
        status: j['status'] as String,
        fullName: j['fullName'] as String? ?? '',
        monthlyFee: (j['monthlyFee'] as num?)?.toInt() ?? 0,
        currency: j['currency'] as String? ?? 'BDT',
        memberNo: j['memberNo'] as String?,
        phone: j['phone'] as String?,
        statusReason: j['statusReason'] as String?,
        approvedAt: j['approvedAt'] as String?,
        tier: LocalizedText.maybe((j['tier'] as Map?)?['name']),
        role: LocalizedText.maybe((j['role'] as Map?)?['name']),
      );
}

class MemberSummary {
  const MemberSummary({required this.currentPeriod, this.owedMonths = 0, this.owedAmount = 0, this.pendingPayments = 0, this.pendingAmount = 0, this.paidThrough});
  final String currentPeriod;
  final int owedMonths, owedAmount, pendingPayments, pendingAmount;
  final String? paidThrough;
  factory MemberSummary.fromJson(Map j) => MemberSummary(
        currentPeriod: j['currentPeriod'] as String,
        owedMonths: (j['owedMonths'] as num?)?.toInt() ?? 0,
        owedAmount: (j['owedAmount'] as num?)?.toInt() ?? 0,
        pendingPayments: (j['pendingPayments'] as num?)?.toInt() ?? 0,
        pendingAmount: (j['pendingAmount'] as num?)?.toInt() ?? 0,
        paidThrough: j['paidThrough'] as String?,
      );
}

class MyMembership {
  const MyMembership({this.membership, this.summary, this.dues = const [], this.payments = const []});
  final Membership? membership;
  final MemberSummary? summary;
  final List<Dues> dues;
  final List<MemberPayment> payments;
  factory MyMembership.fromJson(Map j) => MyMembership(
        membership: j['membership'] == null ? null : Membership.fromJson(j['membership'] as Map),
        summary: j['summary'] == null ? null : MemberSummary.fromJson(j['summary'] as Map),
        dues: [for (final d in j['dues'] as List? ?? const []) Dues.fromJson(d as Map)],
        payments: [for (final p in j['payments'] as List? ?? const []) MemberPayment.fromJson(p as Map)],
      );
}

class PaymentAccount {
  const PaymentAccount({required this.method, required this.label, required this.account, this.accountType, this.instructions});
  final String method, label, account;
  final String? accountType;
  final LocalizedText? instructions;
  factory PaymentAccount.fromJson(Map j) => PaymentAccount(
        method: j['method'] as String? ?? 'other',
        label: j['label'] as String? ?? '',
        account: j['account'] as String? ?? '',
        accountType: j['accountType'] as String?,
        instructions: LocalizedText.maybe(j['instructions']),
      );
}

class Tier {
  const Tier({required this.id, required this.name, this.description, required this.monthlyFee, required this.currency, required this.open});
  final String id, currency;
  final LocalizedText name;
  final LocalizedText? description;
  final int monthlyFee;
  final bool open;
  factory Tier.fromJson(Map j) => Tier(
        id: j['id'] as String,
        name: LocalizedText.fromJson(j['name']),
        description: LocalizedText.maybe(j['description']),
        monthlyFee: (j['monthlyFee'] as num?)?.toInt() ?? 0,
        currency: j['currency'] as String? ?? 'BDT',
        open: j['openForApplication'] != false,
      );
}

class MembershipOptions {
  const MembershipOptions({required this.applicationsOpen, required this.tiers, required this.accounts, required this.dueDay, required this.maxAdvanceMonths, required this.currentPeriod});
  final bool applicationsOpen;
  final List<Tier> tiers;
  final List<PaymentAccount> accounts;
  final int dueDay, maxAdvanceMonths;
  final String currentPeriod;
  factory MembershipOptions.fromJson(Map j) => MembershipOptions(
        applicationsOpen: j['applicationsOpen'] != false,
        tiers: [for (final t in j['tiers'] as List? ?? const []) Tier.fromJson(t as Map)],
        accounts: [for (final a in j['paymentAccounts'] as List? ?? const []) PaymentAccount.fromJson(a as Map)],
        dueDay: (j['dueDay'] as num?)?.toInt() ?? 10,
        maxAdvanceMonths: (j['maxAdvanceMonths'] as num?)?.toInt() ?? 0,
        currentPeriod: j['currentPeriod'] as String,
      );
}

typedef PayableMonth = ({String period, int amount, bool owed});

/// Months a member can pay for now: owed months not already in a payment awaiting review,
/// then months ahead (up to the advance limit) at the current fee.
List<PayableMonth> payableMonths(int monthlyFee, List<Dues> dues, List<MemberPayment> payments, String current, int maxAdvance) {
  final pending = {for (final p in payments.where((p) => p.status == 'submitted')) ...p.periods};
  final owed = [
    for (final d in dues)
      if (d.status == 'due' && !pending.contains(d.period)) (period: d.period, amount: d.amount, owed: d.period.compareTo(current) <= 0),
  ]..sort((a, b) => a.period.compareTo(b.period));
  if (monthlyFee <= 0) return owed;
  final known = {for (final d in dues) d.period};
  return [
    ...owed,
    for (var i = 1; i <= maxAdvance; i++)
      if (!known.contains(addMonths(current, i)) && !pending.contains(addMonths(current, i))) (period: addMonths(current, i), amount: monthlyFee, owed: false),
  ];
}

String memberStatusName(AppLocalizations l, String s) => switch (s) {
      'pending' => l.memberStatusPending,
      'active' => l.memberStatusActive,
      'rejected' => l.memberStatusRejected,
      'suspended' => l.memberStatusSuspended,
      _ => l.memberStatusCancelled,
    };

String dueStatusName(AppLocalizations l, String s) => switch (s) {
      'paid' => l.duePaid,
      'waived' => l.dueWaived,
      _ => l.dueDue,
    };

String paymentStatusName(AppLocalizations l, String s) => switch (s) {
      'verified' => l.payStatusVerified,
      'rejected' => l.payStatusRejected,
      _ => l.payStatusSubmitted,
    };

// ---------- providers ----------

final membershipOptionsProvider = FutureProvider<MembershipOptions>((ref) async => MembershipOptions.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/membership/options')));

final myMembershipProvider = FutureProvider<MyMembership>((ref) async {
  if (ref.watch(authProvider) is! SignedIn) return const MyMembership();
  return MyMembership.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/me/membership'));
});

/// Saves a receipt PDF and opens the share sheet; a seam so tests can record instead.
typedef ReceiptHandler = Future<void> Function(List<int> bytes, String filename);
final receiptHandlerProvider = Provider<ReceiptHandler>((ref) => (bytes, filename) async {
      final file = File('${(await getTemporaryDirectory()).path}/$filename');
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path, mimeType: 'application/pdf')], subject: filename));
    });

// ---------- membership home ----------

class MembershipScreen extends ConsumerWidget {
  const MembershipScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final signedIn = ref.watch(authProvider) is SignedIn;
    final res = ref.watch(myMembershipProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.featMembership)),
      body: !signedIn
          ? signInPrompt(context, l.memberSignIn, '/membership')
          : switch (res) {
              AsyncData(:final value) => RefreshIndicator(
                  onRefresh: () => ref.refresh(myMembershipProvider.future),
                  child: switch (value.membership) {
                    null => const _ApplyForm(),
                    final m when m.status == 'rejected' || (m.status == 'cancelled' && m.memberNo == null) => _ApplyForm(previous: m),
                    final m when m.status == 'pending' => const _Pending(),
                    _ => _MemberView(data: value),
                  },
                ),
              AsyncError(:final error) => retryView(context, error, () => ref.invalidate(myMembershipProvider)),
              _ => spinner,
            },
    );
  }
}

class _Pending extends ConsumerWidget {
  const _Pending();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const Icon(Icons.hourglass_top), const SizedBox(width: 8), Expanded(child: Text(l.memberPending, key: const Key('member-pending')))]),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () async {
                if (await guarded(context, () => ref.read(apiClientProvider).post<dynamic>('/me/membership/withdraw'))) ref.invalidate(myMembershipProvider);
              },
              child: Text(l.memberWithdraw),
            ),
          ]),
        ),
      ),
    ]);
  }
}

class _ApplyForm extends ConsumerStatefulWidget {
  const _ApplyForm({this.previous});
  final Membership? previous;
  @override
  ConsumerState<_ApplyForm> createState() => _ApplyFormState();
}

class _ApplyFormState extends ConsumerState<_ApplyForm> {
  String? _tierId;
  late final _name = TextEditingController(text: widget.previous?.fullName);
  late final _phone = TextEditingController(text: widget.previous?.phone);
  final _address = TextEditingController(), _note = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _address, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit(Tier tier) async {
    final l = context.l10n;
    if (_name.text.trim().length < 2) return snack(context, l.memberFullName);
    setState(() => _busy = true);
    final ok = await guarded(context, () => ref.read(apiClientProvider).post<dynamic>('/me/membership/apply', body: {
          'tierId': tier.id,
          'fullName': _name.text.trim(),
          if (_phone.text.trim().isNotEmpty) 'phone': _phone.text.trim(),
          if (_address.text.trim().isNotEmpty) 'address': _address.text.trim(),
          if (_note.text.trim().isNotEmpty) 'note': _note.text.trim(),
        }));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      snack(context, l.memberApplied);
      ref.invalidate(myMembershipProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    return switch (ref.watch(membershipOptionsProvider)) {
      AsyncData(value: final o) => () {
          final open = o.tiers.where((x) => x.open).toList();
          if (!o.applicationsOpen || open.isEmpty) return ListView(children: [emptyView(l.memberClosed)]);
          final tier = open.firstWhere((x) => x.id == _tierId, orElse: () => open.first);
          return ListView(padding: const EdgeInsets.all(16), children: [
            if (widget.previous?.status == 'rejected')
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(padding: const EdgeInsets.all(12), child: Text([l.memberRejected, ?widget.previous?.statusReason].join(' '))),
              ),
            Text(widget.previous != null ? l.memberApplyAgain : l.memberApply, style: t.titleLarge),
            const SizedBox(height: 4),
            Text(l.memberApplyIntro, style: t.bodySmall),
            const SizedBox(height: 12),
            Text(l.memberType, style: t.titleSmall),
            RadioGroup<String>(
              groupValue: tier.id,
              onChanged: (v) => setState(() => _tierId = v),
              child: Column(children: [
                for (final x in open)
                  RadioListTile<String>(
                    key: Key('tier-${x.id}'),
                    value: x.id,
                    contentPadding: EdgeInsets.zero,
                    title: Text(x.name.pick(lang)),
                    subtitle: Text([x.monthlyFee > 0 ? l.memberPerMonth(formatMoney(x.monthlyFee, x.currency, lang)) : l.memberNoDues, ?x.description?.pick(lang)].join('\n')),
                  ),
              ]),
            ),
            TextField(key: const Key('member-name'), controller: _name, textCapitalization: TextCapitalization.words, decoration: InputDecoration(labelText: l.memberFullName)),
            TextField(controller: _phone, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: l.memberPhone)),
            TextField(controller: _address, decoration: InputDecoration(labelText: l.memberAddress)),
            TextField(controller: _note, maxLines: 3, maxLength: 1000, decoration: InputDecoration(labelText: l.memberNote)),
            const SizedBox(height: 8),
            FilledButton(key: const Key('member-apply'), onPressed: _busy ? null : () => _submit(tier), child: Text(l.memberSubmit)),
          ]);
        }(),
      AsyncError(:final error) => retryView(context, error, () => ref.invalidate(membershipOptionsProvider)),
      _ => spinner,
    };
  }
}

class _MemberView extends ConsumerWidget {
  const _MemberView({required this.data});
  final MyMembership data;

  Future<void> _receipt(BuildContext context, WidgetRef ref, MemberPayment p) async {
    await guarded(context, () async {
      final bytes = await ref.read(apiClientProvider).get<List<int>>('/me/membership/payments/${p.id}/receipt', options: Options(responseType: ResponseType.bytes));
      await ref.read(receiptHandlerProvider)(bytes, '${p.receiptNo ?? p.id}.pdf');
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final m = data.membership!;
    final s = data.summary;
    final dueDay = ref.watch(membershipOptionsProvider).value?.dueDay;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Card(
        key: const Key('member-card'),
        color: cs.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.memberCard, style: t.labelMedium?.copyWith(color: cs.onPrimaryContainer)),
            const SizedBox(height: 6),
            Text(m.fullName, style: t.titleLarge?.copyWith(color: cs.onPrimaryContainer)),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              if (m.memberNo != null) Chip(label: Text(l.memberNo(m.memberNo!))),
              if (m.tier != null) Chip(label: Text(m.tier!.pick(lang))),
              if (m.role != null) Chip(avatar: const Icon(Icons.workspace_premium, size: 18), label: Text(m.role!.pick(lang))),
              Chip(label: Text(memberStatusName(l, m.status))),
            ]),
            if (m.approvedAt != null) Text(l.memberSince(DateFormat.yMMMd(lang).format(DateTime.parse(m.approvedAt!).toLocal())), style: t.bodySmall?.copyWith(color: cs.onPrimaryContainer)),
          ]),
        ),
      ),
      if (m.status == 'suspended' || m.status == 'cancelled')
        Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text([m.status == 'suspended' ? l.memberSuspended : l.memberCancelled, ?m.statusReason].join(' '))),
      if (s != null)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.memberOwed, style: t.labelLarge),
              const SizedBox(height: 4),
              Text(
                s.owedMonths > 0 ? '${formatMoney(s.owedAmount, m.currency, lang)} · ${l.memberOwedMonths(s.owedMonths)}' : l.memberAllPaid,
                key: const Key('member-owed'),
                style: t.headlineSmall,
              ),
              if (s.paidThrough != null) Text(l.memberPaidThrough(periodLabel(s.paidThrough!, lang))),
              if (s.pendingPayments > 0) Text(l.memberAwaiting(formatMoney(s.pendingAmount, m.currency, lang))),
              Text(
                [m.monthlyFee > 0 ? l.memberMonthlyFee(formatMoney(m.monthlyFee, m.currency, lang)) : l.memberNoDues, if (m.monthlyFee > 0 && dueDay != null) l.memberDueBy(dueDay)].join(' · '),
                style: t.bodySmall,
              ),
              if (m.canPay && m.monthlyFee > 0) ...[
                const SizedBox(height: 8),
                FilledButton.icon(key: const Key('member-pay'), icon: const Icon(Icons.payments_outlined), label: Text(l.memberPay), onPressed: () => context.push('/membership/pay')),
              ],
            ]),
          ),
        ),
      if (data.payments.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text(l.memberPayments, style: t.titleMedium),
        for (final p in data.payments)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(formatMoney(p.amount, p.currency, lang)),
            subtitle: Text([
              p.periods.map((x) => periodLabel(x, lang, short: true)).join(', '),
              [methodNames[p.method] ?? p.method, ?p.transactionId].join(' · '),
              if (p.status == 'rejected' && p.reviewNote != null) p.reviewNote!,
            ].join('\n')),
            isThreeLine: true,
            trailing: p.status == 'verified' && p.receiptNo != null
                ? TextButton.icon(icon: const Icon(Icons.receipt_long), label: Text(l.memberReceipt), onPressed: () => _receipt(context, ref, p))
                : Chip(label: Text(paymentStatusName(l, p.status))),
          ),
      ],
      if (data.dues.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text(l.memberDues, style: t.titleMedium),
        for (final d in data.dues)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(periodLabel(d.period, lang)),
            subtitle: Text(formatMoney(d.amount, d.currency, lang)),
            trailing: Text(dueStatusName(l, d.status), style: TextStyle(color: d.status == 'due' ? cs.error : cs.primary)),
          ),
      ],
    ]);
  }
}

// ---------- paying dues ----------

class PayDuesScreen extends ConsumerWidget {
  const PayDuesScreen({super.key, this.months});

  /// Months to tick at the start (a premium package): owed months first, then months ahead.
  final int? months;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final mine = ref.watch(myMembershipProvider);
    final opts = ref.watch(membershipOptionsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.payTitle)),
      body: switch ((mine, opts)) {
        (AsyncData(value: final d), AsyncData(value: final o)) => d.membership?.canPay == true ? _PayForm(data: d, options: o, months: months) : emptyView(l.payOnly),
        (AsyncError(:final error), _) || (_, AsyncError(:final error)) => retryView(context, error, () {
            ref.invalidate(myMembershipProvider);
            ref.invalidate(membershipOptionsProvider);
          }),
        _ => spinner,
      },
    );
  }
}

/// The organisation's accounts to send money to; copying one also picks its method.
class PaymentAccountsSection extends ConsumerWidget {
  const PaymentAccountsSection({super.key, required this.accounts, required this.steps, required this.none, required this.onPick});
  final List<PaymentAccount> accounts;
  final String steps, none;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(l.payWhere, style: t.titleMedium),
      if (accounts.isEmpty)
        Text(none)
      else ...[
        Text(steps, style: t.bodySmall),
        for (final a in accounts)
          Card(
            child: ListTile(
              title: Text(a.label),
              subtitle: Text([[a.account, ?a.accountType].join(' · '), ?a.instructions?.pick(lang)].join('\n')),
              trailing: a.account.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l.payCopy,
                      icon: const Icon(Icons.copy),
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: a.account));
                        onPick(a.method);
                        if (context.mounted) snack(context, l.payCopied);
                      },
                    ),
            ),
          ),
      ],
    ]);
  }
}

class _PayForm extends ConsumerStatefulWidget {
  const _PayForm({required this.data, required this.options, this.months});
  final MyMembership data;
  final MembershipOptions options;
  final int? months;
  @override
  ConsumerState<_PayForm> createState() => _PayFormState();
}

class _PayFormState extends ConsumerState<_PayForm> {
  late final List<PayableMonth> _months;
  late Set<String> _periods;
  late String _method;
  final _amount = TextEditingController(), _trx = TextEditingController(), _payer = TextEditingController(), _note = TextEditingController();
  DateTime _paidOn = DateTime.now();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final m = widget.data.membership!;
    _months = payableMonths(m.monthlyFee, widget.data.dues, widget.data.payments, widget.data.summary?.currentPeriod ?? widget.options.currentPeriod, widget.options.maxAdvanceMonths);
    final owed = _months.where((x) => x.owed).map((x) => x.period);
    final want = widget.months;
    _periods = want != null && want > 0
        ? _months.take(math.max(want, owed.length)).map((x) => x.period).toSet()
        : (owed.isNotEmpty ? owed.toSet() : _months.take(1).map((x) => x.period).toSet());
    _method = widget.options.accounts.firstOrNull?.method ?? 'bkash';
  }

  @override
  void dispose() {
    for (final c in [_amount, _trx, _payer, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  int get _expected => _months.where((x) => _periods.contains(x.period)).fold(0, (n, x) => n + x.amount);

  Future<void> _submit() async {
    final l = context.l10n;
    final currency = widget.data.membership!.currency;
    final typed = double.tryParse(_amount.text.trim());
    final amount = typed == null ? _expected : (typed * minorFactor(currency)).round();
    if (_periods.isEmpty || amount <= 0) return;
    if (needsTransactionId(_method) && !trxPattern.hasMatch(_trx.text.trim())) return snack(context, l.payTrxInvalid);
    setState(() => _busy = true);
    final ok = await guarded(context, () => ref.read(apiClientProvider).post<dynamic>('/me/membership/payments', body: {
          'amount': amount,
          'method': _method,
          if (_trx.text.trim().isNotEmpty) 'transactionId': _trx.text.trim(),
          if (_payer.text.trim().isNotEmpty) 'payerAccount': _payer.text.trim(),
          'paidOn': DateFormat('yyyy-MM-dd').format(_paidOn),
          'periods': (_periods.toList()..sort()),
          if (_note.text.trim().isNotEmpty) 'note': _note.text.trim(),
        }));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      ref.invalidate(myMembershipProvider);
      snack(context, l.paySent);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    final currency = widget.data.membership!.currency;
    if (_months.isEmpty) return emptyView(l.payNothing);
    final accounts = widget.options.accounts;
    return ListView(padding: const EdgeInsets.all(16), children: [
      PaymentAccountsSection(accounts: accounts, steps: l.paySteps, none: l.payWhereNone, onPick: (m) => setState(() => _method = m)),
      const SizedBox(height: 12),
      Text(l.payMonths, style: t.titleMedium),
      for (final x in _months)
        CheckboxListTile(
          key: Key('pay-${x.period}'),
          contentPadding: EdgeInsets.zero,
          value: _periods.contains(x.period),
          title: Text(periodLabel(x.period, lang)),
          subtitle: Text([formatMoney(x.amount, currency, lang), if (!x.owed) l.payAhead].join(' · ')),
          onChanged: (v) => setState(() => v == true ? _periods.add(x.period) : _periods.remove(x.period)),
        ),
      const SizedBox(height: 8),
      DropdownButtonFormField<String>(
        initialValue: _method,
        decoration: InputDecoration(labelText: l.payMethod),
        items: [for (final m in paymentMethods) DropdownMenuItem(value: m, child: Text(methodNames[m]!))],
        onChanged: (v) => setState(() => _method = v ?? _method),
      ),
      TextField(
        controller: _amount,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
        decoration: InputDecoration(labelText: l.payAmount, suffixText: currency, hintText: (_expected / minorFactor(currency)).toStringAsFixed(0), helperText: l.payExpected(formatMoney(_expected, currency, lang))),
      ),
      TextField(
        key: const Key('pay-trx'),
        controller: _trx,
        textCapitalization: TextCapitalization.characters,
        autocorrect: false,
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9\-_/]')), LengthLimitingTextInputFormatter(60)],
        decoration: InputDecoration(labelText: needsTransactionId(_method) ? '${l.payTrx} *' : l.payTrx, helperText: l.payTrxHelp),
      ),
      TextField(controller: _payer, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: l.payPayer)),
      ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(l.payPaidOn),
        subtitle: Text(DateFormat.yMMMd(lang).format(_paidOn)),
        trailing: const Icon(Icons.calendar_today),
        onTap: () async {
          final d = await showDatePicker(context: context, initialDate: _paidOn, firstDate: DateTime.now().subtract(const Duration(days: 365)), lastDate: DateTime.now());
          if (d != null) setState(() => _paidOn = d);
        },
      ),
      TextField(controller: _note, maxLength: 500, decoration: InputDecoration(labelText: l.payNote)),
      FilledButton(key: const Key('pay-submit'), onPressed: _busy || _periods.isEmpty ? null : _submit, child: Text(l.paySubmit)),
    ]);
  }
}

// ---------- donation appeals ----------

class Appeal {
  const Appeal({required this.id, required this.title, required this.message, this.suggestedAmount, this.currency = 'BDT', this.deadline, this.campaignId, this.campaignTitle});
  final String id, currency;
  final LocalizedText title, message;
  final int? suggestedAmount;
  final String? deadline, campaignId;
  final LocalizedText? campaignTitle;
  factory Appeal.fromJson(Map j) => Appeal(
        id: j['id'] as String,
        title: LocalizedText.fromJson(j['title']),
        message: LocalizedText.fromJson(j['message']),
        suggestedAmount: (j['suggestedAmount'] as num?)?.toInt(),
        currency: j['currency'] as String? ?? 'BDT',
        deadline: j['deadline'] as String?,
        campaignId: (j['campaign'] as Map?)?['id'] as String?,
        campaignTitle: LocalizedText.maybe((j['campaign'] as Map?)?['title']),
      );
}

final appealsProvider = FutureProvider<List<Appeal>>((ref) async {
  ref.watch(authProvider);
  return [for (final a in await ref.watch(apiClientProvider).get<List<dynamic>>('/donations/appeals')) Appeal.fromJson(a as Map)];
});

final appealProvider = FutureProvider.family<Appeal, String>((ref, id) async {
  ref.watch(authProvider);
  return Appeal.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/donations/appeals/$id'));
});

/// Recent appeals at the top of the donations screen (nothing when there are none).
class AppealsSection extends ConsumerWidget {
  const AppealsSection({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final list = ref.watch(appealsProvider).value ?? const [];
    if (list.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(padding: const EdgeInsets.only(top: 8, bottom: 4), child: Text(l.appealRecent, style: Theme.of(context).textTheme.titleMedium)),
      for (final a in list)
        Card(
          child: ListTile(
            leading: const Icon(Icons.campaign_outlined),
            title: Text(a.title.pick(lang)),
            subtitle: Text(a.message.pick(lang), maxLines: 2, overflow: TextOverflow.ellipsis),
            onTap: () => context.push('/donate/appeals/${a.id}'),
          ),
        ),
    ]);
  }
}

class AppealScreen extends ConsumerWidget {
  const AppealScreen({super.key, required this.id});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    final res = ref.watch(appealProvider(id));
    return Scaffold(
      appBar: AppBar(title: Text(res.value?.title.pick(lang) ?? l.appealTitle)),
      body: switch (res) {
        AsyncData(value: final a) => ListView(padding: const EdgeInsets.all(16), children: [
            Text(a.message.pick(lang), style: t.bodyLarge),
            const SizedBox(height: 12),
            if (a.suggestedAmount != null) Text(l.appealSuggested(formatMoney(a.suggestedAmount!, a.currency, lang)), style: t.titleSmall),
            if (a.deadline != null) Text(l.appealDeadline(DateFormat.yMMMd(lang).format(DateTime.parse(a.deadline!).toLocal()))),
            const SizedBox(height: 16),
            if (a.campaignId != null)
              FilledButton.icon(
                icon: const Icon(Icons.volunteer_activism),
                label: Text([l.appealGive, ?a.campaignTitle?.pick(lang)].join(' · ')),
                onPressed: () => context.push('/donate/${a.campaignId}'),
              )
            else
              Text(l.appealNoCampaign),
          ]),
        AsyncError(:final error) => retryView(context, error, () => ref.invalidate(appealProvider(id))),
        _ => spinner,
      },
    );
  }
}
