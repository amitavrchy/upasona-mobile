/// Access + refresh token pair as issued by /auth/* and /auth/refresh.
class TokenPair {
  const TokenPair({required this.accessToken, required this.refreshToken, this.expiresAt});

  final String accessToken;
  final String refreshToken;
  final DateTime? expiresAt;

  factory TokenPair.fromJson(Map<String, dynamic> j, {DateTime? now}) {
    final expiresIn = j['expiresIn'];
    return TokenPair(
      accessToken: j['accessToken'] as String,
      refreshToken: j['refreshToken'] as String,
      expiresAt: expiresIn is num ? (now ?? DateTime.now()).add(Duration(seconds: expiresIn.toInt())) : null,
    );
  }

  /// True when the access token is missing or expires within [skew] (refresh proactively).
  bool expiresSoon({Duration skew = const Duration(seconds: 30), DateTime? now}) =>
      accessToken.isEmpty || (expiresAt != null && !(now ?? DateTime.now()).add(skew).isBefore(expiresAt!));

  Map<String, dynamic> toJson() => {'accessToken': accessToken, 'refreshToken': refreshToken, if (expiresAt != null) 'expiresAt': expiresAt!.toIso8601String()};

  factory TokenPair.fromStored(Map<String, dynamic> j) => TokenPair(
        // A pair with only a refresh token is still a session: the access token is fetched on first use.
        accessToken: j['accessToken'] as String? ?? '',
        refreshToken: j['refreshToken'] as String,
        expiresAt: j['expiresAt'] is String ? DateTime.tryParse(j['expiresAt'] as String) : null,
      );
}

/// Where tokens live. The app uses secure storage; tests use [MemoryTokenStore].
abstract class TokenStore {
  Future<TokenPair?> read();
  Future<void> write(TokenPair tokens);
  Future<void> clear();
}

class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this._tokens]);
  TokenPair? _tokens;

  @override
  Future<TokenPair?> read() async => _tokens;
  @override
  Future<void> write(TokenPair tokens) async => _tokens = tokens;
  @override
  Future<void> clear() async => _tokens = null;
}
