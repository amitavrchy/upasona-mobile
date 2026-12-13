import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'audio_engine.dart';
import 'audio_handler.dart';

/// Registers the handler with the OS media session (background playback, lock screen).
/// Falls back to an in-app handler if the platform service is unavailable.
Future<UpasonaAudioHandler> initAudio() async {
  try {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
  } catch (e) {
    debugPrint('audio session: $e');
  }
  try {
    return await AudioService.init(
      builder: () => UpasonaAudioHandler(JustAudioEngine()),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.upasona.audio',
        androidNotificationChannelName: 'Playback',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
      ),
    );
  } catch (e) {
    debugPrint('audio service unavailable, playing in-app only: $e');
    return UpasonaAudioHandler(JustAudioEngine());
  }
}

/// main() overrides this with the result of [initAudio]; created lazily otherwise.
final audioHandlerProvider = Provider<UpasonaAudioHandler>((ref) {
  final h = UpasonaAudioHandler(JustAudioEngine());
  ref.onDispose(h.dispose);
  return h;
});

final nowPlayingProvider = StreamProvider<MediaItem?>((ref) => ref.watch(audioHandlerProvider).mediaItem);
final playbackStateProvider = StreamProvider<PlaybackState>((ref) => ref.watch(audioHandlerProvider).playbackState);
final positionProvider = StreamProvider<Duration>((ref) => ref.watch(audioHandlerProvider).engine.positionStream);
