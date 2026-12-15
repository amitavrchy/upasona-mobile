import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/providers.dart';
import '../auth/auth_controller.dart';
import '../pranayam/pranayam_data.dart' show localDate;
import 'ashtanga_models.dart';

String todayDate() => localDate(DateTime.now());

final limbsProvider = FutureProvider<({Targets targets, List<LimbInfo> limbs})>((ref) async {
  final j = await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/ashtanga/limbs');
  return (
    targets: Targets.fromJson((j['targets'] as Map).cast<String, dynamic>()),
    limbs: [for (final l in j['limbs'] as List) LimbInfo.fromJson((l as Map).cast<String, dynamic>())],
  );
});

final countersProvider = FutureProvider<Counters?>((ref) async {
  if (ref.watch(authProvider) is! SignedIn) return null;
  return Counters.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/ashtanga/counters'));
});

/// One day of the Ashtanga practice calendar: which limbs were practised and the colour.
typedef AshtangaRecordDay = ({String date, String status, int count});

/// The last 20 weeks, oldest first; `fullDayLimbs` is how many limbs make a day green.
final ashtangaRecordProvider = FutureProvider<({List<AshtangaRecordDay> days, int full})>((ref) async {
  if (ref.watch(authProvider) is! SignedIn) return (days: const <AshtangaRecordDay>[], full: 8);
  final j = await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/ashtanga/history');
  return (
    days: [
      for (final d in (j['days'] as List).cast<Map>()) (date: d['date'] as String, status: d['status'] as String? ?? 'none', count: (d['count'] as num?)?.toInt() ?? 0),
    ],
    full: (j['fullDayLimbs'] as num?)?.toInt() ?? 8,
  );
});

final radarProvider = FutureProvider.family<Radar?, String>((ref, period) async {
  if (ref.watch(authProvider) is! SignedIn) return null;
  return Radar.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/ashtanga/radar', query: {'period': period}));
});

final promptProvider = FutureProvider<Prompt?>((ref) async {
  if (ref.watch(authProvider) is! SignedIn) return null;
  final j = await ref.watch(apiClientProvider).get<Object?>('/ashtanga/prompts/today');
  return j is Map ? Prompt.fromJson(j.cast<String, dynamic>()) : null;
});

class DayNotifier extends AsyncNotifier<AshtangaDay> {
  @override
  Future<AshtangaDay> build() async {
    final date = todayDate();
    if (ref.watch(authProvider) is! SignedIn) return AshtangaDay(date: date);
    return AshtangaDay.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/ashtanga/days/$date'));
  }

  void _refreshAggregates() {
    ref.invalidate(countersProvider);
    ref.invalidate(radarProvider);
    ref.invalidate(ashtangaRecordProvider);
  }

  Future<void> patch(Map<String, dynamic> patch) async {
    final d = state.value;
    if (d == null) return;
    final j = await ref.read(apiClientProvider).put<Map<String, dynamic>>('/ashtanga/days/${d.date}', body: {...patch, 'clientUpdatedAt': DateTime.now().toUtc().toIso8601String()});
    state = AsyncData(AshtangaDay.fromJson(j));
    _refreshAggregates();
  }

  /// Add timed practice (pratyahara/dharana/dhyana/asana) for today.
  Future<void> addTimer(Limb limb, int seconds) async {
    final d = state.value;
    if (d == null || seconds < 1) return;
    final j = await ref.read(apiClientProvider).post<Map<String, dynamic>>('/ashtanga/timers', body: {'limb': limb.name, 'seconds': seconds, 'date': d.date});
    state = AsyncData(AshtangaDay.fromJson(j));
    _refreshAggregates();
  }
}

final ashtangaDayProvider = AsyncNotifierProvider<DayNotifier, AshtangaDay>(DayNotifier.new);

class JournalState {
  const JournalState(this.items, this.cursor, {this.loadingMore = false});
  final List<JournalEntry> items;
  final String? cursor;
  final bool loadingMore;
}

/// Private journal, cursor-paged; [limb] filter null = all.
class JournalNotifier extends AsyncNotifier<JournalState> {
  JournalNotifier(this.limb);
  final Limb? limb;

  Future<JournalState> _page(String? cursor) async {
    final j = await ref.read(apiClientProvider).get<Map<String, dynamic>>('/ashtanga/journal', query: {'limit': 20, 'cursor': cursor, 'limb': limb?.name});
    return JournalState([for (final e in j['items'] as List) JournalEntry.fromJson((e as Map).cast<String, dynamic>())], j['nextCursor'] as String?);
  }

  @override
  Future<JournalState> build() async {
    ref.watch(authProvider);
    return _page(null);
  }

  Future<void> loadMore() async {
    final s = state.value;
    if (s == null || s.cursor == null || s.loadingMore) return;
    state = AsyncData(JournalState(s.items, s.cursor, loadingMore: true));
    try {
      final next = await _page(s.cursor);
      state = AsyncData(JournalState([...s.items, ...next.items], next.cursor));
    } catch (_) {
      state = AsyncData(JournalState(s.items, s.cursor));
    }
  }

  Future<void> save({String? id, required String body, String? title, Limb? limb, String? promptId, String? mood}) async {
    final api = ref.read(apiClientProvider);
    final payload = {
      'date': todayDate(),
      'limb': limb?.name,
      'promptId': promptId,
      'title': (title?.trim().isEmpty ?? true) ? null : title!.trim(),
      'body': body.trim(),
      'mood': mood,
      'clientUpdatedAt': DateTime.now().toUtc().toIso8601String(),
    };
    if (id == null) {
      await api.post<Map<String, dynamic>>('/ashtanga/journal', body: {...payload, 'id': const Uuid().v4()});
    } else {
      payload.remove('date');
      await api.patch<Map<String, dynamic>>('/ashtanga/journal/$id', body: payload);
    }
    if (limb == Limb.samadhi) ref.invalidate(ashtangaDayProvider);
    ref.invalidateSelf();
  }

  Future<void> remove(String id) async {
    await ref.read(apiClientProvider).delete<Object?>('/ashtanga/journal/$id');
    final s = state.value;
    if (s != null) state = AsyncData(JournalState([for (final e in s.items) if (e.id != id) e], s.cursor));
  }
}

final journalProvider = AsyncNotifierProvider.family<JournalNotifier, JournalState, Limb?>(JournalNotifier.new);
