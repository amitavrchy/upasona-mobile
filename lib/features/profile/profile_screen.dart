import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/error_text.dart';
import '../../data/models/region.dart';
import '../auth/auth_controller.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _name = TextEditingController();
  String? _regionId;
  bool _busy = false;
  String? _loadedFor;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _toast(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  Future<void> _guard(Future<void> Function() fn) async {
    setState(() => _busy = true);
    try {
      await fn();
    } catch (e) {
      if (mounted) _toast(errorMessage(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save(List<Region> regions) => _guard(() async {
        final region = regions.where((r) => r.id == _regionId).firstOrNull;
        await ref.read(authProvider.notifier).updateProfile({
          'name': _name.text.trim(),
          if (region != null) 'regionId': region.id,
          if (region != null) 'timezone': region.timezone,
        });
        if (region != null) await ref.read(settingsProvider.notifier).setRegion(region.id, region.timezone);
        if (mounted) _toast(context.l10n.saved);
      });

  Future<void> _delete() async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.deleteAccount),
        content: Text(l10n.deleteAccountConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l10n.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(c).colorScheme.error, foregroundColor: Theme.of(c).colorScheme.onError),
            onPressed: () => Navigator.pop(c, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _guard(() async {
      await ref.read(authProvider.notifier).deleteAccount();
      if (mounted) context.go('/');
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final auth = ref.watch(authProvider);
    final lang = ref.watch(settingsProvider).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profile), actions: [IconButton(tooltip: l10n.settings, icon: const Icon(Icons.settings_outlined), onPressed: () => context.push('/settings'))]),
      body: switch (auth) {
        SignedIn(:final me) => () {
            if (_loadedFor != me.id) {
              _loadedFor = me.id;
              _name.text = me.name ?? '';
              _regionId = me.regionId ?? ref.read(settingsProvider).regionId;
            }
            final regions = ref.watch(regionsProvider).value ?? const <Region>[];
            return ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: [
              ContentWidth(
                maxWidth: 560,
                child: Column(crossAxisAlignment: .stretch, children: [
                  CircleAvatar(radius: 36, child: Text(me.displayName.isEmpty ? '?' : me.displayName.characters.first.toUpperCase(), style: Theme.of(context).textTheme.headlineSmall)),
                  const SizedBox(height: 8),
                  if (me.email != null || me.phone != null) Text(me.email ?? me.phone!, textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  TextField(controller: _name, enabled: !_busy, maxLength: 100, textCapitalization: TextCapitalization.words, decoration: InputDecoration(labelText: l10n.name)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: regions.any((r) => r.id == _regionId) ? _regionId : null,
                    decoration: InputDecoration(labelText: l10n.region),
                    items: [for (final r in regions) DropdownMenuItem(value: r.id, child: Text(r.name.pick(lang)))],
                    onChanged: _busy ? null : (v) => setState(() => _regionId = v),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(onPressed: _busy ? null : () => _save(regions), child: Text(l10n.save)),
                  if (_busy) const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator()),
                  const SizedBox(height: 32),
                  OutlinedButton.icon(
                    onPressed: _busy
                        ? null
                        : () async {
                            await ref.read(authProvider.notifier).signOut();
                            if (context.mounted) context.go('/');
                          },
                    icon: const Icon(Icons.logout),
                    label: Text(l10n.signOut),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _busy ? null : _delete,
                    style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
                    child: Text(l10n.deleteAccount),
                  ),
                ]),
              ),
            ]);
          }(),
        AuthUnknown() => Center(child: CircularProgressIndicator(semanticsLabel: l10n.loading)),
        SignedOut() => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: .min, children: [
                const Icon(Icons.account_circle_outlined, size: 64),
                const SizedBox(height: 12),
                Text(l10n.signInSubtitle, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(onPressed: () => context.push('/sign-in?next=/profile'), child: Text(l10n.signInTitle)),
              ]),
            ),
          ),
      },
    );
  }
}
