import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

enum NotifPermission { granted, denied, permanentlyDenied, unsupported }

/// OS notification permission (Android 13+, iOS, web).
abstract class NotificationPermissions {
  Future<NotifPermission> status();
  Future<NotifPermission> request();
  Future<bool> openSettings();
}

class PlatformNotificationPermissions implements NotificationPermissions {
  static NotifPermission _map(PermissionStatus s) => switch (s) {
    PermissionStatus.granted || PermissionStatus.limited || PermissionStatus.provisional => NotifPermission.granted,
    PermissionStatus.permanentlyDenied || PermissionStatus.restricted => NotifPermission.permanentlyDenied,
    _ => NotifPermission.denied,
  };

  Future<NotifPermission> _guard(Future<PermissionStatus> Function() fn) async {
    try {
      return _map(await fn());
    } catch (_) {
      return NotifPermission.unsupported;
    }
  }

  @override
  Future<NotifPermission> status() => _guard(() => Permission.notification.status);
  @override
  Future<NotifPermission> request() => _guard(() => Permission.notification.request());
  @override
  Future<bool> openSettings() async {
    try {
      return await openAppSettings();
    } catch (_) {
      return false;
    }
  }
}

final notificationPermissionsProvider = Provider<NotificationPermissions>((ref) => PlatformNotificationPermissions());
