import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../auth/auth_controller.dart';
import 'sanskrit_models.dart';

Map<String, dynamic> _m(Object? v) => (v as Map).cast<String, dynamic>();
bool _in(Ref ref) => ref.watch(authProvider) is SignedIn;

final coursesProvider = FutureProvider<List<Course>>((ref) async => [
      for (final c in await ref.watch(apiClientProvider).get<List<dynamic>>('/sanskrit/courses')) Course.fromJson(_m(c)),
    ]);

final courseProvider = FutureProvider.family<CourseDetail, String>((ref, slug) async => CourseDetail.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/sanskrit/courses/$slug')));

final lessonProvider = FutureProvider.family<Lesson, String>((ref, id) async => Lesson.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/sanskrit/lessons/$id')));

final testProvider = FutureProvider.family<SanskritTest, String>((ref, id) async => SanskritTest.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/sanskrit/tests/$id')));

final wordOfDayProvider = FutureProvider<Word?>((ref) async {
  final j = await ref.watch(apiClientProvider).get<Object?>('/sanskrit/word-of-the-day');
  return j is Map ? Word.fromJson(j.cast<String, dynamic>()) : null;
});

/// Per course: completed / total lessons and the next lesson.
final sanskritProgressProvider = FutureProvider<Map<String, ({int completed, int total, String? nextId})>>((ref) async {
  if (!_in(ref)) return const {};
  final j = await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/sanskrit/progress');
  return {
    for (final c in j['courses'] as List? ?? const [])
      _m(c)['courseId'] as String: (completed: (_m(c)['completed'] as num).toInt(), total: (_m(c)['total'] as num).toInt(), nextId: (_m(c)['next'] as Map?)?['id'] as String?),
  };
});

final certificatesProvider = FutureProvider<List<Certificate>>((ref) async {
  if (!_in(ref)) return const [];
  return [for (final c in await ref.watch(apiClientProvider).get<List<dynamic>>('/sanskrit/certificates')) Certificate.fromJson(_m(c))];
});

final srsSummaryProvider = FutureProvider<({int due, int total})?>((ref) async {
  if (!_in(ref)) return null;
  final j = await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/sanskrit/srs/summary');
  return (due: (j['due'] as num?)?.toInt() ?? 0, total: (j['total'] as num?)?.toInt() ?? 0);
});

final srsDueProvider = FutureProvider<List<SrsCard>>((ref) async {
  if (!_in(ref)) return const [];
  return [for (final c in await ref.watch(apiClientProvider).get<List<dynamic>>('/sanskrit/srs/due', query: {'limit': 20})) SrsCard.fromJson(_m(c))];
});

class SanskritApi {
  SanskritApi(this.ref);
  final Ref ref;

  Future<AnswerResult> answer(String exerciseId, Object? answer, {String? recordingKey}) async => AnswerResult.fromJson(await ref
      .read(apiClientProvider)
      .post<Map<String, dynamic>>('/sanskrit/exercises/$exerciseId/answer', body: {'answer': answer, 'recordingKey': ?recordingKey}));

  Future<int> completeLesson(String id) async {
    final j = await ref.read(apiClientProvider).post<Map<String, dynamic>>('/sanskrit/lessons/$id/complete');
    ref.invalidate(sanskritProgressProvider);
    ref.invalidate(srsSummaryProvider);
    return (j['xp'] as num?)?.toInt() ?? 0;
  }

  Future<({int score, bool passed, Certificate? certificate, int xp})> submitTest(String id, List<({String exerciseId, Object? answer})> answers) async {
    final j = await ref.read(apiClientProvider).post<Map<String, dynamic>>('/sanskrit/tests/$id/submit', body: {
      'answers': [for (final a in answers) {'exerciseId': a.exerciseId, 'answer': a.answer}],
    });
    ref.invalidate(certificatesProvider);
    ref.invalidate(sanskritProgressProvider);
    return (
      score: (j['score'] as num?)?.toInt() ?? 0,
      passed: j['passed'] == true,
      certificate: j['certificate'] is Map ? Certificate.fromJson(_m(j['certificate'])) : null,
      xp: (j['xp'] as num?)?.toInt() ?? 0,
    );
  }

  Future<void> review(String cardId, int grade) async {
    await ref.read(apiClientProvider).post<Object?>('/sanskrit/srs/review', body: {'cardId': cardId, 'grade': grade, 'clientUpdatedAt': DateTime.now().toUtc().toIso8601String()});
    ref.invalidate(srsSummaryProvider);
  }

  /// Upload a pronunciation recording; returns its storage key or null (non-fatal).
  Future<String?> uploadRecording(Uint8List bytes, String contentType) async {
    if (!recordingTypes.contains(contentType) || bytes.isEmpty || bytes.length > 5000000) return null;
    try {
      final j = await ref.read(apiClientProvider).post<Map<String, dynamic>>('/sanskrit/recordings/upload-url', body: {'contentType': contentType, 'size': bytes.length});
      final up = _m(j['upload']);
      final res = await Dio().request<Object?>(
        up['url'] as String,
        data: Stream.fromIterable([bytes]),
        options: Options(method: up['method'] as String? ?? 'PUT', headers: {...?(up['headers'] as Map?)?.cast<String, Object>(), 'content-type': contentType, 'content-length': bytes.length}),
      );
      return (res.statusCode ?? 500) < 300 ? j['key'] as String : null;
    } catch (_) {
      return null;
    }
  }
}

final sanskritApiProvider = Provider<SanskritApi>(SanskritApi.new);
