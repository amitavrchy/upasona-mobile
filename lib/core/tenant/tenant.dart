import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/api_exception.dart';
import '../../data/models/localized.dart';
import '../../data/providers.dart';
import '../settings/settings.dart';

/// Which of the two apps this build is: the main Daily Vedic Life app, or the organisation (tenant) app
/// whose name, look and features each organisation sets from the admin panel.
enum AppKind { main, tenant }

/// Overridden to [AppKind.tenant] by `lib/main_tenant.dart`.
final appKindProvider = Provider<AppKind>((ref) => AppKind.main);

/// The organisation this app talks to (sent as X-Tenant). Null in the main app.
final tenantCodeProvider = Provider<String?>((ref) => null);

/// Organisation codes: lower-case letters, digits and dashes, starting with a letter.
final tenantCodePattern = RegExp(r'^[a-z][a-z0-9-]{2,29}$');

/// A code typed by a person: trimmed, lower-cased; null when it can't be one.
String? normalizeTenantCode(String raw) {
  final c = raw.trim().toLowerCase();
  return tenantCodePattern.hasMatch(c) ? c : null;
}

class TenantContact {
  const TenantContact({this.phone, this.whatsapp, this.email, this.address, this.website, this.facebook, this.mapUrl});
  final String? phone, whatsapp, email, address, website, facebook, mapUrl;

  static String? _s(Object? v) => v is String && v.trim().isNotEmpty ? v.trim() : null;

  factory TenantContact.fromJson(Map<String, dynamic> j) => TenantContact(
        phone: _s(j['phone']),
        whatsapp: _s(j['whatsapp']),
        email: _s(j['email']),
        address: _s(j['address']),
        website: _s(j['website']),
        facebook: _s(j['facebook']),
        mapUrl: _s(j['mapUrl']),
      );

  bool get isEmpty => [phone, whatsapp, email, address, website, facebook, mapUrl].every((v) => v == null);
}

/// What `GET /tenant` says about the organisation: its name and look, which features are on and
/// which ways of messaging people it allows.
class TenantConfig {
  const TenantConfig({
    required this.code,
    required this.name,
    required this.status,
    required this.appName,
    this.title,
    this.tagline,
    this.about,
    this.logoUrl,
    this.primaryColor,
    this.defaultLanguage,
    this.contact = const TenantContact(),
    this.features = const {},
    this.sms = true,
    this.whatsapp = true,
    this.raw = const {},
  });

  final String code;
  final String name;
  final String status;
  final String appName;
  final LocalizedText? title;
  final LocalizedText? tagline;
  final LocalizedText? about;
  final String? logoUrl;
  final Color? primaryColor;
  final String? defaultLanguage;
  final TenantContact contact;
  final Map<String, bool> features;
  final bool sms;
  final bool whatsapp;

  /// The JSON it was read from (kept so it can be cached as is).
  final Map<String, dynamic> raw;

  bool get suspended => status == 'suspended';

  /// A feature the organisation hasn't mentioned counts as on.
  bool featureOn(String feature) => features[feature] ?? true;

  /// The heading on the home screen: the title in [locale], else the app name.
  String titleIn(String locale) {
    final t = title?.pick(locale) ?? '';
    return t.isNotEmpty ? t : appName;
  }

  static LocalizedText? _text(Object? v) {
    final t = LocalizedText.maybe(v);
    return t == null || t.values.isEmpty ? null : t;
  }

  factory TenantConfig.fromJson(Map<String, dynamic> j) {
    final b = (j['branding'] as Map?)?.cast<String, dynamic>() ?? const {};
    final m = (j['messaging'] as Map?)?.cast<String, dynamic>() ?? const {};
    final f = (j['features'] as Map?)?.cast<String, dynamic>() ?? const {};
    final name = j['name'] as String? ?? '';
    final appName = (b['appName'] as String?)?.trim();
    return TenantConfig(
      code: j['code'] as String? ?? '',
      name: name,
      status: j['status'] as String? ?? 'active',
      appName: appName == null || appName.isEmpty ? name : appName,
      title: _text(b['title']),
      tagline: _text(b['tagline']),
      about: _text(b['about']),
      logoUrl: TenantContact._s(b['logoUrl']),
      primaryColor: parseHexColor(b['primaryColor'] as String?),
      defaultLanguage: b['defaultLanguage'] as String?,
      contact: TenantContact.fromJson((b['contact'] as Map?)?.cast<String, dynamic>() ?? const {}),
      features: {for (final e in f.entries) if (e.value is bool) e.key: e.value as bool},
      sms: m['sms'] as bool? ?? true,
      whatsapp: m['whatsapp'] as bool? ?? true,
      raw: j,
    );
  }
}

/// `#rrggbb` (or `rrggbb`) to a colour; null when it isn't one.
Color? parseHexColor(String? hex) {
  if (hex == null) return null;
  final h = hex.trim().replaceFirst('#', '');
  if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(h)) return null;
  return Color(0xFF000000 | int.parse(h, radix: 16));
}

/// The organisation was not found (wrong code, or it was removed).
class TenantUnknown implements Exception {
  const TenantUnknown(this.code);
  final String code;
}

/// The organisation's settings: shown at once from the copy saved on the device, then refreshed
/// from the server (so the app opens offline, and admin-panel changes arrive on the next start
/// or pull to refresh). Null in the main app.
class TenantConfigNotifier extends AsyncNotifier<TenantConfig?> {
  String _key(String code) => 'tenant.config.$code';

  @override
  Future<TenantConfig?> build() async {
    final code = ref.watch(tenantCodeProvider);
    if (code == null) return null;
    final cached = ref.read(prefsProvider)?.getString(_key(code));
    if (cached != null) {
      try {
        final c = TenantConfig.fromJson(jsonDecode(cached) as Map<String, dynamic>);
        unawaited(Future(refresh));
        return c;
      } catch (_) {
        // A copy from an older version that no longer reads: fetch it again.
      }
    }
    return _fetch(code);
  }

  Future<TenantConfig> _fetch(String code) async {
    try {
      final j = await ref.read(apiClientProvider).get<Map<String, dynamic>>('/tenant');
      await ref.read(prefsProvider)?.setString(_key(code), jsonEncode(j));
      return TenantConfig.fromJson(j);
    } on ApiException catch (e) {
      if (e.isNotFound && e.errorCode == 'tenant_unknown') throw TenantUnknown(code);
      rethrow;
    }
  }

  /// Fetch again; a failure keeps what is shown (offline, server busy).
  Future<void> refresh() async {
    final code = ref.read(tenantCodeProvider);
    if (code == null) return;
    try {
      final c = await _fetch(code);
      state = AsyncData(c);
    } on TenantUnknown catch (e, s) {
      state = AsyncError(e, s);
    } catch (_) {
      if (!state.hasValue) rethrow;
    }
  }
}

final tenantConfigProvider = AsyncNotifierProvider<TenantConfigNotifier, TenantConfig?>(TenantConfigNotifier.new);

/// The organisation's settings when known (null in the main app, and while the first load runs).
final tenantProvider = Provider<TenantConfig?>((ref) => ref.watch(tenantConfigProvider).value);

/// Whether a feature is available here: always in the main app; in the tenant app as the
/// organisation set it.
final featureOnProvider = Provider<bool Function(String? feature)>((ref) {
  final t = ref.watch(tenantProvider);
  return (feature) => feature == null || t == null || t.featureOn(feature);
});

/// The feature (as the admin panel names it) a screen belongs to, from its path.
String? featureOfLocation(String location) {
  final path = location.split('?').first;
  final first = path.split('/').where((s) => s.isNotEmpty).firstOrNull;
  if (first == 'manage') return path.startsWith('/manage/messages') ? 'messaging' : null;
  return switch (first) {
    'upasona' || 'nityakarma' => 'upasona',
    'pranayam' => 'pranayam',
    'ashtanga' => 'ashtanga',
    'scripture' => 'scripture',
    'daily' => 'daily',
    'library' => 'library',
    'panjika' => 'panjika',
    'bhajan' => 'audio',
    'sanskrit' => 'sanskrit',
    'quiz' => 'quiz',
    'chat' => 'chatbot',
    'names' => 'names',
    'kids' => 'kids',
    'temples' => 'temples',
    'pandits' => 'pandits',
    'events' => 'events',
    'donate' => 'donations',
    'membership' => 'membership',
    'forum' => 'forum',
    'videos' => 'videos',
    _ => null,
  };
}

/// The app's name as people see it: the organisation's app name, or Daily Vedic Life's.
final appTitleProvider = Provider<String?>((ref) => ref.watch(tenantProvider)?.appName);

/// Saved organisation of the shared tenant app (the one people join by code).
abstract final class SavedTenant {
  static const key = 'tenant.code';
}

/// The language the organisation prefers, applied once on a device that has not chosen one.
void applyTenantLanguage(WidgetRef ref, TenantConfig t) {
  final lang = t.defaultLanguage;
  final settings = ref.read(settingsProvider.notifier);
  if (lang != null && !settings.languageChosen) unawaited(settings.setLanguage(lang));
}
