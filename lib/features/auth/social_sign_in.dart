import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../core/config/app_config.dart';

/// An ID token from a provider, sent to /auth/google or /auth/apple.
typedef SocialToken = ({String idToken, String? name});

/// Thrown when the user closes the provider sheet (not an error to show).
class SocialSignInCancelled implements Exception {}

/// Google / Apple sign-in. Each is offered only when configured for this build and platform.
abstract class SocialSignIn {
  bool get googleAvailable;
  Future<bool> appleAvailable();
  Future<SocialToken> google();
  Future<SocialToken> apple();
}

class PlatformSocialSignIn implements SocialSignIn {
  PlatformSocialSignIn(this.config);
  final AppConfig config;
  Future<void>? _googleInit;

  bool get _mobile => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  @override
  bool get googleAvailable => _mobile && config.googleServerClientId.isNotEmpty;

  @override
  Future<bool> appleAvailable() async {
    if (!config.appleSignIn || kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return false;
    try {
      return await SignInWithApple.isAvailable();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<SocialToken> google() async {
    final g = GoogleSignIn.instance;
    await (_googleInit ??= g.initialize(serverClientId: config.googleServerClientId));
    try {
      final account = await g.authenticate();
      final token = account.authentication.idToken;
      if (token == null) throw StateError('Google returned no ID token');
      return (idToken: token, name: account.displayName);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) throw SocialSignInCancelled();
      rethrow;
    }
  }

  @override
  Future<SocialToken> apple() async {
    try {
      final c = await SignInWithApple.getAppleIDCredential(scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName]);
      final token = c.identityToken;
      if (token == null) throw StateError('Apple returned no identity token');
      final name = [c.givenName, c.familyName].whereType<String>().join(' ').trim();
      return (idToken: token, name: name.isEmpty ? null : name);
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) throw SocialSignInCancelled();
      rethrow;
    }
  }
}
