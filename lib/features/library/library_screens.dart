import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/widgets/saved_image.dart';
import '../../app/app.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/error_text.dart';
import '../../data/sync/sync_providers.dart';
import '../auth/auth_controller.dart';
import 'library_data.dart';
import 'library_models.dart';
import 'pdf_pane.dart';

Widget _async<T>(BuildContext context, AsyncValue<T> v, VoidCallback retry, Widget Function(T) data) => switch (v) {
      AsyncData(:final value) => data(value),
      AsyncError(:final error) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: .min, children: [Text(errorMessage(context, error), textAlign: TextAlign.center), TextButton(onPressed: retry, child: Text(context.l10n.retry))]),
          ),
        ),
      _ => Center(child: Padding(padding: const EdgeInsets.all(16), child: CircularProgressIndicator(semanticsLabel: context.l10n.loading))),
    };

void _snack(BuildContext context, Object e) {
  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage(context, e))));
}

class _Cover extends StatelessWidget {
  const _Cover(this.url, {this.size = 56});
  final String? url;
  final double size;
  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size * 1.4,
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Icon(Icons.menu_book, color: Theme.of(context).colorScheme.onSecondaryContainer),
    );
    if (url == null) return ClipRRect(borderRadius: BorderRadius.circular(6), child: fallback);
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SavedImage(url!, width: size, height: size * 1.4, fit: BoxFit.cover, excludeFromSemantics: true, errorBuilder: (_, _, _) => fallback),
    );
  }
}

/// /library — search, categories, downloaded, recent, books.
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});
  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  String? _cat;
  String _q = '';
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    final cats = ref.watch(libCategoriesProvider).value ?? const <LibCategory>[];
    final offline = ref.watch(offlineLibraryProvider).books.values.toList();
    final recent = ref.watch(recentBooksProvider).value ?? const <Book>[];
    final query = (categoryId: _cat, q: _q);
    final books = ref.watch(booksProvider(query));
    return Scaffold(
      appBar: AppBar(title: Text(l.featLibrary)),
      body: ListView(padding: const EdgeInsets.symmetric(vertical: 12), children: [
        ContentWidth(
          child: Column(crossAxisAlignment: .stretch, children: [
            TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.search, border: const OutlineInputBorder()),
              onSubmitted: (v) => setState(() => _q = v),
            ),
            if (cats.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(children: [
                  Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(label: Text(l.allCategories), selected: _cat == null, onSelected: (_) => setState(() => _cat = null))),
                  for (final c in cats)
                    Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(label: Text(c.name.pick(lang)), selected: _cat == c.id, onSelected: (_) => setState(() => _cat = c.id))),
                ]),
              ),
            if (offline.isNotEmpty && _q.isEmpty && _cat == null) ...[
              Padding(padding: const EdgeInsets.fromLTRB(4, 12, 4, 4), child: Text(l.downloaded, style: t.titleMedium)),
              for (final b in offline)
                ListTile(
                  leading: const Icon(Icons.offline_pin),
                  title: Text(b.title.pick(lang)),
                  subtitle: Text(fileSizeLabel(b.size)),
                  onTap: () => context.push('/library/${b.id}/read'),
                ),
            ],
            if (recent.isNotEmpty && _q.isEmpty && _cat == null) ...[
              Padding(padding: const EdgeInsets.fromLTRB(4, 12, 4, 4), child: Text(l.recentlyRead, style: t.titleMedium)),
              for (final b in recent.take(3)) _BookTile(b, lang: lang),
            ],
            const SizedBox(height: 8),
            _async(context, books, () => ref.invalidate(booksProvider(query)), (page) {
              if (page.items.isEmpty) return Padding(padding: const EdgeInsets.all(24), child: Text(_q.isEmpty ? l.emptyList : l.noResults, textAlign: TextAlign.center));
              return Column(crossAxisAlignment: .stretch, children: [
                for (final b in page.items) _BookTile(b, lang: lang),
                if (page.next != null)
                  TextButton(
                    onPressed: () => ref.read(booksProvider(query).notifier).loadMore().catchError((Object e) {
                      if (context.mounted) _snack(context, e);
                    }),
                    child: Text(l.loadMore),
                  ),
              ]);
            }),
          ]),
        ),
      ]),
    );
  }
}

class _BookTile extends ConsumerWidget {
  const _BookTile(this.b, {required this.lang});
  final Book b;
  final String lang;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final saved = ref.watch(offlineLibraryProvider.select((s) => s.books.containsKey(b.id)));
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      leading: _Cover(b.coverUrl, size: 40),
      title: Text(b.title.pick(lang)),
      subtitle: Text([if (b.author != null) b.author!, if (b.pageCount != null) l.pagesCount(b.pageCount!)].join(' · ')),
      trailing: saved ? Icon(Icons.offline_pin, semanticLabel: l.savedOffline) : const Icon(Icons.chevron_right),
      onTap: () => context.push('/library/${b.id}'),
    );
  }
}

/// /library/:id — details, read, download for offline.
class BookScreen extends ConsumerWidget {
  const BookScreen({super.key, required this.id});
  final String id;

  Future<void> _download(BuildContext context, WidgetRef ref, Book b) async {
    if (kIsWeb) {
      // Browsers keep downloads themselves; the web build has no app storage for PDFs.
      final url = b.downloadUrl ?? b.pdfUrl;
      if (url != null) await launchUrl(Uri.parse(url), webOnlyWindowName: '_blank');
      return;
    }
    try {
      await ref.read(offlineLibraryProvider.notifier).download(b);
    } catch (e) {
      if (context.mounted) _snack(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    final off = ref.watch(offlineLibraryProvider);
    final saved = off.books[id];
    final progress = off.progress[id];
    final async = ref.watch(bookProvider(id));
    final lastPage = ref.watch(bookPositionProvider(id));
    final readButton = FilledButton.icon(
      onPressed: () => context.push('/library/$id/read'),
      icon: const Icon(Icons.chrome_reader_mode),
      label: Text(lastPage != null && lastPage > 1 ? '${l.continueReading} · $lastPage' : l.readNow),
    );
    return Scaffold(
      appBar: AppBar(title: Text(async.value?.title.pick(lang) ?? saved?.title.pick(lang) ?? l.featLibrary)),
      body: async.hasError && saved != null
          ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: .min, children: [Text(saved.title.pick(lang), style: t.titleLarge), const SizedBox(height: 12), readButton])))
          : _async(context, async, () => ref.invalidate(bookProvider(id)), (b) {
              return ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: [
                ContentWidth(
                  child: Column(crossAxisAlignment: .stretch, children: [
                    Row(crossAxisAlignment: .start, children: [
                      _Cover(b.coverUrl, size: 96),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(crossAxisAlignment: .start, children: [
                          Text(b.title.pick(lang), style: t.titleLarge),
                          if (b.author != null) Text(b.author!, style: t.titleSmall),
                          Text([if (b.pageCount != null) l.pagesCount(b.pageCount!), fileSizeLabel(b.fileSize)].where((s) => s.isNotEmpty).join(' · '), style: t.bodySmall),
                        ]),
                      ),
                    ]),
                    const SizedBox(height: 16),
                    readButton,
                    const SizedBox(height: 8),
                    if (progress != null)
                      Column(children: [LinearProgressIndicator(value: progress), const SizedBox(height: 4), Text('${(progress * 100).round()}%')])
                    else if (saved != null)
                      OutlinedButton.icon(onPressed: () => ref.read(offlineLibraryProvider.notifier).remove(id), icon: const Icon(Icons.delete_outline), label: Text(l.removeDownload))
                    else if (b.downloadUrl != null || b.pdfUrl != null)
                      OutlinedButton.icon(onPressed: () => _download(context, ref, b), icon: const Icon(Icons.download), label: Text(kIsWeb ? l.download : l.downloadOffline)),
                    if (b.description != null) Padding(padding: const EdgeInsets.only(top: 16), child: Text(b.description!.pick(lang))),
                    if (b.attribution != null || b.license != null)
                      Padding(padding: const EdgeInsets.only(top: 16), child: Text([b.attribution, b.license].whereType<String>().join(' · '), style: t.bodySmall)),
                  ]),
                ),
              ]);
            }),
    );
  }
}

/// /library/:id/read — PDF reader with position sync, bookmarks and search.
class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({super.key, required this.id});
  final String id;
  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  late final LibraryActions _actions = ref.read(libraryActionsProvider);
  late Future<(Uint8List, int)> _load = _open();
  final _jumper = PageJumper();
  int _page = 1;
  int _total = 0;
  int? _saved;
  Timer? _save;

  /// Reader-only display settings (kept for the next book in this app run).
  static bool _night = false;
  static double _zoom = 1;
  static const _zoomSteps = [1.0, 1.25, 1.5, 2.0, 2.5, 3.0];

  void _zoomBy(int dir) {
    final i = _zoomSteps.indexOf(_zoom);
    final next = _zoomSteps[(i + dir).clamp(0, _zoomSteps.length - 1)];
    if (next == _zoom) return;
    setState(() => _zoom = next);
    _jumper.zoom?.call(next);
  }

  Future<(Uint8List, int)> _open() async {
    final bytes = await _actions.loadBytes(widget.id);
    var start = 1;
    if (ref.read(authProvider) is SignedIn) {
      try {
        await ref.read(syncRecordsProvider('library_positions').future).timeout(const Duration(seconds: 2));
      } catch (_) {}
      start = ref.read(bookPositionProvider(widget.id)) ?? 1;
    }
    _page = _saved = start;
    return (bytes, start);
  }

  void _onPage(int p) {
    setState(() => _page = p);
    _save?.cancel();
    _save = Timer(const Duration(seconds: 1), _flush);
  }

  void _flush() {
    _save?.cancel();
    if (_saved != _page) {
      _saved = _page;
      unawaited(_actions.savePosition(widget.id, _page));
    }
  }

  @override
  void dispose() {
    _flush();
    super.dispose();
  }

  void _go(int p) {
    final page = clampPage(p, _total);
    _jumper.jump?.call(page);
    _onPage(page);
  }

  Future<void> _goToDialog() async {
    final l = context.l10n;
    final v = await showDialog<String>(context: context, builder: (_) => _PromptDialog(title: l.goToPage, action: l.goToPage, initial: '$_page', number: true));
    final p = int.tryParse(v ?? '');
    if (p != null) _go(p);
  }

  Future<void> _addBookmark() async {
    final l = context.l10n;
    final label = await showDialog<String>(context: context, builder: (_) => _PromptDialog(title: '${l.addBookmark} · $_page', action: l.save, hint: l.bookmarkLabel));
    if (label != null) await _actions.addBookmark(widget.id, _page, label);
  }

  void _bookmarks() => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (ctx) => Consumer(builder: (ctx, ref, _) {
          final l = ctx.l10n;
          final list = ref.watch(bookBookmarksProvider(widget.id));
          if (list.isEmpty) return Padding(padding: const EdgeInsets.all(24), child: Text(l.noBookmarks, textAlign: TextAlign.center));
          return ListView(shrinkWrap: true, children: [
            for (final b in list)
              ListTile(
                leading: const Icon(Icons.bookmark),
                title: Text(l.pageOf(b['page'] as int, _total)),
                subtitle: b['label'] == null ? null : Text(b['label'] as String),
                trailing: IconButton(tooltip: l.delete, icon: const Icon(Icons.delete_outline), onPressed: () => _actions.removeBookmark(widget.id, b['id'] as String)),
                onTap: () {
                  Navigator.pop(ctx);
                  _go(b['page'] as int);
                },
              ),
          ]);
        }),
      );

  void _searchSheet() => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (ctx) => _BookSearch(id: widget.id, onPick: (p) {
          Navigator.pop(ctx);
          _go(p);
        }),
      );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final signedIn = ref.watch(authProvider) is SignedIn;
    final lang = ref.watch(settingsProvider).languageCode;
    final title = ref.watch(bookProvider(widget.id)).value?.title.pick(lang) ?? ref.watch(offlineLibraryProvider).books[widget.id]?.title.pick(lang) ?? l.featLibrary;
    final marked = ref.watch(bookBookmarksProvider(widget.id)).any((b) => b['page'] == _page);
    final pane = ref.watch(pdfPaneProvider);
    return Scaffold(
      appBar: AppBar(title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis), actions: [
        IconButton(tooltip: l.searchInBook, icon: const Icon(Icons.search), onPressed: _searchSheet),
        IconButton(
          key: const Key('night-mode'),
          tooltip: l.nightMode,
          isSelected: _night,
          icon: const Icon(Icons.dark_mode_outlined),
          selectedIcon: const Icon(Icons.dark_mode),
          onPressed: () => setState(() => _night = !_night),
        ),
        if (signedIn) ...[
          IconButton(tooltip: l.addBookmark, icon: Icon(marked ? Icons.bookmark : Icons.bookmark_add_outlined), onPressed: _addBookmark),
          IconButton(tooltip: l.bookmarks, icon: const Icon(Icons.bookmarks_outlined), onPressed: _bookmarks),
        ],
      ]),
      body: FutureBuilder(
        future: _load,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
              child: Column(mainAxisSize: .min, children: [
                Text(errorMessage(context, snap.error!), textAlign: TextAlign.center),
                TextButton(onPressed: () => setState(() => _load = _open()), child: Text(l.retry)),
              ]),
            );
          }
          final data = snap.data;
          if (data == null) return Center(child: CircularProgressIndicator(semanticsLabel: l.loading));
          return Column(children: [
            Expanded(
              child: ColorFiltered(
                key: const Key('reader-filter'),
                // Night mode: invert the page, then turn the hue back so images keep their colours.
                colorFilter: ColorFilter.matrix(_night ? _nightMatrix : _identityMatrix),
                child: pane(data.$1, data.$2, _jumper, _onPage, (n) {
                  setState(() => _total = n);
                  if (_zoom != 1) _jumper.zoom?.call(_zoom);
                }),
              ),
            ),
            SafeArea(
              top: false,
              child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
                IconButton(tooltip: l.previousPage, icon: const Icon(Icons.chevron_left), onPressed: _page > 1 ? () => _go(_page - 1) : null),
                TextButton(onPressed: _goToDialog, child: Text(l.pageOf(_page, _total == 0 ? _page : _total))),
                IconButton(tooltip: l.nextPage, icon: const Icon(Icons.chevron_right), onPressed: _total == 0 || _page < _total ? () => _go(_page + 1) : null),
                IconButton(key: const Key('zoom-out'), tooltip: l.zoomOut, icon: const Icon(Icons.zoom_out), onPressed: _zoom > _zoomSteps.first ? () => _zoomBy(-1) : null),
                Text('${(_zoom * 100).round()}%', key: const Key('zoom-level')),
                IconButton(key: const Key('zoom-in'), tooltip: l.zoomIn, icon: const Icon(Icons.zoom_in), onPressed: _zoom < _zoomSteps.last ? () => _zoomBy(1) : null),
              ]),
            ),
          ]);
        },
      ),
    );
  }
}

class _BookSearch extends ConsumerStatefulWidget {
  const _BookSearch({required this.id, required this.onPick});
  final String id;
  final ValueChanged<int> onPick;
  @override
  ConsumerState<_BookSearch> createState() => _BookSearchState();
}

class _BookSearchState extends ConsumerState<_BookSearch> {
  String _q = '';
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final key = (id: widget.id, q: _q);
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.viewInsetsOf(context).bottom + 16),
      child: Column(mainAxisSize: .min, crossAxisAlignment: .stretch, children: [
        TextField(
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.searchInBook),
          onSubmitted: (v) => setState(() => _q = v),
        ),
        if (_q.trim().length >= 2)
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.5),
            child: _async(context, ref.watch(bookSearchProvider(key)), () => ref.invalidate(bookSearchProvider(key)), (hits) {
              if (hits.isEmpty) return Padding(padding: const EdgeInsets.all(16), child: Text(l.noResults));
              return ListView(shrinkWrap: true, children: [
                for (final h in hits) ListTile(title: Text(l.pageN(h.page)), subtitle: Text(h.snippet), onTap: () => widget.onPick(h.page)),
              ]);
            }),
          ),
      ]),
    );
  }
}

class _PromptDialog extends StatefulWidget {
  const _PromptDialog({required this.title, required this.action, this.initial = '', this.hint, this.number = false});
  final String title, action, initial;
  final String? hint;
  final bool number;
  @override
  State<_PromptDialog> createState() => _PromptDialogState();
}

class _PromptDialogState extends State<_PromptDialog> {
  late final _c = TextEditingController(text: widget.initial);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.title),
        content: TextField(
          controller: _c,
          autofocus: true,
          keyboardType: widget.number ? TextInputType.number : null,
          decoration: InputDecoration(hintText: widget.hint),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, _c.text), child: Text(widget.action)),
        ],
      );
}

const _identityMatrix = <double>[1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0];

/// Inverts brightness and rotates the hue 180° (so colours stay close to the original).
const _nightMatrix = <double>[
  0.574, -1.43, -0.144, 0, 255, //
  -0.426, -0.43, -0.144, 0, 255,
  -0.426, -1.43, 0.856, 0, 255,
  0, 0, 0, 1, 0,
];
