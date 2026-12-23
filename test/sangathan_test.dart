import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upasona/core/site/site_settings.dart';
import 'package:upasona/core/settings/settings.dart';
import 'package:upasona/features/community/common.dart';
import 'package:url_launcher/url_launcher.dart';

import 'support/test_app.dart';

Map<String, dynamic> settings({bool poweredBy = true, String url = 'https://www.agniveerbangla.org/', bool committee = false}) => {
      'branding.poweredBy': {
        'enabled': poweredBy,
        'text': {'bn': 'Powered by বাংলাদেশ অগ্নিবীর', 'en': 'Powered by Bangladesh Agniveer'},
        'url': url,
      },
      'sangathan.profile': {
        'name': {'bn': 'বাংলাদেশ অগ্নিবীর', 'en': 'Bangladesh Agniveer'},
        'tagline': {'en': 'One family'},
        'mission': {'en': 'Bring the Vedas to everyone.'},
        'missionUrl': 'https://example.org/mission',
        'links': {'facebook': 'https://facebook.com/x', 'youtube': 'javascript:alert(1)', 'telegram': ''},
        'contact': {'phone': '', 'email': 'hi@example.org'},
      },
      'sangathan.showCommittee': committee,
    };

final event = {
  'id': 'e1',
  'title': {'en': 'Gita satsang'},
  'kind': 'satsang',
  'startsAt': DateTime.now().add(const Duration(days: 3)).toUtc().toIso8601String(),
  'endsAt': DateTime.now().add(const Duration(days: 3, hours: 2)).toUtc().toIso8601String(),
  'venue': 'Hall',
};

void main() {
  test('settings: unknown, off and unsafe values show nothing', () {
    expect(SiteSettings.fromJson(const {}).poweredBy, isNull);
    expect(SiteSettings.fromJson(const {}).sangathan, isNull);
    expect(SiteSettings.fromJson(settings(poweredBy: false)).poweredBy, isNull);
    final s = SiteSettings.fromJson(settings(url: 'http://plain.example'));
    expect(s.poweredBy!.text.pick('bn'), 'Powered by বাংলাদেশ অগ্নিবীর');
    expect(s.poweredBy!.url, isNull);
    expect(s.sangathan!.links.keys, ['facebook']);
    expect(s.sangathan!.contact.phone, isNull);
  });

  testWidgets('home: banner leads to the Songothon tab; powered-by opens the site', (tester) async {
    final opened = <Uri>[];
    await pumpApp(
      tester,
      size: const Size(420, 4000),
      overrides: [
        urlOpenerProvider.overrideWithValue((uri, {mode = LaunchMode.platformDefault}) async {
          opened.add(uri);
          return true;
        }),
      ],
      handler: (k) async => switch (k.key) {
        'GET /settings' => (200, settings()),
        'GET /events' => (200, [event]),
        'GET /me/membership' => (200, {'membership': null}),
        _ => null,
      },
    );
    expect(find.text('Gita satsang'), findsNWidgets(2)); // the highlight and the list
    await tester.tap(find.text('Powered by Bangladesh Agniveer'));
    await tester.pumpAndSettle();
    expect(opened.single.toString(), 'https://www.agniveerbangla.org/');
    await tester.tap(find.text('Our principles, goals and aims'));
    await tester.pumpAndSettle();
    expect(find.text('Bangladesh Agniveer'), findsOneWidget);
    expect(find.text('Bring the Vedas to everyone.'), findsOneWidget);
    expect(find.text('Become a member'), findsOneWidget);
    for (final t in ['Membership', 'Events', 'Gita satsang', 'hi@example.org', 'Facebook']) {
      expect(find.text(t), findsWidgets, reason: t);
    }
    expect(find.text('YouTube'), findsNothing);
    expect(find.text('Office bearers'), findsNothing);
  });

  testWidgets('member summary, office bearers, and powered-by turned off', (tester) async {
    final app = await pumpApp(
      tester,
      size: const Size(420, 4000),
      handler: (k) async => switch (k.key) {
        'GET /settings' => (200, settings(poweredBy: false, committee: true)),
        'GET /membership/committee' => (200, [
            {'name': 'Ravi Das', 'role': {'en': 'President'}},
          ]),
        'GET /me/membership' => (200, {
            'membership': {'id': 'm1', 'status': 'active', 'fullName': 'Asha Devi', 'memberNo': 'M-7', 'monthlyFee': 10000, 'currency': 'BDT'},
            'summary': {'currentPeriod': '2026-12', 'owedMonths': 2, 'owedAmount': 20000},
          }),
        _ => null,
      },
    );
    await app.go(tester, '/sangathan', push: false);
    expect(find.text('Asha Devi'), findsOneWidget);
    expect(find.text('Pay dues'), findsOneWidget);
    expect(find.text('Become a member'), findsNothing);
    expect(find.text('President'), findsOneWidget);
    expect(find.textContaining('Powered by'), findsNothing);
  });

  testWidgets('offline start keeps the last known line; a refresh brings the new one', (tester) async {
    var up = true, on = true;
    final app = await pumpApp(tester, size: const Size(420, 4000), handler: (k) async => k.key == 'GET /settings' ? (up ? (200, settings(poweredBy: on)) : (503, {'message': 'down'})) : null);
    expect(app.container.read(prefsProvider)!.getString('site.settings.main'), contains('Agniveer'));
    up = false;
    app.container.invalidate(siteSettingsProvider);
    await tester.pumpAndSettle();
    expect(find.text('Powered by Bangladesh Agniveer'), findsOneWidget);
    up = true;
    on = false;
    unawaited(app.container.read(siteSettingsProvider.notifier).refresh());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('Powered by Bangladesh Agniveer'), findsNothing);
  });

  testWidgets('an organisation app shows its own organisation, not the one behind the main app', (tester) async {
    final app = await pumpApp(
      tester,
      tenant: 'seva',
      size: const Size(420, 4000),
      handler: (k) async => switch (k.key) {
        'GET /settings' => (200, settings()),
        'GET /tenant' => (200, {
            'code': 'seva',
            'name': 'Seva Sangha',
            'branding': {'appName': 'Seva', 'about': {'en': 'We serve.'}, 'contact': {'phone': '+8801711000000'}},
            'features': {'membership': false},
          }),
        _ => null,
      },
    );
    await app.go(tester, '/sangathan', push: false);
    expect(find.text('We serve.'), findsOneWidget);
    expect(find.text('+8801711000000'), findsOneWidget);
    expect(find.text('Bangladesh Agniveer'), findsNothing);
    expect(find.text('My membership'), findsNothing);
    expect(find.text('Powered by Bangladesh Agniveer'), findsOneWidget);
  });
}
