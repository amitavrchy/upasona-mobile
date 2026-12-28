import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/settings/settings.dart';
import '../../data/providers.dart';
import '../../data/sync/sync_providers.dart';
import '../auth/auth_controller.dart';
import 'library_models.dart';
import '../../data/cache/media_cache.dart';
import 'offline_files.dart';

bool _in(Ref ref) => ref.watch(authProvider) is SignedIn;

final libCategoriesProvider = FutureProvider<List<LibCategory>>((ref) async => [
      for (final c in await ref.watch(apiClientProvider).get<List<dynamic>>('/library/categories')) LibCategory.fromJson(c as Map),
    ]);

typedef BookQuery = ({String? categoryId, String q});

/// Paged book list for a filter; [loadMore] appends the next cursor page.
class BooksNotifier extends AsyncNotifier<({List<Book> items, String? next})> {
  BooksNotifier(this.query);
  final BookQuery query;

  Future<({List<Book> items, String? next})> _page(String? cursor) async {
    final j = await ref.read(apiClientProvider).get<Map<String, dynamic>>('/library/books', query: {
      'limit': 20,
      'categoryId': ?query.categoryId,
      if (query.q.trim().isNotEmpty) 'q': query.q.trim(),
      'cursor': ?cursor,
    });
    return (items: [for (final b in j['items'] as List? ?? const []) Book.fromJson(b as Map)], next: j['nextCursor'] as String?);
  }

  @override
  Future<({List<Book> items, String? next})> build() => _page(null);

  Future<void> loadMore() async {
    final cur = state.value;
    if (cur == null || cur.next == null || state.isLoading) return;
    final p = await _page(cur.next);
    state = AsyncData((items: [...cur.items, ...p.items], next: p.next));
  }
}

final booksProvider = AsyncNotifierProvider.family<BooksNotifier, ({List<Book> items, String? next}), BookQuery>(BooksNotifier.new);

final bookProvider = FutureProvider.family<Book, String>((ref, id) async => Book.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/library/books/$id')));

final recentBooksProvider = FutureProvider<List<Book>>((ref) async {
  if (!_in(ref)) return const [];
  return [for (final b in await ref.watch(apiClientProvider).get<List<dynamic>>('/library/recent')) Book.fromJson(b as Map)];
});

final bookSearchProvider = FutureProvider.family<List<({int page, String snippet})>, ({String id, String q})>((ref, k) async {
  if (k.q.trim().length < 2) return const [];
  final j = await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/library/books/${k.id}/search', query: {'q': k.q.trim()});
  return [for (final r in j['results'] as List? ?? const []) (page: ((r as Map)['page'] as num).toInt(), snippet: r['snippet'] as String? ?? '')];
});

/// Last read page from the sync mirror (works offline).
final bookPositionProvider = Provider.family<int?, String>((ref, bookId) {
  final rows = ref.watch(syncRecordsProvider('library_positions')).value ?? const [];
  for (final r in rows) {
    if (r['bookId'] == bookId && r['deleted'] != true) return (r['page'] as num?)?.toInt();
  }
  return null;
});

final bookBookmarksProvider = Provider.family<List<Map<String, dynamic>>, String>((ref, bookId) => bookmarksFor(ref.watch(syncRecordsProvider('library_bookmarks')).value ?? const [], bookId));

class LibraryActions {
  LibraryActions(this.ref);
  final Ref ref;
  bool get _signedIn => ref.read(authProvider) is SignedIn;

  Future<void> savePosition(String bookId, int page) async {
    if (_signedIn) await ref.read(syncEngineProvider).enqueue('library_positions', {'id': bookId, 'bookId': bookId, 'page': page, 'zoom': 1});
  }

  Future<void> addBookmark(String bookId, int page, String? label) =>
      ref.read(syncEngineProvider).enqueue('library_bookmarks', {'id': const Uuid().v4(), 'bookId': bookId, 'page': page, 'label': (label?.trim().isEmpty ?? true) ? null : label!.trim()});

  Future<void> removeBookmark(String bookId, String id) => ref.read(syncEngineProvider).enqueue('library_bookmarks', {'id': id, 'bookId': bookId, 'deleted': true});

  /// PDF bytes for reading: the offline copy first, else fetched from the book's URL.
  Future<Uint8List> loadBytes(String id) async {
    if (ref.read(offlineLibraryProvider).books.containsKey(id)) {
      final b = await ref.read(offlineFilesProvider).read(id);
      if (b != null) return b;
    }
    final book = await ref.read(bookProvider(id).future);
    final url = book.pdfUrl ?? book.downloadUrl;
    if (url == null) throw StateError('no pdf');
    return loadMedia(ref.read(mediaCacheProvider), (u) => ref.read(pdfFetcherProvider)(u, null), url);
  }
}

final libraryActionsProvider = Provider<LibraryActions>(LibraryActions.new);

const _offlineKey = 'library.offline';

/// Downloaded books (index in prefs, bytes in [OfflineFiles]) and in-flight progress.
class OfflineLibrary extends Notifier<({Map<String, OfflineBook> books, Map<String, double> progress})> {
  @override
  ({Map<String, OfflineBook> books, Map<String, double> progress}) build() {
    final raw = ref.watch(prefsProvider)?.getString(_offlineKey);
    final list = raw == null ? const [] : jsonDecode(raw) as List;
    return (books: {for (final b in list) (b as Map)['id'] as String: OfflineBook.fromJson(b)}, progress: const {});
  }

  Future<void> _persist(Map<String, OfflineBook> books) async => ref.read(prefsProvider)?.setString(_offlineKey, jsonEncode([for (final b in books.values) b.toJson()]));

  /// Download via the signed URL; throws on failure.
  Future<void> download(Book book) async {
    final url = book.downloadUrl ?? book.pdfUrl;
    if (url == null || state.progress.containsKey(book.id)) return;
    state = (books: state.books, progress: {...state.progress, book.id: 0});
    try {
      final res = await ref.read(pdfFetcherProvider)(url, (r, t) {
        if (t > 0) state = (books: state.books, progress: {...state.progress, book.id: r / t});
      });
      await ref.read(offlineFilesProvider).save(book.id, res);
      final books = {...state.books, book.id: OfflineBook(id: book.id, title: book.title, size: res.length, pageCount: book.pageCount, version: book.version)};
      await _persist(books);
      state = (books: books, progress: {...state.progress}..remove(book.id));
    } catch (_) {
      state = (books: state.books, progress: {...state.progress}..remove(book.id));
      rethrow;
    }
  }

  Future<void> remove(String id) async {
    await ref.read(offlineFilesProvider).delete(id);
    final books = {...state.books}..remove(id);
    await _persist(books);
    state = (books: books, progress: state.progress);
  }
}

final offlineLibraryProvider = NotifierProvider<OfflineLibrary, ({Map<String, OfflineBook> books, Map<String, double> progress})>(OfflineLibrary.new);

typedef PdfFetcher = Future<Uint8List> Function(String url, void Function(int received, int total)? onProgress);

/// Fetches PDF bytes from a (signed, absolute) URL.
final pdfFetcherProvider = Provider<PdfFetcher>((ref) => (url, onProgress) async {
      final r = await Dio().get<List<int>>(url, options: Options(responseType: ResponseType.bytes), onReceiveProgress: onProgress);
      return Uint8List.fromList(r.data ?? const []);
    });
