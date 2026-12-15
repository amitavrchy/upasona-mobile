import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../core/widgets/vedic.dart';
import '../ashtanga/ashtanga_data.dart';
import '../auth/auth_controller.dart';
import '../upasona/upasona_data.dart';
import '../upasona/upasona_models.dart';

HeatLevel upasonaLevel(DayStatus s) => switch (s) {
      DayStatus.green => HeatLevel.full,
      DayStatus.yellow => HeatLevel.some,
      DayStatus.red => HeatLevel.none,
      DayStatus.skipped => HeatLevel.skipped,
      DayStatus.pending => HeatLevel.pending,
      DayStatus.none => HeatLevel.blank,
    };

HeatLevel ashtangaLevel(String s) => switch (s) {
      'green' => HeatLevel.full,
      'yellow' => HeatLevel.some,
      'red' => HeatLevel.none,
      'pending' => HeatLevel.pending,
      _ => HeatLevel.blank,
    };

/// Days in a row up to today (or yesterday, while today is still open) that are not red.
int practiceStreak(List<HeatLevel> levels) {
  var n = 0;
  for (var i = levels.length - 1; i >= 0; i--) {
    final l = levels[i];
    if (l == HeatLevel.pending && i == levels.length - 1) continue;
    if (l == HeatLevel.full || l == HeatLevel.some) {
      n++;
    } else {
      break;
    }
  }
  return n;
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.title, required this.days, required this.legend, required this.summary, this.onOpen});
  final String title;
  final List<HeatDay> days;
  final ({String full, String some, String none}) legend;
  final String summary;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text(title, style: t.titleMedium)),
            if (onOpen != null) IconButton(visualDensity: VisualDensity.compact, tooltip: title, icon: const Icon(Icons.chevron_right), onPressed: onOpen),
          ]),
          Text(summary, style: t.bodySmall),
          const SizedBox(height: 10),
          PracticeHeatmap(days: days, legend: legend),
        ]),
      ),
    );
  }
}

class _SignInHint extends StatelessWidget {
  const _SignInHint({required this.text, required this.next});
  final String text;
  final String next;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: const Icon(Icons.auto_stories_outlined),
          title: Text(text),
          trailing: TextButton(onPressed: () => context.push('/sign-in?next=$next'), child: Text(context.l10n.signInTitle)),
        ),
      );
}

/// Upasona calendar: green both sessions, yellow one, red none.
class UpasonaRecordCard extends ConsumerWidget {
  const UpasonaRecordCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    if (ref.watch(authProvider) is! SignedIn) return _SignInHint(text: l.recordSignIn, next: '/');
    final res = ref.watch(upasonaRecordProvider);
    final days = res.value;
    if (days == null) return res.hasError ? const SizedBox.shrink() : const SizedBox(height: 160, child: Center(child: CircularProgressIndicator()));
    String detail(DayStatus s) => switch (s) {
          DayStatus.green => l.recordBoth,
          DayStatus.yellow => l.recordOne,
          DayStatus.red => l.recordNone,
          DayStatus.skipped => l.legendSkipped,
          DayStatus.pending => l.recordToday,
          DayStatus.none => '—',
        };
    final heat = [for (final d in days) (date: d.date, level: upasonaLevel(d.status), detail: detail(d.status))];
    final full = days.where((d) => d.status == DayStatus.green).length;
    return _RecordCard(
      title: l.recordUpasona,
      days: heat,
      legend: (full: l.recordBoth, some: l.recordOne, none: l.recordNone),
      summary: l.recordSummary(practiceStreak([for (final h in heat) h.level]), full),
      onOpen: () => context.push('/upasona/history'),
    );
  }
}

/// Ashtanga calendar: green a full day, yellow some limbs, red none.
class AshtangaRecordCard extends ConsumerWidget {
  const AshtangaRecordCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    if (ref.watch(authProvider) is! SignedIn) return _SignInHint(text: l.recordSignIn, next: '/ashtanga');
    final res = ref.watch(ashtangaRecordProvider);
    final r = res.value;
    if (r == null) return res.hasError ? const SizedBox.shrink() : const SizedBox(height: 160, child: Center(child: CircularProgressIndicator()));
    final heat = [
      for (final d in r.days) (date: d.date, level: ashtangaLevel(d.status), detail: d.status == 'none' ? '—' : l.recordLimbs(d.count, 8)),
    ];
    final full = r.days.where((d) => d.status == 'green').length;
    return _RecordCard(
      title: l.recordAshtanga,
      days: heat,
      legend: (full: l.recordFullDay(r.full), some: l.recordSomeLimbs, none: l.recordNone),
      summary: l.recordSummary(practiceStreak([for (final h in heat) h.level]), full),
    );
  }
}
