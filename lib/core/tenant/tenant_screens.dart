import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/saved_image.dart';
import '../../app/app.dart';
import '../../data/api_exception.dart';
import '../../data/providers.dart';
import '../../features/auth/auth_controller.dart';
import '../../features/community/common.dart';
import '../settings/settings.dart';
import '../theme/app_theme.dart';
import '../widgets/error_text.dart';
import 'tenant.dart';

/// Leaves the organisation on this device (the shared tenant app only; a build made for one
/// organisation can't). Set by `lib/main_tenant.dart`.
final leaveTenantProvider = Provider<Future<void> Function()?>((ref) => null);

/// Signs out, forgets the organisation's saved settings and goes back to the join screen.
Future<void> leaveOrganisation(WidgetRef ref) async {
  final leave = ref.read(leaveTenantProvider);
  if (leave == null) return;
  if (ref.read(authProvider) is SignedIn) await ref.read(authProvider.notifier).signOut();
  final code = ref.read(tenantCodeProvider);
  if (code != null) await ref.read(prefsProvider)?.remove('tenant.config.$code');
  await leave();
}

/// In the tenant app, waits for the organisation's settings, and stands in for the app while the
/// organisation is paused or no longer exists. The main app passes straight through.
class TenantGate extends ConsumerWidget {
  const TenantGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(tenantCodeProvider) == null) return child;
    final l10n = context.l10n;
    final config = ref.watch(tenantConfigProvider);
    final canLeave = ref.watch(leaveTenantProvider) != null;
    Widget page(IconData icon, String title, String text, {List<Widget> actions = const []}) => Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Column(mainAxisSize: .min, children: [
                  Icon(icon, size: 56, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 16),
                  Text(title, style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text(text, textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  ...actions,
                ]),
              ),
            ),
          ),
        );
    final leave = canLeave ? OutlinedButton(onPressed: () => leaveOrganisation(ref), child: Text(l10n.switchOrganisation)) : const SizedBox.shrink();
    return switch (config) {
      AsyncValue(value: final t?) when t.suspended => page(
          Icons.pause_circle_outline,
          l10n.orgPausedTitle(t.name),
          l10n.orgPausedText,
          actions: [if (!t.contact.isEmpty) ContactList(contact: t.contact), leave],
        ),
      AsyncValue(value: _?) => child,
      AsyncError(error: TenantUnknown()) => page(Icons.search_off, l10n.orgNotFoundTitle, l10n.orgNotFoundText, actions: [leave]),
      AsyncError(:final error) => page(
          Icons.cloud_off,
          l10n.errorGeneric,
          errorMessage(context, error),
          actions: [FilledButton(onPressed: () => ref.invalidate(tenantConfigProvider), child: Text(l10n.retry))],
        ),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}

/// The organisation's logo, title and tagline at the top of the home screen.
class TenantHeader extends ConsumerWidget {
  const TenantHeader({super.key, required this.tenant});
  final TenantConfig tenant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    final tagline = tenant.tagline?.pick(lang) ?? '';
    return Row(children: [
      TenantLogo(tenant: tenant, size: 48),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: .start, children: [
          Text(tenant.titleIn(lang), style: t.titleLarge),
          if (tagline.isNotEmpty) Text(tagline, style: t.bodyMedium),
        ]),
      ),
    ]);
  }
}

class TenantLogo extends StatelessWidget {
  const TenantLogo({super.key, required this.tenant, this.size = 48});
  final TenantConfig tenant;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initial = CircleAvatar(
      radius: size / 2,
      backgroundColor: scheme.primaryContainer,
      child: Text(tenant.appName.characters.firstOrNull ?? '?', style: TextStyle(fontSize: size / 2.4, color: scheme.onPrimaryContainer)),
    );
    final url = tenant.logoUrl;
    if (url == null) return initial;
    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 4),
      child: SavedImage(url, width: size, height: size, fit: BoxFit.cover, errorBuilder: (_, _, _) => initial),
    );
  }
}

/// Ways to reach an organisation, each opening the right app.
class ContactList extends ConsumerWidget {
  const ContactList({super.key, required this.contact});
  final TenantContact contact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final open = ref.read(urlOpenerProvider);
    Future<void> go(Uri uri) async {
      if (!await open(uri, mode: LaunchMode.externalApplication) && context.mounted) snack(context, l10n.couldNotOpenLink);
    }

    Uri web(String v) => Uri.parse(v.startsWith('http') ? v : 'https://$v');
    final c = contact;
    return Column(children: [
      if (c.phone != null) ListTile(leading: const Icon(Icons.phone), title: Text(c.phone!), onTap: () => go(Uri(scheme: 'tel', path: c.phone))),
      if (c.whatsapp != null)
        ListTile(leading: const Icon(Icons.chat_outlined), title: Text('${l10n.channelWhatsApp} · ${c.whatsapp}'), onTap: () => go(Uri.parse('https://wa.me/${c.whatsapp!.replaceAll(RegExp(r'\D'), '')}'))),
      if (c.email != null) ListTile(leading: const Icon(Icons.email_outlined), title: Text(c.email!), onTap: () => go(Uri(scheme: 'mailto', path: c.email))),
      if (c.website != null) ListTile(leading: const Icon(Icons.language), title: Text(c.website!), onTap: () => go(web(c.website!))),
      if (c.facebook != null) ListTile(leading: const Icon(Icons.facebook), title: Text(c.facebook!), onTap: () => go(web(c.facebook!))),
      if (c.address != null)
        ListTile(
          leading: const Icon(Icons.place_outlined),
          title: Text(c.address!),
          onTap: c.mapUrl == null ? null : () => go(web(c.mapUrl!)),
        )
      else if (c.mapUrl != null)
        ListTile(leading: const Icon(Icons.map_outlined), title: Text(l10n.openMap), onTap: () => go(web(c.mapUrl!))),
    ]);
  }
}

/// About the organisation: what it says about itself and how to reach it.
class AboutOrganisationScreen extends ConsumerWidget {
  const AboutOrganisationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final t = ref.watch(tenantProvider);
    final lang = ref.watch(settingsProvider).languageCode;
    final canLeave = ref.watch(leaveTenantProvider) != null;
    if (t == null) return Scaffold(appBar: AppBar(title: Text(l10n.aboutOrganisation)), body: spinner);
    final about = t.about?.pick(lang) ?? '';
    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutOrganisation)),
      body: RefreshIndicator(
        onRefresh: () => ref.read(tenantConfigProvider.notifier).refresh(),
        child: ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: [
          ContentWidth(
            child: Column(crossAxisAlignment: .stretch, children: [
              TenantHeader(tenant: t),
              const SizedBox(height: 8),
              Text('${l10n.organisationCode}: ${t.code}', style: Theme.of(context).textTheme.bodySmall),
              if (about.isNotEmpty) ...[const SizedBox(height: 16), Text(about)],
              if (!t.contact.isEmpty) ...[
                const SizedBox(height: 16),
                Text(l10n.contactUs, style: Theme.of(context).textTheme.titleMedium),
                ContactList(contact: t.contact),
              ],
              if (canLeave) ...[
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  icon: const Icon(Icons.swap_horiz),
                  label: Text(l10n.switchOrganisation),
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (c) => AlertDialog(
                        title: Text(l10n.switchOrganisation),
                        content: Text(l10n.switchOrganisationText),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l10n.cancel)),
                          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l10n.switchOrganisation)),
                        ],
                      ),
                    );
                    if (ok == true) await leaveOrganisation(ref);
                  },
                ),
              ],
            ]),
          ),
        ]),
      ),
    );
  }
}

/// An organisation listed for people to find.
class OrgListing {
  const OrgListing({required this.code, required this.name, required this.appName, this.tagline});
  final String code;
  final String name;
  final String appName;
  final String? tagline;
}

final orgSearchProvider = FutureProvider.autoDispose.family<List<OrgListing>, String>((ref, q) async {
  final j = await ref.read(apiClientProvider).get<List<dynamic>>('/tenants/discover', query: {'q': q.trim()});
  final lang = ref.read(settingsProvider).languageCode;
  return [
    for (final e in j.cast<Map<String, dynamic>>())
      OrgListing(
        code: e['code'] as String,
        name: e['name'] as String? ?? '',
        appName: e['appName'] as String? ?? '',
        tagline: e['tagline'] == null ? null : TenantConfig.fromJson({'branding': {'appName': '', 'tagline': e['tagline']}}).tagline?.pick(lang),
      ),
  ];
});

/// First screen of the shared tenant app: enter the organisation's code, or find it by name.
class JoinOrganisationScreen extends ConsumerStatefulWidget {
  const JoinOrganisationScreen({super.key, required this.onJoined});
  final Future<void> Function(String code) onJoined;

  @override
  ConsumerState<JoinOrganisationScreen> createState() => _JoinOrganisationScreenState();
}

class _JoinOrganisationScreenState extends ConsumerState<JoinOrganisationScreen> {
  final _code = TextEditingController();
  String _q = '';
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _join(String raw) async {
    final l10n = context.l10n;
    final code = normalizeTenantCode(raw);
    if (code == null) return setState(() => _error = l10n.orgCodeInvalid);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(apiClientProvider).get<Map<String, dynamic>>('/tenants/$code');
      await widget.onJoined(code);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.isNotFound ? l10n.orgNotFoundTitle : errorMessage(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = Theme.of(context).textTheme;
    final found = ref.watch(orgSearchProvider(_q));
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.symmetric(vertical: 32), children: [
          ContentWidth(
            maxWidth: 520,
            child: Column(crossAxisAlignment: .stretch, children: [
              Icon(Icons.groups_2_outlined, size: 56, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 16),
              Text(l10n.joinOrganisationTitle, style: t.headlineSmall, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(l10n.joinOrganisationText, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              TextField(
                key: const Key('org-code'),
                controller: _code,
                autocorrect: false,
                textInputAction: TextInputAction.go,
                decoration: InputDecoration(labelText: l10n.organisationCode, hintText: 'e.g. iskcon-dhaka', errorText: _error),
                onSubmitted: _busy ? null : _join,
              ),
              const SizedBox(height: 12),
              FilledButton(onPressed: _busy ? null : () => _join(_code.text), child: Text(l10n.continueLabel)),
              const SizedBox(height: 32),
              Text(l10n.findOrganisation, style: t.titleMedium),
              const SizedBox(height: 8),
              TextField(
                decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l10n.searchByName),
                textInputAction: TextInputAction.search,
                onSubmitted: (v) => setState(() => _q = v),
              ),
              ...switch (found) {
                AsyncData(:final value) when value.isEmpty => [Padding(padding: const EdgeInsets.all(16), child: Text(l10n.noOrganisationsFound, textAlign: TextAlign.center))],
                AsyncData(:final value) => [
                    for (final o in value)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(child: Text(o.appName.characters.firstOrNull ?? o.name.characters.firstOrNull ?? '?')),
                        title: Text(o.appName.isNotEmpty ? o.appName : o.name),
                        subtitle: Text([o.name, if (o.tagline != null && o.tagline!.isNotEmpty) o.tagline!].join(' · ')),
                        onTap: _busy ? null : () => _join(o.code),
                      ),
                  ],
                AsyncError() => [Padding(padding: const EdgeInsets.all(16), child: Text(l10n.errorOffline, textAlign: TextAlign.center))],
                _ => [const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()))],
              },
            ]),
          ),
        ]),
      ),
    );
  }
}
