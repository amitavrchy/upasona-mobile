import 'dart:async';

import 'package:just_audio/just_audio.dart';

/// Engine state the handler needs (a seam so the handler is testable without a platform player).
enum EngineState { idle, loading, buffering, ready, completed }

/// What plays the audio. [JustAudioEngine] in the app; a fake in tests.
abstract class AudioEngine {
  Stream<bool> get playingStream;
  Stream<EngineState> get stateStream;
  Stream<int?> get indexStream;
  Stream<Duration?> get durationStream;
  Stream<Duration> get positionStream;
  Duration get position;
  Duration get bufferedPosition;
  bool get playing;
  EngineState get state;
  int? get index;
  double get speed;

  Future<void> load(List<Uri> sources, {int index = 0, Duration? position});
  Future<void> play();
  Future<void> pause();
  Future<void> stop();
  Future<void> seek(Duration? position, {int? index});
  Future<void> setSpeed(double speed);
  Future<void> setLoop({required bool one, required bool all});
  Future<void> setShuffle(bool on);
  Future<void> dispose();
}

class JustAudioEngine implements AudioEngine {
  final _p = AudioPlayer();

  static EngineState _map(ProcessingState s) => switch (s) {
        ProcessingState.idle => EngineState.idle,
        ProcessingState.loading => EngineState.loading,
        ProcessingState.buffering => EngineState.buffering,
        ProcessingState.ready => EngineState.ready,
        ProcessingState.completed => EngineState.completed,
      };

  @override
  Stream<bool> get playingStream => _p.playingStream;
  @override
  Stream<EngineState> get stateStream => _p.processingStateStream.map(_map);
  @override
  Stream<int?> get indexStream => _p.currentIndexStream;
  @override
  Stream<Duration?> get durationStream => _p.durationStream;
  @override
  Stream<Duration> get positionStream => _p.positionStream;
  @override
  Duration get position => _p.position;
  @override
  Duration get bufferedPosition => _p.bufferedPosition;
  @override
  bool get playing => _p.playing;
  @override
  EngineState get state => _map(_p.processingState);
  @override
  int? get index => _p.currentIndex;
  @override
  double get speed => _p.speed;

  @override
  Future<void> load(List<Uri> sources, {int index = 0, Duration? position}) =>
      _p.setAudioSources([for (final s in sources) AudioSource.uri(s)], initialIndex: index, initialPosition: position);
  @override
  Future<void> play() => _p.play();
  @override
  Future<void> pause() => _p.pause();
  @override
  Future<void> stop() => _p.stop();
  @override
  Future<void> seek(Duration? position, {int? index}) => _p.seek(position, index: index);
  @override
  Future<void> setSpeed(double speed) => _p.setSpeed(speed);
  @override
  Future<void> setLoop({required bool one, required bool all}) => _p.setLoopMode(one ? LoopMode.one : (all ? LoopMode.all : LoopMode.off));
  @override
  Future<void> setShuffle(bool on) => _p.setShuffleModeEnabled(on);
  @override
  Future<void> dispose() => _p.dispose();
}
