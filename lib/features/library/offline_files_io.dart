import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import 'offline_files.dart';

OfflineFiles platformOfflineFiles() => _DiskOfflineFiles();

class _DiskOfflineFiles implements OfflineFiles {
  Future<File> _file(String id) async {
    final dir = Directory('${(await getApplicationDocumentsDirectory()).path}/library');
    if (!dir.existsSync()) await dir.create(recursive: true);
    return File('${dir.path}/${id.replaceAll(RegExp(r'[^\w-]'), '')}.pdf');
  }

  @override
  Future<void> save(String id, Uint8List bytes) async => (await _file(id)).writeAsBytes(bytes, flush: true);

  @override
  Future<Uint8List?> read(String id) async {
    final f = await _file(id);
    return f.existsSync() ? f.readAsBytes() : null;
  }

  @override
  Future<void> delete(String id) async {
    final f = await _file(id);
    if (f.existsSync()) await f.delete();
  }
}
