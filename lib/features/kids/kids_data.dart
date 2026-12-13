import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/settings/settings.dart';
import '../../data/models/localized.dart';
import '../../data/providers.dart';
import '../auth/auth_controller.dart';

class StorySummary {
  const StorySummary({required this.id, required this.title, this.summary, this.coverUrl, required this.ageMin, required this.ageMax, this.readingMinutes, this.hasAudio = false});
  final String id;
  final LocalizedText title;
  final LocalizedText? summary;
  final String? coverUrl;
  final int ageMin, ageMax;
  final int? readingMinutes;
  final bool hasAudio;
  factory StorySummary.fromJson(Map j) => StorySummary(
        id: j['id'] as String,
        title: LocalizedText.fromJson(j['title']),
        summary: LocalizedText.maybe(j['summary']),
        coverUrl: j['coverUrl'] as String?,
        ageMin: (j['ageMin'] as num?)?.toInt() ?? 3,
        ageMax: (j['ageMax'] as num?)?.toInt() ?? 12,
        readingMinutes: (j['readingMinutes'] as num?)?.toInt(),
        hasAudio: j['hasAudio'] as bool? ?? false,
      );
}

class Story {
  const Story({required this.summary, required this.pages, required this.audio, this.moral, required this.quiz, this.attribution});
  final StorySummary summary;
  final List<({LocalizedText text, String? imageUrl})> pages;
  final Map<String, String?> audio;
  final LocalizedText? moral;
  final List<({int index, LocalizedText prompt, List<LocalizedText> options})> quiz;
  final String? attribution;
  factory Story.fromJson(Map j) => Story(
        summary: StorySummary.fromJson(j),
        pages: [for (final p in j['pages'] as List? ?? const []) (text: LocalizedText.fromJson((p as Map)['text']), imageUrl: p['imageUrl'] as String?)],
        audio: {for (final e in ((j['audio'] as Map?) ?? const {}).entries) '${e.key}': e.value as String?},
        moral: LocalizedText.maybe(j['moral']),
        quiz: [
          for (final q in j['quiz'] as List? ?? const [])
            (
              index: ((q as Map)['index'] as num).toInt(),
              prompt: LocalizedText.fromJson(q['prompt']),
              options: [for (final o in q['options'] as List) LocalizedText.fromJson(o)],
            ),
        ],
        attribution: j['attribution'] as String? ?? j['sourceName'] as String?,
      );

  String? narration(String lang) => audio[lang] ?? audio['bn'];
}

typedef KidsSettings = ({bool hasPin, int? childAge, int? dailyLimitMinutes});
typedef GatePass = ({String token, DateTime expiresAt});

bool passValid(GatePass? p, [DateTime? now]) => p != null && p.expiresAt.subtract(const Duration(seconds: 10)).isAfter(now ?? DateTime.now());

/// Minutes left today (null when there is no limit).
int? minutesLeft(({String date, int seconds})? used, String today, int? limit) {
  if (limit == null || limit == 0) return null;
  final spent = used != null && used.date == today ? used.seconds : 0;
  final left = (limit - spent / 60).ceil();
  return left < 0 ? 0 : left;
}

final kidsStoriesProvider = FutureProvider.family<List<StorySummary>, int?>((ref, age) async => [
      for (final s in await ref.watch(apiClientProvider).get<List<dynamic>>('/kids/stories', query: {'age': ?age})) StorySummary.fromJson(s as Map),
    ]);

final kidsStoryProvider = FutureProvider.family<Story, String>((ref, id) async => Story.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/kids/stories/$id')));

final kidsSettingsProvider = FutureProvider<KidsSettings?>((ref) async {
  if (ref.watch(authProvider) is! SignedIn) return null;
  final j = await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/me/kids/settings');
  return (hasPin: j['hasPin'] as bool? ?? false, childAge: (j['childAge'] as num?)?.toInt(), dailyLimitMinutes: (j['dailyLimitMinutes'] as num?)?.toInt());
});

/// Story id → (lastPage, completed) for the signed-in user.
final kidsProgressProvider = FutureProvider<Map<String, ({int lastPage, bool completed})>>((ref) async {
  if (ref.watch(authProvider) is! SignedIn) return const {};
  return {
    for (final p in await ref.watch(apiClientProvider).get<List<dynamic>>('/me/kids/progress'))
      ((p as Map)['storyId'] ?? p['id']) as String: (lastPage: (p['lastPage'] as num?)?.toInt() ?? 0, completed: p['completed'] as bool? ?? false),
  };
});

Future<void> saveKidsProgress(Ref ref, String storyId, int page, bool completed) async {
  if (ref.read(authProvider) is! SignedIn) return;
  try {
    await ref.read(apiClientProvider).put<dynamic>('/me/kids/progress/$storyId', body: {'lastPage': page, 'completed': completed});
  } catch (_) {}
}

final kidsActionsProvider = Provider<KidsActions>(KidsActions.new);

class KidsActions {
  KidsActions(this.ref);
  final Ref ref;
  Future<void> progress(String storyId, int page, bool completed) => saveKidsProgress(ref, storyId, page, completed);

  Future<({String challengeId, LocalizedText question})> challenge() async {
    final j = await ref.read(apiClientProvider).get<Map<String, dynamic>>('/kids/gate/challenge');
    return (challengeId: j['challengeId'] as String, question: LocalizedText.fromJson(j['question']));
  }

  GatePass _pass(Map j) => (token: j['gateToken'] as String, expiresAt: DateTime.parse(j['expiresAt'] as String));

  Future<GatePass> verifyChallenge(String id, int answer) async =>
      _pass(await ref.read(apiClientProvider).post<Map<String, dynamic>>('/kids/gate/challenge/verify', body: {'challengeId': id, 'answer': answer}));

  Future<GatePass> verifyPin(String pin) async => _pass(await ref.read(apiClientProvider).post<Map<String, dynamic>>('/me/kids/gate/pin', body: {'pin': pin}));

  /// Save settings; [pin] null keeps it, '' removes it.
  Future<void> saveSettings(GatePass pass, {required int? childAge, required int? dailyLimitMinutes, String? pin}) async {
    await ref.read(apiClientProvider).dio.put<dynamic>(
          '/me/kids/settings',
          data: {'childAge': childAge, 'dailyLimitMinutes': dailyLimitMinutes, if (pin != null) 'pin': pin.isEmpty ? null : pin},
          options: Options(headers: {'x-parental-gate': pass.token}),
        );
    ref.invalidate(kidsSettingsProvider);
  }

  Future<({int score, int total, List<({bool correct, int correctIndex})> results, LocalizedText? moral})> submitQuiz(String storyId, List<int> answers) async {
    final j = await ref.read(apiClientProvider).post<Map<String, dynamic>>('/kids/stories/$storyId/quiz', body: {'answers': answers});
    return (
      score: (j['score'] as num).toInt(),
      total: (j['total'] as num).toInt(),
      results: [for (final r in j['results'] as List? ?? const []) (correct: (r as Map)['correct'] as bool? ?? false, correctIndex: (r['correctIndex'] as num).toInt())],
      moral: LocalizedText.maybe(j['moral']),
    );
  }
}

const _modeKey = 'kids.mode', _timeKey = 'kids.time';

/// Kid mode: this device shows only the kids corner until a grown-up passes the gate.
class KidMode extends Notifier<bool> {
  @override
  bool build() => ref.watch(prefsProvider)?.getBool(_modeKey) ?? false;
  Future<void> set(bool on) async {
    state = on;
    await ref.read(prefsProvider)?.setBool(_modeKey, on);
  }
}

final kidModeProvider = NotifierProvider<KidMode, bool>(KidMode.new);

String _today() => DateFormat('yyyy-MM-dd').format(DateTime.now());

/// Kids screen time used today (seconds), persisted per device.
class KidsTime extends Notifier<({String date, int seconds})?> {
  @override
  ({String date, int seconds})? build() {
    final raw = ref.watch(prefsProvider)?.getString(_timeKey);
    if (raw == null) return null;
    try {
      final j = jsonDecode(raw) as Map;
      return (date: j['date'] as String, seconds: (j['seconds'] as num).toInt());
    } catch (_) {
      return null;
    }
  }

  Future<void> add(int seconds) async {
    final today = _today();
    final cur = state;
    state = cur == null || cur.date != today ? (date: today, seconds: seconds) : (date: today, seconds: cur.seconds + seconds);
    await ref.read(prefsProvider)?.setString(_timeKey, jsonEncode({'date': state!.date, 'seconds': state!.seconds}));
  }
}

final kidsTimeProvider = NotifierProvider<KidsTime, ({String date, int seconds})?>(KidsTime.new);

final kidsMinutesLeftProvider = Provider<int?>((ref) {
  final limit = ref.watch(kidsSettingsProvider).value?.dailyLimitMinutes;
  return minutesLeft(ref.watch(kidsTimeProvider), _today(), limit);
});

