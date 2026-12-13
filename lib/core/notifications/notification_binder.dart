import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../../features/auth/auth_controller.dart';
import 'notification_service.dart';

/// Starts notifications once, opens tapped routes, and registers the device while signed in.
class NotificationBinder extends ConsumerStatefulWidget {
  const NotificationBinder({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<NotificationBinder> createState() => _NotificationBinderState();
}

class _NotificationBinderState extends ConsumerState<NotificationBinder> {
  StreamSubscription<String>? _routes;

  @override
  void initState() {
    super.initState();
    final service = ref.read(notificationServiceProvider);
    _routes = service.routes.listen((r) => ref.read(routerProvider).push(r));
    unawaited(service.start().then((_) {
      if (mounted && ref.read(authProvider) is SignedIn) return service.registerDevice();
    }).catchError((Object e) => debugPrint('notifications: $e')));
  }

  @override
  void dispose() {
    _routes?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authProvider, (prev, next) {
      if (next is SignedIn && prev is! SignedIn) unawaited(ref.read(notificationServiceProvider).registerDevice());
    });
    return widget.child;
  }
}
