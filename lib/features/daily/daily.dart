import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/app.dart';
import '../../core/audio/audio_handler.dart';
import '../../core/audio/audio_providers.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/error_text.dart';
import '../../core/widgets/vedic.dart';
import '../../core/tts/tts.dart';
import '../../data/providers.dart';
import '../../data/models/localized.dart';

class DailyMantra {
  const DailyMantra({required this.id, required this.sanskrit, this.title, this.transliteration, this.meaning, this.audioUrl, this.attribution});
  final String id, sanskrit;
  final LocalizedText? title, transliteration, meaning;
  final String? audioUrl, attribution;
  factory DailyMantra.fromJson(Map j) => DailyMantra(
        id: j['id'] as String,
        sanskrit: j['sanskrit'] as String? ?? '',
        title: LocalizedText.maybe(j['title']),
        transliteration: LocalizedText.maybe(j['transliteration']),
        meaning: LocalizedText.maybe(j['meaning']),
        audioUrl: j['audioUrl'] as String?,
        attribution: j['attribution'] as String? ?? j['sourceName'] as String?,
      );
}

class Motivation {
  const Motivation({required this.body, this.author});
  final LocalizedText body;
  final String? author;
  factory Motivation.fromJson(Map j) => Motivation(body: LocalizedText.fromJson(j['body']), author: j['author'] as String?);
}

class DailyEntry {
  const DailyEntry({required this.date, this.mantra, this.nightMantra, this.motivation});
  final String date;

  /// The mantra of the day (morning) and the bedtime (shayan) mantra.
  final DailyMantra? mantra, nightMantra;
  final Motivation? motivation;
  bool get isEmpty => mantra == null && nightMantra == null && motivation == null;
  factory DailyEntry.fromJson(Map j) => DailyEntry(
        date: j['date'] as String,
        mantra: j['mantra'] is Map ? DailyMantra.fromJson(j['mantra'] as Map) : null,
        nightMantra: j['nightMantra'] is Map ? DailyMantra.fromJson(j['nightMantra'] as Map) : null,
        motivation: j['motivation'] is Map ? Motivation.fromJson(j['motivation'] as Map) : null,
      );
}

/// Device-local calendar date as yyyy-mm-dd.
String localDate([DateTime? now]) => DateFormat('yyyy-MM-dd').format(now ?? DateTime.now());

/// Plain text for sharing the day's mantra and thought.
String dailyShareText(DailyEntry d, String lang, String footer) {
  final out = <String>[];
  if (d.mantra case final m?) {
    if (m.title != null) out.add(m.title!.pick(lang));
    out.add(m.sanskrit);
    if (m.transliteration != null) out.add(m.transliteration!.pick(lang));
    if (m.meaning != null) out.add(m.meaning!.pick(lang));
  }
  if (d.motivation case final m?) out.addAll(['', '${m.body.pick(lang)}${m.author != null ? ' — ${m.author}' : ''}']);
  out.addAll(['', footer]);
  return out.join('\n').trim();
}

const _cacheKey = 'daily.widget';

/// A week of entries from /daily/widget, cached in prefs so the card works offline.
final dailyFeedProvider = FutureProvider<List<DailyEntry>>((ref) async {
  final prefs = ref.watch(prefsProvider);
  List<DailyEntry> parse(Object? j) => [for (final d in (j as Map?)?['days'] as List? ?? const []) DailyEntry.fromJson(d as Map)];
  try {
    final j = await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/daily/widget');
    await prefs?.setString(_cacheKey, jsonEncode(j));
    return parse(j);
  } catch (e) {
    final cached = prefs?.getString(_cacheKey);
    if (cached != null) return parse(jsonDecode(cached));
    rethrow;
  }
});

/// Entry for a date: the cached feed first, else /daily/today?date=.
final dailyEntryProvider = FutureProvider.family<DailyEntry?, String>((ref, date) async {
  final feed = await ref.watch(dailyFeedProvider.future).catchError((_) => const <DailyEntry>[]);
  for (final d in feed) {
    if (d.date == date) return d;
  }
  final j = await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/daily/today', query: {'date': date});
  return DailyEntry.fromJson(j);
});

void _play(WidgetRef ref, DailyMantra m) =>
    ref.read(audioHandlerProvider).playTracks([AudioTrack(id: 'mantra:${m.id}', url: m.audioUrl!, title: m.sanskrit)]);

/// Home-screen card for Today: the mantra of the day with its title and meaning, and a link
/// to tonight's bedtime mantra.
class DailyMantraCard extends ConsumerWidget {
  const DailyMantraCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final async = ref.watch(dailyEntryProvider(localDate()));
    final d = async.value;
    if (d == null || d.isEmpty) {
      if (async.isLoading) return const SizedBox(height: 4, child: LinearProgressIndicator());
      return const SizedBox.shrink();
    }
    final night = DateTime.now().hour >= 18 || DateTime.now().hour < 3;
    final m = (night ? d.nightMantra : null) ?? d.mantra ?? d.nightMantra;
    final isNight = m != null && identical(m, d.nightMantra);
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    const ink = Color(0xFFFFF3DC);
    final fg = isNight ? ink : cs.onPrimaryContainer;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(isNight ? '/daily?slot=night' : '/daily'),
        child: Ink(
          decoration: BoxDecoration(
            gradient: isNight
                ? const LinearGradient(colors: [Color(0xFF3A1A10), Vedic.night], begin: Alignment.topLeft, end: Alignment.bottomRight)
                : LinearGradient(colors: [cs.primaryContainer, cs.tertiaryContainer], begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: Stack(children: [
            Positioned(right: -36, bottom: -36, width: 140, height: 140, child: Opacity(opacity: isNight ? 0.18 : 0.12, child: CustomPaint(painter: MandalaPainter(isNight ? Vedic.goldLight : cs.primary)))),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(isNight ? Icons.bedtime_outlined : Icons.wb_twilight, size: 18, color: isNight ? Vedic.goldLight : cs.primary),
                  const SizedBox(width: 6),
                  Expanded(child: Text(isNight ? l.nightMantra : l.featMantra, style: t.labelLarge?.copyWith(color: isNight ? Vedic.goldLight : cs.primary, fontWeight: FontWeight.w700))),
                  if (m?.audioUrl != null)
                    IconButton(visualDensity: VisualDensity.compact, tooltip: l.listenTarget, icon: Icon(Icons.play_circle_fill, color: isNight ? Vedic.goldLight : cs.primary), onPressed: () => _play(ref, m!)),
                ]),
                if (m != null) ...[
                  if (m.title != null) Padding(padding: const EdgeInsets.only(top: 2, bottom: 4), child: Text(m.title!.pick(lang), style: t.titleMedium?.copyWith(color: fg, fontWeight: FontWeight.w700))),
                  Text(m.sanskrit, maxLines: 2, overflow: TextOverflow.ellipsis, style: t.titleLarge?.copyWith(color: fg, height: 1.45)),
                  if (m.meaning != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(m.meaning!.pick(lang), maxLines: 2, overflow: TextOverflow.ellipsis, style: t.bodyMedium?.copyWith(color: fg.withValues(alpha: 0.85))),
                    ),
                ],
                if (d.motivation case final mo? when !isNight)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text('“${mo.body.pick(lang)}”${mo.author != null ? ' — ${mo.author}' : ''}',
                        maxLines: 3, overflow: TextOverflow.ellipsis, style: t.bodySmall?.copyWith(fontStyle: FontStyle.italic, color: fg)),
                  ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// /daily — the mantra of the day and the bedtime mantra with meaning, audio, share and day
/// navigation. [night] puts the bedtime mantra first (opened from the night push).
class DailyScreen extends ConsumerStatefulWidget {
  const DailyScreen({super.key, this.night = false});
  final bool night;
  @override
  ConsumerState<DailyScreen> createState() => _DailyScreenState();
}

class _DailyScreenState extends ConsumerState<DailyScreen> {
  int _offset = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final day = DateTime.now().add(Duration(days: _offset));
    final date = localDate(day);
    final async = ref.watch(dailyEntryProvider(date));
    final t = Theme.of(context).textTheme;
    final d = async.value;
    return Scaffold(
      appBar: AppBar(title: Text(widget.night ? l.nightMantra : l.featMantra), actions: [
        if (d != null && !d.isEmpty)
          IconButton(tooltip: l.share, icon: const Icon(Icons.share), onPressed: () => SharePlus.instance.share(ShareParams(text: dailyShareText(d, lang, '${l.featMantra} · ${l.appName}')))),
      ]),
      body: ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: [
        ContentWidth(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              IconButton(tooltip: l.previousDay, icon: const Icon(Icons.chevron_left), onPressed: _offset > -30 ? () => setState(() => _offset--) : null),
              Expanded(child: Text(DateFormat.yMMMMEEEEd(lang).format(day), textAlign: TextAlign.center, style: t.titleMedium)),
              IconButton(tooltip: l.nextDay, icon: const Icon(Icons.chevron_right), onPressed: _offset < 6 ? () => setState(() => _offset++) : null),
            ]),
            const SizedBox(height: 12),
            switch (async) {
              AsyncError(:final error) when d == null => Column(children: [
                  Text(errorMessage(context, error), textAlign: TextAlign.center),
                  TextButton(onPressed: () => ref.invalidate(dailyEntryProvider(date)), child: Text(l.retry)),
                ]),
              _ when d == null => Center(child: CircularProgressIndicator(semanticsLabel: l.loading)),
              _ when d.isEmpty => Padding(padding: const EdgeInsets.all(24), child: Text(l.emptyList, textAlign: TextAlign.center)),
              _ => _DayBody(d: d, lang: lang, nightFirst: widget.night),
            },
          ]),
        ),
      ]),
    );
  }
}

class _DayBody extends StatelessWidget {
  const _DayBody({required this.d, required this.lang, this.nightFirst = false});
  final DailyEntry d;
  final String lang;
  final bool nightFirst;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final morning = d.mantra == null ? null : _MantraPanel(m: d.mantra!, lang: lang, label: l.morningMantra, night: false);
    final night = d.nightMantra == null ? null : _MantraPanel(m: d.nightMantra!, lang: lang, label: l.nightMantra, night: true);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      ?(nightFirst ? night : morning),
      if (d.motivation case final m?)
        Card(
          child: ListTile(
            leading: const Icon(Icons.format_quote),
            title: Text(m.body.pick(lang)),
            subtitle: m.author == null ? null : Text('— ${m.author}'),
            trailing: SpeakButton(id: 'motivation:${d.date}', text: m.body.pick(lang), lang: lang),
          ),
        ),
      ?(nightFirst ? morning : night),
    ]);
  }
}

class _MantraPanel extends ConsumerWidget {
  const _MantraPanel({required this.m, required this.lang, required this.label, required this.night});
  final DailyMantra m;
  final String lang, label;
  final bool night;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    const ink = Color(0xFFFFF3DC);
    final fg = night ? ink : cs.onSurface;
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: night ? const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF3A1A10), Vedic.night], begin: Alignment.topCenter, end: Alignment.bottomCenter)) : null,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(night ? Icons.bedtime_outlined : Icons.wb_twilight, size: 18, color: night ? Vedic.goldLight : cs.primary),
            const SizedBox(width: 6),
            Text(label, style: t.labelLarge?.copyWith(color: night ? Vedic.goldLight : cs.primary, fontWeight: FontWeight.w700)),
          ]),
          if (m.title != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(m.title!.pick(lang), textAlign: TextAlign.center, style: t.titleLarge?.copyWith(color: night ? ink : null))),
          const SizedBox(height: 12),
          SelectableText(m.sanskrit, style: t.headlineSmall?.copyWith(height: 1.6, color: fg), textAlign: TextAlign.center),
          if (m.transliteration != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(m.transliteration!.pick(lang), style: t.titleSmall?.copyWith(fontStyle: FontStyle.italic, color: fg), textAlign: TextAlign.center)),
          if (m.meaning != null) ...[
            const SizedBox(height: 14),
            Text(l.mantraMeaning, style: t.labelMedium?.copyWith(color: night ? Vedic.goldLight : cs.tertiary, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(m.meaning!.pick(lang), style: t.bodyLarge?.copyWith(color: fg, height: 1.5), textAlign: TextAlign.center),
          ],
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            SpeakButton(id: 'mantra:${m.id}', text: m.sanskrit, lang: 'sa'),
            if (m.meaning != null) SpeakButton(id: 'mantra-meaning:${m.id}', text: m.meaning!.pick(lang), lang: lang),
          ]),
          if (m.audioUrl != null) Padding(padding: const EdgeInsets.only(top: 12), child: FilledButton.tonalIcon(onPressed: () => _play(ref, m), icon: const Icon(Icons.play_arrow), label: Text(l.listenTarget))),
          if (m.attribution != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(m.attribution!, style: t.bodySmall?.copyWith(color: night ? ink.withValues(alpha: 0.7) : null))),
        ]),
      ),
    );
  }
}
