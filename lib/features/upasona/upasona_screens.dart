import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../core/audio/audio_handler.dart';
import '../../core/audio/audio_providers.dart';
import '../../core/audio/player_widgets.dart';
import '../../core/notifications/alarm_tones.dart';
import '../../core/notifications/local_notifications.dart' show alarmSounds;
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/error_text.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../nityakarma/nityakarma_data.dart';
import '../nityakarma/nityakarma_screens.dart';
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

/// /upasona/session/:slot — the sandhya one step at a time, with the elapsed time, the
/// organisation's audio and stotra for the slot, and Complete on the last step. The steps are in
/// the app itself, so they show without a connection too.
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
  int _step = 0;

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
    final playingThis = session != null && ref.watch(nowPlayingProvider).value?.id == 'upasona:${session.id}';
    final last = sandhyaSteps.length - 1;
    final no = NumberFormat.decimalPattern(lang);
    Widget section(String title, String? text) => text == null || text.isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(crossAxisAlignment: .start, children: [
              Semantics(header: true, child: Text(title, style: t.titleSmall)),
              const SizedBox(height: 6),
              Text(text, style: t.bodyLarge?.copyWith(height: 1.7)),
            ]),
          );
    final finish = switch (today.value) {
      UpasonaToday(guest: true) => FilledButton(onPressed: () => context.push('/sign-in?next=/upasona'), child: Text(l.signInToLog)),
      _ when s != null && s.state != SlotState.completed =>
        FilledButton.icon(onPressed: _saving ? null : () => _complete(s), icon: const Icon(Icons.check), label: Text(l.complete)),
      // Already done today, or the day could not be loaded: nothing to record.
      _ => FilledButton(onPressed: () => context.pop(), child: Text(l.close)),
    };
    return Scaffold(
      appBar: AppBar(title: Text(slotTitle(l, widget.slot))),
      body: SelectionArea(
        // A new list for each step, so that it starts at the top.
        child: ListView(key: ValueKey(_step), padding: const EdgeInsets.symmetric(vertical: 16), children: [
          ContentWidth(
            child: Column(crossAxisAlignment: .stretch, children: [
              Row(children: [
                Expanded(child: Text('${l.elapsed}: ${formatDuration(_watch.elapsed)}', style: t.titleMedium)),
                if (session != null && session.audioUrl != null)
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
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: Text(l.featSandhya, style: t.labelLarge)),
                Text(l.sandhyaStep(no.format(_step + 1), no.format(last + 1)), style: t.labelLarge),
              ]),
              const SizedBox(height: 6),
              ExcludeSemantics(child: LinearProgressIndicator(value: (_step + 1) / (last + 1))),
              const SizedBox(height: 12),
              SandhyaStepCard(index: _step),
              if (session != null && [session.lyrics, session.transliteration, session.meaning].nonNulls.isNotEmpty)
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ExpansionTile(
                    key: PageStorageKey('upasona-text-${session.id}'),
                    shape: const Border(),
                    title: Text(session.title.pick(lang)),
                    expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                    childrenPadding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      section(l.lyrics, session.lyrics?.pick(lang)),
                      section(l.transliteration, session.transliteration?.pick(lang)),
                      section(l.meaning, session.meaning?.pick(lang)),
                      if (session.attribution != null) Padding(padding: const EdgeInsets.only(bottom: 16), child: Text(session.attribution!, style: t.bodySmall)),
                    ],
                  ),
                ),
              const NityakarmaSource(),
            ]),
          ),
        ]),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: ContentWidth(
            heightFactor: 1,
            child: Row(children: [
              if (_step > 0) ...[
                Expanded(child: OutlinedButton(onPressed: () => setState(() => _step--), child: Text(l.previous))),
                const SizedBox(width: 12),
              ],
              Expanded(child: _step < last ? FilledButton(onPressed: () => setState(() => _step++), child: Text(l.next)) : finish),
            ]),
          ),
        ),
      ),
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
          DayStatus.green => Vedic.tulsi,
          DayStatus.yellow => Vedic.haldi,
          DayStatus.red => Vedic.sindoor,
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

/// "At the scheduled time", "30 min before", "10 min after".
String offsetLabel(AppLocalizations l, int m) => m == 0 ? l.alarmAtTime : (m < 0 ? l.alarmBefore(-m) : l.alarmAfter(m));

/// The bundled sounds and the tones the organisation uploaded. Choosing an uploaded tone
/// downloads it to the phone right away (so the alarm rings it even offline); ▶ plays it.
class AlarmSoundPicker extends ConsumerStatefulWidget {
  const AlarmSoundPicker({super.key, required this.value, required this.enabled, required this.onChanged});
  final String value;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  ConsumerState<AlarmSoundPicker> createState() => _AlarmSoundPickerState();
}

class _AlarmSoundPickerState extends ConsumerState<AlarmSoundPicker> {
  bool _busy = false;
  AudioPlayer? _player;

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  Future<void> _pick(String sound, List<AlarmTone> tones) async {
    final tone = tones.where((t) => t.sound == sound).firstOrNull;
    if (tone == null) return widget.onChanged(sound);
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      final at = await ref.read(alarmToneInstallerProvider).install(tone);
      if (!mounted) return;
      if (at == null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.toneUnsupported)));
      } else {
        widget.onChanged(sound);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.toneDownloadFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _preview(AlarmTone tone) async {
    final url = tone.url;
    if (url == null) return;
    try {
      final player = _player ??= AudioPlayer();
      await player.stop();
      await player.setUrl(url);
      unawaited(player.play());
      Future.delayed(const Duration(seconds: 12), () => _player?.stop());
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.toneDownloadFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final tones = ref.watch(alarmTonesProvider).value ?? const <AlarmTone>[];
    final options = [
      for (final s in alarmSounds) (value: s, label: alarmSoundName(l, s)),
      for (final t in tones) (value: t.sound, label: t.name.pick(lang)),
    ];
    final value = options.any((o) => o.value == widget.value) ? widget.value : 'default';
    final current = tones.where((t) => t.sound == value).firstOrNull;
    return Row(children: [
      Expanded(
        child: DropdownButtonFormField<String>(
          key: ValueKey('sound-$value'),
          initialValue: value,
          isExpanded: true,
          decoration: InputDecoration(labelText: l.alarmSound, prefixIcon: const Icon(Icons.music_note_outlined), helperText: tones.isEmpty ? null : l.toneHelp),
          items: [for (final o in options) DropdownMenuItem(value: o.value, child: Text(o.label, overflow: TextOverflow.ellipsis))],
          onChanged: widget.enabled && !_busy ? (v) => v == null ? null : _pick(v, tones) : null,
        ),
      ),
      if (_busy)
        const Padding(padding: EdgeInsets.all(12), child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5)))
      else if (current != null)
        IconButton(tooltip: l.tonePreview, icon: const Icon(Icons.play_circle_outline), onPressed: () => _preview(current)),
    ]);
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
                    Padding(padding: const EdgeInsets.only(top: 4, bottom: 6), child: Text(l.alarmWhen, style: Theme.of(context).textTheme.labelLarge)),
                    Wrap(spacing: 6, runSpacing: 6, children: [
                      for (final m in const [0, -15, -30, -60])
                        ChoiceChip(
                          key: Key('offset-${slot.name}-$m'),
                          label: Text(offsetLabel(l, m)),
                          selected: p.of(slot).offsetMinutes == m,
                          onSelected: p.of(slot).enabled ? (_) => setState(() => _draft = p.withSlot(slot, p.of(slot).copyWith(offsetMinutes: m))) : null,
                        ),
                    ]),
                    Slider(
                      value: p.of(slot).offsetMinutes.toDouble().clamp(-180, 120),
                      min: -180,
                      max: 120,
                      divisions: 60,
                      label: offsetLabel(l, p.of(slot).offsetMinutes),
                      onChanged: p.of(slot).enabled ? (v) => setState(() => _draft = p.withSlot(slot, p.of(slot).copyWith(offsetMinutes: v.round()))) : null,
                    ),
                    Text(offsetLabel(l, p.of(slot).offsetMinutes), style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 12),
                    AlarmSoundPicker(
                      key: Key('sound-${slot.name}'),
                      value: p.of(slot).sound,
                      enabled: p.of(slot).enabled,
                      onChanged: (v) => setState(() => _draft = p.withSlot(slot, p.of(slot).copyWith(sound: v))),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l.preReminder),
                      subtitle: Text(l.preReminderHelp),
                      value: p.of(slot).preReminder,
                      onChanged: p.of(slot).enabled ? (v) => setState(() => _draft = p.withSlot(slot, p.of(slot).copyWith(preReminder: v))) : null,
                    ),
                    if (p.of(slot).preReminder)
                      DropdownButtonFormField<int>(
                        key: Key('pre-${slot.name}'),
                        initialValue: p.of(slot).preReminderMinutes ?? preReminderMinutes,
                        decoration: InputDecoration(labelText: l.preReminderLead, prefixIcon: const Icon(Icons.notifications_active_outlined)),
                        items: [
                          for (final m in {5, 10, 15, 30, 45, 60, 90, 120, p.of(slot).preReminderMinutes ?? preReminderMinutes}.toList()..sort())
                            DropdownMenuItem(value: m, child: Text(l.alarmBefore(m))),
                        ],
                        onChanged: p.of(slot).enabled ? (v) => setState(() => _draft = p.withSlot(slot, p.of(slot).copyWith(preReminderMinutes: v))) : null,
                      ),
                    const SizedBox(height: 8),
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
