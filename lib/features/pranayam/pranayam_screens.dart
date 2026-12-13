import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' hide Step;

import '../../app/app.dart';
import '../../core/audio/player_widgets.dart' show formatDuration;
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/error_text.dart';
import '../../data/models/localized.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import 'pranayam_data.dart';
import 'pranayam_models.dart';

String levelName(AppLocalizations l, Level v) => switch (v) { Level.beginner => l.levelBeginner, Level.intermediate => l.levelIntermediate, Level.advanced => l.levelAdvanced };

String phaseName(AppLocalizations l, Phase p) => switch (p) {
      Phase.inhale => l.phaseInhale,
      Phase.holdIn => l.phaseHoldIn,
      Phase.exhale => l.phaseExhale,
      Phase.holdOut => l.phaseHoldOut,
      Phase.stroke => l.phaseStroke,
      Phase.rest => l.phaseRest,
    };

Widget _asyncBody<T>(BuildContext context, AsyncValue<T> v, VoidCallback retry, Widget Function(T) data) => switch (v) {
      AsyncData(:final value) => data(value),
      AsyncError(:final error) => Center(
          child: Column(mainAxisSize: .min, children: [Text(errorMessage(context, error)), TextButton(onPressed: retry, child: Text(context.l10n.retry))]),
        ),
      _ => Center(child: CircularProgressIndicator(semanticsLabel: context.l10n.loading)),
    };

/// /pranayam — techniques, disclaimer, stats.
class PranayamListScreen extends ConsumerWidget {
  const PranayamListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final stats = ref.watch(pranayamStatsProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l.featPranayam), actions: [
        if (ref.watch(authProvider) is SignedIn) IconButton(tooltip: l.history, icon: const Icon(Icons.history), onPressed: () => context.push('/pranayam/history')),
      ]),
      body: _asyncBody(context, ref.watch(pranayamTypesProvider), () => ref.invalidate(pranayamTypesProvider), (d) {
        return ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: [
          ContentWidth(
            child: Column(crossAxisAlignment: .stretch, children: [
              if (d.disclaimer.pick(lang).isNotEmpty)
                Card(
                  color: Theme.of(context).colorScheme.tertiaryContainer,
                  child: ListTile(leading: const Icon(Icons.health_and_safety_outlined), title: Text(l.safetyFirst), subtitle: Text(d.disclaimer.pick(lang))),
                ),
              if (stats != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Wrap(spacing: 16, children: [
                    Text('${l.currentStreak}: ${stats.currentStreak}'),
                    Text(l.sessionsCount(stats.totalSessions)),
                    Text(l.minutesCount(stats.totalMinutes)),
                  ]),
                ),
              if (d.types.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text(l.emptyList, textAlign: TextAlign.center)),
              for (final t in d.types)
                Card(
                  child: ListTile(
                    leading: Icon(t.rapid ? Icons.bolt : Icons.air),
                    title: Text(t.name.pick(lang)),
                    subtitle: t.summary == null ? null : Text(t.summary!.pick(lang), maxLines: 2, overflow: TextOverflow.ellipsis),
                    trailing: t.strongWarning ? Icon(Icons.warning_amber, color: Theme.of(context).colorScheme.error, semanticLabel: l.safetyFirst) : const Icon(Icons.chevron_right),
                    onTap: () => context.push('/pranayam/${t.slug}'),
                  ),
                ),
            ]),
          ),
        ]);
      }),
    );
  }
}

/// /pranayam/:slug — details, level and rounds, safety gate, Start.
class PranayamDetailScreen extends ConsumerStatefulWidget {
  const PranayamDetailScreen({super.key, required this.slug});
  final String slug;

  @override
  ConsumerState<PranayamDetailScreen> createState() => _PranayamDetailScreenState();
}

class _PranayamDetailScreenState extends ConsumerState<PranayamDetailScreen> {
  Level? _level;
  int? _rounds;

  Future<bool> _gate(PranayamType t) async {
    final have = await ref.read(pranayamAcksProvider.future);
    final missing = t.requiredAcks.where((s) => !have.contains(s)).toList();
    if (missing.isEmpty) return true;
    if (!mounted) return false;
    final l = context.l10n;
    final lang = ref.read(settingsProvider).languageCode;
    var checked = false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          icon: const Icon(Icons.health_and_safety_outlined),
          title: Text(l.safetyFirst),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: .min, crossAxisAlignment: .start, children: [
              if (t.strongWarning) Text(l.strongWarning, style: TextStyle(color: Theme.of(c).colorScheme.error, fontWeight: FontWeight.w600)),
              if (t.contraindications != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(t.contraindications!.pick(lang))),
              if (t.safetyNotes != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(t.safetyNotes!.pick(lang))),
              Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.stopIfDiscomfort)),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: checked,
                onChanged: (v) => set(() => checked = v ?? false),
                title: Text(l.acceptSafety),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
            FilledButton(onPressed: checked ? () => Navigator.pop(c, true) : null, child: Text(l.startSession)),
          ],
        ),
      ),
    );
    if (ok != true) return false;
    await ref.read(pranayamAcksProvider.notifier).accept(missing);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    final types = ref.watch(pranayamTypesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(types.value?.types.where((x) => x.slug == widget.slug).firstOrNull?.name.pick(lang) ?? l.featPranayam)),
      body: _asyncBody(context, types, () => ref.invalidate(pranayamTypesProvider), (d) {
        final type = d.types.where((x) => x.slug == widget.slug).firstOrNull;
        if (type == null || type.levels.isEmpty) return Center(child: Text(l.emptyList));
        final cfg = type.levels.firstWhere((c) => c.level == (_level ?? type.levels.first.level), orElse: () => type.levels.first);
        final rounds = _rounds ?? cfg.rounds;
        final total = totalSeconds(buildSteps(type.rapid, cfg, rounds));
        Widget section(String title, LocalizedText? text) => text == null
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Column(crossAxisAlignment: .start, children: [Semantics(header: true, child: Text(title, style: t.titleSmall)), const SizedBox(height: 4), Text(text.pick(lang))]),
              );
        return ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: [
          ContentWidth(
            child: Column(crossAxisAlignment: .stretch, children: [
              if (type.summary != null) Text(type.summary!.pick(lang), style: t.bodyLarge),
              const SizedBox(height: 16),
              SegmentedButton<Level>(
                segments: [for (final c in type.levels) ButtonSegment(value: c.level, label: Text(levelName(l, c.level)))],
                selected: {cfg.level},
                onSelectionChanged: (s) => setState(() {
                  _level = s.first;
                  _rounds = null;
                }),
              ),
              const SizedBox(height: 12),
              Text(type.rapid
                  ? '${cfg.strokesPerRound ?? 20} × ${l.phaseStroke}'
                  : [for (final p in const [Phase.inhale, Phase.holdIn, Phase.exhale, Phase.holdOut]) if (cfg.of(p) > 0) '${phaseName(l, p)} ${cfg.of(p)}s'].join(' · ')),
              Row(children: [
                Expanded(child: Text('${l.roundsCount(rounds)} · ${formatDuration(Duration(seconds: total))}')),
                IconButton(tooltip: '−', icon: const Icon(Icons.remove_circle_outline), onPressed: rounds > 1 ? () => setState(() => _rounds = rounds - 1) : null),
                IconButton(tooltip: '+', icon: const Icon(Icons.add_circle_outline), onPressed: rounds < 60 ? () => setState(() => _rounds = rounds + 1) : null),
              ]),
              const SizedBox(height: 8),
              FilledButton.icon(
                icon: const Icon(Icons.play_arrow),
                label: Text(l.startSession),
                onPressed: () async {
                  if (await _gate(type) && context.mounted) context.push('/pranayam/${type.slug}/session?level=${cfg.level.name}&rounds=$rounds');
                },
              ),
              section(l.instructions, type.instructions),
              section(l.benefits, type.benefits),
              section(l.safetyNotes, type.safetyNotes),
              section(l.contraindications, type.contraindications),
              if (type.attribution != null) Padding(padding: const EdgeInsets.only(top: 16), child: Text(type.attribution!, style: t.bodySmall)),
            ]),
          ),
        ]);
      }),
    );
  }
}

/// /pranayam/:slug/session — the guided breathing circle and timer.
class BreathingScreen extends ConsumerStatefulWidget {
  const BreathingScreen({super.key, required this.slug, required this.level, required this.rounds});
  final String slug;
  final Level level;
  final int rounds;

  @override
  ConsumerState<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends ConsumerState<BreathingScreen> {
  final _clock = Stopwatch();
  final _startedAt = DateTime.now();
  Timer? _timer;
  int _lastIndex = -1;
  bool _finished = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _clock.start();
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) => mounted ? setState(() {}) : null);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _finish(PranayamType type, List<Step> steps) async {
    if (_finished) return;
    _clock.stop();
    _timer?.cancel();
    setState(() => _finished = true);
    final elapsed = _clock.elapsedMilliseconds / 1000;
    final done = roundsDone(steps, elapsed);
    if (ref.read(authProvider) is SignedIn && done > 0) {
      await logPranayam(ref, type: type, level: widget.level, rounds: done, durationSeconds: elapsed.round(), startedAt: _startedAt);
      if (mounted) setState(() => _saved = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final cs = Theme.of(context).colorScheme;
    final type = ref.watch(pranayamTypesProvider).value?.types.where((x) => x.slug == widget.slug).firstOrNull;
    if (type == null) return Scaffold(appBar: AppBar(), body: Center(child: CircularProgressIndicator(semanticsLabel: l.loading)));
    final cfg = type.levels.firstWhere((c) => c.level == widget.level, orElse: () => type.levels.first);
    final steps = buildSteps(type.rapid, cfg, widget.rounds);
    final elapsed = _clock.elapsedMilliseconds / 1000;
    final at = stepAt(steps, elapsed);
    if (at.done && !_finished) scheduleMicrotask(() => _finish(type, steps));
    if (at.index != _lastIndex && !at.done) {
      _lastIndex = at.index;
      HapticFeedback.selectionClick();
    }
    final phase = at.done || _finished ? null : at.step?.phase;
    final cue = phase == null ? null : type.voiceCues[phase.name]?.pick(lang);
    final label = phase == null ? l.sessionDone : (cue?.isNotEmpty ?? false) ? cue! : phaseName(l, phase);
    final total = steps.fold(0, (m, s) => s.round > m ? s.round : m);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Scaffold(
      appBar: AppBar(title: Text(type.name.pick(lang))),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisAlignment: .center, children: [
                if (!_finished) Text(l.roundOf(at.step?.round ?? total, total), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 24),
                Semantics(
                  liveRegion: true,
                  label: '$label ${at.remaining}',
                  child: SizedBox.square(
                    dimension: 260,
                    child: AnimatedScale(
                      scale: scaleFor(phase),
                      duration: reduceMotion ? Duration.zero : Duration(seconds: phase == null ? 1 : (at.step?.seconds ?? 1).clamp(1, 10)),
                      curve: Curves.easeInOut,
                      child: DecoratedBox(
                        decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [cs.primary.withValues(alpha: 0.85), cs.primaryContainer])),
                        child: Center(
                          child: Column(mainAxisSize: .min, children: [
                            Text(label, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: cs.onPrimary)),
                            if (!_finished) Text('${at.remaining}', style: Theme.of(context).textTheme.displaySmall?.copyWith(color: cs.onPrimary)),
                          ]),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(formatDuration(Duration(seconds: elapsed.floor()))),
                const SizedBox(height: 24),
                if (!_finished)
                  Row(mainAxisAlignment: .center, children: [
                    OutlinedButton.icon(
                      onPressed: () => setState(() => _clock.isRunning ? _clock.stop() : _clock.start()),
                      icon: Icon(_clock.isRunning ? Icons.pause : Icons.play_arrow),
                      label: Text(_clock.isRunning ? l.pause : l.resume),
                    ),
                    const SizedBox(width: 12),
                    FilledButton.icon(onPressed: () => _finish(type, steps), icon: const Icon(Icons.stop), label: Text(l.finish)),
                  ])
                else ...[
                  Text(l.roundsCount(roundsDone(steps, elapsed)), style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (_saved) Text(l.sessionSaved) else if (ref.watch(authProvider) is! SignedIn) TextButton(onPressed: () => context.push('/sign-in'), child: Text(l.signInToSave)),
                  const SizedBox(height: 16),
                  FilledButton(onPressed: () => context.pop(), child: Text(l.close)),
                ],
                const SizedBox(height: 16),
                Text(l.stopIfDiscomfort, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// /pranayam/history — past sessions.
class PranayamHistoryScreen extends ConsumerWidget {
  const PranayamHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final names = {for (final t in ref.watch(pranayamTypesProvider).value?.types ?? const <PranayamType>[]) t.slug: t.name.pick(lang)};
    final fmt = DateFormat.yMMMd(lang).add_jm();
    return Scaffold(
      appBar: AppBar(title: Text(l.history)),
      body: _asyncBody(context, ref.watch(pranayamHistoryProvider), () => ref.invalidate(pranayamHistoryProvider), (list) {
        if (list.isEmpty) return Center(child: Text(l.emptyList));
        return ListView.separated(
          itemCount: list.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (c, i) {
            final s = list[i];
            return ContentWidth(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.air),
                title: Text(names[s.typeSlug] ?? s.typeSlug),
                subtitle: Text('${fmt.format(s.startedAt.toLocal())} · ${levelName(l, s.level)} · ${l.roundsCount(s.rounds)} · ${formatDuration(Duration(seconds: s.durationSeconds))}'),
              ),
            );
          },
        );
      }),
    );
  }
}
