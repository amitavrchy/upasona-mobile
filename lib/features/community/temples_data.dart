import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/localized.dart';
import '../../data/providers.dart';
import '../auth/auth_controller.dart';

class Arati {
  const Arati(this.time, this.label);
  final String time;
  final LocalizedText label;
}

class Temple {
  const Temple({
    required this.id,
    required this.name,
    this.description,
    this.tradition = '',
    this.address = '',
    this.city,
    this.country = '',
    required this.lat,
    required this.lng,
    this.arati = const [],
    this.openingHours,
    this.phone,
    this.email,
    this.website,
    this.coverUrl,
    this.verified = false,
    this.distanceM,
    this.attribution,
  });
  final String id, tradition, address, country;
  final LocalizedText name;
  final LocalizedText? description, openingHours;
  final String? city, phone, email, website, coverUrl, attribution;
  final double lat, lng;
  final List<Arati> arati;
  final bool verified;
  final double? distanceM;

  factory Temple.fromJson(Map j) => Temple(
        id: j['id'] as String,
        name: LocalizedText.fromJson(j['name']),
        description: LocalizedText.maybe(j['description']),
        tradition: j['tradition'] as String? ?? '',
        address: j['address'] as String? ?? '',
        city: j['city'] as String?,
        country: j['country'] as String? ?? '',
        lat: (j['latitude'] as num?)?.toDouble() ?? 0,
        lng: (j['longitude'] as num?)?.toDouble() ?? 0,
        arati: [
          for (final a in (j['aratiTimes'] as List? ?? const [])) Arati((a as Map)['time'] as String? ?? '', LocalizedText.fromJson(a['label'] ?? const <String, String>{})),
        ]..sort((a, b) => a.time.compareTo(b.time)),
        openingHours: LocalizedText.maybe(j['openingHours']),
        phone: j['phone'] as String?,
        email: j['email'] as String?,
        website: j['website'] as String?,
        coverUrl: j['coverUrl'] as String?,
        verified: j['verified'] as bool? ?? false,
        distanceM: (j['distanceM'] as num?)?.toDouble(),
        attribution: j['attribution'] as String?,
      );
}

/// "850 m" / "12.3 km".
String distanceLabel(double m) => m < 1000 ? '${m.round()} m' : '${(m / 1000).toStringAsFixed(m < 10000 ? 1 : 0)} km';

typedef TempleQuery = ({String q, double? lat, double? lng, int radiusKm});

/// Search (cursor pages) or, with a position, nearby temples.
class TemplesNotifier extends AsyncNotifier<({List<Temple> items, String? next})> {
  TemplesNotifier(this.query);
  final TempleQuery query;

  Future<({List<Temple> items, String? next})> _page(String? cursor) async {
    final api = ref.read(apiClientProvider);
    if (query.lat != null && query.lng != null) {
      final j = await api.get<List<dynamic>>('/temples/nearby', query: {'lat': query.lat, 'lng': query.lng, 'radiusKm': query.radiusKm, 'limit': 50});
      return (items: [for (final t in j) Temple.fromJson(t as Map)], next: null);
    }
    final j = await api.get<Map<String, dynamic>>('/temples', query: {if (query.q.trim().length >= 2) 'q': query.q.trim(), 'limit': 20, 'cursor': ?cursor});
    return (items: [for (final t in j['items'] as List? ?? const []) Temple.fromJson(t as Map)], next: j['nextCursor'] as String?);
  }

  @override
  Future<({List<Temple> items, String? next})> build() => _page(null);

  Future<void> loadMore() async {
    final cur = state.value;
    if (cur == null || cur.next == null || state.isLoading) return;
    final p = await _page(cur.next);
    state = AsyncData((items: [...cur.items, ...p.items], next: p.next));
  }
}

final templesProvider = AsyncNotifierProvider.family<TemplesNotifier, ({List<Temple> items, String? next}), TempleQuery>(TemplesNotifier.new);

final templeProvider = FutureProvider.family<Temple, String>((ref, id) async => Temple.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/temples/$id')));

final templeFavoritesProvider = FutureProvider<List<Temple>>((ref) async {
  if (ref.watch(authProvider) is! SignedIn) return const [];
  return [for (final t in await ref.watch(apiClientProvider).get<List<dynamic>>('/me/temples/favorites')) Temple.fromJson(t as Map)];
});

final templeSubmissionsProvider = FutureProvider<List<({String id, LocalizedText name, String status, String? note})>>((ref) async {
  if (ref.watch(authProvider) is! SignedIn) return const [];
  return [
    for (final s in await ref.watch(apiClientProvider).get<List<dynamic>>('/me/temples/submissions'))
      (
        id: (s as Map)['id'] as String,
        name: LocalizedText.fromJson(((s['data'] as Map?)?['name']) ?? const <String, String>{}),
        status: s['status'] as String? ?? 'pending',
        note: s['reviewNote'] as String?,
      ),
  ];
});

Future<void> setTempleFavorite(WidgetRef ref, String id, bool on) async {
  final api = ref.read(apiClientProvider);
  on ? await api.put<dynamic>('/me/temples/favorites/$id') : await api.delete<dynamic>('/me/temples/favorites/$id');
  ref.invalidate(templeFavoritesProvider);
}
