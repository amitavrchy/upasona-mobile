import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/localized.dart';
import '../../data/providers.dart';
import '../../data/sync/sync_providers.dart';
import '../auth/auth_controller.dart';

class BabyName {
  const BabyName({required this.id, required this.latin, this.bengali, this.devanagari, required this.gender, required this.meaning, required this.origin, this.nakshatras = const [], this.rashis = const [], this.attribution});
  final String id, latin, gender, origin;
  final String? bengali, devanagari, attribution;
  final LocalizedText meaning;
  final List<int> nakshatras, rashis;

  factory BabyName.fromJson(Map j) => BabyName(
        id: j['id'] as String,
        latin: j['latin'] as String? ?? '',
        bengali: j['bengali'] as String?,
        devanagari: j['devanagari'] as String?,
        gender: j['gender'] as String? ?? 'unisex',
        meaning: LocalizedText.fromJson(j['meaning']),
        origin: j['origin'] as String? ?? 'other',
        nakshatras: [for (final n in j['nakshatras'] as List? ?? const []) (n as num).toInt()],
        rashis: [for (final n in j['rashis'] as List? ?? const []) (n as num).toInt()],
        attribution: j['attribution'] as String? ?? j['sourceName'] as String?,
      );

  /// Name in the reader's script, Latin as fallback.
  String native(String lang) => switch (lang) {
        'bn' when bengali != null => bengali!,
        'hi' when devanagari != null => devanagari!,
        _ => latin,
      };

  List<String> others(String lang) {
    final main = native(lang);
    return [for (final s in [latin, bengali, devanagari]) if (s != null && s.isNotEmpty && s != main) s];
  }
}

class NamesMeta {
  const NamesMeta({this.nakshatras = const [], this.rashis = const [], this.origins = const []});
  final List<({int number, LocalizedText name, List<String> syllables})> nakshatras;
  final List<({int number, LocalizedText name})> rashis;
  final List<String> origins;
  factory NamesMeta.fromJson(Map j) => NamesMeta(
        nakshatras: [
          for (final n in j['nakshatras'] as List? ?? const [])
            (
              number: ((n as Map)['number'] as num).toInt(),
              name: LocalizedText.fromJson(n['name']),
              syllables: [for (final s in n['syllables'] as List? ?? const []) s as String],
            ),
        ],
        rashis: [for (final r in j['rashis'] as List? ?? const []) (number: ((r as Map)['number'] as num).toInt(), name: LocalizedText.fromJson(r['name']))],
        origins: [for (final o in j['origins'] as List? ?? const []) o as String],
      );
}

/// Script matching the UI language (letters strip).
String scriptFor(String lang) => switch (lang) { 'bn' => 'bn', 'hi' => 'deva', _ => 'latin' };

typedef NameFilters = ({String script, String letter, String gender, int? nakshatra, int? rashi, String origin, String q});

const NameFilters emptyFilters = (script: 'latin', letter: '', gender: '', nakshatra: null, rashi: null, origin: '', q: '');

Map<String, dynamic> filterQuery(NameFilters f) => {
      if (f.letter.isNotEmpty) 'script': f.script,
      if (f.letter.isNotEmpty) 'letter': f.letter,
      if (f.gender.isNotEmpty) 'gender': f.gender,
      'nakshatra': ?f.nakshatra,
      'rashi': ?f.rashi,
      if (f.origin.isNotEmpty) 'origin': f.origin,
      if (f.q.trim().length >= 2) 'q': f.q.trim(),
    };

int activeFilters(NameFilters f) => filterQuery(f).keys.where((k) => k != 'script').length;

final namesMetaProvider = FutureProvider<NamesMeta>((ref) async => NamesMeta.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/names/meta')));

final lettersProvider = FutureProvider.family<List<String>, String>((ref, script) async => [
      for (final l in await ref.watch(apiClientProvider).get<List<dynamic>>('/names/letters', query: {'script': script})) (l as Map)['letter'] as String,
    ]);

final nameProvider = FutureProvider.family<BabyName, String>((ref, id) async => BabyName.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/names/$id')));

class NamesNotifier extends AsyncNotifier<({List<BabyName> items, String? next})> {
  NamesNotifier(this.filters);
  final NameFilters filters;

  Future<({List<BabyName> items, String? next})> _page(String? cursor) async {
    final j = await ref.read(apiClientProvider).get<Map<String, dynamic>>('/names', query: {...filterQuery(filters), 'limit': 30, 'cursor': ?cursor});
    return (items: [for (final n in j['items'] as List? ?? const []) BabyName.fromJson(n as Map)], next: j['nextCursor'] as String?);
  }

  @override
  Future<({List<BabyName> items, String? next})> build() => _page(null);

  Future<void> loadMore() async {
    final cur = state.value;
    if (cur == null || cur.next == null || state.isLoading) return;
    final p = await _page(cur.next);
    state = AsyncData((items: [...cur.items, ...p.items], next: p.next));
  }
}

final namesProvider = AsyncNotifierProvider.family<NamesNotifier, ({List<BabyName> items, String? next}), NameFilters>(NamesNotifier.new);

/// Favourite name ids (sync domain name_favorites), newest first.
final nameFavoriteIdsProvider = Provider<List<String>>((ref) {
  if (ref.watch(authProvider) is! SignedIn) return const [];
  final rows = [...ref.watch(syncRecordsProvider('name_favorites')).value ?? const <Map<String, dynamic>>[]]
    ..sort((a, b) => (b['clientUpdatedAt'] as String? ?? '').compareTo(a['clientUpdatedAt'] as String? ?? ''));
  return [for (final r in rows) r['id'] as String];
});

Future<void> toggleNameFavorite(WidgetRef ref, String id, bool on) => ref.read(syncEngineProvider).enqueue('name_favorites', on ? {'id': id} : {'id': id, 'deleted': true});

/// Favourite names with details: the server list plus any not yet synced, in [ids] order.
final favoriteNamesProvider = FutureProvider.family<List<BabyName>, String>((ref, key) async {
  final ids = key.split(',').where((s) => s.isNotEmpty).toList();
  if (ids.isEmpty) return const [];
  final api = ref.watch(apiClientProvider);
  final all = {for (final n in await api.get<List<dynamic>>('/me/names/favorites')) (n as Map)['id'] as String: BabyName.fromJson(n)};
  for (final id in ids.where((id) => !all.containsKey(id))) {
    try {
      all[id] = BabyName.fromJson(await api.get<Map<String, dynamic>>('/names/$id'));
    } catch (_) {}
  }
  return [for (final id in ids) ?all[id]];
});

final sharedListProvider = FutureProvider.family<({String? title, String createdAt, List<BabyName> names}), String>((ref, token) async {
  final j = await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/names/shared/${Uri.encodeComponent(token)}');
  return (title: j['title'] as String?, createdAt: j['createdAt'] as String? ?? '', names: [for (final n in j['names'] as List? ?? const []) BabyName.fromJson(n as Map)]);
});
