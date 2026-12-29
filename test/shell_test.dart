import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upasona/app/app.dart';
import 'package:upasona/app/router.dart';
import 'package:upasona/core/config/app_config.dart';
import 'package:upasona/core/config/providers.dart';
import 'package:upasona/core/permissions/notification_permission.dart';
import 'package:upasona/core/settings/settings.dart';
import 'package:upasona/data/api_client.dart';
import 'package:upasona/data/providers.dart';
import 'package:upasona/data/token_store.dart';

import 'auth_test.dart' show FakePerms;
import 'support/fake_adapter.dart';

Future<(ProviderContainer, FakeAdapter)> boot(WidgetTester tester, {bool signedIn = true, Size size = const Size(400, 900)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'settings.language': 'en', 'settings.onboarded': true});
  final prefs = await SharedPreferences.getInstance();
  final tokens = MemoryTokenStore(signedIn ? const TokenPair(accessToken: 'a', refreshToken: 'r') : null);
  final adapter = FakeAdapter((o) async => switch ('${o.method} ${o.path}') {
        'GET /me' => (200, {'id': 'u1', 'role': 'user', 'email': 'a@b.co', 'name': 'Asha', 'locale': 'en'}),
        'PATCH /me' => (200, {'id': 'u1', 'role': 'user', 'email': 'a@b.co', 'name': (o.data as Map)['name'], 'locale': 'en'}),
        'GET /notifications/inbox' => (200, [
            {'id': 'n1', 'category': 'festival', 'title': 'Janmashtami', 'body': 'Tomorrow', 'openedAt': null, 'createdAt': '2026-12-01T05:00:00Z'},
            {'id': 'n2', 'category': 'upasona', 'title': 'Evening', 'body': 'Time', 'openedAt': '2026-12-01T06:00:00Z', 'createdAt': '2026-11-30T05:00:00Z'},
          ]),
        'POST /notifications/n1/opened' => (204, null),
        'GET /regions' => (200, []),
        'GET /sync' => (200, {'serverTime': 't', 'changes': {}}),
        _ => (404, {'message': 'nope'}),
      });
  final c = ProviderContainer(overrides: [
    appConfigProvider.overrideWithValue(const AppConfig(apiBaseUrl: 'http://test', flavor: Flavor.dev)),
    prefsProvider.overrideWithValue(prefs),
    tokenStoreProvider.overrideWithValue(tokens),
    apiClientProvider.overrideWith((ref) => ApiClient(baseUrl: 'http://api', tokens: tokens, adapter: adapter)),
    notificationPermissionsProvider.overrideWithValue(FakePerms()),
  ]);
  addTearDown(c.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const UpasonaApp()));
  await tester.pumpAndSettle();
  return (c, adapter);
}

void main() {
  testWidgets('bottom navigation switches tabs; tablets get a rail', (tester) async {
    await boot(tester, size: const Size(400, 2000));
    expect(find.byType(NavigationBar), findsOneWidget);
    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();
    expect(find.text('Scripture'), findsOneWidget);
    await tester.tap(find.text('Scripture'));
    await tester.pumpAndSettle();
    expect(find.byType(BackButton), findsOneWidget); // opened the feature screen
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('Temples'), findsOneWidget);
    await tester.ensureVisible(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Theme'), findsOneWidget);
  });

  testWidgets('rail on wide screens', (tester) async {
    await boot(tester, size: const Size(1200, 900));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('signed out, the inbox (like everything else) opens sign-in', (tester) async {
    final (c, _) = await boot(tester, signedIn: false);
    expect(find.text('Send code'), findsOneWidget);
    c.read(routerProvider).go('/inbox');
    await tester.pumpAndSettle();
    expect(find.text('Send code'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('signed in: unread badge, mark opened, edit profile', (tester) async {
    final (c, adapter) = await boot(tester, signedIn: true);
    expect(find.textContaining(', Asha'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget); // badge
    c.read(routerProvider).push('/inbox');
    await tester.pumpAndSettle();
    expect(find.text('Janmashtami'), findsOneWidget);
    await tester.tap(find.text('Janmashtami'));
    await tester.pumpAndSettle();
    expect(adapter.calls.any((o) => o.path == '/notifications/n1/opened'), isTrue);

    c.read(routerProvider).go('/');
    await tester.pumpAndSettle();
    expect(find.text('1'), findsNothing);
    c.read(routerProvider).push('/profile');
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Asha Devi');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    expect(adapter.calls.firstWhere((o) => o.method == 'PATCH').data, {'name': 'Asha Devi'});
  });
}
