// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appName => 'উপাসনা';

  @override
  String get navToday => 'আজ';

  @override
  String get navPractice => 'সাধনা';

  @override
  String get navLearn => 'শিখুন';

  @override
  String get navListen => 'শুনুন';

  @override
  String get navMore => 'আরও';

  @override
  String get loading => 'লোড হচ্ছে…';

  @override
  String get retry => 'আবার চেষ্টা করুন';

  @override
  String get errorGeneric => 'কিছু ভুল হয়েছে';

  @override
  String get errorOffline => 'ইন্টারনেট সংযোগ নেই';

  @override
  String get emptyList => 'এখানে এখনও কিছু নেই';

  @override
  String get offlineBanner => 'অফলাইন — পরিবর্তনগুলি পরে সিঙ্ক হবে';

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি পরিবর্তন সিঙ্কের অপেক্ষায়',
      zero: 'সব সিঙ্ক হয়েছে',
    );
    return '$_temp0';
  }

  @override
  String get settings => 'সেটিংস';

  @override
  String get language => 'ভাষা';

  @override
  String get theme => 'থিম';

  @override
  String get themeSystem => 'ডিভাইসের মতো';

  @override
  String get themeLight => 'হালকা';

  @override
  String get themeDark => 'গাঢ়';

  @override
  String get cancel => 'বাতিল';

  @override
  String get save => 'সংরক্ষণ';

  @override
  String get close => 'বন্ধ';
}
