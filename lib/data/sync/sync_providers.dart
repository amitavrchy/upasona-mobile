import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../local/local_store.dart';
import '../providers.dart';
import 'sync_engine.dart';

/// Device store; main() overrides this with the opened SQLite store.
final localStoreProvider = Provider<LocalStore>((ref) => MemoryLocalStore());

final syncEngineProvider = Provider<SyncEngine>((ref) {
  final engine = SyncEngine(store: ref.watch(localStoreProvider), api: ref.watch(apiClientProvider));
  unawaited(engine.init());
  ref.onDispose(engine.dispose);
  return engine;
});

final syncStatusProvider = StreamProvider<SyncStatus>((ref) async* {
  final engine = ref.watch(syncEngineProvider);
  yield engine.status;
  yield* engine.statusStream;
});

/// Local records of one domain (mirror + unsent edits), refreshed whenever the domain changes.
final syncRecordsProvider = StreamProvider.family<List<Map<String, dynamic>>, String>((ref, domain) {
  final engine = ref.watch(syncEngineProvider);
  final out = StreamController<List<Map<String, dynamic>>>();
  // Listen before the first load so an edit made meanwhile is not missed; loads run in order.
  var chain = Future<void>.value();
  void load() => chain = chain.then((_) async {
        final rows = await engine.records(domain);
        if (!out.isClosed) out.add(rows);
      });
  final sub = engine.changes.where((c) => c.domains.contains(domain)).listen((_) => load());
  load();
  ref.onDispose(() {
    unawaited(sub.cancel());
    unawaited(out.close());
  });
  return out.stream;
});

/// Runs sync when signed in: at start, on app resume, after local edits (debounced) and every 5 minutes.
class SyncScheduler extends ConsumerStatefulWidget {
  const SyncScheduler({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<SyncScheduler> createState() => _SyncSchedulerState();
}

class _SyncSchedulerState extends ConsumerState<SyncScheduler> {
  AppLifecycleListener? _lifecycle;
  Timer? _periodic, _debounce;
  StreamSubscription<SyncChange>? _sub;

  @override
  void initState() {
    super.initState();
    final engine = ref.read(syncEngineProvider);
    _lifecycle = AppLifecycleListener(onResume: _trigger);
    _periodic = Timer.periodic(const Duration(minutes: 5), (_) => _trigger());
    _sub = engine.changes.where((c) => !c.remote).listen((_) {
      _debounce?.cancel();
      _debounce = Timer(const Duration(seconds: 2), _trigger);
    });
    _trigger();
  }

  Future<void> _trigger() async {
    final engine = ref.read(syncEngineProvider);
    if (await engine.api.tokens.read() == null) return;
    try {
      await engine.sync();
    } catch (_) {
      // Surfaced via SyncStatus.error.
    }
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    _periodic?.cancel();
    _debounce?.cancel();
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
