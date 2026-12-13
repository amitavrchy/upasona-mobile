import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'offline_files_io.dart' if (dart.library.js_interop) 'offline_files_web.dart' as impl;

/// Storage for downloaded PDFs (app documents dir on devices; memory on web).
abstract class OfflineFiles {
  Future<void> save(String id, Uint8List bytes);
  Future<Uint8List?> read(String id);
  Future<void> delete(String id);
}

class MemoryOfflineFiles implements OfflineFiles {
  final files = <String, Uint8List>{};
  @override
  Future<void> save(String id, Uint8List bytes) async => files[id] = bytes;
  @override
  Future<Uint8List?> read(String id) async => files[id];
  @override
  Future<void> delete(String id) async => files.remove(id);
}

final offlineFilesProvider = Provider<OfflineFiles>((ref) => impl.platformOfflineFiles());
