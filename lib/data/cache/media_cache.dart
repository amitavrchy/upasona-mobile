import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Pictures, books and audio already seen or heard, kept on the phone so they open again
/// without internet (and without using data twice). Uploaded files never change under the same
/// address, so a saved file is always used first.
abstract class MediaCache {
  Future<Uint8List?> read(String url);
  Future<void> write(String url, List<int> bytes);

  /// The saved file, for players that need one; null when it is not saved.
  Future<Uri?> file(String url);
  Future<void> clear();
}

final _signed = RegExp(r'[?&](x-amz-|x-goog-|signature|expires|token|sig)', caseSensitive: false);

/// The address without a short-lived signature: the same file under a new link is the same file.
String mediaKey(String url) {
  final q = url.indexOf('?');
  return q > 0 && _signed.hasMatch(url) ? url.substring(0, q) : url;
}

class MemoryMediaCache implements MediaCache {
  final files = <String, Uint8List>{};
  @override
  Future<Uint8List?> read(String url) async => files[mediaKey(url)];
  @override
  Future<void> write(String url, List<int> bytes) async => files[mediaKey(url)] = Uint8List.fromList(bytes);
  @override
  Future<Uri?> file(String url) async => files.containsKey(mediaKey(url)) ? Uri.parse('file:///saved/${Uri.parse(mediaKey(url)).pathSegments.last}') : null;
  @override
  Future<void> clear() async => files.clear();
}

/// main() overrides this with the files on disk.
final mediaCacheProvider = Provider<MediaCache>((ref) => MemoryMediaCache());

typedef MediaFetcher = Future<Uint8List> Function(String url);

/// Downloads a file from its (signed, absolute) address.
final mediaFetcherProvider = Provider<MediaFetcher>((ref) => (url) async {
      final r = await Dio().get<List<int>>(url, options: Options(responseType: ResponseType.bytes));
      return Uint8List.fromList(r.data ?? const []);
    });

/// The saved bytes of [url], or its bytes from the network, which are then saved.
Future<Uint8List> loadMedia(MediaCache cache, MediaFetcher fetch, String url) async {
  final saved = await cache.read(url);
  if (saved != null && saved.isNotEmpty) return saved;
  final bytes = await fetch(url);
  if (bytes.isNotEmpty) await cache.write(url, bytes).catchError((_) {});
  return bytes;
}
