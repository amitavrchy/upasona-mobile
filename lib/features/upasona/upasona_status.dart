import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../core/settings/settings.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import 'upasona_data.dart';
import 'upasona_models.dart';
import 'upasona_widgets.dart';

/// Where the day stands, for the Today card and the home-screen widget.
sealed class UpasonaPhase {
  const UpasonaPhase();
}

/// [slot] starts at [at].
class PhaseUpcoming extends UpasonaPhase {
  const PhaseUpcoming(this.slot, this.at);
  final Slot slot;
  final DateTime at;
}

/// [slot]'s window is open until [endsAt].
class PhaseOpen extends UpasonaPhase {
  const PhaseOpen(this.slot, this.endsAt);
  final Slot slot;
  final DateTime endsAt;
}

/// Nothing left today. [allDone] when every scheduled slot was completed or skipped.
/// [next] is the first slot of a later day, when known.
class PhaseDayOver extends UpasonaPhase {
  const PhaseDayOver({required this.allDone, this.next});
  final bool allDone;
  final ({Slot slot, DateTime at})? next;
}

/// No upasona is scheduled today.
class PhaseNoSchedule extends UpasonaPhase {
  const PhaseNoSchedule({this.next});
  final ({Slot slot, DateTime at})? next;
}

/// A slot counts as done once it is logged (completed or skipped).
bool slotDone(TodaySlot s) => s.log != null || s.state == SlotState.completed || s.state == SlotState.skipped;

/// The current phase from today's slots, recomputed live (the server's slot states go stale).
UpasonaPhase upasonaPhase(UpasonaToday today, DateTime now, {({Slot slot, DateTime at})? next}) {
  final scheduled = [for (final s in today.slots) if (s.schedule != null && s.state != SlotState.disabled) s];
  if (scheduled.isEmpty) return PhaseNoSchedule(next: next);
  for (final s in scheduled) {
    if (slotDone(s)) continue;
    final start = s.schedule!.startsAt;
    final end = start.add(Duration(minutes: s.schedule!.windowMinutes));
    if (now.isBefore(start)) return PhaseUpcoming(s.slot, start);
    if (!now.isAfter(end)) return PhaseOpen(s.slot, end);
  }
  return PhaseDayOver(allDone: scheduled.every(slotDone), next: next);
}

/// The first scheduled slot after today, from the next two days of the schedule.
final upasonaNextDayProvider = FutureProvider.family<({Slot slot, DateTime at})?, String>((ref, today) async {
  ref.watch(authProvider.select((a) => a is SignedIn));
  ref.watch(settingsProvider.select((s) => s.regionId));
  for (final day in (await fetchUpasonaSchedule(ref.read)).data.days) {
    if (day.date.compareTo(today) <= 0) continue;
    for (final slot in Slot.values) {
      final e = day.entries[slot];
      if (e != null) return (slot: slot, at: e.startsAt);
    }
  }
  return null;
});

/// "2:05:09" / "45:09".
String countdownText(Duration d) {
  if (d.isNegative) d = Duration.zero;
  final h = d.inHours, m = d.inMinutes.remainder(60), s = d.inSeconds.remainder(60);
  String two(int v) => v.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}

/// Minute-level wording for screen readers ("2 h 5 min"), so they are not read every second.
String countdownSpoken(AppLocalizations l, Duration d) {
  if (d.isNegative) d = Duration.zero;
  final mins = (d.inSeconds / 60).ceil();
  return l.hoursMinutes(mins ~/ 60, mins % 60);
}

/// "Sunrise 6:38 AM · 30 min before", or only the sunrise when the session starts with it.
String sunLine(AppLocalizations l, String lang, SunTime s) => [
      '${s.sunrise ? l.sunrise : l.sunset} ${DateFormat.jm(lang).format(s.at.toLocal())}',
      if (s.offsetMinutes < 0) l.alarmBefore(-s.offsetMinutes),
      if (s.offsetMinutes > 0) l.alarmAfter(s.offsetMinutes),
    ].join(' · ');

/// Top of Today: the next or open upasona with a live countdown, and whether each slot is done.
class UpasonaStatusCard extends ConsumerStatefulWidget {
  const UpasonaStatusCard({super.key, this.now});

  /// Injectable for tests; defaults to [clock] (fakeable with `withClock`).
  final DateTime Function()? now;

  @override
  ConsumerState<UpasonaStatusCard> createState() => _UpasonaStatusCardState();
}

class _UpasonaStatusCardState extends ConsumerState<UpasonaStatusCard> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(upasonaTodayProvider).value;
    if (today == null) return const SizedBox.shrink();
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final now = (widget.now ?? clock.now)();
    final first = upasonaPhase(today, now);
    // Only ask for later days once today has nothing left.
    final next = first is PhaseDayOver || first is PhaseNoSchedule ? ref.watch(upasonaNextDayProvider(today.date)).value : null;
    final phase = next == null ? first : upasonaPhase(today, now, next: next);

    final (String headline, DateTime? target, bool open) = switch (phase) {
      PhaseUpcoming(:final slot, :final at) => (l.statusStartsIn(slotTitle(l, slot)), at, false),
      PhaseOpen(:final slot, :final endsAt) => (l.statusEndsIn(slotTitle(l, slot)), endsAt, true),
      PhaseDayOver(:final allDone, :final next) => (
          allDone ? l.statusAllDone : l.statusDayOver,
          next?.at,
          false,
        ),
      PhaseNoSchedule(:final next) => (l.statusNoSchedule, next?.at, false),
    };
    final nextLine = switch (phase) {
      PhaseDayOver(:final next?) || PhaseNoSchedule(:final next?) => l.statusNextAt(slotTitle(l, next.slot), DateFormat.E(lang).add_jm().format(next.at.toLocal())),
      PhaseUpcoming(:final at) => DateFormat.jm(lang).format(at.toLocal()),
      _ => null,
    };
    final current = switch (phase) { PhaseUpcoming(:final slot) || PhaseOpen(:final slot) => slot, _ => null };
    final sun = today.slots.where((s) => s.slot == current).firstOrNull?.schedule?.sun;
    final left = target?.difference(now);
    final scheduled = [for (final s in today.slots) if (s.schedule != null) s];
    final doneCount = scheduled.where(slotDone).length;
    final (bg, fg) = open ? (cs.tertiaryContainer, cs.onTertiaryContainer) : (cs.secondaryContainer, cs.onSecondaryContainer);

    return Card(
      key: const Key('upasona-status'),
      color: bg,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/upasona'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: .start, children: [
            Row(children: [
              Icon(Icons.self_improvement, color: fg),
              const SizedBox(width: 8),
              Expanded(child: Text(l.upasonaStatusTitle, style: t.labelLarge?.copyWith(color: fg))),
              if (scheduled.isNotEmpty) Text(l.statusDoneCount(doneCount, scheduled.length), style: t.labelLarge?.copyWith(color: fg)),
            ]),
            const SizedBox(height: 8),
            Text(headline, style: t.titleMedium?.copyWith(color: fg)),
            if (left != null)
              Semantics(
                label: countdownSpoken(l, left),
                excludeSemantics: true,
                child: Text(countdownText(left), key: const Key('upasona-countdown'), style: t.displaySmall?.copyWith(color: fg, fontFeatures: const [FontFeature.tabularFigures()])),
              ),
            if (nextLine != null) Text(nextLine, style: t.bodyMedium?.copyWith(color: fg)),
            if (sun != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(children: [
                  Icon(sun.sunrise ? Icons.wb_twilight : Icons.nights_stay_outlined, size: 18, color: fg),
                  const SizedBox(width: 6),
                  Expanded(child: Text(sunLine(l, lang, sun), style: t.bodyMedium?.copyWith(color: fg))),
                ]),
              ),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
              for (final s in today.slots) _SlotDot(slot: s, now: now, fg: fg),
              if (phase case PhaseOpen(:final slot) when !today.guest)
                FilledButton.icon(onPressed: () => context.push('/upasona/session/${slot.name}'), icon: const Icon(Icons.play_arrow), label: Text(l.begin)),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _SlotDot extends StatelessWidget {
  const _SlotDot({required this.slot, required this.now, required this.fg});
  final TodaySlot slot;
  final DateTime now;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final e = slot.schedule;
    final missed = !slotDone(slot) && e != null && now.isAfter(e.startsAt.add(Duration(minutes: e.windowMinutes)));
    final (IconData icon, String state) = switch (slot) {
      _ when slot.log?.status == 'skipped' || slot.state == SlotState.skipped => (Icons.remove_circle_outline, l.stateSkipped),
      _ when slotDone(slot) => (Icons.check_circle, l.statusDone),
      _ when e == null => (Icons.circle_outlined, l.stateNone),
      _ when missed => (Icons.cancel_outlined, l.stateMissed),
      _ => (Icons.radio_button_unchecked, l.statusPending),
    };
    return Chip(
      avatar: Icon(icon, size: 18, color: fg),
      label: Text('${slotTitle(l, slot.slot)} · $state'),
      side: BorderSide(color: fg.withValues(alpha: 0.4)),
      backgroundColor: Colors.transparent,
      labelStyle: TextStyle(color: fg),
    );
  }
}
