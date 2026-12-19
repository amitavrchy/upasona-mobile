import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/error_text.dart';
import '../../core/widgets/vedic.dart';
import '../../data/models/localized.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';

// ---------- models ----------

/// One column of the daily conduct tracker (প্রাতঃকালীন মন্ত্র, যোগাভ্যাস, সন্ধ্যোপাসনা…).
class ConductItem {
  const ConductItem({required this.key, required this.name, this.group, this.description, this.icon, this.timeOfDay = 'any'});
  final String key, timeOfDay;
  final LocalizedText name;
  final LocalizedText? group, description;
  final String? icon;
  factory ConductItem.fromJson(Map j) => ConductItem(
        key: j['key'] as String,
        name: LocalizedText.fromJson(j['name']),
        group: LocalizedText.maybe(j['groupName']),
        description: LocalizedText.maybe(j['description']),
        icon: j['icon'] as String?,
        timeOfDay: j['timeOfDay'] as String? ?? 'any',
      );

  /// Name with its group, e.g. "ব্রহ্মযজ্ঞ · সন্ধ্যোপাসনা · প্রাতঃকাল".
  String label(String lang) => name.pick(lang);
}

/// The month's outcome (server: conductSummary).
class ConductOutcome {
  const ConductOutcome({required this.month, this.daysCounted = 0, this.percent = 0, this.fullDays = 0, this.activeDays = 0, this.perItem = const {}, this.todayDone = 0, this.todayTotal = 0});
  final String month;
  final int daysCounted, percent, fullDays, activeDays, todayDone, todayTotal;
  final Map<String, int> perItem;
  factory ConductOutcome.fromJson(Map j) {
    final t = j['today'] as Map? ?? const {};
    return ConductOutcome(
      month: j['month'] as String? ?? '',
      daysCounted: (j['daysCounted'] as num?)?.toInt() ?? 0,
      percent: (j['percent'] as num?)?.toInt() ?? 0,
      fullDays: (j['fullDays'] as num?)?.toInt() ?? 0,
      activeDays: (j['activeDays'] as num?)?.toInt() ?? 0,
      perItem: {for (final e in ((j['perItem'] as Map?) ?? const {}).entries) '${e.key}': (e.value as num).toInt()},
      todayDone: (t['done'] as num?)?.toInt() ?? 0,
      todayTotal: (t['total'] as num?)?.toInt() ?? 0,
    );
  }
}

/// `GET /me/conduct/summary`: the home card.
class ConductSummary {
  const ConductSummary({required this.today, required this.items, required this.todayDone, required this.month, required this.last7, this.streak = 0, this.longest = 0});
  final String today;
  final List<ConductItem> items;
  final Set<String> todayDone;
  final ConductOutcome month;
  final List<({String date, int done, int total})> last7;
  final int streak, longest;

  int get total => items.length;
  double get todayRatio => total == 0 ? 0 : todayDone.where((k) => items.any((i) => i.key == k)).length / total;

  factory ConductSummary.fromJson(Map j) => ConductSummary(
        today: j['today'] as String,
        items: [for (final i in j['items'] as List? ?? const []) ConductItem.fromJson(i as Map)],
        todayDone: {for (final k in j['todayDone'] as List? ?? const []) '$k'},
        month: ConductOutcome.fromJson(j['month'] as Map? ?? const {}),
        last7: [
          for (final d in j['last7'] as List? ?? const [])
            (date: (d as Map)['date'] as String, done: (d['done'] as num?)?.toInt() ?? 0, total: (d['total'] as num?)?.toInt() ?? 0),
        ],
        streak: ((j['streak'] as Map?)?['current'] as num?)?.toInt() ?? 0,
        longest: ((j['streak'] as Map?)?['longest'] as num?)?.toInt() ?? 0,
      );
}

/// `GET /me/conduct?month=`: a month of ticks.
class ConductMonth {
  const ConductMonth({required this.today, required this.items, required this.days, required this.summary});
  final String today;
  final List<ConductItem> items;
  final Map<String, Set<String>> days;
  final ConductOutcome summary;
  factory ConductMonth.fromJson(Map j) => ConductMonth(
        today: j['today'] as String,
        items: [for (final i in j['items'] as List? ?? const []) ConductItem.fromJson(i as Map)],
        days: {for (final d in j['days'] as List? ?? const []) (d as Map)['date'] as String: {for (final k in d['done'] as List? ?? const []) '$k'}},
        summary: ConductOutcome.fromJson(j['summary'] as Map? ?? const {}),
      );
}

// ---------- helpers ----------

final _ymd = DateFormat('yyyy-MM-dd');
DateTime parseYmd(String s) => DateTime.parse(s);
String ymd(DateTime d) => _ymd.format(d);
String monthOf(String date) => date.substring(0, 7);
String shiftMonth(String month, int by) {
  final d = DateTime(int.parse(month.substring(0, 4)), int.parse(month.substring(5, 7)) + by);
  return DateFormat('yyyy-MM').format(d);
}

/// A day may be filled in from today back 62 days (the server's rule).
bool conductEditable(String date, String today) {
  if (date.compareTo(today) > 0) return false;
  return parseYmd(today).difference(parseYmd(date)).inDays <= 62;
}

IconData conductIcon(String? name) => switch (name) {
      'wb_twilight' => Icons.wb_twilight,
      'self_improvement' => Icons.self_improvement,
      'light_mode' => Icons.light_mode_outlined,
      'nights_stay' => Icons.nights_stay_outlined,
      'menu_book' => Icons.menu_book_outlined,
      'local_fire_department' => Icons.local_fire_department_outlined,
      'family_restroom' => Icons.family_restroom,
      'volunteer_activism' => Icons.volunteer_activism_outlined,
      'water_drop' => Icons.water_drop_outlined,
      'restaurant' => Icons.restaurant,
      'bedtime' => Icons.bedtime_outlined,
      _ => Icons.check_circle_outline,
    };

String timeOfDayLabel(AppLocalizations l, String t) => switch (t) {
      'morning' => l.trackerMorning,
      'day' => l.trackerDay,
      'evening' => l.trackerEvening,
      _ => l.trackerAnyTime,
    };

/// Colour of a day by how much was done (none → sindoor tint, some → haldi, all → tulsi).
Color conductDayColor(int done, int total, ColorScheme cs) {
  if (total == 0 || done == 0) return cs.surfaceContainerHigh;
  final r = done / total;
  if (r >= 1) return Vedic.tulsi;
  if (r >= 0.5) return Color.lerp(Vedic.haldi, Vedic.tulsi, (r - 0.5) * 2)!;
  return Color.lerp(Vedic.haldi.withValues(alpha: 0.45), Vedic.haldi, r * 2)!;
}

// ---------- providers ----------

final conductSummaryProvider = FutureProvider<ConductSummary?>((ref) async {
  if (ref.watch(authProvider) is! SignedIn) return null;
  return ConductSummary.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/me/conduct/summary'));
});

final conductMonthProvider = FutureProvider.family<ConductMonth, String>((ref, month) async {
  return ConductMonth.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/me/conduct', query: {if (month.isNotEmpty) 'month': month}));
});

// ---------- widgets ----------

/// A progress ring with a centred label.
class ProgressRing extends StatelessWidget {
  const ProgressRing({super.key, required this.value, required this.size, required this.child, this.stroke = 8, this.color, this.track});
  final double value, size, stroke;
  final Widget child;
  final Color? color, track;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0, 1)),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (_, v, c) => CustomPaint(painter: _RingPainter(v, stroke, color ?? cs.primary, track ?? cs.outlineVariant), child: c),
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.value, this.stroke, this.color, this.track);
  final double value, stroke;
  final Color color, track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    final base = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(r, 0, math.pi * 2, false, base);
    if (value <= 0) return;
    final arc = Paint()
      ..shader = SweepGradient(startAngle: -math.pi / 2, endAngle: math.pi * 1.5, colors: [Vedic.gold, color, color]).createShader(r)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    canvas.drawArc(r, -math.pi / 2, math.pi * 2 * value, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value || old.color != color || old.track != track;
}

/// A small rounded pill with an icon and text.
class StatPill extends StatelessWidget {
  const StatPill({super.key, required this.icon, required this.text, this.color});
  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final c = color ?? cs.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(99)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 15, color: c),
        const SizedBox(width: 5),
        Text(text, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: cs.onSurface, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

/// Top of the home screen: today's conduct at a glance (ring, month, streak, last 7 days).
class ConductHomeCard extends ConsumerWidget {
  const ConductHomeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final signedIn = ref.watch(authProvider) is SignedIn;
    final res = ref.watch(conductSummaryProvider);
    final s = res.value;
    if (signedIn && s == null) {
      if (res.isLoading) return const _CardShell(child: SizedBox(height: 120, child: Center(child: CircularProgressIndicator())));
      return const SizedBox.shrink();
    }
    if (s != null && s.items.isEmpty) return const SizedBox.shrink();
    final done = s?.todayDone.length ?? 0;
    final total = s?.total ?? 0;
    return _CardShell(
      onTap: () => context.push(signedIn ? '/tracker' : '/sign-in?next=/tracker'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          ProgressRing(
            value: s?.todayRatio ?? 0,
            size: 86,
            stroke: 9,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(s == null ? '—' : '${(s.todayRatio * 100).round()}%', style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: cs.primary)),
              if (s != null) Text('$done/$total', style: t.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
            ]),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.trackerTitle, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(
                s == null ? l.trackerSignIn : (total > 0 && done >= total ? l.trackerAllDone : l.trackerTodayProgress(done, total)),
                style: t.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
              if (s != null) ...[
                const SizedBox(height: 10),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  StatPill(icon: Icons.calendar_month_outlined, text: l.trackerMonthPercent(s.month.percent)),
                  StatPill(icon: Icons.local_fire_department, text: l.trackerStreak(s.streak), color: Vedic.saffron),
                ]),
              ],
            ]),
          ),
          Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
        ]),
        if (s != null && s.last7.isNotEmpty) ...[
          const SizedBox(height: 14),
          Row(children: [
            for (final d in s.last7)
              Expanded(
                child: Tooltip(
                  message: '${DateFormat.MMMEd(lang).format(parseYmd(d.date))}: ${d.done}/${d.total}',
                  child: Column(children: [
                    Container(
                      height: 26,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: conductDayColor(d.done, d.total, cs),
                        borderRadius: BorderRadius.circular(7),
                        border: d.date == s.today ? Border.all(color: cs.primary, width: 2) : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(DateFormat.E(lang).format(parseYmd(d.date)), style: t.labelSmall?.copyWith(color: d.date == s.today ? cs.primary : cs.onSurfaceVariant, fontWeight: d.date == s.today ? FontWeight.w700 : null)),
                  ]),
                ),
              ),
          ]),
        ],
      ]),
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [cs.surfaceContainerLowest, cs.primaryContainer.withValues(alpha: 0.35)]),
          ),
          padding: const EdgeInsets.fromLTRB(16, 16, 12, 14),
          child: child,
        ),
      ),
    );
  }
}

/// `/tracker`: tick today's practice (or a recent day) and see the month.
class ConductScreen extends ConsumerStatefulWidget {
  const ConductScreen({super.key, this.date});
  final String? date;
  @override
  ConsumerState<ConductScreen> createState() => _ConductScreenState();
}

class _ConductScreenState extends ConsumerState<ConductScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);
  String? _date;
  String _month = '';

  /// Ticks changed here and not yet confirmed by a reload.
  final Map<String, Set<String>> _local = {};
  final Set<String> _saving = {};

  @override
  void initState() {
    super.initState();
    _date = widget.date;
    if (_date != null) _month = monthOf(_date!);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _toggle(String date, String key, Set<String> current) async {
    final next = {...current};
    next.contains(key) ? next.remove(key) : next.add(key);
    setState(() {
      _local[date] = next;
      _saving.add(date);
    });
    try {
      await ref.read(apiClientProvider).put<dynamic>('/me/conduct/$date', body: {'done': next.toList()});
      ref.invalidate(conductSummaryProvider);
      ref.invalidate(conductMonthProvider(monthOf(date)));
      if (_month.isEmpty) ref.invalidate(conductMonthProvider(''));
    } catch (e) {
      if (!mounted) return;
      setState(() => _local[date] = current);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage(context, e))));
    } finally {
      if (mounted) setState(() => _saving.remove(date));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final res = ref.watch(conductMonthProvider(_month));
    final data = res.value;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.trackerTitle),
        bottom: TabBar(controller: _tabs, tabs: [Tab(text: l.trackerToday), Tab(text: l.trackerMonth)]),
      ),
      body: switch (res) {
        AsyncError(:final error) when data == null => Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(errorMessage(context, error), textAlign: TextAlign.center),
              TextButton(onPressed: () => ref.invalidate(conductMonthProvider(_month)), child: Text(l.retry)),
            ]),
          ),
        _ when data == null => const Center(child: CircularProgressIndicator()),
        _ => TabBarView(controller: _tabs, children: [_dayView(data), _monthView(data)]),
      },
    );
  }

  Widget _dayView(ConductMonth m) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final date = _date ?? m.today;
    final done = _local[date] ?? m.days[date] ?? const <String>{};
    final total = m.items.length;
    final count = done.where((k) => m.items.any((i) => i.key == k)).length;
    final prev = ymd(parseYmd(date).subtract(const Duration(days: 1)));
    final next = ymd(parseYmd(date).add(const Duration(days: 1)));
    void go(String d) => setState(() {
          _date = d;
          if (monthOf(d) != (_month.isEmpty ? monthOf(m.today) : _month)) _month = monthOf(d);
        });
    if (m.items.isEmpty) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l.trackerEmpty, textAlign: TextAlign.center)));
    final groups = <String, List<ConductItem>>{};
    for (final i in m.items) {
      groups.putIfAbsent(i.timeOfDay, () => []).add(i);
    }
    final order = ['morning', 'day', 'evening', 'any'].where(groups.containsKey).toList();
    final editable = conductEditable(date, m.today);
    return ListView(padding: const EdgeInsets.only(bottom: 32), children: [
      ContentWidth(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: 12),
          Row(children: [
            IconButton(tooltip: l.previousDay, icon: const Icon(Icons.chevron_left), onPressed: conductEditable(prev, m.today) ? () => go(prev) : null),
            Expanded(
              child: Column(children: [
                Text(DateFormat.yMMMMEEEEd(lang).format(parseYmd(date)), textAlign: TextAlign.center, style: t.titleMedium),
                if (date == m.today) Text(l.trackerToday, style: t.labelSmall?.copyWith(color: cs.primary)),
              ]),
            ),
            IconButton(tooltip: l.nextDay, icon: const Icon(Icons.chevron_right), onPressed: next.compareTo(m.today) <= 0 ? () => go(next) : null),
          ]),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                ProgressRing(
                  value: total == 0 ? 0 : count / total,
                  size: 64,
                  stroke: 7,
                  child: Text('$count/$total', style: t.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(count >= total ? l.trackerAllDone : l.trackerTodayProgress(count, total), style: t.titleSmall),
                ),
                if (_saving.contains(date)) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
              ]),
            ),
          ),
          if (!editable) Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.trackerPastOnly, style: t.bodySmall)),
          for (final g in order) ...[
            SectionHeader(timeOfDayLabel(l, g)),
            Card(
              margin: EdgeInsets.zero,
              child: Column(children: [
                for (final (n, i) in groups[g]!.indexed) ...[
                  if (n > 0) const Divider(height: 1, indent: 64),
                  _ItemTile(item: i, lang: lang, checked: done.contains(i.key), onTap: editable ? () => _toggle(date, i.key, done) : null),
                ],
              ]),
            ),
          ],
        ]),
      ),
    ]);
  }

  Widget _monthView(ConductMonth m) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final month = _month.isEmpty ? monthOf(m.today) : _month;
    final first = parseYmd('$month-01');
    final daysIn = DateTime(first.year, first.month + 1, 0).day;
    final lead = first.weekday % 7; // Sunday first
    final total = m.items.length;
    final s = m.summary;
    final canNext = month.compareTo(monthOf(m.today)) < 0;
    final canPrev = parseYmd(m.today).difference(first).inDays < 62;
    final dayNames = [for (var i = 0; i < 7; i++) DateFormat.E(lang).format(DateTime(2023, 1, 1 + i))];
    return ListView(padding: const EdgeInsets.only(bottom: 32), children: [
      ContentWidth(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: 12),
          Row(children: [
            IconButton(icon: const Icon(Icons.chevron_left), onPressed: canPrev ? () => setState(() => _month = shiftMonth(month, -1)) : null),
            Expanded(child: Text(DateFormat.yMMMM(lang).format(first), textAlign: TextAlign.center, style: t.titleMedium)),
            IconButton(icon: const Icon(Icons.chevron_right), onPressed: canNext ? () => setState(() => _month = shiftMonth(month, 1)) : null),
          ]),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                ProgressRing(value: s.percent / 100, size: 76, stroke: 8, child: Text('${s.percent}%', style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: cs.primary))),
                const SizedBox(width: 16),
                Expanded(
                  child: Wrap(spacing: 6, runSpacing: 6, children: [
                    StatPill(icon: Icons.verified_outlined, text: l.trackerFullDays(s.fullDays), color: Vedic.tulsi),
                    StatPill(icon: Icons.event_available_outlined, text: l.trackerDaysOf(s.activeDays, s.daysCounted)),
                  ]),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(children: [
                Row(children: [for (final d in dayNames) Expanded(child: Text(d, textAlign: TextAlign.center, style: t.labelSmall?.copyWith(color: cs.onSurfaceVariant)))]),
                const SizedBox(height: 6),
                GridView.count(
                  crossAxisCount: 7,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 5,
                  crossAxisSpacing: 5,
                  children: [
                    for (var i = 0; i < lead; i++) const SizedBox.shrink(),
                    for (var d = 1; d <= daysIn; d++)
                      Builder(builder: (_) {
                        final date = ymd(DateTime(first.year, first.month, d));
                        final done = (_local[date] ?? m.days[date] ?? const <String>{}).length;
                        final future = date.compareTo(m.today) > 0;
                        final color = future ? cs.surfaceContainerLow : conductDayColor(done, total, cs);
                        final strong = !future && total > 0 && done / total >= 0.5;
                        return Material(
                          color: color,
                          borderRadius: BorderRadius.circular(9),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(9),
                            onTap: future
                                ? null
                                : () {
                                    setState(() => _date = date);
                                    _tabs.animateTo(0);
                                  },
                            child: Container(
                              decoration: date == m.today ? BoxDecoration(borderRadius: BorderRadius.circular(9), border: Border.all(color: cs.primary, width: 2)) : null,
                              alignment: Alignment.center,
                              child: Text('$d', style: t.labelMedium?.copyWith(color: strong ? Colors.white : (future ? cs.outline : cs.onSurface), fontWeight: FontWeight.w600)),
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              ]),
            ),
          ),
          SectionHeader(l.trackerByPractice),
          Card(
            margin: EdgeInsets.zero,
            child: Column(children: [
              for (final (n, i) in m.items.indexed) ...[
                if (n > 0) const Divider(height: 1, indent: 64),
                ListTile(
                  leading: Icon(conductIcon(i.icon), color: cs.primary),
                  title: Text(i.label(lang)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        minHeight: 6,
                        value: s.daysCounted == 0 ? 0 : (s.perItem[i.key] ?? 0) / s.daysCounted,
                        backgroundColor: cs.surfaceContainerHigh,
                      ),
                    ),
                  ),
                  trailing: Text(l.trackerDaysOf(s.perItem[i.key] ?? 0, s.daysCounted), style: t.labelMedium),
                ),
              ],
            ]),
          ),
        ]),
      ),
    ]);
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item, required this.lang, required this.checked, this.onTap});
  final ConductItem item;
  final String lang;
  final bool checked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: checked ? Vedic.tulsi.withValues(alpha: 0.16) : cs.primary.withValues(alpha: 0.08),
            ),
            child: Icon(conductIcon(item.icon), size: 20, color: checked ? Vedic.tulsi : cs.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (item.group != null) Text(item.group!.pick(lang), style: t.labelSmall?.copyWith(color: cs.tertiary, fontWeight: FontWeight.w700)),
              Text(item.label(lang), style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w500, decoration: checked ? TextDecoration.lineThrough : null, decorationColor: cs.onSurfaceVariant)),
              if (item.description != null) Text(item.description!.pick(lang), style: t.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
            ]),
          ),
          Semantics(
            checked: checked,
            label: item.label(lang),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
              child: checked
                  ? const Icon(Icons.check_circle, key: ValueKey(1), color: Vedic.tulsi, size: 28)
                  : Icon(Icons.radio_button_unchecked, key: const ValueKey(0), color: onTap == null ? cs.outlineVariant : cs.outline, size: 28),
            ),
          ),
        ]),
      ),
    );
  }
}
