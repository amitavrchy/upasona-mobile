import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// A push as the app needs it: text plus the route to open.
class PushMessage {
  const PushMessage({this.title, this.body, this.route, this.notificationId});
  final String? title;
  final String? body;
  final String? route;
  final String? notificationId;

  /// Backend sends `deepLink` (campaigns) and `notificationId` in data.
  factory PushMessage.fromData(Map<String, dynamic> data, {String? title, String? body}) {
    final link = data['deepLink'] ?? data['route'];
    return PushMessage(
      title: title,
      body: body,
      route: link is String && link.startsWith('/') ? link : (data['notificationId'] != null ? '/inbox' : null),
      notificationId: data['notificationId'] as String?,
    );
  }
}

/// Push transport. [FirebasePushMessaging] when Firebase is configured, else none.
abstract class PushMessaging {
  /// False when the build has no Firebase config: push is off, everything else works.
  Future<bool> init();
  Future<String?> token();
  Stream<String> get onTokenRefresh;
  Stream<PushMessage> get onForeground;
  Stream<PushMessage> get onOpened;
  Future<PushMessage?> initialMessage();
  Future<void> deleteToken();
}

/// Background isolate entry: system shows notification messages itself; just bring Firebase up.
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  await FirebasePushMessaging.initFirebase();
}

class FirebasePushMessaging implements PushMessaging {
  static const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const _appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const _sender = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  static const _project = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const _vapid = String.fromEnvironment('FIREBASE_VAPID_KEY');

  bool _ok = false;

  /// Options from dart-defines, or the native config files (google-services.json / GoogleService-Info.plist).
  static Future<bool> initFirebase() async {
    if (Firebase.apps.isNotEmpty) return true;
    try {
      if (_apiKey.isNotEmpty && _appId.isNotEmpty && _sender.isNotEmpty && _project.isNotEmpty) {
        await Firebase.initializeApp(options: const FirebaseOptions(apiKey: _apiKey, appId: _appId, messagingSenderId: _sender, projectId: _project));
      } else if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS)) {
        await Firebase.initializeApp();
      } else {
        return false;
      }
      return true;
    } catch (e) {
      debugPrint('push disabled (no Firebase config): $e');
      return false;
    }
  }

  static PushMessage _map(RemoteMessage m) => PushMessage.fromData(m.data, title: m.notification?.title, body: m.notification?.body);

  @override
  Future<bool> init() async {
    _ok = await initFirebase();
    if (_ok && !kIsWeb) FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
    return _ok;
  }

  @override
  Future<String?> token() async {
    if (!_ok) return null;
    try {
      final m = FirebaseMessaging.instance;
      final next = m.onRegistered.first.timeout(const Duration(seconds: 20));
      await m.register(vapidKey: kIsWeb && _vapid.isNotEmpty ? _vapid : null);
      return await next;
    } catch (e) {
      debugPrint('no FCM token: $e');
      return null;
    }
  }

  @override
  Stream<String> get onTokenRefresh => _ok ? FirebaseMessaging.instance.onRegistered : const Stream.empty();
  @override
  Stream<PushMessage> get onForeground => _ok ? FirebaseMessaging.onMessage.map(_map) : const Stream.empty();
  @override
  Stream<PushMessage> get onOpened => _ok ? FirebaseMessaging.onMessageOpenedApp.map(_map) : const Stream.empty();
  @override
  Future<PushMessage?> initialMessage() async {
    if (!_ok) return null;
    final m = await FirebaseMessaging.instance.getInitialMessage();
    return m == null ? null : _map(m);
  }

  @override
  Future<void> deleteToken() async {
    if (_ok) await FirebaseMessaging.instance.unregister();
  }
}
