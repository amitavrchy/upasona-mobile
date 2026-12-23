import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../core/settings/settings.dart';
import '../../core/site/site_settings.dart';
import '../../core/tenant/tenant.dart';
import '../../core/widgets/vedic.dart';
import '../auth/auth_controller.dart';
import '../community/donations.dart' show formatMoney;
import '../community/events.dart';
import '../community/membership.dart';

/// Events still to come, soonest first; empty while loading, offline or when the feature is off.
final upcomingEventsProvider = Provider<List<CommunityEvent>>((ref) {
  if (!ref.watch(featureOnProvider)('events')) return const [];
  final list = ref.watch(eventsProvider('')).value ?? const <CommunityEvent>[];
  return [for (final e in list) if (!e.cancelled && !e.ended) e]..sort((a, b) => a.startsAt.compareTo(b.startsAt));
});

/// An event as a news row: the date on the left, then its kind, title, time and place.
class EventFeedRow extends ConsumerWidget {
  const EventFeedRow({super.key, required this.event});
  final CommunityEvent event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final start = event.startsAt.toLocal();
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => context.push('/events/${event.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(crossAxisAlignment: .start, children: [
          Container(
            constraints: const BoxConstraints(minWidth: 72, minHeight: 72),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(12)),
            child: Column(mainAxisSize: .min, mainAxisAlignment: .center, children: [
              Text(DateFormat.d(lang).format(start), style: t.headlineSmall?.copyWith(color: cs.onPrimaryContainer)),
              Text(DateFormat.MMM(lang).format(start), style: t.labelMedium?.copyWith(color: cs.onPrimaryContainer)),
            ]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: .start, children: [
              KindTag(eventKindLabel(l, event.kind)),
              const SizedBox(height: 4),
              Text(event.title.pick(lang), maxLines: 2, overflow: TextOverflow.ellipsis, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(
                [DateFormat.E(lang).add_jm().format(start), ?event.venue].join(' · '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: t.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// A small filled category label.
class KindTag extends StatelessWidget {
  const KindTag(this.text, {super.key, this.onDark = false});
  final String text;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: onDark ? Colors.white : cs.primary, borderRadius: BorderRadius.circular(4)),
      child: Text(text, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: onDark ? const Color(0xFF5E120E) : cs.onPrimary, fontWeight: FontWeight.w700)),
    );
  }
}

/// The next events under a heading, with a link to all of them; nothing when there are none.
class UpcomingEventsSection extends ConsumerWidget {
  const UpcomingEventsSection({super.key, this.limit = 3});
  final int limit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final list = ref.watch(upcomingEventsProvider);
    if (list.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: .stretch, children: [
      SectionHeader(l.sangathanUpcoming, action: IconButton(tooltip: l.eventsTitle, icon: const Icon(Icons.chevron_right), onPressed: () => context.push('/events'))),
      for (final e in list.take(limit)) EventFeedRow(event: e),
    ]);
  }
}

/// The caller's membership in short: number, type and what they owe; an invitation to join otherwise.
class MembershipSummaryCard extends ConsumerWidget {
  const MembershipSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    final signedIn = ref.watch(authProvider) is SignedIn;
    final mine = ref.watch(myMembershipProvider);
    // Don't invite a member to join while their membership is still loading.
    if (signedIn && mine.isLoading && !mine.hasValue) return const LinearProgressIndicator();
    final m = signedIn ? mine.value?.membership : null;
    final s = mine.value?.summary;
    final List<Widget> body;
    if (m == null || m.status == 'rejected' || (m.status == 'cancelled' && m.memberNo == null)) {
      final failed = signedIn && mine.hasError;
      body = [
        Text(failed ? l.memberSubtitle : l.sangathanJoinHint, style: t.bodyLarge),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => context.push(signedIn ? '/membership' : '/sign-in?next=/membership'),
          child: Text(failed ? l.sangathanOpenMembership : l.sangathanJoin),
        ),
      ];
    } else {
      final owes = m.canPay && (s?.owedMonths ?? 0) > 0;
      body = [
        Text(m.fullName, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text([if (m.memberNo != null) l.memberNo(m.memberNo!), ?m.tier?.pick(lang), ?m.role?.pick(lang), memberStatusName(l, m.status)].join(' · '), style: t.bodyMedium),
        if (s != null && m.canPay) ...[
          const SizedBox(height: 8),
          Text(owes ? '${l.memberOwed}: ${formatMoney(s.owedAmount, m.currency, lang)} (${l.memberOwedMonths(s.owedMonths)})' : l.memberAllPaid, style: t.titleSmall),
        ],
        const SizedBox(height: 12),
        if (owes)
          FilledButton(onPressed: () => context.push('/membership/pay'), child: Text(l.memberPay))
        else
          OutlinedButton(onPressed: () => context.push('/membership'), child: Text(l.sangathanOpenMembership)),
      ];
    }
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: .start, children: body)),
    );
  }
}

/// The wide banner that leads to what the organisation stands for; nothing when it says nothing.
class PrinciplesBanner extends ConsumerWidget {
  const PrinciplesBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tenant = ref.watch(tenantProvider);
    final says = ref.watch(tenantCodeProvider) != null ? tenant?.about != null : ref.watch(siteProvider).sangathan?.mission != null;
    if (!says) return const SizedBox.shrink();
    final l = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.go('/sangathan'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(children: [
              Text(l.homePrinciples, textAlign: TextAlign.center, style: t.titleMedium?.copyWith(color: cs.onPrimaryContainer, fontWeight: FontWeight.w700)),
              Text(l.homePrinciplesHint, textAlign: TextAlign.center, style: t.bodySmall?.copyWith(color: cs.onPrimaryContainer)),
            ]),
          ),
        ),
      ),
    );
  }
}
