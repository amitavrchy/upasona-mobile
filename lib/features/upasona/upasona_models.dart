import '../../data/models/localized.dart';

enum Slot { morning, evening }

enum SlotState { completed, skipped, unscheduled, disabled, upcoming, open, missed }

Slot? slotOf(Object? v) => Slot.values.where((s) => s.name == v).firstOrNull;
LocalizedText? _lt(Object? v) => v == null ? null : LocalizedText.fromJson(v);
Map<String, dynamic> _m(Object? v) => (v as Map).cast<String, dynamic>();

class UpasonaSession {
  const UpasonaSession({required this.id, required this.slot, required this.title, this.lyrics, this.transliteration, this.meaning, this.audioUrl, this.durationSeconds, this.attribution});
  final String id;
  final Slot slot;
  final LocalizedText title;
  final LocalizedText? lyrics;
  final LocalizedText? transliteration;
  final LocalizedText? meaning;
  final String? audioUrl;
  final int? durationSeconds;
  final String? attribution;

  factory UpasonaSession.fromJson(Map<String, dynamic> j) => UpasonaSession(
        id: j['id'] as String,
        slot: slotOf(j['slot']) ?? Slot.morning,
        title: LocalizedText.fromJson(j['title']),
        lyrics: _lt(j['lyrics']),
        transliteration: _lt(j['transliteration']),
        meaning: _lt(j['meaning']),
        audioUrl: j['audioUrl'] as String?,
        durationSeconds: (j['durationSeconds'] as num?)?.toInt(),
        attribution: j['attribution'] as String?,
      );
}

/// The sunrise or sunset a session is timed by, and the minutes from it (negative = before).
class SunTime {
  const SunTime({required this.sunrise, required this.at, required this.offsetMinutes});
  final bool sunrise;
  final DateTime at;
  final int offsetMinutes;

  static SunTime? maybe(Object? v) {
    if (v == null) return null;
    final j = _m(v);
    return SunTime(sunrise: j['event'] == 'sunrise', at: DateTime.parse(j['at'] as String), offsetMinutes: (j['offsetMinutes'] as num?)?.toInt() ?? 0);
  }
}

class ScheduleEntry {
  const ScheduleEntry({required this.time, required this.startsAt, required this.windowMinutes, this.sessionId, this.sun});
  final String time; // HH:mm in the region's timezone
  final DateTime startsAt;
  final int windowMinutes;
  final String? sessionId;

  /// Null when the organisation typed the time itself.
  final SunTime? sun;

  /// Where a slot that is not logged stands at [now].
  SlotState stateAt(DateTime now) =>
      now.isBefore(startsAt) ? SlotState.upcoming : (!now.isAfter(startsAt.add(Duration(minutes: windowMinutes))) ? SlotState.open : SlotState.missed);

  factory ScheduleEntry.fromJson(Map<String, dynamic> j) => ScheduleEntry(
        time: (j['time'] as String).substring(0, 5),
        startsAt: DateTime.parse(j['startsAt'] as String),
        windowMinutes: (j['windowMinutes'] as num?)?.toInt() ?? 60,
        sessionId: j['sessionId'] as String?,
        sun: SunTime.maybe(j['sun']),
      );
}

class UpasonaLog {
  const UpasonaLog({required this.id, required this.date, required this.slot, required this.status, this.completedAt, this.durationSeconds = 0});
  final String id;
  final String date;
  final Slot slot;
  final String status; // completed | skipped
  final DateTime? completedAt;
  final int durationSeconds;

  factory UpasonaLog.fromJson(Map<String, dynamic> j) => UpasonaLog(
        id: j['id'] as String,
        date: j['date'] as String,
        slot: slotOf(j['slot']) ?? Slot.morning,
        status: j['status'] as String,
        completedAt: j['completedAt'] == null ? null : DateTime.tryParse(j['completedAt'] as String),
        durationSeconds: (j['durationSeconds'] as num?)?.toInt() ?? 0,
      );
}

class TodaySlot {
  const TodaySlot({required this.slot, required this.state, this.schedule, this.alarmAt, this.session, this.log});
  final Slot slot;
  final SlotState state;
  final ScheduleEntry? schedule;
  final DateTime? alarmAt;
  final UpasonaSession? session;
  final UpasonaLog? log;

  TodaySlot withLog(UpasonaLog l) => TodaySlot(
      slot: slot, state: l.status == 'completed' ? SlotState.completed : SlotState.skipped, schedule: schedule, alarmAt: alarmAt, session: session, log: l);

  factory TodaySlot.fromJson(Map<String, dynamic> j) => TodaySlot(
        slot: slotOf(j['slot']) ?? Slot.morning,
        state: SlotState.values.where((s) => s.name == j['state']).firstOrNull ?? SlotState.unscheduled,
        schedule: j['schedule'] == null ? null : ScheduleEntry.fromJson(_m(j['schedule'])),
        alarmAt: j['alarmAt'] == null ? null : DateTime.tryParse(j['alarmAt'] as String),
        session: j['session'] == null ? null : UpasonaSession.fromJson(_m(j['session'])),
        log: j['log'] == null ? null : UpasonaLog.fromJson(_m(j['log'])),
      );
}

class BenefitCard {
  const BenefitCard({required this.title, this.quote, this.body, this.reference});
  final LocalizedText title;
  final LocalizedText? quote;
  final LocalizedText? body;
  final String? reference;
  factory BenefitCard.fromJson(Map<String, dynamic> j) =>
      BenefitCard(title: LocalizedText.fromJson(j['title']), quote: _lt(j['quote']), body: _lt(j['body']), reference: j['reference'] as String?);
}

class UpasonaToday {
  const UpasonaToday({required this.date, required this.regionName, required this.timezone, required this.slots, this.benefitCard, this.guest = false});
  final String date;
  final LocalizedText regionName;
  final String timezone;
  final List<TodaySlot> slots;
  final BenefitCard? benefitCard;
  final bool guest;

  UpasonaToday replaceSlot(TodaySlot s) => UpasonaToday(
      date: date, regionName: regionName, timezone: timezone, slots: [for (final x in slots) x.slot == s.slot ? s : x], benefitCard: benefitCard, guest: guest);

  /// A saved copy brought up to [now]: slots move on with the clock, and [logs] (synced or
  /// still waiting to be sent) of this date are shown.
  UpasonaToday broughtUpTo(DateTime now, Iterable<UpasonaLog> logs) => UpasonaToday(
        date: date,
        regionName: regionName,
        timezone: timezone,
        benefitCard: benefitCard,
        guest: guest,
        slots: [
          for (final s in slots)
            if (logs.where((l) => l.date == date && l.slot == s.slot).lastOrNull case final log?)
              s.withLog(log)
            else if (s.schedule != null && const {SlotState.upcoming, SlotState.open, SlotState.missed}.contains(s.state))
              TodaySlot(slot: s.slot, state: s.schedule!.stateAt(now), schedule: s.schedule, alarmAt: s.alarmAt, session: s.session)
            else
              s,
        ],
      );

  factory UpasonaToday.fromJson(Map<String, dynamic> j) {
    final region = _m(j['region']);
    return UpasonaToday(
      date: j['date'] as String,
      regionName: LocalizedText.fromJson(region['name']),
      timezone: region['timezone'] as String? ?? 'Asia/Dhaka',
      slots: [for (final s in j['slots'] as List) TodaySlot.fromJson(_m(s))],
      benefitCard: j['benefitCard'] == null ? null : BenefitCard.fromJson(_m(j['benefitCard'])),
    );
  }
}

/// `GET /upasona/schedule` / `my-schedule`.
class UpasonaSchedule {
  const UpasonaSchedule({required this.regionName, required this.timezone, required this.days, required this.sessions});
  final LocalizedText regionName;
  final String timezone;
  final List<({String date, Map<Slot, ScheduleEntry?> entries})> days;
  final Map<String, UpasonaSession> sessions;

  factory UpasonaSchedule.fromJson(Map<String, dynamic> j) {
    final region = _m(j['region']);
    return UpasonaSchedule(
      regionName: LocalizedText.fromJson(region['name']),
      timezone: region['timezone'] as String? ?? 'Asia/Dhaka',
      days: [
        for (final d in j['days'] as List)
          (
            date: _m(d)['date'] as String,
            entries: {for (final s in Slot.values) s: _m(d)[s.name] == null ? null : ScheduleEntry.fromJson(_m(_m(d)[s.name]))},
          ),
      ],
      sessions: {for (final e in _m(j['sessions'] ?? {}).entries) e.key: UpasonaSession.fromJson(_m(e.value))},
    );
  }

  Map<Slot, ScheduleEntry?>? dayOf(String date) => days.where((d) => d.date == date).firstOrNull?.entries;

  /// Guests have no /upasona/today: derive it from the first schedule day (no logs), or from
  /// [date] in a schedule saved on an earlier day.
  UpasonaToday guestToday(DateTime now, {String? date}) => today(now, date: date ?? days.firstOrNull?.date ?? '');

  UpasonaToday today(DateTime now, {required String date, bool guest = true}) {
    final entries = dayOf(date);
    return UpasonaToday(
      date: date,
      regionName: regionName,
      timezone: timezone,
      guest: guest,
      slots: [
        for (final slot in Slot.values)
          () {
            final e = entries?[slot];
            return TodaySlot(slot: slot, state: e == null ? SlotState.unscheduled : e.stateAt(now), schedule: e, alarmAt: e?.startsAt, session: e?.sessionId == null ? null : sessions[e!.sessionId]);
          }(),
      ],
    );
  }
}

class SlotPrefs {
  const SlotPrefs({
    this.enabled = true,
    this.offsetMinutes = 0,
    this.windowStart,
    this.windowEnd,
    this.sound = 'default',
    this.preReminder = false,
    this.preReminderMinutes,
    this.days = const [0, 1, 2, 3, 4, 5, 6],
  });
  final bool enabled;

  /// Minutes from the scheduled time; negative rings early (up to three hours).
  final int offsetMinutes;
  final String? windowStart;
  final String? windowEnd;
  final String sound;
  final bool preReminder;

  /// How long before the alarm the early reminder comes; null uses the organisation's setting.
  final int? preReminderMinutes;
  final List<int> days; // 0 = Sunday

  factory SlotPrefs.fromJson(Map<String, dynamic> j) {
    final w = j['window'] as Map?;
    return SlotPrefs(
      enabled: j['enabled'] as bool? ?? true,
      offsetMinutes: (j['offsetMinutes'] as num?)?.toInt() ?? 0,
      windowStart: (w?['start'] as String?)?.substring(0, 5),
      windowEnd: (w?['end'] as String?)?.substring(0, 5),
      sound: j['sound'] as String? ?? 'default',
      preReminder: j['preReminder'] as bool? ?? false,
      preReminderMinutes: (j['preReminderMinutes'] as num?)?.toInt(),
      days: [for (final d in (j['days'] as List? ?? const [0, 1, 2, 3, 4, 5, 6])) (d as num).toInt()],
    );
  }

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'offsetMinutes': offsetMinutes,
        'window': windowStart != null && windowEnd != null ? {'start': windowStart, 'end': windowEnd} : null,
        'sound': sound,
        'preReminder': preReminder,
        'preReminderMinutes': preReminderMinutes,
        'days': days,
      };

  SlotPrefs copyWith({bool? enabled, int? offsetMinutes, bool? preReminder, int? preReminderMinutes, List<int>? days, String? sound}) => SlotPrefs(
        enabled: enabled ?? this.enabled,
        offsetMinutes: offsetMinutes ?? this.offsetMinutes,
        windowStart: windowStart,
        windowEnd: windowEnd,
        sound: sound ?? this.sound,
        preReminder: preReminder ?? this.preReminder,
        preReminderMinutes: preReminderMinutes ?? this.preReminderMinutes,
        days: days ?? this.days,
      );
}

class UpasonaPrefs {
  const UpasonaPrefs({this.morning = const SlotPrefs(), this.evening = const SlotPrefs(), this.snoozeMinutes = 5, this.missedNudge = true});
  final SlotPrefs morning;
  final SlotPrefs evening;
  final int snoozeMinutes;
  final bool missedNudge;

  SlotPrefs of(Slot s) => s == Slot.morning ? morning : evening;

  factory UpasonaPrefs.fromJson(Map<String, dynamic> j) => UpasonaPrefs(
        morning: SlotPrefs.fromJson(_m(j['morning'] ?? {})),
        evening: SlotPrefs.fromJson(_m(j['evening'] ?? {})),
        snoozeMinutes: (j['snoozeMinutes'] as num?)?.toInt() ?? 5,
        missedNudge: j['missedNudge'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {'morning': morning.toJson(), 'evening': evening.toJson(), 'snoozeMinutes': snoozeMinutes, 'missedNudge': missedNudge};

  UpasonaPrefs copyWith({SlotPrefs? morning, SlotPrefs? evening, int? snoozeMinutes, bool? missedNudge}) => UpasonaPrefs(
        morning: morning ?? this.morning,
        evening: evening ?? this.evening,
        snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
        missedNudge: missedNudge ?? this.missedNudge,
      );

  UpasonaPrefs withSlot(Slot s, SlotPrefs p) => s == Slot.morning ? copyWith(morning: p) : copyWith(evening: p);
}

class UpasonaStats {
  const UpasonaStats({this.currentStreak = 0, this.longestStreak = 0, this.daysPracticed = 0, this.totalSessions = 0, this.totalMinutes = 0, this.monthRate = 0});
  final int currentStreak;
  final int longestStreak;
  final int daysPracticed;
  final int totalSessions;
  final int totalMinutes;
  final double monthRate; // 0..1

  factory UpasonaStats.fromJson(Map<String, dynamic> j) {
    int n(String k) => (j[k] as num?)?.toInt() ?? 0;
    final month = j['thisMonth'] is Map ? _m(j['thisMonth']) : const <String, dynamic>{};
    final rate = (month['completionRate'] as num?)?.toDouble() ?? 0;
    return UpasonaStats(
      currentStreak: n('currentStreak'),
      longestStreak: n('longestStreak'),
      daysPracticed: n('daysPracticed'),
      totalSessions: n('totalSessions'),
      totalMinutes: n('totalMinutes'),
      monthRate: rate > 1 ? rate / 100 : rate,
    );
  }
}

enum DayStatus { green, yellow, red, skipped, pending, none }

class HistoryDay {
  const HistoryDay({required this.date, required this.status, this.minutes = 0});
  final String date;
  final DayStatus status;
  final int minutes;
  factory HistoryDay.fromJson(Map<String, dynamic> j) => HistoryDay(
        date: j['date'] as String,
        status: DayStatus.values.where((s) => s.name == j['status']).firstOrNull ?? DayStatus.none,
        minutes: (j['minutes'] as num?)?.toInt() ?? 0,
      );
}

/// Alarm instant: scheduled time + the user's offset, clamped into their window (mirrors the API).
DateTime alarmAt(ScheduleEntry e, SlotPrefs p) {
  int mins(String hm) => int.parse(hm.substring(0, 2)) * 60 + int.parse(hm.substring(3, 5));
  final base = mins(e.time);
  var m = base + p.offsetMinutes;
  if (p.windowStart != null && p.windowEnd != null) {
    final s = mins(p.windowStart!), end = mins(p.windowEnd!);
    if (s <= end) m = m.clamp(s, end);
  }
  return e.startsAt.add(Duration(minutes: m - base));
}

/// Weekday of a yyyy-mm-dd date, 0 = Sunday.
int weekdayOf(String date) => DateTime.parse('${date}T00:00:00Z').weekday % 7;

/// 1st and last day of the month containing [date] (yyyy-mm-dd).
({String from, String to}) monthRange(DateTime month) {
  String f(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  return (from: f(DateTime.utc(month.year, month.month, 1)), to: f(DateTime.utc(month.year, month.month + 1, 0)));
}
