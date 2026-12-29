import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../../core/widgets/saved_image.dart';
import '../../app/app.dart';
import '../../core/location/location.dart';
import '../../core/settings/settings.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import 'common.dart';
import 'pandits_data.dart';
import 'temples_data.dart' show distanceLabel;

String bookingStatus(AppLocalizations l, String s) => switch (s) {
      'accepted' => l.panditsStatusAccepted,
      'declined' => l.panditsStatusDeclined,
      'cancelled' => l.panditsStatusCancelled,
      'completed' => l.panditsStatusCompleted,
      _ => l.panditsStatusRequested,
    };

class PanditsScreen extends ConsumerStatefulWidget {
  const PanditsScreen({super.key});
  @override
  ConsumerState<PanditsScreen> createState() => _PanditsScreenState();
}

class _PanditsScreenState extends ConsumerState<PanditsScreen> {
  final _q = TextEditingController();
  PanditQuery _query = (q: '', lat: null, lng: null);

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final res = ref.watch(panditsProvider(_query));
    final signedIn = ref.watch(authProvider) is SignedIn;
    return Scaffold(
      appBar: AppBar(title: Text(l.panditsTitle), actions: [
        if (signedIn) IconButton(tooltip: l.panditsMyBookings, icon: const Icon(Icons.event_note), onPressed: () => context.push('/pandits/bookings')),
      ]),
      body: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.extentAfter < 300) ref.read(panditsProvider(_query).notifier).loadMore();
          return false;
        },
        child: ListView(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: TextField(
              controller: _q,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(hintText: l.panditsSearch, prefixIcon: const Icon(Icons.search), border: const OutlineInputBorder()),
              onSubmitted: (v) => setState(() => _query = (q: v, lat: _query.lat, lng: _query.lng)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FilterChip(
                avatar: const Icon(Icons.my_location, size: 18),
                label: Text(l.templesNearMe),
                selected: _query.lat != null,
                onSelected: (on) async {
                  if (!on) return setState(() => _query = (q: _query.q, lat: null, lng: null));
                  final p = await ref.read(deviceLocationProvider).current();
                  if (!context.mounted) return;
                  p == null ? snack(context, l.templesLocationDenied) : setState(() => _query = (q: _query.q, lat: p.lat, lng: p.lng));
                },
              ),
            ),
          ),
          switch (res) {
            AsyncValue(:final value?) when value.items.isEmpty => emptyView(l.panditsEmpty),
            AsyncValue(:final value?) => Column(children: [
                for (final p in value.items)
                  ListTile(
                    leading: CircleAvatar(
                      backgroundImage: p.photoUrl == null ? null : SavedImageProvider.of(ref, p.photoUrl!),
                      child: p.photoUrl == null ? const Icon(Icons.person) : null,
                    ),
                    title: Row(children: [
                      Flexible(child: Text(p.name.pick(lang))),
                      if (p.verified) Padding(padding: const EdgeInsets.only(left: 4), child: Icon(Icons.verified, size: 16, color: Theme.of(context).colorScheme.primary)),
                    ]),
                    subtitle: Text([
                      ?ratingLabel(p.ratingAvg, p.ratingCount),
                      ?p.city,
                      if (p.distanceM != null) distanceLabel(p.distanceM!.toDouble()),
                      p.services.take(3).map((s) => s.name.pick(lang)).join(', '),
                    ].where((s) => s.isNotEmpty).join(' · '), maxLines: 2, overflow: TextOverflow.ellipsis),
                    onTap: () => context.push('/pandits/${p.id}'),
                  ),
                if (value.more) spinner,
              ]),
            AsyncError(:final error) => retryView(context, error, () => ref.invalidate(panditsProvider(_query))),
            _ => spinner,
          },
        ]),
      ),
    );
  }
}

class PanditScreen extends ConsumerWidget {
  const PanditScreen({super.key, required this.id});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final res = ref.watch(panditProvider(id));
    final signedIn = ref.watch(authProvider) is SignedIn;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(res.value?.name.pick(lang) ?? l.panditsTitle)),
      body: switch (res) {
        AsyncData(value: final p) => ListView(padding: const EdgeInsets.all(16), children: [
            Row(children: [
              CircleAvatar(radius: 36, backgroundImage: p.photoUrl == null ? null : SavedImageProvider.of(ref, p.photoUrl!), child: p.photoUrl == null ? const Icon(Icons.person, size: 36) : null),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.name.pick(lang), style: t.titleLarge),
                  Text([?ratingLabel(p.ratingAvg, p.ratingCount), ?p.city, p.languages.join(', ')].where((s) => s.isNotEmpty).join(' · '), style: t.bodySmall),
                ]),
              ),
            ]),
            if (p.bio != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(p.bio!.pick(lang), style: t.bodyLarge)),
            if (p.serviceArea != null && p.serviceArea!.trim().isNotEmpty)
              ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.place_outlined), title: Text(l.panditServiceArea), subtitle: Text(p.serviceArea!)),
            if (p.requirements != null)
              Card(
                margin: const EdgeInsets.only(top: 8),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [const Icon(Icons.checklist, size: 20), const SizedBox(width: 8), Text(l.panditRequirements, style: t.titleSmall)]),
                    const SizedBox(height: 6),
                    Text(p.requirements!.pick(lang), style: t.bodyMedium?.copyWith(height: 1.45)),
                  ]),
                ),
              ),
            if (p.unavailableDates.any((d) => d.compareTo(DateFormat('yyyy-MM-dd').format(DateTime.now())) >= 0)) ...[
              const SizedBox(height: 12),
              Text(l.panditAwayDates, style: t.titleSmall),
              const SizedBox(height: 6),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final d in p.unavailableDates.where((d) => d.compareTo(DateFormat('yyyy-MM-dd').format(DateTime.now())) >= 0).take(20))
                  Chip(visualDensity: VisualDensity.compact, avatar: const Icon(Icons.event_busy, size: 16), label: Text(DateFormat.MMMEd(lang).format(DateTime.parse(d)))),
              ]),
            ],
            const SizedBox(height: 16),
            Text(l.panditsServices, style: t.titleMedium),
            for (final s in p.services)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.name.pick(lang)),
                subtitle: Text([l.panditsMinutes(s.minutes), if (s.online) l.panditsOnline].join(' · ')),
                trailing: s.fee == null ? null : Text(NumberFormat.simpleCurrency(name: s.currency ?? 'BDT').format(s.fee)),
              ),
            if (p.weeklyHours.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(l.panditsHours, style: t.titleMedium),
              for (final h in p.weeklyHours)
                Text('${DateFormat.EEEE(lang).format(DateTime(2026, 1, 4 + h.day))}: ${h.start}–${h.end}', style: t.bodyMedium),
            ],
            const SizedBox(height: 16),
            if (!p.accepting)
              Text(l.panditsNotAccepting)
            else if (!signedIn)
              TextButton(onPressed: () => context.push('/sign-in?next=/pandits/$id'), child: Text(l.panditsSignInToBook))
            else
              FilledButton.icon(icon: const Icon(Icons.event_available), label: Text(l.panditsBook), onPressed: () => context.push('/pandits/$id/book')),
            const SizedBox(height: 16),
            Text(l.panditsReviews, style: t.titleMedium),
            if (p.reviews.isEmpty) Text(l.panditsNoReviews, style: t.bodySmall),
            for (final r in p.reviews) ListTile(contentPadding: EdgeInsets.zero, title: Text('${'★' * r.rating} ${r.name ?? ''}'), subtitle: r.comment == null ? null : Text(r.comment!)),
          ]),
        AsyncError(:final error) => retryView(context, error, () => ref.invalidate(panditProvider(id))),
        _ => spinner,
      },
    );
  }
}

/// Request a booking: service, date, a free start time, mode, address/notes/phone.
class BookPanditScreen extends ConsumerStatefulWidget {
  const BookPanditScreen({super.key, required this.id});
  final String id;
  @override
  ConsumerState<BookPanditScreen> createState() => _BookPanditScreenState();
}

class _BookPanditScreenState extends ConsumerState<BookPanditScreen> {
  String? _service, _time;
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  String _mode = 'in_person';
  final _address = TextEditingController(), _notes = TextEditingController(), _phone = TextEditingController();
  final _key = const Uuid().v4();
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_address, _notes, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final l = context.l10n;
    setState(() => _busy = true);
    final ok = await guarded(context, () async {
      await ref.read(apiClientProvider).post<dynamic>('/pandits/${widget.id}/bookings', idempotencyKey: _key, body: {
        'serviceKey': _service,
        'date': DateFormat('yyyy-MM-dd').format(_date),
        'startTime': _time,
        'mode': _mode,
        if (_address.text.trim().isNotEmpty) 'address': _address.text.trim(),
        if (_notes.text.trim().isNotEmpty) 'notes': _notes.text.trim(),
        if (_phone.text.trim().isNotEmpty) 'contactPhone': _phone.text.trim(),
      });
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      ref.invalidate(myBookingsProvider);
      snack(context, l.panditsRequested);
      context.pushReplacement('/pandits/bookings');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final p = ref.watch(panditProvider(widget.id)).value;
    final avail = ref.watch(availabilityProvider(widget.id));
    if (p == null || !avail.hasValue) {
      return Scaffold(appBar: AppBar(title: Text(l.panditsBook)), body: avail.hasError ? retryView(context, avail.error!, () => ref.invalidate(availabilityProvider(widget.id))) : spinner);
    }
    final service = p.services.where((s) => s.key == _service).firstOrNull ?? p.services.firstOrNull;
    _service ??= service?.key;
    final slots = service == null ? const <String>[] : freeSlots(avail.value!, DateFormat('yyyy-MM-dd').format(_date), service.minutes, away: p.unavailableDates);
    if (_time != null && !slots.contains(_time)) _time = null;
    return Scaffold(
      appBar: AppBar(title: Text(l.panditsBook)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: _service,
          decoration: InputDecoration(labelText: l.panditsService),
          items: [for (final s in p.services) DropdownMenuItem(value: s.key, child: Text('${s.name.pick(lang)} · ${l.panditsMinutes(s.minutes)}', overflow: TextOverflow.ellipsis))],
          onChanged: (v) => setState(() => _service = v),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.calendar_today),
          title: Text(l.panditsDate),
          subtitle: Text(DateFormat.yMMMMEEEEd(lang).format(_date)),
          onTap: () async {
            final d = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 30)));
            if (d != null) setState(() => _date = d);
          },
        ),
        Text(l.panditsTime, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 4),
        if (slots.isEmpty)
          Text(p.unavailableDates.contains(DateFormat('yyyy-MM-dd').format(_date)) ? l.panditAwayOnDate : l.panditsNoSlots)
        else
          Wrap(spacing: 6, runSpacing: 6, children: [for (final s in slots) ChoiceChip(label: Text(s), selected: _time == s, onSelected: (_) => setState(() => _time = s))]),
        const SizedBox(height: 12),
        Text(l.panditsMode, style: Theme.of(context).textTheme.titleSmall),
        SegmentedButton<String>(
          showSelectedIcon: false,
          segments: [ButtonSegment(value: 'in_person', label: Text(l.panditsInPerson)), ButtonSegment(value: 'online', label: Text(l.panditsOnline))],
          selected: {_mode},
          onSelectionChanged: (v) => setState(() => _mode = v.first),
        ),
        if (_mode == 'in_person') TextField(controller: _address, maxLength: 500, decoration: InputDecoration(labelText: l.panditsAddress)),
        TextField(controller: _phone, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: l.panditsPhone)),
        TextField(controller: _notes, maxLines: 3, maxLength: 1000, decoration: InputDecoration(labelText: l.panditsNotes)),
        const SizedBox(height: 12),
        FilledButton(onPressed: _busy || _time == null || _service == null ? null : _submit, child: Text(l.panditsBook)),
      ]),
    );
  }
}

class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  Future<void> _review(BuildContext context, WidgetRef ref, Booking b) async {
    final l = context.l10n;
    var rating = 5;
    final comment = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(l.panditsReview),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 1; i <= 5; i++)
                IconButton(tooltip: '$i', icon: Icon(i <= rating ? Icons.star : Icons.star_border, color: Colors.amber), onPressed: () => set(() => rating = i)),
            ]),
            TextField(controller: comment, maxLines: 3, maxLength: 1000, decoration: InputDecoration(labelText: l.panditsComment)),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.submit)),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    if (await guarded(context, () => ref.read(apiClientProvider).post<dynamic>('/me/pandit-bookings/${b.id}/review', body: {'rating': rating, if (comment.text.trim().isNotEmpty) 'comment': comment.text.trim()}))) {
      if (context.mounted) snack(context, l.panditsReviewed);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    if (ref.watch(authProvider) is! SignedIn) return Scaffold(appBar: AppBar(title: Text(l.panditsMyBookings)), body: signInPrompt(context, l.panditsSignInToBook, '/pandits/bookings'));
    final lang = ref.watch(settingsProvider).languageCode;
    final res = ref.watch(myBookingsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.panditsMyBookings)),
      body: switch (res) {
        AsyncData(:final value) when value.isEmpty => emptyView(l.panditsNoBookings),
        AsyncData(:final value) => ListView(children: [
            for (final b in value)
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(b.serviceName.pick(lang), style: Theme.of(context).textTheme.titleMedium)),
                      Chip(label: Text(bookingStatus(l, b.status))),
                    ]),
                    if (b.panditName != null) Text(b.panditName!.pick(lang)),
                    Text('${DateFormat.yMMMEd(lang).format(DateTime.parse(b.date))} · ${b.startTime} · ${b.mode == 'online' ? l.panditsOnline : l.panditsInPerson}'),
                    if (b.declineReason != null) Text(b.declineReason!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                    OverflowBar(alignment: MainAxisAlignment.end, children: [
                      if (b.panditPhone != null && b.status == 'accepted')
                        TextButton.icon(icon: const Icon(Icons.phone), label: Text(b.panditPhone!), onPressed: () => launchUrl(Uri(scheme: 'tel', path: b.panditPhone))),
                      if (b.canCancel())
                        TextButton(
                          onPressed: () async {
                            final yes = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(content: Text(l.panditsCancelConfirm), actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
                                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.panditsStatusCancelled)),
                              ]),
                            );
                            if (yes == true && context.mounted && await guarded(context, () => ref.read(apiClientProvider).post<dynamic>('/me/pandit-bookings/${b.id}/cancel', body: {}))) {
                              ref.invalidate(myBookingsProvider);
                            }
                          },
                          child: Text(l.cancel),
                        ),
                      if (b.status == 'completed') TextButton(onPressed: () => _review(context, ref, b), child: Text(l.panditsReview)),
                    ]),
                  ]),
                ),
              ),
          ]),
        AsyncError(:final error) => retryView(context, error, () => ref.invalidate(myBookingsProvider)),
        _ => spinner,
      },
    );
  }
}
