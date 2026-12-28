import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../../core/widgets/saved_image.dart';
import '../../app/app.dart';
import '../../core/config/providers.dart';
import '../../core/settings/settings.dart';
import '../../data/models/localized.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import 'common.dart';
import 'membership.dart' show AppealsSection, PaymentAccount, PaymentAccountsSection, appealsProvider, trxPattern;

class Campaign {
  const Campaign({
    required this.id,
    required this.title,
    this.description,
    this.beneficiary = '',
    this.registrationInfo,
    this.currency = 'BDT',
    this.currencies = const [],
    this.goal,
    this.presets = const [],
    this.endsAt,
    this.coverUrl,
    this.raised = 0,
    this.donors = 0,
    this.progress,
    this.recent = const [],
  });
  final String id, beneficiary, currency;
  final LocalizedText title;
  final LocalizedText? description;
  final String? registrationInfo, endsAt, coverUrl;
  final List<String> currencies;
  final int? goal;
  final List<int> presets;
  final int raised, donors;
  final double? progress;
  final List<({String? name, int amount, String currency})> recent;
  bool get closed => endsAt != null && DateTime.parse(endsAt!).isBefore(DateTime.now());

  factory Campaign.fromJson(Map j) => Campaign(
        id: j['id'] as String,
        title: LocalizedText.fromJson(j['title']),
        description: LocalizedText.maybe(j['description']),
        beneficiary: j['beneficiary'] as String? ?? '',
        registrationInfo: j['registrationInfo'] as String?,
        currency: j['currency'] as String? ?? 'BDT',
        currencies: [for (final c in j['acceptedCurrencies'] as List? ?? const []) c as String],
        goal: (j['goalAmount'] as num?)?.toInt(),
        presets: [for (final p in j['presetAmounts'] as List? ?? const []) (p as num).toInt()],
        endsAt: j['endsAt'] as String?,
        coverUrl: j['coverUrl'] as String?,
        raised: (j['raised'] as num?)?.toInt() ?? 0,
        donors: (j['donors'] as num?)?.toInt() ?? 0,
        progress: (j['progress'] as num?)?.toDouble(),
        recent: [
          for (final r in j['recentDonors'] as List? ?? const [])
            (name: (r as Map)['name'] as String?, amount: (r['amount'] as num).toInt(), currency: r['currency'] as String? ?? 'BDT'),
        ],
      );
}

/// Minor units per major unit; minimums the backend enforces (minor units).
int minorFactor(String c) => c == 'JPY' ? 1 : 100;
int minimumMinor(String c) => const {'BDT': 1000, 'INR': 1000, 'JPY': 100}[c] ?? 100;
String formatMoney(int minor, String currency, String lang) =>
    NumberFormat.simpleCurrency(locale: lang == 'en' ? 'en_IN' : lang, name: currency, decimalDigits: minorFactor(currency) == 1 || minor % 100 == 0 ? 0 : 2).format(minor / minorFactor(currency));

String donationState(AppLocalizations l, String s) => switch (s) {
      'succeeded' => l.donateStateSucceeded,
      'failed' => l.donateStateFailed,
      'cancelled' => l.donateStateCancelled,
      'refunded' => l.donateStateRefunded,
      _ => l.donateStatePending,
    };

final campaignsProvider = FutureProvider<List<Campaign>>((ref) async => [
      for (final c in await ref.watch(apiClientProvider).get<List<dynamic>>('/donations/campaigns')) Campaign.fromJson(c as Map),
    ]);

final campaignProvider = FutureProvider.family<Campaign, String>((ref, id) async => Campaign.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/donations/campaigns/$id')));

/// Donors send money to the organisation's own account and report the transaction ID; a moderator checks it.
const donationMethods = ['bkash', 'nagad', 'rocket', 'upay', 'bank', 'other'];
const _methodNames = {'bkash': 'bKash', 'nagad': 'Nagad', 'rocket': 'Rocket', 'upay': 'Upay', 'bank': 'Bank', 'other': 'Other', 'sslcommerz': 'SSLCommerz', 'stripe': 'Stripe', 'razorpay': 'Razorpay'};
String methodName(String? m) => m == null ? '—' : _methodNames[m] ?? m;

/// Where to send the money, and the minimum per currency.
final donationOptionsProvider = FutureProvider<({List<PaymentAccount> accounts, Map<String, int> minimum})>((ref) async {
  final j = await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/donations/payment-options');
  return (
    accounts: [
      for (final a in j['accounts'] as List? ?? const [])
        if (donationMethods.contains((a as Map)['method'])) PaymentAccount.fromJson(a),
    ],
    minimum: {for (final e in ((j['minimum'] as Map?) ?? const {}).entries) '${e.key}': (e.value as num).toInt()},
  );
});

final myDonationsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  if (ref.watch(authProvider) is! SignedIn) return const [];
  return [for (final d in await ref.watch(apiClientProvider).get<List<dynamic>>('/me/donations')) (d as Map).cast<String, dynamic>()];
});

class CampaignsScreen extends ConsumerWidget {
  const CampaignsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final res = ref.watch(campaignsProvider);
    final signedIn = ref.watch(authProvider) is SignedIn;
    return Scaffold(
      appBar: AppBar(title: Text(l.donateTitle), actions: [
        if (signedIn) IconButton(tooltip: l.donateMine, icon: const Icon(Icons.receipt_long), onPressed: () => context.push('/donate/mine')),
      ]),
      body: switch (res) {
        AsyncData(:final value) when value.isEmpty => ListView(padding: const EdgeInsets.all(12), children: [const AppealsSection(), emptyView(l.donateEmpty)]),
        AsyncData(:final value) => RefreshIndicator(
            onRefresh: () {
              ref.invalidate(appealsProvider);
              return ref.refresh(campaignsProvider.future);
            },
            child: ListView(padding: const EdgeInsets.all(12), children: [
              const AppealsSection(),
              Text(l.donateSubtitle),
              for (final c in value)
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => context.push('/donate/${c.id}'),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      if (c.coverUrl != null) AspectRatio(aspectRatio: 2, child: SavedImage(c.coverUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink())),
                      Padding(padding: const EdgeInsets.all(12), child: _Progress(c: c, lang: lang)),
                    ]),
                  ),
                ),
            ]),
          ),
        AsyncError(:final error) => retryView(context, error, () => ref.invalidate(campaignsProvider)),
        _ => spinner,
      },
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.c, required this.lang});
  final Campaign c;
  final String lang;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(c.title.pick(lang), style: t.titleMedium),
      const SizedBox(height: 6),
      if (c.progress != null) LinearProgressIndicator(value: c.progress!.clamp(0, 1).toDouble(), minHeight: 6, borderRadius: BorderRadius.circular(3)),
      const SizedBox(height: 4),
      Text(
        [
          c.goal != null ? l.donateRaised(formatMoney(c.raised, c.currency, lang), formatMoney(c.goal!, c.currency, lang)) : formatMoney(c.raised, c.currency, lang),
          l.donateDonors(c.donors),
        ].join(' · '),
        style: t.bodySmall,
      ),
    ]);
  }
}

class CampaignScreen extends ConsumerStatefulWidget {
  const CampaignScreen({super.key, required this.id});
  final String id;
  @override
  ConsumerState<CampaignScreen> createState() => _CampaignScreenState();
}

class _CampaignScreenState extends ConsumerState<CampaignScreen> {
  String? _currency, _method;
  int? _preset;
  final _custom = TextEditingController(),
      _name = TextEditingController(),
      _email = TextEditingController(),
      _message = TextEditingController(),
      _trx = TextEditingController(),
      _payer = TextEditingController();
  DateTime _paidOn = DateTime.now();
  bool _anonymous = false, _busy = false;
  final _key = const Uuid().v4();

  @override
  void dispose() {
    for (final c in [_custom, _name, _email, _message, _trx, _payer]) {
      c.dispose();
    }
    super.dispose();
  }

  int? _amount(String currency) {
    if (_preset != null) return _preset;
    final v = double.tryParse(_custom.text.trim());
    return v == null ? null : (v * minorFactor(currency)).round();
  }

  Future<void> _send(Campaign c, String currency, String method, int minimum) async {
    final l = context.l10n;
    final amount = _amount(currency);
    final lang = ref.read(settingsProvider).languageCode;
    if (amount == null || amount < minimum) return snack(context, l.donateMinimum(formatMoney(minimum, currency, lang)));
    if (!trxPattern.hasMatch(_trx.text.trim())) return snack(context, l.payTrxInvalid);
    final signedIn = ref.read(authProvider) is SignedIn;
    if (!signedIn && (_name.text.trim().length < 2 || _email.text.trim().isEmpty)) return snack(context, l.donateGuestHelp);
    setState(() => _busy = true);
    Map<String, dynamic>? res;
    await guarded(context, () async {
      res = await ref.read(apiClientProvider).post<Map<String, dynamic>>('/donations', idempotencyKey: _key, body: {
        'campaignId': c.id,
        'amount': amount,
        'currency': currency,
        'method': method,
        'transactionId': _trx.text.trim().toUpperCase(),
        if (_payer.text.trim().isNotEmpty) 'payerAccount': _payer.text.trim(),
        'paidOn': DateFormat('yyyy-MM-dd').format(_paidOn),
        'anonymous': _anonymous,
        if (_message.text.trim().isNotEmpty) 'message': _message.text.trim(),
        if (_name.text.trim().isNotEmpty) 'donorName': _name.text.trim(),
        if (_email.text.trim().isNotEmpty) 'donorEmail': _email.text.trim(),
      });
    });
    if (!mounted) return;
    setState(() => _busy = false);
    final r = res;
    if (r == null) return;
    ref.invalidate(myDonationsProvider);
    context.pushReplacement('/donate/status/${r['donationId']}?token=${Uri.encodeComponent(r['accessToken'] as String? ?? '')}');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final res = ref.watch(campaignProvider(widget.id));
    final opts = ref.watch(donationOptionsProvider);
    final signedIn = ref.watch(authProvider) is SignedIn;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(res.value?.title.pick(lang) ?? l.donateTitle)),
      body: switch (res) {
        AsyncData(value: final c) => () {
            final currency = _currency ?? c.currency;
            final accounts = opts.value?.accounts ?? const <PaymentAccount>[];
            final method = _method ?? accounts.firstOrNull?.method ?? 'bkash';
            final minimum = opts.value?.minimum[currency] ?? minimumMinor(currency);
            final currencies = {c.currency, ...c.currencies}.toList();
            return ListView(padding: const EdgeInsets.all(16), children: [
              if (c.coverUrl != null)
                ClipRRect(borderRadius: BorderRadius.circular(12), child: AspectRatio(aspectRatio: 2, child: SavedImage(c.coverUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink()))),
              const SizedBox(height: 12),
              _Progress(c: c, lang: lang),
              if (c.description != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(c.description!.pick(lang), style: t.bodyLarge)),
              const SizedBox(height: 8),
              Text('${l.donateBeneficiary}: ${c.beneficiary}${c.registrationInfo != null ? ' (${c.registrationInfo})' : ''}', style: t.bodySmall),
              if (c.endsAt != null) Text(l.donateEndsOn(DateFormat.yMMMd(lang).format(DateTime.parse(c.endsAt!).toLocal())), style: t.bodySmall),
              const Divider(height: 32),
              if (c.closed)
                Text(l.donateClosed)
              else if (opts is AsyncError)
                retryView(context, opts.error!, () => ref.invalidate(donationOptionsProvider))
              else if (!opts.hasValue)
                spinner
              else if (accounts.isEmpty)
                Text(l.donateNoAccounts)
              else ...[
                PaymentAccountsSection(accounts: accounts, steps: l.donateSteps, none: l.donateNoAccounts, onPick: (m) => setState(() => _method = m)),
                const SizedBox(height: 12),
                if (currencies.length > 1)
                  DropdownButtonFormField<String>(
                    initialValue: currency,
                    decoration: InputDecoration(labelText: l.donateCurrency),
                    items: [for (final x in currencies) DropdownMenuItem(value: x, child: Text(x))],
                    onChanged: (v) => setState(() {
                      _currency = v;
                      _preset = null;
                    }),
                  ),
                Text(l.donateAmount, style: t.titleSmall),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  for (final p in currency == c.currency ? c.presets : const <int>[])
                    ChoiceChip(label: Text(formatMoney(p, currency, lang)), selected: _preset == p, onSelected: (_) => setState(() => _preset = p)),
                ]),
                TextField(
                  controller: _custom,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
                  decoration: InputDecoration(labelText: l.donateCustom, suffixText: currency, helperText: l.donateMinimum(formatMoney(minimum, currency, lang))),
                  onChanged: (_) => setState(() => _preset = null),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  key: ValueKey(method),
                  initialValue: method,
                  decoration: InputDecoration(labelText: l.payMethod),
                  items: [for (final m in donationMethods) DropdownMenuItem(value: m, child: Text(methodName(m)))],
                  onChanged: (v) => setState(() => _method = v),
                ),
                TextField(
                  key: const Key('donate-trx'),
                  controller: _trx,
                  textCapitalization: TextCapitalization.characters,
                  autocorrect: false,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9\-_/]')), LengthLimitingTextInputFormatter(60)],
                  decoration: InputDecoration(labelText: '${l.payTrx} *', helperText: l.payTrxHelp),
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
                TextField(controller: _name, decoration: InputDecoration(labelText: l.donateName)),
                if (!signedIn) TextField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: l.donateEmail, helperText: l.donateGuestHelp)),
                TextField(controller: _message, maxLength: 300, decoration: InputDecoration(labelText: l.donateMessage)),
                CheckboxListTile(contentPadding: EdgeInsets.zero, title: Text(l.donateAnonymous), value: _anonymous, onChanged: (v) => setState(() => _anonymous = v ?? false)),
                FilledButton.icon(
                  key: const Key('donate-send'),
                  icon: const Icon(Icons.send),
                  label: Text(l.donateSend),
                  onPressed: _busy ? null : () => _send(c, currency, method, minimum),
                ),
              ],
              if (c.recent.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(l.donateRecent, style: t.titleMedium),
                for (final r in c.recent) ListTile(dense: true, title: Text(r.name ?? l.donateAnonymousDonor), trailing: Text(formatMoney(r.amount, r.currency, lang))),
              ],
            ]);
          }(),
        AsyncError(:final error) => retryView(context, error, () => ref.invalidate(campaignProvider(widget.id))),
        _ => spinner,
      },
    );
  }
}

/// After sending: shows whether a moderator has confirmed it yet (looks again every minute while open), the reason if not, and the receipt once it has.
class DonationStatusScreen extends ConsumerStatefulWidget {
  const DonationStatusScreen({super.key, required this.id, this.token});
  final String id;
  final String? token;
  @override
  ConsumerState<DonationStatusScreen> createState() => _DonationStatusScreenState();
}

class _DonationStatusScreenState extends ConsumerState<DonationStatusScreen> {
  Map<String, dynamic>? _d;
  Object? _error;
  Timer? _poll;
  int _tries = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    _poll?.cancel();
    try {
      final d = await ref.read(apiClientProvider).get<Map<String, dynamic>>('/donations/${widget.id}', query: {'token': widget.token});
      if (!mounted) return;
      setState(() {
        _d = d;
        _error = null;
      });
      if (d['status'] == 'pending' && ++_tries < 30) _poll = Timer(const Duration(minutes: 1), _load);
      if (d['status'] != 'pending') ref.invalidate(myDonationsProvider);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final d = _d;
    final status = d?['status'] as String?;
    final (icon, text) = switch (status) {
      'succeeded' => (Icons.check_circle, l.donateStatusPaid),
      'failed' => (Icons.error_outline, l.donateStatusFailed),
      'cancelled' => (Icons.cancel_outlined, l.donateStatusCancelled),
      'refunded' => (Icons.undo, l.donateStatusRefunded),
      _ => (Icons.hourglass_top, l.donateStatusPending),
    };
    final base = ref.watch(appConfigProvider).apiBaseUrl;
    return Scaffold(
      appBar: AppBar(title: Text(l.donateTitle)),
      body: _error != null && d == null
          ? retryView(context, _error!, _load)
          : d == null
              ? spinner
              : Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Semantics(
                      liveRegion: true,
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(icon, size: 64, color: Theme.of(context).colorScheme.primary),
                        const SizedBox(height: 12),
                        Text(text, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        if (d['reason'] != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(l.donateReason('${d['reason']}'), textAlign: TextAlign.center)),
                        const SizedBox(height: 8),
                        Text(formatMoney((d['amount'] as num).toInt(), d['currency'] as String? ?? 'BDT', lang)),
                        Text([methodName(d['method'] as String?), ?d['transactionId'] as String?].join(' · '), style: Theme.of(context).textTheme.bodySmall),
                        if (d['receiptNo'] != null) Text('${d['receiptNo']}', style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 16),
                        if (status == 'pending') OutlinedButton(onPressed: _load, child: Text(l.donateCheck)),
                        if (status == 'failed' && d['campaignId'] != null) OutlinedButton(onPressed: () => context.pushReplacement('/donate/${d['campaignId']}'), child: Text(l.donateAgain)),
                        if (status == 'succeeded')
                          FilledButton.icon(
                            icon: const Icon(Icons.download),
                            label: Text(l.donateReceipt),
                            onPressed: () => ref.read(urlOpenerProvider)(Uri.parse('$base/donations/${widget.id}/receipt${widget.token != null ? '?token=${Uri.encodeComponent(widget.token!)}' : ''}'), mode: LaunchMode.externalApplication),
                          ),
                      ]),
                    ),
                  ),
                ),
    );
  }
}

class MyDonationsScreen extends ConsumerWidget {
  const MyDonationsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final res = ref.watch(myDonationsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.donateMine)),
      body: switch (res) {
        AsyncData(:final value) when value.isEmpty => emptyView(l.donateNoDonations),
        AsyncData(:final value) => ListView(children: [
            for (final d in value)
              ListTile(
                title: Text(LocalizedText.maybe(d['campaignTitle'])?.pick(lang) ?? ''),
                subtitle: Text(
                  [
                    [formatMoney((d['amount'] as num).toInt(), d['currency'] as String? ?? 'BDT', lang), methodName(d['method'] as String?), ?d['transactionId'] as String?, ?d['receiptNo'] as String?].join(' · '),
                    if (d['reason'] != null) l.donateReason('${d['reason']}'),
                  ].join('\n'),
                ),
                trailing: Chip(label: Text(donationState(l, d['status'] as String? ?? 'pending'))),
                onTap: () => context.push('/donate/status/${d['id']}'),
              ),
          ]),
        AsyncError(:final error) => retryView(context, error, () => ref.invalidate(myDonationsProvider)),
        _ => spinner,
      },
    );
  }
}
