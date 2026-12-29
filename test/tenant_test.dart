import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upasona/app/router.dart';
import 'package:upasona/core/audio/audio_handler.dart';
import 'package:upasona/core/config/app_config.dart';
import 'package:upasona/core/config/providers.dart';
import 'package:upasona/core/tenant/tenant.dart';
import 'package:upasona/data/api_client.dart';
import 'package:upasona/data/local/local_store.dart';
import 'package:upasona/data/providers.dart';
import 'package:upasona/data/token_store.dart';
import 'package:upasona/data/models/user.dart';
import 'package:upasona/features/auth/auth_controller.dart';
import 'package:upasona/features/community/common.dart';
import 'package:upasona/features/manage/messaging.dart';
import 'package:upasona/main_tenant.dart';
import 'package:url_launcher/url_launcher.dart';

import 'audio_test.dart' show FakeEngine;
import 'support/fake_adapter.dart';
import 'support/test_app.dart';

Map<String, dynamic> tenantJson({String status = 'active', Map<String, bool> features = const {}}) => {
      'code': 'dhaka-mandir',
      'name': 'Dhaka Mandir Committee',
      'status': status,
      'branding': {
        'appName': 'Dhaka Mandir',
        'tagline': {'bn': 'সবার মন্দির', 'en': 'Everyone’s temple'},
        'about': {'en': 'A temple in old Dhaka.'},
        'primaryColor': '#1f6f43',
        'contact': {'phone': '+8801711000000', 'email': 'hi@mandir.org'},
      },
      'features': features,
      'messaging': {'sms': true, 'whatsapp': true},
    };

Map<String, dynamic> recipients() => {
      'settings': {'sms': true, 'whatsapp': true, 'moderators': true, 'countryCode': '880', 'signature': '— Dhaka Mandir', 'org': 'Dhaka Mandir'},
      'recipients': [
        {
          'userId': 'p1',
          'name': 'Anika Roy',
          'phone': '01711 111111',
          'whatsapp': '8801711111111',
          'memberNo': 'M-00007',
          'owedMonths': 2,
          'owedAmount': 40000,
          'vars': {'name': 'Anika Roy', 'memberNo': 'M-00007', 'owed': '৳400', 'months': 2, 'org': 'Dhaka Mandir'},
        },
        {
          'userId': 'p2',
          'name': 'Bimal Das',
          'phone': '01822222222',
          'whatsapp': '8801822222222',
          'memberNo': null,
          'owedMonths': 0,
          'owedAmount': 0,
          'vars': {'name': 'Bimal Das', 'memberNo': '', 'owed': '', 'months': '', 'org': 'Dhaka Mandir'},
        },
      ],
    };

void main() {
  group('tenant config', () {
    test('reads the organisation settings', () {
      final t = TenantConfig.fromJson(tenantJson(features: {'quiz': false}));
      expect(t.appName, 'Dhaka Mandir');
      expect(t.primaryColor, const Color(0xFF1F6F43));
      expect(t.featureOn('quiz'), isFalse);
      expect(t.featureOn('panjika'), isTrue, reason: 'a feature not mentioned counts as on');
      expect(t.titleIn('en'), 'Dhaka Mandir');
      expect(t.tagline!.pick('bn'), 'সবার মন্দির');
      expect(t.contact.phone, '+8801711000000');
      expect(t.suspended, isFalse);
      expect(TenantConfig.fromJson({'code': 'x', 'name': 'Only name', 'branding': {'appName': ' '}}).appName, 'Only name');
      expect(parseHexColor('zz'), isNull);
    });

    test('codes', () {
      expect(normalizeTenantCode('  Dhaka-Mandir '), 'dhaka-mandir');
      expect(normalizeTenantCode('ab'), isNull);
      expect(normalizeTenantCode('1abc'), isNull);
      expect(normalizeTenantCode('has space'), isNull);
    });

    test('screens map to features, and an off feature redirects home', () {
      expect(featureOfLocation('/bhajan/album/1'), 'audio');
      expect(featureOfLocation('/chat'), 'chatbot');
      expect(featureOfLocation('/donate/mine?x=1'), 'donations');
      expect(featureOfLocation('/manage/messages/log'), 'messaging');
      expect(featureOfLocation('/settings'), isNull);
      const auth = SignedIn(Me(id: 'u', role: 'user'));
      bool on(String? f) => f != 'quiz';
      expect(redirectFor('/quiz/history', onboarded: true, auth: auth, featureOn: on), Routes.today);
      expect(redirectFor('/panjika', onboarded: true, auth: auth, featureOn: on), isNull);
      expect(redirectFor('/settings', onboarded: true, auth: auth, featureOn: on), isNull);
    });
  });

  group('messages', () {
    const vars = {'name': 'Anika', 'owed': '৳400', 'memberNo': ''};

    test('placeholders and signature', () {
      expect(render('Hi {name}, you owe {owed}. {memberNo} {typo}', vars), 'Hi Anika, you owe ৳400. {memberNo} {typo}');
      expect(messageFor('Hi {name}', vars, '— Mandir'), 'Hi Anika\n— Mandir');
      expect(messageFor('Hi {name}\n— Mandir', vars, '— Mandir'), 'Hi Anika\n— Mandir', reason: 'signature added once');
      expect(unfilled('{a} {b} {a}'), {'a', 'b'});
      expect(isSameForAll('Puja at 6pm, {org}'), isTrue);
      expect(isSameForAll('Dear {name}'), isFalse);
    });

    test('links open the SMS app and WhatsApp with the text filled in', () {
      expect(smsUri(['01711 111111'], 'Hi & bye').toString(), 'sms:01711111111?body=Hi%20%26%20bye');
      expect(smsUri(['+8801711111111', '01822222222'], 'x', ios: true).toString(), 'sms:+8801711111111,01822222222&body=x');
      expect(whatsappUri('+880 1711-111111', 'নমস্কার').toString(), 'https://wa.me/8801711111111?text=${Uri.encodeComponent('নমস্কার')}');
    });
  });

  testWidgets('tenant app: its name, features off are hidden, and every call carries X-Tenant', (tester) async {
    final app = await pumpApp(
      tester,
      tenant: 'dhaka-mandir',
      handler: (k) async => switch (k.key) {
        'GET /tenant' => (200, tenantJson(features: {'quiz': false, 'chatbot': false, 'upasona': false})),
        _ => null,
      },
    );
    expect(find.text('Dhaka Mandir'), findsWidgets);
    expect(find.text('Everyone’s temple'), findsOneWidget);
    expect(app.adapter.calls.every((c) => c.headers['X-Tenant'] == 'dhaka-mandir'), isTrue);

    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();
    expect(find.text('Scripture'), findsOneWidget);
    expect(find.text('Quiz'), findsNothing);

    // A link to a feature that is off lands on the home screen.
    await app.go(tester, '/quiz', push: false);
    expect(app.container.read(routerProvider).routerDelegate.currentConfiguration.uri.path, Routes.today);

    // About us shows what the organisation wrote and how to reach it.
    await app.go(tester, Routes.about);
    expect(find.text('A temple in old Dhaka.'), findsOneWidget);
    expect(find.text('+8801711000000'), findsOneWidget);
    expect(find.text('Switch organisation'), findsNothing, reason: 'only the shared app can switch');
  });

  testWidgets('a paused organisation shows a notice instead of the app', (tester) async {
    await pumpApp(
      tester,
      tenant: 'dhaka-mandir',
      handler: (k) async => switch (k.key) {
        'GET /tenant' => (200, tenantJson(status: 'suspended')),
        _ => null,
      },
    );
    expect(find.text('Dhaka Mandir Committee is paused'), findsOneWidget);
    expect(find.text('hi@mandir.org'), findsOneWidget);
    expect(find.text('Today'), findsNothing);
  });

  testWidgets('staff message people: SMS app opens with the text, the send is logged, group SMS', (tester) async {
    final opened = <Uri>[];
    final logged = <Object?>[];
    final app = await pumpApp(
      tester,
      tenant: 'dhaka-mandir',
      role: 'moderator',
      overrides: [
        urlOpenerProvider.overrideWithValue((uri, {mode = LaunchMode.platformDefault}) async {
          opened.add(uri);
          return true;
        }),
      ],
      handler: (k) async => switch (k.key) {
        'GET /tenant' => (200, tenantJson()),
        'GET /admin/rbac/me' => (200, {'role': 'moderator', 'permissions': {'messaging': ['read', 'write']}}),
        'GET /admin/messaging/recipients' => (200, recipients()),
        'GET /admin/messaging/templates/active' => (200, [
            {'id': 't1', 'name': 'Dues reminder', 'body': 'Dear {name}, {owed} is due.', 'channel': 'any'},
          ]),
        'POST /admin/messaging/log' => () {
            logged.add(k.body);
            return (201, {'logged': 1});
          }(),
        _ => null,
      },
    );
    await tester.tap(find.text('Songothon'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Message people'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Message people'));
    await tester.pumpAndSettle();
    expect(find.text('Anika Roy'), findsOneWidget);
    expect(app.adapter.calls.firstWhere((c) => c.path == '/admin/messaging/recipients').queryParameters['audience'], 'members');

    await tester.tap(find.text('Template'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dues reminder').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Added at the end'), findsOneWidget);

    await tester.tap(find.descendant(of: find.byKey(const ValueKey('recipient-p1')), matching: find.byType(IconButton)));
    await tester.pumpAndSettle();
    expect(opened.single.toString(), 'sms:01711111111?body=${Uri.encodeComponent('Dear Anika Roy, ৳400 is due.\n— Dhaka Mandir')}');
    expect((logged.single as Map)['channel'], 'sms');
    expect((logged.single as Map)['templateId'], 't1');
    expect(find.byIcon(Icons.check_circle), findsOneWidget);

    // A text that is the same for everyone can go as one group SMS.
    await tester.enterText(find.byKey(const Key('message-body')), 'Puja at 6pm today');
    await tester.pumpAndSettle();
    await tester.tap(find.text('One SMS to all (2)'));
    await tester.pumpAndSettle();
    expect(opened.last.toString(), startsWith('sms:01711111111,01822222222?body=Puja%20at%206pm%20today'));

    // WhatsApp uses the international number.
    await tester.tap(find.text('WhatsApp'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byKey(const ValueKey('recipient-p2')), matching: find.byType(IconButton)));
    await tester.pumpAndSettle();
    expect(opened.last.toString(), startsWith('https://wa.me/8801822222222?text='));
    expect((logged.last as Map)['channel'], 'whatsapp');
  });

  testWidgets('plain users see no messaging; staff do not when the organisation turned it off', (tester) async {
    await pumpApp(
      tester,
      tenant: 'dhaka-mandir',
      role: 'moderator',
      handler: (k) async => switch (k.key) {
        'GET /tenant' => (200, tenantJson(features: {'messaging': false})),
        'GET /admin/rbac/me' => (200, {'role': 'moderator', 'permissions': {'messaging': ['read', 'write']}}),
        _ => null,
      },
    );
    await tester.tap(find.text('Songothon'));
    await tester.pumpAndSettle();
    expect(find.text('Songothon management'), findsOneWidget);
    expect(find.text('Message people'), findsNothing);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('About us'), findsOneWidget);
  });

  testWidgets('shared tenant app: join by code, then switch organisation', (tester) async {
    tester.view.physicalSize = const Size(420, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'settings.language': 'en', 'settings.onboarded': true});
    final prefs = await SharedPreferences.getInstance();
    final tokens = MemoryTokenStore(const TokenPair(accessToken: 'a', refreshToken: 'r'));
    final adapter = FakeAdapter((o) async => switch ('${o.method} ${o.path}') {
          'GET /tenants/discover' => (200, [
              {'code': 'dhaka-mandir', 'name': 'Dhaka Mandir Committee', 'appName': 'Dhaka Mandir', 'tagline': null, 'logoUrl': null},
            ]),
          'GET /tenants/nope-org' => (404, {'message': 'No organisation with this code'}),
          'GET /tenants/dhaka-mandir' => (200, tenantJson()),
          'GET /tenant' => (200, tenantJson()),
          'GET /sync' => (200, {'serverTime': 't', 'changes': {}}),
          _ => (404, {'message': 'not found'}),
        });
    await tester.pumpWidget(TenantBootstrap(
      store: MemoryLocalStore(),
      prefs: prefs,
      audio: UpasonaAudioHandler(FakeEngine()),
      tokens: tokens,
      overrides: [
        appConfigProvider.overrideWithValue(const AppConfig(apiBaseUrl: 'http://test', flavor: Flavor.dev)),
        apiClientProvider.overrideWith((ref) => ApiClient(baseUrl: 'http://api', tokens: tokens, adapter: adapter, tenant: () => ref.read(tenantCodeProvider))),
        ...testPlatformOverrides(),
      ],
    ));
    await tester.pumpAndSettle();
    expect(find.text('Your organisation'), findsOneWidget);
    expect(find.text('Dhaka Mandir'), findsOneWidget, reason: 'listed organisations');

    await tester.enterText(find.byKey(const Key('org-code')), 'Nope-Org');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Organisation not found'), findsOneWidget);

    await tester.tap(find.text('Dhaka Mandir'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(prefs.getString(SavedTenant.key), 'dhaka-mandir');
    expect(find.text('Everyone’s temple'), findsOneWidget);
    expect(adapter.calls.where((c) => c.path == '/tenant').single.headers['X-Tenant'], 'dhaka-mandir');
    expect(adapter.calls.where((c) => c.path == '/tenants/discover').single.headers['X-Tenant'], isNull);

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('About us'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('About us'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Switch organisation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Switch organisation'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Switch organisation'));
    await tester.pumpAndSettle();
    expect(find.text('Your organisation'), findsOneWidget);
    expect(prefs.getString(SavedTenant.key), isNull);
  });
}
