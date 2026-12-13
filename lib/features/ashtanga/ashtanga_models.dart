import 'dart:math' as math;

import '../../data/models/localized.dart';

enum Limb { yama, niyama, asana, pranayama, pratyahara, dharana, dhyana, samadhi }

enum Practice { checklist, duration, auto, timer, reflection }

Limb? limbOf(Object? v) => Limb.values.where((l) => l.name == v).firstOrNull;
Map<String, dynamic> _m(Object? v) => (v as Map).cast<String, dynamic>();
LocalizedText? _lt(Object? v) => v == null ? null : LocalizedText.fromJson(v);

const timerLimbs = {Limb.pratyahara, Limb.dharana, Limb.dhyana, Limb.asana};

class LimbItem {
  const LimbItem({required this.key, required this.name, this.description});
  final String key;
  final LocalizedText name;
  final LocalizedText? description;
  factory LimbItem.fromJson(Map<String, dynamic> j) => LimbItem(key: j['key'] as String, name: LocalizedText.fromJson(j['name']), description: _lt(j['description']));
}

class Prompt {
  const Prompt({required this.id, required this.limb, required this.text});
  final String id;
  final Limb limb;
  final LocalizedText text;
  factory Prompt.fromJson(Map<String, dynamic> j) => Prompt(id: j['id'] as String, limb: limbOf(j['limb']) ?? Limb.samadhi, text: LocalizedText.fromJson(j['text']));
}

class LimbInfo {
  const LimbInfo({required this.limb, required this.practice, required this.name, required this.sanskrit, this.summary, this.items = const []});
  final Limb limb;
  final Practice practice;
  final LocalizedText name;
  final String sanskrit;
  final LocalizedText? summary;
  final List<LimbItem> items;
  factory LimbInfo.fromJson(Map<String, dynamic> j) => LimbInfo(
        limb: limbOf(j['limb']) ?? Limb.yama,
        practice: Practice.values.where((p) => p.name == j['practice']).firstOrNull ?? Practice.checklist,
        name: LocalizedText.fromJson(j['name']),
        sanskrit: j['sanskrit'] as String? ?? '',
        summary: _lt(j['summary']),
        items: [for (final i in j['items'] as List? ?? const []) LimbItem.fromJson(_m(i))],
      );
}

class Targets {
  const Targets(this.minutes);
  final Map<String, int> minutes; // asanaMinutes, pranayamaMinutes, ...
  factory Targets.fromJson(Map<String, dynamic> j) => Targets({for (final e in j.entries) e.key: (e.value as num).toInt()});
  int of(Limb l) => minutes['${l.name}Minutes'] ?? 0;
}

class AshtangaDay {
  const AshtangaDay({
    required this.date,
    this.yama = const [],
    this.niyama = const [],
    this.asanaMinutes = 0,
    this.pratyaharaSeconds = 0,
    this.dharanaSeconds = 0,
    this.dhyanaSeconds = 0,
    this.samadhiReflected = false,
    this.pranayamaMinutes = 0,
  });
  final String date;
  final List<String> yama, niyama;
  final int asanaMinutes, pratyaharaSeconds, dharanaSeconds, dhyanaSeconds, pranayamaMinutes;
  final bool samadhiReflected;

  factory AshtangaDay.fromJson(Map<String, dynamic> j) {
    int n(String k) => (j[k] as num?)?.toInt() ?? 0;
    return AshtangaDay(
      date: j['date'] as String,
      yama: [for (final x in j['yama'] as List? ?? const []) x as String],
      niyama: [for (final x in j['niyama'] as List? ?? const []) x as String],
      asanaMinutes: n('asanaMinutes'),
      pratyaharaSeconds: n('pratyaharaSeconds'),
      dharanaSeconds: n('dharanaSeconds'),
      dhyanaSeconds: n('dhyanaSeconds'),
      pranayamaMinutes: n('pranayamaMinutes'),
      samadhiReflected: j['samadhiReflected'] as bool? ?? false,
    );
  }

  /// Today's amount in display units (items, minutes, or 0/1).
  int valueOf(Limb l) => switch (l) {
        Limb.yama => yama.length,
        Limb.niyama => niyama.length,
        Limb.asana => asanaMinutes,
        Limb.pranayama => pranayamaMinutes,
        Limb.samadhi => samadhiReflected ? 1 : 0,
        Limb.pratyahara => (pratyaharaSeconds / 60).round(),
        Limb.dharana => (dharanaSeconds / 60).round(),
        Limb.dhyana => (dhyanaSeconds / 60).round(),
      };
}

/// Daily target in the same units (checklists: all items; samadhi: one reflection).
int dailyTarget(Targets t, Limb l, {int itemCount = 5}) => switch (l) {
      Limb.yama || Limb.niyama => itemCount,
      Limb.samadhi => 1,
      _ => t.of(l),
    };

List<String> toggleKey(List<String> list, String key) => list.contains(key) ? [for (final k in list) if (k != key) k] : [...list, key];

class Score {
  const Score(this.limb, this.score);
  final Limb limb;
  final double score; // 0..1
}

class Radar {
  const Radar(this.scores, this.previous);
  final List<Score> scores;
  final List<Score>? previous;
  factory Radar.fromJson(Map<String, dynamic> j) {
    List<Score> parse(Object? v) => [for (final s in v as List? ?? const []) Score(limbOf(_m(s)['limb']) ?? Limb.yama, ((_m(s)['score'] as num?) ?? 0).toDouble())];
    return Radar(parse(j['scores']), j['previous'] == null ? null : parse(_m(j['previous'])['scores']));
  }
}

class LimbCounter {
  const LimbCounter(this.limb, this.streak, this.daysPractised);
  final Limb limb;
  final int streak, daysPractised;
}

class Counters {
  const Counters(this.current, this.longest, this.limbs);
  final int current, longest;
  final List<LimbCounter> limbs;
  factory Counters.fromJson(Map<String, dynamic> j) {
    final o = _m(j['overallStreak'] ?? {});
    return Counters((o['current'] as num?)?.toInt() ?? 0, (o['longest'] as num?)?.toInt() ?? 0, [
      for (final l in j['limbs'] as List? ?? const [])
        LimbCounter(limbOf(_m(l)['limb']) ?? Limb.yama, (_m(l)['streak'] as num?)?.toInt() ?? 0, (_m(l)['daysPractised'] as num?)?.toInt() ?? 0),
    ]);
  }
}

class JournalEntry {
  const JournalEntry({required this.id, required this.date, required this.body, this.limb, this.promptId, this.title, this.mood});
  final String id;
  final String date;
  final String body;
  final Limb? limb;
  final String? promptId;
  final String? title;
  final String? mood;
  factory JournalEntry.fromJson(Map<String, dynamic> j) => JournalEntry(
        id: j['id'] as String,
        date: j['date'] as String,
        body: j['body'] as String? ?? '',
        limb: limbOf(j['limb']),
        promptId: j['promptId'] as String?,
        title: j['title'] as String?,
        mood: j['mood'] as String?,
      );
}

/// Radar polygon: one spoke per score, clockwise from the top, radius = score (clamped) × r.
List<math.Point<double>> radarPoints(List<double> scores, double r, {double cx = 0, double cy = 0}) {
  final n = scores.length;
  return [
    for (var i = 0; i < n; i++)
      () {
        final a = -math.pi / 2 + 2 * math.pi * i / n;
        final v = scores[i].clamp(0.0, 1.0) * r;
        return math.Point(cx + v * math.cos(a), cy + v * math.sin(a));
      }(),
  ];
}
