import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../data/models/localized.dart';
import '../../data/providers.dart';
import '../auth/auth_controller.dart';

class PanditService {
  const PanditService(this.key, this.name, this.minutes, {this.fee, this.currency, this.online = false});
  final String key;
  final LocalizedText name;
  final int minutes;
  final num? fee;
  final String? currency;
  final bool online;
  factory PanditService.fromJson(Map j) => PanditService(
        j['key'] as String,
        LocalizedText.fromJson(j['name']),
        (j['durationMinutes'] as num?)?.toInt() ?? 60,
        fee: j['fee'] as num?,
        currency: j['currency'] as String?,
        online: j['online'] as bool? ?? false,
      );
}

typedef WeeklyHours = ({int day, String start, String end});

class Pandit {
  const Pandit({
    required this.id,
    required this.name,
    this.bio,
    this.photoUrl,
    this.languages = const [],
    this.services = const [],
    this.city,
    this.country = '',
    this.timezone = 'Asia/Dhaka',
    this.weeklyHours = const [],
    this.accepting = true,
    this.verified = false,
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.distanceM,
    this.reviews = const [],
    this.serviceArea,
    this.requirements,
    this.unavailableDates = const [],
  });
  final String id, country, timezone;
  final LocalizedText name;
  final LocalizedText? bio;
  final String? photoUrl, city;
  final List<String> languages;
  final List<PanditService> services;
  final List<WeeklyHours> weeklyHours;
  final bool accepting, verified;
  final double ratingAvg;
  final int ratingCount;
  final num? distanceM;
  final List<({int rating, String? comment, String? name})> reviews;

  /// Where the purohit travels to, what the family should arrange, and days away (yyyy-mm-dd).
  final String? serviceArea;
  final LocalizedText? requirements;
  final List<String> unavailableDates;

  factory Pandit.fromJson(Map j) => Pandit(
        id: j['id'] as String,
        name: LocalizedText.fromJson(j['name']),
        bio: LocalizedText.maybe(j['bio']),
        photoUrl: j['photoUrl'] as String?,
        languages: [for (final x in j['languages'] as List? ?? const []) x as String],
        services: [for (final s in j['services'] as List? ?? const []) PanditService.fromJson(s as Map)],
        city: j['city'] as String?,
        country: j['country'] as String? ?? '',
        timezone: j['timezone'] as String? ?? 'Asia/Dhaka',
        weeklyHours: _hours(j['weeklyHours']),
        accepting: j['acceptingBookings'] as bool? ?? true,
        verified: j['verified'] as bool? ?? false,
        ratingAvg: (j['ratingAvg'] as num?)?.toDouble() ?? 0,
        ratingCount: (j['ratingCount'] as num?)?.toInt() ?? 0,
        distanceM: j['distanceM'] as num?,
        serviceArea: j['serviceArea'] as String?,
        requirements: LocalizedText.maybe(j['requirements']),
        unavailableDates: [for (final d in j['unavailableDates'] as List? ?? const []) '$d'],
        reviews: [
          for (final r in j['reviews'] as List? ?? const []) (rating: ((r as Map)['rating'] as num).toInt(), comment: r['comment'] as String?, name: r['name'] as String?),
        ],
      );
}

List<WeeklyHours> _hours(Object? j) => [for (final h in j as List? ?? const []) (day: ((h as Map)['day'] as num).toInt(), start: h['start'] as String, end: h['end'] as String)];

typedef Availability = ({String timezone, List<WeeklyHours> weeklyHours, bool accepting, List<(DateTime, DateTime)> busy});

class Booking {
  const Booking({
    required this.id,
    required this.serviceName,
    required this.date,
    required this.startTime,
    required this.startsAt,
    required this.mode,
    required this.status,
    this.declineReason,
    this.panditName,
    this.panditPhone,
    this.address,
  });
  final String id, date, startTime, mode, status;
  final LocalizedText serviceName;
  final DateTime startsAt;
  final String? declineReason, panditPhone, address;
  final LocalizedText? panditName;
  factory Booking.fromJson(Map j) => Booking(
        id: j['id'] as String,
        serviceName: LocalizedText.fromJson(j['serviceName']),
        date: j['date'] as String,
        startTime: (j['startTime'] as String? ?? '').padRight(5).substring(0, 5),
        startsAt: DateTime.parse(j['startsAt'] as String),
        mode: j['mode'] as String? ?? 'in_person',
        status: j['status'] as String? ?? 'requested',
        declineReason: j['declineReason'] as String?,
        panditName: LocalizedText.maybe((j['pandit'] as Map?)?['name']),
        panditPhone: (j['pandit'] as Map?)?['phone'] as String?,
        address: j['address'] as String?,
      );
  bool canCancel([DateTime? now]) => (status == 'requested' || status == 'accepted') && startsAt.isAfter(now ?? DateTime.now());
}

bool _tz = false;
tz.Location _loc(String name) {
  if (!_tz) {
    tzdata.initializeTimeZones();
    _tz = true;
  }
  try {
    return tz.getLocation(name);
  } catch (_) {
    return tz.UTC;
  }
}

int _hm(String s) => int.parse(s.substring(0, 2)) * 60 + int.parse(s.substring(3, 5));
String _pad(int n) => n.toString().padLeft(2, '0');

/// Bookable start times (HH:MM, pandit's zone) on [date]: inside weekly hours (none = 06:00-20:00), at least
/// [lead] from now, and not overlapping busy intervals; none on the purohit's [away] days.
List<String> freeSlots(Availability a, String date, int minutes, {DateTime? now, int step = 30, Duration lead = const Duration(hours: 2), Iterable<String> away = const []}) {
  if (away.contains(date)) return const [];
  final d = DateTime.parse(date);
  final day = d.weekday % 7;
  final windows = a.weeklyHours.isEmpty ? [(day: day, start: '06:00', end: '20:00')] : a.weeklyHours.where((h) => h.day == day);
  final loc = _loc(a.timezone);
  final earliest = (now ?? DateTime.now()).add(lead);
  final out = <String>{};
  for (final w in windows) {
    for (var m = _hm(w.start); m + minutes <= _hm(w.end); m += step) {
      final s = tz.TZDateTime(loc, d.year, d.month, d.day, m ~/ 60, m % 60);
      final e = s.add(Duration(minutes: minutes));
      if (s.isBefore(earliest)) continue;
      if (a.busy.any((b) => b.$1.isBefore(e) && b.$2.isAfter(s))) continue;
      out.add('${_pad(m ~/ 60)}:${_pad(m % 60)}');
    }
  }
  return out.toList()..sort();
}

String? ratingLabel(double avg, int count) => count == 0 ? null : '★ ${avg.toStringAsFixed(1)} ($count)';

typedef PanditQuery = ({String q, double? lat, double? lng});

class PanditsNotifier extends AsyncNotifier<({List<Pandit> items, bool more})> {
  PanditsNotifier(this.query);
  final PanditQuery query;
  static const page = 20;

  Future<List<Pandit>> _page(int offset) async => [
        for (final p in await ref.read(apiClientProvider).get<List<dynamic>>('/pandits', query: {
          if (query.q.trim().length >= 2) 'q': query.q.trim(),
          'lat': ?query.lat,
          'lng': ?query.lng,
          'limit': page,
          'offset': offset,
        }))
          Pandit.fromJson(p as Map),
      ];

  @override
  Future<({List<Pandit> items, bool more})> build() async {
    final p = await _page(0);
    return (items: p, more: p.length == page);
  }

  Future<void> loadMore() async {
    final cur = state.value;
    if (cur == null || !cur.more || state.isLoading) return;
    final p = await _page(cur.items.length);
    state = AsyncData((items: [...cur.items, ...p], more: p.length == page));
  }
}

final panditsProvider = AsyncNotifierProvider.family<PanditsNotifier, ({List<Pandit> items, bool more}), PanditQuery>(PanditsNotifier.new);

final panditProvider = FutureProvider.family<Pandit, String>((ref, id) async => Pandit.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/pandits/$id')));

final availabilityProvider = FutureProvider.family<Availability, String>((ref, id) async {
  final now = DateTime.now().toUtc();
  final j = await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/pandits/$id/availability', query: {
    'from': now.toIso8601String(),
    'to': now.add(const Duration(days: 31)).toIso8601String(),
  });
  return (
    timezone: j['timezone'] as String? ?? 'Asia/Dhaka',
    weeklyHours: _hours(j['weeklyHours']),
    accepting: j['acceptingBookings'] as bool? ?? true,
    busy: [for (final b in j['busy'] as List? ?? const []) (DateTime.parse((b as Map)['startsAt'] as String), DateTime.parse(b['endsAt'] as String))],
  );
});

final myBookingsProvider = FutureProvider<List<Booking>>((ref) async {
  if (ref.watch(authProvider) is! SignedIn) return const [];
  return [for (final b in await ref.watch(apiClientProvider).get<List<dynamic>>('/me/pandit-bookings')) Booking.fromJson(b as Map)];
});
