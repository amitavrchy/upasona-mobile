import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/providers.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/settings/settings.dart';
import '../../data/api_exception.dart';
import '../../data/cache/media_cache.dart';
import '../../data/models/user.dart';
import '../../data/providers.dart';
import '../../data/sync/sync_providers.dart';
import '../../data/token_store.dart';
import 'social_sign_in.dart';

sealed class AuthState {
  const AuthState();
}

/// Still reading stored tokens at start-up.
class AuthUnknown extends AuthState {
  const AuthUnknown();
}

class SignedOut extends AuthState {
  const SignedOut();
}

class SignedIn extends AuthState {
  const SignedIn(this.me, {this.isNewUser = false});
  final Me me;
  final bool isNewUser;
}

final socialSignInProvider = Provider<SocialSignIn>((ref) => PlatformSocialSignIn(ref.watch(appConfigProvider)));

class AuthController extends Notifier<AuthState> {
  static const _kMe = 'auth.me';

  @override
  AuthState build() {
    ref.listen(sessionEndedProvider, (_, _) => unawaited(_signedOutLocally()));
    unawaited(_restore());
    return const AuthUnknown();
  }

  TokenStore get _tokens => ref.read(tokenStoreProvider);

  /// A stored session lasts until the user signs out or the server rejects the refresh token:
  /// an expired access token is refreshed silently, and being offline keeps the session.
  Future<void> _restore() async {
    if (await _tokens.read() == null) {
      state = const SignedOut();
      return;
    }
    TokenPair? fresh;
    try {
      fresh = await ref.read(apiClientProvider).auth.ensureFresh();
    } on DioException {
      fresh = await _tokens.read();
      // Offline or server trouble: keep the session and try again on the next request.
    }
    if (fresh == null) return _signedOutLocally();
    try {
      state = SignedIn(await _loadMe());
    } on ApiException catch (e) {
      if (e.isAuth && await _tokens.read() == null) return _signedOutLocally();
      // Offline at start-up (or a passing server error): stay signed in with the last known profile.
      final cached = ref.read(prefsProvider)?.getString(_kMe);
      state = SignedIn(cached != null ? Me.fromJson(jsonDecode(cached) as Map<String, dynamic>) : const Me(id: '', role: 'user'));
    }
  }

  Future<Me> _loadMe() async {
    final j = await ref.read(apiClientProvider).get<Map<String, dynamic>>('/me');
    await ref.read(prefsProvider)?.setString(_kMe, jsonEncode(j));
    return Me.fromJson(j);
  }

  /// Back in the foreground: renew an expired access token before the screens ask for data.
  Future<void> resume() async {
    if (state is! SignedIn) return;
    final TokenPair? fresh;
    try {
      fresh = await ref.read(apiClientProvider).auth.ensureFresh();
    } on DioException {
      return; // offline: try again later
    }
    if (fresh == null) return _signedOutLocally(); // refresh token rejected
    final now = state;
    if (now is SignedIn && now.me.id.isEmpty) await reloadProfile();
  }

  /// Send a 6-digit code to an email address (the only channel offered: there is no SMS provider).
  Future<void> requestOtp(String email) =>
      ref.read(apiClientProvider).postPublic<Object?>('/auth/otp/request', body: {'channel': 'email', 'destination': email});

  Future<void> verifyOtp(String email, String code) => _complete(
    ref.read(apiClientProvider).postPublic<Map<String, dynamic>>('/auth/otp/verify', body: {'channel': 'email', 'destination': email, 'code': code}),
  );

  /// Returns false when the user cancelled.
  Future<bool> signInWithGoogle() => _social((s) => s.google(), '/auth/google');
  Future<bool> signInWithApple() => _social((s) => s.apple(), '/auth/apple');

  Future<bool> _social(Future<SocialToken> Function(SocialSignIn) get, String path) async {
    final SocialToken t;
    try {
      t = await get(ref.read(socialSignInProvider));
    } on SocialSignInCancelled {
      return false;
    }
    await _complete(ref.read(apiClientProvider).postPublic<Map<String, dynamic>>(path, body: {'idToken': t.idToken, if (t.name != null) 'name': t.name}));
    return true;
  }

  Future<void> _complete(Future<Map<String, dynamic>> call) async {
    final res = await call;
    final result = SignInResult.fromJson(res);
    await _forgetSaved();
    await _tokens.write(TokenPair.fromJson(res));
    var me = await _loadMe();
    // Carry the device choices (language, region) into a fresh profile.
    final s = ref.read(settingsProvider);
    final patch = <String, dynamic>{
      if (me.locale != s.languageCode) 'locale': s.languageCode,
      if (s.regionId != null && me.regionId == null) 'regionId': s.regionId,
      if (s.timezone != null && me.timezone == null) 'timezone': s.timezone,
    };
    if (patch.isNotEmpty) {
      try {
        me = Me.fromJson(await ref.read(apiClientProvider).patch<Map<String, dynamic>>('/me', body: patch));
      } on ApiException {
        // Non-fatal: profile can be edited later.
      }
    }
    state = SignedIn(me, isNewUser: result.isNewUser);
    unawaited(ref.read(syncEngineProvider).sync().catchError((_) {}));
  }

  /// PATCH /me and keep the new profile.
  Future<Me> updateProfile(Map<String, dynamic> patch) async {
    final j = await ref.read(apiClientProvider).patch<Map<String, dynamic>>('/me', body: patch);
    await ref.read(prefsProvider)?.setString(_kMe, jsonEncode(j));
    final me = Me.fromJson(j);
    state = SignedIn(me);
    return me;
  }

  /// DELETE /me, then forget everything on this device.
  Future<void> deleteAccount() async {
    await ref.read(apiClientProvider).delete<Object?>('/me');
    await _signedOutLocally();
  }

  /// Revoke the refresh token (best effort) and drop this account's local data.
  Future<void> signOut() async {
    final t = await _tokens.read();
    if (t != null) {
      await ref.read(notificationServiceProvider).unregisterDevice();
      try {
        await ref.read(apiClientProvider).postPublic<Object?>('/auth/logout', body: {'refreshToken': t.refreshToken});
      } on ApiException {
        // Offline: the token expires on its own.
      }
    }
    await _signedOutLocally();
  }

  /// Get the profile again (the app started offline with the last known one).
  Future<void> reloadProfile() async {
    try {
      final before = ref.read(prefsProvider)?.getString(_kMe);
      final me = await _loadMe();
      final now = state;
      if (now is SignedIn && (now.me.id.isEmpty || ref.read(prefsProvider)?.getString(_kMe) != before)) state = SignedIn(me);
    } on ApiException {
      // Still the last known profile.
    }
  }

  /// Saved answers and files belong to the account they were loaded for.
  Future<void> _forgetSaved() async {
    try {
      await ref.read(responseCacheProvider).clear();
      await ref.read(mediaCacheProvider).clear();
    } catch (e) {
      debugPrint('clearing saved data: $e');
    }
  }

  Future<void> _signedOutLocally() async {
    await _tokens.clear();
    await _forgetSaved();
    await ref.read(prefsProvider)?.remove(_kMe);
    await ref.read(syncEngineProvider).reset();
    state = const SignedOut();
  }
}

final authProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);

/// Basic client-side checks before calling the API (server validates again).
abstract final class AuthInput {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[A-Za-z]{2,}$');
  static bool isEmail(String v) => _email.hasMatch(v.trim());

  static bool isCode(String v) => RegExp(r'^\d{6}$').hasMatch(v.trim());
}
