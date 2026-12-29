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
  /// **'Daily Vedic Life'**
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

  /// No description provided for @navNityakarma.
  ///
  /// In bn, this message translates to:
  /// **'নিত্যকর্ম'**
  String get navNityakarma;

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

  /// No description provided for @offlineSaved.
  ///
  /// In bn, this message translates to:
  /// **'ইন্টারনেট নেই, আগে সংরক্ষিত তথ্য দেখানো হচ্ছে'**
  String get offlineSaved;

  /// No description provided for @offlineLastOnline.
  ///
  /// In bn, this message translates to:
  /// **'শেষ অনলাইন {time}'**
  String offlineLastOnline(String time);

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
  /// **'সাইন ইন বা সাইন আপ'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'আপনার ইমেইল দিন, আমরা একটি ৬ অঙ্কের কোড পাঠাব।'**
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

  /// No description provided for @signOut.
  ///
  /// In bn, this message translates to:
  /// **'সাইন আউট'**
  String get signOut;

  /// No description provided for @welcomeTitle.
  ///
  /// In bn, this message translates to:
  /// **'Daily Vedic Life-এ স্বাগতম'**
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

  /// No description provided for @inbox.
  ///
  /// In bn, this message translates to:
  /// **'ইনবক্স'**
  String get inbox;

  /// No description provided for @inboxEmpty.
  ///
  /// In bn, this message translates to:
  /// **'কোনো বার্তা নেই'**
  String get inboxEmpty;

  /// No description provided for @signInPrompt.
  ///
  /// In bn, this message translates to:
  /// **'এটি দেখতে সাইন ইন করুন'**
  String get signInPrompt;

  /// No description provided for @profile.
  ///
  /// In bn, this message translates to:
  /// **'প্রোফাইল'**
  String get profile;

  /// No description provided for @name.
  ///
  /// In bn, this message translates to:
  /// **'নাম'**
  String get name;

  /// No description provided for @saved.
  ///
  /// In bn, this message translates to:
  /// **'সংরক্ষিত হয়েছে'**
  String get saved;

  /// No description provided for @deleteAccount.
  ///
  /// In bn, this message translates to:
  /// **'অ্যাকাউন্ট মুছুন'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In bn, this message translates to:
  /// **'আপনার অ্যাকাউন্ট ও সব তথ্য স্থায়ীভাবে মুছে যাবে। নিশ্চিত?'**
  String get deleteAccountConfirm;

  /// No description provided for @delete.
  ///
  /// In bn, this message translates to:
  /// **'মুছুন'**
  String get delete;

  /// No description provided for @syncNow.
  ///
  /// In bn, this message translates to:
  /// **'এখনই সিঙ্ক করুন'**
  String get syncNow;

  /// No description provided for @lastSynced.
  ///
  /// In bn, this message translates to:
  /// **'শেষ সিঙ্ক: {time}'**
  String lastSynced(String time);

  /// No description provided for @neverSynced.
  ///
  /// In bn, this message translates to:
  /// **'এখনও সিঙ্ক হয়নি'**
  String get neverSynced;

  /// No description provided for @notifications.
  ///
  /// In bn, this message translates to:
  /// **'নোটিফিকেশন'**
  String get notifications;

  /// No description provided for @openSettings.
  ///
  /// In bn, this message translates to:
  /// **'সেটিংস খুলুন'**
  String get openSettings;

  /// No description provided for @comingSoon.
  ///
  /// In bn, this message translates to:
  /// **'শীঘ্রই আসছে'**
  String get comingSoon;

  /// No description provided for @loadMore.
  ///
  /// In bn, this message translates to:
  /// **'আরও দেখুন'**
  String get loadMore;

  /// No description provided for @about.
  ///
  /// In bn, this message translates to:
  /// **'সম্পর্কে'**
  String get about;

  /// No description provided for @sectionCommunity.
  ///
  /// In bn, this message translates to:
  /// **'সম্প্রদায়'**
  String get sectionCommunity;

  /// No description provided for @sectionAccount.
  ///
  /// In bn, this message translates to:
  /// **'অ্যাকাউন্ট'**
  String get sectionAccount;

  /// No description provided for @featUpasona.
  ///
  /// In bn, this message translates to:
  /// **'দৈনিক উপাসনা'**
  String get featUpasona;

  /// No description provided for @featPranayam.
  ///
  /// In bn, this message translates to:
  /// **'প্রাণায়াম'**
  String get featPranayam;

  /// No description provided for @featAshtanga.
  ///
  /// In bn, this message translates to:
  /// **'অষ্টাঙ্গ যোগ'**
  String get featAshtanga;

  /// No description provided for @featMantra.
  ///
  /// In bn, this message translates to:
  /// **'আজকের মন্ত্র'**
  String get featMantra;

  /// No description provided for @featSandhya.
  ///
  /// In bn, this message translates to:
  /// **'বৈদিক সন্ধ্যা'**
  String get featSandhya;

  /// No description provided for @featNityakarma.
  ///
  /// In bn, this message translates to:
  /// **'নিত্যকর্মের মন্ত্র'**
  String get featNityakarma;

  /// No description provided for @nityakarmaSearch.
  ///
  /// In bn, this message translates to:
  /// **'বাংলা বা Banglish-এ খুঁজুন'**
  String get nityakarmaSearch;

  /// No description provided for @sandhyaStep.
  ///
  /// In bn, this message translates to:
  /// **'ধাপ {n} / {total}'**
  String sandhyaStep(String n, String total);

  /// No description provided for @textSource.
  ///
  /// In bn, this message translates to:
  /// **'উৎস'**
  String get textSource;

  /// No description provided for @featScripture.
  ///
  /// In bn, this message translates to:
  /// **'শাস্ত্রপাঠ'**
  String get featScripture;

  /// No description provided for @featSanskrit.
  ///
  /// In bn, this message translates to:
  /// **'সংস্কৃত শিক্ষা'**
  String get featSanskrit;

  /// No description provided for @featLibrary.
  ///
  /// In bn, this message translates to:
  /// **'গ্রন্থাগার'**
  String get featLibrary;

  /// No description provided for @featQuiz.
  ///
  /// In bn, this message translates to:
  /// **'কুইজ'**
  String get featQuiz;

  /// No description provided for @featNames.
  ///
  /// In bn, this message translates to:
  /// **'নাম নির্বাচন'**
  String get featNames;

  /// No description provided for @featKids.
  ///
  /// In bn, this message translates to:
  /// **'শিশুদের জন্য'**
  String get featKids;

  /// No description provided for @featChatbot.
  ///
  /// In bn, this message translates to:
  /// **'প্রশ্নোত্তর সহায়ক'**
  String get featChatbot;

  /// No description provided for @featBhajan.
  ///
  /// In bn, this message translates to:
  /// **'ভজন ও কীর্তন'**
  String get featBhajan;

  /// No description provided for @featVideos.
  ///
  /// In bn, this message translates to:
  /// **'ভিডিও'**
  String get featVideos;

  /// No description provided for @featPanjika.
  ///
  /// In bn, this message translates to:
  /// **'পঞ্জিকা'**
  String get featPanjika;

  /// No description provided for @featTemples.
  ///
  /// In bn, this message translates to:
  /// **'মন্দির'**
  String get featTemples;

  /// No description provided for @featPandits.
  ///
  /// In bn, this message translates to:
  /// **'পুরোহিত'**
  String get featPandits;

  /// No description provided for @featEvents.
  ///
  /// In bn, this message translates to:
  /// **'অনুষ্ঠান'**
  String get featEvents;

  /// No description provided for @featDonations.
  ///
  /// In bn, this message translates to:
  /// **'দান'**
  String get featDonations;

  /// No description provided for @featForum.
  ///
  /// In bn, this message translates to:
  /// **'আলোচনা'**
  String get featForum;

  /// No description provided for @unread.
  ///
  /// In bn, this message translates to:
  /// **'অপঠিত'**
  String get unread;

  /// No description provided for @region.
  ///
  /// In bn, this message translates to:
  /// **'অঞ্চল'**
  String get region;

  /// No description provided for @exactReminders.
  ///
  /// In bn, this message translates to:
  /// **'নির্ধারিত সময়ে স্মরণ'**
  String get exactReminders;

  /// No description provided for @exactRemindersOff.
  ///
  /// In bn, this message translates to:
  /// **'নির্দিষ্ট মিনিটে স্মরণের জন্য অনুমতি দিন'**
  String get exactRemindersOff;

  /// No description provided for @exactRemindersOn.
  ///
  /// In bn, this message translates to:
  /// **'উপাসনার স্মরণ ঠিক সময়ে আসবে'**
  String get exactRemindersOn;

  /// No description provided for @play.
  ///
  /// In bn, this message translates to:
  /// **'চালান'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In bn, this message translates to:
  /// **'থামান'**
  String get pause;

  /// No description provided for @previous.
  ///
  /// In bn, this message translates to:
  /// **'পূর্ববর্তী'**
  String get previous;

  /// No description provided for @nowPlaying.
  ///
  /// In bn, this message translates to:
  /// **'এখন বাজছে'**
  String get nowPlaying;

  /// No description provided for @speed.
  ///
  /// In bn, this message translates to:
  /// **'গতি'**
  String get speed;

  /// No description provided for @stop.
  ///
  /// In bn, this message translates to:
  /// **'বন্ধ করুন'**
  String get stop;

  /// No description provided for @trackNext.
  ///
  /// In bn, this message translates to:
  /// **'পরবর্তী'**
  String get trackNext;

  /// No description provided for @upasonaMorning.
  ///
  /// In bn, this message translates to:
  /// **'প্রাতঃকালীন উপাসনা'**
  String get upasonaMorning;

  /// No description provided for @upasonaEvening.
  ///
  /// In bn, this message translates to:
  /// **'সান্ধ্য উপাসনা'**
  String get upasonaEvening;

  /// No description provided for @stateCompleted.
  ///
  /// In bn, this message translates to:
  /// **'সম্পন্ন'**
  String get stateCompleted;

  /// No description provided for @stateSkipped.
  ///
  /// In bn, this message translates to:
  /// **'বাদ'**
  String get stateSkipped;

  /// No description provided for @stateUpcoming.
  ///
  /// In bn, this message translates to:
  /// **'আসন্ন'**
  String get stateUpcoming;

  /// No description provided for @stateOpen.
  ///
  /// In bn, this message translates to:
  /// **'এখন চলছে'**
  String get stateOpen;

  /// No description provided for @stateMissed.
  ///
  /// In bn, this message translates to:
  /// **'সময় পেরিয়েছে'**
  String get stateMissed;

  /// No description provided for @stateNone.
  ///
  /// In bn, this message translates to:
  /// **'নির্ধারিত নেই'**
  String get stateNone;

  /// No description provided for @stateDisabled.
  ///
  /// In bn, this message translates to:
  /// **'বন্ধ'**
  String get stateDisabled;

  /// No description provided for @begin.
  ///
  /// In bn, this message translates to:
  /// **'শুরু করুন'**
  String get begin;

  /// No description provided for @complete.
  ///
  /// In bn, this message translates to:
  /// **'সম্পন্ন করুন'**
  String get complete;

  /// No description provided for @skipToday.
  ///
  /// In bn, this message translates to:
  /// **'আজ বাদ দিন'**
  String get skipToday;

  /// No description provided for @skipConfirm.
  ///
  /// In bn, this message translates to:
  /// **'আজকের এই উপাসনা বাদ দেবেন?'**
  String get skipConfirm;

  /// No description provided for @undo.
  ///
  /// In bn, this message translates to:
  /// **'ফিরিয়ে নিন'**
  String get undo;

  /// No description provided for @signInToLog.
  ///
  /// In bn, this message translates to:
  /// **'লগ রাখতে সাইন ইন করুন'**
  String get signInToLog;

  /// No description provided for @windowAt.
  ///
  /// In bn, this message translates to:
  /// **'{time} থেকে {n} মিনিট'**
  String windowAt(int n, String time);

  /// No description provided for @minutesCount.
  ///
  /// In bn, this message translates to:
  /// **'{n} মিনিট'**
  String minutesCount(int n);

  /// No description provided for @history.
  ///
  /// In bn, this message translates to:
  /// **'ইতিহাস'**
  String get history;

  /// No description provided for @currentStreak.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান ধারা'**
  String get currentStreak;

  /// No description provided for @longestStreak.
  ///
  /// In bn, this message translates to:
  /// **'দীর্ঘতম ধারা'**
  String get longestStreak;

  /// No description provided for @totalSessions.
  ///
  /// In bn, this message translates to:
  /// **'মোট উপাসনা'**
  String get totalSessions;

  /// No description provided for @totalMinutes.
  ///
  /// In bn, this message translates to:
  /// **'মোট মিনিট'**
  String get totalMinutes;

  /// No description provided for @daysPracticed.
  ///
  /// In bn, this message translates to:
  /// **'অনুশীলনের দিন'**
  String get daysPracticed;

  /// No description provided for @thisMonthRate.
  ///
  /// In bn, this message translates to:
  /// **'এই মাসে {rate}%'**
  String thisMonthRate(int rate);

  /// No description provided for @lyrics.
  ///
  /// In bn, this message translates to:
  /// **'স্তোত্র'**
  String get lyrics;

  /// No description provided for @transliteration.
  ///
  /// In bn, this message translates to:
  /// **'উচ্চারণ'**
  String get transliteration;

  /// No description provided for @meaning.
  ///
  /// In bn, this message translates to:
  /// **'অর্থ'**
  String get meaning;

  /// No description provided for @upasonaSettings.
  ///
  /// In bn, this message translates to:
  /// **'উপাসনা সেটিংস'**
  String get upasonaSettings;

  /// No description provided for @slotEnabled.
  ///
  /// In bn, this message translates to:
  /// **'চালু'**
  String get slotEnabled;

  /// No description provided for @offsetMinutes.
  ///
  /// In bn, this message translates to:
  /// **'সময় সরানো: {n} মিনিট'**
  String offsetMinutes(int n);

  /// No description provided for @preReminder.
  ///
  /// In bn, this message translates to:
  /// **'আগাম স্মরণ'**
  String get preReminder;

  /// No description provided for @preReminderHelp.
  ///
  /// In bn, this message translates to:
  /// **'অ্যালার্মের আগে একটি মৃদু স্মরণ'**
  String get preReminderHelp;

  /// No description provided for @reminderDays.
  ///
  /// In bn, this message translates to:
  /// **'কোন দিন'**
  String get reminderDays;

  /// No description provided for @snoozeMinutes.
  ///
  /// In bn, this message translates to:
  /// **'স্নুজ (মিনিট)'**
  String get snoozeMinutes;

  /// No description provided for @missedNudge.
  ///
  /// In bn, this message translates to:
  /// **'বাদ পড়লে মনে করিয়ে দিন'**
  String get missedNudge;

  /// No description provided for @alarmsScheduled.
  ///
  /// In bn, this message translates to:
  /// **'{n}টি স্মরণ নির্ধারিত'**
  String alarmsScheduled(int n);

  /// No description provided for @benefitOfDay.
  ///
  /// In bn, this message translates to:
  /// **'আজকের উপকারিতা'**
  String get benefitOfDay;

  /// No description provided for @alarmBody.
  ///
  /// In bn, this message translates to:
  /// **'উপাসনার সময় হয়েছে'**
  String get alarmBody;

  /// No description provided for @preAlarmTitle.
  ///
  /// In bn, this message translates to:
  /// **'১০ মিনিট পরে উপাসনা'**
  String get preAlarmTitle;

  /// No description provided for @elapsed.
  ///
  /// In bn, this message translates to:
  /// **'সময়'**
  String get elapsed;

  /// No description provided for @legendGreen.
  ///
  /// In bn, this message translates to:
  /// **'সব সম্পন্ন'**
  String get legendGreen;

  /// No description provided for @legendYellow.
  ///
  /// In bn, this message translates to:
  /// **'আংশিক'**
  String get legendYellow;

  /// No description provided for @legendRed.
  ///
  /// In bn, this message translates to:
  /// **'বাদ পড়েছে'**
  String get legendRed;

  /// No description provided for @legendSkipped.
  ///
  /// In bn, this message translates to:
  /// **'বাদ দেওয়া'**
  String get legendSkipped;

  /// No description provided for @safetyFirst.
  ///
  /// In bn, this message translates to:
  /// **'নিরাপত্তা আগে'**
  String get safetyFirst;

  /// No description provided for @acceptSafety.
  ///
  /// In bn, this message translates to:
  /// **'আমি পড়েছি এবং নিজের সামর্থ্যের মধ্যে অনুশীলন করব'**
  String get acceptSafety;

  /// No description provided for @strongWarning.
  ///
  /// In bn, this message translates to:
  /// **'এই প্রাণায়াম শক্তিশালী। গর্ভাবস্থা, উচ্চ রক্তচাপ, হৃদরোগ বা সাম্প্রতিক অস্ত্রোপচারে করবেন না।'**
  String get strongWarning;

  /// No description provided for @levelBeginner.
  ///
  /// In bn, this message translates to:
  /// **'প্রারম্ভিক'**
  String get levelBeginner;

  /// No description provided for @levelIntermediate.
  ///
  /// In bn, this message translates to:
  /// **'মধ্যম'**
  String get levelIntermediate;

  /// No description provided for @levelAdvanced.
  ///
  /// In bn, this message translates to:
  /// **'উন্নত'**
  String get levelAdvanced;

  /// No description provided for @roundsCount.
  ///
  /// In bn, this message translates to:
  /// **'{n} রাউন্ড'**
  String roundsCount(int n);

  /// No description provided for @phaseInhale.
  ///
  /// In bn, this message translates to:
  /// **'শ্বাস নিন'**
  String get phaseInhale;

  /// No description provided for @phaseHoldIn.
  ///
  /// In bn, this message translates to:
  /// **'ধরে রাখুন'**
  String get phaseHoldIn;

  /// No description provided for @phaseExhale.
  ///
  /// In bn, this message translates to:
  /// **'শ্বাস ছাড়ুন'**
  String get phaseExhale;

  /// No description provided for @phaseHoldOut.
  ///
  /// In bn, this message translates to:
  /// **'বাইরে ধরে রাখুন'**
  String get phaseHoldOut;

  /// No description provided for @phaseStroke.
  ///
  /// In bn, this message translates to:
  /// **'জোরে শ্বাস ছাড়ুন'**
  String get phaseStroke;

  /// No description provided for @phaseRest.
  ///
  /// In bn, this message translates to:
  /// **'বিশ্রাম'**
  String get phaseRest;

  /// No description provided for @roundOf.
  ///
  /// In bn, this message translates to:
  /// **'রাউন্ড {r}/{total}'**
  String roundOf(int r, int total);

  /// No description provided for @startSession.
  ///
  /// In bn, this message translates to:
  /// **'শুরু করুন'**
  String get startSession;

  /// No description provided for @resume.
  ///
  /// In bn, this message translates to:
  /// **'আবার চালু'**
  String get resume;

  /// No description provided for @finish.
  ///
  /// In bn, this message translates to:
  /// **'শেষ করুন'**
  String get finish;

  /// No description provided for @sessionDone.
  ///
  /// In bn, this message translates to:
  /// **'অনুশীলন সম্পন্ন'**
  String get sessionDone;

  /// No description provided for @sessionSaved.
  ///
  /// In bn, this message translates to:
  /// **'সংরক্ষিত হয়েছে — সিঙ্ক হবে'**
  String get sessionSaved;

  /// No description provided for @instructions.
  ///
  /// In bn, this message translates to:
  /// **'নির্দেশনা'**
  String get instructions;

  /// No description provided for @benefits.
  ///
  /// In bn, this message translates to:
  /// **'উপকারিতা'**
  String get benefits;

  /// No description provided for @safetyNotes.
  ///
  /// In bn, this message translates to:
  /// **'সতর্কতা'**
  String get safetyNotes;

  /// No description provided for @contraindications.
  ///
  /// In bn, this message translates to:
  /// **'কারা করবেন না'**
  String get contraindications;

  /// No description provided for @sessionsCount.
  ///
  /// In bn, this message translates to:
  /// **'{n}টি অনুশীলন'**
  String sessionsCount(int n);

  /// No description provided for @signInToSave.
  ///
  /// In bn, this message translates to:
  /// **'সংরক্ষণ করতে সাইন ইন করুন'**
  String get signInToSave;

  /// No description provided for @stopIfDiscomfort.
  ///
  /// In bn, this message translates to:
  /// **'অস্বস্তি হলে সঙ্গে সঙ্গে থামুন ও স্বাভাবিক শ্বাস নিন।'**
  String get stopIfDiscomfort;

  /// No description provided for @overallStreak.
  ///
  /// In bn, this message translates to:
  /// **'সামগ্রিক ধারা'**
  String get overallStreak;

  /// No description provided for @week.
  ///
  /// In bn, this message translates to:
  /// **'সপ্তাহ'**
  String get week;

  /// No description provided for @month.
  ///
  /// In bn, this message translates to:
  /// **'মাস'**
  String get month;

  /// No description provided for @balance.
  ///
  /// In bn, this message translates to:
  /// **'ভারসাম্য'**
  String get balance;

  /// No description provided for @journal.
  ///
  /// In bn, this message translates to:
  /// **'দিনলিপি'**
  String get journal;

  /// No description provided for @journalPrivate.
  ///
  /// In bn, this message translates to:
  /// **'শুধু আপনি দেখতে পাবেন, এনক্রিপ্ট করে রাখা হয়'**
  String get journalPrivate;

  /// No description provided for @newEntry.
  ///
  /// In bn, this message translates to:
  /// **'নতুন লেখা'**
  String get newEntry;

  /// No description provided for @entryTitle.
  ///
  /// In bn, this message translates to:
  /// **'শিরোনাম (ঐচ্ছিক)'**
  String get entryTitle;

  /// No description provided for @entryBody.
  ///
  /// In bn, this message translates to:
  /// **'আজ কী অনুভব করলেন?'**
  String get entryBody;

  /// No description provided for @todayPrompt.
  ///
  /// In bn, this message translates to:
  /// **'আজকের প্রশ্ন'**
  String get todayPrompt;

  /// No description provided for @writeAboutIt.
  ///
  /// In bn, this message translates to:
  /// **'এ নিয়ে লিখুন'**
  String get writeAboutIt;

  /// No description provided for @startTimer.
  ///
  /// In bn, this message translates to:
  /// **'টাইমার শুরু'**
  String get startTimer;

  /// No description provided for @timerMinutes.
  ///
  /// In bn, this message translates to:
  /// **'{n} মিনিট'**
  String timerMinutes(int n);

  /// No description provided for @timerSaved.
  ///
  /// In bn, this message translates to:
  /// **'অনুশীলন যোগ হয়েছে'**
  String get timerSaved;

  /// No description provided for @autoFromPranayam.
  ///
  /// In bn, this message translates to:
  /// **'প্রাণায়াম অনুশীলন থেকে স্বয়ংক্রিয়'**
  String get autoFromPranayam;

  /// No description provided for @reflectedToday.
  ///
  /// In bn, this message translates to:
  /// **'আজ মনন করেছি'**
  String get reflectedToday;

  /// No description provided for @allLimbs.
  ///
  /// In bn, this message translates to:
  /// **'সব অঙ্গ'**
  String get allLimbs;

  /// No description provided for @streakDays.
  ///
  /// In bn, this message translates to:
  /// **'{n} দিনের ধারা'**
  String streakDays(int n);

  /// No description provided for @stopTimer.
  ///
  /// In bn, this message translates to:
  /// **'থামান ও সংরক্ষণ'**
  String get stopTimer;

  /// No description provided for @previousPeriod.
  ///
  /// In bn, this message translates to:
  /// **'আগের সময়কাল'**
  String get previousPeriod;

  /// No description provided for @minutesShort.
  ///
  /// In bn, this message translates to:
  /// **'মি'**
  String get minutesShort;

  /// No description provided for @chapters.
  ///
  /// In bn, this message translates to:
  /// **'অধ্যায়'**
  String get chapters;

  /// No description provided for @chapterN.
  ///
  /// In bn, this message translates to:
  /// **'অধ্যায় {n}'**
  String chapterN(int n);

  /// No description provided for @versesCount.
  ///
  /// In bn, this message translates to:
  /// **'{n}টি শ্লোক'**
  String versesCount(int n);

  /// No description provided for @plans.
  ///
  /// In bn, this message translates to:
  /// **'পাঠ পরিকল্পনা'**
  String get plans;

  /// No description provided for @startPlan.
  ///
  /// In bn, this message translates to:
  /// **'পরিকল্পনা শুরু'**
  String get startPlan;

  /// No description provided for @dayN.
  ///
  /// In bn, this message translates to:
  /// **'দিন {n}'**
  String dayN(int n);

  /// No description provided for @markDayDone.
  ///
  /// In bn, this message translates to:
  /// **'আজকের পাঠ সম্পন্ন'**
  String get markDayDone;

  /// No description provided for @leavePlan.
  ///
  /// In bn, this message translates to:
  /// **'পরিকল্পনা ছাড়ুন'**
  String get leavePlan;

  /// No description provided for @continueReading.
  ///
  /// In bn, this message translates to:
  /// **'পড়া চালিয়ে যান'**
  String get continueReading;

  /// No description provided for @bookmarks.
  ///
  /// In bn, this message translates to:
  /// **'বুকমার্ক'**
  String get bookmarks;

  /// No description provided for @bookmark.
  ///
  /// In bn, this message translates to:
  /// **'বুকমার্ক করুন'**
  String get bookmark;

  /// No description provided for @removeBookmark.
  ///
  /// In bn, this message translates to:
  /// **'বুকমার্ক সরান'**
  String get removeBookmark;

  /// No description provided for @note.
  ///
  /// In bn, this message translates to:
  /// **'টীকা'**
  String get note;

  /// No description provided for @addNote.
  ///
  /// In bn, this message translates to:
  /// **'টীকা লিখুন'**
  String get addNote;

  /// No description provided for @wordMeanings.
  ///
  /// In bn, this message translates to:
  /// **'শব্দার্থ'**
  String get wordMeanings;

  /// No description provided for @commentary.
  ///
  /// In bn, this message translates to:
  /// **'ভাষ্য'**
  String get commentary;

  /// No description provided for @search.
  ///
  /// In bn, this message translates to:
  /// **'খুঁজুন'**
  String get search;

  /// No description provided for @searchHint.
  ///
  /// In bn, this message translates to:
  /// **'শ্লোক বা শব্দ খুঁজুন'**
  String get searchHint;

  /// No description provided for @noResults.
  ///
  /// In bn, this message translates to:
  /// **'কিছু পাওয়া যায়নি'**
  String get noResults;

  /// No description provided for @planProgress.
  ///
  /// In bn, this message translates to:
  /// **'{p}% সম্পন্ন'**
  String planProgress(int p);

  /// No description provided for @dayDone.
  ///
  /// In bn, this message translates to:
  /// **'দিন সম্পন্ন'**
  String get dayDone;

  /// No description provided for @myPlans.
  ///
  /// In bn, this message translates to:
  /// **'আমার পরিকল্পনা'**
  String get myPlans;

  /// No description provided for @playChapter.
  ///
  /// In bn, this message translates to:
  /// **'অধ্যায় শুনুন'**
  String get playChapter;

  /// No description provided for @readCount.
  ///
  /// In bn, this message translates to:
  /// **'{read}/{total} পঠিত'**
  String readCount(int read, int total);

  /// No description provided for @wordOfDay.
  ///
  /// In bn, this message translates to:
  /// **'আজকের শব্দ'**
  String get wordOfDay;

  /// No description provided for @courses.
  ///
  /// In bn, this message translates to:
  /// **'কোর্স'**
  String get courses;

  /// No description provided for @lessonsCount.
  ///
  /// In bn, this message translates to:
  /// **'{n}টি পাঠ'**
  String lessonsCount(int n);

  /// No description provided for @tests.
  ///
  /// In bn, this message translates to:
  /// **'পরীক্ষা'**
  String get tests;

  /// No description provided for @takeTest.
  ///
  /// In bn, this message translates to:
  /// **'পরীক্ষা দিন'**
  String get takeTest;

  /// No description provided for @passingScore.
  ///
  /// In bn, this message translates to:
  /// **'পাস নম্বর {n}%'**
  String passingScore(int n);

  /// No description provided for @check.
  ///
  /// In bn, this message translates to:
  /// **'যাচাই'**
  String get check;

  /// No description provided for @correctAnswer.
  ///
  /// In bn, this message translates to:
  /// **'সঠিক!'**
  String get correctAnswer;

  /// No description provided for @wrongAnswer.
  ///
  /// In bn, this message translates to:
  /// **'ঠিক হয়নি'**
  String get wrongAnswer;

  /// No description provided for @continueLabel.
  ///
  /// In bn, this message translates to:
  /// **'এগিয়ে যান'**
  String get continueLabel;

  /// No description provided for @lessonComplete.
  ///
  /// In bn, this message translates to:
  /// **'পাঠ সম্পন্ন'**
  String get lessonComplete;

  /// No description provided for @xpEarned.
  ///
  /// In bn, this message translates to:
  /// **'+{n} XP'**
  String xpEarned(int n);

  /// No description provided for @reviewCards.
  ///
  /// In bn, this message translates to:
  /// **'কার্ড পুনরাবৃত্তি'**
  String get reviewCards;

  /// No description provided for @dueCount.
  ///
  /// In bn, this message translates to:
  /// **'{n}টি বাকি'**
  String dueCount(int n);

  /// No description provided for @noDue.
  ///
  /// In bn, this message translates to:
  /// **'এখন পুনরাবৃত্তির কিছু নেই'**
  String get noDue;

  /// No description provided for @showAnswer.
  ///
  /// In bn, this message translates to:
  /// **'উত্তর দেখুন'**
  String get showAnswer;

  /// No description provided for @grade0.
  ///
  /// In bn, this message translates to:
  /// **'ভুলে গেছি'**
  String get grade0;

  /// No description provided for @grade3.
  ///
  /// In bn, this message translates to:
  /// **'কঠিন'**
  String get grade3;

  /// No description provided for @grade4.
  ///
  /// In bn, this message translates to:
  /// **'ভালো'**
  String get grade4;

  /// No description provided for @grade5.
  ///
  /// In bn, this message translates to:
  /// **'সহজ'**
  String get grade5;

  /// No description provided for @certificates.
  ///
  /// In bn, this message translates to:
  /// **'সনদপত্র'**
  String get certificates;

  /// No description provided for @share.
  ///
  /// In bn, this message translates to:
  /// **'শেয়ার'**
  String get share;

  /// No description provided for @download.
  ///
  /// In bn, this message translates to:
  /// **'ডাউনলোড'**
  String get download;

  /// No description provided for @verifyAt.
  ///
  /// In bn, this message translates to:
  /// **'যাচাই করুন: {url}'**
  String verifyAt(String url);

  /// No description provided for @testPassed.
  ///
  /// In bn, this message translates to:
  /// **'উত্তীর্ণ'**
  String get testPassed;

  /// No description provided for @testFailed.
  ///
  /// In bn, this message translates to:
  /// **'এখনও উত্তীর্ণ নয়'**
  String get testFailed;

  /// No description provided for @scorePercent.
  ///
  /// In bn, this message translates to:
  /// **'{n}%'**
  String scorePercent(int n);

  /// No description provided for @record.
  ///
  /// In bn, this message translates to:
  /// **'রেকর্ড'**
  String get record;

  /// No description provided for @stopRecording.
  ///
  /// In bn, this message translates to:
  /// **'থামান'**
  String get stopRecording;

  /// No description provided for @listenTarget.
  ///
  /// In bn, this message translates to:
  /// **'শুনুন'**
  String get listenTarget;

  /// No description provided for @selfGood.
  ///
  /// In bn, this message translates to:
  /// **'ঠিক শোনাল'**
  String get selfGood;

  /// No description provided for @selfClose.
  ///
  /// In bn, this message translates to:
  /// **'কাছাকাছি'**
  String get selfClose;

  /// No description provided for @selfPractice.
  ///
  /// In bn, this message translates to:
  /// **'আরও অনুশীলন দরকার'**
  String get selfPractice;

  /// No description provided for @micDenied.
  ///
  /// In bn, this message translates to:
  /// **'রেকর্ড করতে মাইক্রোফোনের অনুমতি দরকার'**
  String get micDenied;

  /// No description provided for @matchHint.
  ///
  /// In bn, this message translates to:
  /// **'বাঁদিকের একটিতে ট্যাপ করুন, তারপর তার জোড়া'**
  String get matchHint;

  /// No description provided for @startLesson.
  ///
  /// In bn, this message translates to:
  /// **'পাঠ শুরু'**
  String get startLesson;

  /// No description provided for @howDidItSound.
  ///
  /// In bn, this message translates to:
  /// **'কেমন শোনাল?'**
  String get howDidItSound;

  /// No description provided for @previousDay.
  ///
  /// In bn, this message translates to:
  /// **'আগের দিন'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In bn, this message translates to:
  /// **'পরের দিন'**
  String get nextDay;

  /// No description provided for @allCategories.
  ///
  /// In bn, this message translates to:
  /// **'সব'**
  String get allCategories;

  /// No description provided for @downloaded.
  ///
  /// In bn, this message translates to:
  /// **'ডাউনলোড করা'**
  String get downloaded;

  /// No description provided for @downloadOffline.
  ///
  /// In bn, this message translates to:
  /// **'অফলাইনের জন্য ডাউনলোড'**
  String get downloadOffline;

  /// No description provided for @removeDownload.
  ///
  /// In bn, this message translates to:
  /// **'ডাউনলোড মুছুন'**
  String get removeDownload;

  /// No description provided for @savedOffline.
  ///
  /// In bn, this message translates to:
  /// **'অফলাইনে সংরক্ষিত'**
  String get savedOffline;

  /// No description provided for @readNow.
  ///
  /// In bn, this message translates to:
  /// **'পড়ুন'**
  String get readNow;

  /// No description provided for @pagesCount.
  ///
  /// In bn, this message translates to:
  /// **'{n} পৃষ্ঠা'**
  String pagesCount(int n);

  /// No description provided for @pageOf.
  ///
  /// In bn, this message translates to:
  /// **'পৃষ্ঠা {page} / {total}'**
  String pageOf(int page, int total);

  /// No description provided for @goToPage.
  ///
  /// In bn, this message translates to:
  /// **'পৃষ্ঠায় যান'**
  String get goToPage;

  /// No description provided for @addBookmark.
  ///
  /// In bn, this message translates to:
  /// **'বুকমার্ক যোগ করুন'**
  String get addBookmark;

  /// No description provided for @bookmarkLabel.
  ///
  /// In bn, this message translates to:
  /// **'লেবেল (ঐচ্ছিক)'**
  String get bookmarkLabel;

  /// No description provided for @noBookmarks.
  ///
  /// In bn, this message translates to:
  /// **'এখনও কোনো বুকমার্ক নেই'**
  String get noBookmarks;

  /// No description provided for @searchInBook.
  ///
  /// In bn, this message translates to:
  /// **'বইয়ের ভেতরে খুঁজুন'**
  String get searchInBook;

  /// No description provided for @recentlyRead.
  ///
  /// In bn, this message translates to:
  /// **'সম্প্রতি পড়া'**
  String get recentlyRead;

  /// No description provided for @previousPage.
  ///
  /// In bn, this message translates to:
  /// **'আগের পৃষ্ঠা'**
  String get previousPage;

  /// No description provided for @nextPage.
  ///
  /// In bn, this message translates to:
  /// **'পরের পৃষ্ঠা'**
  String get nextPage;

  /// No description provided for @pageN.
  ///
  /// In bn, this message translates to:
  /// **'পৃষ্ঠা {n}'**
  String pageN(int n);

  /// No description provided for @tithi.
  ///
  /// In bn, this message translates to:
  /// **'তিথি'**
  String get tithi;

  /// No description provided for @nakshatra.
  ///
  /// In bn, this message translates to:
  /// **'নক্ষত্র'**
  String get nakshatra;

  /// No description provided for @sunrise.
  ///
  /// In bn, this message translates to:
  /// **'সূর্যোদয়'**
  String get sunrise;

  /// No description provided for @sunset.
  ///
  /// In bn, this message translates to:
  /// **'সূর্যাস্ত'**
  String get sunset;

  /// No description provided for @moonrise.
  ///
  /// In bn, this message translates to:
  /// **'চন্দ্রোদয়'**
  String get moonrise;

  /// No description provided for @moonset.
  ///
  /// In bn, this message translates to:
  /// **'চন্দ্রাস্ত'**
  String get moonset;

  /// No description provided for @rahuKaal.
  ///
  /// In bn, this message translates to:
  /// **'রাহুকাল'**
  String get rahuKaal;

  /// No description provided for @untilTime.
  ///
  /// In bn, this message translates to:
  /// **'{time} পর্যন্ত'**
  String untilTime(String time);

  /// No description provided for @festivalsTitle.
  ///
  /// In bn, this message translates to:
  /// **'উৎসব'**
  String get festivalsTitle;

  /// No description provided for @upcomingTitle.
  ///
  /// In bn, this message translates to:
  /// **'আসন্ন'**
  String get upcomingTitle;

  /// No description provided for @follow.
  ///
  /// In bn, this message translates to:
  /// **'অনুসরণ করুন'**
  String get follow;

  /// No description provided for @following.
  ///
  /// In bn, this message translates to:
  /// **'অনুসরণ করছেন'**
  String get following;

  /// No description provided for @festivalReminders.
  ///
  /// In bn, this message translates to:
  /// **'উৎসব রিমাইন্ডার'**
  String get festivalReminders;

  /// No description provided for @remindFestivals.
  ///
  /// In bn, this message translates to:
  /// **'কোন উৎসবের রিমাইন্ডার'**
  String get remindFestivals;

  /// No description provided for @festivalsAll.
  ///
  /// In bn, this message translates to:
  /// **'সব'**
  String get festivalsAll;

  /// No description provided for @festivalsFollowed.
  ///
  /// In bn, this message translates to:
  /// **'অনুসৃত'**
  String get festivalsFollowed;

  /// No description provided for @festivalsNone.
  ///
  /// In bn, this message translates to:
  /// **'কোনোটি নয়'**
  String get festivalsNone;

  /// No description provided for @ekadashi.
  ///
  /// In bn, this message translates to:
  /// **'একাদশী'**
  String get ekadashi;

  /// No description provided for @purnima.
  ///
  /// In bn, this message translates to:
  /// **'পূর্ণিমা'**
  String get purnima;

  /// No description provided for @amavasya.
  ///
  /// In bn, this message translates to:
  /// **'অমাবস্যা'**
  String get amavasya;

  /// No description provided for @daysBeforeN.
  ///
  /// In bn, this message translates to:
  /// **'{n} দিন আগে'**
  String daysBeforeN(int n);

  /// No description provided for @onTheDay.
  ///
  /// In bn, this message translates to:
  /// **'সেদিনই'**
  String get onTheDay;

  /// No description provided for @reminderTime.
  ///
  /// In bn, this message translates to:
  /// **'রিমাইন্ডারের সময়'**
  String get reminderTime;

  /// No description provided for @reminderToday.
  ///
  /// In bn, this message translates to:
  /// **'আজ'**
  String get reminderToday;

  /// No description provided for @reminderInDays.
  ///
  /// In bn, this message translates to:
  /// **'{n} দিন পর'**
  String reminderInDays(int n);

  /// No description provided for @previousMonth.
  ///
  /// In bn, this message translates to:
  /// **'আগের মাস'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In bn, this message translates to:
  /// **'পরের মাস'**
  String get nextMonth;

  /// No description provided for @nextOn.
  ///
  /// In bn, this message translates to:
  /// **'পরবর্তী: {date}'**
  String nextOn(String date);

  /// No description provided for @dateNotAnnounced.
  ///
  /// In bn, this message translates to:
  /// **'তারিখ ঘোষিত হয়নি'**
  String get dateNotAnnounced;

  /// No description provided for @noPanjikaDay.
  ///
  /// In bn, this message translates to:
  /// **'এই দিনের পঞ্জিকা নেই'**
  String get noPanjikaDay;

  /// No description provided for @localRemindersNote.
  ///
  /// In bn, this message translates to:
  /// **'রিমাইন্ডার এই ডিভাইসে নির্ধারিত হয়'**
  String get localRemindersNote;

  /// No description provided for @signInToFollow.
  ///
  /// In bn, this message translates to:
  /// **'উৎসব অনুসরণ করতে সাইন ইন করুন'**
  String get signInToFollow;

  /// No description provided for @goToToday.
  ///
  /// In bn, this message translates to:
  /// **'আজকের দিনে যান'**
  String get goToToday;

  /// No description provided for @discover.
  ///
  /// In bn, this message translates to:
  /// **'আবিষ্কার'**
  String get discover;

  /// No description provided for @favorites.
  ///
  /// In bn, this message translates to:
  /// **'প্রিয়'**
  String get favorites;

  /// No description provided for @playlists.
  ///
  /// In bn, this message translates to:
  /// **'প্লেলিস্ট'**
  String get playlists;

  /// No description provided for @downloads.
  ///
  /// In bn, this message translates to:
  /// **'ডাউনলোড'**
  String get downloads;

  /// No description provided for @popular.
  ///
  /// In bn, this message translates to:
  /// **'জনপ্রিয়'**
  String get popular;

  /// No description provided for @albums.
  ///
  /// In bn, this message translates to:
  /// **'অ্যালবাম'**
  String get albums;

  /// No description provided for @recentlyPlayed.
  ///
  /// In bn, this message translates to:
  /// **'সম্প্রতি শোনা'**
  String get recentlyPlayed;

  /// No description provided for @playAll.
  ///
  /// In bn, this message translates to:
  /// **'সব বাজান'**
  String get playAll;

  /// No description provided for @addToFavorites.
  ///
  /// In bn, this message translates to:
  /// **'প্রিয়তে যোগ করুন'**
  String get addToFavorites;

  /// No description provided for @removeFromFavorites.
  ///
  /// In bn, this message translates to:
  /// **'প্রিয় থেকে সরান'**
  String get removeFromFavorites;

  /// No description provided for @addToPlaylist.
  ///
  /// In bn, this message translates to:
  /// **'প্লেলিস্টে যোগ করুন'**
  String get addToPlaylist;

  /// No description provided for @newPlaylist.
  ///
  /// In bn, this message translates to:
  /// **'নতুন প্লেলিস্ট'**
  String get newPlaylist;

  /// No description provided for @renamePlaylist.
  ///
  /// In bn, this message translates to:
  /// **'নাম বদলান'**
  String get renamePlaylist;

  /// No description provided for @removeFromPlaylist.
  ///
  /// In bn, this message translates to:
  /// **'প্লেলিস্ট থেকে সরান'**
  String get removeFromPlaylist;

  /// No description provided for @addedToPlaylist.
  ///
  /// In bn, this message translates to:
  /// **'{name}-এ যোগ হয়েছে'**
  String addedToPlaylist(String name);

  /// No description provided for @trackDetails.
  ///
  /// In bn, this message translates to:
  /// **'বিস্তারিত'**
  String get trackDetails;

  /// No description provided for @searchBhajans.
  ///
  /// In bn, this message translates to:
  /// **'ভজন খুঁজুন'**
  String get searchBhajans;

  /// No description provided for @tracksN.
  ///
  /// In bn, this message translates to:
  /// **'{n}টি গান'**
  String tracksN(int n);

  /// No description provided for @signInForPlaylists.
  ///
  /// In bn, this message translates to:
  /// **'প্রিয় ও প্লেলিস্টের জন্য সাইন ইন করুন'**
  String get signInForPlaylists;

  /// No description provided for @downloadsUnsupported.
  ///
  /// In bn, this message translates to:
  /// **'এই ডিভাইসে অফলাইন ডাউনলোড নেই'**
  String get downloadsUnsupported;

  /// No description provided for @moreActions.
  ///
  /// In bn, this message translates to:
  /// **'আরও'**
  String get moreActions;

  /// No description provided for @chatTitle.
  ///
  /// In bn, this message translates to:
  /// **'শাস্ত্র নিয়ে প্রশ্ন করুন'**
  String get chatTitle;

  /// No description provided for @chatIntro.
  ///
  /// In bn, this message translates to:
  /// **'উত্তর শুধু অনুমোদিত উৎস থেকে, উদ্ধৃতিসহ। উৎসে না থাকলে উত্তরে তা-ই বলা হয়।'**
  String get chatIntro;

  /// No description provided for @chatPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'প্রশ্ন লিখুন'**
  String get chatPlaceholder;

  /// No description provided for @chatSend.
  ///
  /// In bn, this message translates to:
  /// **'জিজ্ঞাসা'**
  String get chatSend;

  /// No description provided for @chatTraditions.
  ///
  /// In bn, this message translates to:
  /// **'সম্প্রদায়'**
  String get chatTraditions;

  /// No description provided for @chatSources.
  ///
  /// In bn, this message translates to:
  /// **'উৎস'**
  String get chatSources;

  /// No description provided for @chatHelpful.
  ///
  /// In bn, this message translates to:
  /// **'সহায়ক'**
  String get chatHelpful;

  /// No description provided for @chatNotHelpful.
  ///
  /// In bn, this message translates to:
  /// **'সহায়ক নয়'**
  String get chatNotHelpful;

  /// No description provided for @chatFlag.
  ///
  /// In bn, this message translates to:
  /// **'উত্তর রিপোর্ট করুন'**
  String get chatFlag;

  /// No description provided for @chatFlagReason.
  ///
  /// In bn, this message translates to:
  /// **'উত্তরে কী ভুল?'**
  String get chatFlagReason;

  /// No description provided for @chatFlagged.
  ///
  /// In bn, this message translates to:
  /// **'রিপোর্ট হয়েছে। একজন পর্যালোচক দেখবেন।'**
  String get chatFlagged;

  /// No description provided for @chatConversations.
  ///
  /// In bn, this message translates to:
  /// **'আগের কথোপকথন'**
  String get chatConversations;

  /// No description provided for @chatNew.
  ///
  /// In bn, this message translates to:
  /// **'নতুন কথোপকথন'**
  String get chatNew;

  /// No description provided for @chatThinking.
  ///
  /// In bn, this message translates to:
  /// **'উৎসে খোঁজা হচ্ছে…'**
  String get chatThinking;

  /// No description provided for @chatRateLimited.
  ///
  /// In bn, this message translates to:
  /// **'অল্প সময়ে অনেক প্রশ্ন করেছেন। কিছুক্ষণ পরে আবার চেষ্টা করুন।'**
  String get chatRateLimited;

  /// No description provided for @chatStop.
  ///
  /// In bn, this message translates to:
  /// **'থামান'**
  String get chatStop;

  /// No description provided for @chatStopped.
  ///
  /// In bn, this message translates to:
  /// **'থামানো হয়েছে।'**
  String get chatStopped;

  /// No description provided for @chatScope.
  ///
  /// In bn, this message translates to:
  /// **'গীতা, উপনিষদ ও লাইব্রেরির অন্যান্য গ্রন্থ নিয়ে প্রশ্ন করুন। জ্যোতিষ, পূজাবিধি বা ব্রতকথার মতো বিষয় এই সহায়কের আওতার বাইরে।'**
  String get chatScope;

  /// No description provided for @chatCitation.
  ///
  /// In bn, this message translates to:
  /// **'উৎস {n}'**
  String chatCitation(int n);

  /// No description provided for @chatNotFoundHelp.
  ///
  /// In bn, this message translates to:
  /// **'অন্যভাবে লিখে দেখুন, বা নির্দিষ্ট গ্রন্থ বা শ্লোক নিয়ে জিজ্ঞাসা করুন।'**
  String get chatNotFoundHelp;

  /// No description provided for @chatPage.
  ///
  /// In bn, this message translates to:
  /// **'পৃ.'**
  String get chatPage;

  /// No description provided for @chatNoConversations.
  ///
  /// In bn, this message translates to:
  /// **'এখনও কোনো কথোপকথন নেই।'**
  String get chatNoConversations;

  /// No description provided for @chatUntitled.
  ///
  /// In bn, this message translates to:
  /// **'শিরোনামহীন'**
  String get chatUntitled;

  /// No description provided for @tradGeneral.
  ///
  /// In bn, this message translates to:
  /// **'সাধারণ'**
  String get tradGeneral;

  /// No description provided for @tradVaishnava.
  ///
  /// In bn, this message translates to:
  /// **'বৈষ্ণব'**
  String get tradVaishnava;

  /// No description provided for @tradShaiva.
  ///
  /// In bn, this message translates to:
  /// **'শৈব'**
  String get tradShaiva;

  /// No description provided for @tradShakta.
  ///
  /// In bn, this message translates to:
  /// **'শাক্ত'**
  String get tradShakta;

  /// No description provided for @tradSmarta.
  ///
  /// In bn, this message translates to:
  /// **'স্মার্ত'**
  String get tradSmarta;

  /// No description provided for @tradAdvaita.
  ///
  /// In bn, this message translates to:
  /// **'অদ্বৈত'**
  String get tradAdvaita;

  /// No description provided for @tradDvaita.
  ///
  /// In bn, this message translates to:
  /// **'দ্বৈত'**
  String get tradDvaita;

  /// No description provided for @tradVishishtadvaita.
  ///
  /// In bn, this message translates to:
  /// **'বিশিষ্টাদ্বৈত'**
  String get tradVishishtadvaita;

  /// No description provided for @namesTitle.
  ///
  /// In bn, this message translates to:
  /// **'শিশুর নাম'**
  String get namesTitle;

  /// No description provided for @namesLetter.
  ///
  /// In bn, this message translates to:
  /// **'প্রথম অক্ষর'**
  String get namesLetter;

  /// No description provided for @namesGender.
  ///
  /// In bn, this message translates to:
  /// **'লিঙ্গ'**
  String get namesGender;

  /// No description provided for @namesGenderBoy.
  ///
  /// In bn, this message translates to:
  /// **'ছেলে'**
  String get namesGenderBoy;

  /// No description provided for @namesGenderGirl.
  ///
  /// In bn, this message translates to:
  /// **'মেয়ে'**
  String get namesGenderGirl;

  /// No description provided for @namesGenderUnisex.
  ///
  /// In bn, this message translates to:
  /// **'উভয়'**
  String get namesGenderUnisex;

  /// No description provided for @namesNakshatra.
  ///
  /// In bn, this message translates to:
  /// **'নক্ষত্র'**
  String get namesNakshatra;

  /// No description provided for @namesRashi.
  ///
  /// In bn, this message translates to:
  /// **'রাশি'**
  String get namesRashi;

  /// No description provided for @namesOrigin.
  ///
  /// In bn, this message translates to:
  /// **'উৎপত্তি'**
  String get namesOrigin;

  /// No description provided for @namesMeaning.
  ///
  /// In bn, this message translates to:
  /// **'অর্থ'**
  String get namesMeaning;

  /// No description provided for @namesShareList.
  ///
  /// In bn, this message translates to:
  /// **'প্রিয় নামগুলো শেয়ার করুন'**
  String get namesShareList;

  /// No description provided for @namesShared.
  ///
  /// In bn, this message translates to:
  /// **'শেয়ার করা তালিকা'**
  String get namesShared;

  /// No description provided for @namesSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'অক্ষর, নক্ষত্র ও উৎস অনুযায়ী অর্থবহ নাম'**
  String get namesSubtitle;

  /// No description provided for @namesSearch.
  ///
  /// In bn, this message translates to:
  /// **'নাম বা অর্থ খুঁজুন'**
  String get namesSearch;

  /// No description provided for @namesScript.
  ///
  /// In bn, this message translates to:
  /// **'লিপি'**
  String get namesScript;

  /// No description provided for @namesClear.
  ///
  /// In bn, this message translates to:
  /// **'ফিল্টার মুছুন ({n})'**
  String namesClear(int n);

  /// No description provided for @namesEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এই ফিল্টারে কোনো নাম নেই।'**
  String get namesEmpty;

  /// No description provided for @namesSyllables.
  ///
  /// In bn, this message translates to:
  /// **'প্রচলিত শুরুর ধ্বনি: {list}'**
  String namesSyllables(String list);

  /// No description provided for @namesNoFavorites.
  ///
  /// In bn, this message translates to:
  /// **'এখনও কোনো প্রিয় নাম নেই। নামের হৃদয় চিহ্নে চাপুন।'**
  String get namesNoFavorites;

  /// No description provided for @namesListTitle.
  ///
  /// In bn, this message translates to:
  /// **'তালিকার শিরোনাম'**
  String get namesListTitle;

  /// No description provided for @namesSharedCount.
  ///
  /// In bn, this message translates to:
  /// **'{n}টি নাম · শেয়ার {date}'**
  String namesSharedCount(int n, String date);

  /// No description provided for @namesSignInToSave.
  ///
  /// In bn, this message translates to:
  /// **'পছন্দের নাম রাখতে সাইন ইন করুন।'**
  String get namesSignInToSave;

  /// No description provided for @namesOriginSanskrit.
  ///
  /// In bn, this message translates to:
  /// **'সংস্কৃত'**
  String get namesOriginSanskrit;

  /// No description provided for @namesOriginBengali.
  ///
  /// In bn, this message translates to:
  /// **'বাংলা'**
  String get namesOriginBengali;

  /// No description provided for @namesOriginHindi.
  ///
  /// In bn, this message translates to:
  /// **'হিন্দি'**
  String get namesOriginHindi;

  /// No description provided for @namesOriginTamil.
  ///
  /// In bn, this message translates to:
  /// **'তামিল'**
  String get namesOriginTamil;

  /// No description provided for @namesOriginTelugu.
  ///
  /// In bn, this message translates to:
  /// **'তেলুগু'**
  String get namesOriginTelugu;

  /// No description provided for @namesOriginMarathi.
  ///
  /// In bn, this message translates to:
  /// **'মারাঠি'**
  String get namesOriginMarathi;

  /// No description provided for @namesOriginGujarati.
  ///
  /// In bn, this message translates to:
  /// **'গুজরাটি'**
  String get namesOriginGujarati;

  /// No description provided for @namesOriginOther.
  ///
  /// In bn, this message translates to:
  /// **'অন্যান্য'**
  String get namesOriginOther;

  /// No description provided for @linkCopied.
  ///
  /// In bn, this message translates to:
  /// **'লিংক কপি হয়েছে'**
  String get linkCopied;

  /// No description provided for @quizTitle.
  ///
  /// In bn, this message translates to:
  /// **'কুইজ'**
  String get quizTitle;

  /// No description provided for @quizDaily.
  ///
  /// In bn, this message translates to:
  /// **'আজকের কুইজ'**
  String get quizDaily;

  /// No description provided for @quizTopics.
  ///
  /// In bn, this message translates to:
  /// **'বিষয়'**
  String get quizTopics;

  /// No description provided for @quizQuestions.
  ///
  /// In bn, this message translates to:
  /// **'{n}টি প্রশ্ন'**
  String quizQuestions(int n);

  /// No description provided for @quizStart.
  ///
  /// In bn, this message translates to:
  /// **'কুইজ শুরু'**
  String get quizStart;

  /// No description provided for @quizQuestion.
  ///
  /// In bn, this message translates to:
  /// **'{total}টির মধ্যে {n} নম্বর প্রশ্ন'**
  String quizQuestion(int n, int total);

  /// No description provided for @quizFinish.
  ///
  /// In bn, this message translates to:
  /// **'ফলাফল দেখুন'**
  String get quizFinish;

  /// No description provided for @quizResult.
  ///
  /// In bn, this message translates to:
  /// **'{total}টির মধ্যে {correct}টি সঠিক'**
  String quizResult(int correct, int total);

  /// No description provided for @quizXpEarned.
  ///
  /// In bn, this message translates to:
  /// **'+{n} XP'**
  String quizXpEarned(int n);

  /// No description provided for @quizHistory.
  ///
  /// In bn, this message translates to:
  /// **'ইতিহাস'**
  String get quizHistory;

  /// No description provided for @quizLeaderboards.
  ///
  /// In bn, this message translates to:
  /// **'লিডারবোর্ড'**
  String get quizLeaderboards;

  /// No description provided for @quizBadges.
  ///
  /// In bn, this message translates to:
  /// **'ব্যাজ'**
  String get quizBadges;

  /// No description provided for @quizTimeLeft.
  ///
  /// In bn, this message translates to:
  /// **'{n} সেকেন্ড বাকি'**
  String quizTimeLeft(int n);

  /// No description provided for @quizSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'যা শিখেছেন যাচাই করুন, XP অর্জন করুন'**
  String get quizSubtitle;

  /// No description provided for @quizSignIn.
  ///
  /// In bn, this message translates to:
  /// **'কুইজ দিতে, XP ও ব্যাজ পেতে সাইন ইন করুন।'**
  String get quizSignIn;

  /// No description provided for @quizNoDaily.
  ///
  /// In bn, this message translates to:
  /// **'আজ কোনো দৈনিক কুইজ নেই।'**
  String get quizNoDaily;

  /// No description provided for @quizDoneToday.
  ///
  /// In bn, this message translates to:
  /// **'আজ সম্পন্ন'**
  String get quizDoneToday;

  /// No description provided for @quizCategories.
  ///
  /// In bn, this message translates to:
  /// **'বিভাগ'**
  String get quizCategories;

  /// No description provided for @quizNoTopics.
  ///
  /// In bn, this message translates to:
  /// **'এই বিভাগে এখনও কুইজ নেই।'**
  String get quizNoTopics;

  /// No description provided for @quizBest.
  ///
  /// In bn, this message translates to:
  /// **'সেরা {n}%'**
  String quizBest(int n);

  /// No description provided for @quizDifficultyEasy.
  ///
  /// In bn, this message translates to:
  /// **'সহজ'**
  String get quizDifficultyEasy;

  /// No description provided for @quizDifficultyMedium.
  ///
  /// In bn, this message translates to:
  /// **'মাঝারি'**
  String get quizDifficultyMedium;

  /// No description provided for @quizDifficultyHard.
  ///
  /// In bn, this message translates to:
  /// **'কঠিন'**
  String get quizDifficultyHard;

  /// No description provided for @quizLevel.
  ///
  /// In bn, this message translates to:
  /// **'স্তর {n}'**
  String quizLevel(int n);

  /// No description provided for @quizXpTotal.
  ///
  /// In bn, this message translates to:
  /// **'{n} XP'**
  String quizXpTotal(int n);

  /// No description provided for @quizToNext.
  ///
  /// In bn, this message translates to:
  /// **'পরের স্তরে যেতে {n} XP'**
  String quizToNext(int n);

  /// No description provided for @quizStreak.
  ///
  /// In bn, this message translates to:
  /// **'{n} দিনের ধারা'**
  String quizStreak(int n);

  /// No description provided for @quizLongest.
  ///
  /// In bn, this message translates to:
  /// **'সেরা: {n} দিন'**
  String quizLongest(int n);

  /// No description provided for @quizBadgeCount.
  ///
  /// In bn, this message translates to:
  /// **'{n}/{total} ব্যাজ'**
  String quizBadgeCount(int n, int total);

  /// No description provided for @quizTimed.
  ///
  /// In bn, this message translates to:
  /// **'{n} মিনিট সময়'**
  String quizTimed(int n);

  /// No description provided for @quizRules.
  ///
  /// In bn, this message translates to:
  /// **'প্রতিটি প্রশ্নে একটি উত্তর বাছুন। শেষ করার আগে পিছনে যেতে পারবেন। প্রতিটি কুইজের প্রথম চেষ্টায় XP মেলে।'**
  String get quizRules;

  /// No description provided for @quizAnswered.
  ///
  /// In bn, this message translates to:
  /// **'{n}/{total} উত্তর দেওয়া'**
  String quizAnswered(int n, int total);

  /// No description provided for @quizLate.
  ///
  /// In bn, this message translates to:
  /// **'সময় শেষ হয়েছিল: XP নেই'**
  String get quizLate;

  /// No description provided for @quizNoXp.
  ///
  /// In bn, this message translates to:
  /// **'এবার XP নেই'**
  String get quizNoXp;

  /// No description provided for @quizNewBadges.
  ///
  /// In bn, this message translates to:
  /// **'নতুন ব্যাজ!'**
  String get quizNewBadges;

  /// No description provided for @quizRetry.
  ///
  /// In bn, this message translates to:
  /// **'আবার চেষ্টা'**
  String get quizRetry;

  /// No description provided for @quizMore.
  ///
  /// In bn, this message translates to:
  /// **'আরও কুইজ'**
  String get quizMore;

  /// No description provided for @quizReview.
  ///
  /// In bn, this message translates to:
  /// **'উত্তর দেখুন'**
  String get quizReview;

  /// No description provided for @quizYourAnswer.
  ///
  /// In bn, this message translates to:
  /// **'আপনার উত্তর: {a}'**
  String quizYourAnswer(String a);

  /// No description provided for @quizCorrectAnswer.
  ///
  /// In bn, this message translates to:
  /// **'সঠিক উত্তর: {a}'**
  String quizCorrectAnswer(String a);

  /// No description provided for @quizSkipped.
  ///
  /// In bn, this message translates to:
  /// **'উত্তর দেওয়া হয়নি'**
  String get quizSkipped;

  /// No description provided for @quizNoHistory.
  ///
  /// In bn, this message translates to:
  /// **'এখনও কোনো কুইজ দেওয়া হয়নি।'**
  String get quizNoHistory;

  /// No description provided for @quizNoBadges.
  ///
  /// In bn, this message translates to:
  /// **'এখনও কোনো ব্যাজ নেই।'**
  String get quizNoBadges;

  /// No description provided for @quizEarnedOn.
  ///
  /// In bn, this message translates to:
  /// **'{date}-এ অর্জিত'**
  String quizEarnedOn(String date);

  /// No description provided for @quizLocked.
  ///
  /// In bn, this message translates to:
  /// **'এখনও অর্জিত হয়নি'**
  String get quizLocked;

  /// No description provided for @quizBoardNote.
  ///
  /// In bn, this message translates to:
  /// **'লিডারবোর্ড শুধু কুইজ ও সংস্কৃত শেখার জন্য, দৈনিক সাধনার জন্য নয়।'**
  String get quizBoardNote;

  /// No description provided for @quizBoardSource.
  ///
  /// In bn, this message translates to:
  /// **'বোর্ড'**
  String get quizBoardSource;

  /// No description provided for @quizBoardPeriod.
  ///
  /// In bn, this message translates to:
  /// **'সময়কাল'**
  String get quizBoardPeriod;

  /// No description provided for @quizYourRank.
  ///
  /// In bn, this message translates to:
  /// **'আপনার স্থান: #{rank} · {xp} XP'**
  String quizYourRank(int rank, int xp);

  /// No description provided for @quizNotRanked.
  ///
  /// In bn, this message translates to:
  /// **'এই বোর্ডে আসতে XP অর্জন করুন।'**
  String get quizNotRanked;

  /// No description provided for @quizEmptyBoard.
  ///
  /// In bn, this message translates to:
  /// **'এই বোর্ডে এখনও কেউ নেই।'**
  String get quizEmptyBoard;

  /// No description provided for @quizPlayer.
  ///
  /// In bn, this message translates to:
  /// **'নাম'**
  String get quizPlayer;

  /// No description provided for @leaderboardQuiz.
  ///
  /// In bn, this message translates to:
  /// **'কুইজ'**
  String get leaderboardQuiz;

  /// No description provided for @leaderboardSanskrit.
  ///
  /// In bn, this message translates to:
  /// **'সংস্কৃত'**
  String get leaderboardSanskrit;

  /// No description provided for @leaderboardWeek.
  ///
  /// In bn, this message translates to:
  /// **'এই সপ্তাহ'**
  String get leaderboardWeek;

  /// No description provided for @leaderboardAll.
  ///
  /// In bn, this message translates to:
  /// **'সর্বকালের'**
  String get leaderboardAll;

  /// No description provided for @leaderboardYou.
  ///
  /// In bn, this message translates to:
  /// **'আপনি'**
  String get leaderboardYou;

  /// No description provided for @kidsTitle.
  ///
  /// In bn, this message translates to:
  /// **'ছোটদের কোণ'**
  String get kidsTitle;

  /// No description provided for @kidsGate.
  ///
  /// In bn, this message translates to:
  /// **'বড়দের জিজ্ঞাসা করো'**
  String get kidsGate;

  /// No description provided for @kidsGateHelp.
  ///
  /// In bn, this message translates to:
  /// **'চালিয়ে যেতে এর উত্তর দিন।'**
  String get kidsGateHelp;

  /// No description provided for @kidsPin.
  ///
  /// In bn, this message translates to:
  /// **'অভিভাবকের পিন'**
  String get kidsPin;

  /// No description provided for @kidsSetPin.
  ///
  /// In bn, this message translates to:
  /// **'অভিভাবকের পিন ঠিক করুন'**
  String get kidsSetPin;

  /// No description provided for @kidsMoral.
  ///
  /// In bn, this message translates to:
  /// **'শিক্ষা'**
  String get kidsMoral;

  /// No description provided for @kidsQuiz.
  ///
  /// In bn, this message translates to:
  /// **'ছোট্ট কুইজ'**
  String get kidsQuiz;

  /// No description provided for @kidsReadMinutes.
  ///
  /// In bn, this message translates to:
  /// **'{n} মিনিটের পাঠ'**
  String kidsReadMinutes(int n);

  /// No description provided for @kidsAge.
  ///
  /// In bn, this message translates to:
  /// **'বয়স {min}–{max}'**
  String kidsAge(int min, int max);

  /// No description provided for @kidsSettings.
  ///
  /// In bn, this message translates to:
  /// **'অভিভাবকের সেটিংস'**
  String get kidsSettings;

  /// No description provided for @kidsChildAge.
  ///
  /// In bn, this message translates to:
  /// **'শিশুর বয়স'**
  String get kidsChildAge;

  /// No description provided for @kidsDailyLimit.
  ///
  /// In bn, this message translates to:
  /// **'দৈনিক সীমা (মিনিট)'**
  String get kidsDailyLimit;

  /// No description provided for @kidsSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'শিশুদের জন্য জ্ঞান ও সাহসের গল্প'**
  String get kidsSubtitle;

  /// No description provided for @kidsParents.
  ///
  /// In bn, this message translates to:
  /// **'অভিভাবকদের জন্য'**
  String get kidsParents;

  /// No description provided for @kidsAgeFilter.
  ///
  /// In bn, this message translates to:
  /// **'বয়স'**
  String get kidsAgeFilter;

  /// No description provided for @kidsAgeN.
  ///
  /// In bn, this message translates to:
  /// **'{n} বছর'**
  String kidsAgeN(int n);

  /// No description provided for @kidsEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এই বয়সের জন্য এখনও গল্প নেই।'**
  String get kidsEmpty;

  /// No description provided for @kidsDone.
  ///
  /// In bn, this message translates to:
  /// **'শেষ'**
  String get kidsDone;

  /// No description provided for @kidsContinue.
  ///
  /// In bn, this message translates to:
  /// **'চালিয়ে যাও'**
  String get kidsContinue;

  /// No description provided for @kidsListen.
  ///
  /// In bn, this message translates to:
  /// **'গল্পটি শোনো'**
  String get kidsListen;

  /// No description provided for @kidsPageOf.
  ///
  /// In bn, this message translates to:
  /// **'পাতা {n} / {total}'**
  String kidsPageOf(int n, int total);

  /// No description provided for @kidsScore.
  ///
  /// In bn, this message translates to:
  /// **'{total}টির মধ্যে {n}টি ঠিক!'**
  String kidsScore(int n, int total);

  /// No description provided for @kidsMoreStories.
  ///
  /// In bn, this message translates to:
  /// **'আরও গল্প'**
  String get kidsMoreStories;

  /// No description provided for @kidsBackToStory.
  ///
  /// In bn, this message translates to:
  /// **'গল্পে ফিরে যাও'**
  String get kidsBackToStory;

  /// No description provided for @kidsCheck.
  ///
  /// In bn, this message translates to:
  /// **'উত্তর মিলিয়ে দেখো'**
  String get kidsCheck;

  /// No description provided for @kidsAnswer.
  ///
  /// In bn, this message translates to:
  /// **'উত্তর'**
  String get kidsAnswer;

  /// No description provided for @kidsWrongAnswer.
  ///
  /// In bn, this message translates to:
  /// **'ঠিক হয়নি। এই নতুন প্রশ্নটি দেখুন।'**
  String get kidsWrongAnswer;

  /// No description provided for @kidsWrongPin.
  ///
  /// In bn, this message translates to:
  /// **'ভুল পিন। আর {n} বার চেষ্টা করা যাবে।'**
  String kidsWrongPin(int n);

  /// No description provided for @kidsPinLocked.
  ///
  /// In bn, this message translates to:
  /// **'অনেকবার ভুল পিন। কয়েক মিনিট পরে চেষ্টা করুন।'**
  String get kidsPinLocked;

  /// No description provided for @kidsKidMode.
  ///
  /// In bn, this message translates to:
  /// **'শিশু মোড'**
  String get kidsKidMode;

  /// No description provided for @kidsKidModeHelp.
  ///
  /// In bn, this message translates to:
  /// **'শিশু মোডে এই ডিভাইসে শুধু শিশুদের অংশ দেখা যায়। বের হতে অভিভাবকের অনুমতি লাগে।'**
  String get kidsKidModeHelp;

  /// No description provided for @kidsStartKidMode.
  ///
  /// In bn, this message translates to:
  /// **'শিশু মোড চালু করুন'**
  String get kidsStartKidMode;

  /// No description provided for @kidsExitKidMode.
  ///
  /// In bn, this message translates to:
  /// **'শিশু মোড বন্ধ করুন'**
  String get kidsExitKidMode;

  /// No description provided for @kidsSignInForSettings.
  ///
  /// In bn, this message translates to:
  /// **'পিন, শিশুর বয়স ও দৈনিক সীমা ঠিক করতে সাইন ইন করুন।'**
  String get kidsSignInForSettings;

  /// No description provided for @kidsNoLimit.
  ///
  /// In bn, this message translates to:
  /// **'সীমা নেই'**
  String get kidsNoLimit;

  /// No description provided for @kidsPinSet.
  ///
  /// In bn, this message translates to:
  /// **'পিন সেট করা আছে। শুধু পিন দিয়েই অভিভাবক অংশ খোলে।'**
  String get kidsPinSet;

  /// No description provided for @kidsPinHelp.
  ///
  /// In bn, this message translates to:
  /// **'পিন না থাকলে একটি বড়দের অঙ্ক দিয়ে অভিভাবক অংশ খোলে।'**
  String get kidsPinHelp;

  /// No description provided for @kidsChangePin.
  ///
  /// In bn, this message translates to:
  /// **'নতুন পিন'**
  String get kidsChangePin;

  /// No description provided for @kidsPinRule.
  ///
  /// In bn, this message translates to:
  /// **'৪–৬ অঙ্ক'**
  String get kidsPinRule;

  /// No description provided for @kidsRemovePin.
  ///
  /// In bn, this message translates to:
  /// **'পিন সরান'**
  String get kidsRemovePin;

  /// No description provided for @kidsPinWillClear.
  ///
  /// In bn, this message translates to:
  /// **'সংরক্ষণ করলে পিন সরে যাবে'**
  String get kidsPinWillClear;

  /// No description provided for @kidsRemovePinConfirm.
  ///
  /// In bn, this message translates to:
  /// **'অভিভাবক পিন সরাবেন? তার বদলে অঙ্কের প্রশ্ন ব্যবহার হবে।'**
  String get kidsRemovePinConfirm;

  /// No description provided for @kidsTimeLeft.
  ///
  /// In bn, this message translates to:
  /// **'আজ আর {n} মিনিট'**
  String kidsTimeLeft(int n);

  /// No description provided for @kidsTimeUp.
  ///
  /// In bn, this message translates to:
  /// **'আজকের গল্পের সময় শেষ'**
  String get kidsTimeUp;

  /// No description provided for @kidsTimeUpHelp.
  ///
  /// In bn, this message translates to:
  /// **'কাল আবার এসো! বড়রা সীমা বদলাতে পারেন।'**
  String get kidsTimeUpHelp;

  /// No description provided for @submit.
  ///
  /// In bn, this message translates to:
  /// **'জমা দিন'**
  String get submit;

  /// No description provided for @templesTitle.
  ///
  /// In bn, this message translates to:
  /// **'মন্দির'**
  String get templesTitle;

  /// No description provided for @templesNearMe.
  ///
  /// In bn, this message translates to:
  /// **'আমার কাছে'**
  String get templesNearMe;

  /// No description provided for @templesMap.
  ///
  /// In bn, this message translates to:
  /// **'মানচিত্র'**
  String get templesMap;

  /// No description provided for @templesList.
  ///
  /// In bn, this message translates to:
  /// **'তালিকা'**
  String get templesList;

  /// No description provided for @templesArati.
  ///
  /// In bn, this message translates to:
  /// **'আরতির সময়'**
  String get templesArati;

  /// No description provided for @templesContact.
  ///
  /// In bn, this message translates to:
  /// **'যোগাযোগ'**
  String get templesContact;

  /// No description provided for @templesDirections.
  ///
  /// In bn, this message translates to:
  /// **'পথনির্দেশ'**
  String get templesDirections;

  /// No description provided for @templesVerified.
  ///
  /// In bn, this message translates to:
  /// **'যাচাইকৃত'**
  String get templesVerified;

  /// No description provided for @templesSubmit.
  ///
  /// In bn, this message translates to:
  /// **'মন্দির যোগ করুন'**
  String get templesSubmit;

  /// No description provided for @templesSubmitHelp.
  ///
  /// In bn, this message translates to:
  /// **'প্রতিটি জমা একজন মডারেটর যাচাই করার পর দেখা যায়।'**
  String get templesSubmitHelp;

  /// No description provided for @templesSubmitted.
  ///
  /// In bn, this message translates to:
  /// **'ধন্যবাদ। আপনার জমা পর্যালোচনার অপেক্ষায়।'**
  String get templesSubmitted;

  /// No description provided for @templesAddress.
  ///
  /// In bn, this message translates to:
  /// **'ঠিকানা'**
  String get templesAddress;

  /// No description provided for @templesCity.
  ///
  /// In bn, this message translates to:
  /// **'শহর'**
  String get templesCity;

  /// No description provided for @templesCountry.
  ///
  /// In bn, this message translates to:
  /// **'দেশ (২ অক্ষরের কোড)'**
  String get templesCountry;

  /// No description provided for @templesPickOnMap.
  ///
  /// In bn, this message translates to:
  /// **'অবস্থান ঠিক করতে মানচিত্রে ট্যাপ করুন।'**
  String get templesPickOnMap;

  /// No description provided for @templesLocationDenied.
  ///
  /// In bn, this message translates to:
  /// **'অবস্থান বন্ধ। সব মন্দির দেখানো হচ্ছে।'**
  String get templesLocationDenied;

  /// No description provided for @templesSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'কাছের বা যেকোনো জায়গার মন্দির খুঁজুন'**
  String get templesSubtitle;

  /// No description provided for @templesView.
  ///
  /// In bn, this message translates to:
  /// **'দেখার ধরন'**
  String get templesView;

  /// No description provided for @templesSearch.
  ///
  /// In bn, this message translates to:
  /// **'নাম বা শহর দিয়ে খুঁজুন'**
  String get templesSearch;

  /// No description provided for @templesEmpty.
  ///
  /// In bn, this message translates to:
  /// **'কোনো মন্দির পাওয়া যায়নি।'**
  String get templesEmpty;

  /// No description provided for @templesCenterOnMe.
  ///
  /// In bn, this message translates to:
  /// **'আমার অবস্থানে নিন'**
  String get templesCenterOnMe;

  /// No description provided for @templesInView.
  ///
  /// In bn, this message translates to:
  /// **'দৃশ্যে {n}টি মন্দির'**
  String templesInView(int n);

  /// No description provided for @templesListInView.
  ///
  /// In bn, this message translates to:
  /// **'দৃশ্যের মন্দিরগুলোর তালিকা'**
  String get templesListInView;

  /// No description provided for @templesMapFailed.
  ///
  /// In bn, this message translates to:
  /// **'মানচিত্র লোড হয়নি। তালিকা ব্যবহার করুন।'**
  String get templesMapFailed;

  /// No description provided for @templesNearHelp.
  ///
  /// In bn, this message translates to:
  /// **'আশপাশের মন্দির দেখতে অবস্থান দিন। শুধু এই খোঁজার জন্য ব্যবহার হবে।'**
  String get templesNearHelp;

  /// No description provided for @templesUseLocation.
  ///
  /// In bn, this message translates to:
  /// **'আমার অবস্থান ব্যবহার করুন'**
  String get templesUseLocation;

  /// No description provided for @templesRadius.
  ///
  /// In bn, this message translates to:
  /// **'দূরত্ব'**
  String get templesRadius;

  /// No description provided for @templesNoneNear.
  ///
  /// In bn, this message translates to:
  /// **'{n} কিমির মধ্যে কোনো মন্দির নেই।'**
  String templesNoneNear(int n);

  /// No description provided for @templesUnverified.
  ///
  /// In bn, this message translates to:
  /// **'এখনও যাচাই হয়নি'**
  String get templesUnverified;

  /// No description provided for @templesSuggestEdit.
  ///
  /// In bn, this message translates to:
  /// **'সংশোধনের প্রস্তাব দিন'**
  String get templesSuggestEdit;

  /// No description provided for @templesName.
  ///
  /// In bn, this message translates to:
  /// **'মন্দিরের নাম'**
  String get templesName;

  /// No description provided for @templesPhone.
  ///
  /// In bn, this message translates to:
  /// **'ফোন'**
  String get templesPhone;

  /// No description provided for @templesWebsite.
  ///
  /// In bn, this message translates to:
  /// **'ওয়েবসাইট'**
  String get templesWebsite;

  /// No description provided for @templesAratiName.
  ///
  /// In bn, this message translates to:
  /// **'নাম (যেমন সন্ধ্যা আরতি)'**
  String get templesAratiName;

  /// No description provided for @templesAddArati.
  ///
  /// In bn, this message translates to:
  /// **'আরতির সময় যোগ করুন'**
  String get templesAddArati;

  /// No description provided for @templesNote.
  ///
  /// In bn, this message translates to:
  /// **'মডারেটরের জন্য নোট'**
  String get templesNote;

  /// No description provided for @templesNoLocation.
  ///
  /// In bn, this message translates to:
  /// **'এখনও অবস্থান নেই'**
  String get templesNoLocation;

  /// No description provided for @templesMySubmissions.
  ///
  /// In bn, this message translates to:
  /// **'আমার জমা'**
  String get templesMySubmissions;

  /// No description provided for @templesStatusPending.
  ///
  /// In bn, this message translates to:
  /// **'অপেক্ষমাণ'**
  String get templesStatusPending;

  /// No description provided for @templesStatusApproved.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত'**
  String get templesStatusApproved;

  /// No description provided for @templesStatusRejected.
  ///
  /// In bn, this message translates to:
  /// **'গৃহীত হয়নি'**
  String get templesStatusRejected;

  /// No description provided for @panditsTitle.
  ///
  /// In bn, this message translates to:
  /// **'পুরোহিত'**
  String get panditsTitle;

  /// No description provided for @panditsBook.
  ///
  /// In bn, this message translates to:
  /// **'বুকিং অনুরোধ'**
  String get panditsBook;

  /// No description provided for @panditsService.
  ///
  /// In bn, this message translates to:
  /// **'সেবা'**
  String get panditsService;

  /// No description provided for @panditsDate.
  ///
  /// In bn, this message translates to:
  /// **'তারিখ'**
  String get panditsDate;

  /// No description provided for @panditsTime.
  ///
  /// In bn, this message translates to:
  /// **'সময়'**
  String get panditsTime;

  /// No description provided for @panditsMode.
  ///
  /// In bn, this message translates to:
  /// **'ধরন'**
  String get panditsMode;

  /// No description provided for @panditsInPerson.
  ///
  /// In bn, this message translates to:
  /// **'সরাসরি'**
  String get panditsInPerson;

  /// No description provided for @panditsOnline.
  ///
  /// In bn, this message translates to:
  /// **'অনলাইন'**
  String get panditsOnline;

  /// No description provided for @panditsAddress.
  ///
  /// In bn, this message translates to:
  /// **'ঠিকানা'**
  String get panditsAddress;

  /// No description provided for @panditsNotes.
  ///
  /// In bn, this message translates to:
  /// **'নোট'**
  String get panditsNotes;

  /// No description provided for @panditsPhone.
  ///
  /// In bn, this message translates to:
  /// **'যোগাযোগের ফোন'**
  String get panditsPhone;

  /// No description provided for @panditsRequested.
  ///
  /// In bn, this message translates to:
  /// **'অনুরোধ পাঠানো হয়েছে। পুরোহিত উত্তর দিলে জানানো হবে।'**
  String get panditsRequested;

  /// No description provided for @panditsMyBookings.
  ///
  /// In bn, this message translates to:
  /// **'আমার বুকিং'**
  String get panditsMyBookings;

  /// No description provided for @panditsStatusRequested.
  ///
  /// In bn, this message translates to:
  /// **'অনুরোধ করা'**
  String get panditsStatusRequested;

  /// No description provided for @panditsStatusAccepted.
  ///
  /// In bn, this message translates to:
  /// **'গৃহীত'**
  String get panditsStatusAccepted;

  /// No description provided for @panditsStatusDeclined.
  ///
  /// In bn, this message translates to:
  /// **'প্রত্যাখ্যাত'**
  String get panditsStatusDeclined;

  /// No description provided for @panditsStatusCancelled.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get panditsStatusCancelled;

  /// No description provided for @panditsStatusCompleted.
  ///
  /// In bn, this message translates to:
  /// **'সম্পন্ন'**
  String get panditsStatusCompleted;

  /// No description provided for @panditsReview.
  ///
  /// In bn, this message translates to:
  /// **'মতামত দিন'**
  String get panditsReview;

  /// No description provided for @panditsRating.
  ///
  /// In bn, this message translates to:
  /// **'রেটিং'**
  String get panditsRating;

  /// No description provided for @panditsNoSlots.
  ///
  /// In bn, this message translates to:
  /// **'এই দিনে কোনো খালি সময় নেই।'**
  String get panditsNoSlots;

  /// No description provided for @panditsDashboard.
  ///
  /// In bn, this message translates to:
  /// **'আমার কাছে আসা অনুরোধ'**
  String get panditsDashboard;

  /// No description provided for @panditsAccept.
  ///
  /// In bn, this message translates to:
  /// **'গ্রহণ'**
  String get panditsAccept;

  /// No description provided for @panditsDecline.
  ///
  /// In bn, this message translates to:
  /// **'প্রত্যাখ্যান'**
  String get panditsDecline;

  /// No description provided for @panditsComplete.
  ///
  /// In bn, this message translates to:
  /// **'সম্পন্ন চিহ্নিত করুন'**
  String get panditsComplete;

  /// No description provided for @panditsSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'পূজা ও সংস্কারের জন্য পুরোহিত খুঁজুন ও বুক করুন'**
  String get panditsSubtitle;

  /// No description provided for @panditsSearch.
  ///
  /// In bn, this message translates to:
  /// **'নাম বা সেবা দিয়ে খুঁজুন'**
  String get panditsSearch;

  /// No description provided for @panditsEmpty.
  ///
  /// In bn, this message translates to:
  /// **'কোনো পুরোহিত পাওয়া যায়নি।'**
  String get panditsEmpty;

  /// No description provided for @panditsServices.
  ///
  /// In bn, this message translates to:
  /// **'সেবা'**
  String get panditsServices;

  /// No description provided for @panditsHours.
  ///
  /// In bn, this message translates to:
  /// **'সময়সূচি'**
  String get panditsHours;

  /// No description provided for @panditsMinutes.
  ///
  /// In bn, this message translates to:
  /// **'{n} মিনিট'**
  String panditsMinutes(int n);

  /// No description provided for @panditsReviews.
  ///
  /// In bn, this message translates to:
  /// **'রিভিউ'**
  String get panditsReviews;

  /// No description provided for @panditsNoReviews.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো রিভিউ নেই'**
  String get panditsNoReviews;

  /// No description provided for @panditsNotAccepting.
  ///
  /// In bn, this message translates to:
  /// **'এই পুরোহিত এখন বুকিং নিচ্ছেন না।'**
  String get panditsNotAccepting;

  /// No description provided for @panditsSignInToBook.
  ///
  /// In bn, this message translates to:
  /// **'বুক করতে সাইন ইন করুন।'**
  String get panditsSignInToBook;

  /// No description provided for @panditsNoBookings.
  ///
  /// In bn, this message translates to:
  /// **'কোনো বুকিং নেই।'**
  String get panditsNoBookings;

  /// No description provided for @panditsCancelConfirm.
  ///
  /// In bn, this message translates to:
  /// **'এই বুকিং বাতিল করবেন?'**
  String get panditsCancelConfirm;

  /// No description provided for @panditsComment.
  ///
  /// In bn, this message translates to:
  /// **'মন্তব্য (ঐচ্ছিক)'**
  String get panditsComment;

  /// No description provided for @panditsReviewed.
  ///
  /// In bn, this message translates to:
  /// **'রিভিউয়ের জন্য ধন্যবাদ।'**
  String get panditsReviewed;

  /// No description provided for @panditsAccepting.
  ///
  /// In bn, this message translates to:
  /// **'নতুন বুকিং নিচ্ছি'**
  String get panditsAccepting;

  /// No description provided for @donateTitle.
  ///
  /// In bn, this message translates to:
  /// **'দান'**
  String get donateTitle;

  /// No description provided for @donateRaised.
  ///
  /// In bn, this message translates to:
  /// **'{goal} এর মধ্যে {raised} সংগৃহীত'**
  String donateRaised(String raised, String goal);

  /// No description provided for @donateDonors.
  ///
  /// In bn, this message translates to:
  /// **'{n} জন দাতা'**
  String donateDonors(int n);

  /// No description provided for @donateAmount.
  ///
  /// In bn, this message translates to:
  /// **'পরিমাণ'**
  String get donateAmount;

  /// No description provided for @donateCurrency.
  ///
  /// In bn, this message translates to:
  /// **'মুদ্রা'**
  String get donateCurrency;

  /// No description provided for @donateAnonymous.
  ///
  /// In bn, this message translates to:
  /// **'নাম গোপন রেখে দান'**
  String get donateAnonymous;

  /// No description provided for @donateMessage.
  ///
  /// In bn, this message translates to:
  /// **'বার্তা'**
  String get donateMessage;

  /// No description provided for @donateName.
  ///
  /// In bn, this message translates to:
  /// **'রসিদে নাম'**
  String get donateName;

  /// No description provided for @donateBeneficiary.
  ///
  /// In bn, this message translates to:
  /// **'প্রাপক'**
  String get donateBeneficiary;

  /// No description provided for @donateStatusPending.
  ///
  /// In bn, this message translates to:
  /// **'আপনার ট্রানজেকশন আইডি পেয়েছি। একজন মডারেটর অ্যাকাউন্টের স্টেটমেন্টের সঙ্গে মিলিয়ে দেখবেন, নিশ্চিত হলে আপনাকে জানানো হবে।'**
  String get donateStatusPending;

  /// No description provided for @donateStatusPaid.
  ///
  /// In bn, this message translates to:
  /// **'ধন্যবাদ। আপনার দান পৌঁছেছে।'**
  String get donateStatusPaid;

  /// No description provided for @donateStatusFailed.
  ///
  /// In bn, this message translates to:
  /// **'এই দানটি নিশ্চিত করা যায়নি।'**
  String get donateStatusFailed;

  /// No description provided for @donateStatusCancelled.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট বাতিল হয়েছে।'**
  String get donateStatusCancelled;

  /// No description provided for @donateReceipt.
  ///
  /// In bn, this message translates to:
  /// **'রসিদ ডাউনলোড'**
  String get donateReceipt;

  /// No description provided for @donateMine.
  ///
  /// In bn, this message translates to:
  /// **'আমার দান'**
  String get donateMine;

  /// No description provided for @donateSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'মন্দির ও সেবা প্রকল্পে দান করুন'**
  String get donateSubtitle;

  /// No description provided for @donateEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এখন কোনো চলমান প্রচারাভিযান নেই।'**
  String get donateEmpty;

  /// No description provided for @donateEndsOn.
  ///
  /// In bn, this message translates to:
  /// **'শেষ হবে {date}'**
  String donateEndsOn(String date);

  /// No description provided for @donateClosed.
  ///
  /// In bn, this message translates to:
  /// **'এই প্রচারাভিযান বন্ধ।'**
  String get donateClosed;

  /// No description provided for @donateRecent.
  ///
  /// In bn, this message translates to:
  /// **'সাম্প্রতিক দাতা'**
  String get donateRecent;

  /// No description provided for @donateAnonymousDonor.
  ///
  /// In bn, this message translates to:
  /// **'বেনামী দাতা'**
  String get donateAnonymousDonor;

  /// No description provided for @donateCustom.
  ///
  /// In bn, this message translates to:
  /// **'অন্য পরিমাণ'**
  String get donateCustom;

  /// No description provided for @donateMinimum.
  ///
  /// In bn, this message translates to:
  /// **'সর্বনিম্ন {amount}'**
  String donateMinimum(String amount);

  /// No description provided for @donateEmail.
  ///
  /// In bn, this message translates to:
  /// **'ইমেইল'**
  String get donateEmail;

  /// No description provided for @donateGuestHelp.
  ///
  /// In bn, this message translates to:
  /// **'রসিদ পাঠাতে ইমেইল বা ফোন দিন।'**
  String get donateGuestHelp;

  /// No description provided for @donateCheck.
  ///
  /// In bn, this message translates to:
  /// **'আবার দেখুন'**
  String get donateCheck;

  /// No description provided for @donateNoDonations.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো দান নেই।'**
  String get donateNoDonations;

  /// No description provided for @donateStatusRefunded.
  ///
  /// In bn, this message translates to:
  /// **'এই দান ফেরত দেওয়া হয়েছে।'**
  String get donateStatusRefunded;

  /// No description provided for @donateStatePending.
  ///
  /// In bn, this message translates to:
  /// **'যাচাই চলছে'**
  String get donateStatePending;

  /// No description provided for @donateStateSucceeded.
  ///
  /// In bn, this message translates to:
  /// **'প্রাপ্ত'**
  String get donateStateSucceeded;

  /// No description provided for @donateStateFailed.
  ///
  /// In bn, this message translates to:
  /// **'নিশ্চিত হয়নি'**
  String get donateStateFailed;

  /// No description provided for @donateStateCancelled.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get donateStateCancelled;

  /// No description provided for @donateStateRefunded.
  ///
  /// In bn, this message translates to:
  /// **'ফেরত'**
  String get donateStateRefunded;

  /// No description provided for @eventsTitle.
  ///
  /// In bn, this message translates to:
  /// **'অনুষ্ঠান'**
  String get eventsTitle;

  /// No description provided for @eventsGoing.
  ///
  /// In bn, this message translates to:
  /// **'যাচ্ছি'**
  String get eventsGoing;

  /// No description provided for @eventsInterested.
  ///
  /// In bn, this message translates to:
  /// **'আগ্রহী'**
  String get eventsInterested;

  /// No description provided for @eventsNotGoing.
  ///
  /// In bn, this message translates to:
  /// **'যাচ্ছি না'**
  String get eventsNotGoing;

  /// No description provided for @eventsSeatsLeft.
  ///
  /// In bn, this message translates to:
  /// **'{n}টি আসন বাকি'**
  String eventsSeatsLeft(int n);

  /// No description provided for @eventsFull.
  ///
  /// In bn, this message translates to:
  /// **'আসন পূর্ণ: অপেক্ষমাণ তালিকায় যোগ হবেন'**
  String get eventsFull;

  /// No description provided for @eventsCalendar.
  ///
  /// In bn, this message translates to:
  /// **'ক্যালেন্ডারে যোগ করুন'**
  String get eventsCalendar;

  /// No description provided for @eventsOnline.
  ///
  /// In bn, this message translates to:
  /// **'অনলাইনে যোগ দিন'**
  String get eventsOnline;

  /// No description provided for @eventsCancelled.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get eventsCancelled;

  /// No description provided for @eventsMine.
  ///
  /// In bn, this message translates to:
  /// **'আমার অনুষ্ঠান'**
  String get eventsMine;

  /// No description provided for @eventsGuests.
  ///
  /// In bn, this message translates to:
  /// **'অতিথি'**
  String get eventsGuests;

  /// No description provided for @eventsSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'সৎসঙ্গ, কীর্তন ও উৎসব'**
  String get eventsSubtitle;

  /// No description provided for @eventsEmpty.
  ///
  /// In bn, this message translates to:
  /// **'আসন্ন কোনো অনুষ্ঠান নেই।'**
  String get eventsEmpty;

  /// No description provided for @eventsKindLabel.
  ///
  /// In bn, this message translates to:
  /// **'ধরন'**
  String get eventsKindLabel;

  /// No description provided for @eventsKindSatsang.
  ///
  /// In bn, this message translates to:
  /// **'সৎসঙ্গ'**
  String get eventsKindSatsang;

  /// No description provided for @eventsKindKirtan.
  ///
  /// In bn, this message translates to:
  /// **'কীর্তন'**
  String get eventsKindKirtan;

  /// No description provided for @eventsKindFestival.
  ///
  /// In bn, this message translates to:
  /// **'উৎসব'**
  String get eventsKindFestival;

  /// No description provided for @eventsKindClass.
  ///
  /// In bn, this message translates to:
  /// **'ক্লাস'**
  String get eventsKindClass;

  /// No description provided for @eventsKindSeva.
  ///
  /// In bn, this message translates to:
  /// **'সেবা'**
  String get eventsKindSeva;

  /// No description provided for @eventsKindRetreat.
  ///
  /// In bn, this message translates to:
  /// **'রিট্রিট'**
  String get eventsKindRetreat;

  /// No description provided for @eventsKindOther.
  ///
  /// In bn, this message translates to:
  /// **'অন্যান্য'**
  String get eventsKindOther;

  /// No description provided for @eventsOnlineEvent.
  ///
  /// In bn, this message translates to:
  /// **'অনলাইন'**
  String get eventsOnlineEvent;

  /// No description provided for @eventsGoingCount.
  ///
  /// In bn, this message translates to:
  /// **'{n} জন যাচ্ছেন'**
  String eventsGoingCount(int n);

  /// No description provided for @eventsInterestedCount.
  ///
  /// In bn, this message translates to:
  /// **'{n} জন আগ্রহী'**
  String eventsInterestedCount(int n);

  /// No description provided for @eventsFullShort.
  ///
  /// In bn, this message translates to:
  /// **'পূর্ণ'**
  String get eventsFullShort;

  /// No description provided for @eventsWhen.
  ///
  /// In bn, this message translates to:
  /// **'কখন'**
  String get eventsWhen;

  /// No description provided for @eventsWhere.
  ///
  /// In bn, this message translates to:
  /// **'কোথায়'**
  String get eventsWhere;

  /// No description provided for @eventsOrganizer.
  ///
  /// In bn, this message translates to:
  /// **'আয়োজক'**
  String get eventsOrganizer;

  /// No description provided for @eventsRsvp.
  ///
  /// In bn, this message translates to:
  /// **'আপনি কি যাবেন?'**
  String get eventsRsvp;

  /// No description provided for @eventsOnWaitlist.
  ///
  /// In bn, this message translates to:
  /// **'আপনি অপেক্ষা-তালিকায় আছেন।'**
  String get eventsOnWaitlist;

  /// No description provided for @eventsReminder.
  ///
  /// In bn, this message translates to:
  /// **'রিমাইন্ডার'**
  String get eventsReminder;

  /// No description provided for @eventsReminderMinutes.
  ///
  /// In bn, this message translates to:
  /// **'{n} মিনিট আগে'**
  String eventsReminderMinutes(int n);

  /// No description provided for @eventsReminderHours.
  ///
  /// In bn, this message translates to:
  /// **'{n} ঘণ্টা আগে'**
  String eventsReminderHours(int n);

  /// No description provided for @eventsReminderDay.
  ///
  /// In bn, this message translates to:
  /// **'১ দিন আগে'**
  String get eventsReminderDay;

  /// No description provided for @eventsSignInToRsvp.
  ///
  /// In bn, this message translates to:
  /// **'সাড়া দিতে সাইন ইন করুন।'**
  String get eventsSignInToRsvp;

  /// No description provided for @eventsEnded.
  ///
  /// In bn, this message translates to:
  /// **'এই অনুষ্ঠান শেষ হয়েছে।'**
  String get eventsEnded;

  /// No description provided for @eventsNoMine.
  ///
  /// In bn, this message translates to:
  /// **'আপনি কোনো অনুষ্ঠানে সাড়া দেননি।'**
  String get eventsNoMine;

  /// No description provided for @forumTitle.
  ///
  /// In bn, this message translates to:
  /// **'আলোচনা'**
  String get forumTitle;

  /// No description provided for @forumNewPost.
  ///
  /// In bn, this message translates to:
  /// **'প্রশ্ন করুন'**
  String get forumNewPost;

  /// No description provided for @forumPostTitle.
  ///
  /// In bn, this message translates to:
  /// **'শিরোনাম'**
  String get forumPostTitle;

  /// No description provided for @forumPostBody.
  ///
  /// In bn, this message translates to:
  /// **'বিস্তারিত'**
  String get forumPostBody;

  /// No description provided for @forumCategory.
  ///
  /// In bn, this message translates to:
  /// **'বিভাগ'**
  String get forumCategory;

  /// No description provided for @forumTags.
  ///
  /// In bn, this message translates to:
  /// **'ট্যাগ (কমা দিয়ে)'**
  String get forumTags;

  /// No description provided for @forumAnswers.
  ///
  /// In bn, this message translates to:
  /// **'{n}টি উত্তর'**
  String forumAnswers(int n);

  /// No description provided for @forumAnswer.
  ///
  /// In bn, this message translates to:
  /// **'আপনার উত্তর'**
  String get forumAnswer;

  /// No description provided for @forumPostAnswer.
  ///
  /// In bn, this message translates to:
  /// **'উত্তর দিন'**
  String get forumPostAnswer;

  /// No description provided for @forumAccept.
  ///
  /// In bn, this message translates to:
  /// **'উত্তর গ্রহণ'**
  String get forumAccept;

  /// No description provided for @forumAccepted.
  ///
  /// In bn, this message translates to:
  /// **'গৃহীত উত্তর'**
  String get forumAccepted;

  /// No description provided for @forumReport.
  ///
  /// In bn, this message translates to:
  /// **'রিপোর্ট'**
  String get forumReport;

  /// No description provided for @forumReportReason.
  ///
  /// In bn, this message translates to:
  /// **'কারণ'**
  String get forumReportReason;

  /// No description provided for @forumReported.
  ///
  /// In bn, this message translates to:
  /// **'রিপোর্ট হয়েছে। ধন্যবাদ।'**
  String get forumReported;

  /// No description provided for @forumHeld.
  ///
  /// In bn, this message translates to:
  /// **'আপনার পোস্ট মডারেটরের অপেক্ষায়।'**
  String get forumHeld;

  /// No description provided for @forumSortActive.
  ///
  /// In bn, this message translates to:
  /// **'সক্রিয়'**
  String get forumSortActive;

  /// No description provided for @forumSortNew.
  ///
  /// In bn, this message translates to:
  /// **'নতুন'**
  String get forumSortNew;

  /// No description provided for @forumSortTop.
  ///
  /// In bn, this message translates to:
  /// **'শীর্ষ'**
  String get forumSortTop;

  /// No description provided for @forumSortUnanswered.
  ///
  /// In bn, this message translates to:
  /// **'উত্তরহীন'**
  String get forumSortUnanswered;

  /// No description provided for @forumReasonSpam.
  ///
  /// In bn, this message translates to:
  /// **'স্প্যাম'**
  String get forumReasonSpam;

  /// No description provided for @forumReasonHate.
  ///
  /// In bn, this message translates to:
  /// **'বিদ্বেষ'**
  String get forumReasonHate;

  /// No description provided for @forumReasonHarassment.
  ///
  /// In bn, this message translates to:
  /// **'হয়রানি'**
  String get forumReasonHarassment;

  /// No description provided for @forumReasonOffTopic.
  ///
  /// In bn, this message translates to:
  /// **'অপ্রাসঙ্গিক'**
  String get forumReasonOffTopic;

  /// No description provided for @forumReasonMisinformation.
  ///
  /// In bn, this message translates to:
  /// **'ভুল তথ্য'**
  String get forumReasonMisinformation;

  /// No description provided for @forumReasonOther.
  ///
  /// In bn, this message translates to:
  /// **'অন্যান্য'**
  String get forumReasonOther;

  /// No description provided for @forumLocked.
  ///
  /// In bn, this message translates to:
  /// **'এই আলোচনা বন্ধ।'**
  String get forumLocked;

  /// No description provided for @forumSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'প্রশ্ন করুন, অভিজ্ঞতা ভাগ করুন'**
  String get forumSubtitle;

  /// No description provided for @forumSearch.
  ///
  /// In bn, this message translates to:
  /// **'আলোচনা খুঁজুন'**
  String get forumSearch;

  /// No description provided for @forumSortLabel.
  ///
  /// In bn, this message translates to:
  /// **'সাজান'**
  String get forumSortLabel;

  /// No description provided for @forumEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এখানে এখনো কোনো আলোচনা নেই।'**
  String get forumEmpty;

  /// No description provided for @forumGuidelines.
  ///
  /// In bn, this message translates to:
  /// **'সম্মানজনক থাকুন। ব্যক্তিগত তথ্য শেয়ার করবেন না।'**
  String get forumGuidelines;

  /// No description provided for @forumUpvote.
  ///
  /// In bn, this message translates to:
  /// **'উপযোগী'**
  String get forumUpvote;

  /// No description provided for @forumDownvote.
  ///
  /// In bn, this message translates to:
  /// **'অনুপযোগী'**
  String get forumDownvote;

  /// No description provided for @forumScore.
  ///
  /// In bn, this message translates to:
  /// **'স্কোর {n}'**
  String forumScore(int n);

  /// No description provided for @forumEdited.
  ///
  /// In bn, this message translates to:
  /// **'সম্পাদিত'**
  String get forumEdited;

  /// No description provided for @forumDeleteConfirm.
  ///
  /// In bn, this message translates to:
  /// **'মুছে ফেলবেন?'**
  String get forumDeleteConfirm;

  /// No description provided for @forumNoAnswers.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো উত্তর নেই। প্রথম উত্তর দিন।'**
  String get forumNoAnswers;

  /// No description provided for @forumPending.
  ///
  /// In bn, this message translates to:
  /// **'পর্যালোচনার অপেক্ষায়'**
  String get forumPending;

  /// No description provided for @forumSignInToAnswer.
  ///
  /// In bn, this message translates to:
  /// **'উত্তর দিতে সাইন ইন করুন।'**
  String get forumSignInToAnswer;

  /// No description provided for @videosTitle.
  ///
  /// In bn, this message translates to:
  /// **'ভিডিও'**
  String get videosTitle;

  /// No description provided for @videosSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'প্রবচন, অনুশীলন ও ভজনের ভিডিও'**
  String get videosSubtitle;

  /// No description provided for @videosSearch.
  ///
  /// In bn, this message translates to:
  /// **'ভিডিও খুঁজুন'**
  String get videosSearch;

  /// No description provided for @videosCategory.
  ///
  /// In bn, this message translates to:
  /// **'বিভাগ'**
  String get videosCategory;

  /// No description provided for @videosEmpty.
  ///
  /// In bn, this message translates to:
  /// **'কোনো ভিডিও পাওয়া যায়নি।'**
  String get videosEmpty;

  /// No description provided for @videosRelated.
  ///
  /// In bn, this message translates to:
  /// **'সম্পর্কিত ভিডিও'**
  String get videosRelated;

  /// No description provided for @videosWatchExternal.
  ///
  /// In bn, this message translates to:
  /// **'ভিডিওটি দেখুন'**
  String get videosWatchExternal;

  /// No description provided for @videosUnavailable.
  ///
  /// In bn, this message translates to:
  /// **'এই ভিডিও এখন চালানো যাচ্ছে না।'**
  String get videosUnavailable;

  /// No description provided for @videosNoFavorites.
  ///
  /// In bn, this message translates to:
  /// **'কোনো প্রিয় ভিডিও নেই।'**
  String get videosNoFavorites;

  /// No description provided for @videosCatDiscourse.
  ///
  /// In bn, this message translates to:
  /// **'প্রবচন'**
  String get videosCatDiscourse;

  /// No description provided for @videosCatGuidedPractice.
  ///
  /// In bn, this message translates to:
  /// **'নির্দেশিত অনুশীলন'**
  String get videosCatGuidedPractice;

  /// No description provided for @videosCatPranayam.
  ///
  /// In bn, this message translates to:
  /// **'প্রাণায়াম'**
  String get videosCatPranayam;

  /// No description provided for @videosCatYoga.
  ///
  /// In bn, this message translates to:
  /// **'যোগ'**
  String get videosCatYoga;

  /// No description provided for @videosCatScripture.
  ///
  /// In bn, this message translates to:
  /// **'শাস্ত্র'**
  String get videosCatScripture;

  /// No description provided for @videosCatSanskrit.
  ///
  /// In bn, this message translates to:
  /// **'সংস্কৃত'**
  String get videosCatSanskrit;

  /// No description provided for @videosCatBhajan.
  ///
  /// In bn, this message translates to:
  /// **'ভজন'**
  String get videosCatBhajan;

  /// No description provided for @videosCatFestival.
  ///
  /// In bn, this message translates to:
  /// **'উৎসব'**
  String get videosCatFestival;

  /// No description provided for @videosCatKids.
  ///
  /// In bn, this message translates to:
  /// **'শিশু'**
  String get videosCatKids;

  /// No description provided for @videosCatOther.
  ///
  /// In bn, this message translates to:
  /// **'অন্যান্য'**
  String get videosCatOther;

  /// No description provided for @upasonaStatusTitle.
  ///
  /// In bn, this message translates to:
  /// **'আজকের উপাসনা'**
  String get upasonaStatusTitle;

  /// No description provided for @statusStartsIn.
  ///
  /// In bn, this message translates to:
  /// **'{slot} শুরু হতে বাকি'**
  String statusStartsIn(String slot);

  /// No description provided for @statusEndsIn.
  ///
  /// In bn, this message translates to:
  /// **'{slot} চলছে · শেষ হতে বাকি'**
  String statusEndsIn(String slot);

  /// No description provided for @statusAllDone.
  ///
  /// In bn, this message translates to:
  /// **'আজকের উপাসনা সম্পূর্ণ 🙏'**
  String get statusAllDone;

  /// No description provided for @statusDayOver.
  ///
  /// In bn, this message translates to:
  /// **'আজকের উপাসনার সময় শেষ'**
  String get statusDayOver;

  /// No description provided for @statusNoSchedule.
  ///
  /// In bn, this message translates to:
  /// **'আজ কোনো উপাসনার সময় নেই'**
  String get statusNoSchedule;

  /// No description provided for @statusNextAt.
  ///
  /// In bn, this message translates to:
  /// **'পরবর্তী: {slot}, {time}'**
  String statusNextAt(String slot, String time);

  /// No description provided for @statusDoneCount.
  ///
  /// In bn, this message translates to:
  /// **'{done}/{total} সম্পন্ন'**
  String statusDoneCount(int done, int total);

  /// No description provided for @statusDone.
  ///
  /// In bn, this message translates to:
  /// **'সম্পন্ন'**
  String get statusDone;

  /// No description provided for @statusPending.
  ///
  /// In bn, this message translates to:
  /// **'বাকি'**
  String get statusPending;

  /// No description provided for @hoursMinutes.
  ///
  /// In bn, this message translates to:
  /// **'{h} ঘণ্টা {m} মিনিট'**
  String hoursMinutes(int h, int m);

  /// No description provided for @widgetStartsIn.
  ///
  /// In bn, this message translates to:
  /// **'শুরু হতে বাকি'**
  String get widgetStartsIn;

  /// No description provided for @widgetEndsIn.
  ///
  /// In bn, this message translates to:
  /// **'শেষ হতে বাকি'**
  String get widgetEndsIn;

  /// No description provided for @alarmSound.
  ///
  /// In bn, this message translates to:
  /// **'অ্যালার্মের শব্দ'**
  String get alarmSound;

  /// No description provided for @soundConch.
  ///
  /// In bn, this message translates to:
  /// **'শঙ্খ'**
  String get soundConch;

  /// No description provided for @soundBell.
  ///
  /// In bn, this message translates to:
  /// **'ঘণ্টা'**
  String get soundBell;

  /// No description provided for @soundTempleBell.
  ///
  /// In bn, this message translates to:
  /// **'মন্দিরের ঘণ্টা'**
  String get soundTempleBell;

  /// No description provided for @soundFlute.
  ///
  /// In bn, this message translates to:
  /// **'বাঁশি'**
  String get soundFlute;

  /// No description provided for @soundOm.
  ///
  /// In bn, this message translates to:
  /// **'ওঁ'**
  String get soundOm;

  /// No description provided for @soundDefault.
  ///
  /// In bn, this message translates to:
  /// **'ফোনের ডিফল্ট'**
  String get soundDefault;

  /// No description provided for @alarmHelpTitle.
  ///
  /// In bn, this message translates to:
  /// **'অ্যালার্ম ঠিকমতো বাজছে তো?'**
  String get alarmHelpTitle;

  /// No description provided for @alarmHelpSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'ফোনের সেটিং ও সীমাবদ্ধতা'**
  String get alarmHelpSubtitle;

  /// No description provided for @alarmHelpIntro.
  ///
  /// In bn, this message translates to:
  /// **'উপাসনার অ্যালার্ম ফোনেই নির্ধারিত থাকে, তাই ইন্টারনেট ছাড়াও বাজে। নিচের সেটিংগুলো ঠিক থাকলে অ্যালার্ম সময়মতো বাজবে।'**
  String get alarmHelpIntro;

  /// No description provided for @alarmHelpChecks.
  ///
  /// In bn, this message translates to:
  /// **'এই ফোনে'**
  String get alarmHelpChecks;

  /// No description provided for @alarmFullScreen.
  ///
  /// In bn, this message translates to:
  /// **'লক স্ক্রিনে পূর্ণ পর্দায় অ্যালার্ম'**
  String get alarmFullScreen;

  /// No description provided for @alarmFullScreenHelp.
  ///
  /// In bn, this message translates to:
  /// **'Android 14 থেকে এটি আলাদা করে চালু করতে হতে পারে'**
  String get alarmFullScreenHelp;

  /// No description provided for @batteryTitle.
  ///
  /// In bn, this message translates to:
  /// **'ব্যাটারি অপ্টিমাইজেশন'**
  String get batteryTitle;

  /// No description provided for @batteryExempt.
  ///
  /// In bn, this message translates to:
  /// **'Daily Vedic Life ব্যাটারি সীমার বাইরে আছে'**
  String get batteryExempt;

  /// No description provided for @batteryRestricted.
  ///
  /// In bn, this message translates to:
  /// **'ফোন অ্যালার্ম দেরিতে দিতে পারে; \"Unrestricted\" করুন'**
  String get batteryRestricted;

  /// No description provided for @batteryStepsTitle.
  ///
  /// In bn, this message translates to:
  /// **'ব্যাটারি সেটিং যেভাবে বদলাবেন'**
  String get batteryStepsTitle;

  /// No description provided for @batteryStepGeneric.
  ///
  /// In bn, this message translates to:
  /// **'সেটিংস → অ্যাপস → Daily Vedic Life → ব্যাটারি → \"Unrestricted\" বা \"Don\'t optimize\"'**
  String get batteryStepGeneric;

  /// No description provided for @batteryStepSamsung.
  ///
  /// In bn, this message translates to:
  /// **'Samsung: ব্যাটারি → \"Never sleeping apps\"-এ Daily Vedic Life যোগ করুন'**
  String get batteryStepSamsung;

  /// No description provided for @batteryStepXiaomi.
  ///
  /// In bn, this message translates to:
  /// **'Xiaomi/Redmi/POCO: \"Autostart\" চালু করুন এবং Battery saver → \"No restrictions\"'**
  String get batteryStepXiaomi;

  /// No description provided for @batteryStepOppo.
  ///
  /// In bn, this message translates to:
  /// **'Oppo/Vivo/Realme: \"Allow background activity\" ও \"Auto launch\" চালু করুন'**
  String get batteryStepOppo;

  /// No description provided for @batteryStepHuawei.
  ///
  /// In bn, this message translates to:
  /// **'Huawei/Honor: App launch → Daily Vedic Life → \"Manage manually\", সব চালু রাখুন'**
  String get batteryStepHuawei;

  /// No description provided for @alarmLimitsTitle.
  ///
  /// In bn, this message translates to:
  /// **'এই প্ল্যাটফর্মের সীমাবদ্ধতা'**
  String get alarmLimitsTitle;

  /// No description provided for @androidLimitExact.
  ///
  /// In bn, this message translates to:
  /// **'\"সঠিক সময়ে রিমাইন্ডার\" বন্ধ থাকলে অ্যালার্ম কয়েক মিনিট দেরিতে বাজতে পারে'**
  String get androidLimitExact;

  /// No description provided for @androidLimitForceStop.
  ///
  /// In bn, this message translates to:
  /// **'সেটিংস থেকে \"Force stop\" করলে পরের বার অ্যাপ খোলা পর্যন্ত অ্যালার্ম বাজবে না'**
  String get androidLimitForceStop;

  /// No description provided for @androidLimitReboot.
  ///
  /// In bn, this message translates to:
  /// **'ফোন রিস্টার্টের পর অ্যালার্ম নিজে থেকেই আবার সেট হয়'**
  String get androidLimitReboot;

  /// No description provided for @iosLimitSound.
  ///
  /// In bn, this message translates to:
  /// **'iPhone-এ অ্যালার্ম একটি নোটিফিকেশন; শব্দ একবার বাজে, সর্বোচ্চ ৩০ সেকেন্ড'**
  String get iosLimitSound;

  /// No description provided for @iosLimitSilent.
  ///
  /// In bn, this message translates to:
  /// **'সাইলেন্ট সুইচ চালু থাকলে শব্দ হবে না, শুধু ব্যানার দেখাবে'**
  String get iosLimitSilent;

  /// No description provided for @iosLimitFocus.
  ///
  /// In bn, this message translates to:
  /// **'Focus/Do Not Disturb-এ \"Time Sensitive\" অনুমতি দিলে অ্যালার্ম তবুও দেখাবে'**
  String get iosLimitFocus;

  /// No description provided for @iosLimitPending.
  ///
  /// In bn, this message translates to:
  /// **'iOS একসাথে সীমিত সংখ্যক অ্যালার্ম রাখে, তাই অ্যাপ এক সপ্তাহ আগে পর্যন্ত সেট করে; সপ্তাহে অন্তত একবার অ্যাপ খুলুন'**
  String get iosLimitPending;

  /// No description provided for @iosLimitBackup.
  ///
  /// In bn, this message translates to:
  /// **'ইন্টারনেট থাকলে সার্ভার থেকে পুশ নোটিফিকেশনও ব্যাকআপ হিসেবে আসে'**
  String get iosLimitBackup;

  /// No description provided for @textSize.
  ///
  /// In bn, this message translates to:
  /// **'লেখার আকার'**
  String get textSize;

  /// No description provided for @textSizeSmall.
  ///
  /// In bn, this message translates to:
  /// **'ছোট'**
  String get textSizeSmall;

  /// No description provided for @textSizeNormal.
  ///
  /// In bn, this message translates to:
  /// **'সাধারণ'**
  String get textSizeNormal;

  /// No description provided for @textSizeLarge.
  ///
  /// In bn, this message translates to:
  /// **'বড়'**
  String get textSizeLarge;

  /// No description provided for @textSizeXl.
  ///
  /// In bn, this message translates to:
  /// **'আরও বড়'**
  String get textSizeXl;

  /// No description provided for @textSizePreview.
  ///
  /// In bn, this message translates to:
  /// **'ধর্মক্ষেত্রে কুরুক্ষেত্রে সমবেতা যুযুৎসবঃ'**
  String get textSizePreview;

  /// No description provided for @notificationPrefs.
  ///
  /// In bn, this message translates to:
  /// **'নোটিফিকেশন পছন্দ'**
  String get notificationPrefs;

  /// No description provided for @notificationPrefsSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'বিষয়, নীরব সময় ও দৈনিক সীমা'**
  String get notificationPrefsSubtitle;

  /// No description provided for @privacy.
  ///
  /// In bn, this message translates to:
  /// **'গোপনীয়তা'**
  String get privacy;

  /// No description provided for @analyticsConsent.
  ///
  /// In bn, this message translates to:
  /// **'অ্যাপ উন্নত করতে ব্যবহারের তথ্য পাঠান'**
  String get analyticsConsent;

  /// No description provided for @analyticsConsentHelp.
  ///
  /// In bn, this message translates to:
  /// **'নাম বা সাধনার বিবরণ যায় না; যেকোনো সময় বন্ধ করা যায়'**
  String get analyticsConsentHelp;

  /// No description provided for @pushEnabled.
  ///
  /// In bn, this message translates to:
  /// **'পুশ নোটিফিকেশন'**
  String get pushEnabled;

  /// No description provided for @emailEnabled.
  ///
  /// In bn, this message translates to:
  /// **'ইমেইল'**
  String get emailEnabled;

  /// No description provided for @notifCategories.
  ///
  /// In bn, this message translates to:
  /// **'বিষয়'**
  String get notifCategories;

  /// No description provided for @catUpasona.
  ///
  /// In bn, this message translates to:
  /// **'উপাসনার রিমাইন্ডার'**
  String get catUpasona;

  /// No description provided for @catPreReminder.
  ///
  /// In bn, this message translates to:
  /// **'১০ মিনিট আগের রিমাইন্ডার'**
  String get catPreReminder;

  /// No description provided for @catMissedNudge.
  ///
  /// In bn, this message translates to:
  /// **'মিস হলে মৃদু অনুস্মারক'**
  String get catMissedNudge;

  /// No description provided for @catDailyMantra.
  ///
  /// In bn, this message translates to:
  /// **'দৈনিক মন্ত্র'**
  String get catDailyMantra;

  /// No description provided for @catStudy.
  ///
  /// In bn, this message translates to:
  /// **'পাঠের রিমাইন্ডার'**
  String get catStudy;

  /// No description provided for @catSanskrit.
  ///
  /// In bn, this message translates to:
  /// **'সংস্কৃত'**
  String get catSanskrit;

  /// No description provided for @catQuiz.
  ///
  /// In bn, this message translates to:
  /// **'কুইজ'**
  String get catQuiz;

  /// No description provided for @catFestival.
  ///
  /// In bn, this message translates to:
  /// **'উৎসব ও পঞ্জিকা'**
  String get catFestival;

  /// No description provided for @catCommunity.
  ///
  /// In bn, this message translates to:
  /// **'কমিউনিটি'**
  String get catCommunity;

  /// No description provided for @catPandit.
  ///
  /// In bn, this message translates to:
  /// **'পণ্ডিত বুকিং'**
  String get catPandit;

  /// No description provided for @catDonation.
  ///
  /// In bn, this message translates to:
  /// **'দান'**
  String get catDonation;

  /// No description provided for @catCampaign.
  ///
  /// In bn, this message translates to:
  /// **'ঘোষণা'**
  String get catCampaign;

  /// No description provided for @quietHours.
  ///
  /// In bn, this message translates to:
  /// **'নীরব সময়'**
  String get quietHours;

  /// No description provided for @quietHoursHelp.
  ///
  /// In bn, this message translates to:
  /// **'এই সময়ে পুশ আসবে না (উপাসনার অ্যালার্ম ফোনেই বাজবে)'**
  String get quietHoursHelp;

  /// No description provided for @quietStart.
  ///
  /// In bn, this message translates to:
  /// **'শুরু'**
  String get quietStart;

  /// No description provided for @quietEnd.
  ///
  /// In bn, this message translates to:
  /// **'শেষ'**
  String get quietEnd;

  /// No description provided for @deliveryWindows.
  ///
  /// In bn, this message translates to:
  /// **'যে সময়ে নোটিফিকেশন চাই'**
  String get deliveryWindows;

  /// No description provided for @deliveryWindowsHelp.
  ///
  /// In bn, this message translates to:
  /// **'ফাঁকা রাখলে যেকোনো সময়'**
  String get deliveryWindowsHelp;

  /// No description provided for @addWindow.
  ///
  /// In bn, this message translates to:
  /// **'সময় যোগ করুন'**
  String get addWindow;

  /// No description provided for @scheduledPushes.
  ///
  /// In bn, this message translates to:
  /// **'নির্দিষ্ট সময়ের নোটিফিকেশন'**
  String get scheduledPushes;

  /// No description provided for @dailyMantraTime.
  ///
  /// In bn, this message translates to:
  /// **'দৈনিক মন্ত্র পাঠানোর সময়'**
  String get dailyMantraTime;

  /// No description provided for @studyReminderTime.
  ///
  /// In bn, this message translates to:
  /// **'পাঠের রিমাইন্ডারের সময়'**
  String get studyReminderTime;

  /// No description provided for @maxPerDay.
  ///
  /// In bn, this message translates to:
  /// **'দিনে সর্বোচ্চ {n}টি'**
  String maxPerDay(int n);

  /// No description provided for @notSet.
  ///
  /// In bn, this message translates to:
  /// **'নির্ধারিত নয়'**
  String get notSet;

  /// No description provided for @clear.
  ///
  /// In bn, this message translates to:
  /// **'মুছুন'**
  String get clear;

  /// No description provided for @refresh.
  ///
  /// In bn, this message translates to:
  /// **'রিফ্রেশ'**
  String get refresh;

  /// No description provided for @exportTitle.
  ///
  /// In bn, this message translates to:
  /// **'আমার সব তথ্য'**
  String get exportTitle;

  /// No description provided for @exportHelp.
  ///
  /// In bn, this message translates to:
  /// **'আপনার সব ব্যক্তিগত তথ্যের একটি কপি তৈরি করা হবে; প্রস্তুত হলে এখান থেকে ডাউনলোড করুন'**
  String get exportHelp;

  /// No description provided for @exportRequest.
  ///
  /// In bn, this message translates to:
  /// **'কপি চান'**
  String get exportRequest;

  /// No description provided for @exportRequested.
  ///
  /// In bn, this message translates to:
  /// **'অনুরোধ নেওয়া হয়েছে; কিছুক্ষণ পর রিফ্রেশ করুন'**
  String get exportRequested;

  /// No description provided for @exportPending.
  ///
  /// In bn, this message translates to:
  /// **'প্রস্তুত হচ্ছে'**
  String get exportPending;

  /// No description provided for @exportReady.
  ///
  /// In bn, this message translates to:
  /// **'প্রস্তুত'**
  String get exportReady;

  /// No description provided for @exportFailed.
  ///
  /// In bn, this message translates to:
  /// **'ব্যর্থ, আবার চেষ্টা করুন'**
  String get exportFailed;

  /// No description provided for @exportDownload.
  ///
  /// In bn, this message translates to:
  /// **'ডাউনলোড'**
  String get exportDownload;

  /// No description provided for @sleepTimer.
  ///
  /// In bn, this message translates to:
  /// **'স্লিপ টাইমার'**
  String get sleepTimer;

  /// No description provided for @sleepEndOfTrack.
  ///
  /// In bn, this message translates to:
  /// **'এই গান শেষে থামুন'**
  String get sleepEndOfTrack;

  /// No description provided for @sleepUntil.
  ///
  /// In bn, this message translates to:
  /// **'{time}-এ থামবে'**
  String sleepUntil(String time);

  /// No description provided for @sleepOff.
  ///
  /// In bn, this message translates to:
  /// **'টাইমার বন্ধ'**
  String get sleepOff;

  /// No description provided for @nightMode.
  ///
  /// In bn, this message translates to:
  /// **'রাতের মোড'**
  String get nightMode;

  /// No description provided for @zoomIn.
  ///
  /// In bn, this message translates to:
  /// **'বড় করুন'**
  String get zoomIn;

  /// No description provided for @zoomOut.
  ///
  /// In bn, this message translates to:
  /// **'ছোট করুন'**
  String get zoomOut;

  /// No description provided for @readAloud.
  ///
  /// In bn, this message translates to:
  /// **'জোরে পড়ে শোনান'**
  String get readAloud;

  /// No description provided for @stopReading.
  ///
  /// In bn, this message translates to:
  /// **'পড়া থামান'**
  String get stopReading;

  /// No description provided for @featMembership.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যপদ'**
  String get featMembership;

  /// No description provided for @memberSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'সংগঠনের সদস্য হোন ও মাসিক চাঁদা দিন'**
  String get memberSubtitle;

  /// No description provided for @memberSignIn.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যপদের আবেদন বা চাঁদা দিতে সাইন ইন করুন'**
  String get memberSignIn;

  /// No description provided for @memberApply.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যপদের জন্য আবেদন'**
  String get memberApply;

  /// No description provided for @memberApplyIntro.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যপদের ধরন বেছে নিন। কমিটি প্রতিটি আবেদন দেখে আপনাকে জানাবে।'**
  String get memberApplyIntro;

  /// No description provided for @memberClosed.
  ///
  /// In bn, this message translates to:
  /// **'এখন সদস্যপদের আবেদন বন্ধ আছে।'**
  String get memberClosed;

  /// No description provided for @memberType.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যপদের ধরন'**
  String get memberType;

  /// No description provided for @memberPerMonth.
  ///
  /// In bn, this message translates to:
  /// **'মাসে {amount}'**
  String memberPerMonth(String amount);

  /// No description provided for @memberNoDues.
  ///
  /// In bn, this message translates to:
  /// **'মাসিক চাঁদা নেই'**
  String get memberNoDues;

  /// No description provided for @memberFullName.
  ///
  /// In bn, this message translates to:
  /// **'পূর্ণ নাম'**
  String get memberFullName;

  /// No description provided for @memberPhone.
  ///
  /// In bn, this message translates to:
  /// **'ফোন'**
  String get memberPhone;

  /// No description provided for @memberAddress.
  ///
  /// In bn, this message translates to:
  /// **'ঠিকানা'**
  String get memberAddress;

  /// No description provided for @memberNote.
  ///
  /// In bn, this message translates to:
  /// **'কমিটির জন্য বার্তা'**
  String get memberNote;

  /// No description provided for @memberSubmit.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন পাঠান'**
  String get memberSubmit;

  /// No description provided for @memberApplied.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন পাঠানো হয়েছে। পর্যালোচনার পর আপনাকে জানানো হবে।'**
  String get memberApplied;

  /// No description provided for @memberPending.
  ///
  /// In bn, this message translates to:
  /// **'আপনার আবেদন পর্যালোচনা চলছে।'**
  String get memberPending;

  /// No description provided for @memberWithdraw.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন প্রত্যাহার'**
  String get memberWithdraw;

  /// No description provided for @memberRejected.
  ///
  /// In bn, this message translates to:
  /// **'আপনার আবেদন গৃহীত হয়নি।'**
  String get memberRejected;

  /// No description provided for @memberApplyAgain.
  ///
  /// In bn, this message translates to:
  /// **'আবার আবেদন করুন'**
  String get memberApplyAgain;

  /// No description provided for @memberSuspended.
  ///
  /// In bn, this message translates to:
  /// **'আপনার সদস্যপদ স্থগিত আছে।'**
  String get memberSuspended;

  /// No description provided for @memberCancelled.
  ///
  /// In bn, this message translates to:
  /// **'আপনার সদস্যপদ শেষ হয়েছে।'**
  String get memberCancelled;

  /// No description provided for @memberNo.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য নং {no}'**
  String memberNo(String no);

  /// No description provided for @memberSince.
  ///
  /// In bn, this message translates to:
  /// **'{date} থেকে সদস্য'**
  String memberSince(String date);

  /// No description provided for @memberCard.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য কার্ড'**
  String get memberCard;

  /// No description provided for @memberStatusPending.
  ///
  /// In bn, this message translates to:
  /// **'পর্যালোচনাধীন'**
  String get memberStatusPending;

  /// No description provided for @memberStatusActive.
  ///
  /// In bn, this message translates to:
  /// **'সক্রিয়'**
  String get memberStatusActive;

  /// No description provided for @memberStatusRejected.
  ///
  /// In bn, this message translates to:
  /// **'গৃহীত হয়নি'**
  String get memberStatusRejected;

  /// No description provided for @memberStatusSuspended.
  ///
  /// In bn, this message translates to:
  /// **'স্থগিত'**
  String get memberStatusSuspended;

  /// No description provided for @memberStatusCancelled.
  ///
  /// In bn, this message translates to:
  /// **'শেষ'**
  String get memberStatusCancelled;

  /// No description provided for @memberOwed.
  ///
  /// In bn, this message translates to:
  /// **'বকেয়া চাঁদা'**
  String get memberOwed;

  /// No description provided for @memberOwedMonths.
  ///
  /// In bn, this message translates to:
  /// **'{n} মাস'**
  String memberOwedMonths(int n);

  /// No description provided for @memberAllPaid.
  ///
  /// In bn, this message translates to:
  /// **'সব চাঁদা পরিশোধিত'**
  String get memberAllPaid;

  /// No description provided for @memberPaidThrough.
  ///
  /// In bn, this message translates to:
  /// **'{month} পর্যন্ত পরিশোধিত'**
  String memberPaidThrough(String month);

  /// No description provided for @memberAwaiting.
  ///
  /// In bn, this message translates to:
  /// **'যাচাইয়ের অপেক্ষায়: {amount}'**
  String memberAwaiting(String amount);

  /// No description provided for @memberPay.
  ///
  /// In bn, this message translates to:
  /// **'চাঁদা দিন'**
  String get memberPay;

  /// No description provided for @memberDues.
  ///
  /// In bn, this message translates to:
  /// **'মাসিক চাঁদা'**
  String get memberDues;

  /// No description provided for @memberPayments.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট'**
  String get memberPayments;

  /// No description provided for @memberReceipt.
  ///
  /// In bn, this message translates to:
  /// **'রসিদ'**
  String get memberReceipt;

  /// No description provided for @memberMonthlyFee.
  ///
  /// In bn, this message translates to:
  /// **'মাসিক চাঁদা: {amount}'**
  String memberMonthlyFee(String amount);

  /// No description provided for @memberDueBy.
  ///
  /// In bn, this message translates to:
  /// **'প্রতি মাসের {day} তারিখের মধ্যে'**
  String memberDueBy(int day);

  /// No description provided for @dueDue.
  ///
  /// In bn, this message translates to:
  /// **'বাকি'**
  String get dueDue;

  /// No description provided for @duePaid.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধিত'**
  String get duePaid;

  /// No description provided for @dueWaived.
  ///
  /// In bn, this message translates to:
  /// **'মওকুফ'**
  String get dueWaived;

  /// No description provided for @payStatusSubmitted.
  ///
  /// In bn, this message translates to:
  /// **'যাচাইয়ের অপেক্ষায়'**
  String get payStatusSubmitted;

  /// No description provided for @payStatusVerified.
  ///
  /// In bn, this message translates to:
  /// **'যাচাইকৃত'**
  String get payStatusVerified;

  /// No description provided for @payStatusRejected.
  ///
  /// In bn, this message translates to:
  /// **'মেলেনি'**
  String get payStatusRejected;

  /// No description provided for @payTitle.
  ///
  /// In bn, this message translates to:
  /// **'চাঁদা দিন'**
  String get payTitle;

  /// No description provided for @paySteps.
  ///
  /// In bn, this message translates to:
  /// **'এই অ্যাকাউন্টগুলোর যেকোনো একটিতে টাকা পাঠান, তারপর নিচে ট্রানজেকশন আইডি দিন। কমিটি যাচাই করে রসিদ পাঠাবে।'**
  String get paySteps;

  /// No description provided for @payWhere.
  ///
  /// In bn, this message translates to:
  /// **'কোথায় পাঠাবেন'**
  String get payWhere;

  /// No description provided for @payWhereNone.
  ///
  /// In bn, this message translates to:
  /// **'চাঁদা কোথায় পাঠাবেন তা কমিটির কাছে জেনে নিন।'**
  String get payWhereNone;

  /// No description provided for @payCopy.
  ///
  /// In bn, this message translates to:
  /// **'নম্বর কপি করুন'**
  String get payCopy;

  /// No description provided for @payCopied.
  ///
  /// In bn, this message translates to:
  /// **'কপি হয়েছে'**
  String get payCopied;

  /// No description provided for @payMonths.
  ///
  /// In bn, this message translates to:
  /// **'যে মাসগুলোর চাঁদা দিচ্ছেন'**
  String get payMonths;

  /// No description provided for @payAhead.
  ///
  /// In bn, this message translates to:
  /// **'অগ্রিম'**
  String get payAhead;

  /// No description provided for @payNothing.
  ///
  /// In bn, this message translates to:
  /// **'এখন দেওয়ার মতো কিছু নেই।'**
  String get payNothing;

  /// No description provided for @payAmount.
  ///
  /// In bn, this message translates to:
  /// **'পাঠানো টাকা'**
  String get payAmount;

  /// No description provided for @payExpected.
  ///
  /// In bn, this message translates to:
  /// **'বাছাই করা মাসগুলোর মোট {amount}'**
  String payExpected(String amount);

  /// No description provided for @payMethod.
  ///
  /// In bn, this message translates to:
  /// **'যেভাবে পাঠিয়েছেন'**
  String get payMethod;

  /// No description provided for @payTrx.
  ///
  /// In bn, this message translates to:
  /// **'ট্রানজেকশন আইডি'**
  String get payTrx;

  /// No description provided for @payTrxHelp.
  ///
  /// In bn, this message translates to:
  /// **'নিশ্চিতকরণ এসএমএস বা অ্যাপ থেকে, যেমন 9AB3CD4EF5'**
  String get payTrxHelp;

  /// No description provided for @payTrxInvalid.
  ///
  /// In bn, this message translates to:
  /// **'সঠিক ট্রানজেকশন আইডি দিন (৪টির বেশি অক্ষর/সংখ্যা)'**
  String get payTrxInvalid;

  /// No description provided for @payPayer.
  ///
  /// In bn, this message translates to:
  /// **'যে নম্বর/অ্যাকাউন্ট থেকে পাঠিয়েছেন'**
  String get payPayer;

  /// No description provided for @payPaidOn.
  ///
  /// In bn, this message translates to:
  /// **'পাঠানোর তারিখ'**
  String get payPaidOn;

  /// No description provided for @payNote.
  ///
  /// In bn, this message translates to:
  /// **'নোট (ঐচ্ছিক)'**
  String get payNote;

  /// No description provided for @paySubmit.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট জমা দিন'**
  String get paySubmit;

  /// No description provided for @paySent.
  ///
  /// In bn, this message translates to:
  /// **'ধন্যবাদ। কমিটি আপনার পেমেন্ট যাচাই করে রসিদ পাঠাবে।'**
  String get paySent;

  /// No description provided for @payOnly.
  ///
  /// In bn, this message translates to:
  /// **'শুধু সদস্যরা চাঁদা দিতে পারেন।'**
  String get payOnly;

  /// No description provided for @appealRecent.
  ///
  /// In bn, this message translates to:
  /// **'দানের আবেদন'**
  String get appealRecent;

  /// No description provided for @appealTitle.
  ///
  /// In bn, this message translates to:
  /// **'দানের আবেদন'**
  String get appealTitle;

  /// No description provided for @appealSuggested.
  ///
  /// In bn, this message translates to:
  /// **'প্রস্তাবিত: {amount}'**
  String appealSuggested(String amount);

  /// No description provided for @appealDeadline.
  ///
  /// In bn, this message translates to:
  /// **'{date}-এর মধ্যে দান করুন'**
  String appealDeadline(String date);

  /// No description provided for @appealGive.
  ///
  /// In bn, this message translates to:
  /// **'এখন দান করুন'**
  String get appealGive;

  /// No description provided for @appealNoCampaign.
  ///
  /// In bn, this message translates to:
  /// **'দান করতে কমিটির সাথে যোগাযোগ করুন।'**
  String get appealNoCampaign;

  /// No description provided for @catDonationAppeal.
  ///
  /// In bn, this message translates to:
  /// **'দানের আবেদন'**
  String get catDonationAppeal;

  /// No description provided for @catMembership.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যপদ ও চাঁদা'**
  String get catMembership;

  /// No description provided for @sectionManage.
  ///
  /// In bn, this message translates to:
  /// **'পরিচালনা'**
  String get sectionManage;

  /// No description provided for @messagePeople.
  ///
  /// In bn, this message translates to:
  /// **'সবাইকে বার্তা পাঠান'**
  String get messagePeople;

  /// No description provided for @messageLog.
  ///
  /// In bn, this message translates to:
  /// **'বার্তার হিসাব'**
  String get messageLog;

  /// No description provided for @aboutOrganisation.
  ///
  /// In bn, this message translates to:
  /// **'আমাদের সম্পর্কে'**
  String get aboutOrganisation;

  /// No description provided for @noWhatsAppNumber.
  ///
  /// In bn, this message translates to:
  /// **'এই নম্বরে WhatsApp পাঠানো যাবে না'**
  String get noWhatsAppNumber;

  /// No description provided for @couldNotOpenSms.
  ///
  /// In bn, this message translates to:
  /// **'SMS অ্যাপ খোলা গেল না'**
  String get couldNotOpenSms;

  /// No description provided for @couldNotOpenWhatsApp.
  ///
  /// In bn, this message translates to:
  /// **'WhatsApp খোলা গেল না'**
  String get couldNotOpenWhatsApp;

  /// No description provided for @couldNotOpenLink.
  ///
  /// In bn, this message translates to:
  /// **'এটি খোলা গেল না'**
  String get couldNotOpenLink;

  /// No description provided for @audienceMembers.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য'**
  String get audienceMembers;

  /// No description provided for @audienceOwing.
  ///
  /// In bn, this message translates to:
  /// **'বকেয়া আছে'**
  String get audienceOwing;

  /// No description provided for @audiencePending.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদনের অপেক্ষায়'**
  String get audiencePending;

  /// No description provided for @audienceStaff.
  ///
  /// In bn, this message translates to:
  /// **'কর্মী'**
  String get audienceStaff;

  /// No description provided for @audienceAll.
  ///
  /// In bn, this message translates to:
  /// **'সবাই'**
  String get audienceAll;

  /// No description provided for @messagingHowItWorks.
  ///
  /// In bn, this message translates to:
  /// **'কারও নামে চাপ দিন: ফোনের SMS অ্যাপ বা WhatsApp তার নম্বর আর বার্তা লেখা অবস্থায় খুলবে। পাঠান চাপবেন আপনি।'**
  String get messagingHowItWorks;

  /// No description provided for @messageTo.
  ///
  /// In bn, this message translates to:
  /// **'কাকে পাঠাবেন'**
  String get messageTo;

  /// No description provided for @searchPeople.
  ///
  /// In bn, this message translates to:
  /// **'নাম, ফোন বা সদস্য নম্বর'**
  String get searchPeople;

  /// No description provided for @messagingOff.
  ///
  /// In bn, this message translates to:
  /// **'এই প্রতিষ্ঠানে বার্তা পাঠানো বন্ধ আছে।'**
  String get messagingOff;

  /// No description provided for @channelSms.
  ///
  /// In bn, this message translates to:
  /// **'SMS'**
  String get channelSms;

  /// No description provided for @channelWhatsApp.
  ///
  /// In bn, this message translates to:
  /// **'WhatsApp'**
  String get channelWhatsApp;

  /// No description provided for @messageTemplate.
  ///
  /// In bn, this message translates to:
  /// **'টেমপ্লেট'**
  String get messageTemplate;

  /// No description provided for @messageText.
  ///
  /// In bn, this message translates to:
  /// **'বার্তা'**
  String get messageText;

  /// No description provided for @unknownPlaceholders.
  ///
  /// In bn, this message translates to:
  /// **'পূরণ হবে না: {list}'**
  String unknownPlaceholders(String list);

  /// No description provided for @signatureAdded.
  ///
  /// In bn, this message translates to:
  /// **'শেষে যোগ হবে: {signature}'**
  String signatureAdded(String signature);

  /// No description provided for @groupSms.
  ///
  /// In bn, this message translates to:
  /// **'সবাইকে একটি SMS ({count})'**
  String groupSms(int count);

  /// No description provided for @peopleCount.
  ///
  /// In bn, this message translates to:
  /// **'{count, plural, =0{কেউ নেই} other{{count} জন}}'**
  String peopleCount(int count);

  /// No description provided for @openedCount.
  ///
  /// In bn, this message translates to:
  /// **'{count} জনের জন্য খোলা হয়েছে'**
  String openedCount(int count);

  /// No description provided for @noPeopleWithPhone.
  ///
  /// In bn, this message translates to:
  /// **'এখানে কারও ফোন নম্বর সংরক্ষিত নেই'**
  String get noPeopleWithPhone;

  /// No description provided for @owes.
  ///
  /// In bn, this message translates to:
  /// **'বকেয়া {amount}'**
  String owes(String amount);

  /// No description provided for @sendSms.
  ///
  /// In bn, this message translates to:
  /// **'SMS পাঠান'**
  String get sendSms;

  /// No description provided for @sendWhatsApp.
  ///
  /// In bn, this message translates to:
  /// **'WhatsApp-এ পাঠান'**
  String get sendWhatsApp;

  /// No description provided for @noMessagesYet.
  ///
  /// In bn, this message translates to:
  /// **'এখনও কোনো বার্তা নেই'**
  String get noMessagesYet;

  /// No description provided for @sentBy.
  ///
  /// In bn, this message translates to:
  /// **'পাঠিয়েছেন {name}'**
  String sentBy(String name);

  /// No description provided for @switchOrganisation.
  ///
  /// In bn, this message translates to:
  /// **'প্রতিষ্ঠান বদলান'**
  String get switchOrganisation;

  /// No description provided for @switchOrganisationText.
  ///
  /// In bn, this message translates to:
  /// **'আপনি সাইন আউট হবেন এবং এই ফোন থেকে এই প্রতিষ্ঠানের তথ্য মুছে যাবে।'**
  String get switchOrganisationText;

  /// No description provided for @orgPausedTitle.
  ///
  /// In bn, this message translates to:
  /// **'{name} সাময়িকভাবে বন্ধ'**
  String orgPausedTitle(String name);

  /// No description provided for @orgPausedText.
  ///
  /// In bn, this message translates to:
  /// **'এই প্রতিষ্ঠানের অ্যাপ এখন চালু নেই। অনুগ্রহ করে তাদের সাথে যোগাযোগ করুন।'**
  String get orgPausedText;

  /// No description provided for @orgNotFoundTitle.
  ///
  /// In bn, this message translates to:
  /// **'প্রতিষ্ঠান পাওয়া যায়নি'**
  String get orgNotFoundTitle;

  /// No description provided for @orgNotFoundText.
  ///
  /// In bn, this message translates to:
  /// **'আপনার প্রতিষ্ঠানের কাছে কোডটি মিলিয়ে নিন।'**
  String get orgNotFoundText;

  /// No description provided for @openMap.
  ///
  /// In bn, this message translates to:
  /// **'ম্যাপ খুলুন'**
  String get openMap;

  /// No description provided for @organisationCode.
  ///
  /// In bn, this message translates to:
  /// **'প্রতিষ্ঠানের কোড'**
  String get organisationCode;

  /// No description provided for @contactUs.
  ///
  /// In bn, this message translates to:
  /// **'যোগাযোগ'**
  String get contactUs;

  /// No description provided for @orgCodeInvalid.
  ///
  /// In bn, this message translates to:
  /// **'কোডে ছোট হাতের অক্ষর, সংখ্যা আর ড্যাশ থাকে (কমপক্ষে ৩টি)'**
  String get orgCodeInvalid;

  /// No description provided for @joinOrganisationTitle.
  ///
  /// In bn, this message translates to:
  /// **'আপনার প্রতিষ্ঠান'**
  String get joinOrganisationTitle;

  /// No description provided for @joinOrganisationText.
  ///
  /// In bn, this message translates to:
  /// **'আপনার মন্দির বা প্রতিষ্ঠান যে কোড দিয়েছে সেটি লিখুন।'**
  String get joinOrganisationText;

  /// No description provided for @findOrganisation.
  ///
  /// In bn, this message translates to:
  /// **'অথবা খুঁজে নিন'**
  String get findOrganisation;

  /// No description provided for @searchByName.
  ///
  /// In bn, this message translates to:
  /// **'নাম দিয়ে খুঁজুন'**
  String get searchByName;

  /// No description provided for @noOrganisationsFound.
  ///
  /// In bn, this message translates to:
  /// **'কোনো প্রতিষ্ঠান পাওয়া যায়নি'**
  String get noOrganisationsFound;

  /// No description provided for @donateNoAccounts.
  ///
  /// In bn, this message translates to:
  /// **'এই প্রতিষ্ঠান এখনও দানের জন্য কোনো অ্যাকাউন্ট যোগ করেনি।'**
  String get donateNoAccounts;

  /// No description provided for @donateSteps.
  ///
  /// In bn, this message translates to:
  /// **'এর যেকোনো একটি অ্যাকাউন্টে টাকা পাঠিয়ে নিচে ট্রানজেকশন আইডি লিখুন। একজন মডারেটর যাচাই করে আপনাকে রসিদ পাঠাবেন।'**
  String get donateSteps;

  /// No description provided for @donateSend.
  ///
  /// In bn, this message translates to:
  /// **'তথ্য পাঠান'**
  String get donateSend;

  /// No description provided for @donateReason.
  ///
  /// In bn, this message translates to:
  /// **'কারণ: {reason}'**
  String donateReason(String reason);

  /// No description provided for @donateAgain.
  ///
  /// In bn, this message translates to:
  /// **'আবার পাঠান'**
  String get donateAgain;

  /// No description provided for @reviewPayments.
  ///
  /// In bn, this message translates to:
  /// **'যাচাইয়ের অপেক্ষায় পেমেন্ট'**
  String get reviewPayments;

  /// No description provided for @reviewDues.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য চাঁদা'**
  String get reviewDues;

  /// No description provided for @reviewNone.
  ///
  /// In bn, this message translates to:
  /// **'যাচাইয়ের অপেক্ষায় কিছু নেই।'**
  String get reviewNone;

  /// No description provided for @reviewHint.
  ///
  /// In bn, this message translates to:
  /// **'প্রাপ্ত চিহ্নিত করার আগে বিকাশ, নগদ বা ব্যাংকের স্টেটমেন্টে ট্রানজেকশন আইডিটি খুঁজে নিন।'**
  String get reviewHint;

  /// No description provided for @reviewVerify.
  ///
  /// In bn, this message translates to:
  /// **'প্রাপ্ত চিহ্নিত করুন'**
  String get reviewVerify;

  /// No description provided for @reviewReject.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল করুন'**
  String get reviewReject;

  /// No description provided for @reviewAmountReceived.
  ///
  /// In bn, this message translates to:
  /// **'প্রাপ্ত পরিমাণ'**
  String get reviewAmountReceived;

  /// No description provided for @reviewReason.
  ///
  /// In bn, this message translates to:
  /// **'কারণ (তিনি দেখতে পাবেন)'**
  String get reviewReason;

  /// No description provided for @reviewVerified.
  ///
  /// In bn, this message translates to:
  /// **'প্রাপ্ত চিহ্নিত হয়েছে; রসিদ পাঠানো হয়েছে'**
  String get reviewVerified;

  /// No description provided for @reviewRejected.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল হয়েছে; কারণ জানানো হয়েছে'**
  String get reviewRejected;

  /// No description provided for @navChat.
  ///
  /// In bn, this message translates to:
  /// **'জিজ্ঞাসা'**
  String get navChat;

  /// No description provided for @greetMorning.
  ///
  /// In bn, this message translates to:
  /// **'শুভ প্রভাত'**
  String get greetMorning;

  /// No description provided for @greetDay.
  ///
  /// In bn, this message translates to:
  /// **'শুভ অপরাহ্ন'**
  String get greetDay;

  /// No description provided for @greetEvening.
  ///
  /// In bn, this message translates to:
  /// **'শুভ সন্ধ্যা'**
  String get greetEvening;

  /// No description provided for @greetNight.
  ///
  /// In bn, this message translates to:
  /// **'শুভ রাত্রি'**
  String get greetNight;

  /// No description provided for @dailyBlessings.
  ///
  /// In bn, this message translates to:
  /// **'তমসো মা জ্যোতির্গময় — অন্ধকার থেকে আলোয় নিয়ে চলো|সর্বে ভবন্তু সুখিনঃ — সকলে সুখী হোক|যোগঃ কর্মসু কৌশলম্ — কর্মে নৈপুণ্যই যোগ|অসতো মা সদ্গময় — অসত্য থেকে সত্যে নিয়ে চলো|ঈশাবাস্যমিদং সর্বম্ — এই সবকিছুই ঈশ্বরে পরিব্যাপ্ত|সত্যমেব জয়তে — সত্যেরই জয় হয়|একং সদ্ বিপ্রা বহুধা বদন্তি — সত্য এক, জ্ঞানীরা তাকে নানা নামে ডাকেন|উত্তিষ্ঠত জাগ্রত — ওঠো, জাগো, লক্ষ্যে না পৌঁছানো পর্যন্ত থেমো না|মৃত্যোর্মা অমৃতং গময় — মৃত্যু থেকে অমৃতে নিয়ে চলো'**
  String get dailyBlessings;

  /// No description provided for @openingBlessing.
  ///
  /// In bn, this message translates to:
  /// **'সর্বে ভবন্তু সুখিনঃ\nসকলে সুখী হোক'**
  String get openingBlessing;

  /// No description provided for @recordTitle.
  ///
  /// In bn, this message translates to:
  /// **'সাধনার খাতা'**
  String get recordTitle;

  /// No description provided for @recordUpasona.
  ///
  /// In bn, this message translates to:
  /// **'উপাসনা, গত ২০ সপ্তাহ'**
  String get recordUpasona;

  /// No description provided for @recordAshtanga.
  ///
  /// In bn, this message translates to:
  /// **'অষ্টাঙ্গ যোগ, গত ২০ সপ্তাহ'**
  String get recordAshtanga;

  /// No description provided for @recordSignIn.
  ///
  /// In bn, this message translates to:
  /// **'সাধনার খাতা রাখতে সাইন ইন করুন'**
  String get recordSignIn;

  /// No description provided for @recordBoth.
  ///
  /// In bn, this message translates to:
  /// **'দুবেলাই'**
  String get recordBoth;

  /// No description provided for @recordOne.
  ///
  /// In bn, this message translates to:
  /// **'একবেলা'**
  String get recordOne;

  /// No description provided for @recordNone.
  ///
  /// In bn, this message translates to:
  /// **'হয়নি'**
  String get recordNone;

  /// No description provided for @recordToday.
  ///
  /// In bn, this message translates to:
  /// **'আজ এখনও বাকি'**
  String get recordToday;

  /// No description provided for @recordSummary.
  ///
  /// In bn, this message translates to:
  /// **'টানা {streak} দিন · পূর্ণ {full} দিন'**
  String recordSummary(int streak, int full);

  /// No description provided for @recordLimbs.
  ///
  /// In bn, this message translates to:
  /// **'{total}টির মধ্যে {n}টি অঙ্গ'**
  String recordLimbs(int n, int total);

  /// No description provided for @recordFullDay.
  ///
  /// In bn, this message translates to:
  /// **'{n}টি অঙ্গ'**
  String recordFullDay(int n);

  /// No description provided for @recordSomeLimbs.
  ///
  /// In bn, this message translates to:
  /// **'কিছু অঙ্গ'**
  String get recordSomeLimbs;

  /// No description provided for @todaySessions.
  ///
  /// In bn, this message translates to:
  /// **'আজকের উপাসনা'**
  String get todaySessions;

  /// No description provided for @chatSuggestions.
  ///
  /// In bn, this message translates to:
  /// **'ওঁ-এর অর্থ কী?|ভোরে ও সন্ধ্যায় সন্ধ্যা-উপাসনা কেন করি?|গীতায় কর্তব্য সম্পর্কে কী বলা আছে?|ধ্যান কীভাবে শুরু করব?'**
  String get chatSuggestions;

  /// No description provided for @alarmWhen.
  ///
  /// In bn, this message translates to:
  /// **'কখন বাজবে'**
  String get alarmWhen;

  /// No description provided for @alarmAtTime.
  ///
  /// In bn, this message translates to:
  /// **'ঠিক সময়ে'**
  String get alarmAtTime;

  /// No description provided for @alarmBefore.
  ///
  /// In bn, this message translates to:
  /// **'{n} মিনিট আগে'**
  String alarmBefore(int n);

  /// No description provided for @alarmAfter.
  ///
  /// In bn, this message translates to:
  /// **'{n} মিনিট পরে'**
  String alarmAfter(int n);

  /// No description provided for @preReminderLead.
  ///
  /// In bn, this message translates to:
  /// **'মনে করাবে'**
  String get preReminderLead;

  /// No description provided for @toneHelp.
  ///
  /// In bn, this message translates to:
  /// **'প্রতিষ্ঠানের দেওয়া সুর ফোনে নামিয়ে রাখা হয়'**
  String get toneHelp;

  /// No description provided for @tonePreview.
  ///
  /// In bn, this message translates to:
  /// **'শুনুন'**
  String get tonePreview;

  /// No description provided for @toneUnsupported.
  ///
  /// In bn, this message translates to:
  /// **'এই ফোনে এই সুর বাজানো যাবে না (Android 10 বা নতুন লাগে; iPhone-এ WAV লাগে)। অন্য সুর বেছে নিন।'**
  String get toneUnsupported;

  /// No description provided for @toneDownloadFailed.
  ///
  /// In bn, this message translates to:
  /// **'সুরটি নামানো গেল না। সংযোগ দেখে আবার চেষ্টা করুন।'**
  String get toneDownloadFailed;

  /// No description provided for @catNightMantra.
  ///
  /// In bn, this message translates to:
  /// **'শয়ন মন্ত্র (রাতে)'**
  String get catNightMantra;

  /// No description provided for @catSadhay.
  ///
  /// In bn, this message translates to:
  /// **'সাধ্যায়ের খবর'**
  String get catSadhay;

  /// No description provided for @catOnusthan.
  ///
  /// In bn, this message translates to:
  /// **'অনুষ্ঠান ও আমন্ত্রণ'**
  String get catOnusthan;

  /// No description provided for @nightMantraTime.
  ///
  /// In bn, this message translates to:
  /// **'শয়ন মন্ত্রের সময়'**
  String get nightMantraTime;

  /// No description provided for @nightMantra.
  ///
  /// In bn, this message translates to:
  /// **'শয়ন মন্ত্র'**
  String get nightMantra;

  /// No description provided for @morningMantra.
  ///
  /// In bn, this message translates to:
  /// **'প্রভাতী মন্ত্র'**
  String get morningMantra;

  /// No description provided for @mantraMeaning.
  ///
  /// In bn, this message translates to:
  /// **'অর্থ'**
  String get mantraMeaning;

  /// No description provided for @trackerTitle.
  ///
  /// In bn, this message translates to:
  /// **'দৈনিক জীবনাচরণ'**
  String get trackerTitle;

  /// No description provided for @trackerSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'প্রতিদিনের সাধনা টিক দিন, মাস শেষে নিজের অগ্রগতি দেখুন'**
  String get trackerSubtitle;

  /// No description provided for @trackerTodayProgress.
  ///
  /// In bn, this message translates to:
  /// **'আজ {done}/{total} সম্পন্ন'**
  String trackerTodayProgress(int done, int total);

  /// No description provided for @trackerMonthPercent.
  ///
  /// In bn, this message translates to:
  /// **'এ মাসে {percent}%'**
  String trackerMonthPercent(int percent);

  /// No description provided for @trackerStreak.
  ///
  /// In bn, this message translates to:
  /// **'{n} দিনের ধারা'**
  String trackerStreak(int n);

  /// No description provided for @trackerFullDays.
  ///
  /// In bn, this message translates to:
  /// **'{n} দিন পূর্ণ'**
  String trackerFullDays(int n);

  /// No description provided for @trackerLongest.
  ///
  /// In bn, this message translates to:
  /// **'সর্বোচ্চ ধারা {n} দিন'**
  String trackerLongest(int n);

  /// No description provided for @trackerFillToday.
  ///
  /// In bn, this message translates to:
  /// **'আজকের তালিকা পূরণ করুন'**
  String get trackerFillToday;

  /// No description provided for @trackerSignIn.
  ///
  /// In bn, this message translates to:
  /// **'নিজের দৈনিক জীবনাচরণের হিসাব রাখতে সাইন ইন করুন'**
  String get trackerSignIn;

  /// No description provided for @trackerMonth.
  ///
  /// In bn, this message translates to:
  /// **'মাসের হিসাব'**
  String get trackerMonth;

  /// No description provided for @trackerToday.
  ///
  /// In bn, this message translates to:
  /// **'আজকের তালিকা'**
  String get trackerToday;

  /// No description provided for @trackerEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো বিষয় যোগ করা হয়নি'**
  String get trackerEmpty;

  /// No description provided for @trackerAllDone.
  ///
  /// In bn, this message translates to:
  /// **'সাধু! আজকের সব সম্পন্ন'**
  String get trackerAllDone;

  /// No description provided for @trackerLast7.
  ///
  /// In bn, this message translates to:
  /// **'গত ৭ দিন'**
  String get trackerLast7;

  /// No description provided for @trackerByPractice.
  ///
  /// In bn, this message translates to:
  /// **'বিষয়ভিত্তিক'**
  String get trackerByPractice;

  /// No description provided for @trackerDaysOf.
  ///
  /// In bn, this message translates to:
  /// **'{n}/{total} দিন'**
  String trackerDaysOf(int n, int total);

  /// No description provided for @trackerMorning.
  ///
  /// In bn, this message translates to:
  /// **'সকাল'**
  String get trackerMorning;

  /// No description provided for @trackerDay.
  ///
  /// In bn, this message translates to:
  /// **'দিন'**
  String get trackerDay;

  /// No description provided for @trackerEvening.
  ///
  /// In bn, this message translates to:
  /// **'সন্ধ্যা ও রাত'**
  String get trackerEvening;

  /// No description provided for @trackerAnyTime.
  ///
  /// In bn, this message translates to:
  /// **'যেকোনো সময়'**
  String get trackerAnyTime;

  /// No description provided for @trackerPastOnly.
  ///
  /// In bn, this message translates to:
  /// **'শুধু আজ ও গত দুই মাস পূরণ করা যায়'**
  String get trackerPastOnly;

  /// No description provided for @premiumTitle.
  ///
  /// In bn, this message translates to:
  /// **'প্রিমিয়াম'**
  String get premiumTitle;

  /// No description provided for @premiumHeadline.
  ///
  /// In bn, this message translates to:
  /// **'সাধনার পূর্ণ সঙ্গী'**
  String get premiumHeadline;

  /// No description provided for @premiumActive.
  ///
  /// In bn, this message translates to:
  /// **'আপনার প্রিমিয়াম চালু আছে'**
  String get premiumActive;

  /// No description provided for @premiumActiveUntil.
  ///
  /// In bn, this message translates to:
  /// **'চাঁদা বাকি থাকলেও {date} পর্যন্ত চালু থাকবে'**
  String premiumActiveUntil(String date);

  /// No description provided for @premiumOff.
  ///
  /// In bn, this message translates to:
  /// **'প্রিমিয়াম চালু নেই'**
  String get premiumOff;

  /// No description provided for @premiumReasonOverdue.
  ///
  /// In bn, this message translates to:
  /// **'চাঁদা বাকি থাকায় প্রিমিয়াম বন্ধ হয়েছে। চাঁদা দিলেই আবার চালু হবে।'**
  String get premiumReasonOverdue;

  /// No description provided for @premiumReasonNotMember.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য হয়ে মাসিক চাঁদা দিলে প্রিমিয়াম পাবেন।'**
  String get premiumReasonNotMember;

  /// No description provided for @premiumReasonInactive.
  ///
  /// In bn, this message translates to:
  /// **'আপনার সদস্যপদ এখন সক্রিয় নয়।'**
  String get premiumReasonInactive;

  /// No description provided for @premiumFree.
  ///
  /// In bn, this message translates to:
  /// **'আপনার সদস্যপদে প্রিমিয়াম অন্তর্ভুক্ত'**
  String get premiumFree;

  /// No description provided for @premiumStaff.
  ///
  /// In bn, this message translates to:
  /// **'কর্মী হিসেবে আপনার জন্য সব খোলা'**
  String get premiumStaff;

  /// No description provided for @premiumBenefits.
  ///
  /// In bn, this message translates to:
  /// **'প্রিমিয়ামে যা পাবেন'**
  String get premiumBenefits;

  /// No description provided for @premiumPackages.
  ///
  /// In bn, this message translates to:
  /// **'প্যাকেজ বেছে নিন'**
  String get premiumPackages;

  /// No description provided for @premiumMonths.
  ///
  /// In bn, this message translates to:
  /// **'{n} মাস'**
  String premiumMonths(int n);

  /// No description provided for @premiumHowTo.
  ///
  /// In bn, this message translates to:
  /// **'বিকাশ, নগদ, রকেট বা ব্যাংকে টাকা পাঠিয়ে ট্রানজেকশন আইডি দিন। অ্যাডমিন যাচাই করলেই প্রিমিয়াম চালু হবে।'**
  String get premiumHowTo;

  /// No description provided for @premiumBecomeMember.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য হোন'**
  String get premiumBecomeMember;

  /// No description provided for @premiumPay.
  ///
  /// In bn, this message translates to:
  /// **'চাঁদা দিয়ে চালু করুন'**
  String get premiumPay;

  /// No description provided for @premiumPayMore.
  ///
  /// In bn, this message translates to:
  /// **'অগ্রিম চাঁদা দিন'**
  String get premiumPayMore;

  /// No description provided for @premiumLockedTitle.
  ///
  /// In bn, this message translates to:
  /// **'এটি প্রিমিয়াম বিষয়'**
  String get premiumLockedTitle;

  /// No description provided for @premiumLockedBody.
  ///
  /// In bn, this message translates to:
  /// **'মাসিক চাঁদা পরিশোধিত সদস্যদের জন্য। চাঁদা দিয়ে সব প্রিমিয়াম বিষয় খুলুন।'**
  String get premiumLockedBody;

  /// No description provided for @premiumLockedSignIn.
  ///
  /// In bn, this message translates to:
  /// **'প্রিমিয়াম বিষয় দেখতে সাইন ইন করুন'**
  String get premiumLockedSignIn;

  /// No description provided for @premiumSee.
  ///
  /// In bn, this message translates to:
  /// **'প্রিমিয়াম দেখুন'**
  String get premiumSee;

  /// No description provided for @premiumGrace.
  ///
  /// In bn, this message translates to:
  /// **'চাঁদার তারিখের পর {days} দিন পর্যন্ত প্রিমিয়াম চালু থাকে।'**
  String premiumGrace(int days);

  /// No description provided for @premiumDaysLeft.
  ///
  /// In bn, this message translates to:
  /// **'প্রিমিয়াম আর {n} দিন — চাঁদা দিন'**
  String premiumDaysLeft(int n);

  /// No description provided for @premiumBadge.
  ///
  /// In bn, this message translates to:
  /// **'প্রিমিয়াম'**
  String get premiumBadge;

  /// No description provided for @eventsKindSadhay.
  ///
  /// In bn, this message translates to:
  /// **'সাধ্যায়'**
  String get eventsKindSadhay;

  /// No description provided for @eventsKindOnusthan.
  ///
  /// In bn, this message translates to:
  /// **'অনুষ্ঠান'**
  String get eventsKindOnusthan;

  /// No description provided for @eventsWeekly.
  ///
  /// In bn, this message translates to:
  /// **'প্রতি সপ্তাহে'**
  String get eventsWeekly;

  /// No description provided for @eventsMonthly.
  ///
  /// In bn, this message translates to:
  /// **'প্রতি মাসে'**
  String get eventsMonthly;

  /// No description provided for @eventsTimeline.
  ///
  /// In bn, this message translates to:
  /// **'সময়সূচি'**
  String get eventsTimeline;

  /// No description provided for @eventsUpdates.
  ///
  /// In bn, this message translates to:
  /// **'সর্বশেষ খবর'**
  String get eventsUpdates;

  /// No description provided for @eventsInvited.
  ///
  /// In bn, this message translates to:
  /// **'আপনি আমন্ত্রিত'**
  String get eventsInvited;

  /// No description provided for @eventsAccept.
  ///
  /// In bn, this message translates to:
  /// **'যাব'**
  String get eventsAccept;

  /// No description provided for @eventsDecline.
  ///
  /// In bn, this message translates to:
  /// **'যেতে পারছি না'**
  String get eventsDecline;

  /// No description provided for @eventsDeclined.
  ///
  /// In bn, this message translates to:
  /// **'আপনি জানিয়েছেন যে যেতে পারছেন না'**
  String get eventsDeclined;

  /// No description provided for @eventsAccepted.
  ///
  /// In bn, this message translates to:
  /// **'আপনি যাচ্ছেন'**
  String get eventsAccepted;

  /// No description provided for @eventsContribution.
  ///
  /// In bn, this message translates to:
  /// **'অনুষ্ঠানের চাঁদা'**
  String get eventsContribution;

  /// No description provided for @eventsContributionDue.
  ///
  /// In bn, this message translates to:
  /// **'আপনার চাঁদা {amount}'**
  String eventsContributionDue(String amount);

  /// No description provided for @eventsContributionPay.
  ///
  /// In bn, this message translates to:
  /// **'চাঁদা দিন'**
  String get eventsContributionPay;

  /// No description provided for @eventsContributionSubmitted.
  ///
  /// In bn, this message translates to:
  /// **'আপনার পেমেন্ট যাচাই হচ্ছে'**
  String get eventsContributionSubmitted;

  /// No description provided for @eventsContributionConfirmed.
  ///
  /// In bn, this message translates to:
  /// **'চাঁদা গৃহীত হয়েছে, ধন্যবাদ'**
  String get eventsContributionConfirmed;

  /// No description provided for @eventsContributionRejected.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট গ্রহণ হয়নি: {reason}। আবার পাঠান।'**
  String eventsContributionRejected(String reason);

  /// No description provided for @eventsContributionWaived.
  ///
  /// In bn, this message translates to:
  /// **'আপনার চাঁদা মওকুফ করা হয়েছে'**
  String get eventsContributionWaived;

  /// No description provided for @eventsStartsIn.
  ///
  /// In bn, this message translates to:
  /// **'শুরু হতে বাকি'**
  String get eventsStartsIn;

  /// No description provided for @eventsNowOn.
  ///
  /// In bn, this message translates to:
  /// **'এখন চলছে'**
  String get eventsNowOn;

  /// No description provided for @countdownDays.
  ///
  /// In bn, this message translates to:
  /// **'দিন'**
  String get countdownDays;

  /// No description provided for @countdownHours.
  ///
  /// In bn, this message translates to:
  /// **'ঘণ্টা'**
  String get countdownHours;

  /// No description provided for @countdownMinutes.
  ///
  /// In bn, this message translates to:
  /// **'মিনিট'**
  String get countdownMinutes;

  /// No description provided for @homeInvites.
  ///
  /// In bn, this message translates to:
  /// **'আপনার আমন্ত্রণ'**
  String get homeInvites;

  /// No description provided for @homeUpcoming.
  ///
  /// In bn, this message translates to:
  /// **'সামনের অনুষ্ঠান'**
  String get homeUpcoming;

  /// No description provided for @homeQuickAccess.
  ///
  /// In bn, this message translates to:
  /// **'দ্রুত যান'**
  String get homeQuickAccess;

  /// No description provided for @homeSeeAll.
  ///
  /// In bn, this message translates to:
  /// **'সব দেখুন'**
  String get homeSeeAll;

  /// No description provided for @featHindi.
  ///
  /// In bn, this message translates to:
  /// **'হিন্দি শিক্ষা'**
  String get featHindi;

  /// No description provided for @featSadhayClass.
  ///
  /// In bn, this message translates to:
  /// **'সাধ্যায় ক্লাস'**
  String get featSadhayClass;

  /// No description provided for @sadhayClassSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'সাপ্তাহিক সাধ্যায় ক্লাসের রেকর্ডিং'**
  String get sadhayClassSubtitle;

  /// No description provided for @panditServiceArea.
  ///
  /// In bn, this message translates to:
  /// **'সেবা এলাকা'**
  String get panditServiceArea;

  /// No description provided for @panditRequirements.
  ///
  /// In bn, this message translates to:
  /// **'যা প্রস্তুত রাখতে হবে'**
  String get panditRequirements;

  /// No description provided for @panditAwayDates.
  ///
  /// In bn, this message translates to:
  /// **'যেসব দিন পাওয়া যাবে না'**
  String get panditAwayDates;

  /// No description provided for @panditAwayOnDate.
  ///
  /// In bn, this message translates to:
  /// **'পুরোহিত এই দিনে উপলব্ধ নন'**
  String get panditAwayOnDate;

  /// No description provided for @divisionHelp.
  ///
  /// In bn, this message translates to:
  /// **'আপনার বিভাগের সাধ্যায়ের খবর পাবেন'**
  String get divisionHelp;

  /// No description provided for @navSangathan.
  ///
  /// In bn, this message translates to:
  /// **'সংগঠন'**
  String get navSangathan;

  /// No description provided for @sangathanSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যপদ, চাঁদা, অনুষ্ঠান ও সেবা এক জায়গায়'**
  String get sangathanSubtitle;

  /// No description provided for @sangathanManage.
  ///
  /// In bn, this message translates to:
  /// **'সংগঠন ব্যবস্থাপনা'**
  String get sangathanManage;

  /// No description provided for @sangathanMine.
  ///
  /// In bn, this message translates to:
  /// **'আমার সদস্যপদ'**
  String get sangathanMine;

  /// No description provided for @sangathanJoin.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য হোন'**
  String get sangathanJoin;

  /// No description provided for @sangathanJoinHint.
  ///
  /// In bn, this message translates to:
  /// **'সংগঠনের কাজে যুক্ত হতে সদস্যপদের আবেদন করুন।'**
  String get sangathanJoinHint;

  /// No description provided for @sangathanOpenMembership.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যপদ দেখুন'**
  String get sangathanOpenMembership;

  /// No description provided for @sangathanUpcoming.
  ///
  /// In bn, this message translates to:
  /// **'আসন্ন অনুষ্ঠান'**
  String get sangathanUpcoming;

  /// No description provided for @sangathanCommittee.
  ///
  /// In bn, this message translates to:
  /// **'দায়িত্বপ্রাপ্ত সদস্য'**
  String get sangathanCommittee;

  /// No description provided for @sangathanReadFull.
  ///
  /// In bn, this message translates to:
  /// **'বিস্তারিত পড়ুন'**
  String get sangathanReadFull;

  /// No description provided for @sangathanWebsite.
  ///
  /// In bn, this message translates to:
  /// **'ওয়েবসাইট'**
  String get sangathanWebsite;

  /// No description provided for @homePrinciples.
  ///
  /// In bn, this message translates to:
  /// **'আমাদের মূলনীতি, লক্ষ্য ও উদ্দেশ্য'**
  String get homePrinciples;

  /// No description provided for @homePrinciplesHint.
  ///
  /// In bn, this message translates to:
  /// **'সম্পর্কে জানতে এখানে দেখুন'**
  String get homePrinciplesHint;

  /// No description provided for @homeVedavani.
  ///
  /// In bn, this message translates to:
  /// **'দৈনিক বেদবাণী'**
  String get homeVedavani;

  /// No description provided for @homeReadScripture.
  ///
  /// In bn, this message translates to:
  /// **'শাস্ত্র পড়ুন'**
  String get homeReadScripture;

  /// No description provided for @signInReturning.
  ///
  /// In bn, this message translates to:
  /// **'আগে থেকেই অ্যাকাউন্ট আছে? কোড দিয়েই সাইন ইন হবে।'**
  String get signInReturning;

  /// No description provided for @signInNewUser.
  ///
  /// In bn, this message translates to:
  /// **'নতুন? একই কোডে আপনার বিনামূল্যের অ্যাকাউন্ট তৈরি হবে।'**
  String get signInNewUser;

  /// No description provided for @brandByOrg.
  ///
  /// In bn, this message translates to:
  /// **'Daily Vedic Life · নিবেদনে বাংলাদেশ অগ্নিবীর'**
  String get brandByOrg;

  /// No description provided for @orgName.
  ///
  /// In bn, this message translates to:
  /// **'বাংলাদেশ অগ্নিবীর'**
  String get orgName;

  /// No description provided for @appLogoLabel.
  ///
  /// In bn, this message translates to:
  /// **'Daily Vedic Life লোগো'**
  String get appLogoLabel;

  /// No description provided for @orgLogoLabel.
  ///
  /// In bn, this message translates to:
  /// **'বাংলাদেশ অগ্নিবীরের লোগো'**
  String get orgLogoLabel;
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
