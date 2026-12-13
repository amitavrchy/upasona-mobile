import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';

import 'recording_path.dart';

/// A finished recording: bytes, content type, and a local URL/path to play it back.
typedef Recording = ({Uint8List bytes, String contentType, String source});

/// Microphone recording for pronunciation practice.
abstract class PronunciationRecorder {
  Future<bool> start();
  Future<Recording?> stop();
  Future<void> dispose();
}

class PlatformRecorder implements PronunciationRecorder {
  final _r = AudioRecorder();

  @override
  Future<bool> start() async {
    try {
      if (!await _r.hasPermission()) return false;
      await _r.start(RecordConfig(encoder: kIsWeb ? AudioEncoder.opus : AudioEncoder.aacLc, numChannels: 1, bitRate: 64000), path: await newRecordingPath());
      return true;
    } catch (e) {
      debugPrint('record: $e');
      return false;
    }
  }

  @override
  Future<Recording?> stop() async {
    final src = await _r.stop();
    if (src == null) return null;
    final bytes = kIsWeb ? Uint8List.fromList((await Dio().get<List<int>>(src, options: Options(responseType: ResponseType.bytes))).data ?? const []) : await readRecording(src);
    return (bytes: bytes, contentType: kIsWeb ? 'audio/webm' : 'audio/mp4', source: src);
  }

  @override
  Future<void> dispose() => _r.dispose();
}

final recorderFactoryProvider = Provider<PronunciationRecorder Function()>((ref) => PlatformRecorder.new);
