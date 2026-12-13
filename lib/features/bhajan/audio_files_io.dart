import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import 'audio_files.dart';

AudioFiles platformAudioFiles() => _DiskAudioFiles();

class _DiskAudioFiles implements AudioFiles {
  Future<File> _file(String id) async {
    final dir = Directory('${(await getApplicationDocumentsDirectory()).path}/audio');
    if (!dir.existsSync()) await dir.create(recursive: true);
    return File('${dir.path}/${id.replaceAll(RegExp(r'[^\w-]'), '')}.mp3');
  }

  @override
  bool get supported => true;

  @override
  Future<String> save(String id, Uint8List bytes) async {
    final f = await (await _file(id)).writeAsBytes(bytes, flush: true);
    return Uri.file(f.path).toString();
  }

  @override
  Future<String?> uri(String id) async {
    final f = await _file(id);
    return f.existsSync() ? Uri.file(f.path).toString() : null;
  }

  @override
  Future<void> delete(String id) async {
    final f = await _file(id);
    if (f.existsSync()) await f.delete();
  }
}
