import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

import '../../core/widgets/saved_image.dart';
import '../../app/app.dart';
import '../../core/settings/settings.dart';
import '../../data/models/localized.dart';
import '../../data/providers.dart';
import '../../data/sync/sync_providers.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../community/common.dart';

const videoCategories = ['sadhay_class', 'discourse', 'guided_practice', 'pranayam', 'yoga', 'scripture', 'sanskrit', 'bhajan', 'festival', 'kids', 'other'];

String videoCategoryLabel(AppLocalizations l, String c) => switch (c) {
      'sadhay_class' => l.featSadhayClass,
      'discourse' => l.videosCatDiscourse,
      'guided_practice' => l.videosCatGuidedPractice,
      'pranayam' => l.videosCatPranayam,
      'yoga' => l.videosCatYoga,
      'scripture' => l.videosCatScripture,
      'sanskrit' => l.videosCatSanskrit,
      'bhajan' => l.videosCatBhajan,
      'festival' => l.videosCatFestival,
      'kids' => l.videosCatKids,
      _ => l.videosCatOther,
    };

/// 75 → "1:15", 3725 → "1:02:05".
String videoDuration(int? s) {
  if (s == null || s <= 0) return '';
  final h = s ~/ 3600, m = (s % 3600) ~/ 60, sec = (s % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$sec' : '$m:$sec';
}

class Video {
  const Video({
    required this.id,
    required this.title,
    this.description,
    this.category = 'other',
    this.durationSeconds,
    this.speaker,
    this.thumbnailUrl,
    this.embedUrl,
    this.streamUrl,
    this.externalUrl,
    this.attribution,
    this.related = const [],
  });
  final String id, category;
  final LocalizedText title;
  final LocalizedText? description;
  final int? durationSeconds;
  final String? speaker, thumbnailUrl, embedUrl, streamUrl, externalUrl, attribution;
  final List<Video> related;

  factory Video.fromJson(Map j) => Video(
        id: j['id'] as String,
        title: LocalizedText.fromJson(j['title']),
        description: LocalizedText.maybe(j['description']),
        category: j['category'] as String? ?? 'other',
        durationSeconds: (j['durationSeconds'] as num?)?.toInt(),
        speaker: j['speaker'] as String?,
        thumbnailUrl: j['thumbnailUrl'] as String?,
        embedUrl: j['embedUrl'] as String?,
        streamUrl: j['streamUrl'] as String?,
        externalUrl: j['externalUrl'] as String?,
        attribution: j['attribution'] as String? ?? j['sourceName'] as String?,
        related: [for (final r in j['related'] as List? ?? const []) Video.fromJson(r as Map)],
      );

  /// In-app player for our own streams; YouTube/Vimeo/other links open outside the app.
  ({String kind, String? src}) get playback => streamUrl != null
      ? (kind: 'native', src: streamUrl)
      : embedUrl != null
          ? (kind: 'link', src: externalUrl ?? embedUrl)
          : externalUrl != null
              ? (kind: 'link', src: externalUrl)
              : (kind: 'none', src: null);
}

typedef VideoQuery = ({String category, String q});

final videosProvider = FutureProvider.family<List<Video>, VideoQuery>((ref, f) async {
  final j = await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/videos', query: {
    if (f.category.isNotEmpty) 'category': f.category,
    if (f.q.trim().length >= 2) 'q': f.q.trim(),
    'limit': 50,
  });
  return [for (final v in j['items'] as List? ?? const []) Video.fromJson(v as Map)];
});

final videoProvider = FutureProvider.family<Video, String>((ref, id) async => Video.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/videos/$id')));

/// Favourite video ids (sync domain video_favorites), newest first.
final videoFavoriteIdsProvider = Provider<List<String>>((ref) {
  if (ref.watch(authProvider) is! SignedIn) return const [];
  final rows = [...ref.watch(syncRecordsProvider('video_favorites')).value ?? const <Map<String, dynamic>>[]]
    ..sort((a, b) => (b['clientUpdatedAt'] as String? ?? '').compareTo(a['clientUpdatedAt'] as String? ?? ''));
  return [for (final r in rows) r['id'] as String];
});

final favoriteVideosProvider = FutureProvider<List<Video>>((ref) async {
  if (ref.watch(authProvider) is! SignedIn) return const [];
  ref.watch(videoFavoriteIdsProvider);
  return [for (final v in await ref.watch(apiClientProvider).get<List<dynamic>>('/me/videos/favorites')) Video.fromJson(v as Map)];
});

class _VideoTile extends StatelessWidget {
  const _VideoTile(this.v, {required this.lang});
  final Video v;
  final String lang;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final thumb = Container(width: 120, height: 68, color: cs.secondaryContainer, child: Icon(Icons.smart_display, color: cs.onSecondaryContainer));
    return InkWell(
      onTap: () => context.push('/videos/${v.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(children: [
              v.thumbnailUrl == null ? thumb : SavedImage(v.thumbnailUrl!, width: 120, height: 68, fit: BoxFit.cover, errorBuilder: (_, _, _) => thumb),
              if (v.durationSeconds != null)
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    color: Colors.black87,
                    child: Text(videoDuration(v.durationSeconds), style: const TextStyle(color: Colors.white, fontSize: 11)),
                  ),
                ),
            ]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(v.title.pick(lang), maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleSmall),
              Text([?v.speaker, videoCategoryLabel(l, v.category)].join(' · '), style: Theme.of(context).textTheme.bodySmall),
            ]),
          ),
        ]),
      ),
    );
  }
}

class VideosScreen extends ConsumerStatefulWidget {
  const VideosScreen({super.key, this.category = ''});

  /// Category to open on (e.g. "sadhay_class" for the class recordings).
  final String category;
  @override
  ConsumerState<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends ConsumerState<VideosScreen> {
  late VideoQuery _f = (category: widget.category, q: '');
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final res = ref.watch(videosProvider(_f));
    final signedIn = ref.watch(authProvider) is SignedIn;
    return Scaffold(
      appBar: AppBar(title: Text(widget.category == 'sadhay_class' ? l.featSadhayClass : l.videosTitle), actions: [
        if (signedIn) IconButton(tooltip: l.favorites, icon: const Icon(Icons.favorite_border), onPressed: () => context.push('/videos/favorites')),
      ]),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(videosProvider(_f).future),
        child: ListView(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: TextField(
              controller: _q,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(hintText: l.videosSearch, prefixIcon: const Icon(Icons.search), border: const OutlineInputBorder()),
              onSubmitted: (v) => setState(() => _f = (category: _f.category, q: v)),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), children: [
              Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: ChoiceChip(label: Text(l.festivalsAll), selected: _f.category.isEmpty, onSelected: (_) => setState(() => _f = (category: '', q: _f.q)))),
              for (final c in videoCategories)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: ChoiceChip(label: Text(videoCategoryLabel(l, c)), selected: _f.category == c, onSelected: (_) => setState(() => _f = (category: c, q: _f.q))),
                ),
            ]),
          ),
          switch (res) {
            AsyncData(:final value) when value.isEmpty => emptyView(l.videosEmpty),
            AsyncData(:final value) => Column(children: [for (final v in value) _VideoTile(v, lang: lang)]),
            AsyncError(:final error) => retryView(context, error, () => ref.invalidate(videosProvider(_f))),
            _ => spinner,
          },
        ]),
      ),
    );
  }
}

class VideoScreen extends ConsumerWidget {
  const VideoScreen({super.key, required this.id});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final res = ref.watch(videoProvider(id));
    final signedIn = ref.watch(authProvider) is SignedIn;
    final fav = ref.watch(videoFavoriteIdsProvider).contains(id);
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(res.value?.title.pick(lang) ?? l.videosTitle), actions: [
        if (signedIn)
          IconButton(
            tooltip: fav ? l.removeFromFavorites : l.addToFavorites,
            icon: Icon(fav ? Icons.favorite : Icons.favorite_border),
            onPressed: () => ref.read(syncEngineProvider).enqueue('video_favorites', fav ? {'id': id, 'deleted': true} : {'id': id}),
          ),
      ]),
      body: switch (res) {
        AsyncData(value: final v) => ListView(children: [
            switch (v.playback) {
              (kind: 'native', src: final src?) => _NativePlayer(key: ValueKey(src), url: src),
              (kind: 'link', src: final src?) => Padding(
                  padding: const EdgeInsets.all(16),
                  child: FilledButton.icon(
                    icon: const Icon(Icons.open_in_new),
                    label: Text(l.videosWatchExternal),
                    onPressed: () => ref.read(urlOpenerProvider)(Uri.parse(src), mode: LaunchMode.externalApplication),
                  ),
                ),
              _ => Padding(padding: const EdgeInsets.all(16), child: Text(l.videosUnavailable)),
            },
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(v.title.pick(lang), style: t.titleLarge),
                Text([?v.speaker, videoCategoryLabel(l, v.category), videoDuration(v.durationSeconds)].where((s) => s.isNotEmpty).join(' · '), style: t.bodySmall),
                if (v.description != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(v.description!.pick(lang), style: t.bodyLarge)),
                if (v.attribution != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(v.attribution!, style: t.bodySmall)),
              ]),
            ),
            if (v.related.isNotEmpty) ...[
              Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text(l.videosRelated, style: t.titleMedium)),
              for (final r in v.related) _VideoTile(r, lang: lang),
            ],
          ]),
        AsyncError(:final error) => retryView(context, error, () => ref.invalidate(videoProvider(id))),
        _ => spinner,
      },
    );
  }
}

/// Native player for uploaded videos; created only when the user taps play.
class _NativePlayer extends StatefulWidget {
  const _NativePlayer({super.key, required this.url});
  final String url;
  @override
  State<_NativePlayer> createState() => _NativePlayerState();
}

class _NativePlayerState extends State<_NativePlayer> {
  VideoPlayerController? _c;
  bool _failed = false;

  Future<void> _start() async {
    final c = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    setState(() => _c = c);
    try {
      await c.initialize();
      await c.play();
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = _c;
    if (_failed) return Padding(padding: const EdgeInsets.all(16), child: Text(l.videosUnavailable));
    return AspectRatio(
      aspectRatio: c != null && c.value.isInitialized ? c.value.aspectRatio : 16 / 9,
      child: ColoredBox(
        color: Colors.black,
        child: c == null
            ? Center(child: IconButton(tooltip: l.play, iconSize: 64, color: Colors.white, icon: const Icon(Icons.play_circle_fill), onPressed: _start))
            : !c.value.isInitialized
                ? const Center(child: CircularProgressIndicator())
                : Stack(alignment: Alignment.bottomCenter, children: [
                    VideoPlayer(c),
                    ValueListenableBuilder(
                      valueListenable: c,
                      builder: (_, v, _) => Row(children: [
                        IconButton(
                          tooltip: v.isPlaying ? l.pause : l.play,
                          color: Colors.white,
                          icon: Icon(v.isPlaying ? Icons.pause : Icons.play_arrow),
                          onPressed: () => v.isPlaying ? c.pause() : c.play(),
                        ),
                        Expanded(child: VideoProgressIndicator(c, allowScrubbing: true)),
                        const SizedBox(width: 12),
                      ]),
                    ),
                  ]),
      ),
    );
  }
}

class VideoFavoritesScreen extends ConsumerWidget {
  const VideoFavoritesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final res = ref.watch(favoriteVideosProvider);
    final ids = ref.watch(videoFavoriteIdsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.favorites)),
      body: switch (res) {
        AsyncData(:final value) when value.where((v) => ids.contains(v.id)).isEmpty => emptyView(l.videosNoFavorites),
        AsyncData(:final value) => ListView(children: [for (final v in value.where((v) => ids.contains(v.id))) _VideoTile(v, lang: lang)]),
        AsyncError(:final error) => retryView(context, error, () => ref.invalidate(favoriteVideosProvider)),
        _ => spinner,
      },
    );
  }
}
