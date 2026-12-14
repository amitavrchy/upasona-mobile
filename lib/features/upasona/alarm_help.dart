import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../app/app.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/permissions/notification_permission.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';

String alarmSoundName(AppLocalizations l, String sound) => switch (sound) {
      'conch' => l.soundConch,
      'bell' => l.soundBell,
      'temple_bell' => l.soundTempleBell,
      'flute' => l.soundFlute,
      'om' => l.soundOm,
      _ => l.soundDefault,
    };

/// Whether Android exempts the app from battery optimization (null: unknown or not Android).
abstract class BatteryOptimization {
  Future<bool?> exempt();
}

class PlatformBatteryOptimization implements BatteryOptimization {
  @override
  Future<bool?> exempt() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      return await Permission.ignoreBatteryOptimizations.isGranted;
    } catch (_) {
      return null;
    }
  }
}

final batteryOptimizationProvider = Provider<BatteryOptimization>((ref) => PlatformBatteryOptimization());

final _exactProvider = FutureProvider.autoDispose<bool>((ref) => ref.watch(localNotificationsProvider).canScheduleExact());
final _batteryProvider = FutureProvider.autoDispose<bool?>((ref) => ref.watch(batteryOptimizationProvider).exempt());
final _notifProvider = FutureProvider.autoDispose<NotifPermission>((ref) => ref.watch(notificationPermissionsProvider).status());

/// /upasona/alarm-help — what keeps alarms on time on this phone, and what the platform can't do.
class AlarmHelpScreen extends ConsumerWidget {
  const AlarmHelpScreen({super.key, this.platform});

  /// Overrides the detected platform (tests).
  final TargetPlatform? platform;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final os = platform ?? defaultTargetPlatform;
    final android = os == TargetPlatform.android;
    final notif = ref.watch(_notifProvider).value;
    final perms = ref.read(notificationPermissionsProvider);
    final local = ref.read(localNotificationsProvider);

    Widget status(bool? ok) => Icon(
          ok == null ? Icons.help_outline : (ok ? Icons.check_circle : Icons.error_outline),
          color: ok == null ? null : (ok ? Colors.green.shade700 : Theme.of(context).colorScheme.error),
        );
    Widget section(String title) => Padding(padding: const EdgeInsets.fromLTRB(0, 24, 0, 8), child: Semantics(header: true, child: Text(title, style: t.titleSmall)));
    Widget bullet(String text) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(crossAxisAlignment: .start, children: [const Text('•  '), Expanded(child: Text(text))]),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l.alarmHelpTitle)),
      body: ListView(padding: const EdgeInsets.only(bottom: 32), children: [
        ContentWidth(
          maxWidth: 640,
          child: Column(crossAxisAlignment: .stretch, children: [
            const SizedBox(height: 8),
            Text(l.alarmHelpIntro),
            section(l.alarmHelpChecks),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: status(notif == null || notif == NotifPermission.unsupported ? null : notif == NotifPermission.granted),
              title: Text(l.notifications),
              subtitle: Text(notif == NotifPermission.granted ? l.notificationsAllowed : l.notificationsDenied),
              trailing: notif == NotifPermission.granted
                  ? null
                  : TextButton(
                      onPressed: () async {
                        notif == NotifPermission.permanentlyDenied ? await perms.openSettings() : await perms.request();
                        ref.invalidate(_notifProvider);
                      },
                      child: Text(l.allowNotifications),
                    ),
            ),
            if (android) ...[
              ListTile(
                key: const Key('alarm-exact'),
                contentPadding: EdgeInsets.zero,
                leading: status(ref.watch(_exactProvider).value),
                title: Text(l.exactReminders),
                subtitle: Text(ref.watch(_exactProvider).value == true ? l.exactRemindersOn : l.exactRemindersOff),
                trailing: ref.watch(_exactProvider).value == false
                    ? TextButton(
                        onPressed: () async {
                          await local.requestExact();
                          ref.invalidate(_exactProvider);
                        },
                        child: Text(l.allowNotifications),
                      )
                    : null,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.fullscreen),
                title: Text(l.alarmFullScreen),
                subtitle: Text(l.alarmFullScreenHelp),
                trailing: TextButton(onPressed: local.requestFullScreen, child: Text(l.openSettings)),
              ),
              ListTile(
                key: const Key('alarm-battery'),
                contentPadding: EdgeInsets.zero,
                leading: status(ref.watch(_batteryProvider).value),
                title: Text(l.batteryTitle),
                subtitle: Text(ref.watch(_batteryProvider).value == true ? l.batteryExempt : l.batteryRestricted),
                trailing: TextButton(
                  onPressed: () async {
                    await perms.openSettings();
                    ref.invalidate(_batteryProvider);
                  },
                  child: Text(l.openSettings),
                ),
              ),
              section(l.batteryStepsTitle),
              bullet(l.batteryStepGeneric),
              bullet(l.batteryStepSamsung),
              bullet(l.batteryStepXiaomi),
              bullet(l.batteryStepOppo),
              bullet(l.batteryStepHuawei),
              section(l.alarmLimitsTitle),
              bullet(l.androidLimitExact),
              bullet(l.androidLimitForceStop),
              bullet(l.androidLimitReboot),
            ] else ...[
              section(l.alarmLimitsTitle),
              bullet(l.iosLimitSound),
              bullet(l.iosLimitSilent),
              bullet(l.iosLimitFocus),
              bullet(l.iosLimitPending),
              bullet(l.iosLimitBackup),
            ],
          ]),
        ),
      ]),
    );
  }
}
