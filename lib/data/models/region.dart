import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';
import 'localized.dart';

/// A panjika region (`GET /regions`).
class Region {
  const Region({required this.id, required this.code, required this.name, required this.country, required this.timezone, this.isDefault = false});

  final String id;
  final String code;
  final LocalizedText name;
  final String country;
  final String timezone;
  final bool isDefault;

  factory Region.fromJson(Map<String, dynamic> j) => Region(
    id: j['id'] as String,
    code: j['code'] as String? ?? '',
    name: LocalizedText.fromJson(j['name']),
    country: j['country'] as String? ?? '',
    timezone: j['timezone'] as String? ?? 'Asia/Dhaka',
    isDefault: j['isDefault'] as bool? ?? false,
  );
}

final regionsProvider = FutureProvider<List<Region>>((ref) async {
  final list = await ref.watch(apiClientProvider).get<List<dynamic>>('/regions');
  return [for (final r in list) Region.fromJson((r as Map).cast<String, dynamic>())];
});
