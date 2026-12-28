import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upasona/app/app.dart';
import 'package:upasona/app/router.dart';
import 'package:upasona/core/audio/audio_handler.dart';
import 'package:upasona/core/audio/audio_providers.dart';
import 'package:upasona/core/config/app_config.dart';
import 'package:upasona/core/config/providers.dart';
import 'package:upasona/core/notifications/local_notifications.dart';
import 'package:upasona/core/notifications/notification_service.dart';
import 'package:upasona/core/permissions/notification_permission.dart';
import 'package:upasona/core/settings/settings.dart';
import 'package:upasona/data/api_client.dart';
import 'package:upasona/data/providers.dart';
import 'package:upasona/data/token_store.dart';

import 'audio_test.dart' show FakeEngine;
import 'auth_test.dart' show FakePerms;
import 'notifications_test.dart' show FakePush;
import 'support/fake_adapter.dart';

const routes = ['/', '/upasona', '/upasona/history', '/upasona/settings', '/upasona/session/morning', '/pranayam', '/pranayam/history', '/pranayam/x', '/ashtanga', '/ashtanga/journal', '/scripture', '/scripture/gita', '/scripture/gita/2', '/scripture/bookmarks', '/scripture/search', '/scripture/plan/e1', '/daily', '/panjika', '/panjika/festivals', '/panjika/reminders', '/videos', '/videos/v1', '/videos/favorites', '/forum', '/forum/p1', '/forum/new', '/events', '/events/e1', '/events/mine', '/donate', '/donate/c1', '/donate/mine', '/donate/status/d1', '/pandits', '/pandits/p1', '/pandits/p1/book', '/pandits/bookings', '/temples', '/temples/t1', '/temples/favorites', '/temples/submissions', '/temples/submit', '/kids', '/kids/story/s1', '/kids/parents', '/quiz', '/quiz/play/q1', '/quiz/history', '/quiz/badges', '/quiz/leaderboards', '/names', '/names/n1', '/names/favorites', '/names/shared/tok', '/chat', '/chat/history', '/bhajan', '/bhajan/album/a1', '/bhajan/playlist/p1', '/bhajan/track/t1', '/library', '/library/b1', '/sanskrit', '/sanskrit/course/basics', '/sanskrit/lesson/l1', '/sanskrit/test/t1', '/sanskrit/review', '/sanskrit/certificates', '/practice', '/nityakarma', '/learn', '/listen', '/sangathan', '/more', '/inbox', '/profile', '/settings', '/sign-in', '/player', '/onboarding'];

void main() {
  for (final lang in ['bn', 'en', 'hi']) {
    for (final (theme, size) in [('light', const Size(360, 740)), ('dark', const Size(1024, 768))]) {
      testWidgets('every route renders: $lang $theme ${size.width.toInt()}w', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        SharedPreferences.setMockInitialValues({'settings.language': lang, 'settings.theme': theme, 'settings.onboarded': true});
        final prefs = await SharedPreferences.getInstance();
        final tokens = MemoryTokenStore(const TokenPair(accessToken: 'a', refreshToken: 'r'));
        final adapter = FakeAdapter((o) async => switch (o.path) {
              '/me' => (200, {'id': 'u1', 'role': 'user', 'phone': '+8801712345678', 'name': 'অনন্যা'}),
              '/notifications/inbox' => (200, []),
              '/regions' => (200, [
                  {'id': 'r1', 'code': 'dhaka', 'name': {'bn': 'ঢাকা', 'en': 'Dhaka'}, 'country': 'BD', 'timezone': 'Asia/Dhaka', 'isDefault': true},
                ]),
              '/sync' => (200, {'serverTime': 't', 'changes': {}}),
              _ => (200, null),
            });
        final engine = FakeEngine();
        final audio = UpasonaAudioHandler(engine);
        final c = ProviderContainer(overrides: [
          appConfigProvider.overrideWithValue(const AppConfig(apiBaseUrl: 'http://test', flavor: Flavor.dev)),
          prefsProvider.overrideWithValue(prefs),
          tokenStoreProvider.overrideWithValue(tokens),
          apiClientProvider.overrideWith((ref) => ApiClient(baseUrl: 'http://api', tokens: tokens, adapter: adapter)),
          notificationPermissionsProvider.overrideWithValue(FakePerms()),
          localNotificationsProvider.overrideWithValue(MemoryLocalNotifications()),
          pushMessagingProvider.overrideWithValue(FakePush(ok: false)),
          audioHandlerProvider.overrideWithValue(audio),
        ]);
        addTearDown(c.dispose);
        await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const UpasonaApp()));
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pumpAndSettle();
        await tester.runAsync(() => audio.playTracks(const [AudioTrack(id: 'a', url: 'https://x/a.mp3', title: 'ওঁ নমঃ শিবায়', artist: 'ভজন')]));
        for (final r in routes) {
          c.read(routerProvider).go(r);
          await tester.pump(const Duration(milliseconds: 50));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: r);
          expect(find.byType(Scaffold), findsWidgets, reason: r);
        }
      });
    }
  }
}
