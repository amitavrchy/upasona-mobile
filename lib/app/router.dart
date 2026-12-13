import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/today/today_screen.dart';

/// Route paths, shared by navigation code and deep links.
abstract final class Routes {
  static const today = '/';
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: Routes.today,
    routes: [
      GoRoute(path: Routes.today, builder: (context, state) => const TodayScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
