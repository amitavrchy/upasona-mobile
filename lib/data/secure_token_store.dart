import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'token_store.dart';

/// Tokens in the platform keystore (Keychain / Android Keystore-backed EncryptedSharedPreferences).
class SecureTokenStore implements TokenStore {
  SecureTokenStore([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'upasona.tokens';
  final FlutterSecureStorage _storage;
  TokenPair? _cache;
  bool _loaded = false;

  @override
  Future<TokenPair?> read() async {
    if (_loaded) return _cache;
    try {
      final raw = await _storage.read(key: _key);
      _cache = raw == null ? null : TokenPair.fromStored(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      _cache = null; // unreadable (e.g. keystore reset after restore): treat as signed out
    }
    _loaded = true;
    return _cache;
  }

  @override
  Future<void> write(TokenPair tokens) async {
    _cache = tokens;
    _loaded = true;
    await _storage.write(key: _key, value: jsonEncode(tokens.toJson()));
  }

  @override
  Future<void> clear() async {
    _cache = null;
    _loaded = true;
    await _storage.delete(key: _key);
  }
}
