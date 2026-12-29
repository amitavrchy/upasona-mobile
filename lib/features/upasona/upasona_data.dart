import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:uuid/uuid.dart';

import '../../core/notifications/alarm_tones.dart';
import '../../core/notifications/local_notifications.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/notifications/reminder_scheduler.dart';
import '../../core/settings/settings.dart';
import '../../data/providers.dart';
import '../../data/sync/sync_providers.dart';
import '../auth/auth_controller.dart';
import 'upasona_models.dart';

bool _signedIn(Ref ref) => ref.watch(authProvider) is SignedIn;

/// How many days of the timetable are kept on the phone for days without internet.
const savedScheduleDays = 14;

/// The coming days' timetable, one request for everything that needs it so one saved copy serves all.
Future<({UpasonaSchedule data, DateTime? savedAt})> fetchUpasonaSchedule(T Function<T>(ProviderListenable<T> p) read) async {
  final signedIn = read(authProvider) is SignedIn;
  final r = await read(apiClientProvider).fetch<Map<String, dynamic>>(signedIn ? '/upasona/my-schedule' : '/upasona/schedule', query: {
    'days': savedScheduleDays,
    if (!signedIn) 'regionId': read(settingsProvider).regionId,
  });
  return (data: UpasonaSchedule.fromJson(r.data), savedAt: r.savedAt);
}

String _date(DateTime x) => '${x.year.toString().padLeft(4, '0')}-${x.month.toString().padLeft(2, '0')}-${x.day.toString().padLeft(2, '0')}';

/// Today's two sessions: the account's view when signed in, else derived from the public schedule.
class UpasonaTodayNotifier extends AsyncNotifier<UpasonaToday> {
  @override
  Future<UpasonaToday> build() async {
    final api = ref.watch(apiClientProvider);
    if (!_signedIn(ref)) {
      ref.watch(settingsProvider.select((s) => s.regionId));
      final r = await fetchUpasonaSchedule(ref.read);
      final now = clock.now();
      return r.data.guestToday(now, date: r.savedAt == null ? null : _date(now));
    }
    // A pull that brought upasona logs from another device refreshes today.
    final sub = ref.watch(syncEngineProvider).changes.where((c) => c.remote && c.domains.contains('upasona_logs')).listen((_) => ref.invalidateSelf());
    ref.onDispose(sub.cancel);
    final r = await api.fetch<Map<String, dynamic>>('/upasona/today');
    final today = UpasonaToday.fromJson(r.data);
    if (r.savedAt == null) {
      // Keep the coming days too, for when there is no internet.
      if (api.cache != null) fetchUpasonaSchedule(ref.read).ignore();
      return today;
    }
    return _offlineToday(today);
  }

  /// A saved copy is only today's on the day it was saved; later days come from the timetable.
  Future<UpasonaToday> _offlineToday(UpasonaToday saved) async {
    final now = clock.now();
    final date = _date(now);
    final logs = [
      for (final r in await ref.read(syncEngineProvider).records('upasona_logs'))
        if (r['date'] == date && r['id'] is String && r['slot'] is String && r['status'] is String) UpasonaLog.fromJson(r),
    ];
    if (saved.date.compareTo(date) >= 0) return saved.broughtUpTo(now, logs);
    final schedule = (await fetchUpasonaSchedule(ref.read)).data;
    // Slots switched off in the settings stay off.
    final off = {for (final s in saved.slots) if (s.state == SlotState.disabled) s.slot};
    var day = schedule.today(now, date: date, guest: false);
    for (final s in day.slots.where((s) => off.contains(s.slot))) {
      day = day.replaceSlot(TodaySlot(slot: s.slot, state: SlotState.disabled, schedule: s.schedule, session: s.session));
    }
    return day.broughtUpTo(now, logs);
  }

  /// Complete or skip a slot. Goes through the sync outbox (offline-safe, applied once).
  Future<void> log(Slot slot, String status, {int durationSeconds = 0, String? sessionId}) async {
    final today = state.value;
    if (today == null) return;
    final now = clock.now().toUtc();
    final record = {
      'id': const Uuid().v4(),
      'date': today.date,
      'slot': slot.name,
      'status': status,
      'sessionId': sessionId,
      'durationSeconds': durationSeconds.clamp(0, 14400),
      if (status == 'completed') 'completedAt': now.toIso8601String(),
      'clientUpdatedAt': now.toIso8601String(),
    };
    await ref.read(syncEngineProvider).enqueue('upasona_logs', record);
    final s = today.slots.firstWhere((x) => x.slot == slot);
    state = AsyncData(today.replaceSlot(s.withLog(UpasonaLog.fromJson(record))));
    ref.invalidate(upasonaStatsProvider);
    ref.invalidate(upasonaRecordProvider);
  }

  /// Undo (online: the server removes it on every device).
  Future<void> undo(String logId) async {
    await ref.read(apiClientProvider).delete<Object?>('/upasona/logs/$logId');
    ref.invalidateSelf();
    ref.invalidate(upasonaStatsProvider);
    ref.invalidate(upasonaRecordProvider);
    await future;
  }
}

final upasonaTodayProvider = AsyncNotifierProvider<UpasonaTodayNotifier, UpasonaToday>(UpasonaTodayNotifier.new);

final upasonaStatsProvider = FutureProvider<UpasonaStats?>((ref) async {
  if (!_signedIn(ref)) return null;
  return UpasonaStats.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/upasona/stats'));
});

/// Month calendar, keyed by the month's first day.
final upasonaHistoryProvider = FutureProvider.family<List<HistoryDay>, DateTime>((ref, month) async {
  if (!_signedIn(ref)) return const [];
  final r = monthRange(month);
  final j = await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/upasona/history', query: {'from': r.from, 'to': r.to});
  return [for (final d in j['days'] as List) HistoryDay.fromJson((d as Map).cast<String, dynamic>())];
});

class UpasonaPrefsNotifier extends AsyncNotifier<UpasonaPrefs> {
  @override
  Future<UpasonaPrefs> build() async {
    if (!_signedIn(ref)) return const UpasonaPrefs();
    return UpasonaPrefs.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/upasona/settings'));
  }

  Future<void> save(UpasonaPrefs p) async {
    final j = await ref.read(apiClientProvider).put<Map<String, dynamic>>('/upasona/settings', body: {...p.toJson(), 'clientUpdatedAt': clock.now().toUtc().toIso8601String()});
    state = AsyncData(UpasonaPrefs.fromJson(j));
    ref.invalidate(upasonaTodayProvider);
  }
}

/// The last 20 weeks, oldest first, for the practice calendar on Today.
final upasonaRecordProvider = FutureProvider<List<HistoryDay>>((ref) async {
  if (!_signedIn(ref)) return const [];
  final now = clock.now();
  final j = await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/upasona/history', query: {'from': _date(now.subtract(const Duration(days: 139))), 'to': _date(now)}, savedAs: 'last-20-weeks');
  return [for (final x in j['days'] as List) HistoryDay.fromJson((x as Map).cast<String, dynamic>())];
});

final upasonaPrefsProvider = AsyncNotifierProvider<UpasonaPrefsNotifier, UpasonaPrefs>(UpasonaPrefsNotifier.new);

/// Localized reminder text, supplied by the UI.
typedef AlarmTexts = ({String Function(Slot) title, String body, String preTitle});

const preReminderMinutes = 10;

/// Local alarms for the coming days: one per enabled slot on its weekdays (plus an optional
/// pre-reminder), skipping slots already logged today.
/// [tones]: where the uploaded tones chosen in [prefs] are on this phone (`tone:<id>` → location).
List<ScheduledReminder> planUpasonaAlarms(UpasonaSchedule schedule, UpasonaPrefs prefs, AlarmTexts texts, {UpasonaToday? today, Map<String, String> tones = const {}}) {
  final out = <ScheduledReminder>[];
  for (final day in schedule.days) {
    for (final slot in Slot.values) {
      final e = day.entries[slot];
      final p = prefs.of(slot);
      if (e == null || !p.enabled || !p.days.contains(weekdayOf(day.date))) continue;
      if (today != null && today.date == day.date && today.slots.any((s) => s.slot == slot && s.log != null)) continue;
      final at = alarmAt(e, p);
      final route = '/upasona/session/${slot.name}';
      out.add(ScheduledReminder(
        id: reminderId(ReminderKind.upasona, '${day.date}:${slot.name}'),
        at: at,
        title: texts.title(slot),
        body: texts.body,
        payload: route,
        alarm: true,
        sound: p.sound,
        toneLocation: tones[p.sound],
      ));
      if (p.preReminder) {
        out.add(ScheduledReminder(
          id: reminderId(ReminderKind.upasona, '${day.date}:${slot.name}:pre'),
          at: at.subtract(Duration(minutes: p.preReminderMinutes ?? preReminderMinutes)),
          title: texts.preTitle,
          body: texts.title(slot),
          payload: route,
        ));
      }
    }
  }
  return out;
}

/// Fetch the coming days and (re)schedule upasona alarms on this device. Returns how many are set.
/// Pass `ProviderScope.containerOf(context)` from widgets.
Future<int> syncUpasonaAlarms(ProviderContainer ref, AlarmTexts texts) async {
  final signedIn = ref.read(authProvider) is SignedIn;
  final schedule = (await fetchUpasonaSchedule(ref.read)).data;
  final prefs = signedIn ? await ref.read(upasonaPrefsProvider.future) : const UpasonaPrefs();
  final today = ref.read(upasonaTodayProvider).value;
  final tones = await resolveToneLocations(ref, [prefs.morning.sound, prefs.evening.sound]);
  final plan = planUpasonaAlarms(schedule, prefs, texts, today: today, tones: tones);
  return ref.read(reminderSchedulerProvider).replace(ReminderKind.upasona, plan);
}
