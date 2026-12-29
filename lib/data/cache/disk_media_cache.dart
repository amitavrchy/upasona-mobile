import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'media_cache.dart';

/// Saved files in one folder, the least recently used dropped when it grows past [maxBytes].
class DiskMediaCache implements MediaCache {
  DiskMediaCache(this.dir, {this.maxBytes = 400 * 1024 * 1024});
  final Directory dir;
  final int maxBytes;

  File _file(String url) {
    final key = mediaKey(url);
    // Players tell the format by the extension.
    final ext = RegExp(r'\.([A-Za-z0-9]{2,5})$').firstMatch(Uri.tryParse(key)?.path ?? '')?.group(1);
    return File('${dir.path}/${sha1.convert(utf8.encode(key))}${ext == null ? '' : '.${ext.toLowerCase()}'}');
  }

  Future<File?> _saved(String url) async {
    final f = _file(url);
    if (!await f.exists()) return null;
    try {
      await f.setLastModified(DateTime.now());
    } on FileSystemException {
      // Only the order of removal depends on it.
    }
    return f;
  }

  @override
  Future<Uint8List?> read(String url) async {
    try {
      return await (await _saved(url))?.readAsBytes();
    } on FileSystemException {
      return null;
    }
  }

  @override
  Future<void> write(String url, List<int> bytes) async {
    if (bytes.length > maxBytes ~/ 4) return;
    await dir.create(recursive: true);
    final f = _file(url);
    // A file cut short by the app closing must never look complete.
    final part = File('${f.path}.${DateTime.now().microsecondsSinceEpoch}.part');
    await part.writeAsBytes(bytes, flush: true);
    await part.rename(f.path);
  }

  @override
  Future<Uri?> file(String url) async {
    final f = await _saved(url);
    return f == null ? null : Uri.file(f.path);
  }

  @override
  Future<void> clear() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  }

  Future<void> prune() async {
    if (!await dir.exists()) return;
    final files = <(File, FileStat)>[];
    await for (final e in dir.list()) {
      if (e is! File) continue;
      if (e.path.endsWith('.part')) {
        await e.delete();
      } else {
        files.add((e, await e.stat()));
      }
    }
    var total = files.fold(0, (n, f) => n + f.$2.size);
    files.sort((a, b) => a.$2.modified.compareTo(b.$2.modified));
    for (final (f, s) in files) {
      if (total <= maxBytes) break;
      await f.delete();
      total -= s.size;
    }
  }
}
