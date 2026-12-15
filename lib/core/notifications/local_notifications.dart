import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Android channels (users can mute each in system settings).
enum NotifChannel {
  reminders('upasona_reminders', 'Upasona reminders', Importance.high),
  festivals('festivals', 'Festivals & panjika', Importance.defaultImportance),
  general('general', 'General', Importance.defaultImportance);

  const NotifChannel(this.id, this.title, this.importance);
  final String id;
  final String title;
  final Importance importance;
}

/// Alarm sounds bundled with the app (Android `res/raw/NAME.m4a`, iOS `Runner/NAME.caf`, ≤30 s).
/// Matches UPASONA_SOUNDS on the server; `default` is the system sound.
const alarmSounds = ['conch', 'bell', 'temple_bell', 'flute', 'om', 'default'];

/// Android fixes a channel's sound when it is created, so each alarm sound has its own channel.
String alarmChannelId(String sound) => 'upasona_alarm_${alarmSounds.contains(sound) ? sound : 'default'}';

/// A stable short hash (FNV-1a), so a tone's channel id changes only when its file does.
String _hash(String s) {
  var h = 0x811c9dc5;
  for (final c in s.codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0xffffffff;
  }
  return h.toRadixString(36);
}

/// Each uploaded tone rings through its own channel (a channel's sound is fixed once created).
String toneChannelId(String sound, String location) => 'upasona_tone_${sound.replaceFirst('tone:', '').split('-').first}_${_hash(location)}';

/// Android FLAG_INSISTENT: the alarm sound repeats until the notification is opened or dismissed.
const _flagInsistent = 4;

/// A one-shot local notification at an absolute instant.
class ScheduledReminder {
  const ScheduledReminder({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
    this.channel = NotifChannel.reminders,
    this.payload,
    this.alarm = false,
    this.sound = 'default',
    this.toneLocation,
  });
  final int id;
  final DateTime at;
  final String title;
  final String body;
  final NotifChannel channel;

  /// An upasona alarm: its own sound, full-screen on a locked Android phone, time-sensitive on iOS.
  final bool alarm;

  /// One of [alarmSounds], or `tone:<id>` for a tone the organisation uploaded; used when [alarm] is set.
  final String sound;

  /// Where an uploaded tone is on this phone (Android media URI, iOS Library/Sounds file name).
  final String? toneLocation;

  /// Route opened when tapped (e.g. `/practice/upasona`).
  final String? payload;
}

/// Device notifications: immediate, scheduled (exact when allowed), and taps.
abstract class LocalNotifications {
  Future<void> init();
  Stream<String> get taps;
  Future<String?> launchPayload();
  Future<void> show(int id, String title, String body, {NotifChannel channel = NotifChannel.general, String? payload});
  Future<void> schedule(ScheduledReminder r);
  Future<void> cancel(int id);
  Future<Set<int>> pendingIds();

  /// Android 12+: exact alarms need the user's permission (SCHEDULE_EXACT_ALARM).
  Future<bool> canScheduleExact();
  Future<bool> requestExact();

  /// Android 14+: showing the alarm over the lock screen needs USE_FULL_SCREEN_INTENT, which the
  /// user can turn off. Opens the system page for it; true when allowed (or not needed).
  Future<bool> requestFullScreen();
}

class PluginLocalNotifications implements LocalNotifications {
  final _plugin = FlutterLocalNotificationsPlugin();
  final _taps = StreamController<String>.broadcast();
  Future<void>? _ready;

  bool get _schedules => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  @override
  Stream<String> get taps => _taps.stream;

  @override
  Future<void> init() => _ready ??= _init();

  Future<void> _init() async {
    tzdata.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier));
    } catch (_) {
      // Unknown zone: instants are still exact because reminders are scheduled from UTC.
    }
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false),
        ),
        onDidReceiveNotificationResponse: (r) {
          if (r.payload?.isNotEmpty ?? false) _taps.add(r.payload!);
        },
      );
      for (final c in NotifChannel.values) {
        await _android?.createNotificationChannel(AndroidNotificationChannel(c.id, c.title, importance: c.importance));
      }
      for (final s in alarmSounds) {
        await _android?.createNotificationChannel(AndroidNotificationChannel(
          alarmChannelId(s),
          'Upasona alarm ($s)',
          description: 'Morning and evening upasona alarms',
          importance: Importance.max,
          sound: s == 'default' ? null : RawResourceAndroidNotificationSound(s),
          audioAttributesUsage: AudioAttributesUsage.alarm,
        ));
      }
    } catch (e) {
      debugPrint('local notifications unavailable: $e');
    }
  }

  NotificationDetails _details(NotifChannel c) => NotificationDetails(
        android: AndroidNotificationDetails(c.id, c.title, importance: c.importance, priority: c == NotifChannel.reminders ? Priority.high : Priority.defaultPriority),
        iOS: const DarwinNotificationDetails(),
      );

  @override
  Future<String?> launchPayload() async {
    if (!_schedules) return null;
    await init();
    final d = await _plugin.getNotificationAppLaunchDetails();
    return d?.didNotificationLaunchApp ?? false ? d!.notificationResponse?.payload : null;
  }

  @override
  Future<void> show(int id, String title, String body, {NotifChannel channel = NotifChannel.general, String? payload}) async {
    await init();
    try {
      await _plugin.show(id: id, title: title, body: body, notificationDetails: _details(channel), payload: payload);
    } catch (e) {
      debugPrint('show failed: $e');
    }
  }

  NotificationDetails _alarmDetails(String sound, {String? toneLocation}) {
    final tone = toneLocation != null && sound.startsWith('tone:');
    // An uploaded tone that is not on this phone rings the conch instead.
    final bundled = alarmSounds.contains(sound) ? sound : 'conch';
    return NotificationDetails(
        android: AndroidNotificationDetails(
          tone ? toneChannelId(sound, toneLocation) : alarmChannelId(bundled),
          tone ? 'Upasona alarm (your tone)' : 'Upasona alarm ($bundled)',
          importance: Importance.max,
          priority: Priority.max,
          category: AndroidNotificationCategory.alarm,
          fullScreenIntent: true,
          audioAttributesUsage: AudioAttributesUsage.alarm,
          additionalFlags: Int32List.fromList([_flagInsistent]),
          visibility: NotificationVisibility.public,
        ),
        iOS: DarwinNotificationDetails(
          presentSound: true,
          sound: tone ? toneLocation : (bundled == 'default' ? null : '$bundled.caf'),
          interruptionLevel: InterruptionLevel.timeSensitive,
        ),
      );
  }

  /// Creates the channel for an uploaded tone (no-op when it exists).
  Future<void> _toneChannel(String sound, String location) async {
    await _android?.createNotificationChannel(AndroidNotificationChannel(
      toneChannelId(sound, location),
      'Upasona alarm (your tone)',
      description: 'Morning and evening upasona alarms',
      importance: Importance.max,
      sound: UriAndroidNotificationSound(location),
      audioAttributesUsage: AudioAttributesUsage.alarm,
    ));
  }

  @override
  Future<void> schedule(ScheduledReminder r) async {
    if (!_schedules) return;
    await init();
    if (r.alarm && r.toneLocation != null && r.sound.startsWith('tone:')) await _toneChannel(r.sound, r.toneLocation!);
    await _plugin.zonedSchedule(
      id: r.id,
      scheduledDate: tz.TZDateTime.from(r.at.toUtc(), tz.UTC),
      notificationDetails: r.alarm ? _alarmDetails(r.sound, toneLocation: r.toneLocation) : _details(r.channel),
      androidScheduleMode: await canScheduleExact() ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
      title: r.title,
      body: r.body,
      payload: r.payload,
    );
  }

  @override
  Future<void> cancel(int id) async {
    if (!_schedules) return;
    await init();
    await _plugin.cancel(id: id);
  }

  @override
  Future<Set<int>> pendingIds() async {
    if (!_schedules) return {};
    await init();
    return {for (final p in await _plugin.pendingNotificationRequests()) p.id};
  }

  @override
  Future<bool> canScheduleExact() async => defaultTargetPlatform != TargetPlatform.android || kIsWeb || (await _android?.canScheduleExactNotifications() ?? false);

  @override
  Future<bool> requestExact() async => defaultTargetPlatform != TargetPlatform.android || kIsWeb || (await _android?.requestExactAlarmsPermission() ?? false);

  @override
  Future<bool> requestFullScreen() async => defaultTargetPlatform != TargetPlatform.android || kIsWeb || (await _android?.requestFullScreenIntentPermission() ?? false);
}

/// Test double that records what would be shown/scheduled.
class MemoryLocalNotifications implements LocalNotifications {
  final scheduled = <int, ScheduledReminder>{};
  final shown = <(int, String, String?)>[];
  final tapController = StreamController<String>.broadcast();
  bool exact = true;
  String? launch;

  @override
  Future<void> init() async {}
  @override
  Stream<String> get taps => tapController.stream;
  @override
  Future<String?> launchPayload() async => launch;
  @override
  Future<void> show(int id, String title, String body, {NotifChannel channel = NotifChannel.general, String? payload}) async => shown.add((id, title, payload));
  @override
  Future<void> schedule(ScheduledReminder r) async => scheduled[r.id] = r;
  @override
  Future<void> cancel(int id) async => scheduled.remove(id);
  @override
  Future<Set<int>> pendingIds() async => scheduled.keys.toSet();
  @override
  Future<bool> canScheduleExact() async => exact;
  @override
  Future<bool> requestExact() async => exact = true;
  bool fullScreen = true;
  @override
  Future<bool> requestFullScreen() async => fullScreen = true;
}
