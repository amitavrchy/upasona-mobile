import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../core/settings/settings.dart';
import '../../core/tenant/tenant.dart';
import '../../data/models/localized.dart';
import '../../data/providers.dart';
import '../community/common.dart';
import '../community/donations.dart' show formatMoney, methodName, minorFactor;

/// Something a person said they paid, waiting for a moderator to find it in the statement.
class PendingPayment {
  const PendingPayment({
    required this.kind,
    required this.id,
    required this.amount,
    required this.currency,
    required this.who,
    this.contact,
    this.what,
    this.method,
    this.transactionId,
    this.payerAccount,
    this.paidOn,
    this.note,
  });
  final PaymentKind kind;
  final String id, currency, who;
  final int amount;
  final String? contact, what, method, transactionId, payerAccount, paidOn, note;
}

enum PaymentKind { donation, dues }

final _pendingDonationsProvider = FutureProvider.autoDispose<List<PendingPayment>>((ref) async {
  final lang = ref.watch(settingsProvider).languageCode;
  final rows = await ref.watch(apiClientProvider).get<List<dynamic>>('/admin/donations', query: {'status': 'pending', 'limit': 100});
  return [
    for (final r in rows.cast<Map>())
      PendingPayment(
        kind: PaymentKind.donation,
        id: r['id'] as String,
        amount: (r['amount'] as num).toInt(),
        currency: r['currency'] as String? ?? 'BDT',
        who: r['donorName'] as String? ?? '—',
        contact: [?r['donorPhone'] as String?, ?r['donorEmail'] as String?].join(' · '),
        what: LocalizedText.maybe(r['campaignTitle'])?.pick(lang),
        method: r['method'] as String?,
        transactionId: r['transactionId'] as String?,
        payerAccount: r['payerAccount'] as String?,
        paidOn: r['paidOn'] as String?,
        note: r['message'] as String?,
      ),
  ];
});

final _pendingDuesProvider = FutureProvider.autoDispose<List<PendingPayment>>((ref) async {
  final rows = await ref.watch(apiClientProvider).get<List<dynamic>>('/admin/membership/payments', query: {'status': 'submitted', 'limit': 100});
  return [
    for (final r in rows.cast<Map>())
      PendingPayment(
        kind: PaymentKind.dues,
        id: r['id'] as String,
        amount: (r['amount'] as num).toInt(),
        currency: r['currency'] as String? ?? 'BDT',
        who: r['fullName'] as String? ?? '—',
        contact: r['memberNo'] as String?,
        what: [for (final p in r['periods'] as List? ?? const []) '$p'].join(', '),
        method: r['method'] as String?,
        transactionId: r['transactionId'] as String?,
        payerAccount: r['payerAccount'] as String?,
        paidOn: r['paidOn'] as String?,
        note: r['note'] as String?,
      ),
  ];
});

/// Donations and dues people reported paying, oldest first, to mark received or reject with a reason.
class PaymentReviewScreen extends ConsumerWidget {
  const PaymentReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final on = ref.watch(featureOnProvider);
    final tabs = [
      if (on('donations')) (label: l.donateTitle, provider: _pendingDonationsProvider),
      if (on('membership')) (label: l.reviewDues, provider: _pendingDuesProvider),
    ];
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.reviewPayments),
          bottom: tabs.length > 1 ? TabBar(tabs: [for (final t in tabs) Tab(text: t.label)]) : null,
        ),
        body: tabs.isEmpty ? emptyView(l.reviewNone) : TabBarView(children: [for (final t in tabs) _Queue(provider: t.provider)]),
      ),
    );
  }
}

class _Queue extends ConsumerWidget {
  const _Queue({required this.provider});
  final FutureProvider<List<PendingPayment>> provider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    return switch (ref.watch(provider)) {
      AsyncData(:final value) => RefreshIndicator(
          onRefresh: () => ref.refresh(provider.future),
          child: value.isEmpty
              ? ListView(children: [emptyView(l.reviewNone)])
              : ListView(padding: const EdgeInsets.all(12), children: [
                  Text(l.reviewHint, style: t.bodySmall),
                  const SizedBox(height: 8),
                  for (final p in value)
                    Card(
                      child: ListTile(
                        title: Text('${formatMoney(p.amount, p.currency, lang)} · ${methodName(p.method)}'),
                        subtitle: Text([
                          [p.who, if (p.contact?.isNotEmpty ?? false) p.contact].join(' · '),
                          if (p.what?.isNotEmpty ?? false) p.what!,
                          [if (p.transactionId != null) 'TrxID ${p.transactionId}', if (p.payerAccount != null) p.payerAccount!, if (p.paidOn != null) DateFormat.yMMMd(lang).format(DateTime.parse(p.paidOn!))].join(' · '),
                          if (p.note?.isNotEmpty ?? false) '“${p.note}”',
                        ].join('\n')),
                        isThreeLine: true,
                        onTap: () => _review(context, ref, p),
                      ),
                    ),
                ]),
        ),
      AsyncError(:final error) => retryView(context, error, () => ref.invalidate(provider)),
      _ => spinner,
    };
  }

  Future<void> _review(BuildContext context, WidgetRef ref, PendingPayment p) async {
    final done = await showModalBottomSheet<bool>(context: context, isScrollControlled: true, builder: (_) => _ReviewSheet(p: p));
    if (done == true) ref.invalidate(provider);
  }
}

class _ReviewSheet extends ConsumerStatefulWidget {
  const _ReviewSheet({required this.p});
  final PendingPayment p;
  @override
  ConsumerState<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends ConsumerState<_ReviewSheet> {
  late final _amount = TextEditingController(text: (widget.p.amount / minorFactor(widget.p.currency)).toStringAsFixed(minorFactor(widget.p.currency) == 1 ? 0 : 2));
  final _reason = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  String get _base => widget.p.kind == PaymentKind.donation ? '/admin/donations/${widget.p.id}' : '/admin/membership/payments/${widget.p.id}';

  Future<void> _act(String action, Map<String, dynamic> body, String done) async {
    setState(() => _busy = true);
    final ok = await guarded(context, () => ref.read(apiClientProvider).post<dynamic>('$_base/$action', body: body));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      snack(context, done);
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = widget.p;
    final lang = ref.watch(settingsProvider).languageCode;
    final received = double.tryParse(_amount.text.trim());
    final minor = received == null ? null : (received * minorFactor(p.currency)).round();
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('${methodName(p.method)} · ${p.transactionId ?? '—'}', style: Theme.of(context).textTheme.titleMedium),
          Text('${p.who} · ${formatMoney(p.amount, p.currency, lang)}'),
          const SizedBox(height: 8),
          Text(l.reviewHint, style: Theme.of(context).textTheme.bodySmall),
          if (p.kind == PaymentKind.donation)
            TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
              decoration: InputDecoration(labelText: l.reviewAmountReceived, suffixText: p.currency),
              onChanged: (_) => setState(() {}),
            ),
          const SizedBox(height: 8),
          FilledButton.icon(
            key: const Key('review-verify'),
            icon: const Icon(Icons.check),
            label: Text(l.reviewVerify),
            onPressed: _busy || (p.kind == PaymentKind.donation && (minor == null || minor <= 0))
                ? null
                : () => _act('verify', {if (p.kind == PaymentKind.donation && minor != p.amount) 'amount': minor}, l.reviewVerified),
          ),
          const Divider(height: 32),
          TextField(controller: _reason, maxLength: 500, decoration: InputDecoration(labelText: l.reviewReason), onChanged: (_) => setState(() {})),
          OutlinedButton.icon(
            key: const Key('review-reject'),
            icon: const Icon(Icons.close),
            label: Text(l.reviewReject),
            onPressed: _busy || _reason.text.trim().length < 3 ? null : () => _act('reject', {'reason': _reason.text.trim()}, l.reviewRejected),
          ),
        ]),
      ),
    );
  }
}
