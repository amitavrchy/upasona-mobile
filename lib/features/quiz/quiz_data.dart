import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/localized.dart';
import '../../data/providers.dart';
import '../auth/auth_controller.dart';

LocalizedText? _lt(Object? j) => LocalizedText.maybe(j);

class QuizCategory {
  const QuizCategory(this.id, this.name);
  final String id;
  final LocalizedText name;
}

class QuizInfo {
  const QuizInfo({required this.id, required this.title, this.description, this.difficulty, this.questionCount = 0, this.timeLimitSeconds, this.date});
  final String id;
  final LocalizedText title;
  final LocalizedText? description;
  final String? difficulty, date;
  final int questionCount;
  final int? timeLimitSeconds;
  factory QuizInfo.fromJson(Map j) => QuizInfo(
        id: j['id'] as String,
        title: LocalizedText.fromJson(j['title']),
        description: _lt(j['description']),
        difficulty: j['difficulty'] as String?,
        questionCount: (j['questionCount'] as num?)?.toInt() ?? 0,
        timeLimitSeconds: (j['timeLimitSeconds'] as num?)?.toInt(),
        date: j['date'] as String?,
      );
}

class Question {
  const Question(this.id, this.text, this.options, {this.attribution});
  final String id;
  final LocalizedText text;
  final List<LocalizedText> options;
  final String? attribution;
}

class Attempt {
  const Attempt({required this.id, required this.title, this.timeLimitSeconds, required this.questions});
  final String id;
  final LocalizedText title;
  final int? timeLimitSeconds;
  final List<Question> questions;
  factory Attempt.fromJson(Map j) {
    final q = j['quiz'] as Map;
    return Attempt(
      id: j['attemptId'] as String,
      title: LocalizedText.fromJson(q['title']),
      timeLimitSeconds: (q['timeLimitSeconds'] as num?)?.toInt(),
      questions: [
        for (final x in j['questions'] as List)
          Question(
            (x as Map)['id'] as String,
            LocalizedText.fromJson(x['question']),
            [for (final o in x['options'] as List) LocalizedText.fromJson(o)],
            attribution: x['attribution'] as String? ?? x['sourceName'] as String?,
          ),
      ],
    );
  }
}

class Badge {
  const Badge({required this.id, required this.name, this.description, this.iconUrl, this.earned = true, this.awardedAt});
  final String id;
  final LocalizedText name;
  final LocalizedText? description;
  final String? iconUrl, awardedAt;
  final bool earned;
  factory Badge.fromJson(Map j) => Badge(
        id: j['id'] as String,
        name: LocalizedText.fromJson(j['name']),
        description: _lt(j['description']),
        iconUrl: j['iconUrl'] as String?,
        earned: j['earned'] as bool? ?? j['awardedAt'] != null,
        awardedAt: j['awardedAt'] as String?,
      );
}

typedef Streak = ({int current, int longest});
Streak _streak(Object? j) => (current: ((j as Map?)?['current'] as num?)?.toInt() ?? 0, longest: (j?['longest'] as num?)?.toInt() ?? 0);

class QuizResult {
  const QuizResult({required this.correct, required this.total, required this.late, required this.results, required this.xp, required this.newBadges, required this.streak});
  final int correct, total, xp;
  final bool late;
  final List<({String questionId, int? choice, int correctIndex, bool correct, LocalizedText? explanation})> results;
  final List<Badge> newBadges;
  final Streak streak;
  factory QuizResult.fromJson(Map j) => QuizResult(
        correct: (j['correct'] as num).toInt(),
        total: (j['total'] as num).toInt(),
        late: j['late'] as bool? ?? false,
        xp: (j['xp'] as num?)?.toInt() ?? 0,
        results: [
          for (final r in j['results'] as List? ?? const [])
            (
              questionId: (r as Map)['questionId'] as String,
              choice: (r['choice'] as num?)?.toInt(),
              correctIndex: (r['correctIndex'] as num).toInt(),
              correct: r['correct'] as bool? ?? false,
              explanation: _lt(r['explanation']),
            ),
        ],
        newBadges: [for (final b in j['newBadges'] as List? ?? const []) Badge.fromJson(b as Map)],
        streak: _streak(j['streak']),
      );
}

class GameProfile {
  const GameProfile({required this.xp, required this.level, required this.quizStreak, required this.sanskritStreak, required this.badges});
  final int xp, level;
  final Streak quizStreak, sanskritStreak;
  final List<Badge> badges;
  factory GameProfile.fromJson(Map j) => GameProfile(
        xp: ((j['xp'] as Map?)?['total'] as num?)?.toInt() ?? 0,
        level: (j['level'] as num?)?.toInt() ?? 1,
        quizStreak: _streak((j['streaks'] as Map?)?['quiz']),
        sanskritStreak: _streak((j['streaks'] as Map?)?['sanskrit']),
        badges: [for (final b in j['badges'] as List? ?? const []) Badge.fromJson(b as Map)],
      );
}

/// XP at the start of a level (server: level = floor(sqrt(xp / 50)) + 1).
int levelStart(int level) => 50 * (level - 1) * (level - 1);
int levelOf(int xp) => (math.sqrt(math.max(0, xp) / 50)).floor() + 1;

({int level, double ratio, int toNext}) levelProgress(int xp) {
  final level = levelOf(xp);
  final from = levelStart(level), to = levelStart(level + 1);
  return (level: level, ratio: (xp - from) / (to - from), toNext: to - xp);
}

int percent(int correct, int total) => total == 0 ? 0 : (correct * 100 / total).round();

/// Every question in order (null = skipped), for submit.
List<Map<String, dynamic>> answersPayload(List<Question> qs, Map<String, int> choices) => [for (final q in qs) {'questionId': q.id, 'choice': choices[q.id]}];

bool _in(Ref ref) => ref.watch(authProvider) is SignedIn;

final quizCategoriesProvider = FutureProvider<List<QuizCategory>>((ref) async => [
      for (final c in await ref.watch(apiClientProvider).get<List<dynamic>>('/quiz/categories')) QuizCategory((c as Map)['id'] as String, LocalizedText.fromJson(c['name'])),
    ]);

final quizTopicsProvider = FutureProvider.family<List<QuizInfo>, String?>((ref, categoryId) async => [
      for (final q in await ref.watch(apiClientProvider).get<List<dynamic>>('/quiz/topics', query: {'categoryId': ?categoryId})) QuizInfo.fromJson(q as Map),
    ]);

final dailyQuizProvider = FutureProvider<QuizInfo?>((ref) async {
  final j = await ref.watch(apiClientProvider).get<dynamic>('/quiz/daily');
  return j is Map && j['id'] != null ? QuizInfo.fromJson(j) : null;
});

final gameProfileProvider = FutureProvider<GameProfile?>((ref) async {
  if (!_in(ref)) return null;
  return GameProfile.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/me/gamification'));
});

typedef HistoryItem = ({String id, String quizId, LocalizedText title, String kind, int correct, int total, int xp, String completedAt});

final quizHistoryProvider = FutureProvider<List<HistoryItem>>((ref) async {
  if (!_in(ref)) return const [];
  return [
    for (final h in await ref.watch(apiClientProvider).get<List<dynamic>>('/quiz/history'))
      (
        id: (h as Map)['id'] as String,
        quizId: h['quizId'] as String? ?? '',
        title: LocalizedText.fromJson(h['title']),
        kind: h['kind'] as String? ?? '',
        correct: (h['correct'] as num?)?.toInt() ?? 0,
        total: (h['total'] as num?)?.toInt() ?? 0,
        xp: (h['xp'] as num?)?.toInt() ?? 0,
        completedAt: h['completedAt'] as String? ?? '',
      ),
  ];
});

typedef Board = ({List<({int rank, String name, int xp, bool isMe})> entries, ({int rank, int xp})? me});

final leaderboardProvider = FutureProvider.family<Board, (String, String)>((ref, k) async {
  final j = await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/leaderboards/${k.$1}', query: {'period': k.$2});
  final me = j['me'] as Map?;
  return (
    entries: [
      for (final e in j['entries'] as List? ?? const [])
        (rank: ((e as Map)['rank'] as num).toInt(), name: e['name'] as String? ?? '', xp: (e['xp'] as num?)?.toInt() ?? 0, isMe: e['isMe'] as bool? ?? false),
    ],
    me: me == null ? null : (rank: (me['rank'] as num).toInt(), xp: (me['xp'] as num?)?.toInt() ?? 0),
  );
});
