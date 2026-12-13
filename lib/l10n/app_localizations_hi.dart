// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'उपासना';

  @override
  String get navToday => 'आज';

  @override
  String get navPractice => 'साधना';

  @override
  String get navLearn => 'सीखें';

  @override
  String get navListen => 'सुनें';

  @override
  String get navMore => 'और';

  @override
  String get loading => 'लोड हो रहा है…';

  @override
  String get retry => 'फिर से कोशिश करें';

  @override
  String get errorGeneric => 'कुछ गलत हो गया';

  @override
  String get errorOffline => 'इंटरनेट कनेक्शन नहीं है';

  @override
  String get emptyList => 'यहाँ अभी कुछ नहीं है';

  @override
  String get offlineBanner => 'ऑफ़लाइन — बदलाव बाद में सिंक होंगे';

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बदलाव सिंक होने बाकी',
      zero: 'सब सिंक हो गया',
    );
    return '$_temp0';
  }

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get language => 'भाषा';

  @override
  String get theme => 'थीम';

  @override
  String get themeSystem => 'डिवाइस के अनुसार';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeDark => 'डार्क';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get save => 'सहेजें';

  @override
  String get close => 'बंद करें';
}
