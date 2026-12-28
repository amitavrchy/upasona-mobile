import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'disk_media_cache.dart';
import 'media_cache.dart';
import 'response_cache.dart';
import 'sqlite_response_cache.dart';

// Both live in the system's cache folder: left out of phone backups, and removable by
// "clear cache" without touching the account or unsent changes.

Future<ResponseCache> openResponseCache() async {
  try {
    return await SqliteResponseCache.open(p.join((await getApplicationCacheDirectory()).path, 'saved_responses.db'));
  } catch (_) {
    return MemoryResponseCache();
  }
}

Future<MediaCache> openMediaCache() async {
  try {
    final c = DiskMediaCache(Directory(p.join((await getApplicationCacheDirectory()).path, 'saved_media')));
    unawaited(c.prune().catchError((_) {}));
    return c;
  } catch (_) {
    return MemoryMediaCache();
  }
}
