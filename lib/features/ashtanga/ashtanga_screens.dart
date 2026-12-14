import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../core/audio/player_widgets.dart' show formatDuration;
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/error_text.dart';
import '../auth/auth_controller.dart';
import 'ashtanga_data.dart';
import 'ashtanga_models.dart';

Future<void> _guard(BuildContext context, Future<void> Function() fn, {String? ok}) async {
  try {
    await fn();
    if (ok != null && context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok)));
  } catch (e) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage(context, e))));
  }
}

class _SignInGate extends StatelessWidget {
  const _SignInGate({required this.next});
  final String next;
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: .min, children: [
            const Icon(Icons.lock_outline, size: 48),
            const SizedBox(height: 12),
            Text(context.l10n.signInPrompt, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: () => context.push('/sign-in?next=$next'), child: Text(context.l10n.signInTitle)),
          ]),
        ),
      );
}

/// /ashtanga — the eight limbs for today, counters, radar, today's prompt.
class AshtangaScreen extends ConsumerWidget {
  const AshtangaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    if (ref.watch(authProvider) is! SignedIn) return Scaffold(appBar: AppBar(title: Text(l.featAshtanga)), body: const _SignInGate(next: '/ashtanga'));
    final limbs = ref.watch(limbsProvider);
    final day = ref.watch(ashtangaDayProvider);
    final counters = ref.watch(countersProvider).value;
    final prompt = ref.watch(promptProvider).value;
    final lang = ref.watch(settingsProvider).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(l.featAshtanga), actions: [
        IconButton(tooltip: l.journal, icon: const Icon(Icons.edit_note), onPressed: () => context.push('/ashtanga/journal')),
      ]),
      body: switch ((limbs, day)) {
        (AsyncData(value: final ls), AsyncData(value: final d)) => RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(countersProvider);
              ref.invalidate(radarProvider);
              ref.invalidate(ashtangaDayProvider);
              await ref.read(ashtangaDayProvider.future);
            },
            child: ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: [
              ContentWidth(
                child: Column(crossAxisAlignment: .stretch, children: [
                  if (counters != null)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.local_fire_department_outlined),
                        title: Text('${l.overallStreak}: ${l.streakDays(counters.current)}'),
                        subtitle: Text('${l.longestStreak}: ${counters.longest}'),
                      ),
                    ),
                  if (prompt != null)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.lightbulb_outline),
                        title: Text(l.todayPrompt),
                        subtitle: Text(prompt.text.pick(lang)),
                        trailing: TextButton(
                          onPressed: () => showJournalEditor(context, ref, limb: prompt.limb, promptId: prompt.id, hint: prompt.text.pick(lang)),
                          child: Text(l.writeAboutIt),
                        ),
                      ),
                    ),
                  for (final info in ls.limbs) _LimbCard(info: info, day: d, target: dailyTarget(ls.targets, info.limb, itemCount: info.items.isEmpty ? 5 : info.items.length)),
                  const SizedBox(height: 16),
                  const _RadarCard(),
                ]),
              ),
            ]),
          ),
        (AsyncError(:final error), _) || (_, AsyncError(:final error)) => Center(
            child: Column(mainAxisSize: .min, children: [
              Text(errorMessage(context, error)),
              TextButton(
                onPressed: () {
                  ref.invalidate(limbsProvider);
                  ref.invalidate(ashtangaDayProvider);
                },
                child: Text(l.retry),
              ),
            ]),
          ),
        _ => Center(child: CircularProgressIndicator(semanticsLabel: l.loading)),
      },
    );
  }
}

class _LimbCard extends ConsumerWidget {
  const _LimbCard({required this.info, required this.day, required this.target});
  final LimbInfo info;
  final AshtangaDay day;
  final int target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final n = ref.read(ashtangaDayProvider.notifier);
    final value = day.valueOf(info.limb);
    final progress = target > 0 ? (value / target).clamp(0.0, 1.0) : 0.0;
    final unit = switch (info.practice) { Practice.checklist => '$value/$target', Practice.reflection => value > 0 ? '✓' : '—', _ => '$value/$target ${l.minutesShort}' };
    Widget body = switch (info.practice) {
      Practice.checklist => Column(children: [
          for (final item in info.items)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              value: (info.limb == Limb.yama ? day.yama : day.niyama).contains(item.key),
              title: Text(item.name.pick(lang)),
              subtitle: item.description == null ? null : Text(item.description!.pick(lang)),
              onChanged: (_) => _guard(context, () => n.patch({info.limb.name: toggleKey(info.limb == Limb.yama ? day.yama : day.niyama, item.key)})),
            ),
        ]),
      Practice.duration => Row(children: [
          Expanded(child: Text(l.minutesCount(day.asanaMinutes))),
          IconButton(tooltip: '−5', icon: const Icon(Icons.remove_circle_outline), onPressed: day.asanaMinutes >= 5 ? () => _guard(context, () => n.patch({'asanaMinutes': day.asanaMinutes - 5})) : null),
          IconButton(tooltip: '+5', icon: const Icon(Icons.add_circle_outline), onPressed: () => _guard(context, () => n.patch({'asanaMinutes': day.asanaMinutes + 5}))),
          IconButton(tooltip: l.startTimer, icon: const Icon(Icons.timer_outlined), onPressed: () => showLimbTimer(context, ref, info)),
        ]),
      Practice.auto => Row(children: [
          Expanded(child: Text(l.autoFromPranayam, style: Theme.of(context).textTheme.bodySmall)),
          TextButton(onPressed: () => context.push('/pranayam'), child: Text(l.featPranayam)),
        ]),
      Practice.timer => Row(children: [
          Expanded(child: Text(l.minutesCount(value))),
          FilledButton.tonalIcon(onPressed: () => showLimbTimer(context, ref, info), icon: const Icon(Icons.timer_outlined), label: Text(l.startTimer)),
        ]),
      Practice.reflection => Column(crossAxisAlignment: .start, children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.reflectedToday),
            value: day.samadhiReflected,
            onChanged: (v) => _guard(context, () => n.patch({'samadhiReflected': v})),
          ),
          TextButton.icon(onPressed: () => showJournalEditor(context, ref, limb: Limb.samadhi), icon: const Icon(Icons.edit_note), label: Text(l.writeAboutIt)),
        ]),
    };
    return Card(
      child: ExpansionTile(
        shape: const Border(),
        title: Text(info.name.pick(lang)),
        subtitle: Column(crossAxisAlignment: .start, children: [
          Text('${info.sanskrit}  ·  $unit', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: progress),
        ]),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (info.summary != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(info.summary!.pick(lang))),
          body,
        ],
      ),
    );
  }
}

/// Count-down timer for pratyahara / dharana / dhyana / asana; saves the time practised.
Future<void> showLimbTimer(BuildContext context, WidgetRef ref, LimbInfo info) async {
  final lang = ref.read(settingsProvider).languageCode;
  final seconds = await showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _TimerSheet(title: info.name.pick(lang)),
  );
  if (seconds != null && seconds > 0 && context.mounted) {
    await _guard(context, () => ref.read(ashtangaDayProvider.notifier).addTimer(info.limb, seconds), ok: context.l10n.timerSaved);
  }
}

class _TimerSheet extends StatefulWidget {
  const _TimerSheet({required this.title});
  final String title;
  @override
  State<_TimerSheet> createState() => _TimerSheetState();
}

class _TimerSheetState extends State<_TimerSheet> {
  int _minutes = 10;
  final _watch = Stopwatch();
  Timer? _tick;

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  void _start() {
    _watch.start();
    _tick = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!mounted) return;
      if (_watch.elapsed.inSeconds >= _minutes * 60) {
        _stop();
      } else {
        setState(() {});
      }
    });
    setState(() {});
  }

  void _stop() {
    _watch.stop();
    _tick?.cancel();
    Navigator.pop(context, _watch.elapsed.inSeconds.clamp(0, _minutes * 60));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final remaining = Duration(seconds: _minutes * 60) - _watch.elapsed;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: .min, children: [
          Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          if (!_watch.isRunning) ...[
            Wrap(spacing: 8, children: [
              for (final m in const [5, 10, 15, 20, 30]) ChoiceChip(label: Text(l.timerMinutes(m)), selected: _minutes == m, onSelected: (_) => setState(() => _minutes = m)),
            ]),
            const SizedBox(height: 16),
            FilledButton.icon(onPressed: _start, icon: const Icon(Icons.play_arrow), label: Text(l.startTimer)),
          ] else ...[
            Semantics(liveRegion: true, child: Text(formatDuration(remaining.isNegative ? Duration.zero : remaining), style: Theme.of(context).textTheme.displayMedium)),
            const SizedBox(height: 16),
            FilledButton.icon(onPressed: _stop, icon: const Icon(Icons.stop), label: Text(l.stopTimer)),
          ],
        ]),
      ),
    );
  }
}

class _RadarCard extends ConsumerStatefulWidget {
  const _RadarCard();
  @override
  ConsumerState<_RadarCard> createState() => _RadarCardState();
}

class _RadarCardState extends ConsumerState<_RadarCard> {
  String _period = 'week';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final radar = ref.watch(radarProvider(_period)).value;
    final ls = ref.watch(limbsProvider).value?.limbs ?? const <LimbInfo>[];
    final lang = ref.watch(settingsProvider).languageCode;
    final names = {for (final i in ls) i.limb: i.name.pick(lang)};
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: .stretch, children: [
          Row(children: [
            Expanded(child: Text(l.balance, style: Theme.of(context).textTheme.titleMedium)),
            SegmentedButton<String>(
              segments: [ButtonSegment(value: 'week', label: Text(l.week)), ButtonSegment(value: 'month', label: Text(l.month))],
              selected: {_period},
              onSelectionChanged: (s) => setState(() => _period = s.first),
            ),
          ]),
          const SizedBox(height: 12),
          if (radar == null || radar.scores.isEmpty)
            const SizedBox(height: 240, child: Center(child: CircularProgressIndicator()))
          else
            Semantics(
              label: radar.scores.map((s) => '${names[s.limb] ?? s.limb.name} ${(s.score * 100).round()}%').join(', '),
              child: AspectRatio(
                aspectRatio: 1,
                child: CustomPaint(
                  painter: RadarPainter(
                    scores: [for (final s in radar.scores) s.score],
                    previous: radar.previous?.map((s) => s.score).toList(),
                    labels: [for (final s in radar.scores) names[s.limb] ?? s.limb.name],
                    color: cs.primary,
                    grid: cs.outlineVariant,
                    previousColor: cs.outline,
                    textStyle: Theme.of(context).textTheme.labelSmall!.copyWith(color: cs.onSurface),
                  ),
                ),
              ),
            ),
          if (radar?.previous != null)
            Row(mainAxisAlignment: .center, children: [Icon(Icons.circle_outlined, size: 12, color: cs.outline), const SizedBox(width: 4), Text(l.previousPeriod)]),
        ]),
      ),
    );
  }
}

class RadarPainter extends CustomPainter {
  RadarPainter({required this.scores, required this.labels, required this.color, required this.grid, required this.previousColor, required this.textStyle, this.previous});
  final List<double> scores;
  final List<double>? previous;
  final List<String> labels;
  final Color color, grid, previousColor;
  final TextStyle textStyle;

  Path _path(List<double> s, double r, Offset c) {
    final pts = radarPoints(s, r, cx: c.dx, cy: c.dy);
    final p = Path();
    for (var i = 0; i < pts.length; i++) {
      i == 0 ? p.moveTo(pts[i].x, pts[i].y) : p.lineTo(pts[i].x, pts[i].y);
    }
    return p..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 36;
    final n = scores.length;
    final gridPaint = Paint()
      ..color = grid
      ..style = PaintingStyle.stroke;
    for (final f in const [0.25, 0.5, 0.75, 1.0]) {
      canvas.drawPath(_path(List.filled(n, f), r, c), gridPaint);
    }
    final spokes = radarPoints(List.filled(n, 1.0), r, cx: c.dx, cy: c.dy);
    for (final p in spokes) {
      canvas.drawLine(c, Offset(p.x, p.y), gridPaint);
    }
    if (previous != null && previous!.length == n) {
      canvas.drawPath(_path(previous!, r, c), Paint()
        ..color = previousColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5);
    }
    final shape = _path(scores, r, c);
    canvas.drawPath(shape, Paint()..color = color.withValues(alpha: 0.25));
    canvas.drawPath(shape, Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2);
    final labelPts = radarPoints(List.filled(n, 1.0), r + 20, cx: c.dx, cy: c.dy);
    for (var i = 0; i < n && i < labels.length; i++) {
      final tp = TextPainter(text: TextSpan(text: labels[i], style: textStyle), textDirection: TextDirection.ltr, maxLines: 1, ellipsis: '…')..layout(maxWidth: 80);
      tp.paint(canvas, Offset(labelPts[i].x - tp.width / 2, labelPts[i].y - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(RadarPainter old) => old.scores != scores || old.previous != previous || old.color != color;
}

/// Bottom-sheet editor for a journal entry (new or existing).
Future<void> showJournalEditor(BuildContext context, WidgetRef ref, {JournalEntry? entry, Limb? limb, String? promptId, String? hint}) async {
  final l = context.l10n;
  final result = await showModalBottomSheet<({String title, String body})>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _JournalEditor(entry: entry, hint: hint),
  );
  if (result != null && context.mounted) {
    final n = ref.read(journalProvider(null).notifier);
    await _guard(context, () => n.save(id: entry?.id, body: result.body, title: result.title, limb: entry?.limb ?? limb, promptId: entry?.promptId ?? promptId), ok: l.saved);
  }
}

class _JournalEditor extends StatefulWidget {
  const _JournalEditor({this.entry, this.hint});
  final JournalEntry? entry;
  final String? hint;
  @override
  State<_JournalEditor> createState() => _JournalEditorState();
}

class _JournalEditorState extends State<_JournalEditor> {
  late final _title = TextEditingController(text: widget.entry?.title);
  late final _body = TextEditingController(text: widget.entry?.body);

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: .min, crossAxisAlignment: .stretch, children: [
            Text(widget.entry == null ? l.newEntry : l.journal, style: Theme.of(context).textTheme.titleLarge),
            if (widget.hint != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(widget.hint!, style: const TextStyle(fontStyle: FontStyle.italic))),
            const SizedBox(height: 12),
            TextField(controller: _title, maxLength: 200, decoration: InputDecoration(labelText: l.entryTitle)),
            TextField(controller: _body, minLines: 4, maxLines: 10, maxLength: 10000, autofocus: true, decoration: InputDecoration(hintText: l.entryBody)),
            const SizedBox(height: 8),
            Text(l.journalPrivate, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () {
                if (_body.text.trim().isEmpty) return;
                Navigator.pop(context, (title: _title.text, body: _body.text));
              },
              child: Text(l.save),
            ),
          ]),
        ),
      ),
    );
  }
}

/// /ashtanga/journal — private entries, filter by limb, edit, delete.
class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});
  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  Limb? _limb;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (ref.watch(authProvider) is! SignedIn) return Scaffold(appBar: AppBar(title: Text(l.journal)), body: const _SignInGate(next: '/ashtanga/journal'));
    final lang = ref.watch(settingsProvider).languageCode;
    final names = {for (final i in ref.watch(limbsProvider).value?.limbs ?? const <LimbInfo>[]) i.limb: i.name.pick(lang)};
    final journal = ref.watch(journalProvider(_limb));
    return Scaffold(
      appBar: AppBar(title: Text(l.journal)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await showJournalEditor(context, ref, limb: _limb);
          ref.invalidate(journalProvider(_limb));
        },
        icon: const Icon(Icons.add),
        label: Text(l.newEntry),
      ),
      body: Column(children: [
        SizedBox(
          height: 56,
          child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), children: [
            Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(label: Text(l.allLimbs), selected: _limb == null, onSelected: (_) => setState(() => _limb = null))),
            for (final limb in Limb.values)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(label: Text(names[limb] ?? limb.name), selected: _limb == limb, onSelected: (_) => setState(() => _limb = limb)),
              ),
          ]),
        ),
        Expanded(
          child: switch (journal) {
            AsyncData(:final value) when value.items.isEmpty => Center(child: Text(l.emptyList)),
            AsyncData(:final value) => ListView.builder(
                padding: const EdgeInsets.only(bottom: 88),
                itemCount: value.items.length + (value.cursor != null ? 1 : 0),
                itemBuilder: (c, i) {
                  if (i == value.items.length) {
                    return Center(child: TextButton(onPressed: () => ref.read(journalProvider(_limb).notifier).loadMore(), child: Text(l.loadMore)));
                  }
                  final e = value.items[i];
                  return ContentWidth(
                    child: Card(
                      child: ListTile(
                        title: Text(e.title ?? e.body, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text([e.date, if (e.limb != null) names[e.limb] ?? e.limb!.name, if (e.title != null) e.body].join(' · '), maxLines: 3, overflow: TextOverflow.ellipsis),
                        onTap: () async {
                          await showJournalEditor(context, ref, entry: e);
                          ref.invalidate(journalProvider(_limb));
                        },
                        trailing: IconButton(
                          tooltip: l.delete,
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _guard(context, () => ref.read(journalProvider(_limb).notifier).remove(e.id)),
                        ),
                      ),
                    ),
                  );
                },
              ),
            AsyncError(:final error) => Center(child: Text(errorMessage(context, error))),
            _ => Center(child: CircularProgressIndicator(semanticsLabel: l.loading)),
          },
        ),
      ]),
    );
  }
}
