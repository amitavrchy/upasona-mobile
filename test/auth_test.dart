import 'package:dio/dio.dart';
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
import 'package:upasona/data/models/localized.dart';
import 'package:upasona/data/models/region.dart';
import 'package:upasona/data/models/user.dart';
import 'package:upasona/data/providers.dart';
import 'package:upasona/data/token_store.dart';
import 'package:upasona/features/auth/auth_controller.dart';

import 'support/fake_adapter.dart';

class FakePerms implements NotificationPermissions {
  int requests = 0;
  @override
  Future<NotifPermission> status() async => NotifPermission.denied;
  @override
  Future<NotifPermission> request() async => (requests++, NotifPermission.granted).$2;
  @override
  Future<bool> openSettings() async => true;
}

Map<String, dynamic> signIn = {
  'accessToken': 'a1',
  'refreshToken': 'r1',
  'expiresIn': 900,
  'user': {'id': 'u1'},
  'isNewUser': true,
};

Future<(ProviderContainer, FakeAdapter, MemoryTokenStore)> setup({TokenPair? tokens, Map<String, Object> prefs = const {}, Handler? handler}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final p = await SharedPreferences.getInstance();
  final store = MemoryTokenStore(tokens);
  final adapter = FakeAdapter(handler ?? (o) async => switch ('${o.method} ${o.path}') {
        'POST /auth/otp/request' => (200, {'ok': true}),
        'POST /auth/otp/verify' => (200, signIn),
        'GET /me' => (200, {'id': 'u1', 'role': 'user', 'email': 'a@b.co', 'locale': 'en'}),
        'PATCH /me' => (200, {'id': 'u1', 'role': 'user', 'email': 'a@b.co', 'locale': 'bn', 'regionId': 'r-dhaka'}),
        'POST /auth/logout' => (204, null),
        'GET /sync' => (200, {'serverTime': 't', 'changes': {}}),
        _ => (404, {'message': 'nope'}),
      });
  final c = ProviderContainer(overrides: [
    prefsProvider.overrideWithValue(p),
    tokenStoreProvider.overrideWithValue(store),
    apiClientProvider.overrideWith((ref) => ApiClient(baseUrl: 'http://api', tokens: store, adapter: adapter, locale: () => 'bn')),
  ]);
  addTearDown(c.dispose);
  return (c, adapter, store);
}

Future<AuthState> settled(ProviderContainer c) async {
  c.read(authProvider);
  for (var i = 0; i < 200 && c.read(authProvider) is AuthUnknown; i++) {
    await Future<void>.delayed(Duration.zero);
  }
  return c.read(authProvider);
}

void main() {
  test('email and code input', () {
    expect(AuthInput.isEmail(' a@b.co '), isTrue);
    expect(AuthInput.isEmail('a@b'), isFalse);
    expect(AuthInput.isCode('123456'), isTrue);
  });

  test('redirect rules', () {
    const me = SignedIn(Me(id: 'u', role: 'user'));
    // Sign-in comes first, even on the very first run.
    expect(redirectFor('/', onboarded: false, auth: const SignedOut()), Routes.signIn);
    expect(redirectFor(Routes.signIn, onboarded: false, auth: const SignedOut()), isNull);
    expect(redirectFor(Routes.onboarding, onboarded: false, auth: const SignedOut()), Routes.signIn);
    expect(redirectFor('/quiz', onboarded: false, auth: const SignedOut(), uri: Uri.parse('/quiz')), '/sign-in?next=%2Fquiz');
    expect(redirectFor(Routes.splash, onboarded: false, auth: const AuthUnknown()), isNull);
    // Then, once signed in, region/notification setup, remembering the way.
    expect(redirectFor(Routes.signIn, onboarded: false, auth: me), Routes.onboarding);
    expect(redirectFor('/', onboarded: false, auth: me), Routes.onboarding);
    expect(redirectFor(Routes.onboarding, onboarded: false, auth: me), isNull);
    expect(redirectFor(Routes.signIn, onboarded: false, auth: me, uri: Uri.parse('/sign-in?next=/quiz')), '/onboarding?next=%2Fquiz');
    expect(redirectFor(Routes.splash, onboarded: false, auth: me, uri: Uri.parse('/starting?next=/quiz')), '/onboarding?next=%2Fquiz');
    expect(redirectFor(Routes.settings, onboarded: false, auth: me), '/onboarding?next=%2Fsettings');
    expect(redirectFor(Routes.onboarding, onboarded: true, auth: me, uri: Uri.parse('/onboarding?next=/quiz')), '/quiz');
    expect(redirectFor(Routes.onboarding, onboarded: true, auth: me), Routes.today);
    expect(redirectFor(Routes.signIn, onboarded: true, auth: me), Routes.today);
    expect(redirectFor(Routes.signIn, onboarded: true, auth: const SignedOut()), isNull);
    // Signed out, everything else leads to sign-in, remembering the way.
    expect(redirectFor(Routes.onboarding, onboarded: true, auth: const SignedOut()), Routes.signIn);
    expect(redirectFor('/', onboarded: true, auth: const SignedOut()), Routes.signIn);
    expect(redirectFor(Routes.settings, onboarded: true, auth: const SignedOut()), '/sign-in?next=%2Fsettings');
    expect(redirectFor('/quiz', onboarded: true, auth: const SignedOut(), uri: Uri.parse('/quiz?x=1')), '/sign-in?next=%2Fquiz%3Fx%3D1');
    expect(redirectFor('/kids', onboarded: true, auth: const SignedOut(), kidMode: true), '/sign-in?next=%2Fkids');
    expect(redirectFor(Routes.signIn, onboarded: true, auth: me, uri: Uri.parse('/sign-in?next=/quiz')), '/quiz');
    expect(redirectFor(Routes.signIn, onboarded: true, auth: me, uri: Uri.parse('/sign-in?next=//evil.example')), Routes.today);
    expect(redirectFor(Routes.signIn, onboarded: true, auth: me, uri: Uri.parse('/sign-in?next=/onboarding')), Routes.today);
    // While the saved session is read, a short start screen; then on to where it was going.
    expect(redirectFor('/quiz', onboarded: true, auth: const AuthUnknown(), uri: Uri.parse('/quiz')), '/starting?next=%2Fquiz');
    expect(redirectFor(Routes.splash, onboarded: true, auth: const AuthUnknown()), isNull);
    expect(redirectFor(Routes.splash, onboarded: true, auth: me, uri: Uri.parse('/starting?next=/quiz')), '/quiz');
    expect(redirectFor(Routes.splash, onboarded: true, auth: const SignedOut(), uri: Uri.parse('/starting?next=/quiz')), '/sign-in?next=%2Fquiz');
    expect(redirectFor(Routes.splash, onboarded: true, auth: const SignedOut()), Routes.signIn);
  });

  test('OTP sign-in stores tokens, carries device settings into the profile, sign-out revokes', () async {
    final (c, adapter, store) = await setup(prefs: {'settings.language': 'bn', 'settings.region': 'r-dhaka', 'settings.timezone': 'Asia/Dhaka'});
    expect(await settled(c), isA<SignedOut>());
    final auth = c.read(authProvider.notifier);
    await auth.requestOtp('a@b.co');
    await auth.verifyOtp('a@b.co', '123456');
    final s = c.read(authProvider);
    expect(s, isA<SignedIn>());
    expect((s as SignedIn).isNewUser, isTrue);
    expect(s.me.regionId, 'r-dhaka');
    expect((await store.read())?.accessToken, 'a1');
    final patch = adapter.calls.firstWhere((o) => o.method == 'PATCH');
    expect(patch.data, {'locale': 'bn', 'regionId': 'r-dhaka', 'timezone': 'Asia/Dhaka'});

    await auth.signOut();
    expect(c.read(authProvider), isA<SignedOut>());
    expect(await store.read(), isNull);
    expect(adapter.calls.firstWhere((o) => o.path == '/auth/logout').data, {'refreshToken': 'r1'});
  });

  test('restores a stored session', () async {
    final (c, _, _) = await setup(tokens: const TokenPair(accessToken: 'a', refreshToken: 'r'));
    final s = await settled(c);
    expect(s, isA<SignedIn>());
    expect((s as SignedIn).me.email, 'a@b.co');
  });

  group('long-lived session', () {
    final expired = TokenPair(accessToken: 'old', refreshToken: 'r0', expiresAt: DateTime.now().subtract(const Duration(hours: 1)));
    const me = {'id': 'u1', 'role': 'user', 'email': 'a@b.co'};
    DioException offline(RequestOptions o) => DioException(requestOptions: o, type: DioExceptionType.connectionTimeout);

    test('start-up refreshes an expired access token silently and stays signed in', () async {
      var refreshes = 0;
      final (c, adapter, store) = await setup(tokens: expired, handler: (o) async {
        if (o.path == '/auth/refresh') return (refreshes++, (200, {'accessToken': 'new', 'refreshToken': 'r1', 'expiresIn': 900})).$2;
        return o.headers['Authorization'] == 'Bearer new' ? (200, me) : (401, {'message': 'expired'});
      });
      expect(await settled(c), isA<SignedIn>());
      expect(refreshes, 1);
      expect((await store.read())!.refreshToken, 'r1');
      expect(adapter.calls.firstWhere((o) => o.path == '/me').headers['Authorization'], 'Bearer new');
    });

    test('a stored refresh token without an access token is enough', () async {
      final (c, _, store) = await setup(tokens: TokenPair.fromStored({'refreshToken': 'r0'}), handler: (o) async {
        if (o.path == '/auth/refresh') return (200, {'accessToken': 'new', 'refreshToken': 'r1', 'expiresIn': 900});
        return o.headers['Authorization'] == 'Bearer new' ? (200, me) : (401, {'message': 'expired'});
      });
      expect(await settled(c), isA<SignedIn>());
      expect((await store.read())!.accessToken, 'new');
    });

    test('no connection during refresh keeps the user signed in', () async {
      final (c, _, store) = await setup(
        tokens: expired,
        prefs: {'auth.me': '{"id":"u1","role":"user","email":"a@b.co"}'},
        handler: (o) async => o.path == '/auth/refresh' ? throw offline(o) : (401, {'message': 'expired'}),
      );
      final s = await settled(c);
      expect(s, isA<SignedIn>());
      expect((s as SignedIn).me.email, 'a@b.co');
      expect((await store.read())!.refreshToken, 'r0');
      // Resuming while still offline changes nothing.
      await c.read(authProvider.notifier).resume();
      expect(c.read(authProvider), isA<SignedIn>());
      expect(await store.read(), isNotNull);
    });

    test('a server error during refresh keeps the user signed in', () async {
      final (c, _, store) = await setup(tokens: expired, handler: (o) async => o.path == '/auth/refresh' ? (503, {'message': 'down'}) : (401, {'message': 'expired'}));
      expect(await settled(c), isA<SignedIn>());
      expect(await store.read(), isNotNull);
    });

    test('a rejected refresh token signs out cleanly', () async {
      final (c, adapter, store) = await setup(tokens: expired, handler: (o) async => o.path == '/auth/refresh' ? (401, {'message': 'revoked'}) : (401, {'message': 'expired'}));
      expect(await settled(c), isA<SignedOut>());
      expect(await store.read(), isNull);
      expect(adapter.calls.where((o) => o.path == '/me'), isEmpty);
    });

    test('resume renews an access token that expired in the background', () async {
      var refreshes = 0;
      final (c, _, store) = await setup(tokens: TokenPair.fromJson({'accessToken': 'a', 'refreshToken': 'r0', 'expiresIn': 900}), handler: (o) async {
        if (o.path == '/auth/refresh') return (refreshes++, (200, {'accessToken': 'new', 'refreshToken': 'r1', 'expiresIn': 900})).$2;
        return (200, me);
      });
      expect(await settled(c), isA<SignedIn>());
      await c.read(authProvider.notifier).resume();
      expect(refreshes, 0); // still fresh
      await store.write(expired);
      await c.read(authProvider.notifier).resume();
      expect(refreshes, 1);
      expect((await store.read())!.refreshToken, 'r1');
      expect(c.read(authProvider), isA<SignedIn>());
    });

    test('a rejected refresh on resume signs out', () async {
      final (c, _, store) = await setup(tokens: TokenPair.fromJson({'accessToken': 'a', 'refreshToken': 'r0', 'expiresIn': 900}), handler: (o) async {
        if (o.path == '/auth/refresh') return (403, {'message': 'revoked'});
        return (200, me);
      });
      expect(await settled(c), isA<SignedIn>());
      await store.write(expired);
      await c.read(authProvider.notifier).resume();
      expect(c.read(authProvider), isA<SignedOut>());
      expect(await store.read(), isNull);
    });
  });

  testWidgets('first run: sign-in first, language switch and validation', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'settings.language': 'en'});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(const AppConfig(apiBaseUrl: 'http://test', flavor: Flavor.dev)),
        prefsProvider.overrideWithValue(prefs),
      ],
      child: const UpasonaApp(),
    ));
    await tester.pumpAndSettle();
    // No language/region steps before signing in: the sign-in screen is first.
    expect(find.text('Send code'), findsOneWidget);
    expect(find.text('Your region'), findsNothing);
    // The language can be switched right here.
    expect(find.byKey(const Key('language-switch')), findsOneWidget);
    await tester.tap(find.text('हिन्दी'));
    await tester.pumpAndSettle();
    expect(prefs.getString('settings.language'), 'hi');
    expect(find.text('Send code'), findsNothing);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(prefs.getString('settings.language'), 'en');
    expect(find.text('Send code'), findsOneWidget);
    expect(prefs.getBool('settings.onboarded'), isNull);

    await tester.enterText(find.byKey(const Key('destination')), 'not-an-email');
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email'), findsOneWidget);
    // Email only: no phone/SMS choice, and no unconfigured Google/Apple buttons.
    expect(find.byType(SegmentedButton<String>), findsOneWidget); // the language switch
    expect(find.text('Phone'), findsNothing);
    expect(find.byIcon(Icons.phone_outlined), findsNothing);
    expect(find.text('Continue with Google'), findsNothing);
    expect(find.text('Continue with Apple'), findsNothing);

    // One screen for both: returning people sign in, new people get an account.
    expect(find.text('Sign in or sign up'), findsOneWidget);
    expect(find.text('New here? The same code creates your free account.'), findsOneWidget);
    expect(find.text('Daily Vedic Life by Bangladesh Agniveer'), findsOneWidget);
    expect(find.text('Fearless Knights of Truth'), findsOneWidget);
    expect(find.text('Continue without signing in'), findsNothing);
    // Nothing else opens without signing in.
    final router = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first)).read(routerProvider);
    router.go('/settings');
    await tester.pumpAndSettle();
    expect(find.text('Send code'), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, Routes.signIn);
  });

  testWidgets('after sign-in: region and notifications once, saved to the profile', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'settings.language': 'en'});
    final prefs = await SharedPreferences.getInstance();
    final perms = FakePerms();
    final store = MemoryTokenStore(const TokenPair(accessToken: 'a', refreshToken: 'r'));
    final adapter = FakeAdapter((o) async => switch ('${o.method} ${o.path}') {
          'GET /me' => (200, {'id': 'u1', 'role': 'user', 'email': 'a@b.co', 'locale': 'en'}),
          'PATCH /me' => (200, {'id': 'u1', 'role': 'user', 'email': 'a@b.co', 'locale': 'en', 'regionId': 'r2', 'timezone': 'Asia/Kolkata'}),
          _ => (404, {'message': 'nope'}),
        });
    await tester.pumpWidget(ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(const AppConfig(apiBaseUrl: 'http://test', flavor: Flavor.dev)),
        prefsProvider.overrideWithValue(prefs),
        tokenStoreProvider.overrideWithValue(store),
        apiClientProvider.overrideWith((ref) => ApiClient(baseUrl: 'http://api', tokens: store, adapter: adapter, locale: () => 'en')),
        notificationPermissionsProvider.overrideWithValue(perms),
        regionsProvider.overrideWith((ref) async => [
              Region(id: 'r1', code: 'dhaka', name: LocalizedText.fromJson({'bn': 'ঢাকা', 'en': 'Dhaka'}), country: 'BD', timezone: 'Asia/Dhaka', isDefault: true),
              Region(id: 'r2', code: 'kolkata', name: LocalizedText.fromJson({'bn': 'কলকাতা', 'en': 'Kolkata'}), country: 'IN', timezone: 'Asia/Kolkata'),
            ]),
      ],
      child: const UpasonaApp(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Daily Vedic Life'), findsOneWidget);
    expect(find.text('Your region'), findsOneWidget);
    await tester.tap(find.text('Kolkata'));
    await tester.pumpAndSettle();
    expect(prefs.getString('settings.timezone'), 'Asia/Kolkata');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Allow'));
    await tester.pumpAndSettle();
    expect(perms.requests, 1);
    expect(find.text('Notifications are on'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(prefs.getBool('settings.onboarded'), isTrue);
    expect(adapter.calls.firstWhere((o) => o.method == 'PATCH').data, {'regionId': 'r2', 'timezone': 'Asia/Kolkata'});
    final router = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first)).read(routerProvider);
    expect(router.routeInformationProvider.value.uri.path, Routes.today);
  });
}
