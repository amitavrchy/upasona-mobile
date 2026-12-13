import 'package:flutter/foundation.dart';

/// Build flavour, from `--dart-define=FLAVOR=dev|staging|prod` (default dev).
enum Flavor { dev, staging, prod }

/// Compile-time configuration. Pass values with `--dart-define`, e.g.
/// `flutter run --dart-define=API_BASE_URL=http://192.168.1.5:3000 --dart-define=FLAVOR=dev`.
class AppConfig {
  const AppConfig({required this.apiBaseUrl, required this.flavor, this.googleServerClientId = '', this.appleSignIn = false, this.webBaseUrl = 'http://localhost:3002'});

  /// Public web app (certificate verify links, shares). WEB_BASE_URL.
  final String webBaseUrl;

  final String apiBaseUrl;
  final Flavor flavor;

  /// OAuth web client id the backend verifies Google ID tokens against (GOOGLE_SERVER_CLIENT_ID).
  /// Empty hides Google sign-in.
  final String googleServerClientId;

  /// Sign in with Apple is enabled for this build (APPLE_SIGN_IN=true, needs the iOS capability).
  final bool appleSignIn;

  bool get isProd => flavor == Flavor.prod;

  static const _apiFromEnv = String.fromEnvironment('API_BASE_URL');
  static const _flavorFromEnv = String.fromEnvironment('FLAVOR', defaultValue: 'dev');
  static const _googleFromEnv = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');
  static const _appleFromEnv = bool.fromEnvironment('APPLE_SIGN_IN');
  static const _webFromEnv = String.fromEnvironment('WEB_BASE_URL', defaultValue: 'http://localhost:3002');

  /// The configuration for this build and platform.
  static AppConfig get current => resolve(
    apiFromEnv: _apiFromEnv,
    flavorFromEnv: _flavorFromEnv,
    isWeb: kIsWeb,
    platform: defaultTargetPlatform,
    googleServerClientId: _googleFromEnv,
    appleSignIn: _appleFromEnv,
    webBaseUrl: _webFromEnv,
  );

  /// Pure resolver (unit-tested): an explicit API_BASE_URL wins; otherwise the Android
  /// emulator reaches the host at 10.0.2.2 and everything else uses localhost.
  static AppConfig resolve({
    required String apiFromEnv,
    required String flavorFromEnv,
    required bool isWeb,
    required TargetPlatform platform,
    String googleServerClientId = '',
    bool appleSignIn = false,
    String webBaseUrl = 'http://localhost:3002',
  }) {
    final flavor = Flavor.values.firstWhere((f) => f.name == flavorFromEnv, orElse: () => Flavor.dev);
    final fallback = !isWeb && platform == TargetPlatform.android ? 'http://10.0.2.2:3000' : 'http://localhost:3000';
    final raw = apiFromEnv.trim().isEmpty ? fallback : apiFromEnv.trim();
    return AppConfig(
      apiBaseUrl: raw.endsWith('/') ? raw.substring(0, raw.length - 1) : raw,
      flavor: flavor,
      googleServerClientId: googleServerClientId.trim(),
      appleSignIn: appleSignIn,
      webBaseUrl: webBaseUrl.endsWith('/') ? webBaseUrl.substring(0, webBaseUrl.length - 1) : webBaseUrl,
    );
  }
}
