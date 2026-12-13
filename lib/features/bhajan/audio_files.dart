import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'audio_files_io.dart' if (dart.library.js_interop) 'audio_files_web.dart' as impl;

/// Downloaded bhajan files. [save] returns a playable URI; null [supported] hides downloads (web).
abstract class AudioFiles {
  bool get supported;
  Future<String> save(String id, Uint8List bytes);
  Future<String?> uri(String id);
  Future<void> delete(String id);
}

class MemoryAudioFiles implements AudioFiles {
  final files = <String, Uint8List>{};
  @override
  bool get supported => true;
  @override
  Future<String> save(String id, Uint8List bytes) async {
    files[id] = bytes;
    return 'file:///offline/$id.mp3';
  }

  @override
  Future<String?> uri(String id) async => files.containsKey(id) ? 'file:///offline/$id.mp3' : null;
  @override
  Future<void> delete(String id) async => files.remove(id);
}

final audioFilesProvider = Provider<AudioFiles>((ref) => impl.platformAudioFiles());
