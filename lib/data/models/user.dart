/// The signed-in account (`GET /me`).
class Me {
  const Me({
    required this.id,
    required this.role,
    this.email,
    this.phone,
    this.name,
    this.avatarUrl,
    this.locale,
    this.timezone,
    this.regionId,
    this.tradition,
    this.theme,
    this.fontScale,
    this.analyticsConsent,
  });

  final String id;
  final String role;
  final String? email;
  final String? phone;
  final String? name;
  final String? avatarUrl;
  final String? locale;
  final String? timezone;
  final String? regionId;
  final String? tradition;
  final String? theme;
  final double? fontScale;
  final bool? analyticsConsent;

  bool get isStaff => role != 'user';
  String get displayName => (name?.trim().isNotEmpty ?? false) ? name!.trim() : (email ?? phone ?? '');

  factory Me.fromJson(Map<String, dynamic> j) => Me(
        id: j['id'] as String,
        role: (j['role'] as String?) ?? 'user',
        email: j['email'] as String?,
        phone: j['phone'] as String?,
        name: j['name'] as String?,
        avatarUrl: j['avatarUrl'] as String?,
        locale: j['locale'] as String?,
        timezone: j['timezone'] as String?,
        regionId: j['regionId'] as String?,
        tradition: j['tradition'] as String?,
        theme: j['theme'] as String?,
        fontScale: (j['fontScale'] as num?)?.toDouble(),
        analyticsConsent: j['analyticsConsent'] as bool?,
      );
}

/// Result of an OTP / Google / Apple sign-in.
class SignInResult {
  const SignInResult({required this.accessToken, required this.refreshToken, required this.expiresIn, required this.userId, required this.isNewUser});

  final String accessToken;
  final String refreshToken;
  final int expiresIn;
  final String userId;
  final bool isNewUser;

  factory SignInResult.fromJson(Map<String, dynamic> j) => SignInResult(
        accessToken: j['accessToken'] as String,
        refreshToken: j['refreshToken'] as String,
        expiresIn: (j['expiresIn'] as num?)?.toInt() ?? 900,
        userId: (j['user'] as Map<String, dynamic>)['id'] as String,
        isNewUser: j['isNewUser'] as bool? ?? false,
      );
}
