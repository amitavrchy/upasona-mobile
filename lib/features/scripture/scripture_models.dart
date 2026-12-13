import '../../data/models/localized.dart';

LocalizedText? _lt(Object? v) => v == null ? null : LocalizedText.fromJson(v);
Map<String, dynamic> _m(Object? v) => (v as Map).cast<String, dynamic>();
int _i(Object? v) => (v as num?)?.toInt() ?? 0;

class ScriptureText {
  const ScriptureText({required this.id, required this.slug, required this.title, this.description, this.verseCount = 0, this.chapterCount = 0, this.attribution});
  final String id, slug;
  final LocalizedText title;
  final LocalizedText? description;
  final int verseCount, chapterCount;
  final String? attribution;
  factory ScriptureText.fromJson(Map<String, dynamic> j) => ScriptureText(
        id: j['id'] as String,
        slug: j['slug'] as String,
        title: LocalizedText.fromJson(j['title']),
        description: _lt(j['description']),
        verseCount: _i(j['verseCount']),
        chapterCount: _i(j['chapterCount']),
        attribution: j['attribution'] as String?,
      );
}

class ChapterSummary {
  const ChapterSummary({required this.number, this.title, this.verseCount = 0});
  final int number;
  final LocalizedText? title;
  final int verseCount;
  factory ChapterSummary.fromJson(Map<String, dynamic> j) => ChapterSummary(number: _i(j['number']), title: _lt(j['title']), verseCount: _i(j['verseCount']));
}

class Plan {
  const Plan({required this.id, required this.title, required this.days, this.description});
  final String id;
  final LocalizedText title;
  final LocalizedText? description;
  final int days;
  factory Plan.fromJson(Map<String, dynamic> j) => Plan(id: j['id'] as String, title: LocalizedText.fromJson(j['title']), description: _lt(j['description']), days: _i(j['days']));
}

class TextDetail {
  const TextDetail(this.text, this.chapters, this.plans);
  final ScriptureText text;
  final List<ChapterSummary> chapters;
  final List<Plan> plans;
  factory TextDetail.fromJson(Map<String, dynamic> j) => TextDetail(
        ScriptureText.fromJson(j),
        [for (final c in j['chapters'] as List? ?? const []) ChapterSummary.fromJson(_m(c))],
        [for (final p in j['plans'] as List? ?? const []) Plan.fromJson(_m(p))],
      );
}

class Commentary {
  const Commentary({required this.author, required this.body});
  final String author;
  final LocalizedText body;
  factory Commentary.fromJson(Map<String, dynamic> j) => Commentary(author: j['author'] as String? ?? '', body: LocalizedText.fromJson(j['body']));
}

class Verse {
  const Verse({
    required this.id,
    required this.textId,
    required this.chapter,
    required this.number,
    required this.devanagari,
    this.transliteration,
    this.translation,
    this.wordMeanings = const [],
    this.commentaries = const [],
    this.audioUrl,
  });
  final String id, textId;
  final int chapter, number;
  final String devanagari;
  final LocalizedText? transliteration, translation;
  final List<({String word, LocalizedText meaning})> wordMeanings;
  final List<Commentary> commentaries;
  final String? audioUrl;

  String get ref => '$chapter.$number';

  factory Verse.fromJson(Map<String, dynamic> j) => Verse(
        id: j['id'] as String,
        textId: j['textId'] as String? ?? '',
        chapter: _i(j['chapter']),
        number: _i(j['number']),
        devanagari: j['devanagari'] as String? ?? '',
        transliteration: _lt(j['transliteration']),
        translation: _lt(j['translation']),
        wordMeanings: [for (final w in j['wordMeanings'] as List? ?? const []) (word: _m(w)['word'] as String, meaning: LocalizedText.fromJson(_m(w)['meaning']))],
        commentaries: [for (final c in j['commentaries'] as List? ?? const []) Commentary.fromJson(_m(c))],
        audioUrl: j['audioUrl'] as String?,
      );
}

class Chapter {
  const Chapter({required this.textTitle, required this.number, this.title, this.summary, required this.verses});
  final LocalizedText textTitle;
  final int number;
  final LocalizedText? title, summary;
  final List<Verse> verses;
  factory Chapter.fromJson(Map<String, dynamic> j) {
    final c = _m(j['chapter']);
    return Chapter(
      textTitle: LocalizedText.fromJson(_m(j['text'])['title']),
      number: _i(c['number']),
      title: _lt(c['title']),
      summary: _lt(c['summary']),
      verses: [for (final v in j['verses'] as List) Verse.fromJson(_m(v))],
    );
  }
}

class Enrollment {
  const Enrollment({required this.id, required this.planTitle, required this.planDays, required this.status, required this.currentDay, required this.todayDone, required this.progress});
  final String id;
  final LocalizedText planTitle;
  final int planDays;
  final String status;
  final int currentDay;
  final bool todayDone;
  final double progress; // 0..1
  bool get paused => status == 'paused';
  factory Enrollment.fromJson(Map<String, dynamic> j) {
    final p = (j['progress'] as num?)?.toDouble() ?? 0;
    final plan = _m(j['plan']);
    return Enrollment(
      id: j['id'] as String,
      planTitle: LocalizedText.fromJson(plan['title']),
      planDays: _i(plan['days']),
      status: j['status'] as String? ?? 'active',
      currentDay: _i(j['currentDay']).clamp(1, 1 << 20),
      todayDone: j['todayDone'] as bool? ?? false,
      progress: p > 1 ? p / 100 : p,
    );
  }
}

class Reading {
  const Reading(this.enrollment, this.day, this.parts);
  final Enrollment enrollment;
  final int day;
  final List<({LocalizedText? title, List<Verse> verses})> parts;
  factory Reading.fromJson(Map<String, dynamic> j) => Reading(Enrollment.fromJson(_m(j['enrollment'])), _i(j['day']), [
        for (final p in j['parts'] as List) (title: _lt(_m(p)['title']), verses: [for (final v in _m(p)['verses'] as List) Verse.fromJson(_m(v))]),
      ]);
}

class BookmarkRow {
  const BookmarkRow({required this.verseId, required this.chapter, required this.number, required this.devanagari, this.translation, required this.textId});
  final String verseId, textId, devanagari;
  final int chapter, number;
  final LocalizedText? translation;
  factory BookmarkRow.fromJson(Map<String, dynamic> j) => BookmarkRow(
        verseId: j['verseId'] as String,
        textId: j['textId'] as String? ?? '',
        chapter: _i(j['chapter']),
        number: _i(j['number']),
        devanagari: j['devanagari'] as String? ?? '',
        translation: _lt(j['translation']),
      );
}

/// Sync ops to toggle a bookmark: delete every live record for the verse, else add one.
List<Map<String, dynamic>> bookmarkOps(List<Map<String, dynamic>> records, String verseId, String Function() newId) {
  final existing = records.where((r) => r['verseId'] == verseId && r['deleted'] != true).toList();
  if (existing.isNotEmpty) return [for (final r in existing) {'id': r['id'], 'verseId': verseId, 'deleted': true}];
  return [
    {'id': newId(), 'verseId': verseId},
  ];
}

/// Newest live note per verse.
Map<String, Map<String, dynamic>> notesByVerse(List<Map<String, dynamic>> notes) {
  final out = <String, Map<String, dynamic>>{};
  for (final n in notes) {
    if (n['deleted'] == true) continue;
    final v = n['verseId'] as String?;
    if (v == null) continue;
    final cur = out[v];
    if (cur == null || ((n['clientUpdatedAt'] as String?) ?? '').compareTo((cur['clientUpdatedAt'] as String?) ?? '') > 0) out[v] = n;
  }
  return out;
}
