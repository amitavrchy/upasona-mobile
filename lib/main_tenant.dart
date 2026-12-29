import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/offline.dart';
import 'app/offline_warmup.dart';
import 'core/audio/audio_handler.dart';
import 'core/audio/audio_providers.dart';
import 'core/audio/saved_audio.dart';
import 'core/settings/settings.dart';
import 'core/tenant/tenant.dart';
import 'core/tenant/tenant_screens.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/vedic.dart';
import 'data/cache/media_cache.dart';
import 'data/cache/response_cache.dart';
import 'data/local/local_store.dart';
import 'data/local/open_store.dart';
import 'data/providers.dart';
import 'data/secure_token_store.dart';
import 'data/token_store.dart';
import 'data/sync/sync_providers.dart';
import 'l10n/app_localizations.dart';

/// The organisation app: the second app, next to the main Daily Vedic Life app (`lib/main.dart`).
///
/// * Built for one organisation: `--dart-define=TENANT_CODE=<code>` (see tool/tenant_build.sh);
///   it opens straight into that organisation.
/// * Built without a code, it is the shared organisation app: people enter their
///   organisation's code (or find it by name) once, and can switch later.
///
/// Name, colours, logo and features come from the admin panel at run time.
const bakedTenantCode = String.fromEnvironment('TENANT_CODE');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final (store, prefs, audio) = (await openLocalStore(), await SharedPreferences.getInstance(), await initAudio());
  runApp(TenantBootstrap(
    store: store,
    prefs: prefs,
    audio: audio,
    bakedCode: normalizeTenantCode(bakedTenantCode),
    offline: await OfflineKit.open(),
    overrides: [openingEnabledProvider.overrideWithValue(true), offlineWarmupEnabledProvider.overrideWithValue(true)],
  ));
}

/// Holds the organisation chosen on this device and starts the app for it; choosing another
/// starts a fresh app (new providers, nothing carried over from the last organisation).
class TenantBootstrap extends StatefulWidget {
  const TenantBootstrap({super.key, required this.store, required this.prefs, required this.audio, this.bakedCode, this.tokens, this.offline, this.overrides = const []});
  final LocalStore store;
  final SharedPreferences prefs;
  final UpasonaAudioHandler audio;
  final String? bakedCode;

  /// Defaults to the platform keystore.
  final TokenStore? tokens;

  /// Saved data for use without internet; kept in memory when not given (tests).
  final OfflineKit? offline;

  /// Extra overrides.
  final List overrides;

  @override
  State<TenantBootstrap> createState() => _TenantBootstrapState();
}

class _TenantBootstrapState extends State<TenantBootstrap> {
  late final TokenStore _tokens = widget.tokens ?? SecureTokenStore();
  late final OfflineKit _offline = widget.offline ?? OfflineKit(responses: MemoryResponseCache(), media: MemoryMediaCache());
  late String? _code = widget.bakedCode ?? normalizeTenantCode(widget.prefs.getString(SavedTenant.key) ?? '');

  Future<void> _join(String code) async {
    await widget.prefs.setString(SavedTenant.key, code);
    setState(() => _code = code);
  }

  Future<void> _leave() async {
    await widget.prefs.remove(SavedTenant.key);
    setState(() => _code = null);
  }

  @override
  Widget build(BuildContext context) {
    final code = _code;
    return ProviderScope(
      key: ValueKey(code),
      observers: [_offline.loads],
      retry: _offline.retry,
      overrides: [
        prefsProvider.overrideWithValue(widget.prefs),
        localStoreProvider.overrideWithValue(widget.store),
        tokenStoreProvider.overrideWithValue(_tokens),
        audioHandlerProvider.overrideWith((ref) => widget.audio..saved = SavedAudio(ref.read)),
        ..._offline.overrides,
        appKindProvider.overrideWithValue(AppKind.tenant),
        tenantCodeProvider.overrideWithValue(code),
        leaveTenantProvider.overrideWithValue(widget.bakedCode == null ? _leave : null),
        ...widget.overrides,
      ],
      child: code == null ? JoinApp(onJoined: _join) : const UpasonaApp(),
    );
  }
}

/// The join screen on its own (no organisation yet, so no router, sync or notifications).
class JoinApp extends ConsumerWidget {
  const JoinApp({super.key, required this.onJoined});
  final Future<void> Function(String code) onJoined;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: settings.themeMode,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: JoinOrganisationScreen(onJoined: onJoined),
    );
  }
}
