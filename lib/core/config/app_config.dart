import 'package:flutter/foundation.dart';

/// Build flavour, from `--dart-define=FLAVOR=dev|staging|prod` (default dev).
enum Flavor { dev, staging, prod }

/// Compile-time configuration. Pass values with `--dart-define`, e.g.
/// `flutter run --dart-define=API_BASE_URL=http://192.168.1.5:3000 --dart-define=FLAVOR=dev`.
class AppConfig {
  const AppConfig({required this.apiBaseUrl, required this.flavor});

  final String apiBaseUrl;
  final Flavor flavor;

  bool get isProd => flavor == Flavor.prod;

  static const _apiFromEnv = String.fromEnvironment('API_BASE_URL');
  static const _flavorFromEnv = String.fromEnvironment('FLAVOR', defaultValue: 'dev');

  /// The configuration for this build and platform.
  static AppConfig get current => resolve(
        apiFromEnv: _apiFromEnv,
        flavorFromEnv: _flavorFromEnv,
        isWeb: kIsWeb,
        platform: defaultTargetPlatform,
      );

  /// Pure resolver (unit-tested): an explicit API_BASE_URL wins; otherwise the Android
  /// emulator reaches the host at 10.0.2.2 and everything else uses localhost.
  static AppConfig resolve({required String apiFromEnv, required String flavorFromEnv, required bool isWeb, required TargetPlatform platform}) {
    final flavor = Flavor.values.firstWhere((f) => f.name == flavorFromEnv, orElse: () => Flavor.dev);
    final fallback = !isWeb && platform == TargetPlatform.android ? 'http://10.0.2.2:3000' : 'http://localhost:3000';
    final raw = apiFromEnv.trim().isEmpty ? fallback : apiFromEnv.trim();
    return AppConfig(apiBaseUrl: raw.endsWith('/') ? raw.substring(0, raw.length - 1) : raw, flavor: flavor);
  }
}
