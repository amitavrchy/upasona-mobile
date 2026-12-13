import 'dart:typed_data';

import 'audio_files.dart';

AudioFiles platformAudioFiles() => _NoAudioFiles();

/// Browsers stream only; the PWA has its own offline cache.
class _NoAudioFiles implements AudioFiles {
  @override
  bool get supported => false;
  @override
  Future<String> save(String id, Uint8List bytes) => throw UnsupportedError('offline audio');
  @override
  Future<String?> uri(String id) async => null;
  @override
  Future<void> delete(String id) async {}
}
