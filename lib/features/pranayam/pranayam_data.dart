import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/settings/settings.dart';
import '../../data/models/localized.dart';
import '../../data/providers.dart';
import '../../data/sync/sync_providers.dart';
import '../auth/auth_controller.dart';
import 'pranayam_models.dart';

final pranayamTypesProvider = FutureProvider<({LocalizedText disclaimer, List<PranayamType> types})>((ref) async {
  final j = await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/pranayam/types');
  return (disclaimer: LocalizedText.fromJson(j['disclaimer'] ?? const {}), types: [for (final t in j['types'] as List) PranayamType.fromJson((t as Map).cast<String, dynamic>())]);
});

final pranayamStatsProvider = FutureProvider<PranayamStats?>((ref) async {
  if (ref.watch(authProvider) is! SignedIn) return null;
  return PranayamStats.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/pranayam/stats'));
});

final pranayamHistoryProvider = FutureProvider<List<PranayamSessionLog>>((ref) async {
  if (ref.watch(authProvider) is! SignedIn) return const [];
  final j = await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/pranayam/history');
  return [for (final s in j['sessions'] as List) PranayamSessionLog.fromJson((s as Map).cast<String, dynamic>())];
});

/// Safety acknowledgements: kept on the device and, when signed in, on the account.
class AcksNotifier extends AsyncNotifier<Set<String>> {
  static const _key = 'pranayam.acks';

  @override
  Future<Set<String>> build() async {
    final local = {...?ref.watch(prefsProvider)?.getStringList(_key)};
    if (ref.watch(authProvider) is! SignedIn) return local;
    try {
      final list = await ref.watch(apiClientProvider).get<List<dynamic>>('/pranayam/acknowledgements');
      return {...local, for (final a in list) (a as Map)['subject'] as String};
    } catch (_) {
      return local;
    }
  }

  Future<void> accept(List<String> subjects) async {
    final next = {...?state.value, ...subjects};
    state = AsyncData(next);
    await ref.read(prefsProvider)?.setStringList(_key, next.toList());
    if (ref.read(authProvider) is SignedIn) {
      for (final s in subjects) {
        try {
          await ref.read(apiClientProvider).post<Object?>('/pranayam/acknowledgements', body: {'subject': s});
        } catch (_) {
          // The logged session still carries acknowledged=true.
        }
      }
    }
  }
}

final pranayamAcksProvider = AsyncNotifierProvider<AcksNotifier, Set<String>>(AcksNotifier.new);

String localDate(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Save a finished session through the sync outbox (works offline).
Future<void> logPranayam(WidgetRef ref, {required PranayamType type, required Level level, required int rounds, required int durationSeconds, required DateTime startedAt}) async {
  await ref.read(syncEngineProvider).enqueue('pranayam_sessions', {
    'id': const Uuid().v4(),
    'typeId': type.id,
    'level': level.name,
    'rounds': rounds,
    'durationSeconds': durationSeconds.clamp(1, 14400),
    'startedAt': startedAt.toUtc().toIso8601String(),
    'date': localDate(startedAt),
    'acknowledged': true,
    'clientUpdatedAt': DateTime.now().toUtc().toIso8601String(),
  });
  ref.invalidate(pranayamStatsProvider);
}
