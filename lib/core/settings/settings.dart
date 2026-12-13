import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

/// Languages the app ships (bn is the default and the fallback for content).
const supportedLanguages = ['bn', 'en', 'hi'];

/// Device-level preferences (kept across sign-out).
class AppSettings {
  const AppSettings({this.languageCode = 'bn', this.themeMode = ThemeMode.system});

  final String languageCode;
  final ThemeMode themeMode;

  Locale get locale => Locale(languageCode);

  AppSettings copyWith({String? languageCode, ThemeMode? themeMode}) =>
      AppSettings(languageCode: languageCode ?? this.languageCode, themeMode: themeMode ?? this.themeMode);
}

/// Shared preferences; main() overrides this. Null (tests) keeps settings in memory only.
final prefsProvider = Provider<SharedPreferences?>((ref) => null);

class SettingsNotifier extends Notifier<AppSettings> {
  static const _kLang = 'settings.language', _kTheme = 'settings.theme';

  @override
  AppSettings build() {
    final p = ref.watch(prefsProvider);
    final lang = p?.getString(_kLang);
    final theme = p?.getString(_kTheme);
    return AppSettings(
      languageCode: supportedLanguages.contains(lang) ? lang! : _deviceLanguage(),
      themeMode: ThemeMode.values.where((m) => m.name == theme).firstOrNull ?? ThemeMode.system,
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
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
