import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import 'local_store.dart';

/// SQLite-backed [LocalStore] (Android/iOS; tests use the ffi factory).
class SqliteLocalStore implements LocalStore {
  SqliteLocalStore._(this._db);
  final Database _db;

  static Future<SqliteLocalStore> open(String path, {DatabaseFactory? factory}) async {
    final db = await (factory ?? databaseFactory).openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute('CREATE TABLE mirror (domain TEXT NOT NULL, id TEXT NOT NULL, data TEXT NOT NULL, PRIMARY KEY (domain, id))');
          await db.execute(
              'CREATE TABLE outbox (seq INTEGER PRIMARY KEY AUTOINCREMENT, domain TEXT NOT NULL, id TEXT NOT NULL, updated_at TEXT NOT NULL, data TEXT NOT NULL, UNIQUE (domain, id))');
          await db.execute('CREATE TABLE kv (key TEXT PRIMARY KEY, value TEXT NOT NULL)');
        },
      ),
    );
    return SqliteLocalStore._(db);
  }

  static Map<String, dynamic> _decode(Object? s) => (jsonDecode(s! as String) as Map).cast<String, dynamic>();

  @override
  Future<Map<String, Map<String, dynamic>>> rows(String domain) async {
    final r = await _db.query('mirror', columns: ['id', 'data'], where: 'domain = ?', whereArgs: [domain]);
    return {for (final x in r) x['id']! as String: _decode(x['data'])};
  }

  @override
  Future<void> putRows(String domain, Map<String, Map<String, dynamic>> rows) => _db.transaction((tx) async {
        final b = tx.batch();
        for (final e in rows.entries) {
          b.insert('mirror', {'domain': domain, 'id': e.key, 'data': jsonEncode(e.value)}, conflictAlgorithm: ConflictAlgorithm.replace);
        }
        await b.commit(noResult: true);
      });

  @override
  Future<void> deleteRows(String domain, Iterable<String> ids) => _db.transaction((tx) async {
        final b = tx.batch();
        for (final id in ids) {
          b.delete('mirror', where: 'domain = ? AND id = ?', whereArgs: [domain, id]);
        }
        await b.commit(noResult: true);
      });

  @override
  Future<List<OutboxItem>> outbox() async {
    final r = await _db.query('outbox', orderBy: 'seq');
    return [for (final x in r) OutboxItem(domain: x['domain']! as String, id: x['id']! as String, record: _decode(x['data']))];
  }

  @override
  Future<void> putOutbox(OutboxItem item) => _db.transaction((tx) async {
        await tx.delete('outbox', where: 'domain = ? AND id = ?', whereArgs: [item.domain, item.id]);
        await tx.insert('outbox', {'domain': item.domain, 'id': item.id, 'updated_at': item.clientUpdatedAt, 'data': jsonEncode(item.record)});
      });

  @override
  Future<void> removeOutbox(Iterable<OutboxItem> sent) => _db.transaction((tx) async {
        final b = tx.batch();
        for (final s in sent) {
          b.delete('outbox', where: 'domain = ? AND id = ? AND updated_at = ?', whereArgs: [s.domain, s.id, s.clientUpdatedAt]);
        }
        await b.commit(noResult: true);
      });

  @override
  Future<String?> getValue(String key) async {
    final r = await _db.query('kv', columns: ['value'], where: 'key = ?', whereArgs: [key]);
    return r.isEmpty ? null : r.first['value'] as String?;
  }

  @override
  Future<void> setValue(String key, String? value) => value == null
      ? _db.delete('kv', where: 'key = ?', whereArgs: [key])
      : _db.insert('kv', {'key': key, 'value': value}, conflictAlgorithm: ConflictAlgorithm.replace);

  @override
  Future<void> clear() => _db.transaction((tx) async {
        await tx.delete('mirror');
        await tx.delete('outbox');
        await tx.delete('kv');
      });

  @override
  Future<void> close() => _db.close();
}
