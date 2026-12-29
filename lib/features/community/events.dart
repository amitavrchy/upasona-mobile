import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/widgets/saved_image.dart';
import '../../app/app.dart';
import '../../core/config/providers.dart';
import '../../core/settings/settings.dart';
import '../../data/models/localized.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import 'common.dart';
import 'onusthan.dart';

const eventKinds = ['sadhay', 'onusthan', 'satsang', 'kirtan', 'festival', 'class', 'seva', 'retreat', 'other'];

String eventKindLabel(AppLocalizations l, String k) => switch (k) {
      'sadhay' => l.eventsKindSadhay,
      'onusthan' => l.eventsKindOnusthan,
      'satsang' => l.eventsKindSatsang,
      'kirtan' => l.eventsKindKirtan,
      'festival' => l.eventsKindFestival,
      'class' => l.eventsKindClass,
      'seva' => l.eventsKindSeva,
      'retreat' => l.eventsKindRetreat,
      _ => l.eventsKindOther,
    };

class CommunityEvent {
  const CommunityEvent({
    required this.id,
    required this.title,
    this.description,
    this.kind = 'other',
    this.organizer,
    required this.startsAt,
    required this.endsAt,
    this.venue,
    this.address,
    this.onlineUrl,
    this.coverUrl,
    this.cancelled = false,
    this.cancelReason,
    this.going = 0,
    this.interested = 0,
    this.seatsLeft,
    this.myStatus,
    this.myGuests = 0,
    this.myReminder,
    this.weekly = false,
    this.monthly = false,
    this.currency = 'BDT',
    this.contributionAmount,
    this.contributionNote,
    this.timeline = const [],
    this.updates = const [],
    this.myInvite,
  });
  final String id, kind;
  final LocalizedText title;
  final LocalizedText? description;
  final String? organizer, venue, address, onlineUrl, coverUrl, cancelReason, myStatus;
  final DateTime startsAt, endsAt;
  final bool cancelled;
  final int going, interested, myGuests;
  final int? seatsLeft, myReminder;

  /// Repeats every week or month (a regular sadhay); [startsAt] is then the next meeting.
  final bool weekly, monthly;
  final String currency;
  final int? contributionAmount;
  final LocalizedText? contributionNote;
  final List<TimelineItem> timeline;
  final List<EventUpdate> updates;
  final EventInvite? myInvite;
  bool get ended => endsAt.isBefore(DateTime.now());

  factory CommunityEvent.fromJson(Map j, {Map? rsvp}) {
    final my = rsvp ?? j['myRsvp'] as Map?;
    return CommunityEvent(
      id: j['id'] as String,
      title: LocalizedText.fromJson(j['title']),
      description: LocalizedText.maybe(j['description']),
      kind: j['kind'] as String? ?? 'other',
      organizer: j['organizer'] as String?,
      startsAt: DateTime.parse(j['startsAt'] as String),
      endsAt: DateTime.parse(j['endsAt'] as String),
      venue: j['venue'] as String?,
      address: j['address'] as String?,
      onlineUrl: j['onlineUrl'] as String?,
      coverUrl: j['coverUrl'] as String?,
      cancelled: j['cancelledAt'] != null,
      cancelReason: j['cancelReason'] as String?,
      going: (j['going'] as num?)?.toInt() ?? 0,
      interested: (j['interested'] as num?)?.toInt() ?? 0,
      seatsLeft: (j['seatsLeft'] as num?)?.toInt(),
      myStatus: my?['status'] as String?,
      myGuests: (my?['guests'] as num?)?.toInt() ?? 0,
      myReminder: (my?['reminderMinutes'] as num?)?.toInt(),
      weekly: j['recurrence'] == 'weekly',
      monthly: j['recurrence'] == 'monthly',
      currency: j['currency'] as String? ?? 'BDT',
      contributionAmount: (j['contributionAmount'] as num?)?.toInt(),
      contributionNote: LocalizedText.maybe(j['contributionNote']),
      timeline: [for (final t in j['timeline'] as List? ?? const []) TimelineItem.fromJson(t as Map)],
      updates: [for (final u in j['updates'] as List? ?? const []) EventUpdate.fromJson(u as Map)],
      myInvite: j['myInvite'] is Map ? EventInvite.fromJson(j['myInvite'] as Map) : null,
    );
  }
}

/// Groups by local calendar day, keeping order.
List<(DateTime, List<CommunityEvent>)> byDay(List<CommunityEvent> list) {
  final out = <(DateTime, List<CommunityEvent>)>[];
  for (final e in list) {
    final s = e.startsAt.toLocal();
    final d = DateTime(s.year, s.month, s.day);
    if (out.isNotEmpty && out.last.$1 == d) {
      out.last.$2.add(e);
    } else {
      out.add((d, [e]));
    }
  }
  return out;
}

final eventsProvider = FutureProvider.family<List<CommunityEvent>, String>((ref, kind) async {
  ref.watch(authProvider.select((a) => a is SignedIn));
  return [
    for (final e in await ref.watch(apiClientProvider).get<List<dynamic>>('/events', query: {if (kind.isNotEmpty) 'kind': kind, 'limit': 50})) CommunityEvent.fromJson(e as Map),
  ];
});

final eventProvider = FutureProvider.family<CommunityEvent, String>((ref, id) async {
  ref.watch(authProvider.select((a) => a is SignedIn));
  return CommunityEvent.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/events/$id'));
});

final myEventsProvider = FutureProvider<List<CommunityEvent>>((ref) async {
  if (ref.watch(authProvider) is! SignedIn) return const [];
  return [
    for (final m in await ref.watch(apiClientProvider).get<List<dynamic>>('/me/events')) CommunityEvent.fromJson((m as Map)['event'] as Map, rsvp: m['rsvp'] as Map?),
  ];
});

Widget _eventTile(BuildContext context, CommunityEvent e, String lang) {
  final l = context.l10n;
  return ListTile(
    leading: Icon(e.onlineUrl != null ? Icons.videocam_outlined : Icons.event),
    title: Text(e.title.pick(lang)),
    subtitle: Text([
      DateFormat.jm(lang).format(e.startsAt.toLocal()),
      eventKindLabel(l, e.kind),
      if (e.weekly) l.eventsWeekly,
      if (e.monthly) l.eventsMonthly,
      e.venue ?? (e.onlineUrl != null ? l.eventsOnlineEvent : ''),
      if (e.cancelled) l.eventsCancelled,
      if (e.seatsLeft == 0) l.eventsFullShort,
    ].where((s) => s.isNotEmpty).join(' · ')),
    trailing: e.myInvite != null ? const Icon(Icons.mark_email_read_outlined) : (e.myStatus == 'going' ? const Icon(Icons.check_circle_outline) : null),
    onTap: () => context.push('/events/${e.id}'),
  );
}

class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});
  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  String _kind = '';
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final res = ref.watch(eventsProvider(_kind));
    final signedIn = ref.watch(authProvider) is SignedIn;
    return Scaffold(
      appBar: AppBar(title: Text(l.eventsTitle), actions: [
        if (signedIn) IconButton(tooltip: l.eventsMine, icon: const Icon(Icons.event_available), onPressed: () => context.push('/events/mine')),
      ]),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(eventsProvider(_kind).future),
        child: ListView(children: [
          SizedBox(
            height: 52,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), children: [
              Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: ChoiceChip(label: Text(l.festivalsAll), selected: _kind.isEmpty, onSelected: (_) => setState(() => _kind = ''))),
              for (final k in eventKinds)
                Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: ChoiceChip(label: Text(eventKindLabel(l, k)), selected: _kind == k, onSelected: (_) => setState(() => _kind = k))),
            ]),
          ),
          switch (res) {
            AsyncData(:final value) when value.isEmpty => emptyView(l.eventsEmpty),
            AsyncData(:final value) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (final (day, items) in byDay(value)) ...[
                  Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 0), child: Text(DateFormat.yMMMMEEEEd(lang).format(day), style: Theme.of(context).textTheme.titleSmall)),
                  for (final e in items) _eventTile(context, e, lang),
                ],
              ]),
            AsyncError(:final error) => retryView(context, error, () => ref.invalidate(eventsProvider(_kind))),
            _ => spinner,
          },
        ]),
      ),
    );
  }
}

class EventScreen extends ConsumerStatefulWidget {
  const EventScreen({super.key, required this.id});
  final String id;
  @override
  ConsumerState<EventScreen> createState() => _EventScreenState();
}

class _EventScreenState extends ConsumerState<EventScreen> {
  int? _guests, _reminder;
  bool _busy = false;

  Future<void> _rsvp(CommunityEvent e, String? status) async {
    setState(() => _busy = true);
    final api = ref.read(apiClientProvider);
    await guarded(context, () async {
      if (status == null) {
        await api.delete<dynamic>('/events/${e.id}/rsvp');
      } else {
        await api.put<dynamic>('/events/${e.id}/rsvp', body: {'status': status, 'guests': _guests ?? e.myGuests, 'reminderMinutes': _reminder ?? e.myReminder ?? 120});
      }
      ref.invalidate(eventProvider(widget.id));
      ref.invalidate(myEventsProvider);
    });
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final res = ref.watch(eventProvider(widget.id));
    final signedIn = ref.watch(authProvider) is SignedIn;
    final t = Theme.of(context).textTheme;
    final base = ref.watch(appConfigProvider).apiBaseUrl;
    return Scaffold(
      appBar: AppBar(title: Text(res.value?.title.pick(lang) ?? l.eventsTitle)),
      body: switch (res) {
        AsyncData(value: final e) => ListView(children: [
            if (e.coverUrl != null) AspectRatio(aspectRatio: 2, child: SavedImage(e.coverUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink())),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(e.title.pick(lang), style: t.headlineSmall),
                const SizedBox(height: 6),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  Chip(visualDensity: VisualDensity.compact, avatar: const Icon(Icons.event, size: 16), label: Text(eventKindLabel(l, e.kind))),
                  if (e.weekly || e.monthly) Chip(visualDensity: VisualDensity.compact, avatar: const Icon(Icons.repeat, size: 16), label: Text(e.weekly ? l.eventsWeekly : l.eventsMonthly)),
                ]),
                if (e.cancelled) Text('${l.eventsCancelled}${e.cancelReason != null ? ': ${e.cancelReason}' : ''}', style: TextStyle(color: Theme.of(context).colorScheme.error)),
                if (e.description != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(e.description!.pick(lang), style: t.bodyLarge)),
              ]),
            ),
            if (e.myInvite != null) InviteSection(event: e, invite: e.myInvite!),
            ListTile(
              leading: const Icon(Icons.schedule),
              title: Text(l.eventsWhen),
              subtitle: Text('${DateFormat.yMMMMEEEEd(lang).add_jm().format(e.startsAt.toLocal())} – ${DateFormat.jm(lang).format(e.endsAt.toLocal())}'),
            ),
            if (e.venue != null || e.address != null) ListTile(leading: const Icon(Icons.place_outlined), title: Text(l.eventsWhere), subtitle: Text([e.venue, e.address].whereType<String>().join(', '))),
            if (e.organizer != null) ListTile(leading: const Icon(Icons.groups_outlined), title: Text(l.eventsOrganizer), subtitle: Text(e.organizer!)),
            ListTile(
              leading: const Icon(Icons.people_outline),
              title: Text([l.eventsGoingCount(e.going), l.eventsInterestedCount(e.interested), if (e.seatsLeft != null) l.eventsSeatsLeft(e.seatsLeft!)].join(' · ')),
            ),
            OverflowBar(alignment: MainAxisAlignment.start, spacing: 8, children: [
              TextButton.icon(
                icon: const Icon(Icons.calendar_month),
                label: Text(l.eventsCalendar),
                onPressed: () => ref.read(urlOpenerProvider)(Uri.parse('$base/events/${e.id}/ics'), mode: LaunchMode.externalApplication),
              ),
              if (e.onlineUrl != null && !e.cancelled)
                TextButton.icon(icon: const Icon(Icons.videocam), label: Text(l.eventsOnline), onPressed: () => ref.read(urlOpenerProvider)(Uri.parse(e.onlineUrl!), mode: LaunchMode.externalApplication)),
            ]),
            if (e.timeline.isNotEmpty) TimelineSection(items: e.timeline, lang: lang),
            if (e.updates.isNotEmpty) UpdatesSection(updates: e.updates, lang: lang),
            const Divider(),
            if (e.myInvite == null) Padding(
              padding: const EdgeInsets.all(16),
              child: e.ended
                  ? Text(l.eventsEnded)
                  : e.cancelled
                      ? const SizedBox.shrink()
                      : !signedIn
                          ? TextButton(onPressed: () => context.push('/sign-in?next=/events/${e.id}'), child: Text(l.eventsSignInToRsvp))
                          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                              Text(l.eventsRsvp, style: t.titleMedium),
                              if (e.myStatus == 'waitlist') Text(l.eventsOnWaitlist),
                              if (e.seatsLeft == 0 && e.myStatus != 'going') Text(l.eventsFull, style: t.bodySmall),
                              const SizedBox(height: 8),
                              Wrap(spacing: 6, children: [
                                for (final (s, label) in [('going', l.eventsGoing), ('interested', l.eventsInterested), ('not_going', l.eventsNotGoing)])
                                  ChoiceChip(
                                    label: Text(label),
                                    selected: e.myStatus == s || (s == 'going' && e.myStatus == 'waitlist'),
                                    onSelected: _busy ? null : (on) => _rsvp(e, on ? s : null),
                                  ),
                              ]),
                              if (e.myStatus == 'going' || e.myStatus == 'waitlist') ...[
                                DropdownButtonFormField<int>(
                                  initialValue: _guests ?? e.myGuests,
                                  decoration: InputDecoration(labelText: l.eventsGuests),
                                  items: [for (var g = 0; g <= 10; g++) DropdownMenuItem(value: g, child: Text('$g'))],
                                  onChanged: (v) {
                                    _guests = v;
                                    _rsvp(e, e.myStatus == 'waitlist' ? 'going' : e.myStatus);
                                  },
                                ),
                                DropdownButtonFormField<int>(
                                  initialValue: _reminder ?? e.myReminder ?? 120,
                                  decoration: InputDecoration(labelText: l.eventsReminder),
                                  items: [
                                    DropdownMenuItem(value: 30, child: Text(l.eventsReminderMinutes(30))),
                                    DropdownMenuItem(value: 120, child: Text(l.eventsReminderHours(2))),
                                    DropdownMenuItem(value: 1440, child: Text(l.eventsReminderDay)),
                                  ],
                                  onChanged: (v) {
                                    _reminder = v;
                                    _rsvp(e, e.myStatus == 'waitlist' ? 'going' : e.myStatus);
                                  },
                                ),
                              ],
                            ]),
            ),
          ]),
        AsyncError(:final error) => retryView(context, error, () => ref.invalidate(eventProvider(widget.id))),
        _ => spinner,
      },
    );
  }
}

class MyEventsScreen extends ConsumerWidget {
  const MyEventsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final res = ref.watch(myEventsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.eventsMine)),
      body: switch (res) {
        AsyncData(:final value) when value.isEmpty => emptyView(l.eventsNoMine),
        AsyncData(:final value) => ListView(children: [for (final e in value) _eventTile(context, e, lang)]),
        AsyncError(:final error) => retryView(context, error, () => ref.invalidate(myEventsProvider)),
        _ => spinner,
      },
    );
  }
}
