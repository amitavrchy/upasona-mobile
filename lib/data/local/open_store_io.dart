import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'local_store.dart';
import 'sqlite_store.dart';

/// The device database (falls back to memory if SQLite cannot open).
Future<LocalStore> openLocalStore() async {
  try {
    return await SqliteLocalStore.open(p.join(await getDatabasesPath(), 'upasona.db'));
  } catch (_) {
    return MemoryLocalStore();
  }
}
