import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/settings/settings.dart';
import '../features/auth/auth_controller.dart';
import '../features/auth/sign_in_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/today/today_screen.dart';

/// Route paths, shared by navigation code and deep links.
abstract final class Routes {
  static const today = '/';
  static const onboarding = '/onboarding';
  static const signIn = '/sign-in';
}

/// Pure redirect rules (unit-tested).
String? redirectFor(String location, {required bool onboarded, required AuthState auth}) {
  if (!onboarded) return location == Routes.onboarding ? null : Routes.onboarding;
  if (location == Routes.onboarding) return Routes.today;
  if (location == Routes.signIn && auth is SignedIn) return Routes.today;
  return null;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(settingsProvider.select((s) => s.onboarded), (_, _) => refresh.value++);
  ref.listen(authProvider, (_, _) => refresh.value++);
  final router = GoRouter(
    initialLocation: Routes.today,
    refreshListenable: refresh,
    redirect: (context, state) => redirectFor(state.matchedLocation, onboarded: ref.read(settingsProvider).onboarded, auth: ref.read(authProvider)),
    routes: [
      GoRoute(path: Routes.today, builder: (context, state) => const TodayScreen()),
      GoRoute(path: Routes.onboarding, builder: (context, state) => const OnboardingScreen()),
      GoRoute(
        path: Routes.signIn,
        builder: (context, state) => SignInScreen(redirect: state.uri.queryParameters['next']),
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
