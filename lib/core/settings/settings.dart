import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

/// Languages the app ships (bn is the default and the fallback for content).
const supportedLanguages = ['bn', 'en', 'hi'];

/// Text sizes offered in settings (the server's `fontScale` accepts 0.8–2; web uses the same steps).
const textScales = [0.9, 1.0, 1.15, 1.3];

/// Device-level preferences (kept across sign-out).
class AppSettings {
  const AppSettings({this.languageCode = 'bn', this.themeMode = ThemeMode.system, this.regionId, this.timezone, this.onboarded = false, this.textScale = 1.0});

  final String languageCode;
  final ThemeMode themeMode;

  /// Chosen region (panjika times, festivals) and its IANA timezone.
  final String? regionId;
  final String? timezone;

  /// First-run onboarding finished.
  final bool onboarded;

  /// Multiplies the system text size (one of [textScales]).
  final double textScale;

  Locale get locale => Locale(languageCode);

  AppSettings copyWith({String? languageCode, ThemeMode? themeMode, String? regionId, String? timezone, bool? onboarded, double? textScale}) => AppSettings(
    languageCode: languageCode ?? this.languageCode,
    themeMode: themeMode ?? this.themeMode,
    regionId: regionId ?? this.regionId,
    timezone: timezone ?? this.timezone,
    onboarded: onboarded ?? this.onboarded,
    textScale: textScale ?? this.textScale,
  );
}

/// Shared preferences; main() overrides this. Null (tests) keeps settings in memory only.
final prefsProvider = Provider<SharedPreferences?>((ref) => null);

class SettingsNotifier extends Notifier<AppSettings> {
  static const _kLang = 'settings.language', _kTheme = 'settings.theme', _kRegion = 'settings.region', _kTz = 'settings.timezone';
  static const _kOnboarded = 'settings.onboarded', _kTextScale = 'settings.textScale';

  /// The nearest offered step, so values from the server or older builds map onto the picker.
  static double nearestScale(double? v) {
    if (v == null) return 1.0;
    return textScales.reduce((a, b) => (a - v).abs() <= (b - v).abs() ? a : b);
  }

  @override
  AppSettings build() {
    final p = ref.watch(prefsProvider);
    final lang = p?.getString(_kLang);
    final theme = p?.getString(_kTheme);
    return AppSettings(
      languageCode: supportedLanguages.contains(lang) ? lang! : _deviceLanguage(),
      themeMode: ThemeMode.values.where((m) => m.name == theme).firstOrNull ?? ThemeMode.system,
      regionId: p?.getString(_kRegion),
      timezone: p?.getString(_kTz),
      onboarded: p?.getBool(_kOnboarded) ?? false,
      textScale: nearestScale(p?.getDouble(_kTextScale)),
    );
  }

  /// First run: use the device language when we ship it, else Bangla.
  static String _deviceLanguage() {
    final code = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    return supportedLanguages.contains(code) ? code : 'bn';
  }

  /// True once the user picked a language (onboarding uses this).
  bool get languageChosen => ref.read(prefsProvider)?.getString(_kLang) != null;

  Future<void> setLanguage(String code) async {
    if (!supportedLanguages.contains(code)) return;
    state = state.copyWith(languageCode: code);
    await ref.read(prefsProvider)?.setString(_kLang, code);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await ref.read(prefsProvider)?.setString(_kTheme, mode.name);
  }

  Future<void> setRegion(String id, String? timezone) async {
    state = state.copyWith(regionId: id, timezone: timezone);
    final p = ref.read(prefsProvider);
    await p?.setString(_kRegion, id);
    if (timezone != null) await p?.setString(_kTz, timezone);
  }

  Future<void> setTextScale(double scale) async {
    final v = nearestScale(scale);
    state = state.copyWith(textScale: v);
    await ref.read(prefsProvider)?.setDouble(_kTextScale, v);
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(onboarded: true);
    await ref.read(prefsProvider)?.setBool(_kOnboarded, true);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
