import 'dart:async';
import 'dart:convert';

import 'package:uuid/uuid.dart';

import '../api_client.dart';
import '../api_exception.dart';
import '../local/local_store.dart';

/// Snapshot of the engine for UI (pending badge, last sync, error).
class SyncStatus {
  const SyncStatus({this.pending = 0, this.syncing = false, this.lastSyncedAt, this.error});

  final int pending;
  final bool syncing;
  final DateTime? lastSyncedAt;
  final String? error;

  SyncStatus copyWith({int? pending, bool? syncing, DateTime? lastSyncedAt, String? Function()? error}) => SyncStatus(
        pending: pending ?? this.pending,
        syncing: syncing ?? this.syncing,
        lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
        error: error != null ? error() : this.error,
      );
}

/// Domains whose changes a sync produced; `remote` means a pull brought server data.
class SyncChange {
  const SyncChange(this.domains, {required this.remote});
  final List<String> domains;
  final bool remote;
}

/// Domain → key field when rows have no `id`.
const _idField = {'scripture_reads': 'verseId', 'upasona_settings': 'userId'};

String? _idOf(String domain, Map<String, dynamic> row) {
  final v = row[_idField[domain] ?? 'id'];
  return v is String ? v : null;
}

/// Offline-first sync with GET/POST /sync, mirroring the web client:
/// edits go to a persistent outbox and are pushed in batches under an Idempotency-Key that is
/// stored with the batch (a retry after a crash never applies twice); pulls are incremental from
/// the server clock and merged last-write-wins, never overwriting a newer unsent local edit.
class SyncEngine {
  SyncEngine({required this.store, required this.api, this.pushSize = 200, this.domains, String Function()? newKey, DateTime Function()? now})
      : _newKey = newKey ?? (() => const Uuid().v4()),
        _now = now ?? DateTime.now;

  final LocalStore store;
  final ApiClient api;
  final int pushSize;
  final List<String>? domains;
  final String Function() _newKey;
  final DateTime Function() _now;

  static const _kBatch = 'sync.batch', _kCursor = 'sync.cursor', _kLast = 'sync.last', _kRejected = 'sync.rejected';

  final _changes = StreamController<SyncChange>.broadcast();
  final _statusCtl = StreamController<SyncStatus>.broadcast();
  SyncStatus _status = const SyncStatus();
  Future<void>? _running;
  bool _again = false;
  Future<void> _chain = Future.value();

  Stream<SyncChange> get changes => _changes.stream;
  Stream<SyncStatus> get statusStream => _statusCtl.stream;
  SyncStatus get status => _status;

  void _set(SyncStatus s) {
    _status = s;
    if (!_statusCtl.isClosed) _statusCtl.add(s);
  }

  /// Serialise read-modify-write on the store.
  Future<T> _locked<T>(Future<T> Function() fn) {
    final run = _chain.then((_) => fn());
    _chain = run.then((_) {}, onError: (_) {});
    return run;
  }

  Future<void> init() async {
    final last = await store.getValue(_kLast);
    _set(_status.copyWith(pending: (await store.outbox()).length, lastSyncedAt: last == null ? null : DateTime.tryParse(last)));
  }

  /// Queue an edit (works offline). Missing `id` gets a uuid; `clientUpdatedAt` defaults to now.
  Future<Map<String, dynamic>> enqueue(String domain, Map<String, dynamic> record) async {
    final full = <String, dynamic>{...record, 'clientUpdatedAt': record['clientUpdatedAt'] ?? _now().toUtc().toIso8601String()};
    if (!_idField.containsKey(domain)) full['id'] ??= const Uuid().v4();
    final id = _idOf(domain, full);
    if (id == null) throw ArgumentError('record has no key for $domain');
    final pending = await _locked(() async {
      final existing = (await store.outbox()).where((o) => o.domain == domain && o.id == id).firstOrNull;
      // An older edit never replaces a newer queued one.
      if (existing == null || existing.clientUpdatedAt.compareTo(full['clientUpdatedAt'] as String) <= 0) {
        await store.putOutbox(OutboxItem(domain: domain, id: id, record: full));
      }
      return (await store.outbox()).length;
    });
    _set(_status.copyWith(pending: pending));
    _changes.add(SyncChange([domain], remote: false));
    return full;
  }

  /// Queue a deletion.
  Future<void> remove(String domain, String id) => enqueue(domain, {_idField[domain] ?? 'id': id, 'id': id, 'deleted': true});

  /// Local view of a domain: server mirror overlaid with unsent edits.
  Future<List<Map<String, dynamic>>> records(String domain) async {
    final rows = await store.rows(domain);
    for (final o in await store.outbox()) {
      if (o.domain != domain) continue;
      if (o.deleted) {
        rows.remove(o.id);
      } else {
        rows[o.id] = {...?rows[o.id], ...o.record};
      }
    }
    return rows.values.toList();
  }

  /// Push everything queued, then pull. Concurrent calls share the run and schedule one more.
  Future<void> sync() {
    if (_running != null) {
      _again = true;
      return _running!;
    }
    final run = () async {
      do {
        _again = false;
        await _run();
      } while (_again);
    }();
    _running = run.whenComplete(() => _running = null);
    return _running!;
  }

  Future<void> _run() async {
    _set(_status.copyWith(syncing: true, error: () => null));
    try {
      await _pushAll();
      await pull();
      final now = _now();
      await store.setValue(_kLast, now.toUtc().toIso8601String());
      _set(_status.copyWith(lastSyncedAt: now));
    } on ApiException catch (e) {
      _set(_status.copyWith(error: () => e.message));
      // Offline or signed out: keep the queue and try again later.
      if (!e.isNetwork && !e.isAuth) rethrow;
    } finally {
      _set(_status.copyWith(syncing: false, pending: (await store.outbox()).length));
    }
  }

  Future<void> _pushAll() async {
    for (var guard = 0; guard < 50; guard++) {
      // Reuse an unfinished batch (and its key) before taking a new one.
      var batch = await _loadBatch();
      if (batch == null) {
        final items = (await store.outbox()).take(pushSize).toList();
        if (items.isEmpty) return;
        batch = (key: _newKey(), items: items);
        await _saveBatch(batch);
      }
      final changes = <String, List<Map<String, dynamic>>>{};
      for (final i in batch.items) {
        (changes[i.domain] ??= []).add(i.record);
      }
      Map<String, dynamic> result;
      try {
        result = await api.post<Map<String, dynamic>>('/sync', body: {'changes': changes}, idempotencyKey: batch.key);
      } on ApiException catch (e) {
        // A whole-batch 4xx will never succeed: park it instead of retrying forever.
        if (e.statusCode >= 400 && e.statusCode < 500 && !e.isAuth && !e.isRateLimited && !e.isConflict) {
          await _reject(batch.items.map((i) => {'domain': i.domain, 'id': i.id, 'reason': e.message}));
          await _finish(batch.items);
          continue;
        }
        rethrow;
      }
      await _finish(batch.items);
      final rejected = [
        for (final MapEntry(:key, :value) in result.entries)
          if (value is Map && value['rejected'] is List)
            for (final r in value['rejected'] as List) {'domain': key, ...(r as Map).cast<String, dynamic>()},
      ];
      if (rejected.isNotEmpty) await _reject(rejected);
      _set(_status.copyWith(pending: (await store.outbox()).length));
    }
  }

  Future<void> _finish(List<OutboxItem> sent) => _locked(() async {
        await store.removeOutbox(sent);
        await store.setValue(_kBatch, null);
      });

  Future<void> _reject(Iterable<Map<String, dynamic>> items) async {
    final at = _now().toUtc().toIso8601String();
    final prior = (jsonDecode(await store.getValue(_kRejected) ?? '[]') as List).cast<Object?>();
    final next = [...prior, for (final i in items) {...i, 'at': at}];
    await store.setValue(_kRejected, jsonEncode(next.length > 100 ? next.sublist(next.length - 100) : next));
  }

  /// Recent rejected edits (for support/debug screens).
  Future<List<Map<String, dynamic>>> rejected() async =>
      (jsonDecode(await store.getValue(_kRejected) ?? '[]') as List).map((e) => (e as Map).cast<String, dynamic>()).toList();

  Future<({String key, List<OutboxItem> items})?> _loadBatch() async {
    final raw = await store.getValue(_kBatch);
    if (raw == null) return null;
    final j = jsonDecode(raw) as Map<String, dynamic>;
    return (
      key: j['key'] as String,
      items: [
        for (final i in j['items'] as List)
          OutboxItem(domain: i['domain'] as String, id: i['id'] as String, record: (i['record'] as Map).cast<String, dynamic>()),
      ],
    );
  }

  Future<void> _saveBatch(({String key, List<OutboxItem> items}) b) => store.setValue(
        _kBatch,
        jsonEncode({
          'key': b.key,
          'items': [for (final i in b.items) {'domain': i.domain, 'id': i.id, 'record': i.record}],
        }),
      );

  /// Incremental pull merged into the mirror. Returns the domains that changed.
  Future<List<String>> pull() async {
    final since = await store.getValue(_kCursor);
    final res = await api.get<Map<String, dynamic>>('/sync', query: {'since': since, 'domains': domains?.join(',')});
    final changed = await _locked(() async {
      final changed = <String>[];
      final changes = (res['changes'] as Map?)?.cast<String, dynamic>() ?? {};
      for (final MapEntry(key: domain, :value) in changes.entries) {
        final upserts = ((value as Map)['upserts'] as List? ?? []).map((e) => (e as Map).cast<String, dynamic>()).toList();
        final deletes = (value['deletes'] as List? ?? []).cast<String>();
        if (upserts.isEmpty && deletes.isEmpty) continue;
        final rows = <String, Map<String, dynamic>>{};
        for (final r in upserts) {
          final id = _idOf(domain, r);
          if (id != null) rows[id] = r;
        }
        await store.putRows(domain, rows);
        await store.deleteRows(domain, deletes);
        changed.add(domain);
      }
      await store.setValue(_kCursor, res['serverTime'] as String?);
      return changed;
    });
    if (changed.isNotEmpty) _changes.add(SyncChange(changed, remote: true));
    return changed;
  }

  /// Forget everything (sign-out). Unsent edits of that account are dropped.
  Future<void> reset() async {
    await _locked(store.clear);
    _set(const SyncStatus());
  }

  Future<void> dispose() async {
    await _changes.close();
    await _statusCtl.close();
  }
}
