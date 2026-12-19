import '../../data/models/localized.dart';

LocalizedText? _lt(Object? v) => v == null ? null : LocalizedText.fromJson(v);
Map<String, dynamic> _m(Object? v) => (v as Map).cast<String, dynamic>();
int _i(Object? v) => (v as num?)?.toInt() ?? 0;

class Course {
  const Course({required this.id, required this.slug, required this.title, this.description, this.level = 1, this.lessons = 0, this.subject = 'sanskrit'});
  final String id, slug;

  /// 'sanskrit' or 'hindi'.
  final String subject;
  final LocalizedText title;
  final LocalizedText? description;
  final int level, lessons;
  factory Course.fromJson(Map<String, dynamic> j) =>
      Course(id: j['id'] as String, slug: j['slug'] as String, title: LocalizedText.fromJson(j['title']), description: _lt(j['description']), level: _i(j['level']), lessons: _i(j['lessons']), subject: j['subject'] as String? ?? 'sanskrit');
}

class LessonRef {
  const LessonRef(this.id, this.title, this.xp);
  final String id;
  final LocalizedText title;
  final int xp;
}

class TestRef {
  const TestRef(this.id, this.title, this.passingScore, this.certificate);
  final String id;
  final LocalizedText title;
  final int passingScore;
  final bool certificate;
}

class CourseDetail {
  const CourseDetail(this.course, this.units, this.tests);
  final Course course;
  final List<({LocalizedText title, List<LessonRef> lessons})> units;
  final List<TestRef> tests;
  factory CourseDetail.fromJson(Map<String, dynamic> j) => CourseDetail(
        Course.fromJson(j),
        [
          for (final u in j['units'] as List? ?? const [])
            (
              title: LocalizedText.fromJson(_m(u)['title']),
              lessons: [for (final l in _m(u)['lessons'] as List? ?? const []) LessonRef(_m(l)['id'] as String, LocalizedText.fromJson(_m(l)['title']), _i(_m(l)['xp']))],
            ),
        ],
        [for (final t in j['tests'] as List? ?? const []) TestRef(_m(t)['id'] as String, LocalizedText.fromJson(_m(t)['title']), _i(_m(t)['passingScore']), _m(t)['certificate'] == true)],
      );
}

/// Lesson content block.
class Block {
  const Block({required this.type, this.body, this.devanagari, this.transliteration, this.meaning, this.url, this.caption});
  final String type; // text | example | audio | video | image
  final LocalizedText? body, meaning, caption;
  final String? devanagari, transliteration, url;
  factory Block.fromJson(Map<String, dynamic> j) => Block(
        type: j['type'] as String,
        body: _lt(j['body']),
        devanagari: j['devanagari'] as String?,
        transliteration: j['transliteration'] as String?,
        meaning: _lt(j['meaning']),
        url: j['url'] as String?,
        caption: _lt(j['caption']),
      );
}

enum ExerciseType { mcq, matching, fillBlank, pronunciation, flashcard }

class Exercise {
  const Exercise({required this.id, required this.type, required this.prompt, required this.data, this.xp = 0});
  final String id;
  final ExerciseType type;
  final LocalizedText prompt;
  final Map<String, dynamic> data;
  final int xp;

  factory Exercise.fromJson(Map<String, dynamic> j) => Exercise(
        id: j['id'] as String,
        type: switch (j['type']) {
          'mcq' => ExerciseType.mcq,
          'matching' => ExerciseType.matching,
          'fill_blank' => ExerciseType.fillBlank,
          'pronunciation' => ExerciseType.pronunciation,
          _ => ExerciseType.flashcard,
        },
        prompt: LocalizedText.fromJson(j['prompt'] ?? const {}),
        data: _m(j['data'] ?? {}),
        xp: _i(j['xp']),
      );

  List<LocalizedText> get options => [for (final o in data['options'] as List? ?? const []) LocalizedText.fromJson(o)];
  List<String> get left => [for (final x in data['left'] as List? ?? const []) x as String];
  List<String> get right => [for (final x in data['right'] as List? ?? const []) x as String];
  String get text => data['text'] as String? ?? '';
  int get blanks => _i(data['blanks']) == 0 ? blankParts(text).length - 1 : _i(data['blanks']);
}

class Lesson {
  const Lesson({required this.id, required this.title, required this.xp, required this.blocks, required this.exercises, this.attribution});
  final String id;
  final LocalizedText title;
  final int xp;
  final List<Block> blocks;
  final List<Exercise> exercises;
  final String? attribution;
  factory Lesson.fromJson(Map<String, dynamic> j) => Lesson(
        id: j['id'] as String,
        title: LocalizedText.fromJson(j['title']),
        xp: _i(j['xp']),
        blocks: [for (final b in j['blocks'] as List? ?? const []) Block.fromJson(_m(b))],
        exercises: [for (final e in j['exercises'] as List? ?? const []) Exercise.fromJson(_m(e))],
        attribution: j['attribution'] as String?,
      );
}

class SanskritTest {
  const SanskritTest({required this.id, required this.title, required this.passingScore, required this.exercises, this.timeLimitSeconds});
  final String id;
  final LocalizedText title;
  final int passingScore;
  final int? timeLimitSeconds;
  final List<Exercise> exercises;
  factory SanskritTest.fromJson(Map<String, dynamic> j) => SanskritTest(
        id: j['id'] as String,
        title: LocalizedText.fromJson(j['title']),
        passingScore: _i(j['passingScore']),
        timeLimitSeconds: (j['timeLimitSeconds'] as num?)?.toInt(),
        exercises: [for (final e in j['exercises'] as List? ?? const []) Exercise.fromJson(_m(e))],
      );
}

class AnswerResult {
  const AnswerResult({required this.correct, required this.score, this.explanation, this.xp = 0});
  final bool correct;
  final int score;
  final LocalizedText? explanation;
  final int xp;
  factory AnswerResult.fromJson(Map<String, dynamic> j) =>
      AnswerResult(correct: j['correct'] == true, score: _i(j['score']), explanation: _lt(j['explanation']), xp: _i(j['xp']));
}

class Certificate {
  const Certificate({required this.code, required this.title, required this.recipientName, required this.score, required this.issuedAt, this.downloadUrl});
  final String code, title, recipientName;
  final int score;
  final DateTime issuedAt;
  final String? downloadUrl;
  factory Certificate.fromJson(Map<String, dynamic> j) => Certificate(
        code: j['code'] as String,
        title: j['title'] as String? ?? '',
        recipientName: j['recipientName'] as String? ?? '',
        score: _i(j['score']),
        issuedAt: DateTime.parse(j['issuedAt'] as String),
        downloadUrl: j['downloadUrl'] as String?,
      );
}

class SrsCard {
  const SrsCard({required this.cardId, required this.front, required this.back, this.transliteration, this.audioUrl});
  final String cardId, front;
  final LocalizedText back;
  final String? transliteration, audioUrl;
  factory SrsCard.fromJson(Map<String, dynamic> j) => SrsCard(
        cardId: j['cardId'] as String,
        front: j['front'] as String? ?? '',
        back: LocalizedText.fromJson(j['back']),
        transliteration: j['transliteration'] as String?,
        audioUrl: j['audioUrl'] as String?,
      );
}

class Word {
  const Word({required this.devanagari, required this.meaning, this.transliteration, this.example, this.audioUrl});
  final String devanagari;
  final LocalizedText meaning;
  final String? transliteration, example, audioUrl;
  factory Word.fromJson(Map<String, dynamic> j) => Word(
        devanagari: j['devanagari'] as String,
        meaning: LocalizedText.fromJson(j['meaning']),
        transliteration: j['transliteration'] as String?,
        example: j['example'] as String?,
        audioUrl: j['audioUrl'] as String?,
      );
}

/// Fill-in-the-blank literal parts around each ___ .
List<String> blankParts(String text) => text.split('___');

/// Matching: choosing left→right drops any pair already using either side.
Map<String, String> pairUp(Map<String, String> pairs, String left, String right) => {
      for (final e in pairs.entries)
        if (e.key != left && e.value != right) e.key: e.value,
      left: right,
    };

/// API answer body per exercise type.
Object? answerFor(Exercise ex, Object? state) => switch (ex.type) {
      ExerciseType.mcq => {'choice': state},
      ExerciseType.matching => {
          'pairs': [for (final e in (state as Map<String, String>).entries) {'left': e.key, 'right': e.value}],
        },
      ExerciseType.fillBlank => {'answers': state},
      ExerciseType.pronunciation => {'score': state},
      ExerciseType.flashcard => {'grade': state},
    };

/// Enough input to check?
bool canCheck(Exercise ex, Object? state) {
  if (state == null) return false;
  return switch (ex.type) {
    ExerciseType.matching => (state as Map).length == ex.left.length,
    ExerciseType.fillBlank => (state as List<String>).length == ex.blanks && state.every((s) => s.trim().isNotEmpty),
    _ => true,
  };
}

/// Self-assessment scores for pronunciation.
const selfScores = [90, 70, 40];

/// Recording content types the API accepts.
const recordingTypes = ['audio/webm', 'audio/ogg', 'audio/mp4', 'audio/mpeg', 'audio/wav'];
