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

  @override
  String get signInTitle => 'সাইন ইন';

  @override
  String get signInSubtitle =>
      'আপনার সাধনা সব ডিভাইসে সংরক্ষিত রাখতে সাইন ইন করুন';

  @override
  String get email => 'ইমেইল';

  @override
  String get phone => 'ফোন';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get phoneHint => '01XXXXXXXXX বা +8801…';

  @override
  String get sendCode => 'কোড পাঠান';

  @override
  String codeSentTo(String destination) {
    return '$destination-এ ৬ অঙ্কের কোড পাঠানো হয়েছে';
  }

  @override
  String get enterCode => 'কোড লিখুন';

  @override
  String get verify => 'যাচাই করুন';

  @override
  String get resendCode => 'আবার কোড পাঠান';

  @override
  String resendIn(int seconds) {
    return '$seconds সেকেন্ড পরে আবার পাঠানো যাবে';
  }

  @override
  String get changeDestination => 'পরিবর্তন করুন';

  @override
  String get invalidEmail => 'সঠিক ইমেইল লিখুন';

  @override
  String get invalidPhone => 'সঠিক ফোন নম্বর লিখুন';

  @override
  String get invalidCode => '৬ অঙ্কের কোড লিখুন';

  @override
  String get continueWithGoogle => 'Google দিয়ে চালিয়ে যান';

  @override
  String get continueWithApple => 'Apple দিয়ে চালিয়ে যান';

  @override
  String get or => 'অথবা';

  @override
  String get continueAsGuest => 'সাইন ইন ছাড়া চালিয়ে যান';

  @override
  String get signOut => 'সাইন আউট';

  @override
  String get welcomeTitle => 'উপাসনায় স্বাগতম';

  @override
  String get welcomeBody =>
      'প্রতিদিনের উপাসনা, প্রাণায়াম, শাস্ত্রপাঠ ও পঞ্জিকা — এক জায়গায়।';

  @override
  String get chooseLanguage => 'ভাষা বেছে নিন';

  @override
  String get chooseRegion => 'আপনার অঞ্চল';

  @override
  String get regionHelp =>
      'পঞ্জিকার সময় ও উৎসব আপনার অঞ্চল অনুযায়ী দেখানো হবে।';

  @override
  String get notificationsTitle => 'স্মরণ করিয়ে দেওয়া';

  @override
  String get notificationsBody =>
      'উপাসনার সময় ও উৎসবের কথা মনে করিয়ে দিতে নোটিফিকেশনের অনুমতি দিন।';

  @override
  String get allowNotifications => 'অনুমতি দিন';

  @override
  String get notNow => 'এখন নয়';

  @override
  String get next => 'পরবর্তী';

  @override
  String get back => 'পেছনে';

  @override
  String get getStarted => 'শুরু করুন';

  @override
  String get notificationsAllowed => 'নোটিফিকেশন চালু আছে';

  @override
  String get notificationsDenied =>
      'নোটিফিকেশন বন্ধ — সেটিংস থেকে চালু করতে পারবেন';
}
