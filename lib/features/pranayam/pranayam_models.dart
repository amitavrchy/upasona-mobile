import '../../data/models/localized.dart';

enum Level { beginner, intermediate, advanced }

enum Phase { inhale, holdIn, exhale, holdOut, stroke, rest }

LocalizedText? _lt(Object? v) => v == null ? null : LocalizedText.fromJson(v);
Map<String, dynamic> _m(Object? v) => (v as Map).cast<String, dynamic>();

class LevelConfig {
  const LevelConfig({required this.level, this.inhale = 0, this.holdIn = 0, this.exhale = 0, this.holdOut = 0, this.rounds = 5, this.restSeconds = 0, this.strokesPerRound});
  final Level level;
  final int inhale, holdIn, exhale, holdOut, rounds, restSeconds;
  final int? strokesPerRound;

  int of(Phase p) => switch (p) { Phase.inhale => inhale, Phase.holdIn => holdIn, Phase.exhale => exhale, Phase.holdOut => holdOut, _ => 0 };

  factory LevelConfig.fromJson(Map<String, dynamic> j) {
    int n(String k) => (j[k] as num?)?.toInt() ?? 0;
    return LevelConfig(
      level: Level.values.where((l) => l.name == j['level']).firstOrNull ?? Level.beginner,
      inhale: n('inhale'),
      holdIn: n('holdIn'),
      exhale: n('exhale'),
      holdOut: n('holdOut'),
      rounds: n('rounds') == 0 ? 5 : n('rounds'),
      restSeconds: n('restSeconds'),
      strokesPerRound: (j['strokesPerRound'] as num?)?.toInt(),
    );
  }
}

class PranayamType {
  const PranayamType({
    required this.id,
    required this.slug,
    required this.name,
    required this.levels,
    this.summary,
    this.instructions,
    this.benefits,
    this.safetyNotes,
    this.contraindications,
    this.strongWarning = false,
    this.rapid = false,
    this.voiceCues = const {},
    this.attribution,
  });
  final String id;
  final String slug;
  final LocalizedText name;
  final LocalizedText? summary, instructions, benefits, safetyNotes, contraindications;
  final bool strongWarning;
  final bool rapid;
  final List<LevelConfig> levels;
  final Map<String, LocalizedText> voiceCues;
  final String? attribution;

  /// Acknowledgement subjects needed before practising (general + this type if strong).
  List<String> get requiredAcks => ['general', if (strongWarning) id];

  factory PranayamType.fromJson(Map<String, dynamic> j) => PranayamType(
        id: j['id'] as String,
        slug: j['slug'] as String,
        name: LocalizedText.fromJson(j['name']),
        summary: _lt(j['summary']),
        instructions: _lt(j['instructions']),
        benefits: _lt(j['benefits']),
        safetyNotes: _lt(j['safetyNotes']),
        contraindications: _lt(j['contraindications']),
        strongWarning: j['warningLevel'] == 'strong',
        rapid: j['technique'] == 'rapid',
        levels: [for (final l in j['levels'] as List? ?? const []) LevelConfig.fromJson(_m(l))],
        voiceCues: {for (final e in _m(j['voiceCues'] ?? {}).entries) e.key: LocalizedText.fromJson(e.value)},
        attribution: j['attribution'] as String?,
      );
}

class PranayamSessionLog {
  const PranayamSessionLog({required this.id, required this.typeSlug, required this.level, required this.rounds, required this.durationSeconds, required this.startedAt});
  final String id;
  final String typeSlug;
  final Level level;
  final int rounds;
  final int durationSeconds;
  final DateTime startedAt;
  factory PranayamSessionLog.fromJson(Map<String, dynamic> j) => PranayamSessionLog(
        id: j['id'] as String,
        typeSlug: j['typeSlug'] as String? ?? '',
        level: Level.values.where((l) => l.name == j['level']).firstOrNull ?? Level.beginner,
        rounds: (j['rounds'] as num?)?.toInt() ?? 0,
        durationSeconds: (j['durationSeconds'] as num?)?.toInt() ?? 0,
        startedAt: DateTime.parse(j['startedAt'] as String),
      );
}

class PranayamStats {
  const PranayamStats({this.currentStreak = 0, this.totalSessions = 0, this.totalMinutes = 0, this.daysPracticed = 0});
  final int currentStreak, totalSessions, totalMinutes, daysPracticed;
  factory PranayamStats.fromJson(Map<String, dynamic> j) {
    int n(String k) => (j[k] as num?)?.toInt() ?? 0;
    return PranayamStats(currentStreak: n('currentStreak'), totalSessions: n('totalSessions'), totalMinutes: n('totalMinutes'), daysPracticed: n('daysPracticed'));
  }
}

/// One timed step of a session.
class Step {
  const Step(this.phase, this.seconds, this.round, {this.strokes});
  final Phase phase;
  final int seconds;
  final int round;
  final int? strokes;
}

const strokeSeconds = 1;

/// The whole session as timed steps (mirrors the web client).
List<Step> buildSteps(bool rapid, LevelConfig cfg, [int? rounds]) {
  final n = rounds ?? cfg.rounds;
  final steps = <Step>[];
  for (var r = 1; r <= n; r++) {
    if (rapid) {
      final strokes = cfg.strokesPerRound ?? 20;
      steps.add(Step(Phase.stroke, strokes * strokeSeconds, r, strokes: strokes));
    } else {
      for (final p in const [Phase.inhale, Phase.holdIn, Phase.exhale, Phase.holdOut]) {
        if (cfg.of(p) > 0) steps.add(Step(p, cfg.of(p), r));
      }
    }
    if (cfg.restSeconds > 0 && r < n) steps.add(Step(Phase.rest, cfg.restSeconds, r));
  }
  return steps;
}

int totalSeconds(List<Step> steps) => steps.fold(0, (s, x) => s + x.seconds);

/// Position after [elapsed] seconds.
({int index, Step? step, double intoStep, int remaining, bool done}) stepAt(List<Step> steps, double elapsed) {
  var t = 0;
  for (var i = 0; i < steps.length; i++) {
    final s = steps[i];
    if (elapsed < t + s.seconds) return (index: i, step: s, intoStep: elapsed - t, remaining: (t + s.seconds - elapsed).ceil(), done: false);
    t += s.seconds;
  }
  return (index: steps.length, step: steps.lastOrNull, intoStep: 0, remaining: 0, done: true);
}

/// Rounds fully finished after [elapsed] seconds (a round's rest does not count).
int roundsDone(List<Step> steps, double elapsed) {
  final at = stepAt(steps, elapsed);
  if (at.done) return steps.fold(0, (m, s) => s.round > m ? s.round : m);
  final current = steps[at.index];
  final lastOfRound = steps.lastIndexWhere((s) => s.round == current.round && s.phase != Phase.rest);
  return at.index > lastOfRound ? current.round : current.round - 1;
}

/// Circle scale for the animation (inhale grows, exhale shrinks, holds keep size).
double scaleFor(Phase? p) => switch (p) { Phase.inhale || Phase.holdIn => 1.0, Phase.stroke => 0.8, _ => 0.6 };
