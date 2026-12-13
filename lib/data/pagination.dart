/// A cursor page: `{ items, nextCursor }` as returned by list endpoints.
class CursorPage<T> {
  const CursorPage(this.items, this.nextCursor);

  final List<T> items;
  final String? nextCursor;

  bool get hasMore => nextCursor != null;

  factory CursorPage.fromJson(Object? json, T Function(Map<String, dynamic>) item) {
    final j = json as Map<String, dynamic>;
    return CursorPage(
      [for (final e in j['items'] as List) item(e as Map<String, dynamic>)],
      j['nextCursor'] as String?,
    );
  }
}

/// Accumulates pages for infinite lists; [loadMore] is a no-op while loading or at the end.
class PagedList<T> {
  PagedList(this._fetch);

  final Future<CursorPage<T>> Function(String? cursor) _fetch;
  final List<T> items = [];
  String? _cursor;
  bool _done = false;
  bool _loading = false;

  bool get done => _done;
  bool get loading => _loading;

  Future<void> loadMore() async {
    if (_done || _loading) return;
    _loading = true;
    try {
      final page = await _fetch(_cursor);
      items.addAll(page.items);
      _cursor = page.nextCursor;
      _done = !page.hasMore;
    } finally {
      _loading = false;
    }
  }

  Future<void> refresh() async {
    items.clear();
    _cursor = null;
    _done = false;
    await loadMore();
  }
}

/// Offset paging for endpoints that return plain arrays (`limit` + `offset`).
int? nextOffset(int pageLength, int pagesLoaded, int limit) => pageLength < limit ? null : pagesLoaded * limit;
