import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/audio/audio_handler.dart';
import '../../core/audio/audio_providers.dart';
import '../../core/settings/settings.dart';
import '../../data/models/localized.dart';
import '../../data/providers.dart';
import '../../data/sync/sync_providers.dart';
import '../auth/auth_controller.dart';
import '../library/library_data.dart' show pdfFetcherProvider;
import 'audio_files.dart';

class BTrack {
  const BTrack({required this.id, required this.slug, this.albumId, required this.title, this.artist, this.durationSeconds, this.url});
  final String id, slug;
  final String? albumId, artist, url;
  final LocalizedText title;
  final int? durationSeconds;

  factory BTrack.fromJson(Map j) => BTrack(
        id: j['id'] as String,
        slug: j['slug'] as String? ?? '',
        albumId: j['albumId'] as String?,
        title: LocalizedText.fromJson(j['title']),
        artist: j['artist'] as String?,
        durationSeconds: (j['durationSeconds'] as num?)?.toInt(),
        url: j['downloadUrl'] as String? ?? j['streamUrl'] as String?,
      );

  Map<String, dynamic> toJson() => {'id': id, 'slug': slug, 'albumId': albumId, 'title': title.values, 'artist': artist, 'durationSeconds': durationSeconds};
}

class TrackDetail {
  const TrackDetail({required this.track, this.lyrics, this.transliteration, this.meaning, this.albumTitle, this.coverUrl, this.sourceName, this.attribution});
  final BTrack track;
  final LocalizedText? lyrics, transliteration, meaning, albumTitle;
  final String? coverUrl, sourceName, attribution;
  factory TrackDetail.fromJson(Map j) => TrackDetail(
        track: BTrack(
          id: j['id'] as String,
          slug: j['slug'] as String? ?? '',
          albumId: j['albumId'] as String?,
          title: LocalizedText.fromJson(j['title']),
          artist: j['artist'] as String?,
          durationSeconds: (j['durationSeconds'] as num?)?.toInt(),
          url: j['streamUrl'] as String? ?? j['downloadUrl'] as String?,
        ),
        lyrics: LocalizedText.maybe(j['lyrics']),
        transliteration: LocalizedText.maybe(j['transliteration']),
        meaning: LocalizedText.maybe(j['meaning']),
        albumTitle: LocalizedText.maybe(j['albumTitle']),
        coverUrl: j['coverUrl'] as String?,
        sourceName: j['sourceName'] as String?,
        attribution: j['attribution'] as String?,
      );
}

class BAlbum {
  const BAlbum({required this.id, required this.title, this.description, this.artist, this.trackCount = 0, this.coverUrl, this.tracks = const []});
  final String id;
  final LocalizedText title;
  final LocalizedText? description;
  final String? artist, coverUrl;
  final int trackCount;
  final List<BTrack> tracks;
  factory BAlbum.fromJson(Map j) {
    final t = j['tracks'];
    return BAlbum(
      id: j['id'] as String,
      title: LocalizedText.fromJson(j['title']),
      description: LocalizedText.maybe(j['description']),
      artist: j['artist'] as String?,
      coverUrl: j['coverUrl'] as String?,
      trackCount: t is num ? t.toInt() : (t is List ? t.length : 0),
      tracks: t is List ? [for (final x in t) BTrack.fromJson(x as Map)] : const [],
    );
  }
}

String fmtDuration(int? s) => s == null ? '' : '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

/// Insert [id] into a playlist's track list once (kept at the end).
List<String> withTrack(List<String> ids, String id) => ids.contains(id) ? ids : [...ids, id];

bool _signedIn(Ref ref) => ref.watch(authProvider) is SignedIn;

final albumsProvider = FutureProvider<List<BAlbum>>((ref) async => [
      for (final a in await ref.watch(apiClientProvider).get<List<dynamic>>('/audio/albums')) BAlbum.fromJson(a as Map),
    ]);

final albumProvider = FutureProvider.family<BAlbum, String>((ref, id) async => BAlbum.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/audio/albums/$id')));

final popularProvider = FutureProvider<List<BTrack>>((ref) async => [
      for (final t in await ref.watch(apiClientProvider).get<List<dynamic>>('/audio/popular')) BTrack.fromJson(t as Map),
    ]);

final recentTracksProvider = FutureProvider<List<BTrack>>((ref) async {
  if (!_signedIn(ref)) return const [];
  return [for (final t in await ref.watch(apiClientProvider).get<List<dynamic>>('/me/audio/recent')) BTrack.fromJson(t as Map)];
});

final trackDetailProvider = FutureProvider.family<TrackDetail, String>((ref, id) async => TrackDetail.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/audio/tracks/$id')));

final trackSearchProvider = FutureProvider.family<List<BTrack>, String>((ref, q) async {
  final j = await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/audio/tracks', query: {'q': q.trim(), 'limit': 50});
  return [for (final t in j['items'] as List) BTrack.fromJson(t as Map)];
});

/// Track summaries (with signed URLs) for ids, in the given order; key is ids joined by ','.
final manifestProvider = FutureProvider.family<List<BTrack>, String>((ref, key) async {
  final ids = key.split(',').where((s) => s.isNotEmpty).toList();
  if (ids.isEmpty) return const [];
  final offline = ref.read(offlineAudioProvider).tracks;
  try {
    final j = await ref.watch(apiClientProvider).post<List<dynamic>>('/audio/offline-manifest', body: {'trackIds': ids});
    final byId = {for (final t in j) (t as Map)['id'] as String: BTrack.fromJson(t)};
    return [for (final id in ids) ?(byId[id] ?? offline[id])];
  } catch (_) {
    // Offline: whatever is downloaded.
    if (ids.any(offline.containsKey)) return [for (final id in ids) ?offline[id]];
    rethrow;
  }
});

List<Map<String, dynamic>> _newestFirst(List<Map<String, dynamic>> rows) =>
    [...rows]..sort((a, b) => (b['clientUpdatedAt'] as String? ?? '').compareTo(a['clientUpdatedAt'] as String? ?? ''));

/// Favourite track ids (sync domain audio_favorites), newest first.
final favoriteIdsProvider = Provider<List<String>>((ref) {
  if (!_signedIn(ref)) return const [];
  return [for (final r in _newestFirst(ref.watch(syncRecordsProvider('audio_favorites')).value ?? const [])) r['id'] as String];
});

class Playlist {
  const Playlist(this.id, this.name, this.trackIds);
  final String id, name;
  final List<String> trackIds;
}

/// Playlists (sync domain audio_playlists), newest first.
final playlistsProvider = Provider<List<Playlist>>((ref) {
  if (!_signedIn(ref)) return const [];
  return [
    for (final r in _newestFirst(ref.watch(syncRecordsProvider('audio_playlists')).value ?? const []))
      Playlist(r['id'] as String, r['name'] as String? ?? '', [for (final t in r['trackIds'] as List? ?? const []) t as String]),
  ];
});

class BhajanActions {
  BhajanActions(this.ref);
  final Ref ref;

  Future<void> toggleFavorite(String id, bool on) => ref.read(syncEngineProvider).enqueue('audio_favorites', on ? {'id': id} : {'id': id, 'deleted': true});

  Future<String> createPlaylist(String name, [List<String> trackIds = const []]) async {
    final id = const Uuid().v4();
    await savePlaylist(Playlist(id, name.trim(), trackIds));
    return id;
  }

  Future<void> savePlaylist(Playlist p) => ref.read(syncEngineProvider).enqueue('audio_playlists', {'id': p.id, 'name': p.name, 'trackIds': p.trackIds});
  Future<void> addToPlaylist(Playlist p, String trackId) => savePlaylist(Playlist(p.id, p.name, withTrack(p.trackIds, trackId)));
  Future<void> deletePlaylist(String id) => ref.read(syncEngineProvider).enqueue('audio_playlists', {'id': id, 'deleted': true});

  /// Play [tracks] from [index]: downloaded files first, else signed URLs from the manifest.
  Future<void> play(List<BTrack> tracks, int index) async {
    final files = ref.read(audioFilesProvider);
    final offline = ref.read(offlineAudioProvider).tracks;
    final local = <String, String>{};
    for (final t in tracks) {
      if (offline.containsKey(t.id)) {
        if (await files.uri(t.id) case final u?) local[t.id] = u;
      }
    }
    final need = [for (final t in tracks) if (!local.containsKey(t.id) && t.url == null) t.id];
    final remote = need.isEmpty
        ? const <BTrack>[]
        : [for (final t in await ref.read(apiClientProvider).post<List<dynamic>>('/audio/offline-manifest', body: {'trackIds': need})) BTrack.fromJson(t as Map)];
    final urls = {for (final t in tracks) if (t.url != null) t.id: t.url!, for (final t in remote) if (t.url != null) t.id: t.url!, ...local};
    final lang = ref.read(settingsProvider).languageCode;
    final playable = [for (final t in tracks) if (urls[t.id] != null) t];
    if (playable.isEmpty) throw StateError('no audio');
    final start = playable.indexWhere((t) => t.id == tracks[index].id);
    await ref.read(audioHandlerProvider).playTracks([
      for (final t in playable)
        AudioTrack(
          id: 'bhajan:${t.id}',
          url: urls[t.id]!,
          title: t.title.pick(lang),
          artist: t.artist,
          duration: t.durationSeconds == null ? null : Duration(seconds: t.durationSeconds!),
          kind: AudioSourceKind.bhajan,
        ),
    ], index: start < 0 ? 0 : start);
    unawaited(ref.read(apiClientProvider).post<dynamic>('/audio/plays', body: {'trackId': tracks[index].id, 'seconds': 0}).then((_) {}, onError: (_) {}));
  }
}

final bhajanActionsProvider = Provider<BhajanActions>(BhajanActions.new);

const _offlineKey = 'bhajan.offline';

/// Downloaded tracks (index in prefs, files in [AudioFiles]) and in-flight progress.
class OfflineAudio extends Notifier<({Map<String, BTrack> tracks, Map<String, double> progress})> {
  @override
  ({Map<String, BTrack> tracks, Map<String, double> progress}) build() {
    final raw = ref.watch(prefsProvider)?.getString(_offlineKey);
    final list = raw == null ? const [] : jsonDecode(raw) as List;
    return (tracks: {for (final t in list) (t as Map)['id'] as String: BTrack.fromJson(t)}, progress: const {});
  }

  Future<void> _persist(Map<String, BTrack> tracks) async => ref.read(prefsProvider)?.setString(_offlineKey, jsonEncode([for (final t in tracks.values) t.toJson()]));

  Future<void> download(BTrack track) async {
    if (state.progress.containsKey(track.id) || state.tracks.containsKey(track.id)) return;
    state = (tracks: state.tracks, progress: {...state.progress, track.id: 0});
    try {
      final m = await ref.read(apiClientProvider).post<List<dynamic>>('/audio/offline-manifest', body: {'trackIds': [track.id]});
      final url = m.isEmpty ? null : (m.first as Map)['downloadUrl'] as String?;
      if (url == null) throw StateError('no audio');
      final bytes = await ref.read(pdfFetcherProvider)(url, (r, t) {
        if (t > 0) state = (tracks: state.tracks, progress: {...state.progress, track.id: r / t});
      });
      await ref.read(audioFilesProvider).save(track.id, bytes);
      final tracks = {...state.tracks, track.id: BTrack.fromJson((m.first as Map)..remove('downloadUrl'))};
      await _persist(tracks);
      state = (tracks: tracks, progress: {...state.progress}..remove(track.id));
    } catch (_) {
      state = (tracks: state.tracks, progress: {...state.progress}..remove(track.id));
      rethrow;
    }
  }

  Future<void> remove(String id) async {
    await ref.read(audioFilesProvider).delete(id);
    final tracks = {...state.tracks}..remove(id);
    await _persist(tracks);
    state = (tracks: tracks, progress: state.progress);
  }
}

final offlineAudioProvider = NotifierProvider<OfflineAudio, ({Map<String, BTrack> tracks, Map<String, double> progress})>(OfflineAudio.new);
