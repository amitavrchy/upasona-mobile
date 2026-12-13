import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upasona/core/audio/audio_engine.dart';
import 'package:upasona/core/audio/audio_handler.dart';
import 'package:upasona/core/audio/audio_providers.dart';
import 'package:upasona/core/audio/player_widgets.dart';
import 'package:upasona/l10n/app_localizations.dart';

class FakeEngine implements AudioEngine {
  final _playing = StreamController<bool>.broadcast();
  final _state = StreamController<EngineState>.broadcast();
  final _index = StreamController<int?>.broadcast();
  final _duration = StreamController<Duration?>.broadcast();
  final _position = StreamController<Duration>.broadcast();
  List<Uri> sources = [];
  @override
  bool playing = false;
  @override
  EngineState state = EngineState.idle;
  @override
  int? index;
  @override
  Duration position = Duration.zero;
  @override
  double speed = 1;
  bool loopOne = false, loopAll = false, shuffle = false;

  @override
  Stream<bool> get playingStream => _playing.stream;
  @override
  Stream<EngineState> get stateStream => _state.stream;
  @override
  Stream<int?> get indexStream => _index.stream;
  @override
  Stream<Duration?> get durationStream => _duration.stream;
  @override
  Stream<Duration> get positionStream => _position.stream;
  @override
  Duration get bufferedPosition => Duration.zero;

  void emitDuration(Duration d) => _duration.add(d);

  @override
  Future<void> load(List<Uri> s, {int index = 0, Duration? position}) async {
    sources = s;
    this.index = index;
    state = EngineState.ready;
    _state.add(state);
    _index.add(index);
  }

  @override
  Future<void> play() async => _playing.add(playing = true);
  @override
  Future<void> pause() async => _playing.add(playing = false);
  @override
  Future<void> stop() async {
    playing = false;
    state = EngineState.idle;
    _state.add(state);
  }

  @override
  Future<void> seek(Duration? p, {int? index}) async {
    position = p ?? Duration.zero;
    if (index != null) _index.add(this.index = index);
  }

  @override
  Future<void> setSpeed(double s) async => speed = s;
  @override
  Future<void> setLoop({required bool one, required bool all}) async => (loopOne = one, loopAll = all);
  @override
  Future<void> setShuffle(bool on) async => shuffle = on;
  @override
  Future<void> dispose() async {}
}

const tracks = [
  AudioTrack(id: 't1', url: 'https://cdn/a.mp3', title: 'Hare Krishna', artist: 'Kirtan', kind: AudioSourceKind.bhajan),
  AudioTrack(id: 't2', url: 'https://cdn/b.mp3', title: 'Gita 2.47', kind: AudioSourceKind.scripture),
];

Future<void> tick() => Future<void>.delayed(Duration.zero);

void main() {
  test('queue, transport, speed, repeat and stop', () async {
    final e = FakeEngine();
    final h = UpasonaAudioHandler(e);
    await h.playTracks(tracks, index: 1);
    await tick();
    expect(e.sources.length, 2);
    expect(h.mediaItem.value?.id, 't2');
    expect(h.playbackState.value.playing, isTrue);
    expect(h.playbackState.value.processingState, AudioProcessingState.ready);
    expect(h.mediaItem.value?.extras?['kind'], 'scripture');

    e.emitDuration(const Duration(minutes: 3));
    await tick();
    expect(h.mediaItem.value?.duration, const Duration(minutes: 3));
    expect(h.queue.value[1].duration, const Duration(minutes: 3));

    await h.skipToPrevious(); // at 0s: goes to the previous track
    await tick();
    expect(h.mediaItem.value?.id, 't1');
    e.position = const Duration(seconds: 10);
    await h.skipToPrevious(); // mid-track: restarts it
    expect(e.index, 0);
    expect(e.position, Duration.zero);
    await h.skipToNext();
    await tick();
    expect(h.mediaItem.value?.id, 't2');
    await h.skipToNext(); // end of queue: no-op
    expect(e.index, 1);

    await h.setSpeed(1.25);
    expect(h.playbackState.value.speed, 1.25);
    await h.setRepeatMode(AudioServiceRepeatMode.one);
    expect(e.loopOne, isTrue);
    await h.setShuffleMode(AudioServiceShuffleMode.all);
    expect(e.shuffle, isTrue);

    await h.pause();
    await tick();
    expect(h.playbackState.value.playing, isFalse);
    await h.stop();
    expect(h.mediaItem.value, isNull);
    expect(h.queue.value, isEmpty);
  });

  testWidgets('mini player shows the track and toggles playback', (tester) async {
    final e = FakeEngine();
    final h = UpasonaAudioHandler(e);
    await tester.pumpWidget(ProviderScope(
      overrides: [audioHandlerProvider.overrideWithValue(h)],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(bottomNavigationBar: MiniPlayer()),
      ),
    ));
    expect(find.text('Hare Krishna'), findsNothing);
    await tester.runAsync(() => h.playTracks(tracks));
    await tester.pump();
    await tester.pump();
    expect(find.text('Hare Krishna'), findsOneWidget);
    await tester.tap(find.byTooltip('Pause'));
    await tester.pump();
    await tester.pump();
    expect(e.playing, isFalse);
    expect(find.byTooltip('Play'), findsOneWidget);
  });

  test('duration format', () {
    expect(formatDuration(const Duration(seconds: 65)), '1:05');
    expect(formatDuration(const Duration(hours: 1, minutes: 2, seconds: 3)), '1:02:03');
  });
}
