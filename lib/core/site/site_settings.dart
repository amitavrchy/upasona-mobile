import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/app.dart';
import '../../data/models/localized.dart';
import '../../data/providers.dart';
import '../../features/community/common.dart';
import '../settings/settings.dart';
import '../tenant/tenant.dart';

/// Only https links are ever opened, whatever the server sends.
Uri? safeUrl(Object? v) {
  final u = v is String ? Uri.tryParse(v.trim()) : null;
  return u != null && u.scheme == 'https' && u.host.isNotEmpty ? u : null;
}

LocalizedText? _text(Object? v) {
  if (v is! Map && v is! String) return null;
  final t = LocalizedText.fromJson(v);
  return t.values.values.every((s) => s.trim().isEmpty) ? null : t;
}

/// The "Powered by" line, as admins write it in the console.
class PoweredBy {
  const PoweredBy({required this.text, this.url});
  final LocalizedText text;
  final Uri? url;
}

/// The organisation behind the app: who it is and where to find it.
class SangathanProfile {
  const SangathanProfile({required this.name, this.tagline, this.mission, this.missionUrl, this.links = const {}, this.contact = const TenantContact()});
  final LocalizedText name;
  final LocalizedText? tagline, mission;
  final Uri? missionUrl;
  final Map<String, Uri> links;
  final TenantContact contact;

  static const linkKeys = ['website', 'facebook', 'youtube', 'instagram', 'telegram', 'twitter'];
}

/// What the admin panel says about the organisation (public settings). An older API without these
/// keys simply shows nothing.
class SiteSettings {
  const SiteSettings({this.poweredBy, this.sangathan, this.showCommittee = false});
  final PoweredBy? poweredBy;
  final SangathanProfile? sangathan;
  final bool showCommittee;

  static const poweredByKey = 'branding.poweredBy', profileKey = 'sangathan.profile', committeeKey = 'sangathan.showCommittee';

  factory SiteSettings.fromJson(Map<String, dynamic> j) {
    final p = j[poweredByKey], s = j[profileKey];
    final text = p is Map && p['enabled'] == true ? _text(p['text']) : null;
    final name = s is Map ? _text(s['name']) : null;
    final links = s is Map && s['links'] is Map ? s['links'] as Map : const {};
    final contact = s is Map && s['contact'] is Map ? s['contact'] as Map : const {};
    return SiteSettings(
      poweredBy: text == null ? null : PoweredBy(text: text, url: safeUrl((p as Map)['url'])),
      sangathan: name == null
          ? null
          : SangathanProfile(
              name: name,
              tagline: _text((s as Map)['tagline']),
              mission: _text(s['mission']),
              missionUrl: safeUrl(s['missionUrl']),
              links: {for (final k in SangathanProfile.linkKeys) k: ?safeUrl(links[k])},
              contact: TenantContact.fromJson({for (final k in ['phone', 'email', 'address']) k: contact[k]}),
            ),
      showCommittee: j[committeeKey] == true,
    );
  }
}

/// Shown at once from the copy saved on the device, then refreshed from the server, so a change
/// in the admin panel arrives on the next start or pull to refresh. Each organisation has its own.
class SiteSettingsNotifier extends AsyncNotifier<SiteSettings> {
  String _key(String? code) => 'site.settings.${code ?? 'main'}';

  @override
  Future<SiteSettings> build() async {
    final code = ref.watch(tenantCodeProvider);
    final cached = ref.read(prefsProvider)?.getString(_key(code));
    if (cached != null) {
      try {
        final s = SiteSettings.fromJson(jsonDecode(cached) as Map<String, dynamic>);
        unawaited(Future(refresh));
        return s;
      } catch (_) {
        // A copy that no longer reads: fetch it again.
      }
    }
    return await _fetch(code) ?? const SiteSettings();
  }

  /// Null when it could not be fetched (offline, server busy).
  Future<SiteSettings?> _fetch(String? code) async {
    try {
      final j = await ref.read(apiClientProvider).get<Map<String, dynamic>>('/settings');
      final s = SiteSettings.fromJson(j);
      final keep = {for (final k in [SiteSettings.poweredByKey, SiteSettings.profileKey, SiteSettings.committeeKey]) if (j[k] != null) k: j[k]};
      await ref.read(prefsProvider)?.setString(_key(code), jsonEncode(keep));
      return s;
    } catch (_) {
      return null;
    }
  }

  /// Fetch again; a failure keeps what is shown.
  Future<void> refresh() async {
    if (!ref.mounted) return;
    final s = await _fetch(ref.read(tenantCodeProvider));
    if (s != null && ref.mounted) state = AsyncData(s);
  }
}

final siteSettingsProvider = AsyncNotifierProvider<SiteSettingsNotifier, SiteSettings>(SiteSettingsNotifier.new);

/// The settings when known; empty until then.
final siteProvider = Provider<SiteSettings>((ref) => ref.watch(siteSettingsProvider).value ?? const SiteSettings());

/// Opens a link outside the app, saying so when nothing can open it.
Future<void> openExternal(BuildContext context, WidgetRef ref, Uri uri) async {
  final ok = await ref.read(urlOpenerProvider)(uri, mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) snack(context, context.l10n.couldNotOpenLink);
}

/// "Powered by …" at the foot of a screen; nothing when admins turned it off.
class PoweredByLine extends ConsumerWidget {
  const PoweredByLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(siteProvider).poweredBy;
    if (p == null) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    final text = p.text.pick(ref.watch(settingsProvider).languageCode);
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, fontWeight: FontWeight.w600);
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Center(
        child: p.url == null
            ? Padding(padding: const EdgeInsets.all(12), child: Text(text, textAlign: TextAlign.center, style: style))
            : TextButton(onPressed: () => openExternal(context, ref, p.url!), child: Text(text, textAlign: TextAlign.center, style: style)),
      ),
    );
  }
}
