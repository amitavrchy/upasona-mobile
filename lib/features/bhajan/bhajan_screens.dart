import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/saved_image.dart';
import '../../app/app.dart';
import '../../core/audio/player_widgets.dart';
import '../../core/settings/settings.dart';
import '../../core/widgets/error_text.dart';
import '../auth/auth_controller.dart';
import 'audio_files.dart';
import 'bhajan_data.dart';

void _snack(BuildContext context, String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

Future<void> _run(BuildContext context, Future<void> Function() f) async {
  try {
    await f();
  } catch (e) {
    if (context.mounted) _snack(context, errorMessage(context, e));
  }
}

Widget _error(BuildContext context, Object error, VoidCallback retry) => Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(errorMessage(context, error), textAlign: TextAlign.center),
          TextButton(onPressed: retry, child: Text(context.l10n.retry)),
        ]),
      ),
    );

const _loading = Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()));

Future<String?> _askName(BuildContext context, {String initial = ''}) {
  final l = context.l10n;
  final c = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(initial.isEmpty ? l.newPlaylist : l.renamePlaylist),
      content: TextField(controller: c, autofocus: true, maxLength: 80, decoration: InputDecoration(labelText: l.name), onSubmitted: (v) => Navigator.pop(ctx, v)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
        FilledButton(onPressed: () => Navigator.pop(ctx, c.text), child: Text(l.save)),
      ],
    ),
  ).then((v) => (v?.trim().isEmpty ?? true) ? null : v!.trim());
}

Future<void> _addToPlaylist(BuildContext context, WidgetRef ref, BTrack t) async {
  final l = context.l10n;
  final lists = ref.read(playlistsProvider);
  final choice = await showModalBottomSheet<Object>(
    context: context,
    builder: (ctx) => SafeArea(
      child: ListView(shrinkWrap: true, children: [
        ListTile(leading: const Icon(Icons.add), title: Text(l.newPlaylist), onTap: () => Navigator.pop(ctx, 'new')),
        for (final p in lists) ListTile(leading: const Icon(Icons.queue_music), title: Text(p.name), onTap: () => Navigator.pop(ctx, p)),
      ]),
    ),
  );
  if (!context.mounted || choice == null) return;
  final actions = ref.read(bhajanActionsProvider);
  if (choice is Playlist) {
    await actions.addToPlaylist(choice, t.id);
    if (context.mounted) _snack(context, l.addedToPlaylist(choice.name));
  } else {
    final name = await _askName(context);
    if (name == null) return;
    await actions.createPlaylist(name, [t.id]);
    if (context.mounted) _snack(context, l.addedToPlaylist(name));
  }
}

/// A track row: tap plays [queue] from here; favourite toggle and a menu for playlists/downloads/details.
class TrackTile extends ConsumerWidget {
  const TrackTile({super.key, required this.queue, required this.index, this.onRemove});
  final List<BTrack> queue;
  final int index;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = queue[index];
    final lang = ref.watch(settingsProvider).languageCode;
    final signedIn = ref.watch(authProvider) is SignedIn;
    final fav = ref.watch(favoriteIdsProvider).contains(t.id);
    final offline = ref.watch(offlineAudioProvider);
    final saved = offline.tracks.containsKey(t.id);
    final progress = offline.progress[t.id];
    final canDownload = ref.watch(audioFilesProvider).supported;
    return ListTile(
      leading: progress != null
          ? SizedBox.square(dimension: 24, child: CircularProgressIndicator(value: progress == 0 ? null : progress, strokeWidth: 3))
          : Icon(saved ? Icons.offline_pin : Icons.music_note),
      title: Text(t.title.pick(lang), maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text([if (t.artist != null) t.artist!, if (t.durationSeconds != null) fmtDuration(t.durationSeconds)].join(' · ')),
      onTap: () => _run(context, () => ref.read(bhajanActionsProvider).play(queue, index)),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        if (signedIn)
          IconButton(
            tooltip: fav ? l.removeFromFavorites : l.addToFavorites,
            icon: Icon(fav ? Icons.favorite : Icons.favorite_border),
            onPressed: () => ref.read(bhajanActionsProvider).toggleFavorite(t.id, !fav),
          ),
        PopupMenuButton<String>(
          tooltip: l.moreActions,
          onSelected: (v) => switch (v) {
            'playlist' => _addToPlaylist(context, ref, t),
            'download' => _run(context, () => ref.read(offlineAudioProvider.notifier).download(t)),
            'undownload' => ref.read(offlineAudioProvider.notifier).remove(t.id),
            'remove' => onRemove?.call(),
            _ => context.push('/bhajan/track/${t.id}'),
          },
          itemBuilder: (_) => [
            PopupMenuItem(value: 'details', child: Text(l.trackDetails)),
            if (signedIn) PopupMenuItem(value: 'playlist', child: Text(l.addToPlaylist)),
            if (canDownload && progress == null) PopupMenuItem(value: saved ? 'undownload' : 'download', child: Text(saved ? l.removeDownload : l.downloadOffline)),
            if (onRemove != null) PopupMenuItem(value: 'remove', child: Text(l.removeFromPlaylist)),
          ],
        ),
      ]),
    );
  }
}

Widget _tracks(List<BTrack> list, {void Function(int i)? onRemove}) =>
    Column(children: [for (var i = 0; i < list.length; i++) TrackTile(key: ValueKey(list[i].id), queue: list, index: i, onRemove: onRemove == null ? null : () => onRemove(i))]);

/// Bhajan & kirtan home: discover (search, popular, recent, albums), favorites, playlists, downloads.
class BhajanScreen extends ConsumerWidget {
  const BhajanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.featBhajan),
          bottom: TabBar(tabs: [Tab(text: l.discover), Tab(text: l.favorites), Tab(text: l.playlists), Tab(text: l.downloads)]),
        ),
        body: const TabBarView(children: [_Discover(), _Favorites(), _Playlists(), _Downloads()]),
        bottomNavigationBar: const MiniPlayer(),
      ),
    );
  }
}

class _Discover extends ConsumerStatefulWidget {
  const _Discover();
  @override
  ConsumerState<_Discover> createState() => _DiscoverState();
}

class _DiscoverState extends ConsumerState<_Discover> {
  final _q = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    Widget section(String title) => Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 4), child: Text(title, style: t.titleMedium));
    final search = Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: TextField(
        controller: _q,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: l.searchBhajans,
          prefixIcon: const Icon(Icons.search),
          border: const OutlineInputBorder(),
          suffixIcon: _query.isEmpty ? null : IconButton(tooltip: l.cancel, icon: const Icon(Icons.close), onPressed: () => setState(() => _q.text = _query = '')),
        ),
        onSubmitted: (v) => setState(() => _query = v.trim()),
      ),
    );
    if (_query.length >= 2) {
      final res = ref.watch(trackSearchProvider(_query));
      return ListView(children: [
        search,
        switch (res) {
          AsyncData(:final value) when value.isEmpty => Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(l.emptyList))),
          AsyncData(:final value) => _tracks(value),
          AsyncError(:final error) => _error(context, error, () => ref.invalidate(trackSearchProvider(_query))),
          _ => _loading,
        },
      ]);
    }
    final albums = ref.watch(albumsProvider);
    final popular = ref.watch(popularProvider).value ?? const [];
    final recent = ref.watch(recentTracksProvider).value ?? const [];
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(popularProvider);
        ref.invalidate(recentTracksProvider);
        await ref.refresh(albumsProvider.future).catchError((_) => const <BAlbum>[]);
      },
      child: ListView(children: [
        search,
        if (recent.isNotEmpty) ...[section(l.recentlyPlayed), _tracks(recent.take(5).toList())],
        if (popular.isNotEmpty) ...[section(l.popular), _tracks(popular.take(10).toList())],
        section(l.albums),
        switch (albums) {
          AsyncData(:final value) when value.isEmpty => Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(l.emptyList))),
          AsyncData(:final value) => Column(children: [
              for (final a in value)
                ListTile(
                  leading: _Cover(url: a.coverUrl),
                  title: Text(a.title.pick(lang)),
                  subtitle: Text([if (a.artist != null) a.artist!, l.tracksN(a.trackCount)].join(' · ')),
                  onTap: () => context.push('/bhajan/album/${a.id}'),
                ),
            ]),
          AsyncError(:final error) => _error(context, error, () => ref.invalidate(albumsProvider)),
          _ => _loading,
        },
      ]),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({this.url, this.size = 48});
  final String? url;
  final double size;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fallback = Container(width: size, height: size, color: cs.secondaryContainer, child: Icon(Icons.album, color: cs.onSecondaryContainer));
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: url == null ? fallback : SavedImage(url!, width: size, height: size, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback),
    );
  }
}

class _SignInHint extends StatelessWidget {
  const _SignInHint();
  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(context.l10n.signInForPlaylists, textAlign: TextAlign.center),
          TextButton(onPressed: () => context.push('/sign-in'), child: Text(context.l10n.signInTitle)),
        ]),
      );
}

/// Tracks for ids via the manifest, with loading/error/empty states.
class _IdTracks extends ConsumerWidget {
  const _IdTracks(this.ids, {this.onRemove, this.header});
  final List<String> ids;
  final void Function(int i)? onRemove;
  final Widget? header;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = ids.join(',');
    final res = ref.watch(manifestProvider(key));
    final body = switch (res) {
      AsyncValue(:final value?) when value.isEmpty || ids.isEmpty => Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(context.l10n.emptyList))),
      AsyncValue(:final value?) => _tracks(value, onRemove: onRemove),
      AsyncError(:final error) => _error(context, error, () => ref.invalidate(manifestProvider(key))),
      _ => _loading,
    };
    return ListView(children: [?header, body]);
  }
}

class _Favorites extends ConsumerWidget {
  const _Favorites();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(authProvider) is! SignedIn) return const _SignInHint();
    return _IdTracks(ref.watch(favoriteIdsProvider));
  }
}

class _Playlists extends ConsumerWidget {
  const _Playlists();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    if (ref.watch(authProvider) is! SignedIn) return const _SignInHint();
    final lists = ref.watch(playlistsProvider);
    return ListView(children: [
      ListTile(
        leading: const Icon(Icons.add),
        title: Text(l.newPlaylist),
        onTap: () async {
          final name = await _askName(context);
          if (name != null) await ref.read(bhajanActionsProvider).createPlaylist(name);
        },
      ),
      for (final p in lists)
        ListTile(
          leading: const Icon(Icons.queue_music),
          title: Text(p.name),
          subtitle: Text(l.tracksN(p.trackIds.length)),
          onTap: () => context.push('/bhajan/playlist/${p.id}'),
        ),
    ]);
  }
}

class _Downloads extends ConsumerWidget {
  const _Downloads();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    if (!ref.watch(audioFilesProvider).supported) return Center(child: Text(l.downloadsUnsupported, textAlign: TextAlign.center));
    final list = ref.watch(offlineAudioProvider).tracks.values.toList();
    if (list.isEmpty) return Center(child: Text(l.emptyList));
    return ListView(children: [_tracks(list)]);
  }
}

Widget _playAll(BuildContext context, WidgetRef ref, List<BTrack> list) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: FilledButton.icon(
        onPressed: list.isEmpty ? null : () => _run(context, () => ref.read(bhajanActionsProvider).play(list, 0)),
        icon: const Icon(Icons.play_arrow),
        label: Text(context.l10n.playAll),
      ),
    );

class AlbumScreen extends ConsumerWidget {
  const AlbumScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(settingsProvider).languageCode;
    final res = ref.watch(albumProvider(id));
    return Scaffold(
      appBar: AppBar(title: Text(res.value?.title.pick(lang) ?? '')),
      bottomNavigationBar: const MiniPlayer(),
      body: switch (res) {
        AsyncData(:final value) => ListView(children: [
            ListTile(
              leading: _Cover(url: value.coverUrl, size: 72),
              title: Text(value.title.pick(lang), style: Theme.of(context).textTheme.titleLarge),
              subtitle: Text([if (value.artist != null) value.artist!, if (value.description != null) value.description!.pick(lang)].join('\n')),
            ),
            _playAll(context, ref, value.tracks),
            _tracks(value.tracks),
          ]),
        AsyncError(:final error) => _error(context, error, () => ref.invalidate(albumProvider(id))),
        _ => _loading,
      },
    );
  }
}

class PlaylistScreen extends ConsumerWidget {
  const PlaylistScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = ref.watch(playlistsProvider).where((p) => p.id == id).firstOrNull;
    final actions = ref.read(bhajanActionsProvider);
    if (p == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l.emptyList)));
    final tracks = ref.watch(manifestProvider(p.trackIds.join(','))).value ?? const <BTrack>[];
    return Scaffold(
      appBar: AppBar(title: Text(p.name), actions: [
        IconButton(
          tooltip: l.renamePlaylist,
          icon: const Icon(Icons.edit_outlined),
          onPressed: () async {
            final name = await _askName(context, initial: p.name);
            if (name != null) await actions.savePlaylist(Playlist(p.id, name, p.trackIds));
          },
        ),
        IconButton(
          tooltip: l.delete,
          icon: const Icon(Icons.delete_outline),
          onPressed: () async {
            await actions.deletePlaylist(p.id);
            if (context.mounted) context.pop();
          },
        ),
      ]),
      bottomNavigationBar: const MiniPlayer(),
      body: _IdTracks(
        p.trackIds,
        header: _playAll(context, ref, tracks),
        onRemove: (i) => actions.savePlaylist(Playlist(p.id, p.name, [...p.trackIds]..removeAt(i))),
      ),
    );
  }
}

/// Lyrics, transliteration and meaning, with play and source attribution.
class TrackScreen extends ConsumerWidget {
  const TrackScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final res = ref.watch(trackDetailProvider(id));
    final t = Theme.of(context).textTheme;
    Widget block(String title, String body) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: t.titleSmall), const SizedBox(height: 4), SelectableText(body, style: t.bodyLarge)]),
        );
    return Scaffold(
      appBar: AppBar(title: Text(res.value?.track.title.pick(lang) ?? '')),
      bottomNavigationBar: const MiniPlayer(),
      body: switch (res) {
        AsyncData(:final value) => ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            ListTile(
              leading: _Cover(url: value.coverUrl, size: 72),
              title: Text(value.track.title.pick(lang), style: t.titleLarge),
              subtitle: Text([if (value.track.artist != null) value.track.artist!, if (value.albumTitle != null) value.albumTitle!.pick(lang)].join(' · ')),
            ),
            _playAll(context, ref, [value.track]),
            if (value.lyrics != null) block(l.lyrics, value.lyrics!.pick(lang)),
            if (value.transliteration != null) block(l.transliteration, value.transliteration!.pick(lang)),
            if (value.meaning != null) block(l.meaning, value.meaning!.pick(lang)),
            if (value.attribution != null || value.sourceName != null)
              Padding(padding: const EdgeInsets.all(16), child: Text(value.attribution ?? value.sourceName!, style: t.bodySmall)),
          ]),
        AsyncError(:final error) => _error(context, error, () => ref.invalidate(trackDetailProvider(id))),
        _ => _loading,
      },
    );
  }
}
