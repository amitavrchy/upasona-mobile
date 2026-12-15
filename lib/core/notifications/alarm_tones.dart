import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/localized.dart';
import '../../data/providers.dart';
import '../settings/settings.dart';

const tonePrefix = 'tone:';

/// An alarm tone the organisation uploaded in the admin panel.
class AlarmTone {
  const AlarmTone({required this.id, required this.name, required this.url, required this.fileName, this.durationSeconds});
  final String id;
  final LocalizedText name;
  final String? url;
  final String fileName;
  final int? durationSeconds;

  /// The value saved in the alarm settings.
  String get sound => '$tonePrefix$id';

  factory AlarmTone.fromJson(Map<String, dynamic> j) => AlarmTone(
        id: j['id'] as String,
        name: LocalizedText.fromJson(j['name']),
        url: j['audioUrl'] as String?,
        fileName: j['fileName'] as String? ?? '${j['id']}.mp3',
        durationSeconds: (j['durationSeconds'] as num?)?.toInt(),
      );
}

String? toneIdOf(String sound) => sound.startsWith(tonePrefix) ? sound.substring(tonePrefix.length) : null;

final alarmTonesProvider = FutureProvider<List<AlarmTone>>((ref) async {
  final list = await ref.watch(apiClientProvider).get<List<dynamic>>('/upasona/alarm-tones');
  return [for (final t in list) AlarmTone.fromJson((t as Map).cast<String, dynamic>())];
});

/// Puts a tone where the phone can ring it without the app: on Android a media URI in the
/// shared Notifications folder (Android 10+), on iOS a file in Library/Sounds (iPhones play
/// only WAV, AIFF or CAF). Returns that location, or null when this phone can't use it.
abstract class AlarmToneInstaller {
  Future<String?> install(AlarmTone tone);

  /// Where an already installed tone is, without downloading.
  String? installed(String toneId);
}

class DeviceAlarmToneInstaller implements AlarmToneInstaller {
  DeviceAlarmToneInstaller(this._prefs);
  final SharedPreferences? _prefs;
  static const _channel = MethodChannel('upasona/alarm_tones');
  static String _key(String id) => 'alarmTone.$id';

  @override
  String? installed(String toneId) => _prefs?.getString(_key(toneId));

  @override
  Future<String?> install(AlarmTone tone) async {
    if (kIsWeb || tone.url == null) return null;
    final dir = Directory('${(await getApplicationSupportDirectory()).path}/alarm_tones');
    await dir.create(recursive: true);
    final file = File('${dir.path}/${tone.fileName}');
    if (!await file.exists() || await file.length() == 0) {
      final tmp = File('${file.path}.part');
      await Dio().download(tone.url!, tmp.path);
      await tmp.rename(file.path);
    }
    String? location;
    if (defaultTargetPlatform == TargetPlatform.android) {
      location = await _channel.invokeMethod<String>('register', {'path': file.path, 'name': 'upasona_${tone.fileName}'});
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ext = tone.fileName.split('.').last.toLowerCase();
      if (!const {'wav', 'caf', 'aif', 'aiff'}.contains(ext)) return null;
      final sounds = Directory('${(await getLibraryDirectory()).path}/Sounds');
      await sounds.create(recursive: true);
      await file.copy('${sounds.path}/${tone.fileName}');
      location = tone.fileName;
    }
    if (location != null) await _prefs?.setString(_key(tone.id), location);
    return location;
  }
}

final alarmToneInstallerProvider = Provider<AlarmToneInstaller>((ref) => DeviceAlarmToneInstaller(ref.watch(prefsProvider)));

/// Where the tones chosen in [sounds] are on this phone, installing any that are missing.
/// Tones that can't be used here are left out (the alarm falls back to a bundled sound).
Future<Map<String, String>> resolveToneLocations(ProviderContainer ref, Iterable<String> sounds) async {
  final ids = {for (final s in sounds) ?toneIdOf(s)};
  if (ids.isEmpty) return const {};
  final installer = ref.read(alarmToneInstallerProvider);
  final out = <String, String>{};
  List<AlarmTone>? tones;
  for (final id in ids) {
    var at = installer.installed(id);
    if (at == null) {
      try {
        final List<AlarmTone> all = tones ?? await ref.read(alarmTonesProvider.future);
        tones = all;
        final tone = all.where((t) => t.id == id).firstOrNull;
        if (tone != null) at = await installer.install(tone);
      } catch (e) {
        debugPrint('alarm tone $id unavailable: $e');
      }
    }
    if (at != null) out['$tonePrefix$id'] = at;
  }
  return out;
}

/// Test double: "installs" every tone at a fake location and records the calls.
class MemoryAlarmToneInstaller implements AlarmToneInstaller {
  MemoryAlarmToneInstaller({this.supported = true});
  final bool supported;
  final installedTones = <String, String>{};

  @override
  String? installed(String toneId) => installedTones[toneId];

  @override
  Future<String?> install(AlarmTone tone) async {
    if (!supported) return null;
    return installedTones[tone.id] = 'content://media/tone/${tone.id}';
  }
}
