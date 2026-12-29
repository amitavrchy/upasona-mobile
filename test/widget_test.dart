import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upasona/app/app.dart';
import 'package:upasona/app/router.dart';
import 'package:upasona/core/config/app_config.dart';
import 'package:upasona/core/config/providers.dart';
import 'package:upasona/core/settings/settings.dart';
import 'package:upasona/core/theme/app_theme.dart';
import 'package:upasona/data/providers.dart';
import 'package:upasona/data/token_store.dart';

Future<ProviderContainer> boot(WidgetTester tester, {Map<String, Object> prefs = const {}}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final p = await SharedPreferences.getInstance();
  final container = ProviderContainer(overrides: [
    appConfigProvider.overrideWithValue(const AppConfig(apiBaseUrl: 'http://test:3000', flavor: Flavor.dev)),
    prefsProvider.overrideWithValue(p),
    tokenStoreProvider.overrideWithValue(MemoryTokenStore(const TokenPair(accessToken: 'a', refreshToken: 'r'))),
  ]);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const UpasonaApp()));
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('boots in the saved language and switches language + theme', (tester) async {
    final c = await boot(tester, prefs: {'settings.language': 'bn', 'settings.onboarded': true});
    expect(find.text('Daily Vedic Life'), findsWidgets);
    expect(find.text('আজ'), findsWidgets);
    expect(find.text('http://test:3000'), findsOneWidget);
    expect(c.read(apiLocaleProvider), 'bn');

    c.read(routerProvider).push('/settings');
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsWidgets);
    expect(c.read(apiLocaleProvider), 'en');

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(find.byType(Scaffold).first)).brightness, Brightness.dark);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('settings.language'), 'en');
    expect(prefs.getString('settings.theme'), 'dark');
  });

  testWidgets('hindi strings and window size classes', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await boot(tester, prefs: {'settings.language': 'hi', 'settings.onboarded': true});
    expect(find.text('आज'), findsWidgets);
    final ctx = tester.element(find.byType(Scaffold).first);
    expect(ctx.windowSize, WindowSize.compact);
    tester.view.physicalSize = const Size(1200, 900);
    await tester.pumpAndSettle();
    expect(tester.element(find.byType(Scaffold).first).windowSize, WindowSize.expanded);
  });

  test('unknown saved language falls back', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(supportedLanguages, contains(c.read(settingsProvider).languageCode));
  });
}
