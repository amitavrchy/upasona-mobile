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
import '../../core/tts/tts.dart';
import '../../data/providers.dart';
import '../../data/models/localized.dart';

class DailyMantra {
  const DailyMantra({required this.id, required this.sanskrit, this.transliteration, this.meaning, this.audioUrl, this.attribution});
  final String id, sanskrit;
  final LocalizedText? transliteration, meaning;
  final String? audioUrl, attribution;
  factory DailyMantra.fromJson(Map j) => DailyMantra(
        id: j['id'] as String,
        sanskrit: j['sanskrit'] as String? ?? '',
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
  const DailyEntry({required this.date, this.mantra, this.motivation});
  final String date;
  final DailyMantra? mantra;
  final Motivation? motivation;
  bool get isEmpty => mantra == null && motivation == null;
  factory DailyEntry.fromJson(Map j) => DailyEntry(
        date: j['date'] as String,
        mantra: j['mantra'] is Map ? DailyMantra.fromJson(j['mantra'] as Map) : null,
        motivation: j['motivation'] is Map ? Motivation.fromJson(j['motivation'] as Map) : null,
      );
}

/// Device-local calendar date as yyyy-mm-dd.
String localDate([DateTime? now]) => DateFormat('yyyy-MM-dd').format(now ?? DateTime.now());

/// Plain text for sharing the day's mantra and thought.
String dailyShareText(DailyEntry d, String lang, String footer) {
  final out = <String>[];
  if (d.mantra case final m?) {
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

/// Home-screen-widget style card for Today.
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
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/daily'),
        child: Ink(
          decoration: BoxDecoration(gradient: LinearGradient(colors: [cs.primaryContainer, cs.tertiaryContainer], begin: Alignment.topLeft, end: Alignment.bottomRight)),
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: .start, children: [
            Row(children: [
              Icon(Icons.auto_awesome, size: 18, color: cs.onPrimaryContainer),
              const SizedBox(width: 6),
              Expanded(child: Text(l.featMantra, style: t.labelLarge?.copyWith(color: cs.onPrimaryContainer))),
              if (d.mantra?.audioUrl != null) IconButton(visualDensity: VisualDensity.compact, tooltip: l.listenTarget, icon: const Icon(Icons.play_circle), onPressed: () => _play(ref, d.mantra!)),
            ]),
            if (d.mantra case final m?) ...[
              Text(m.sanskrit, maxLines: 2, overflow: TextOverflow.ellipsis, style: t.titleLarge?.copyWith(color: cs.onPrimaryContainer)),
              if (m.meaning != null) Text(m.meaning!.pick(lang), maxLines: 2, overflow: TextOverflow.ellipsis, style: t.bodyMedium?.copyWith(color: cs.onPrimaryContainer)),
            ],
            if (d.motivation case final m?)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('“${m.body.pick(lang)}”${m.author != null ? ' — ${m.author}' : ''}',
                    maxLines: 3, overflow: TextOverflow.ellipsis, style: t.bodySmall?.copyWith(fontStyle: FontStyle.italic, color: cs.onPrimaryContainer)),
              ),
          ]),
        ),
      ),
    );
  }
}

/// /daily — full mantra and thought with audio, share and day navigation.
class DailyScreen extends ConsumerStatefulWidget {
  const DailyScreen({super.key});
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
      appBar: AppBar(title: Text(l.featMantra), actions: [
        if (d != null && !d.isEmpty)
          IconButton(tooltip: l.share, icon: const Icon(Icons.share), onPressed: () => SharePlus.instance.share(ShareParams(text: dailyShareText(d, lang, '${l.featMantra} · ${l.appName}')))),
      ]),
      body: ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: [
        ContentWidth(
          child: Column(crossAxisAlignment: .stretch, children: [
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
              _ => _DayBody(d: d, lang: lang),
            },
          ]),
        ),
      ]),
    );
  }
}

class _DayBody extends ConsumerWidget {
  const _DayBody({required this.d, required this.lang});
  final DailyEntry d;
  final String lang;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    return Column(crossAxisAlignment: .stretch, children: [
      if (d.mantra case final m?)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              SelectableText(m.sanskrit, style: t.headlineSmall?.copyWith(height: 1.6), textAlign: TextAlign.center),
              if (m.transliteration != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(m.transliteration!.pick(lang), style: t.titleSmall?.copyWith(fontStyle: FontStyle.italic), textAlign: TextAlign.center)),
              if (m.meaning != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(m.meaning!.pick(lang), style: t.bodyLarge, textAlign: TextAlign.center)),
              Row(mainAxisAlignment: .center, children: [
                SpeakButton(id: 'mantra:${m.id}', text: m.sanskrit, lang: 'sa'),
                if (m.meaning != null) SpeakButton(id: 'mantra-meaning:${m.id}', text: m.meaning!.pick(lang), lang: lang),
              ]),
              if (m.audioUrl != null) Padding(padding: const EdgeInsets.only(top: 12), child: FilledButton.tonalIcon(onPressed: () => _play(ref, m), icon: const Icon(Icons.play_arrow), label: Text(l.listenTarget))),
              if (m.attribution != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(m.attribution!, style: t.bodySmall)),
            ]),
          ),
        ),
      if (d.motivation case final m?)
        Card(
          child: ListTile(
            leading: const Icon(Icons.format_quote),
            title: Text(m.body.pick(lang)),
            subtitle: m.author == null ? null : Text('— ${m.author}'),
            trailing: SpeakButton(id: 'motivation:${d.date}', text: m.body.pick(lang), lang: lang),
          ),
        ),
    ]);
  }
}
