import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/notifications/notification_binder.dart';
import '../core/settings/settings.dart';
import '../core/theme/app_theme.dart';
import '../data/sync/sync_providers.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';

export '../core/theme/app_theme.dart' show seedColor;

class UpasonaApp extends ConsumerWidget {
  const UpasonaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return MaterialApp.router(
      onGenerateTitle: (c) => AppLocalizations.of(c).appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: settings.themeMode,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => NotificationBinder(child: SyncScheduler(child: child ?? const SizedBox.shrink())),
    );
  }
}

/// Short access to the generated strings: `context.l10n.navToday`.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
