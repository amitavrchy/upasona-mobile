import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/notifications/notification_binder.dart';
import '../core/settings/settings.dart';
import '../core/tenant/tenant.dart';
import '../core/tenant/tenant_screens.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/vedic.dart';
import '../data/sync/sync_providers.dart';
import '../features/auth/session_keeper.dart';
import '../l10n/app_localizations.dart';
import 'offline.dart';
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
    final tenant = ref.watch(tenantProvider);
    // The organisation's preferred language, until the person picks one themselves.
    ref.listen(tenantProvider, (_, t) {
      if (t != null) applyTenantLanguage(ref, t);
    });
    final seed = tenant?.primaryColor ?? seedColor;
    return MaterialApp.router(
      onGenerateTitle: (c) => tenant?.appName ?? AppLocalizations.of(c).appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light, seed: seed),
      darkTheme: buildTheme(Brightness.dark, seed: seed),
      themeMode: settings.themeMode,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) {
        // The user's text size multiplies the system's (accessibility settings still apply).
        final mq = MediaQuery.of(context);
        final app = TenantGate(child: NotificationBinder(child: SessionKeeper(child: SyncScheduler(child: OfflineShell(child: child ?? const SizedBox.shrink())))));
        return MediaQuery(
          data: mq.copyWith(textScaler: _ScaledTextScaler(mq.textScaler, settings.textScale)),
          child: ref.watch(openingEnabledProvider)
              ? OmOpening(title: tenant?.appName ?? AppLocalizations.of(context).appName, blessing: AppLocalizations.of(context).openingBlessing, org: tenant == null, child: app)
              : app,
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

/// The app's name as shown in app bars: the organisation's in the tenant app, else Daily Vedic Life.
String appTitle(BuildContext context, WidgetRef ref) => ref.watch(appTitleProvider) ?? context.l10n.appName;
