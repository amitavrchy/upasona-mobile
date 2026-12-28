import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';

import 'response_cache.dart';

/// Saved answers in SQLite, gzipped (Bengali and Devanagari JSON shrinks to a fraction, and
/// Android cannot read a row over 2 MB back).
class SqliteResponseCache extends ResponseCache {
  SqliteResponseCache._(this._db, this._now);
  final Database _db;
  final DateTime Function() _now;

  static const maxAge = Duration(days: 90);
  static const maxTotalBytes = 60 * 1024 * 1024;
  static const _maxEntryBytes = 1500 * 1024;

  static Future<SqliteResponseCache> open(String path, {DatabaseFactory? factory, DateTime Function() now = DateTime.now, int maxBytes = maxTotalBytes}) async {
    final db = await (factory ?? databaseFactory).openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute('CREATE TABLE responses (key TEXT PRIMARY KEY, at INTEGER NOT NULL, size INTEGER NOT NULL, body BLOB NOT NULL)');
          await db.execute('CREATE INDEX responses_at ON responses (at)');
        },
      ),
    );
    final c = SqliteResponseCache._(db, now);
    await c._prune(maxBytes);
    return c;
  }

  /// Drop what is too old, then the oldest until the rest fits.
  Future<void> _prune(int maxBytes) async {
    await _db.delete('responses', where: 'at < ?', whereArgs: [_now().subtract(maxAge).millisecondsSinceEpoch]);
    var total = Sqflite.firstIntValue(await _db.rawQuery('SELECT SUM(size) FROM responses')) ?? 0;
    if (total <= maxBytes) return;
    for (final r in await _db.query('responses', columns: ['key', 'size'], orderBy: 'at')) {
      if (total <= maxBytes) break;
      await remove(r['key']! as String);
      total -= r['size']! as int;
    }
  }

  @override
  Future<SavedResponse?> read(String key) async {
    try {
      final r = await _db.query('responses', where: 'key = ?', whereArgs: [key]);
      if (r.isEmpty) return null;
      final json = utf8.decode(gzip.decode(r.first['body']! as Uint8List));
      return (data: jsonDecode(json), at: DateTime.fromMillisecondsSinceEpoch(r.first['at']! as int));
    } catch (_) {
      return null; // unreadable: as if it was never saved
    }
  }

  @override
  Future<void> write(String key, Object? data, {required int generation}) async {
    if (generation != this.generation) return;
    final body = Uint8List.fromList(gzip.encode(utf8.encode(jsonEncode(data))));
    if (body.length > _maxEntryBytes) return remove(key);
    await _db.insert('responses', {'key': key, 'at': _now().millisecondsSinceEpoch, 'size': body.length, 'body': body}, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> remove(String key) => _db.delete('responses', where: 'key = ?', whereArgs: [key]);
  @override
  Future<void> wipe() => _db.delete('responses');

  Future<void> close() => _db.close();
}
