import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../core/audio/audio_handler.dart';
import '../../core/audio/audio_providers.dart';
import '../../core/audio/player_widgets.dart';
import '../../core/notifications/local_notifications.dart' show alarmSounds;
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/error_text.dart';
import '../auth/auth_controller.dart';
import 'alarm_help.dart' show alarmSoundName;
import 'upasona_data.dart';
import 'upasona_models.dart';
import 'upasona_widgets.dart';

/// /upasona: today's sessions, benefit card, stats, links to history and settings.
class UpasonaScreen extends ConsumerWidget {
  const UpasonaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final signedIn = ref.watch(authProvider) is SignedIn;
    final card = ref.watch(upasonaTodayProvider).value?.benefitCard;
    return Scaffold(
      appBar: AppBar(title: Text(l.featUpasona), actions: [
        if (signedIn) IconButton(tooltip: l.history, icon: const Icon(Icons.calendar_month), onPressed: () => context.push('/upasona/history')),
        if (signedIn) IconButton(tooltip: l.upasonaSettings, icon: const Icon(Icons.tune), onPressed: () => context.push('/upasona/settings')),
      ]),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(upasonaStatsProvider);
          ref.invalidate(upasonaTodayProvider);
          await ref.read(upasonaTodayProvider.future);
        },
        child: ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: [
          ContentWidth(
            child: Column(crossAxisAlignment: .stretch, children: [
              const TodaySlots(),
              if (card != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: .start, children: [
                      Text(l.benefitOfDay, style: Theme.of(context).textTheme.labelLarge),
                      const SizedBox(height: 4),
                      Text(card.title.pick(lang), style: Theme.of(context).textTheme.titleMedium),
                      if (card.quote != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(card.quote!.pick(lang), style: const TextStyle(fontStyle: FontStyle.italic))),
                      if (card.body != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(card.body!.pick(lang))),
                      if (card.reference != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text('— ${card.reference}', style: Theme.of(context).textTheme.bodySmall)),
                    ]),
                  ),
                ),
              const SizedBox(height: 16),
              const StatsGrid(),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// /upasona/session/:slot — stotra text, audio, elapsed timer, Complete.
class UpasonaSessionScreen extends ConsumerStatefulWidget {
  const UpasonaSessionScreen({super.key, required this.slot});
  final Slot slot;

  @override
  ConsumerState<UpasonaSessionScreen> createState() => _UpasonaSessionScreenState();
}

class _UpasonaSessionScreenState extends ConsumerState<UpasonaSessionScreen> {
  final _watch = Stopwatch()..start();
  Timer? _tick;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => mounted ? setState(() {}) : null);
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _complete(TodaySlot s) async {
    setState(() => _saving = true);
    try {
      await ref.read(upasonaTodayProvider.notifier).log(s.slot, 'completed', durationSeconds: _watch.elapsed.inSeconds, sessionId: s.session?.id);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage(context, e))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    final today = ref.watch(upasonaTodayProvider);
    final s = today.value?.slots.where((x) => x.slot == widget.slot).firstOrNull;
    final session = s?.session;
    final playingThis = ref.watch(nowPlayingProvider).value?.id == 'upasona:${session?.id}';
    Widget section(String title, String? text) => text == null || text.isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: 20),
            child: Column(crossAxisAlignment: .start, children: [
              Semantics(header: true, child: Text(title, style: t.titleSmall)),
              const SizedBox(height: 6),
              SelectableText(text, style: t.bodyLarge?.copyWith(height: 1.7)),
            ]),
          );
    return Scaffold(
      appBar: AppBar(title: Text(slotTitle(l, widget.slot))),
      body: switch (today) {
        AsyncError(:final error) => Center(child: Text(errorMessage(context, error))),
        AsyncData() when session == null => Center(child: Text(l.stateNone)),
        AsyncData() => ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: [
            ContentWidth(
              child: Column(crossAxisAlignment: .stretch, children: [
                Text(session!.title.pick(lang), style: t.headlineSmall),
                const SizedBox(height: 8),
                Row(children: [
                  Text('${l.elapsed}: ${formatDuration(_watch.elapsed)}', style: t.titleMedium),
                  const Spacer(),
                  if (session.audioUrl != null)
                    FilledButton.tonalIcon(
                      onPressed: () {
                        final h = ref.read(audioHandlerProvider);
                        if (playingThis) {
                          context.push('/player');
                          return;
                        }
                        h.playTracks([
                          AudioTrack(
                            id: 'upasona:${session.id}',
                            url: session.audioUrl!,
                            title: session.title.pick(lang),
                            artist: slotTitle(l, widget.slot),
                            duration: session.durationSeconds == null ? null : Duration(seconds: session.durationSeconds!),
                            kind: AudioSourceKind.upasona,
                          ),
                        ]);
                      },
                      icon: Icon(playingThis ? Icons.graphic_eq : Icons.play_arrow),
                      label: Text(playingThis ? l.nowPlaying : l.play),
                    ),
                ]),
                section(l.lyrics, session.lyrics?.pick(lang)),
                section(l.transliteration, session.transliteration?.pick(lang)),
                section(l.meaning, session.meaning?.pick(lang)),
                if (session.attribution != null) Padding(padding: const EdgeInsets.only(top: 16), child: Text(session.attribution!, style: t.bodySmall)),
                const SizedBox(height: 24),
                if (today.value.guest)
                  OutlinedButton(onPressed: () => context.push('/sign-in?next=/upasona'), child: Text(l.signInToLog))
                else if (s!.state != SlotState.completed)
                  FilledButton.icon(onPressed: _saving ? null : () => _complete(s), icon: const Icon(Icons.check), label: Text(l.complete)),
              ]),
            ),
          ]),
        _ => Center(child: CircularProgressIndicator(semanticsLabel: l.loading)),
      },
    );
  }
}

/// /upasona/history — month calendar coloured by completion, plus stats.
class UpasonaHistoryScreen extends ConsumerStatefulWidget {
  const UpasonaHistoryScreen({super.key});

  @override
  ConsumerState<UpasonaHistoryScreen> createState() => _UpasonaHistoryScreenState();
}

class _UpasonaHistoryScreenState extends ConsumerState<UpasonaHistoryScreen> {
  late DateTime _month = DateTime.utc(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final days = ref.watch(upasonaHistoryProvider(_month));
    final cs = Theme.of(context).colorScheme;
    Color? colorOf(DayStatus s) => switch (s) {
          DayStatus.green => Colors.green.shade600,
          DayStatus.yellow => Colors.amber.shade600,
          DayStatus.red => cs.error,
          DayStatus.skipped => cs.outline,
          _ => null,
        };
    final now = DateTime.now();
    final canNext = _month.isBefore(DateTime.utc(now.year, now.month));
    final weekdays = [for (var i = 0; i < 7; i++) DateFormat.E(lang).format(DateTime.utc(2023, 1, 1 + i))]; // 2023-01-01 is a Sunday
    return Scaffold(
      appBar: AppBar(title: Text(l.history)),
      body: ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: [
        ContentWidth(
          child: Column(crossAxisAlignment: .stretch, children: [
            Row(children: [
              IconButton(tooltip: l.previous, icon: const Icon(Icons.chevron_left), onPressed: () => setState(() => _month = DateTime.utc(_month.year, _month.month - 1))),
              Expanded(child: Text(DateFormat.yMMMM(lang).format(_month), textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium)),
              IconButton(tooltip: l.trackNext, icon: const Icon(Icons.chevron_right), onPressed: canNext ? () => setState(() => _month = DateTime.utc(_month.year, _month.month + 1)) : null),
            ]),
            Row(children: [for (final w in weekdays) Expanded(child: Text(w, textAlign: TextAlign.center, style: Theme.of(context).textTheme.labelSmall))]),
            const SizedBox(height: 4),
            switch (days) {
              AsyncData(:final value) => () {
                  final byDate = {for (final d in value) d.date: d};
                  final first = _month.weekday % 7;
                  final count = DateTime.utc(_month.year, _month.month + 1, 0).day;
                  final cells = [...List<int?>.filled(first, null), for (var d = 1; d <= count; d++) d];
                  while (cells.length % 7 != 0) {
                    cells.add(null);
                  }
                  return GridView.count(
                    crossAxisCount: 7,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      for (final d in cells)
                        if (d == null)
                          const SizedBox.shrink()
                        else
                          () {
                            final date = '${monthRange(_month).from.substring(0, 8)}${d.toString().padLeft(2, '0')}';
                            final status = byDate[date]?.status ?? DayStatus.none;
                            final c = colorOf(status);
                            return Semantics(
                              label: '$d ${switch (status) { DayStatus.green => l.legendGreen, DayStatus.yellow => l.legendYellow, DayStatus.red => l.legendRed, DayStatus.skipped => l.legendSkipped, _ => '' }}',
                              child: Container(
                                margin: const EdgeInsets.all(3),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(color: c?.withValues(alpha: 0.25), shape: BoxShape.circle, border: c == null ? null : Border.all(color: c, width: 2)),
                                child: Text(NumberFormat.decimalPattern(lang).format(d)),
                              ),
                            );
                          }(),
                    ],
                  );
                }(),
              AsyncError(:final error) => Padding(padding: const EdgeInsets.all(16), child: Text(errorMessage(context, error))),
              _ => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
            },
            const SizedBox(height: 8),
            Wrap(spacing: 12, runSpacing: 4, children: [
              for (final (s, label) in [(DayStatus.green, l.legendGreen), (DayStatus.yellow, l.legendYellow), (DayStatus.red, l.legendRed), (DayStatus.skipped, l.legendSkipped)])
                Row(mainAxisSize: .min, children: [Icon(Icons.circle, size: 12, color: colorOf(s)), const SizedBox(width: 4), Text(label)]),
            ]),
            const SizedBox(height: 24),
            const StatsGrid(),
          ]),
        ),
      ]),
    );
  }
}

/// /upasona/settings — per-slot alarm preferences.
class UpasonaSettingsScreen extends ConsumerStatefulWidget {
  const UpasonaSettingsScreen({super.key});

  @override
  ConsumerState<UpasonaSettingsScreen> createState() => _UpasonaSettingsScreenState();
}

class _UpasonaSettingsScreenState extends ConsumerState<UpasonaSettingsScreen> {
  UpasonaPrefs? _draft;
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(upasonaPrefsProvider.notifier).save(_draft!);
      if (!mounted) return;
      ensureUpasonaAlarms(context, force: true);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.saved)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage(context, e))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final prefs = ref.watch(upasonaPrefsProvider);
    final p = _draft ?? prefs.value;
    final weekdays = [for (var i = 0; i < 7; i++) DateFormat.E(lang).format(DateTime.utc(2023, 1, 1 + i))];
    return Scaffold(
      appBar: AppBar(title: Text(l.upasonaSettings)),
      body: p == null
          ? (prefs.hasError ? Center(child: Text(errorMessage(context, prefs.error!))) : const Center(child: CircularProgressIndicator()))
          : ListView(padding: const EdgeInsets.symmetric(vertical: 8), children: [
              ContentWidth(
                child: Column(crossAxisAlignment: .stretch, children: [
                  for (final slot in Slot.values) ...[
                    Padding(padding: const EdgeInsets.only(top: 16), child: Text(slotTitle(l, slot), style: Theme.of(context).textTheme.titleMedium)),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l.slotEnabled),
                      value: p.of(slot).enabled,
                      onChanged: (v) => setState(() => _draft = p.withSlot(slot, p.of(slot).copyWith(enabled: v))),
                    ),
                    Text(l.offsetMinutes(p.of(slot).offsetMinutes)),
                    Slider(
                      value: p.of(slot).offsetMinutes.toDouble().clamp(-120, 120),
                      min: -120,
                      max: 120,
                      divisions: 48,
                      label: '${p.of(slot).offsetMinutes}',
                      onChanged: p.of(slot).enabled ? (v) => setState(() => _draft = p.withSlot(slot, p.of(slot).copyWith(offsetMinutes: v.round()))) : null,
                    ),
                    DropdownButtonFormField<String>(
                      key: Key('sound-${slot.name}'),
                      initialValue: alarmSounds.contains(p.of(slot).sound) ? p.of(slot).sound : 'default',
                      decoration: InputDecoration(labelText: l.alarmSound, prefixIcon: const Icon(Icons.music_note_outlined)),
                      items: [for (final s in alarmSounds) DropdownMenuItem(value: s, child: Text(alarmSoundName(l, s)))],
                      onChanged: p.of(slot).enabled ? (v) => setState(() => _draft = p.withSlot(slot, p.of(slot).copyWith(sound: v))) : null,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l.preReminder),
                      subtitle: Text(l.preReminderHelp),
                      value: p.of(slot).preReminder,
                      onChanged: p.of(slot).enabled ? (v) => setState(() => _draft = p.withSlot(slot, p.of(slot).copyWith(preReminder: v))) : null,
                    ),
                    Text(l.reminderDays),
                    const SizedBox(height: 4),
                    Wrap(spacing: 4, runSpacing: 4, children: [
                      for (var d = 0; d < 7; d++)
                        FilterChip(
                          label: Text(weekdays[d]),
                          selected: p.of(slot).days.contains(d),
                          onSelected: p.of(slot).enabled
                              ? (on) {
                                  final days = {...p.of(slot).days};
                                  on ? days.add(d) : days.remove(d);
                                  if (days.isEmpty) return;
                                  setState(() => _draft = p.withSlot(slot, p.of(slot).copyWith(days: days.toList()..sort())));
                                }
                              : null,
                        ),
                    ]),
                    const Divider(height: 32),
                  ],
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.missedNudge),
                    value: p.missedNudge,
                    onChanged: (v) => setState(() => _draft = p.copyWith(missedNudge: v)),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.alarm_on),
                    title: Text(l.alarmHelpTitle),
                    subtitle: Text(l.alarmHelpSubtitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/upasona/alarm-help'),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(onPressed: _draft == null || _saving ? null : _save, child: Text(l.save)),
                ]),
              ),
            ]),
    );
  }
}
