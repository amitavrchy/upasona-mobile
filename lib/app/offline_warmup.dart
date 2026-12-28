import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/audio/saved_audio.dart';
import '../core/settings/settings.dart';
import '../core/tenant/tenant.dart';
import '../data/providers.dart';
import '../features/ashtanga/ashtanga_data.dart';
import '../features/auth/auth_controller.dart';
import '../features/bhajan/bhajan_data.dart';
import '../features/community/events.dart';
import '../features/community/pandits_data.dart';
import '../features/daily/daily.dart';
import '../features/library/library_data.dart';
import '../features/panjika/panjika_data.dart';
import '../features/pranayam/pranayam_data.dart' show pranayamTypesProvider;
import '../features/sanskrit/sanskrit_data.dart';
import '../features/scripture/scripture_data.dart';
import '../features/upasona/upasona_data.dart';
import '../features/upasona/upasona_models.dart';
import '../features/videos/videos.dart';

/// Whether to save the main pages ahead of time; main() turns it on.
final offlineWarmupEnabledProvider = Provider<bool>((ref) => false);

/// Saves the main pages in the background twice a day, so they open without internet even if
/// they were never opened on this phone.
class OfflineWarmup extends ConsumerStatefulWidget {
  const OfflineWarmup({super.key, required this.child, this.delay = const Duration(seconds: 15)});
  final Widget child;
  final Duration delay;

  @override
  ConsumerState<OfflineWarmup> createState() => _OfflineWarmupState();
}

class _OfflineWarmupState extends ConsumerState<OfflineWarmup> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (ref.read(offlineWarmupEnabledProvider)) {
      _timer = Timer(widget.delay, () => unawaited(warmUpOffline(ProviderScope.containerOf(context, listen: false), alive: () => mounted)));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

const _every = Duration(hours: 12);

/// Scripture chapters saved per run; the rest follow in the next runs.
const _chaptersPerRun = 40;

/// Loads the main pages once, slowly ([gap] between calls: the server allows 120 a minute).
Future<void> warmUpOffline(ProviderContainer ref, {required bool Function() alive, Duration gap = const Duration(milliseconds: 1500)}) async {
  final auth = ref.read(authProvider);
  final connection = ref.read(connectionProvider);
  final cache = ref.read(responseCacheProvider);
  if (auth is AuthUnknown || connection.offline) return;
  final prefs = ref.read(prefsProvider);
  final lang = ref.read(settingsProvider).languageCode;
  final signedIn = auth is SignedIn;
  final done = 'offline.warmed.${ref.read(tenantCodeProvider) ?? ''}.${signedIn ? 'account' : 'guest'}.$lang';
  final last = DateTime.tryParse(prefs?.getString(done) ?? '');
  if (last != null && DateTime.now().difference(last) < _every) return;
  final generation = cache.generation;
  bool go() => alive() && !connection.offline && cache.generation == generation;

  final on = ref.read(featureOnProvider);
  final now = DateTime.now();
  final nextMonth = DateTime(now.year, now.month + 1);

  /// Loads [p] unless a page already has it, and lets go of it so the page itself asks afresh.
  Future<T?> load<T>(String? feature, FutureProvider<T> p) async {
    if (!go() || !on(feature)) return null;
    // ignore: deprecated_member_use (its replacement is not in this Riverpod version)
    final open = ref.exists(p);
    try {
      return await ref.read(p.future);
    } catch (_) {
      return null; // this page only; it is tried again next time
    } finally {
      if (alive() && !open) ref.invalidate(p);
      await Future<void>.delayed(gap);
    }
  }

  Future<void> save(String? feature, String path, [Map<String, dynamic>? query]) async {
    if (!go() || !on(feature)) return;
    try {
      await ref.read(apiClientProvider).get<Object?>(path, query: query);
    } catch (_) {
      // Tried again next time.
    }
    await Future<void>.delayed(gap);
  }

  UpasonaSchedule? schedule;
  if (on('upasona') && go()) {
    try {
      schedule = (await fetchUpasonaSchedule(ref.read)).data;
    } catch (_) {
      // Tried again next time.
    }
  }
  await load('daily', dailyFeedProvider);
  await load('panjika', panjikaMonthProvider((now.year, now.month)));
  await load('panjika', panjikaMonthProvider((nextMonth.year, nextMonth.month)));
  await load('panjika', upcomingProvider);
  await load('panjika', festivalListProvider);
  await load('events', eventsProvider(''));
  await load('bhajan', albumsProvider);
  await load('bhajan', popularProvider);
  await load('library', libCategoriesProvider);
  await save('library', '/library/books', {'limit': 20});
  await load('videos', videosProvider((category: '', q: '')));
  await save('temples', '/temples', {'limit': 20});
  await save('pandits', '/pandits', {'limit': PanditsNotifier.page, 'offset': 0});
  await load('ashtanga', limbsProvider);
  await load('pranayam', pranayamTypesProvider);
  await load('sanskrit', coursesProvider);
  if (signedIn) await save(null, '/notifications/inbox');

  // Today's two recitations are heard every day: save them once, play them from the phone after.
  final today = schedule?.dayOf(localDate());
  final audio = {for (final e in today?.values ?? const <ScheduleEntry?>[]) ?schedule?.sessions[e?.sessionId]?.audioUrl};
  for (final url in audio) {
    if (go()) await saveAudio(ref.read, url);
  }

  final texts = await load('scripture', textsProvider) ?? const [];
  var left = _chaptersPerRun;
  for (final t in texts) {
    if (left <= 0) break;
    final detail = await load('scripture', textDetailProvider(t.slug));
    for (final c in detail?.chapters ?? const []) {
      if (left <= 0 || !go()) break;
      final path = '/scripture/texts/${t.slug}/chapters/${c.number}';
      if (await ref.read(apiClientProvider).isSaved(path)) continue;
      left--;
      await save('scripture', path);
    }
  }
  if (go()) await prefs?.setString(done, DateTime.now().toIso8601String());
}
