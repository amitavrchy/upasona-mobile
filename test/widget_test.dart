import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upasona/app/app.dart';
import 'package:upasona/core/config/app_config.dart';
import 'package:upasona/core/config/providers.dart';

void main() {
  testWidgets('app boots on the Today screen', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [appConfigProvider.overrideWithValue(const AppConfig(apiBaseUrl: 'http://test:3000', flavor: Flavor.dev))],
      child: const UpasonaApp(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Upasona'), findsWidgets);
    expect(find.text('http://test:3000'), findsOneWidget);
  });
}
