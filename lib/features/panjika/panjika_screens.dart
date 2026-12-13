import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../core/settings/settings.dart';
import '../../core/widgets/error_text.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import 'panjika_data.dart';

PanjikaReminderTexts panjikaReminderTexts(AppLocalizations l) =>
    (title: (n) => '${n == 0 ? l.reminderToday : l.reminderInDays(n)} · ${l.featPanjika}', payload: (d) => '/panjika?date=$d');

bool _remindersSynced = false;

/// Schedule device festival reminders once per app run (and again after settings change).
void ensurePanjikaReminders(BuildContext context, {bool force = false}) {
  if (_remindersSynced && !force) return;
  _remindersSynced = true;
  final container = ProviderScope.containerOf(context, listen: false);
  unawaited(syncPanjikaReminders(container, panjikaReminderTexts(context.l10n)).then((_) {}, onError: (Object e) => _remindersSynced = false));
}

DateTime _day(String iso) => DateTime.parse(iso);

class PanjikaScreen extends ConsumerStatefulWidget {
  const PanjikaScreen({super.key, this.date});
  final String? date;

  @override
  ConsumerState<PanjikaScreen> createState() => _PanjikaScreenState();
}

class _PanjikaScreenState extends ConsumerState<PanjikaScreen> {
  late String _selected = widget.date != null && DateTime.tryParse(widget.date!) != null ? widget.date! : isoDay(DateTime.now());
  late DateTime _month = DateTime(_day(_selected).year, _day(_selected).month);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? ensurePanjikaReminders(context) : null);
  }

  void _shift(int by) => setState(() {
        _month = DateTime(_month.year, _month.month + by);
        _selected = isoDay(_month);
      });

  void _today() => setState(() {
        final now = DateTime.now();
        _month = DateTime(now.year, now.month);
        _selected = isoDay(now);
      });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final key = (_month.year, _month.month);
    final month = ref.watch(panjikaMonthProvider(key));
    final days = {for (final d in month.value ?? const <PanjikaDay>[]) d.date: d};
    return Scaffold(
      appBar: AppBar(title: Text(l.featPanjika), actions: [
        IconButton(tooltip: l.goToToday, icon: const Icon(Icons.today), onPressed: _today),
        IconButton(tooltip: l.festivalsTitle, icon: const Icon(Icons.celebration_outlined), onPressed: () => context.push('/panjika/festivals')),
        IconButton(tooltip: l.festivalReminders, icon: const Icon(Icons.notifications_active_outlined), onPressed: () => context.push('/panjika/reminders')),
      ]),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(upcomingProvider);
          await ref.refresh(panjikaMonthProvider(key).future).catchError((_) => const <PanjikaDay>[]);
        },
        child: ListView(padding: const EdgeInsets.all(12), children: [
          Row(children: [
            IconButton(tooltip: l.previousMonth, icon: const Icon(Icons.chevron_left), onPressed: () => _shift(-1)),
            Expanded(child: Text(DateFormat.yMMMM(lang).format(_month), textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium)),
            IconButton(tooltip: l.nextMonth, icon: const Icon(Icons.chevron_right), onPressed: () => _shift(1)),
          ]),
          if (month.isLoading) const LinearProgressIndicator(),
          _MonthGrid(month: _month, days: days, selected: _selected, lang: lang, onSelect: (d) => setState(() => _selected = d)),
          const SizedBox(height: 12),
          if (month.hasError && days.isEmpty)
            Card(
              child: ListTile(
                leading: const Icon(Icons.cloud_off),
                title: Text(errorMessage(context, month.error!)),
                trailing: TextButton(onPressed: () => ref.invalidate(panjikaMonthProvider(key)), child: Text(l.retry)),
              ),
            )
          else if (days[_selected] case final d?)
            DayDetails(day: d)
          else if (!month.isLoading)
            Card(child: ListTile(title: Text(l.noPanjikaDay))),
          const SizedBox(height: 16),
          Text(l.upcomingTitle, style: Theme.of(context).textTheme.titleMedium),
          const _Upcoming(),
        ]),
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({required this.month, required this.days, required this.selected, required this.lang, required this.onSelect});
  final DateTime month;
  final Map<String, PanjikaDay> days;
  final String selected, lang;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final today = isoDay(DateTime.now());
    final lead = month.weekday % 7; // Sunday first
    final count = DateTime(month.year, month.month + 1, 0).day;
    final cells = <Widget>[
      for (var i = 0; i < 7; i++)
        Center(child: ExcludeSemantics(child: Text(DateFormat.E(lang).format(DateTime(2026, 1, 4 + i)), style: t.labelSmall))),
      for (var i = 0; i < lead; i++) const SizedBox.shrink(),
      for (var d = 1; d <= count; d++) _cell(context, DateTime(month.year, month.month, d), today, cs, t),
    ];
    return GridView.count(crossAxisCount: 7, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), childAspectRatio: 0.9, children: cells);
  }

  Widget _cell(BuildContext context, DateTime date, String today, ColorScheme cs, TextTheme t) {
    final iso = isoDay(date);
    final day = days[iso];
    final sel = iso == selected;
    final festival = day?.festivals.isNotEmpty ?? false;
    final label = [DateFormat.MMMMd(lang).format(date), if (day != null) day.tithi.name.pick(lang), for (final f in day?.festivals ?? const []) f.name.pick(lang)].join(', ');
    return Semantics(
      button: true,
      selected: sel,
      label: label,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          color: sel ? cs.primary : (festival ? cs.tertiaryContainer : Colors.transparent),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: iso == today && !sel ? BorderSide(color: cs.primary, width: 1.5) : BorderSide.none),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => onSelect(iso),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(DateFormat.d(lang).format(date), style: t.titleSmall?.copyWith(color: sel ? cs.onPrimary : (festival ? cs.onTertiaryContainer : null))),
              if (day != null)
                Text(NumberFormat.decimalPattern(lang).format(day.tithi.number), style: t.labelSmall?.copyWith(fontSize: 9, color: sel ? cs.onPrimary : cs.onSurfaceVariant)),
              if (day?.special.isNotEmpty ?? false) Icon(Icons.circle, size: 5, color: sel ? cs.onPrimary : cs.secondary),
            ]),
          ),
        ),
      ),
    );
  }
}

/// One day's panjika: tithi/nakshatra (with transitions), sun and moon times, Rahu kaal, festivals.
class DayDetails extends ConsumerWidget {
  const DayDetails({super.key, required this.day});
  final PanjikaDay day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final zone = ref.watch(panjikaTimezoneProvider);
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    String time(String? iso) => panjikaTime(iso, lang, zone);
    String spans(List<Span> list, Span first) {
      final all = list.isEmpty ? [first] : list;
      return all.map((s) => s.endsAt == null ? s.name.pick(lang) : '${s.name.pick(lang)} (${l.untilTime(time(s.endsAt))})').join(' → ');
    }

    Widget row(IconData icon, String label, String value) => ListTile(dense: true, leading: Icon(icon), title: Text(label), subtitle: Text(value));
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(DateFormat.yMMMMEEEEd(lang).format(_day(day.date)), style: t.titleMedium),
          ),
          if (day.pakshaName != null) Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text(day.pakshaName!.pick(lang), style: t.bodySmall)),
          if (day.special.isNotEmpty || day.festivals.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Wrap(spacing: 6, runSpacing: 6, children: [
                for (final s in day.special) Chip(avatar: const Icon(Icons.brightness_3, size: 16), label: Text(s.$2.pick(lang))),
                for (final f in day.festivals) Chip(avatar: const Icon(Icons.celebration, size: 16), label: Text(f.name.pick(lang)), backgroundColor: cs.tertiaryContainer),
              ]),
            ),
          for (final f in day.festivals)
            if ((f.note ?? f.description) case final text?) Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: Text(text.pick(lang), style: t.bodyMedium)),
          if (day.note != null) Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: Text(day.note!.pick(lang), style: t.bodyMedium)),
          row(Icons.brightness_2_outlined, l.tithi, spans(day.tithis, day.tithi)),
          row(Icons.star_outline, l.nakshatra, spans(day.nakshatras, day.nakshatra)),
          row(Icons.wb_sunny_outlined, '${l.sunrise} / ${l.sunset}', '${time(day.sunrise)} / ${time(day.sunset)}'),
          row(Icons.nightlight_outlined, '${l.moonrise} / ${l.moonset}', '${time(day.moonrise)} / ${time(day.moonset)}'),
          if (day.rahuStart != null) row(Icons.block, l.rahuKaal, '${time(day.rahuStart)} – ${time(day.rahuEnd)}'),
        ]),
      ),
    );
  }
}

class _Upcoming extends ConsumerWidget {
  const _Upcoming();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    return switch (ref.watch(upcomingProvider)) {
      AsyncData(:final value) when value.isEmpty => Padding(padding: const EdgeInsets.all(16), child: Text(l.emptyList)),
      AsyncData(:final value) => Column(children: [
          for (final e in value.take(12))
            ListTile(
              leading: Icon(e.type == 'festival' ? Icons.celebration : Icons.brightness_3),
              title: Text(e.name.pick(lang)),
              subtitle: Text(DateFormat.MMMMEEEEd(lang).format(_day(e.date))),
              onTap: () => context.push('/panjika?date=${e.date}'),
            ),
        ]),
      AsyncError(:final error) => ListTile(
          leading: const Icon(Icons.cloud_off),
          title: Text(errorMessage(context, error)),
          trailing: TextButton(onPressed: () => ref.invalidate(upcomingProvider), child: Text(l.retry)),
        ),
      _ => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
    };
  }
}

/// All festivals with their next date; signed-in users can follow them for reminders.
class FestivalsScreen extends ConsumerWidget {
  const FestivalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final signedIn = ref.watch(authProvider) is SignedIn;
    final followed = ref.watch(subscriptionsProvider).value ?? const <String>{};
    final list = ref.watch(festivalListProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.festivalsTitle)),
      body: switch (list) {
        AsyncData(:final value) when value.isEmpty => Center(child: Text(l.emptyList)),
        AsyncData(:final value) => RefreshIndicator(
            onRefresh: () => ref.refresh(festivalListProvider.future),
            child: ListView(children: [
              if (!signedIn)
                ListTile(leading: const Icon(Icons.info_outline), title: Text(l.signInToFollow), onTap: () => context.push('/sign-in')),
              for (final f in value)
                ListTile(
                  title: Text(f.name.pick(lang)),
                  subtitle: Text([
                    f.nextDate == null ? l.dateNotAnnounced : l.nextOn(DateFormat.yMMMMd(lang).format(_day(f.nextDate!))),
                    if (f.description != null) f.description!.pick(lang),
                  ].join('\n'), maxLines: 3, overflow: TextOverflow.ellipsis),
                  isThreeLine: f.description != null,
                  onTap: f.nextDate == null ? null : () => context.push('/panjika?date=${f.nextDate}'),
                  trailing: signedIn
                      ? (followed.contains(f.id)
                          ? FilledButton.tonal(onPressed: () => _toggle(context, ref, f.id, false), child: Text(l.following))
                          : OutlinedButton(onPressed: () => _toggle(context, ref, f.id, true), child: Text(l.follow)))
                      : null,
                ),
            ]),
          ),
        AsyncError(:final error) => Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(errorMessage(context, error), textAlign: TextAlign.center),
              TextButton(onPressed: () => ref.invalidate(festivalListProvider), child: Text(l.retry)),
            ]),
          ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Future<void> _toggle(BuildContext context, WidgetRef ref, String id, bool follow) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(subscriptionsProvider.notifier).toggle(id, follow);
      if (context.mounted) ensurePanjikaReminders(context, force: true);
    } catch (e) {
      if (context.mounted) messenger.showSnackBar(SnackBar(content: Text(errorMessage(context, e))));
    }
  }
}

/// Which festivals/special days to be reminded about, how early and at what time.
class PanjikaRemindersScreen extends ConsumerStatefulWidget {
  const PanjikaRemindersScreen({super.key});

  @override
  ConsumerState<PanjikaRemindersScreen> createState() => _PanjikaRemindersScreenState();
}

class _PanjikaRemindersScreenState extends ConsumerState<PanjikaRemindersScreen> {
  PanjikaSettings? _draft;
  bool _busy = false;

  Future<void> _save() async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    try {
      await ref.read(panjikaSettingsProvider.notifier).save(_draft!);
      if (!mounted) return;
      ensurePanjikaReminders(context, force: true);
      messenger.showSnackBar(SnackBar(content: Text(l.saved)));
    } catch (e) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text(errorMessage(context, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final async = ref.watch(panjikaSettingsProvider);
    final signedIn = ref.watch(authProvider) is SignedIn;
    return Scaffold(
      appBar: AppBar(title: Text(l.festivalReminders)),
      body: switch (async) {
        AsyncError(:final error) when _draft == null => Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(errorMessage(context, error), textAlign: TextAlign.center),
              TextButton(onPressed: () => ref.invalidate(panjikaSettingsProvider), child: Text(l.retry)),
            ]),
          ),
        AsyncValue(:final value?) => _form(context, _draft ??= value, signedIn),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _form(BuildContext context, PanjikaSettings s, bool signedIn) {
    final l = context.l10n;
    void set(PanjikaSettings Function(PanjikaSettings d) f) => setState(() => _draft = f(_draft!));
    final hm = s.reminderTime.split(':').map(int.parse).toList();
    final time = TimeOfDay(hour: hm[0], minute: hm[1]);
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(l.remindFestivals, style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 8),
      SegmentedButton<FestivalMode>(
        segments: [
          ButtonSegment(value: FestivalMode.all, label: Text(l.festivalsAll)),
          if (signedIn) ButtonSegment(value: FestivalMode.subscribed, label: Text(l.festivalsFollowed)),
          ButtonSegment(value: FestivalMode.none, label: Text(l.festivalsNone)),
        ],
        selected: {!signedIn && s.festivals == FestivalMode.subscribed ? FestivalMode.all : s.festivals},
        onSelectionChanged: (v) => set((d) => d.copyWith(festivals: v.first)),
      ),
      const SizedBox(height: 8),
      SwitchListTile(title: Text(l.ekadashi), value: s.ekadashi, onChanged: (v) => set((d) => d.copyWith(ekadashi: v))),
      SwitchListTile(title: Text(l.purnima), value: s.purnima, onChanged: (v) => set((d) => d.copyWith(purnima: v))),
      SwitchListTile(title: Text(l.amavasya), value: s.amavasya, onChanged: (v) => set((d) => d.copyWith(amavasya: v))),
      ListTile(
        title: Text(s.daysBefore == 0 ? l.onTheDay : l.daysBeforeN(s.daysBefore)),
        subtitle: Slider(
          value: s.daysBefore.toDouble(),
          max: 7,
          divisions: 7,
          label: '${s.daysBefore}',
          semanticFormatterCallback: (v) => v == 0 ? l.onTheDay : l.daysBeforeN(v.round()),
          onChanged: (v) => set((d) => d.copyWith(daysBefore: v.round())),
        ),
      ),
      ListTile(
        leading: const Icon(Icons.schedule),
        title: Text(l.reminderTime),
        trailing: Text(time.format(context)),
        onTap: () async {
          final picked = await showTimePicker(context: context, initialTime: time);
          if (picked != null) set((d) => d.copyWith(reminderTime: '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}'));
        },
      ),
      if (!signedIn) ListTile(leading: const Icon(Icons.info_outline), title: Text(l.localRemindersNote)),
      const SizedBox(height: 16),
      FilledButton(onPressed: _busy ? null : _save, child: Text(l.save)),
    ]);
  }
}
