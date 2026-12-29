import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../core/permissions/notification_permission.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/error_text.dart';
import '../../data/api_exception.dart';
import '../../data/models/region.dart';
import '../auth/auth_controller.dart';

const languageNames = {'bn': 'বাংলা', 'en': 'English', 'hi': 'हिन्दी'};

/// After the first sign-in: region → notification permission (language is picked on the sign-in screen).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.redirect});

  /// Where to go once set up.
  final String? redirect;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  var _step = 0;
  NotifPermission? _perm;

  Future<void> _finish() async {
    // Region is picked after signing in now, so carry it into the profile too.
    final s = ref.read(settingsProvider);
    final auth = ref.read(authProvider);
    if (auth is SignedIn && s.regionId != null && auth.me.regionId != s.regionId) {
      try {
        await ref.read(authProvider.notifier).updateProfile({'regionId': s.regionId, if (s.timezone != null) 'timezone': s.timezone});
      } on ApiException {
        // Non-fatal: the profile can be edited later.
      }
    }
    await ref.read(settingsProvider.notifier).completeOnboarding();
    if (mounted) context.go(widget.redirect ?? '/');
  }

  Future<void> _requestPermission() async {
    final p = await ref.read(notificationPermissionsProvider).request();
    setState(() => _perm = p);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);
    final steps = [_region(settings), _notifications()];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 32),
                children: [
                  ContentWidth(
                    maxWidth: 520,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: KeyedSubtree(key: ValueKey(_step), child: steps[_step]),
                    ),
                  ),
                ],
              ),
            ),
            ContentWidth(
              maxWidth: 520,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    if (_step > 0) TextButton(onPressed: () => setState(() => _step--), child: Text(l10n.back)),
                    const Spacer(),
                    Semantics(
                      label: '${_step + 1} / ${steps.length}',
                      child: Row(
                        children: [
                          for (var i = 0; i < steps.length; i++)
                            Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: i == _step ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    FilledButton(
                      onPressed: _step < steps.length - 1 ? () => setState(() => _step++) : _finish,
                      child: Text(_step < steps.length - 1 ? l10n.next : l10n.getStarted),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _region(AppSettings settings) {
    final l10n = context.l10n;
    final t = Theme.of(context).textTheme;
    final regions = ref.watch(regionsProvider);
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Icon(Icons.local_florist_outlined, size: 56, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 16),
        Text(l10n.welcomeTitle, style: t.headlineMedium, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(l10n.welcomeBody, style: t.bodyLarge, textAlign: TextAlign.center),
        const SizedBox(height: 32),
        Text(l10n.chooseRegion, style: t.headlineSmall),
        const SizedBox(height: 8),
        Text(l10n.regionHelp, style: t.bodyMedium),
        const SizedBox(height: 16),
        regions.when(
          loading: () => Padding(
            padding: const EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator(semanticsLabel: l10n.loading)),
          ),
          error: (e, _) => Column(
            children: [
              Text(errorMessage(context, e)),
              TextButton(onPressed: () => ref.invalidate(regionsProvider), child: Text(l10n.retry)),
            ],
          ),
          data: (list) {
            if (list.isEmpty) return Text(l10n.emptyList);
            final auth = ref.read(authProvider);
            final mine = auth is SignedIn && list.any((r) => r.id == auth.me.regionId) ? auth.me.regionId : null;
            final selected = settings.regionId ?? mine ?? list.where((r) => r.isDefault).firstOrNull?.id;
            if (settings.regionId == null && selected != null) {
              final r = list.firstWhere((r) => r.id == selected);
              Future.microtask(() => ref.read(settingsProvider.notifier).setRegion(r.id, r.timezone));
            }
            return RadioGroup<String>(
              groupValue: selected,
              onChanged: (id) {
                final r = list.where((r) => r.id == id).firstOrNull;
                if (r != null) ref.read(settingsProvider.notifier).setRegion(r.id, r.timezone);
              },
              child: Column(
                children: [
                  for (final r in list)
                    RadioListTile<String>(value: r.id, title: Text(r.name.pick(settings.languageCode)), subtitle: Text('${r.country} · ${r.timezone}')),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _notifications() {
    final l10n = context.l10n;
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Icon(Icons.notifications_active_outlined, size: 56, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 16),
        Text(l10n.notificationsTitle, style: t.headlineSmall, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(l10n.notificationsBody, style: t.bodyLarge, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        if (_perm == null)
          Row(
            mainAxisAlignment: .center,
            children: [
              TextButton(onPressed: _finish, child: Text(l10n.notNow)),
              const SizedBox(width: 12),
              FilledButton.tonal(onPressed: _requestPermission, child: Text(l10n.allowNotifications)),
            ],
          )
        else
          Semantics(
            liveRegion: true,
            child: Text(
              _perm == NotifPermission.granted ? l10n.notificationsAllowed : l10n.notificationsDenied,
              textAlign: TextAlign.center,
              style: t.titleSmall,
            ),
          ),
      ],
    );
  }
}
