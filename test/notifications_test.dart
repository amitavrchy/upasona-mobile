import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:upasona/core/notifications/local_notifications.dart';
import 'package:upasona/core/notifications/notification_service.dart';
import 'package:upasona/core/notifications/push_messaging.dart';
import 'package:upasona/core/notifications/reminder_scheduler.dart';
import 'package:upasona/data/api_client.dart';
import 'package:upasona/data/token_store.dart';

import 'support/fake_adapter.dart';

class FakePush implements PushMessaging {
  FakePush({this.ok = true});
  final bool ok;
  final refresh = StreamController<String>.broadcast();
  final fg = StreamController<PushMessage>.broadcast();
  final opened = StreamController<PushMessage>.broadcast();
  PushMessage? initial;

  @override
  Future<bool> init() async => ok;
  @override
  Future<String?> token() async => 'fcm-token-0123456789abcdef';
  @override
  Stream<String> get onTokenRefresh => refresh.stream;
  @override
  Stream<PushMessage> get onForeground => fg.stream;
  @override
  Stream<PushMessage> get onOpened => opened.stream;
  @override
  Future<PushMessage?> initialMessage() async => initial;
  @override
  Future<void> deleteToken() async {}
}

void main() {
  final now = DateTime.utc(2026, 12, 13, 6);

  ScheduledReminder r(String key, Duration offset, [ReminderKind kind = ReminderKind.upasona]) =>
      ScheduledReminder(id: reminderId(kind, key), at: now.add(offset), title: key, body: '', payload: '/');

  test('reminder ids are stable and stay in their range', () {
    expect(reminderId(ReminderKind.upasona, '2026-12-14:morning'), reminderId(ReminderKind.upasona, '2026-12-14:morning'));
    expect(reminderId(ReminderKind.upasona, 'a'), isNot(reminderId(ReminderKind.upasona, 'b')));
    for (final k in ReminderKind.values) {
      expect(k.owns(reminderId(k, 'x')), isTrue);
    }
    expect(ReminderKind.values.fold<int>(0, (s, k) => s + k.maxPending), lessThan(64));
  });

  test('replace schedules future reminders, caps, and cancels stale ones of the same kind only', () async {
    final local = MemoryLocalNotifications();
    final s = ReminderScheduler(local, now: () => now);
    await local.schedule(r('festival', const Duration(days: 2), ReminderKind.festival));
    await local.schedule(r('old', const Duration(hours: 5)));
    final plan = [
      r('past', const Duration(hours: -1)),
      for (var i = 0; i < 50; i++) r('d$i', Duration(hours: 50 - i)),
    ];
    expect(await s.replace(ReminderKind.upasona, plan), 40);
    final ids = await local.pendingIds();
    expect(ids, contains(reminderId(ReminderKind.festival, 'festival')));
    expect(ids, isNot(contains(reminderId(ReminderKind.upasona, 'old'))));
    expect(ids, isNot(contains(reminderId(ReminderKind.upasona, 'past'))));
    expect(ids, contains(reminderId(ReminderKind.upasona, 'd49'))); // nearest kept
    expect(ids, isNot(contains(reminderId(ReminderKind.upasona, 'd0')))); // farthest dropped
    await s.clear(ReminderKind.upasona);
    expect(await local.pendingIds(), {reminderId(ReminderKind.festival, 'festival')});
  });

  test('push data maps to routes', () {
    expect(PushMessage.fromData({'deepLink': '/panjika'}).route, '/panjika');
    expect(PushMessage.fromData({'notificationId': 'n1', 'category': 'x'}).route, '/inbox');
    expect(PushMessage.fromData({'deepLink': 'https://evil'}).route, isNull);
  });

  test('service: registers device, shows foreground pushes, routes taps, unregisters', () async {
    final adapter = FakeAdapter((o) async => (o.method == 'DELETE' ? 204 : 201, null));
    final api = ApiClient(baseUrl: 'http://api', tokens: MemoryTokenStore(const TokenPair(accessToken: 'a', refreshToken: 'r')), adapter: adapter);
    final local = MemoryLocalNotifications()..launch = '/practice';
    final push = FakePush()..initial = const PushMessage(route: '/inbox');
    final s = NotificationService(local: local, push: push, api: api, locale: () => 'bn', timezone: () => 'Asia/Dhaka');
    final routes = <String>[];
    s.routes.listen(routes.add);
    await s.start();
    expect(s.pushAvailable, isTrue);
    await s.registerDevice();
    final reg = adapter.calls.single;
    expect(reg.path, '/notifications/devices');
    expect(reg.data, containsPair('fcmToken', 'fcm-token-0123456789abcdef'));
    expect(reg.data, containsPair('locale', 'bn'));
    expect(reg.data, containsPair('timezone', 'Asia/Dhaka'));

    push.fg.add(const PushMessage(title: 'Ekadashi', body: 'Tomorrow', route: '/panjika'));
    push.opened.add(const PushMessage(route: '/panjika'));
    local.tapController.add('/learn');
    push.refresh.add('fcm-token-new-0123456789');
    // The re-registration is async; wait for it rather than a fixed time (slow under a loaded run).
    for (var i = 0; i < 100 && adapter.calls.length < 2; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(local.shown.single.$2, 'Ekadashi');
    expect(routes, ['/practice', '/inbox', '/panjika', '/learn']);
    expect(adapter.calls.length, 2);

    await s.unregisterDevice();
    expect(adapter.calls.last.method, 'DELETE');
    expect(adapter.calls.last.path, '/notifications/devices/fcm-token-new-0123456789');
    await s.dispose();
  });

  test('no Firebase config: push stays off, local still works', () async {
    final local = MemoryLocalNotifications();
    final adapter = FakeAdapter((o) async => (200, null));
    final s = NotificationService(
      local: local,
      push: FakePush(ok: false),
      api: ApiClient(baseUrl: 'http://api', tokens: MemoryTokenStore(), adapter: adapter),
      locale: () => 'en',
      timezone: () => null,
    );
    await s.start();
    await s.registerDevice();
    expect(s.pushAvailable, isFalse);
    expect(adapter.calls, isEmpty);
  });
}
