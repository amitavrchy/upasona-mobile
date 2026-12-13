import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/permissions/notification_permission.dart';
import 'package:flutter/foundation.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../data/sync/sync_providers.dart';
import '../auth/auth_controller.dart';
import '../onboarding/onboarding_screen.dart' show languageNames;

final exactAlarmProvider = FutureProvider.autoDispose<bool>((ref) => ref.watch(localNotificationsProvider).canScheduleExact());
final notifStatusProvider = FutureProvider.autoDispose<NotifPermission>((ref) => ref.watch(notificationPermissionsProvider).status());

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final s = ref.watch(settingsProvider);
    final t = Theme.of(context).textTheme;
    final signedIn = ref.watch(authProvider) is SignedIn;
    final perm = ref.watch(notifStatusProvider).value;
    final sync = ref.watch(syncStatusProvider).value;
    Widget header(String text) => Padding(padding: const EdgeInsets.fromLTRB(0, 24, 0, 8), child: Semantics(header: true, child: Text(text, style: t.titleSmall)));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        ContentWidth(
          maxWidth: 560,
          child: Column(crossAxisAlignment: .stretch, children: [
            header(l10n.language),
            RadioGroup<String>(
              groupValue: s.languageCode,
              onChanged: (v) => v == null ? null : ref.read(settingsProvider.notifier).setLanguage(v),
              child: Column(children: [for (final e in languageNames.entries) RadioListTile<String>(value: e.key, title: Text(e.value), contentPadding: EdgeInsets.zero)]),
            ),
            header(l10n.theme),
            SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(value: ThemeMode.system, label: Text(l10n.themeSystem)),
                ButtonSegment(value: ThemeMode.light, label: Text(l10n.themeLight)),
                ButtonSegment(value: ThemeMode.dark, label: Text(l10n.themeDark)),
              ],
              selected: {s.themeMode},
              onSelectionChanged: (v) => ref.read(settingsProvider.notifier).setThemeMode(v.first),
            ),
            header(l10n.notifications),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(perm == NotifPermission.granted ? Icons.notifications_active : Icons.notifications_off_outlined),
              title: Text(perm == NotifPermission.granted ? l10n.notificationsAllowed : l10n.notificationsDenied),
              trailing: perm == null || perm == NotifPermission.granted || perm == NotifPermission.unsupported
                  ? null
                  : TextButton(
                      onPressed: () async {
                        final p = ref.read(notificationPermissionsProvider);
                        if (perm == NotifPermission.permanentlyDenied) {
                          await p.openSettings();
                        } else {
                          await p.request();
                        }
                        ref.invalidate(notifStatusProvider);
                      },
                      child: Text(perm == NotifPermission.permanentlyDenied ? l10n.openSettings : l10n.allowNotifications),
                    ),
            ),
            if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
              Builder(builder: (context) {
                final exact = ref.watch(exactAlarmProvider).value;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.alarm),
                  title: Text(l10n.exactReminders),
                  subtitle: Text(exact == true ? l10n.exactRemindersOn : l10n.exactRemindersOff),
                  trailing: exact == false
                      ? TextButton(
                          onPressed: () async {
                            await ref.read(localNotificationsProvider).requestExact();
                            ref.invalidate(exactAlarmProvider);
                          },
                          child: Text(l10n.allowNotifications),
                        )
                      : null,
                );
              }),
            if (signedIn && sync != null) ...[
              header(l10n.syncNow),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: sync.syncing ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.sync),
                title: Text(l10n.syncPending(sync.pending)),
                subtitle: Text([
                  sync.lastSyncedAt == null ? l10n.neverSynced : l10n.lastSynced(DateFormat.yMMMd(s.languageCode).add_jm().format(sync.lastSyncedAt!.toLocal())),
                  if (sync.error != null) sync.error!,
                ].join('\n')),
                trailing: TextButton(
                  onPressed: sync.syncing ? null : () => ref.read(syncEngineProvider).sync().catchError((_) {}),
                  child: Text(l10n.syncNow),
                ),
              ),
            ],
            header(l10n.about),
            ListTile(contentPadding: EdgeInsets.zero, title: Text(l10n.appName), subtitle: const Text('1.0.0')),
          ]),
        ),
      ]),
    );
  }
}
