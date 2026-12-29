import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'brand.dart';

/// The golden Om (drawn from Noto Sans Devanagari).
class OmMark extends StatelessWidget {
  const OmMark({super.key, this.size = 24, this.opacity = 1});
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Opacity(
          opacity: opacity,
          child: Image.asset('assets/images/om_gold.png', width: size, height: size, filterQuality: FilterQuality.medium, errorBuilder: (_, _, _) => SizedBox(width: size, height: size)),
        ),
      );
}

/// A faint mandala: rings of petals, drawn behind headers.
class MandalaPainter extends CustomPainter {
  const MandalaPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = math.min(size.width, size.height) / 2;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (final k in [0.28, 0.52, 0.78, 0.98]) {
      canvas.drawCircle(c, r * k, line);
    }
    for (final (ring, petals, len) in [(0.52, 12, 0.22), (0.78, 24, 0.18)]) {
      for (var i = 0; i < petals; i++) {
        final a = i * 2 * math.pi / petals;
        final base = c + Offset(math.cos(a), math.sin(a)) * r * (ring - 0.02);
        final tip = c + Offset(math.cos(a), math.sin(a)) * r * (ring + len);
        final side = Offset(-math.sin(a), math.cos(a)) * r * 0.06;
        final path = Path()
          ..moveTo(base.dx, base.dy)
          ..quadraticBezierTo(base.dx + side.dx + (tip.dx - base.dx) / 2, base.dy + side.dy + (tip.dy - base.dy) / 2, tip.dx, tip.dy)
          ..quadraticBezierTo(base.dx - side.dx + (tip.dx - base.dx) / 2, base.dy - side.dy + (tip.dy - base.dy) / 2, base.dx, base.dy);
        canvas.drawPath(path, line);
      }
    }
  }

  @override
  bool shouldRepaint(MandalaPainter old) => old.color != color;
}

/// A section title with a small gold ornament, like a heading in a printed pothi.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action});
  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 20, 2, 8),
      child: LayoutBuilder(
        // The title takes what it needs, the rule the rest, so the action always ends the row.
        builder: (context, box) => Row(children: [
          Text('✦', style: TextStyle(color: cs.tertiary, fontSize: 14)),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: (box.maxWidth - (action == null ? 56 : 104)).clamp(0, double.infinity)),
            child: Semantics(header: true, child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
          ),
          const SizedBox(width: 10),
          Expanded(child: Container(height: 1, decoration: BoxDecoration(gradient: LinearGradient(colors: [cs.tertiary.withValues(alpha: 0.7), cs.tertiary.withValues(alpha: 0)])))),
          ?action,
        ]),
      ),
    );
  }
}

/// One day in a practice calendar.
enum HeatLevel { full, some, none, pending, skipped, blank }

typedef HeatDay = ({String date, HeatLevel level, String detail});

Color? heatColor(HeatLevel level, ColorScheme cs) => switch (level) {
      HeatLevel.full => Vedic.tulsi,
      HeatLevel.some => Vedic.haldi,
      HeatLevel.none => Vedic.sindoor,
      HeatLevel.skipped => cs.outline,
      HeatLevel.pending || HeatLevel.blank => null,
    };

/// A contribution grid (one column per week, Sunday on top), newest week at the right edge,
/// like the commit calendar on GitHub. Tap a day to see what it holds.
class PracticeHeatmap extends StatefulWidget {
  const PracticeHeatmap({super.key, required this.days, required this.legend, this.cell = 15, this.gap = 3});

  /// Consecutive days, oldest first.
  final List<HeatDay> days;

  /// Labels for green, yellow and red.
  final ({String full, String some, String none}) legend;
  final double cell;
  final double gap;

  @override
  State<PracticeHeatmap> createState() => _PracticeHeatmapState();
}

class _PracticeHeatmapState extends State<PracticeHeatmap> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final days = widget.days;
    if (days.isEmpty) return const SizedBox.shrink();
    final first = DateTime.parse('${days.first.date}T00:00:00Z');
    final lead = first.weekday % 7; // Sunday = 0
    final cells = <HeatDay?>[...List.filled(lead, null), ...days];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    final weeks = cells.length ~/ 7;
    final step = widget.cell + widget.gap;
    final weekday = [for (var i = 0; i < 7; i++) DateFormat.E(lang).format(DateTime.utc(2023, 1, 1 + i))];
    Widget box(HeatDay? d) {
      if (d == null) return SizedBox(width: widget.cell, height: widget.cell);
      final c = heatColor(d.level, cs);
      final pending = d.level == HeatLevel.pending;
      final label = '${DateFormat.yMMMd(lang).format(DateTime.parse(d.date))}: ${d.detail}';
      return Tooltip(
        message: label,
        triggerMode: TooltipTriggerMode.tap,
        child: Semantics(
          label: label,
          child: Container(
            width: widget.cell,
            height: widget.cell,
            decoration: BoxDecoration(
              color: c ?? cs.surfaceContainerHigh.withValues(alpha: d.level == HeatLevel.blank ? 0.5 : 1),
              borderRadius: BorderRadius.circular(3.5),
              border: pending ? Border.all(color: cs.primary, width: 1.6) : null,
            ),
          ),
        ),
      );
    }

    String? monthAt(int w) {
      for (var r = 0; r < 7; r++) {
        final d = cells[w * 7 + r];
        if (d != null && d.date.endsWith('-01')) return DateFormat.MMM(lang).format(DateTime.parse(d.date));
        if (w == 0 && d != null && r == 0) return DateFormat.MMM(lang).format(DateTime.parse(d.date));
      }
      return null;
    }

    final small = Theme.of(context).textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: EdgeInsets.only(top: 16, right: 4),
          child: Column(children: [
            for (var r = 0; r < 7; r++) SizedBox(height: step, child: r.isOdd ? Text(weekday[r], style: small) : null),
          ]),
        ),
        Expanded(
          child: SingleChildScrollView(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                height: 16,
                width: weeks * step,
                child: Stack(clipBehavior: Clip.none, children: [
                  for (var w = 0; w < weeks; w++)
                    if (monthAt(w) case final m?) Positioned(left: w * step, child: Text(m, style: small, maxLines: 1, softWrap: false)),
                ]),
              ),
              Row(children: [
                for (var w = 0; w < weeks; w++)
                  Padding(
                    padding: EdgeInsets.only(right: widget.gap),
                    child: Column(children: [for (var r = 0; r < 7; r++) Padding(padding: EdgeInsets.only(bottom: widget.gap), child: box(cells[w * 7 + r]))]),
                  ),
              ]),
            ]),
          ),
        ),
      ]),
      const SizedBox(height: 6),
      Wrap(spacing: 14, runSpacing: 4, children: [
        for (final (level, label) in [(HeatLevel.full, widget.legend.full), (HeatLevel.some, widget.legend.some), (HeatLevel.none, widget.legend.none)])
          Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 11, height: 11, decoration: BoxDecoration(color: heatColor(level, cs), borderRadius: BorderRadius.circular(3))),
            const SizedBox(width: 5),
            Text(label, style: small),
          ]),
      ]),
    ]);
  }
}

/// Whether to open with the Om (the apps' main() turn it on; tests leave it off).
final openingEnabledProvider = Provider<bool>((ref) => false);

/// The opening: the Daily Vedic Life mark rises in the dawn glow with a line of blessing, then the app appears.
/// Tap to go straight in.
class OmOpening extends StatefulWidget {
  const OmOpening({super.key, required this.child, required this.blessing, required this.title, this.org = false});
  final Widget child;

  /// Show "Daily Vedic Life by Bangladesh Agniveer" (not in an organisation's own app).
  final bool org;
  final String blessing;
  final String title;

  @override
  State<OmOpening> createState() => _OmOpeningState();
}

class _OmOpeningState extends State<OmOpening> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..forward().whenComplete(_finish);
  bool _done = false;

  void _finish() {
    if (mounted && !_done) setState(() => _done = true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return widget.child;
    return Stack(children: [
      widget.child,
      Positioned.fill(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            final appear = Curves.easeOutCubic.transform((t / 0.45).clamp(0, 1));
            final leave = Curves.easeIn.transform(((t - 0.8) / 0.2).clamp(0, 1));
            final glow = 0.5 + 0.5 * math.sin(t * math.pi * 2);
            return Opacity(
              opacity: 1 - leave,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _finish,
                child: DecoratedBox(
                  decoration: const BoxDecoration(gradient: RadialGradient(center: Alignment(0, -0.16), radius: 1.1, colors: Vedic.dawn, stops: [0, 0.55, 1])),
                  child: Stack(alignment: Alignment.center, children: [
                    Positioned.fill(
                      child: Opacity(opacity: 0.18 * appear, child: Transform.rotate(angle: t * 0.4, child: const CustomPaint(painter: MandalaPainter(Vedic.goldLight)))),
                    ),
                    Column(mainAxisSize: MainAxisSize.min, children: [
                      Transform.scale(
                        scale: 0.82 + 0.18 * appear,
                        child: Opacity(
                          opacity: appear,
                          child: DecoratedBox(
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(33), boxShadow: [BoxShadow(color: Vedic.goldLight.withValues(alpha: 0.25 + 0.2 * glow), blurRadius: 60, spreadRadius: 8)]),
                            child: const BrandLogo(size: 150),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Opacity(
                        opacity: Curves.easeOut.transform(((t - 0.3) / 0.3).clamp(0, 1)),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Column(children: [
                            Text(widget.title, style: const TextStyle(color: Vedic.goldLight, fontSize: 26, fontWeight: FontWeight.w600, letterSpacing: 1.2, decoration: TextDecoration.none)),
                            const SizedBox(height: 10),
                            Text(widget.blessing, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFFCE9C8), fontSize: 16, height: 1.5, decoration: TextDecoration.none)),
                            if (widget.org) ...[const SizedBox(height: 32), const OrgMark(color: Color(0xFFFCE9C8))],
                          ]),
                        ),
                      ),
                    ]),
                  ]),
                ),
              ),
            );
          },
        ),
      ),
    ]);
  }
}
