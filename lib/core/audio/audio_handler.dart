import 'dart:async';

import 'package:audio_service/audio_service.dart';

import 'audio_engine.dart';

/// Where a track comes from (lets screens tell "their" audio apart in the shared player).
enum AudioSourceKind { upasona, bhajan, scripture, other }

/// One playable track.
class AudioTrack {
  const AudioTrack({required this.id, required this.url, required this.title, this.artist, this.artUrl, this.duration, this.kind = AudioSourceKind.other});
  final String id;
  final String url;
  final String title;
  final String? artist;
  final String? artUrl;
  final Duration? duration;
  final AudioSourceKind kind;

  MediaItem toMediaItem() => MediaItem(
        id: id,
        title: title,
        artist: artist,
        artUri: artUrl == null ? null : Uri.tryParse(artUrl!),
        duration: duration,
        extras: {'url': url, 'kind': kind.name},
      );
}

/// The single app-wide player: lock-screen / notification controls via audio_service,
/// playback via an [AudioEngine]. Upasona, bhajan and scripture audio all go through it.
class UpasonaAudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  UpasonaAudioHandler(this.engine) {
    _subs
      ..add(engine.playingStream.listen((_) => _broadcast()))
      ..add(engine.stateStream.listen((_) => _broadcast()))
      ..add(engine.indexStream.listen((i) {
        final q = queue.value;
        if (i != null && i >= 0 && i < q.length) mediaItem.add(q[i]);
        _broadcast();
      }))
      ..add(engine.durationStream.listen((d) {
        final item = mediaItem.value;
        if (d != null && item != null && item.duration != d) {
          final updated = item.copyWith(duration: d);
          mediaItem.add(updated);
          final q = [...queue.value];
          final i = engine.index;
          if (i != null && i < q.length) queue.add(q..[i] = updated);
        }
      }));
  }

  final AudioEngine engine;
  final _subs = <StreamSubscription<Object?>>[];

  /// Replace the queue and start at [index].
  Future<void> playTracks(List<AudioTrack> tracks, {int index = 0, Duration? position, bool autoplay = true}) async {
    if (tracks.isEmpty) return;
    final items = [for (final t in tracks) t.toMediaItem()];
    queue.add(items);
    mediaItem.add(items[index]);
    await engine.load([for (final t in tracks) Uri.parse(t.url)], index: index, position: position);
    if (autoplay) await play();
  }

  @override
  Future<void> play() => engine.play();
  @override
  Future<void> pause() => engine.pause();
  @override
  Future<void> seek(Duration position) => engine.seek(position);
  @override
  Future<void> skipToQueueItem(int index) async {
    if (index < 0 || index >= queue.value.length) return;
    await engine.seek(Duration.zero, index: index);
  }

  @override
  Future<void> skipToNext() async {
    final i = engine.index;
    if (i != null && i + 1 < queue.value.length) await skipToQueueItem(i + 1);
  }

  @override
  Future<void> skipToPrevious() async {
    final i = engine.index;
    // Restart the track if we're a few seconds in, like most players.
    if (i == null || engine.position > const Duration(seconds: 3) || i == 0) {
      await engine.seek(Duration.zero);
    } else {
      await skipToQueueItem(i - 1);
    }
  }

  @override
  Future<void> setSpeed(double speed) async {
    await engine.setSpeed(speed);
    _broadcast();
  }

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async {
    await engine.setLoop(one: repeatMode == AudioServiceRepeatMode.one, all: repeatMode == AudioServiceRepeatMode.all || repeatMode == AudioServiceRepeatMode.group);
    playbackState.add(playbackState.value.copyWith(repeatMode: repeatMode));
  }

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    await engine.setShuffle(shuffleMode != AudioServiceShuffleMode.none);
    playbackState.add(playbackState.value.copyWith(shuffleMode: shuffleMode));
  }

  @override
  Future<void> stop() async {
    await engine.stop();
    mediaItem.add(null);
    queue.add(const []);
    _broadcast();
    await super.stop();
  }

  void _broadcast() {
    final playing = engine.playing;
    playbackState.add(playbackState.value.copyWith(
      controls: [MediaControl.skipToPrevious, playing ? MediaControl.pause : MediaControl.play, MediaControl.stop, MediaControl.skipToNext],
      systemActions: const {MediaAction.seek, MediaAction.seekForward, MediaAction.seekBackward},
      androidCompactActionIndices: const [0, 1, 3],
      processingState: switch (engine.state) {
        EngineState.idle => AudioProcessingState.idle,
        EngineState.loading => AudioProcessingState.loading,
        EngineState.buffering => AudioProcessingState.buffering,
        EngineState.ready => AudioProcessingState.ready,
        EngineState.completed => AudioProcessingState.completed,
      },
      playing: playing,
      updatePosition: engine.position,
      bufferedPosition: engine.bufferedPosition,
      speed: engine.speed,
      queueIndex: engine.index,
    ));
  }

  Future<void> dispose() async {
    for (final s in _subs) {
      await s.cancel();
    }
    await engine.dispose();
  }
}
