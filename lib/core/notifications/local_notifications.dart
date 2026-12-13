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

/// A one-shot local notification at an absolute instant.
class ScheduledReminder {
  const ScheduledReminder({required this.id, required this.at, required this.title, required this.body, this.channel = NotifChannel.reminders, this.payload});
  final int id;
  final DateTime at;
  final String title;
  final String body;
  final NotifChannel channel;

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

  @override
  Future<void> schedule(ScheduledReminder r) async {
    if (!_schedules) return;
    await init();
    await _plugin.zonedSchedule(
      id: r.id,
      scheduledDate: tz.TZDateTime.from(r.at.toUtc(), tz.UTC),
      notificationDetails: _details(r.channel),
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
}
