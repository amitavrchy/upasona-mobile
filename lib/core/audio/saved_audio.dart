import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

import '../../data/cache/media_cache.dart';
import 'audio_handler.dart';

typedef Read = T Function<T>(ProviderListenable<T> provider);

/// Saves an audio file unless it already is; a failure only means it is streamed again.
Future<void> saveAudio(Read read, String url) async {
  if (!url.startsWith('http')) return;
  final cache = read(mediaCacheProvider);
  if (await cache.file(url) != null) return;
  try {
    await cache.write(url, await read(mediaFetcherProvider)(url));
  } catch (_) {
    // Offline or no space.
  }
}

/// Plays saved files instead of streaming, and saves what is played for the next time.
/// Bhajans are left out: they have their own download button, which follows each track's permission.
class SavedAudio {
  SavedAudio(this.read);
  final Read read;
  Future<void> _queue = Future.value();

  Future<Uri> source(AudioTrack t) async => (t.kind == AudioSourceKind.bhajan ? null : await read(mediaCacheProvider).file(t.url)) ?? Uri.parse(t.url);

  void played(List<AudioTrack> tracks) {
    for (final t in tracks) {
      if (t.kind != AudioSourceKind.bhajan) _queue = _queue.then((_) => saveAudio(read, t.url));
    }
  }
}
