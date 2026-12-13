import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../core/notifications/local_notifications.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/notifications/reminder_scheduler.dart';
import '../../core/settings/settings.dart';
import '../../data/models/localized.dart';
import '../../data/models/region.dart';
import '../../data/providers.dart';
import '../auth/auth_controller.dart';

class Span {
  const Span(this.number, this.name, this.endsAt);
  final int number;
  final LocalizedText name;
  final String? endsAt;
  factory Span.fromJson(Map j) => Span(j['number'] as int? ?? 0, LocalizedText.fromJson(j['name']), j['endsAt'] as String?);
}

class FestivalOnDay {
  const FestivalOnDay({required this.id, required this.slug, required this.name, this.description, required this.date, this.endDate, this.note, this.imageUrl});
  final String id, slug, date;
  final LocalizedText name;
  final LocalizedText? description, note;
  final String? endDate, imageUrl;
  factory FestivalOnDay.fromJson(Map j) => FestivalOnDay(
        id: j['id'] as String,
        slug: j['slug'] as String? ?? '',
        name: LocalizedText.fromJson(j['name']),
        description: LocalizedText.maybe(j['description']),
        date: j['date'] as String? ?? '',
        endDate: j['endDate'] as String?,
        note: LocalizedText.maybe(j['note']),
        imageUrl: j['imageUrl'] as String?,
      );
}

class PanjikaDay {
  const PanjikaDay({
    required this.date,
    this.sunrise,
    this.sunset,
    this.moonrise,
    this.moonset,
    required this.tithi,
    this.pakshaName,
    required this.tithis,
    required this.nakshatra,
    required this.nakshatras,
    this.rahuStart,
    this.rahuEnd,
    required this.special,
    this.note,
    required this.festivals,
  });
  final String date;
  final String? sunrise, sunset, moonrise, moonset, rahuStart, rahuEnd;
  final Span tithi, nakshatra;
  final LocalizedText? pakshaName, note;
  final List<Span> tithis, nakshatras;
  final List<(String key, LocalizedText name)> special;
  final List<FestivalOnDay> festivals;
  bool get marked => special.isNotEmpty || festivals.isNotEmpty;

  factory PanjikaDay.fromJson(Map j) {
    final rahu = j['rahuKaal'] as Map?;
    return PanjikaDay(
      date: j['date'] as String,
      sunrise: j['sunrise'] as String?,
      sunset: j['sunset'] as String?,
      moonrise: j['moonrise'] as String?,
      moonset: j['moonset'] as String?,
      tithi: Span.fromJson(j['tithi'] as Map),
      pakshaName: LocalizedText.maybe((j['tithi'] as Map)['pakshaName']),
      tithis: [for (final s in j['tithis'] as List? ?? const []) Span.fromJson(s as Map)],
      nakshatra: Span.fromJson(j['nakshatra'] as Map),
      nakshatras: [for (final s in j['nakshatras'] as List? ?? const []) Span.fromJson(s as Map)],
      rahuStart: rahu?['start'] as String?,
      rahuEnd: rahu?['end'] as String?,
      special: [for (final s in j['special'] as List? ?? const []) ((s as Map)['key'] as String, LocalizedText.fromJson(s['name']))],
      note: LocalizedText.maybe(j['note']),
      festivals: [for (final f in j['festivals'] as List? ?? const []) FestivalOnDay.fromJson(f as Map)],
    );
  }
}

class UpcomingEvent {
  const UpcomingEvent({required this.date, required this.type, required this.key, required this.name, this.festivalId});
  final String date, type, key;
  final LocalizedText name;
  final String? festivalId;
  factory UpcomingEvent.fromJson(Map j) => UpcomingEvent(
        date: j['date'] as String,
        type: j['type'] as String,
        key: j['key'] as String,
        name: LocalizedText.fromJson(j['name']),
        festivalId: (j['festival'] as Map?)?['id'] as String?,
      );
}

class FestivalItem {
  const FestivalItem({required this.id, required this.slug, required this.name, this.description, required this.kind, this.nextDate});
  final String id, slug, kind;
  final LocalizedText name;
  final LocalizedText? description;
  final String? nextDate;
  factory FestivalItem.fromJson(Map j) => FestivalItem(
        id: j['id'] as String,
        slug: j['slug'] as String? ?? '',
        name: LocalizedText.fromJson(j['name']),
        description: LocalizedText.maybe(j['description']),
        kind: j['kind'] as String? ?? '',
        nextDate: j['nextDate'] as String?,
      );
}

enum FestivalMode { all, subscribed, none }

class PanjikaSettings {
  const PanjikaSettings({this.festivals = FestivalMode.all, this.ekadashi = true, this.purnima = false, this.amavasya = false, this.daysBefore = 1, this.reminderTime = '07:00'});
  final FestivalMode festivals;
  final bool ekadashi, purnima, amavasya;
  final int daysBefore;
  final String reminderTime;

  bool special(String key) => switch (key) { 'ekadashi' => ekadashi, 'purnima' => purnima, 'amavasya' => amavasya, _ => false };

  PanjikaSettings copyWith({FestivalMode? festivals, bool? ekadashi, bool? purnima, bool? amavasya, int? daysBefore, String? reminderTime}) => PanjikaSettings(
        festivals: festivals ?? this.festivals,
        ekadashi: ekadashi ?? this.ekadashi,
        purnima: purnima ?? this.purnima,
        amavasya: amavasya ?? this.amavasya,
        daysBefore: daysBefore ?? this.daysBefore,
        reminderTime: reminderTime ?? this.reminderTime,
      );

  factory PanjikaSettings.fromJson(Map j) => PanjikaSettings(
        festivals: FestivalMode.values.asNameMap()[j['festivals']] ?? FestivalMode.all,
        ekadashi: j['ekadashi'] as bool? ?? true,
        purnima: j['purnima'] as bool? ?? false,
        amavasya: j['amavasya'] as bool? ?? false,
        daysBefore: (j['daysBefore'] as num?)?.toInt() ?? 1,
        reminderTime: ((j['reminderTime'] as String?) ?? '07:00').substring(0, 5),
      );

  Map<String, dynamic> toJson() =>
      {'festivals': festivals.name, 'ekadashi': ekadashi, 'purnima': purnima, 'amavasya': amavasya, 'daysBefore': daysBefore, 'reminderTime': reminderTime};
}

String isoDay(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

/// Region (id) used for panjika queries: the chosen one in settings, else the server default.
String? _region(Ref ref) => ref.watch(settingsProvider).regionId;

/// IANA zone the panjika times are shown in.
final panjikaTimezoneProvider = Provider<String?>((ref) {
  final id = ref.watch(settingsProvider).regionId;
  final regions = ref.watch(regionsProvider).value ?? const <Region>[];
  final r = regions.where((r) => r.id == id).firstOrNull ?? regions.where((r) => r.isDefault).firstOrNull;
  return r?.timezone ?? ref.watch(settingsProvider).timezone;
});

bool _tzReady = false;

/// "6:12 AM" for an ISO instant, in [zone] when known, else device time.
String panjikaTime(String? iso, String lang, String? zone) {
  if (iso == null) return '—';
  final at = DateTime.tryParse(iso);
  if (at == null) return '—';
  DateTime local = at.toLocal();
  if (zone != null) {
    try {
      if (!_tzReady) {
        tzdata.initializeTimeZones();
        _tzReady = true;
      }
      final z = tz.TZDateTime.from(at.toUtc(), tz.getLocation(zone));
      local = DateTime(z.year, z.month, z.day, z.hour, z.minute);
    } catch (_) {}
  }
  return DateFormat.jm(lang).format(local);
}

/// A month of panjika days, cached in prefs so the calendar opens offline.
final panjikaMonthProvider = FutureProvider.family<List<PanjikaDay>, (int, int)>((ref, ym) async {
  final region = _region(ref);
  final prefs = ref.watch(prefsProvider);
  final key = 'panjika.month.${region ?? 'auto'}.${ym.$1}-${ym.$2}';
  List<PanjikaDay> parse(Object? j) => [for (final d in j as List) PanjikaDay.fromJson(d as Map)];
  try {
    final j = await ref.watch(apiClientProvider).get<List<dynamic>>('/panjika/month', query: {'year': ym.$1, 'month': ym.$2, 'region': ?region});
    unawaited(prefs?.setString(key, jsonEncode(j)));
    return parse(j);
  } catch (e) {
    final cached = prefs?.getString(key);
    if (cached != null) return parse(jsonDecode(cached));
    rethrow;
  }
});

final upcomingProvider = FutureProvider<List<UpcomingEvent>>((ref) async {
  final region = _region(ref);
  final j = await ref.watch(apiClientProvider).get<List<dynamic>>('/panjika/upcoming', query: {'days': 60, 'region': ?region});
  return [for (final e in j) UpcomingEvent.fromJson(e as Map)];
});

final festivalListProvider = FutureProvider<List<FestivalItem>>((ref) async {
  final region = _region(ref);
  ref.watch(authProvider.select((a) => a is SignedIn));
  final j = await ref.watch(apiClientProvider).get<List<dynamic>>('/panjika/festivals', query: {'region': ?region});
  return [for (final e in j) FestivalItem.fromJson(e as Map)];
});

/// Followed festival ids (signed-in only), with optimistic follow/unfollow.
class SubscriptionsController extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    if (ref.watch(authProvider) is! SignedIn) return {};
    final j = await ref.watch(apiClientProvider).get<List<dynamic>>('/me/panjika/subscriptions');
    return {for (final s in j) (s as Map)['id'] as String};
  }

  Future<void> toggle(String id, bool follow) async {
    final prev = state.value ?? {};
    state = AsyncData(follow ? {...prev, id} : ({...prev}..remove(id)));
    try {
      final api = ref.read(apiClientProvider);
      follow ? await api.put<dynamic>('/panjika/festivals/$id/subscription') : await api.delete<dynamic>('/panjika/festivals/$id/subscription');
    } catch (_) {
      state = AsyncData(prev);
      rethrow;
    }
  }
}

final subscriptionsProvider = AsyncNotifierProvider<SubscriptionsController, Set<String>>(SubscriptionsController.new);

const _localSettingsKey = 'panjika.settings';

/// Reminder settings: the account's when signed in (cached), else kept on this device.
class PanjikaSettingsController extends AsyncNotifier<PanjikaSettings> {
  bool get _signedIn => ref.read(authProvider) is SignedIn;

  @override
  Future<PanjikaSettings> build() async {
    final signedIn = ref.watch(authProvider) is SignedIn;
    final prefs = ref.read(prefsProvider);
    PanjikaSettings? cached() {
      final raw = prefs?.getString(_localSettingsKey);
      return raw == null ? null : PanjikaSettings.fromJson(jsonDecode(raw) as Map);
    }

    if (!signedIn) return cached() ?? const PanjikaSettings();
    try {
      final s = PanjikaSettings.fromJson(await ref.read(apiClientProvider).get<Map<String, dynamic>>('/me/panjika/settings'));
      unawaited(prefs?.setString(_localSettingsKey, jsonEncode(s.toJson())));
      return s;
    } catch (e) {
      return cached() ?? (throw e);
    }
  }

  Future<void> save(PanjikaSettings s) async {
    var saved = s;
    if (_signedIn) saved = PanjikaSettings.fromJson(await ref.read(apiClientProvider).put<Map<String, dynamic>>('/me/panjika/settings', body: s.toJson()));
    await ref.read(prefsProvider)?.setString(_localSettingsKey, jsonEncode(saved.toJson()));
    state = AsyncData(saved);
  }
}

final panjikaSettingsProvider = AsyncNotifierProvider<PanjikaSettingsController, PanjikaSettings>(PanjikaSettingsController.new);

typedef PanjikaReminderTexts = ({String Function(int daysBefore) title, String Function(String date) payload});

/// Device reminders for upcoming festivals/special days per the settings (grouped per day).
List<ScheduledReminder> planPanjikaReminders(List<UpcomingEvent> events, PanjikaSettings s, Set<String> followed, PanjikaReminderTexts texts, String lang) {
  final byDate = <String, List<String>>{};
  for (final e in events) {
    final include = e.type == 'special'
        ? s.special(e.key)
        : s.festivals == FestivalMode.all || (s.festivals == FestivalMode.subscribed && followed.contains(e.festivalId));
    if (include) (byDate[e.date] ??= []).add(e.name.pick(lang));
  }
  final hm = s.reminderTime.split(':').map(int.parse).toList();
  return [
    for (final MapEntry(key: date, value: names) in byDate.entries)
      ScheduledReminder(
        id: reminderId(ReminderKind.festival, date),
        at: DateTime.parse(date).subtract(Duration(days: s.daysBefore)).copyWith(hour: hm[0], minute: hm[1]),
        title: texts.title(s.daysBefore),
        body: names.toSet().join(' · '),
        channel: NotifChannel.festivals,
        payload: texts.payload(date),
      ),
  ];
}

/// Schedule festival reminders on this device when the server can't push them (no push, or guest).
Future<int> syncPanjikaReminders(ProviderContainer ref, PanjikaReminderTexts texts) async {
  final scheduler = ref.read(reminderSchedulerProvider);
  final signedIn = ref.read(authProvider) is SignedIn;
  if (signedIn && ref.read(notificationServiceProvider).pushAvailable) {
    await scheduler.clear(ReminderKind.festival);
    return 0;
  }
  final settings = await ref.read(panjikaSettingsProvider.future);
  final events = await ref.read(upcomingProvider.future);
  final followed = settings.festivals == FestivalMode.subscribed ? await ref.read(subscriptionsProvider.future) : const <String>{};
  final plan = planPanjikaReminders(events, settings, followed, texts, ref.read(settingsProvider).languageCode);
  return scheduler.replace(ReminderKind.festival, plan);
}
