import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderBase;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/settings/settings.dart';
import '../data/api_exception.dart';
import '../data/cache/connection.dart';
import '../data/cache/media_cache.dart';
import '../data/cache/open_cache.dart';
import '../data/cache/response_cache.dart';
import '../data/providers.dart';
import '../data/sync/sync_providers.dart';
import '../features/auth/auth_controller.dart';
import 'app.dart';
import 'offline_warmup.dart';

/// What the app needs to work without internet, opened once at start-up.
class OfflineKit {
  OfflineKit({required this.responses, required this.media, Connection? connection}) : connection = connection ?? Connection();
  final ResponseCache responses;
  final MediaCache media;
  final Connection connection;
  final loads = LoadLog();

  static Future<OfflineKit> open() async => OfflineKit(responses: await openResponseCache(), media: await openMediaCache());

  List get overrides => [
        responseCacheProvider.overrideWithValue(responses),
        mediaCacheProvider.overrideWithValue(media),
        connectionProvider.overrideWithValue(connection),
        loadLogProvider.overrideWithValue(loads),
      ];

  /// Riverpod's retries, except for what asking again won't fix: refused or missing things, and
  /// anything while offline (the page says so at once instead of spinning, and is loaded again
  /// when the internet is back).
  Duration? retry(int count, Object error) {
    if (error is ApiException) {
      if (error.isNetwork && connection.offline) return null;
      if (error.statusCode >= 400 && error.statusCode < 500 && !error.isRateLimited) return null;
    }
    return ProviderContainer.defaultRetry(count, error);
  }
}

/// Remembers when each provider last got its data, so the ones that got a saved copy (or an
/// error) while offline can be loaded again once the internet is back.
final class LoadLog extends ProviderObserver {
  final _at = <ProviderBase<Object?>, DateTime>{};

  @override
  void didUpdateProvider(ProviderObserverContext context, Object? previousValue, Object? newValue) {
    if (context.provider is! StreamProvider && newValue is AsyncValue && !newValue.isLoading) _at[context.provider] = DateTime.now();
  }

  @override
  void didUnmountProvider(ProviderObserverContext context) => _at.remove(context.provider);

  List<ProviderBase<Object?>> since(DateTime t) => [for (final e in _at.entries) if (!e.value.isBefore(t)) e.key];
}

final loadLogProvider = Provider<LoadLog>((ref) => LoadLog());

const _lastOnlineKey = 'offline.lastOnline';

/// Watches the connection for the whole app: a strip at the bottom while offline, a check every
/// few seconds, and fresh data for the open pages when the server answers again.
class OfflineShell extends ConsumerStatefulWidget {
  const OfflineShell({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<OfflineShell> createState() => _OfflineShellState();
}

class _OfflineShellState extends ConsumerState<OfflineShell> {
  // Kept here because `ref` may not be used while the widget is being removed.
  late final Connection _connection = ref.read(connectionProvider);
  late final _prefs = ref.read(prefsProvider);
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  bool _checking = false;
  late bool _wasOffline;
  DateTime? _since, _lastCheck, _remembered;

  @override
  void initState() {
    super.initState();
    _wasOffline = _connection.offline;
    _since = _connection.since;
    _connection
      ..restoreLastOnline(DateTime.tryParse(_prefs?.getString(_lastOnlineKey) ?? ''))
      ..onCheck = _check
      ..onReached = _remember
      ..addListener(_changed);
    _lifecycle = AppLifecycleListener(onResume: _resume, onHide: _pause);
    if (_wasOffline) _resume();
  }

  @override
  void dispose() {
    _pause();
    _lifecycle.dispose();
    _connection
      ..onCheck = null
      ..onReached = null
      ..removeListener(_changed);
    super.dispose();
  }

  void _pause() {
    _timer?.cancel();
    _timer = null;
  }

  /// Once a minute is enough: the strip shows hours and minutes.
  void _remember(DateTime at) {
    final last = _remembered;
    if (last != null && at.difference(last) < const Duration(minutes: 1)) return;
    _remembered = at;
    unawaited(_prefs?.setString(_lastOnlineKey, at.toIso8601String()));
  }

  void _resume() {
    if (!_connection.offline) return;
    _check();
    _timer ??= Timer.periodic(const Duration(seconds: 10), (_) => _check());
  }

  void _check() {
    final last = _lastCheck;
    if (_checking || (last != null && DateTime.now().difference(last) < const Duration(seconds: 3))) return;
    _checking = true;
    _lastCheck = DateTime.now();
    unawaited(ref.read(apiClientProvider).ping().then((ok) {
      if (ok) _connection.cleared();
    }).whenComplete(() => _checking = false));
  }

  void _changed() {
    if (!mounted) return;
    final offline = _connection.offline;
    if (offline) {
      _since = _connection.since;
      _pause();
      _timer = Timer.periodic(const Duration(seconds: 10), (_) => _check());
    } else {
      _pause();
      if (_wasOffline) unawaited(_refresh(_since));
    }
    _wasOffline = offline;
    // A call can fail while a page is being built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  /// Send what was done offline first, so the fresh data already has it.
  Future<void> _refresh(DateTime? since) async {
    final container = ProviderScope.containerOf(context, listen: false);
    if (container.read(authProvider) is SignedIn) {
      try {
        await container.read(syncEngineProvider).sync();
      } catch (_) {
        // Tried again by the sync schedule.
      }
      if (!mounted) return;
      unawaited(container.read(authProvider.notifier).reloadProfile());
    }
    if (since == null || !mounted || _connection.offline) return;
    for (final p in container.read(loadLogProvider).since(since)) {
      container.invalidate(p);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    // Not while typing: the strip would sit between the keyboard and the page.
    final show = _connection.offline && mq.viewInsets.bottom == 0;
    return OfflineWarmup(
      child: Column(children: [
        Expanded(child: MediaQuery.removePadding(context: context, removeBottom: show, child: widget.child)),
        if (show) _OfflineStrip(lastOnline: _connection.lastOnline, onTap: _check),
      ]),
    );
  }
}

class _OfflineStrip extends ConsumerWidget {
  const _OfflineStrip({required this.lastOnline, required this.onTap});
  final DateTime? lastOnline;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final lang = ref.watch(settingsProvider).languageCode;
    final at = lastOnline?.toLocal();
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.onInverseSurface);
    return Material(
      key: const Key('offline-strip'),
      color: cs.inverseSurface,
      child: InkWell(
        onTap: onTap,
        child: SafeArea(
          top: false,
          child: Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(mainAxisAlignment: .center, children: [
                Icon(Icons.cloud_off, size: 16, color: cs.onInverseSurface),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    [l.offlineSaved, if (at != null) l.offlineLastOnline(DateFormat.MMMd(lang).add_jm().format(at))].join(' · '),
                    style: style,
                    textAlign: TextAlign.center,
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
