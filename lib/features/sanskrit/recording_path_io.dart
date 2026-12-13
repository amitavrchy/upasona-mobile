import 'dart:io';
import 'dart:typed_data';

Future<String> newRecordingPath() async => '${Directory.systemTemp.path}${Platform.pathSeparator}upasona_${DateTime.now().millisecondsSinceEpoch}.m4a';

Future<Uint8List> readRecording(String path) async {
  final f = File(path);
  final bytes = await f.readAsBytes();
  return bytes;
}
