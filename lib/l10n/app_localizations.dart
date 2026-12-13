import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @appName.
  ///
  /// In bn, this message translates to:
  /// **'উপাসনা'**
  String get appName;

  /// No description provided for @navToday.
  ///
  /// In bn, this message translates to:
  /// **'আজ'**
  String get navToday;

  /// No description provided for @navPractice.
  ///
  /// In bn, this message translates to:
  /// **'সাধনা'**
  String get navPractice;

  /// No description provided for @navLearn.
  ///
  /// In bn, this message translates to:
  /// **'শিখুন'**
  String get navLearn;

  /// No description provided for @navListen.
  ///
  /// In bn, this message translates to:
  /// **'শুনুন'**
  String get navListen;

  /// No description provided for @navMore.
  ///
  /// In bn, this message translates to:
  /// **'আরও'**
  String get navMore;

  /// No description provided for @loading.
  ///
  /// In bn, this message translates to:
  /// **'লোড হচ্ছে…'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In bn, this message translates to:
  /// **'আবার চেষ্টা করুন'**
  String get retry;

  /// No description provided for @errorGeneric.
  ///
  /// In bn, this message translates to:
  /// **'কিছু ভুল হয়েছে'**
  String get errorGeneric;

  /// No description provided for @errorOffline.
  ///
  /// In bn, this message translates to:
  /// **'ইন্টারনেট সংযোগ নেই'**
  String get errorOffline;

  /// No description provided for @emptyList.
  ///
  /// In bn, this message translates to:
  /// **'এখানে এখনও কিছু নেই'**
  String get emptyList;

  /// No description provided for @offlineBanner.
  ///
  /// In bn, this message translates to:
  /// **'অফলাইন — পরিবর্তনগুলি পরে সিঙ্ক হবে'**
  String get offlineBanner;

  /// No description provided for @syncPending.
  ///
  /// In bn, this message translates to:
  /// **'{count, plural, =0{সব সিঙ্ক হয়েছে} other{{count}টি পরিবর্তন সিঙ্কের অপেক্ষায়}}'**
  String syncPending(int count);

  /// No description provided for @settings.
  ///
  /// In bn, this message translates to:
  /// **'সেটিংস'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In bn, this message translates to:
  /// **'ভাষা'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In bn, this message translates to:
  /// **'থিম'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In bn, this message translates to:
  /// **'ডিভাইসের মতো'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In bn, this message translates to:
  /// **'হালকা'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In bn, this message translates to:
  /// **'গাঢ়'**
  String get themeDark;

  /// No description provided for @cancel.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In bn, this message translates to:
  /// **'সংরক্ষণ'**
  String get save;

  /// No description provided for @close.
  ///
  /// In bn, this message translates to:
  /// **'বন্ধ'**
  String get close;

  /// No description provided for @signInTitle.
  ///
  /// In bn, this message translates to:
  /// **'সাইন ইন'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'আপনার সাধনা সব ডিভাইসে সংরক্ষিত রাখতে সাইন ইন করুন'**
  String get signInSubtitle;

  /// No description provided for @email.
  ///
  /// In bn, this message translates to:
  /// **'ইমেইল'**
  String get email;

  /// No description provided for @phone.
  ///
  /// In bn, this message translates to:
  /// **'ফোন'**
  String get phone;

  /// No description provided for @emailHint.
  ///
  /// In bn, this message translates to:
  /// **'you@example.com'**
  String get emailHint;

  /// No description provided for @phoneHint.
  ///
  /// In bn, this message translates to:
  /// **'01XXXXXXXXX বা +8801…'**
  String get phoneHint;

  /// No description provided for @sendCode.
  ///
  /// In bn, this message translates to:
  /// **'কোড পাঠান'**
  String get sendCode;

  /// No description provided for @codeSentTo.
  ///
  /// In bn, this message translates to:
  /// **'{destination}-এ ৬ অঙ্কের কোড পাঠানো হয়েছে'**
  String codeSentTo(String destination);

  /// No description provided for @enterCode.
  ///
  /// In bn, this message translates to:
  /// **'কোড লিখুন'**
  String get enterCode;

  /// No description provided for @verify.
  ///
  /// In bn, this message translates to:
  /// **'যাচাই করুন'**
  String get verify;

  /// No description provided for @resendCode.
  ///
  /// In bn, this message translates to:
  /// **'আবার কোড পাঠান'**
  String get resendCode;

  /// No description provided for @resendIn.
  ///
  /// In bn, this message translates to:
  /// **'{seconds} সেকেন্ড পরে আবার পাঠানো যাবে'**
  String resendIn(int seconds);

  /// No description provided for @changeDestination.
  ///
  /// In bn, this message translates to:
  /// **'পরিবর্তন করুন'**
  String get changeDestination;

  /// No description provided for @invalidEmail.
  ///
  /// In bn, this message translates to:
  /// **'সঠিক ইমেইল লিখুন'**
  String get invalidEmail;

  /// No description provided for @invalidPhone.
  ///
  /// In bn, this message translates to:
  /// **'সঠিক ফোন নম্বর লিখুন'**
  String get invalidPhone;

  /// No description provided for @invalidCode.
  ///
  /// In bn, this message translates to:
  /// **'৬ অঙ্কের কোড লিখুন'**
  String get invalidCode;

  /// No description provided for @continueWithGoogle.
  ///
  /// In bn, this message translates to:
  /// **'Google দিয়ে চালিয়ে যান'**
  String get continueWithGoogle;

  /// No description provided for @continueWithApple.
  ///
  /// In bn, this message translates to:
  /// **'Apple দিয়ে চালিয়ে যান'**
  String get continueWithApple;

  /// No description provided for @or.
  ///
  /// In bn, this message translates to:
  /// **'অথবা'**
  String get or;

  /// No description provided for @continueAsGuest.
  ///
  /// In bn, this message translates to:
  /// **'সাইন ইন ছাড়া চালিয়ে যান'**
  String get continueAsGuest;

  /// No description provided for @signOut.
  ///
  /// In bn, this message translates to:
  /// **'সাইন আউট'**
  String get signOut;

  /// No description provided for @welcomeTitle.
  ///
  /// In bn, this message translates to:
  /// **'উপাসনায় স্বাগতম'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In bn, this message translates to:
  /// **'প্রতিদিনের উপাসনা, প্রাণায়াম, শাস্ত্রপাঠ ও পঞ্জিকা — এক জায়গায়।'**
  String get welcomeBody;

  /// No description provided for @chooseLanguage.
  ///
  /// In bn, this message translates to:
  /// **'ভাষা বেছে নিন'**
  String get chooseLanguage;

  /// No description provided for @chooseRegion.
  ///
  /// In bn, this message translates to:
  /// **'আপনার অঞ্চল'**
  String get chooseRegion;

  /// No description provided for @regionHelp.
  ///
  /// In bn, this message translates to:
  /// **'পঞ্জিকার সময় ও উৎসব আপনার অঞ্চল অনুযায়ী দেখানো হবে।'**
  String get regionHelp;

  /// No description provided for @notificationsTitle.
  ///
  /// In bn, this message translates to:
  /// **'স্মরণ করিয়ে দেওয়া'**
  String get notificationsTitle;

  /// No description provided for @notificationsBody.
  ///
  /// In bn, this message translates to:
  /// **'উপাসনার সময় ও উৎসবের কথা মনে করিয়ে দিতে নোটিফিকেশনের অনুমতি দিন।'**
  String get notificationsBody;

  /// No description provided for @allowNotifications.
  ///
  /// In bn, this message translates to:
  /// **'অনুমতি দিন'**
  String get allowNotifications;

  /// No description provided for @notNow.
  ///
  /// In bn, this message translates to:
  /// **'এখন নয়'**
  String get notNow;

  /// No description provided for @next.
  ///
  /// In bn, this message translates to:
  /// **'পরবর্তী'**
  String get next;

  /// No description provided for @back.
  ///
  /// In bn, this message translates to:
  /// **'পেছনে'**
  String get back;

  /// No description provided for @getStarted.
  ///
  /// In bn, this message translates to:
  /// **'শুরু করুন'**
  String get getStarted;

  /// No description provided for @notificationsAllowed.
  ///
  /// In bn, this message translates to:
  /// **'নোটিফিকেশন চালু আছে'**
  String get notificationsAllowed;

  /// No description provided for @notificationsDenied.
  ///
  /// In bn, this message translates to:
  /// **'নোটিফিকেশন বন্ধ — সেটিংস থেকে চালু করতে পারবেন'**
  String get notificationsDenied;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bn', 'en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
