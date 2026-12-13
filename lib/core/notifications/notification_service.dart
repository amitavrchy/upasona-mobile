import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/api_client.dart';
import '../../data/api_exception.dart';
import '../../data/providers.dart';
import '../settings/settings.dart';
import 'local_notifications.dart';
import 'push_messaging.dart';
import 'reminder_scheduler.dart';

final localNotificationsProvider = Provider<LocalNotifications>((ref) => PluginLocalNotifications());
final pushMessagingProvider = Provider<PushMessaging>((ref) => FirebasePushMessaging());
final reminderSchedulerProvider = Provider<ReminderScheduler>((ref) => ReminderScheduler(ref.watch(localNotificationsProvider)));

String get _platform => kIsWeb ? 'web' : (defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android');

/// Ties push + local notifications to the session: registers the FCM token with the API while
/// signed in, shows foreground pushes as local notifications, and emits routes to open on tap.
class NotificationService {
  NotificationService({required this.local, required this.push, required this.api, required this.locale, required this.timezone});

  final LocalNotifications local;
  final PushMessaging push;
  final ApiClient api;
  final String Function() locale;
  final String? Function() timezone;

  final _open = StreamController<String>.broadcast();
  final _subs = <StreamSubscription<Object?>>[];
  bool _pushReady = false;
  String? _registered;

  /// Routes to navigate to (notification taps, pushes opened from the tray).
  Stream<String> get routes => _open.stream;
  bool get pushAvailable => _pushReady;

  Future<void> start() async {
    await local.init();
    _subs.add(local.taps.listen(_open.add));
    final launch = await local.launchPayload();
    if (launch != null) scheduleMicrotask(() => _open.add(launch));

    _pushReady = await push.init();
    if (!_pushReady) return;
    _subs
      ..add(push.onForeground.listen((m) {
        if (m.title != null || m.body != null) {
          unawaited(local.show(m.hashCode & 0x7fffffff, m.title ?? '', m.body ?? '', payload: m.route));
        }
      }))
      ..add(push.onOpened.listen((m) => m.route != null ? _open.add(m.route!) : null))
      ..add(push.onTokenRefresh.listen((t) => _registered != null ? unawaited(_register(t)) : null));
    final initial = await push.initialMessage();
    if (initial?.route != null) scheduleMicrotask(() => _open.add(initial!.route!));
  }

  /// Call after sign-in (and after permission is granted).
  Future<void> registerDevice() async {
    if (!_pushReady) return;
    final t = await push.token();
    if (t != null) await _register(t);
  }

  Future<void> _register(String token) async {
    try {
      await api.post<Object?>('/notifications/devices', body: {
        'platform': _platform,
        'fcmToken': token,
        'appVersion': '1.0.0',
        'locale': locale(),
        if (timezone() != null) 'timezone': timezone(),
      });
      _registered = token;
    } on ApiException catch (e) {
      debugPrint('device registration failed: ${e.message}');
    }
  }

  /// Call before sign-out while the session is still valid.
  Future<void> unregisterDevice() async {
    final t = _registered;
    _registered = null;
    if (t == null) return;
    try {
      await api.delete<Object?>('/notifications/devices/${Uri.encodeComponent(t)}');
    } on ApiException {
      // Server prunes dead tokens on its own.
    }
  }

  Future<void> dispose() async {
    for (final s in _subs) {
      await s.cancel();
    }
    await _open.close();
  }
}

final notificationServiceProvider = Provider<NotificationService>((ref) {
  final s = NotificationService(
    local: ref.watch(localNotificationsProvider),
    push: ref.watch(pushMessagingProvider),
    api: ref.watch(apiClientProvider),
    locale: () => ref.read(settingsProvider).languageCode,
    timezone: () => ref.read(settingsProvider).timezone,
  );
  ref.onDispose(s.dispose);
  return s;
});
