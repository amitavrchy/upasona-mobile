import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';

/// Device voices for each app language. Sanskrit (Devanagari) is read with a Hindi voice.
String ttsLocale(String lang) => switch (lang) {
      'bn' => 'bn-IN',
      'hi' || 'sa' => 'hi-IN',
      _ => 'en-US',
    };

/// Text-to-speech through the platform's own voices.
abstract class Speaker {
  /// Id of what is being read (null when silent).
  ValueListenable<String?> get speaking;
  Future<void> speak(String id, String text, String lang);
  Future<void> stop();
}

class PlatformSpeaker implements Speaker {
  PlatformSpeaker() {
    _tts
      ..setCompletionHandler(_done)
      ..setCancelHandler(_done)
      ..setErrorHandler((_) => _done());
  }
  final _tts = FlutterTts();
  final _speaking = ValueNotifier<String?>(null);

  void _done() => _speaking.value = null;

  @override
  ValueListenable<String?> get speaking => _speaking;

  @override
  Future<void> speak(String id, String text, String lang) async {
    try {
      await _tts.stop();
      final locale = ttsLocale(lang);
      // Fall back to the default voice when this phone has none for the language.
      if (await _tts.isLanguageAvailable(locale) == true) await _tts.setLanguage(locale);
      await _tts.setSpeechRate(0.45);
      _speaking.value = id;
      await _tts.speak(text);
    } catch (e) {
      debugPrint('tts: $e');
      _done();
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
    _done();
  }
}

/// Test double: records what was read.
class MemorySpeaker implements Speaker {
  final spoken = <(String, String)>[];
  final _speaking = ValueNotifier<String?>(null);
  @override
  ValueListenable<String?> get speaking => _speaking;
  @override
  Future<void> speak(String id, String text, String lang) async {
    spoken.add((text, lang));
    _speaking.value = id;
  }

  @override
  Future<void> stop() async => _speaking.value = null;
}

final speakerProvider = Provider<Speaker>((ref) {
  final s = PlatformSpeaker();
  ref.onDispose(s.stop);
  return s;
});

/// Read aloud / stop. [text] is read in [lang]; [id] tells this button's text apart from others.
class SpeakButton extends ConsumerWidget {
  const SpeakButton({super.key, required this.id, required this.text, required this.lang});
  final String id;
  final String text;
  final String lang;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final speaker = ref.watch(speakerProvider);
    return ValueListenableBuilder<String?>(
      valueListenable: speaker.speaking,
      builder: (context, now, _) {
        final on = now == id;
        return IconButton(
          key: Key('tts-$id'),
          tooltip: on ? l.stopReading : l.readAloud,
          icon: Icon(on ? Icons.stop_circle_outlined : Icons.record_voice_over_outlined),
          onPressed: text.trim().isEmpty ? null : () => on ? speaker.stop() : speaker.speak(id, text, lang),
        );
      },
    );
  }
}
