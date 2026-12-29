import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/saved_image.dart';
import '../../app/app.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/vedic.dart';
import '../../data/models/localized.dart';
import '../../data/providers.dart';
import '../auth/auth_controller.dart';
import 'common.dart';
import 'donations.dart' show formatMoney, minorFactor;
import 'events.dart';
import 'membership.dart';

// ---------- models ----------

class TimelineItem {
  const TimelineItem({required this.time, required this.title, this.date, this.description});
  final String time;
  final String? date;
  final LocalizedText title;
  final LocalizedText? description;
  factory TimelineItem.fromJson(Map j) => TimelineItem(
        time: j['time'] as String? ?? '',
        date: j['date'] as String?,
        title: LocalizedText.fromJson(j['title']),
        description: LocalizedText.maybe(j['description']),
      );
}

class EventUpdate {
  const EventUpdate({required this.id, required this.body, required this.createdAt, this.imageUrl});
  final String id;
  final LocalizedText body;
  final DateTime createdAt;
  final String? imageUrl;
  factory EventUpdate.fromJson(Map j) => EventUpdate(
        id: j['id'] as String,
        body: LocalizedText.fromJson(j['body']),
        createdAt: DateTime.parse(j['createdAt'] as String),
        imageUrl: j['imageUrl'] as String?,
      );
}

/// The caller's invitation to an event, with their contribution.
class EventInvite {
  const EventInvite({required this.status, this.contributionAmount, this.contributionStatus = 'none', this.paidAmount, this.transactionId, this.reviewNote});
  final String status, contributionStatus;
  final int? contributionAmount, paidAmount;
  final String? transactionId, reviewNote;
  bool get owes => (contributionAmount ?? 0) > 0 && (contributionStatus == 'none' || contributionStatus == 'rejected');
  factory EventInvite.fromJson(Map j) => EventInvite(
        status: j['status'] as String? ?? 'invited',
        contributionAmount: (j['contributionAmount'] as num?)?.toInt(),
        contributionStatus: j['contributionStatus'] as String? ?? 'none',
        paidAmount: (j['paidAmount'] as num?)?.toInt(),
        transactionId: j['transactionId'] as String?,
        reviewNote: j['reviewNote'] as String?,
      );
}

/// `GET /me/invites`: one upcoming event the caller is invited to.
class MyInvite {
  const MyInvite({required this.eventId, required this.title, required this.kind, required this.startsAt, required this.endsAt, required this.invite, required this.currency, this.venue, this.coverUrl, this.needsContribution = false});
  final String eventId, kind, currency;
  final LocalizedText title;
  final DateTime startsAt, endsAt;
  final String? venue, coverUrl;
  final EventInvite invite;
  final bool needsContribution;
  factory MyInvite.fromJson(Map j) {
    final e = j['event'] as Map;
    return MyInvite(
      eventId: e['id'] as String,
      title: LocalizedText.fromJson(e['title']),
      kind: e['kind'] as String? ?? 'onusthan',
      startsAt: DateTime.parse(e['startsAt'] as String),
      endsAt: DateTime.parse(e['endsAt'] as String),
      venue: e['venue'] as String?,
      coverUrl: e['coverUrl'] as String?,
      currency: e['currency'] as String? ?? 'BDT',
      invite: EventInvite.fromJson(j['invite'] as Map),
      needsContribution: j['needsContribution'] == true,
    );
  }
}

final myInvitesProvider = FutureProvider<List<MyInvite>>((ref) async {
  if (ref.watch(authProvider) is! SignedIn) return const [];
  return [for (final i in await ref.watch(apiClientProvider).get<List<dynamic>>('/me/invites')) MyInvite.fromJson(i as Map)];
});

// ---------- countdown ----------

/// Days / hours / minutes to [target], ticking each minute.
class Countdown extends StatefulWidget {
  const Countdown({super.key, required this.target, this.light = false});
  final DateTime target;
  final bool light;
  @override
  State<Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<Countdown> {
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final left = widget.target.difference(DateTime.now());
    final fg = widget.light ? const Color(0xFFFFF3DC) : Theme.of(context).colorScheme.onSurface;
    if (left.isNegative) return Text(l.eventsNowOn, style: t.titleMedium?.copyWith(color: fg, fontWeight: FontWeight.w700));
    Widget cell(int n, String label) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: widget.light ? Colors.white.withValues(alpha: 0.14) : Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: widget.light ? Vedic.goldLight.withValues(alpha: 0.5) : Theme.of(context).colorScheme.outlineVariant),
            ),
            child: Column(children: [
              Text('$n', style: t.headlineSmall?.copyWith(color: widget.light ? Vedic.goldLight : Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w800, fontFeatures: const [FontFeature.tabularFigures()])),
              Text(label, style: t.labelSmall?.copyWith(color: fg)),
            ]),
          ),
        );
    return Row(children: [cell(left.inDays, l.countdownDays), cell(left.inHours % 24, l.countdownHours), cell(left.inMinutes % 60, l.countdownMinutes)]);
  }
}

// ---------- home ----------

/// Home: each upcoming invitation as a countdown, or a "pay your contribution" card.
class InvitesHomeSection extends ConsumerWidget {
  const InvitesHomeSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final list = ref.watch(myInvitesProvider).value ?? const <MyInvite>[];
    if (list.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionHeader(l.homeInvites),
      for (final i in list.take(3)) Padding(padding: const EdgeInsets.only(bottom: 10), child: _InviteCard(i: i)),
    ]);
  }
}

class _InviteCard extends ConsumerWidget {
  const _InviteCard({required this.i});
  final MyInvite i;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    const ink = Color(0xFFFFF3DC);
    final pending = i.invite.contributionStatus == 'submitted';
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Material(
        child: InkWell(
          onTap: () => context.push('/events/${i.eventId}'),
          child: Ink(
            decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Vedic.kumkum, Color(0xFF5E120E)])),
            child: Stack(children: [
              const Positioned(right: -40, top: -40, width: 160, height: 160, child: Opacity(opacity: 0.18, child: CustomPaint(painter: MandalaPainter(Vedic.goldLight)))),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: Vedic.goldLight, borderRadius: BorderRadius.circular(99)),
                      child: Text(l.eventsInvited, style: t.labelSmall?.copyWith(color: Vedic.kumkum, fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 8),
                    Text(eventKindLabel(l, i.kind), style: t.labelMedium?.copyWith(color: Vedic.goldLight)),
                  ]),
                  const SizedBox(height: 8),
                  Text(i.title.pick(lang), style: t.titleLarge?.copyWith(color: ink, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(
                    [DateFormat.yMMMEd(lang).add_jm().format(i.startsAt.toLocal()), ?i.venue].join(' · '),
                    style: t.bodySmall?.copyWith(color: ink.withValues(alpha: 0.85)),
                  ),
                  const SizedBox(height: 12),
                  if (i.needsContribution) ...[
                    Text(l.eventsContributionDue(formatMoney(i.invite.contributionAmount ?? 0, i.currency, lang)), style: t.titleSmall?.copyWith(color: Vedic.goldLight, fontWeight: FontWeight.w700)),
                    if (i.invite.contributionStatus == 'rejected' && i.invite.reviewNote != null)
                      Text(l.eventsContributionRejected(i.invite.reviewNote!), style: t.bodySmall?.copyWith(color: ink)),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: Vedic.goldLight, foregroundColor: Vedic.kumkum, minimumSize: const Size.fromHeight(46)),
                      onPressed: () => context.push('/events/${i.eventId}/contribute'),
                      icon: const Icon(Icons.payments_outlined),
                      label: Text(l.eventsContributionPay),
                    ),
                  ] else ...[
                    Text(l.eventsStartsIn, style: t.labelMedium?.copyWith(color: ink.withValues(alpha: 0.8))),
                    const SizedBox(height: 6),
                    Countdown(target: i.startsAt, light: true),
                    if (pending) Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.eventsContributionSubmitted, style: t.bodySmall?.copyWith(color: Vedic.goldLight))),
                  ],
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

// ---------- event page sections ----------

/// The invitation card on an event page: answer, contribution status and pay button.
class InviteSection extends ConsumerStatefulWidget {
  const InviteSection({super.key, required this.event, required this.invite});
  final CommunityEvent event;
  final EventInvite invite;
  @override
  ConsumerState<InviteSection> createState() => _InviteSectionState();
}

class _InviteSectionState extends ConsumerState<InviteSection> {
  bool _busy = false;

  Future<void> _respond(String status) async {
    setState(() => _busy = true);
    await guarded(context, () async {
      await ref.read(apiClientProvider).put<dynamic>('/events/${widget.event.id}/invite', body: {'status': status});
      ref.invalidate(eventProvider(widget.event.id));
      ref.invalidate(myInvitesProvider);
    });
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final i = widget.invite;
    final e = widget.event;
    final amount = i.contributionAmount ?? 0;
    final (IconData icon, Color color, String text)? status = switch (i.contributionStatus) {
      _ when amount <= 0 => null,
      'submitted' => (Icons.hourglass_top, Vedic.haldi, l.eventsContributionSubmitted),
      'confirmed' => (Icons.verified, Vedic.tulsi, l.eventsContributionConfirmed),
      'waived' => (Icons.volunteer_activism, Vedic.tulsi, l.eventsContributionWaived),
      'rejected' => (Icons.error_outline, Vedic.sindoor, l.eventsContributionRejected(i.reviewNote ?? '—')),
      _ => (Icons.payments_outlined, cs.primary, l.eventsContributionDue(formatMoney(amount, e.currency, lang))),
    };
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: Vedic.gold.withValues(alpha: 0.7), width: 1.4)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const Icon(Icons.mark_email_read_outlined, color: Vedic.kesari),
            const SizedBox(width: 8),
            Expanded(child: Text(l.eventsInvited, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
          ]),
          if (!e.ended && !e.cancelled) ...[
            const SizedBox(height: 12),
            Text(l.eventsStartsIn, style: t.labelMedium),
            const SizedBox(height: 6),
            Countdown(target: e.startsAt),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'accepted', icon: const Icon(Icons.check), label: Text(l.eventsAccept)),
                ButtonSegment(value: 'declined', icon: const Icon(Icons.close), label: Text(l.eventsDecline)),
              ],
              emptySelectionAllowed: true,
              selected: {if (i.status != 'invited') i.status},
              onSelectionChanged: _busy ? null : (s) => s.isEmpty ? null : _respond(s.first),
            ),
          ],
          if (status != null) ...[
            const Divider(height: 28),
            Text(l.eventsContribution, style: t.labelLarge?.copyWith(color: cs.tertiary, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(status.$1, color: status.$2),
              const SizedBox(width: 8),
              Expanded(child: Text(status.$3, style: t.bodyLarge)),
            ]),
            if (e.contributionNote != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(e.contributionNote!.pick(lang), style: t.bodySmall)),
            if (i.owes && !e.cancelled) ...[
              const SizedBox(height: 12),
              FilledButton.icon(key: const Key('contribute'), onPressed: () => context.push('/events/${e.id}/contribute'), icon: const Icon(Icons.payments_outlined), label: Text(l.eventsContributionPay)),
            ],
          ],
        ]),
      ),
    );
  }
}

/// The programme's timeline as a vertical rail.
class TimelineSection extends StatelessWidget {
  const TimelineSection({super.key, required this.items, required this.lang});
  final List<TimelineItem> items;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SectionHeader(context.l10n.eventsTimeline),
        for (final (n, it) in items.indexed)
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(
                width: 64,
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(it.time, style: t.labelLarge?.copyWith(color: cs.primary, fontWeight: FontWeight.w700)),
                    if (it.date != null) Text(DateFormat.MMMd(lang).format(DateTime.parse(it.date!)), style: t.labelSmall),
                  ]),
                ),
              ),
              SizedBox(
                width: 20,
                child: Column(children: [
                  Container(width: 12, height: 12, margin: const EdgeInsets.only(top: 4), decoration: BoxDecoration(shape: BoxShape.circle, color: cs.primary, border: Border.all(color: Vedic.goldLight, width: 2))),
                  if (n < items.length - 1) Expanded(child: Container(width: 2, color: cs.outlineVariant)),
                ]),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(it.title.pick(lang), style: t.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                    if (it.description != null) Text(it.description!.pick(lang), style: t.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                  ]),
                ),
              ),
            ]),
          ),
      ]),
    );
  }
}

/// News posted on the event, newest first.
class UpdatesSection extends StatelessWidget {
  const UpdatesSection({super.key, required this.updates, required this.lang});
  final List<EventUpdate> updates;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SectionHeader(context.l10n.eventsUpdates),
        for (final u in updates)
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (u.imageUrl != null) AspectRatio(aspectRatio: 16 / 9, child: SavedImage(u.imageUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink())),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Icon(Icons.campaign_outlined, size: 16, color: cs.primary),
                    const SizedBox(width: 6),
                    Text(DateFormat.yMMMd(lang).add_jm().format(u.createdAt.toLocal()), style: t.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
                  ]),
                  const SizedBox(height: 6),
                  Text(u.body.pick(lang), style: t.bodyMedium?.copyWith(height: 1.45)),
                ]),
              ),
            ]),
          ),
      ]),
    );
  }
}

// ---------- contribution ----------

/// `/events/:id/contribute`: send the contribution by bKash/Nagad/Rocket/bank and report the
/// transaction ID; an admin confirms it.
class ContributeScreen extends ConsumerStatefulWidget {
  const ContributeScreen({super.key, required this.id});
  final String id;
  @override
  ConsumerState<ContributeScreen> createState() => _ContributeScreenState();
}

class _ContributeScreenState extends ConsumerState<ContributeScreen> {
  final _amount = TextEditingController(), _trx = TextEditingController(), _payer = TextEditingController();
  String? _method;
  DateTime _paidOn = DateTime.now();
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_amount, _trx, _payer]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit(CommunityEvent e, int expected) async {
    final l = context.l10n;
    final typed = double.tryParse(_amount.text.trim());
    final amount = typed == null ? expected : (typed * minorFactor(e.currency)).round();
    final method = _method ?? 'bkash';
    if (amount <= 0) return;
    if (needsTransactionId(method) && !trxPattern.hasMatch(_trx.text.trim())) return snack(context, l.payTrxInvalid);
    setState(() => _busy = true);
    final ok = await guarded(context, () => ref.read(apiClientProvider).post<dynamic>('/events/${e.id}/contribution', body: {
          'amount': amount,
          'method': method,
          if (_trx.text.trim().isNotEmpty) 'transactionId': _trx.text.trim(),
          if (_payer.text.trim().isNotEmpty) 'payerAccount': _payer.text.trim(),
          'paidOn': DateFormat('yyyy-MM-dd').format(_paidOn),
        }));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      ref.invalidate(eventProvider(e.id));
      ref.invalidate(myInvitesProvider);
      snack(context, l.paySent);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    final res = ref.watch(eventProvider(widget.id));
    final accounts = ref.watch(membershipOptionsProvider).value?.accounts ?? const <PaymentAccount>[];
    _method ??= accounts.firstOrNull?.method;
    return Scaffold(
      appBar: AppBar(title: Text(l.eventsContributionPay)),
      body: switch (res) {
        AsyncData(value: final e) when e.myInvite == null || !e.myInvite!.owes => emptyView(l.payNothing),
        AsyncData(value: final e) => ListView(padding: const EdgeInsets.all(16), children: [
            ContentWidth(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    leading: const Icon(Icons.event, color: Vedic.kesari),
                    title: Text(e.title.pick(lang), style: t.titleMedium),
                    subtitle: Text(l.eventsContributionDue(formatMoney(e.myInvite!.contributionAmount!, e.currency, lang))),
                  ),
                ),
                const SizedBox(height: 16),
                PaymentAccountsSection(accounts: accounts, steps: l.paySteps, none: l.payWhereNone, onPick: (m) => setState(() => _method = m)),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _method ?? 'bkash',
                  decoration: InputDecoration(labelText: l.payMethod),
                  items: [for (final m in paymentMethods) DropdownMenuItem(value: m, child: Text(methodNames[m]!))],
                  onChanged: (v) => setState(() => _method = v ?? _method),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _amount,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
                  decoration: InputDecoration(
                    labelText: l.payAmount,
                    suffixText: e.currency,
                    hintText: (e.myInvite!.contributionAmount! / minorFactor(e.currency)).toStringAsFixed(0),
                    helperText: l.payExpected(formatMoney(e.myInvite!.contributionAmount!, e.currency, lang)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('contribution-trx'),
                  controller: _trx,
                  textCapitalization: TextCapitalization.characters,
                  autocorrect: false,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9\-_/]')), LengthLimitingTextInputFormatter(60)],
                  decoration: InputDecoration(labelText: needsTransactionId(_method ?? 'bkash') ? '${l.payTrx} *' : l.payTrx, helperText: l.payTrxHelp),
                ),
                const SizedBox(height: 12),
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
                const SizedBox(height: 8),
                FilledButton(key: const Key('contribution-submit'), onPressed: _busy ? null : () => _submit(e, e.myInvite!.contributionAmount!), child: Text(l.paySubmit)),
              ]),
            ),
          ]),
        AsyncError(:final error) => retryView(context, error, () => ref.invalidate(eventProvider(widget.id))),
        _ => spinner,
      },
    );
  }
}
