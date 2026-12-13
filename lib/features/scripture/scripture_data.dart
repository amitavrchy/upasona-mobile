import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/providers.dart';
import '../../data/sync/sync_providers.dart';
import '../auth/auth_controller.dart';
import '../pranayam/pranayam_data.dart' show localDate;
import 'scripture_models.dart';

Map<String, dynamic> _m(Object? v) => (v as Map).cast<String, dynamic>();

final textsProvider = FutureProvider<List<ScriptureText>>((ref) async {
  final list = await ref.watch(apiClientProvider).get<List<dynamic>>('/scripture/texts');
  return [for (final t in list) ScriptureText.fromJson(_m(t))];
});

final textDetailProvider = FutureProvider.family<TextDetail, String>((ref, slug) async => TextDetail.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/scripture/texts/$slug')));

final chapterProvider = FutureProvider.family<Chapter, (String, int)>((ref, k) async => Chapter.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/scripture/texts/${k.$1}/chapters/${k.$2}')));

final scriptureSearchProvider = FutureProvider.family<List<Verse>, String>((ref, q) async {
  if (q.trim().length < 2) return const [];
  final list = await ref.watch(apiClientProvider).get<List<dynamic>>('/scripture/search', query: {'q': q.trim(), 'limit': 30});
  return [for (final v in list) Verse.fromJson(_m(v))];
});

final enrollmentsProvider = FutureProvider<List<Enrollment>>((ref) async {
  if (ref.watch(authProvider) is! SignedIn) return const [];
  final list = await ref.watch(apiClientProvider).get<List<dynamic>>('/scripture/enrollments');
  return [for (final e in list) Enrollment.fromJson(_m(e))];
});

final readingProvider = FutureProvider.family<Reading, String>((ref, id) async => Reading.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/scripture/enrollments/$id/reading')));

final progressProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  if (ref.watch(authProvider) is! SignedIn) return null;
  return ref.watch(apiClientProvider).get<Map<String, dynamic>>('/scripture/progress');
});

final bookmarksListProvider = FutureProvider<List<BookmarkRow>>((ref) async {
  if (ref.watch(authProvider) is! SignedIn) return const [];
  ref.watch(syncRecordsProvider('scripture_bookmarks'));
  final list = await ref.watch(apiClientProvider).get<List<dynamic>>('/scripture/bookmarks');
  return [for (final b in list) BookmarkRow.fromJson(_m(b))];
});

/// Bookmarked verse ids on this device (mirror + unsent edits).
final bookmarkedProvider = Provider<Set<String>>((ref) {
  final rows = ref.watch(syncRecordsProvider('scripture_bookmarks')).value ?? const [];
  return {for (final r in rows) if (r['deleted'] != true) r['verseId'] as String};
});

final notesProvider = Provider<Map<String, Map<String, dynamic>>>((ref) => notesByVerse(ref.watch(syncRecordsProvider('scripture_notes')).value ?? const []));

class ScriptureActions {
  ScriptureActions(this.ref);
  final Ref ref;

  Future<void> toggleBookmark(String verseId) async {
    final engine = ref.read(syncEngineProvider);
    for (final op in bookmarkOps(await engine.records('scripture_bookmarks'), verseId, const Uuid().v4)) {
      await engine.enqueue('scripture_bookmarks', op);
    }
  }

  Future<void> saveNote(String verseId, String body) async {
    final engine = ref.read(syncEngineProvider);
    final existing = notesByVerse(await engine.records('scripture_notes'))[verseId];
    if (body.trim().isEmpty) {
      if (existing != null) await engine.enqueue('scripture_notes', {'id': existing['id'], 'verseId': verseId, 'deleted': true});
      return;
    }
    await engine.enqueue('scripture_notes', {'id': existing?['id'] ?? const Uuid().v4(), 'verseId': verseId, 'body': body.trim()});
  }

  /// Verses the reader has seen (keyed by verse on the server).
  Future<void> markRead(Iterable<String> verseIds) async {
    if (ref.read(authProvider) is! SignedIn) return;
    final engine = ref.read(syncEngineProvider);
    for (final id in verseIds) {
      await engine.enqueue('scripture_reads', {'id': id, 'verseId': id});
    }
  }

  Future<void> enroll(String planId) async {
    await ref.read(apiClientProvider).post<Object?>('/scripture/enrollments', body: {'id': const Uuid().v4(), 'planId': planId, 'startOn': localDate(DateTime.now())});
    ref.invalidate(enrollmentsProvider);
  }

  Future<void> completeDay(String id, int day) async {
    await ref.read(apiClientProvider).post<Object?>('/scripture/enrollments/$id/days/$day/complete');
    ref.invalidate(enrollmentsProvider);
    ref.invalidate(readingProvider(id));
  }

  Future<void> setPaused(String id, bool paused) async {
    await ref.read(apiClientProvider).post<Object?>('/scripture/enrollments/$id/${paused ? 'pause' : 'resume'}');
    ref.invalidate(enrollmentsProvider);
  }

  Future<void> leave(String id) async {
    await ref.read(apiClientProvider).delete<Object?>('/scripture/enrollments/$id');
    ref.invalidate(enrollmentsProvider);
  }
}

final scriptureActionsProvider = Provider<ScriptureActions>(ScriptureActions.new);
