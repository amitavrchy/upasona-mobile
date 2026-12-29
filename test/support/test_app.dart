import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upasona/app/app.dart';
import 'package:upasona/app/offline.dart';
import 'package:upasona/app/router.dart';
import 'package:upasona/core/audio/audio_handler.dart';
import 'package:upasona/core/audio/audio_providers.dart';
import 'package:upasona/core/config/app_config.dart';
import 'package:upasona/core/config/providers.dart';
import 'package:upasona/core/home_widget/home_widget_sync.dart';
import 'package:upasona/core/notifications/alarm_tones.dart';
import 'package:upasona/core/notifications/local_notifications.dart';
import 'package:upasona/core/notifications/notification_service.dart';
import 'package:upasona/core/permissions/notification_permission.dart';
import 'package:upasona/core/settings/settings.dart';
import 'package:upasona/core/tenant/tenant.dart';
import 'package:upasona/core/tts/tts.dart';
import 'package:upasona/features/upasona/alarm_help.dart';
import 'package:upasona/data/api_client.dart';
import 'package:upasona/data/cache/media_cache.dart';
import 'package:upasona/data/cache/response_cache.dart';
import 'package:upasona/data/local/local_store.dart';
import 'package:upasona/core/location/location.dart';
import 'package:upasona/data/providers.dart';
import 'package:upasona/data/sync/sync_providers.dart';
import 'package:upasona/data/token_store.dart';

import '../audio_test.dart' show FakeEngine;
import '../auth_test.dart' show FakePerms;
import '../notifications_test.dart' show FakePush;
import 'fake_adapter.dart';

/// A booted app with every platform seam faked. [handler] answers API calls by "METHOD /path";
/// /me, inbox and sync have defaults.
class TestApp {
  TestApp(this.container, this.adapter, this.store, this.audio);
  final ProviderContainer container;
  final FakeAdapter adapter;
  final MemoryLocalStore store;
  final FakeEngine audio;

  Future<void> go(WidgetTester tester, String route, {bool push = true}) async {
    push ? container.read(routerProvider).push(route) : container.read(routerProvider).go(route);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
  }
}

Future<TestApp> pumpApp(
  WidgetTester tester, {
  required Future<(int, Object?)?> Function(RequestKey k) handler,
  bool signedIn = true,
  String lang = 'en',
  Size size = const Size(420, 1600),
  List overrides = const [],
  String? tenant,
  String role = 'user',
  MediaFetcher? fetchMedia,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'settings.language': lang, 'settings.onboarded': true});
  final prefs = await SharedPreferences.getInstance();
  final tokens = MemoryTokenStore(signedIn ? const TokenPair(accessToken: 'a', refreshToken: 'r') : null);
  final adapter = FakeAdapter((o) async {
    final k = RequestKey(o.method, o.path, o.queryParameters, o.data);
    final r = await handler(k);
    if (r != null) return r;
    return switch (k.key) {
      'GET /me' => (200, {'id': 'u1', 'role': role, 'email': 'a@b.co'}),
      'GET /notifications/inbox' => (200, []),
      'GET /sync' => (200, {'serverTime': 't', 'changes': {}}),
      'POST /sync' => (200, {}),
      _ => (404, {'message': 'not found'}),
    };
  });
  final store = MemoryLocalStore();
  final engine = FakeEngine();
  final offline = OfflineKit(responses: MemoryResponseCache(), media: MemoryMediaCache());
  final c = ProviderContainer(observers: [offline.loads], retry: offline.retry, overrides: [
    ...offline.overrides,
    mediaFetcherProvider.overrideWithValue(fetchMedia ?? (_) async => throw StateError('no network in tests')),
    appConfigProvider.overrideWithValue(const AppConfig(apiBaseUrl: 'http://test', flavor: Flavor.dev)),
    prefsProvider.overrideWithValue(prefs),
    tokenStoreProvider.overrideWithValue(tokens),
    localStoreProvider.overrideWithValue(store),
    apiClientProvider.overrideWith((ref) => ApiClient(baseUrl: 'http://api', tokens: tokens, adapter: adapter, tenant: () => tenant, cache: ref.watch(responseCacheProvider), connection: ref.watch(connectionProvider))),
    if (tenant != null) ...[appKindProvider.overrideWithValue(AppKind.tenant), tenantCodeProvider.overrideWithValue(tenant)],
    ...testPlatformOverrides(),
    audioHandlerProvider.overrideWithValue(UpasonaAudioHandler(engine)),
    ...overrides,
  ]);
  addTearDown(c.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const UpasonaApp()));
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pumpAndSettle();
  return TestApp(c, adapter, store, engine);
}

/// Fakes for the device seams (notifications, location, widget, speech, battery).
List testPlatformOverrides() => [
      notificationPermissionsProvider.overrideWithValue(FakePerms()),
      localNotificationsProvider.overrideWithValue(MemoryLocalNotifications()),
      pushMessagingProvider.overrideWithValue(FakePush(ok: false)),
      deviceLocationProvider.overrideWithValue(FakeLocation()),
      homeWidgetProvider.overrideWithValue(MemoryHomeWidget()),
      speakerProvider.overrideWithValue(MemorySpeaker()),
      batteryOptimizationProvider.overrideWithValue(FakeBattery()),
      alarmToneInstallerProvider.overrideWithValue(MemoryAlarmToneInstaller()),
    ];

class RequestKey {
  RequestKey(this.method, this.path, this.query, this.body);
  final String method;
  final String path;
  final Map<String, dynamic> query;
  final Object? body;
  String get key => '$method $path';
}

class FakeBattery implements BatteryOptimization {
  bool? value = false;
  @override
  Future<bool?> exempt() async => value;
}
