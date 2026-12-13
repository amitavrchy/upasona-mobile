/// One queued edit: the full record as it will be pushed to POST /sync.
class OutboxItem {
  const OutboxItem({required this.domain, required this.id, required this.record});

  final String domain;
  final String id;
  final Map<String, dynamic> record;

  String get clientUpdatedAt => record['clientUpdatedAt'] as String? ?? '';
  bool get deleted => record['deleted'] == true;
}

/// Device storage for the sync engine: a mirror of server rows, the outbox, and small values.
abstract class LocalStore {
  Future<Map<String, Map<String, dynamic>>> rows(String domain);
  Future<void> putRows(String domain, Map<String, Map<String, dynamic>> rows);
  Future<void> deleteRows(String domain, Iterable<String> ids);

  /// Queue order (oldest first).
  Future<List<OutboxItem>> outbox();

  /// Insert or replace the queued edit of (domain, id), moving it to the end of the queue.
  Future<void> putOutbox(OutboxItem item);

  /// Remove items whose clientUpdatedAt still matches the sent one.
  Future<void> removeOutbox(Iterable<OutboxItem> sent);

  Future<String?> getValue(String key);
  Future<void> setValue(String key, String? value);

  /// Drop everything (sign-out).
  Future<void> clear();
  Future<void> close();
}

/// In-memory store (tests and web, where sqflite is unavailable).
class MemoryLocalStore implements LocalStore {
  final _rows = <String, Map<String, Map<String, dynamic>>>{};
  final _outbox = <OutboxItem>[];
  final _values = <String, String>{};

  @override
  Future<Map<String, Map<String, dynamic>>> rows(String domain) async => {...?_rows[domain]};
  @override
  Future<void> putRows(String domain, Map<String, Map<String, dynamic>> rows) async => (_rows[domain] ??= {}).addAll(rows);
  @override
  Future<void> deleteRows(String domain, Iterable<String> ids) async => _rows[domain]?.removeWhere((k, _) => ids.contains(k));
  @override
  Future<List<OutboxItem>> outbox() async => List.of(_outbox);
  @override
  Future<void> putOutbox(OutboxItem item) async {
    _outbox.removeWhere((o) => o.domain == item.domain && o.id == item.id);
    _outbox.add(item);
  }

  @override
  Future<void> removeOutbox(Iterable<OutboxItem> sent) async =>
      _outbox.removeWhere((o) => sent.any((s) => s.domain == o.domain && s.id == o.id && s.clientUpdatedAt == o.clientUpdatedAt));
  @override
  Future<String?> getValue(String key) async => _values[key];
  @override
  Future<void> setValue(String key, String? value) async => value == null ? _values.remove(key) : _values[key] = value;
  @override
  Future<void> clear() async {
    _rows.clear();
    _outbox.clear();
    _values.clear();
  }

  @override
  Future<void> close() async {}
}
