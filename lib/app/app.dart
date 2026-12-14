import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/notifications/notification_binder.dart';
import '../core/settings/settings.dart';
import '../core/theme/app_theme.dart';
import '../data/sync/sync_providers.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';

export '../core/theme/app_theme.dart' show seedColor;

/// Localization delegates for the app. Kept here rather than using the generated
/// `AppLocalizations.localizationsDelegates`: `flutter gen-l10n` (Flutter 3.50) writes that
/// list with the deprecated `flutter_localizations` delegates, which do not supply the
/// `material_ui` MaterialLocalizations, so bn and hi screens fail to build. `generate: true`
/// rewrites the generated file on every `pub get`, so a hand edit there does not last.
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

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
      localizationsDelegates: appLocalizationsDelegates,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) {
        // The user's text size multiplies the system's (accessibility settings still apply).
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(textScaler: _ScaledTextScaler(mq.textScaler, settings.textScale)),
          child: NotificationBinder(child: SyncScheduler(child: child ?? const SizedBox.shrink())),
        );
      },
    );
  }
}

class _ScaledTextScaler extends TextScaler {
  const _ScaledTextScaler(this.base, this.factor);
  final TextScaler base;
  final double factor;

  @override
  double scale(double fontSize) => base.scale(fontSize) * factor;

  @override
  // ignore: deprecated_member_use
  double get textScaleFactor => base.scale(14) / 14 * factor;

  @override
  bool operator ==(Object other) => other is _ScaledTextScaler && other.base == base && other.factor == factor;

  @override
  int get hashCode => Object.hash(base, factor);
}

/// Short access to the generated strings: `context.l10n.navToday`.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
