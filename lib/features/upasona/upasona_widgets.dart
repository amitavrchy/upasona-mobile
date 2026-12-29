import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../core/settings/settings.dart';
import '../../core/widgets/error_text.dart';
import '../../l10n/app_localizations.dart';
import '../panjika/panjika_screens.dart';
import 'upasona_data.dart';
import 'upasona_models.dart';

String slotTitle(AppLocalizations l, Slot s) => s == Slot.morning ? l.upasonaMorning : l.upasonaEvening;

AlarmTexts alarmTexts(AppLocalizations l) => (title: (s) => slotTitle(l, s), body: l.alarmBody, preTitle: l.preAlarmTitle);

bool _alarmsSynced = false;

/// Schedule this device's upasona alarms once per app run (and again after settings change).
void ensureUpasonaAlarms(BuildContext context, {bool force = false}) {
  if (_alarmsSynced && !force) return;
  _alarmsSynced = true;
  final container = ProviderScope.containerOf(context, listen: false);
  final texts = alarmTexts(context.l10n);
  unawaited(syncUpasonaAlarms(container, texts).then((_) {}, onError: (Object e) => _alarmsSynced = false));
}

/// The state chip colours follow the calendar (green done, amber now, red missed).
class SlotStateChip extends StatelessWidget {
  const SlotStateChip(this.state, {super.key});
  final SlotState state;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final (label, bg, fg) = switch (state) {
      SlotState.completed => (l.stateCompleted, cs.primaryContainer, cs.onPrimaryContainer),
      SlotState.skipped => (l.stateSkipped, cs.surfaceContainerHighest, cs.onSurfaceVariant),
      SlotState.open => (l.stateOpen, cs.tertiaryContainer, cs.onTertiaryContainer),
      SlotState.missed => (l.stateMissed, cs.errorContainer, cs.onErrorContainer),
      SlotState.upcoming => (l.stateUpcoming, cs.secondaryContainer, cs.onSecondaryContainer),
      SlotState.disabled => (l.stateDisabled, cs.surfaceContainerHighest, cs.onSurfaceVariant),
      SlotState.unscheduled => (l.stateNone, cs.surfaceContainerHighest, cs.onSurfaceVariant),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg)),
    );
  }
}

/// One slot (morning/evening): time, state, and Begin / Complete / Skip / Undo.
class SlotCard extends ConsumerWidget {
  const SlotCard({super.key, required this.slot, required this.guest});
  final TodaySlot slot;
  final bool guest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    final at = slot.alarmAt ?? slot.schedule?.startsAt;
    final time = at == null ? null : DateFormat.jm(lang).format(at.toLocal());
    final done = slot.state == SlotState.completed || slot.state == SlotState.skipped;
    final n = ref.read(upasonaTodayProvider.notifier);

    Future<void> run(Future<void> Function() fn) async {
      try {
        await fn();
      } catch (e) {
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage(context, e))));
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: .start, children: [
          Row(children: [
            Icon(slot.slot == Slot.morning ? Icons.wb_twilight : Icons.nights_stay_outlined),
            const SizedBox(width: 8),
            Expanded(child: Text(slotTitle(l, slot.slot), style: t.titleMedium)),
            SlotStateChip(slot.state),
          ]),
          if (slot.session != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(slot.session!.title.pick(lang), style: t.bodyLarge)),
          if (time != null)
            Text(slot.schedule != null ? l.windowAt(slot.schedule!.windowMinutes, time) : time, style: t.bodySmall),
          if (slot.state == SlotState.completed && (slot.log?.durationSeconds ?? 0) > 0)
            Text(l.minutesCount((slot.log!.durationSeconds / 60).round().clamp(1, 999)), style: t.bodySmall),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            if (!done)
              FilledButton.icon(onPressed: () => context.push('/upasona/session/${slot.slot.name}'), icon: const Icon(Icons.play_arrow), label: Text(l.begin)),
            if (!done && !guest) ...[
              OutlinedButton(onPressed: () => run(() => n.log(slot.slot, 'completed', sessionId: slot.session?.id)), child: Text(l.complete)),
              TextButton(
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      content: Text(l.skipConfirm),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
                        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.skipToday)),
                      ],
                    ),
                  );
                  if (ok == true) await run(() => n.log(slot.slot, 'skipped'));
                },
                child: Text(l.skipToday),
              ),
            ],
            // The steps can be read again after the slot is done.
            if (done) TextButton(onPressed: () => context.push('/upasona/session/${slot.slot.name}'), child: Text(l.featSandhya)),
            if (done && slot.log != null && !guest) TextButton.icon(onPressed: () => run(() => n.undo(slot.log!.id)), icon: const Icon(Icons.undo), label: Text(l.undo)),
            if (guest) TextButton(onPressed: () => context.push('/sign-in?next=/upasona'), child: Text(l.signInToLog)),
          ]),
        ]),
      ),
    );
  }
}

/// Both slots for today with loading / error states.
class TodaySlots extends ConsumerWidget {
  const TodaySlots({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final today = ref.watch(upasonaTodayProvider);
    return switch (today) {
      AsyncData(:final value) => Builder(builder: (context) {
          ensureUpasonaAlarms(context);
          ensurePanjikaReminders(context);
          return Column(crossAxisAlignment: .stretch, children: [for (final s in value.slots) SlotCard(slot: s, guest: value.guest)]);
        }),
      // Also while it is being retried in the background, which goes on for a while.
      AsyncValue(:final error?) => Card(
          child: Column(children: [
            ListTile(
              leading: const Icon(Icons.cloud_off),
              title: Text(errorMessage(context, error)),
              trailing: TextButton(onPressed: () => ref.invalidate(upasonaTodayProvider), child: Text(l.retry)),
            ),
            // The steps need no connection.
            ListTile(
              leading: const Icon(Icons.wb_twilight),
              title: Text(l.featSandhya),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/upasona/session/${(DateTime.now().hour < 12 ? Slot.morning : Slot.evening).name}'),
            ),
          ]),
        ),
      _ => Padding(padding: const EdgeInsets.all(24), child: Center(child: CircularProgressIndicator(semanticsLabel: l.loading))),
    };
  }
}

class StatsGrid extends ConsumerWidget {
  const StatsGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(upasonaStatsProvider).value;
    if (s == null) return const SizedBox.shrink();
    final nf = NumberFormat.decimalPattern(ref.watch(settingsProvider).languageCode);
    final items = [
      (l.currentStreak, s.currentStreak, Icons.local_fire_department_outlined),
      (l.longestStreak, s.longestStreak, Icons.emoji_events_outlined),
      (l.totalSessions, s.totalSessions, Icons.check_circle_outline),
      (l.totalMinutes, s.totalMinutes, Icons.timer_outlined),
    ];
    return Column(crossAxisAlignment: .stretch, children: [
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final (label, v, icon) in items)
          SizedBox(
            width: 160,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(crossAxisAlignment: .start, children: [
                  Icon(icon, size: 20),
                  Text(nf.format(v), style: Theme.of(context).textTheme.headlineSmall),
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                ]),
              ),
            ),
          ),
      ]),
      const SizedBox(height: 8),
      Text(l.thisMonthRate((s.monthRate * 100).round())),
      const SizedBox(height: 4),
      LinearProgressIndicator(value: s.monthRate.clamp(0, 1)),
    ]);
  }
}
