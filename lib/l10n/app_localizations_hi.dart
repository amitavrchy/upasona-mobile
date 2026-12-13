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

  @override
  String get signInTitle => 'साइन इन';

  @override
  String get signInSubtitle =>
      'अपनी साधना सभी डिवाइस पर सुरक्षित रखने के लिए साइन इन करें';

  @override
  String get email => 'ईमेल';

  @override
  String get phone => 'फ़ोन';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get phoneHint => '+91… या +8801…';

  @override
  String get sendCode => 'कोड भेजें';

  @override
  String codeSentTo(String destination) {
    return '$destination पर 6 अंकों का कोड भेजा गया';
  }

  @override
  String get enterCode => 'कोड दर्ज करें';

  @override
  String get verify => 'सत्यापित करें';

  @override
  String get resendCode => 'कोड फिर भेजें';

  @override
  String resendIn(int seconds) {
    return '$seconds सेकंड में फिर भेजें';
  }

  @override
  String get changeDestination => 'बदलें';

  @override
  String get invalidEmail => 'सही ईमेल दर्ज करें';

  @override
  String get invalidPhone => 'सही फ़ोन नंबर दर्ज करें';

  @override
  String get invalidCode => '6 अंकों का कोड दर्ज करें';

  @override
  String get continueWithGoogle => 'Google से जारी रखें';

  @override
  String get continueWithApple => 'Apple से जारी रखें';

  @override
  String get or => 'या';

  @override
  String get continueAsGuest => 'बिना साइन इन जारी रखें';

  @override
  String get signOut => 'साइन आउट';

  @override
  String get welcomeTitle => 'उपासना में स्वागत है';

  @override
  String get welcomeBody =>
      'दैनिक उपासना, प्राणायाम, शास्त्र और पंचांग — एक ही जगह।';

  @override
  String get chooseLanguage => 'भाषा चुनें';

  @override
  String get chooseRegion => 'आपका क्षेत्र';

  @override
  String get regionHelp =>
      'पंचांग के समय और त्योहार आपके क्षेत्र के अनुसार होंगे।';

  @override
  String get notificationsTitle => 'रिमाइंडर';

  @override
  String get notificationsBody =>
      'उपासना के समय और त्योहारों की याद दिलाने के लिए नोटिफ़िकेशन की अनुमति दें।';

  @override
  String get allowNotifications => 'अनुमति दें';

  @override
  String get notNow => 'अभी नहीं';

  @override
  String get next => 'आगे';

  @override
  String get back => 'पीछे';

  @override
  String get getStarted => 'शुरू करें';

  @override
  String get notificationsAllowed => 'नोटिफ़िकेशन चालू हैं';

  @override
  String get notificationsDenied =>
      'नोटिफ़िकेशन बंद हैं — सेटिंग्स से चालू कर सकते हैं';
}
