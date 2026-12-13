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

  @override
  String get inbox => 'ইনবক্স';

  @override
  String get inboxEmpty => 'কোনো বার্তা নেই';

  @override
  String get signInPrompt => 'এটি দেখতে সাইন ইন করুন';

  @override
  String get profile => 'প্রোফাইল';

  @override
  String get name => 'নাম';

  @override
  String get saved => 'সংরক্ষিত হয়েছে';

  @override
  String get deleteAccount => 'অ্যাকাউন্ট মুছুন';

  @override
  String get deleteAccountConfirm =>
      'আপনার অ্যাকাউন্ট ও সব তথ্য স্থায়ীভাবে মুছে যাবে। নিশ্চিত?';

  @override
  String get delete => 'মুছুন';

  @override
  String get syncNow => 'এখনই সিঙ্ক করুন';

  @override
  String lastSynced(String time) {
    return 'শেষ সিঙ্ক: $time';
  }

  @override
  String get neverSynced => 'এখনও সিঙ্ক হয়নি';

  @override
  String get notifications => 'নোটিফিকেশন';

  @override
  String get openSettings => 'সেটিংস খুলুন';

  @override
  String get comingSoon => 'শীঘ্রই আসছে';

  @override
  String get loadMore => 'আরও দেখুন';

  @override
  String get about => 'সম্পর্কে';

  @override
  String get sectionCommunity => 'সম্প্রদায়';

  @override
  String get sectionAccount => 'অ্যাকাউন্ট';

  @override
  String get featUpasona => 'দৈনিক উপাসনা';

  @override
  String get featPranayam => 'প্রাণায়াম';

  @override
  String get featAshtanga => 'অষ্টাঙ্গ যোগ';

  @override
  String get featMantra => 'আজকের মন্ত্র';

  @override
  String get featScripture => 'শাস্ত্রপাঠ';

  @override
  String get featSanskrit => 'সংস্কৃত শিক্ষা';

  @override
  String get featLibrary => 'গ্রন্থাগার';

  @override
  String get featQuiz => 'কুইজ';

  @override
  String get featNames => 'নাম নির্বাচন';

  @override
  String get featKids => 'শিশুদের জন্য';

  @override
  String get featChatbot => 'প্রশ্নোত্তর সহায়ক';

  @override
  String get featBhajan => 'ভজন ও কীর্তন';

  @override
  String get featVideos => 'ভিডিও';

  @override
  String get featPanjika => 'পঞ্জিকা';

  @override
  String get featTemples => 'মন্দির';

  @override
  String get featPandits => 'পুরোহিত';

  @override
  String get featEvents => 'অনুষ্ঠান';

  @override
  String get featDonations => 'দান';

  @override
  String get featForum => 'আলোচনা';

  @override
  String get unread => 'অপঠিত';

  @override
  String get region => 'অঞ্চল';

  @override
  String get exactReminders => 'নির্ধারিত সময়ে স্মরণ';

  @override
  String get exactRemindersOff => 'নির্দিষ্ট মিনিটে স্মরণের জন্য অনুমতি দিন';

  @override
  String get exactRemindersOn => 'উপাসনার স্মরণ ঠিক সময়ে আসবে';

  @override
  String get play => 'চালান';

  @override
  String get pause => 'থামান';

  @override
  String get previous => 'পূর্ববর্তী';

  @override
  String get nowPlaying => 'এখন বাজছে';

  @override
  String get speed => 'গতি';

  @override
  String get stop => 'বন্ধ করুন';

  @override
  String get trackNext => 'পরবর্তী';

  @override
  String get upasonaMorning => 'প্রাতঃকালীন উপাসনা';

  @override
  String get upasonaEvening => 'সান্ধ্য উপাসনা';

  @override
  String get stateCompleted => 'সম্পন্ন';

  @override
  String get stateSkipped => 'বাদ';

  @override
  String get stateUpcoming => 'আসন্ন';

  @override
  String get stateOpen => 'এখন চলছে';

  @override
  String get stateMissed => 'সময় পেরিয়েছে';

  @override
  String get stateNone => 'নির্ধারিত নেই';

  @override
  String get stateDisabled => 'বন্ধ';

  @override
  String get begin => 'শুরু করুন';

  @override
  String get complete => 'সম্পন্ন করুন';

  @override
  String get skipToday => 'আজ বাদ দিন';

  @override
  String get skipConfirm => 'আজকের এই উপাসনা বাদ দেবেন?';

  @override
  String get undo => 'ফিরিয়ে নিন';

  @override
  String get signInToLog => 'লগ রাখতে সাইন ইন করুন';

  @override
  String windowAt(int n, String time) {
    return '$time থেকে $n মিনিট';
  }

  @override
  String minutesCount(int n) {
    return '$n মিনিট';
  }

  @override
  String get history => 'ইতিহাস';

  @override
  String get currentStreak => 'বর্তমান ধারা';

  @override
  String get longestStreak => 'দীর্ঘতম ধারা';

  @override
  String get totalSessions => 'মোট উপাসনা';

  @override
  String get totalMinutes => 'মোট মিনিট';

  @override
  String get daysPracticed => 'অনুশীলনের দিন';

  @override
  String thisMonthRate(int rate) {
    return 'এই মাসে $rate%';
  }

  @override
  String get lyrics => 'স্তোত্র';

  @override
  String get transliteration => 'উচ্চারণ';

  @override
  String get meaning => 'অর্থ';

  @override
  String get upasonaSettings => 'উপাসনা সেটিংস';

  @override
  String get slotEnabled => 'চালু';

  @override
  String offsetMinutes(int n) {
    return 'সময় সরানো: $n মিনিট';
  }

  @override
  String get preReminder => 'আগাম স্মরণ';

  @override
  String get preReminderHelp => 'শুরুর ১০ মিনিট আগে মনে করিয়ে দেবে';

  @override
  String get reminderDays => 'কোন দিন';

  @override
  String get snoozeMinutes => 'স্নুজ (মিনিট)';

  @override
  String get missedNudge => 'বাদ পড়লে মনে করিয়ে দিন';

  @override
  String alarmsScheduled(int n) {
    return '$nটি স্মরণ নির্ধারিত';
  }

  @override
  String get benefitOfDay => 'আজকের উপকারিতা';

  @override
  String get alarmBody => 'উপাসনার সময় হয়েছে';

  @override
  String get preAlarmTitle => '১০ মিনিট পরে উপাসনা';

  @override
  String get elapsed => 'সময়';

  @override
  String get legendGreen => 'সব সম্পন্ন';

  @override
  String get legendYellow => 'আংশিক';

  @override
  String get legendRed => 'বাদ পড়েছে';

  @override
  String get legendSkipped => 'বাদ দেওয়া';

  @override
  String get safetyFirst => 'নিরাপত্তা আগে';

  @override
  String get acceptSafety =>
      'আমি পড়েছি এবং নিজের সামর্থ্যের মধ্যে অনুশীলন করব';

  @override
  String get strongWarning =>
      'এই প্রাণায়াম শক্তিশালী। গর্ভাবস্থা, উচ্চ রক্তচাপ, হৃদরোগ বা সাম্প্রতিক অস্ত্রোপচারে করবেন না।';

  @override
  String get levelBeginner => 'প্রারম্ভিক';

  @override
  String get levelIntermediate => 'মধ্যম';

  @override
  String get levelAdvanced => 'উন্নত';

  @override
  String roundsCount(int n) {
    return '$n রাউন্ড';
  }

  @override
  String get phaseInhale => 'শ্বাস নিন';

  @override
  String get phaseHoldIn => 'ধরে রাখুন';

  @override
  String get phaseExhale => 'শ্বাস ছাড়ুন';

  @override
  String get phaseHoldOut => 'বাইরে ধরে রাখুন';

  @override
  String get phaseStroke => 'জোরে শ্বাস ছাড়ুন';

  @override
  String get phaseRest => 'বিশ্রাম';

  @override
  String roundOf(int r, int total) {
    return 'রাউন্ড $r/$total';
  }

  @override
  String get startSession => 'শুরু করুন';

  @override
  String get resume => 'আবার চালু';

  @override
  String get finish => 'শেষ করুন';

  @override
  String get sessionDone => 'অনুশীলন সম্পন্ন';

  @override
  String get sessionSaved => 'সংরক্ষিত হয়েছে — সিঙ্ক হবে';

  @override
  String get instructions => 'নির্দেশনা';

  @override
  String get benefits => 'উপকারিতা';

  @override
  String get safetyNotes => 'সতর্কতা';

  @override
  String get contraindications => 'কারা করবেন না';

  @override
  String sessionsCount(int n) {
    return '$nটি অনুশীলন';
  }

  @override
  String get signInToSave => 'সংরক্ষণ করতে সাইন ইন করুন';

  @override
  String get stopIfDiscomfort =>
      'অস্বস্তি হলে সঙ্গে সঙ্গে থামুন ও স্বাভাবিক শ্বাস নিন।';

  @override
  String get overallStreak => 'সামগ্রিক ধারা';

  @override
  String get week => 'সপ্তাহ';

  @override
  String get month => 'মাস';

  @override
  String get balance => 'ভারসাম্য';

  @override
  String get journal => 'দিনলিপি';

  @override
  String get journalPrivate => 'শুধু আপনি দেখতে পাবেন, এনক্রিপ্ট করে রাখা হয়';

  @override
  String get newEntry => 'নতুন লেখা';

  @override
  String get entryTitle => 'শিরোনাম (ঐচ্ছিক)';

  @override
  String get entryBody => 'আজ কী অনুভব করলেন?';

  @override
  String get todayPrompt => 'আজকের প্রশ্ন';

  @override
  String get writeAboutIt => 'এ নিয়ে লিখুন';

  @override
  String get startTimer => 'টাইমার শুরু';

  @override
  String timerMinutes(int n) {
    return '$n মিনিট';
  }

  @override
  String get timerSaved => 'অনুশীলন যোগ হয়েছে';

  @override
  String get autoFromPranayam => 'প্রাণায়াম অনুশীলন থেকে স্বয়ংক্রিয়';

  @override
  String get reflectedToday => 'আজ মনন করেছি';

  @override
  String get allLimbs => 'সব অঙ্গ';

  @override
  String streakDays(int n) {
    return '$n দিনের ধারা';
  }

  @override
  String get stopTimer => 'থামান ও সংরক্ষণ';

  @override
  String get previousPeriod => 'আগের সময়কাল';

  @override
  String get minutesShort => 'মি';

  @override
  String get chapters => 'অধ্যায়';

  @override
  String chapterN(int n) {
    return 'অধ্যায় $n';
  }

  @override
  String versesCount(int n) {
    return '$nটি শ্লোক';
  }

  @override
  String get plans => 'পাঠ পরিকল্পনা';

  @override
  String get startPlan => 'পরিকল্পনা শুরু';

  @override
  String dayN(int n) {
    return 'দিন $n';
  }

  @override
  String get markDayDone => 'আজকের পাঠ সম্পন্ন';

  @override
  String get leavePlan => 'পরিকল্পনা ছাড়ুন';

  @override
  String get continueReading => 'পড়া চালিয়ে যান';

  @override
  String get bookmarks => 'বুকমার্ক';

  @override
  String get bookmark => 'বুকমার্ক করুন';

  @override
  String get removeBookmark => 'বুকমার্ক সরান';

  @override
  String get note => 'টীকা';

  @override
  String get addNote => 'টীকা লিখুন';

  @override
  String get wordMeanings => 'শব্দার্থ';

  @override
  String get commentary => 'ভাষ্য';

  @override
  String get search => 'খুঁজুন';

  @override
  String get searchHint => 'শ্লোক বা শব্দ খুঁজুন';

  @override
  String get noResults => 'কিছু পাওয়া যায়নি';

  @override
  String planProgress(int p) {
    return '$p% সম্পন্ন';
  }

  @override
  String get dayDone => 'দিন সম্পন্ন';

  @override
  String get myPlans => 'আমার পরিকল্পনা';

  @override
  String get playChapter => 'অধ্যায় শুনুন';

  @override
  String readCount(int read, int total) {
    return '$read/$total পঠিত';
  }

  @override
  String get wordOfDay => 'আজকের শব্দ';

  @override
  String get courses => 'কোর্স';

  @override
  String lessonsCount(int n) {
    return '$nটি পাঠ';
  }

  @override
  String get tests => 'পরীক্ষা';

  @override
  String get takeTest => 'পরীক্ষা দিন';

  @override
  String passingScore(int n) {
    return 'পাস নম্বর $n%';
  }

  @override
  String get check => 'যাচাই';

  @override
  String get correctAnswer => 'সঠিক!';

  @override
  String get wrongAnswer => 'ঠিক হয়নি';

  @override
  String get continueLabel => 'এগিয়ে যান';

  @override
  String get lessonComplete => 'পাঠ সম্পন্ন';

  @override
  String xpEarned(int n) {
    return '+$n XP';
  }

  @override
  String get reviewCards => 'কার্ড পুনরাবৃত্তি';

  @override
  String dueCount(int n) {
    return '$nটি বাকি';
  }

  @override
  String get noDue => 'এখন পুনরাবৃত্তির কিছু নেই';

  @override
  String get showAnswer => 'উত্তর দেখুন';

  @override
  String get grade0 => 'ভুলে গেছি';

  @override
  String get grade3 => 'কঠিন';

  @override
  String get grade4 => 'ভালো';

  @override
  String get grade5 => 'সহজ';

  @override
  String get certificates => 'সনদপত্র';

  @override
  String get share => 'শেয়ার';

  @override
  String get download => 'ডাউনলোড';

  @override
  String verifyAt(String url) {
    return 'যাচাই করুন: $url';
  }

  @override
  String get testPassed => 'উত্তীর্ণ';

  @override
  String get testFailed => 'এখনও উত্তীর্ণ নয়';

  @override
  String scorePercent(int n) {
    return '$n%';
  }

  @override
  String get record => 'রেকর্ড';

  @override
  String get stopRecording => 'থামান';

  @override
  String get listenTarget => 'শুনুন';

  @override
  String get selfGood => 'ঠিক শোনাল';

  @override
  String get selfClose => 'কাছাকাছি';

  @override
  String get selfPractice => 'আরও অনুশীলন দরকার';

  @override
  String get micDenied => 'রেকর্ড করতে মাইক্রোফোনের অনুমতি দরকার';

  @override
  String get matchHint => 'বাঁদিকের একটিতে ট্যাপ করুন, তারপর তার জোড়া';

  @override
  String get startLesson => 'পাঠ শুরু';

  @override
  String get howDidItSound => 'কেমন শোনাল?';

  @override
  String get previousDay => 'আগের দিন';

  @override
  String get nextDay => 'পরের দিন';

  @override
  String get allCategories => 'সব';

  @override
  String get downloaded => 'ডাউনলোড করা';

  @override
  String get downloadOffline => 'অফলাইনের জন্য ডাউনলোড';

  @override
  String get removeDownload => 'ডাউনলোড মুছুন';

  @override
  String get savedOffline => 'অফলাইনে সংরক্ষিত';

  @override
  String get readNow => 'পড়ুন';

  @override
  String pagesCount(int n) {
    return '$n পৃষ্ঠা';
  }

  @override
  String pageOf(int page, int total) {
    return 'পৃষ্ঠা $page / $total';
  }

  @override
  String get goToPage => 'পৃষ্ঠায় যান';

  @override
  String get addBookmark => 'বুকমার্ক যোগ করুন';

  @override
  String get bookmarkLabel => 'লেবেল (ঐচ্ছিক)';

  @override
  String get noBookmarks => 'এখনও কোনো বুকমার্ক নেই';

  @override
  String get searchInBook => 'বইয়ের ভেতরে খুঁজুন';

  @override
  String get recentlyRead => 'সম্প্রতি পড়া';

  @override
  String get previousPage => 'আগের পৃষ্ঠা';

  @override
  String get nextPage => 'পরের পৃষ্ঠা';

  @override
  String pageN(int n) {
    return 'পৃষ্ঠা $n';
  }

  @override
  String get tithi => 'তিথি';

  @override
  String get nakshatra => 'নক্ষত্র';

  @override
  String get sunrise => 'সূর্যোদয়';

  @override
  String get sunset => 'সূর্যাস্ত';

  @override
  String get moonrise => 'চন্দ্রোদয়';

  @override
  String get moonset => 'চন্দ্রাস্ত';

  @override
  String get rahuKaal => 'রাহুকাল';

  @override
  String untilTime(String time) {
    return '$time পর্যন্ত';
  }

  @override
  String get festivalsTitle => 'উৎসব';

  @override
  String get upcomingTitle => 'আসন্ন';

  @override
  String get follow => 'অনুসরণ করুন';

  @override
  String get following => 'অনুসরণ করছেন';

  @override
  String get festivalReminders => 'উৎসব রিমাইন্ডার';

  @override
  String get remindFestivals => 'কোন উৎসবের রিমাইন্ডার';

  @override
  String get festivalsAll => 'সব';

  @override
  String get festivalsFollowed => 'অনুসৃত';

  @override
  String get festivalsNone => 'কোনোটি নয়';

  @override
  String get ekadashi => 'একাদশী';

  @override
  String get purnima => 'পূর্ণিমা';

  @override
  String get amavasya => 'অমাবস্যা';

  @override
  String daysBeforeN(int n) {
    return '$n দিন আগে';
  }

  @override
  String get onTheDay => 'সেদিনই';

  @override
  String get reminderTime => 'রিমাইন্ডারের সময়';

  @override
  String get reminderToday => 'আজ';

  @override
  String reminderInDays(int n) {
    return '$n দিন পর';
  }

  @override
  String get previousMonth => 'আগের মাস';

  @override
  String get nextMonth => 'পরের মাস';

  @override
  String nextOn(String date) {
    return 'পরবর্তী: $date';
  }

  @override
  String get dateNotAnnounced => 'তারিখ ঘোষিত হয়নি';

  @override
  String get noPanjikaDay => 'এই দিনের পঞ্জিকা নেই';

  @override
  String get localRemindersNote => 'রিমাইন্ডার এই ডিভাইসে নির্ধারিত হয়';

  @override
  String get signInToFollow => 'উৎসব অনুসরণ করতে সাইন ইন করুন';

  @override
  String get goToToday => 'আজকের দিনে যান';

  @override
  String get discover => 'আবিষ্কার';

  @override
  String get favorites => 'প্রিয়';

  @override
  String get playlists => 'প্লেলিস্ট';

  @override
  String get downloads => 'ডাউনলোড';

  @override
  String get popular => 'জনপ্রিয়';

  @override
  String get albums => 'অ্যালবাম';

  @override
  String get recentlyPlayed => 'সম্প্রতি শোনা';

  @override
  String get playAll => 'সব বাজান';

  @override
  String get addToFavorites => 'প্রিয়তে যোগ করুন';

  @override
  String get removeFromFavorites => 'প্রিয় থেকে সরান';

  @override
  String get addToPlaylist => 'প্লেলিস্টে যোগ করুন';

  @override
  String get newPlaylist => 'নতুন প্লেলিস্ট';

  @override
  String get renamePlaylist => 'নাম বদলান';

  @override
  String get removeFromPlaylist => 'প্লেলিস্ট থেকে সরান';

  @override
  String addedToPlaylist(String name) {
    return '$name-এ যোগ হয়েছে';
  }

  @override
  String get trackDetails => 'বিস্তারিত';

  @override
  String get searchBhajans => 'ভজন খুঁজুন';

  @override
  String tracksN(int n) {
    return '$nটি গান';
  }

  @override
  String get signInForPlaylists => 'প্রিয় ও প্লেলিস্টের জন্য সাইন ইন করুন';

  @override
  String get downloadsUnsupported => 'এই ডিভাইসে অফলাইন ডাউনলোড নেই';

  @override
  String get moreActions => 'আরও';

  @override
  String get chatTitle => 'শাস্ত্র নিয়ে প্রশ্ন করুন';

  @override
  String get chatIntro =>
      'উত্তর শুধু অনুমোদিত উৎস থেকে, উদ্ধৃতিসহ। উৎসে না থাকলে উত্তরে তা-ই বলা হয়।';

  @override
  String get chatPlaceholder => 'প্রশ্ন লিখুন';

  @override
  String get chatSend => 'জিজ্ঞাসা';

  @override
  String get chatTraditions => 'সম্প্রদায়';

  @override
  String get chatSources => 'উৎস';

  @override
  String get chatHelpful => 'সহায়ক';

  @override
  String get chatNotHelpful => 'সহায়ক নয়';

  @override
  String get chatFlag => 'উত্তর রিপোর্ট করুন';

  @override
  String get chatFlagReason => 'উত্তরে কী ভুল?';

  @override
  String get chatFlagged => 'রিপোর্ট হয়েছে। একজন পর্যালোচক দেখবেন।';

  @override
  String get chatConversations => 'আগের কথোপকথন';

  @override
  String get chatNew => 'নতুন কথোপকথন';

  @override
  String get chatThinking => 'উৎসে খোঁজা হচ্ছে…';

  @override
  String get chatRateLimited =>
      'অল্প সময়ে অনেক প্রশ্ন করেছেন। কিছুক্ষণ পরে আবার চেষ্টা করুন।';

  @override
  String get chatStop => 'থামান';

  @override
  String get chatStopped => 'থামানো হয়েছে।';

  @override
  String get chatScope =>
      'গীতা, উপনিষদ ও লাইব্রেরির অন্যান্য গ্রন্থ নিয়ে প্রশ্ন করুন। জ্যোতিষ, পূজাবিধি বা ব্রতকথার মতো বিষয় এই সহায়কের আওতার বাইরে।';

  @override
  String chatCitation(int n) {
    return 'উৎস $n';
  }

  @override
  String get chatNotFoundHelp =>
      'অন্যভাবে লিখে দেখুন, বা নির্দিষ্ট গ্রন্থ বা শ্লোক নিয়ে জিজ্ঞাসা করুন।';

  @override
  String get chatPage => 'পৃ.';

  @override
  String get chatNoConversations => 'এখনও কোনো কথোপকথন নেই।';

  @override
  String get chatUntitled => 'শিরোনামহীন';

  @override
  String get tradGeneral => 'সাধারণ';

  @override
  String get tradVaishnava => 'বৈষ্ণব';

  @override
  String get tradShaiva => 'শৈব';

  @override
  String get tradShakta => 'শাক্ত';

  @override
  String get tradSmarta => 'স্মার্ত';

  @override
  String get tradAdvaita => 'অদ্বৈত';

  @override
  String get tradDvaita => 'দ্বৈত';

  @override
  String get tradVishishtadvaita => 'বিশিষ্টাদ্বৈত';

  @override
  String get namesTitle => 'শিশুর নাম';

  @override
  String get namesLetter => 'প্রথম অক্ষর';

  @override
  String get namesGender => 'লিঙ্গ';

  @override
  String get namesGenderBoy => 'ছেলে';

  @override
  String get namesGenderGirl => 'মেয়ে';

  @override
  String get namesGenderUnisex => 'উভয়';

  @override
  String get namesNakshatra => 'নক্ষত্র';

  @override
  String get namesRashi => 'রাশি';

  @override
  String get namesOrigin => 'উৎপত্তি';

  @override
  String get namesMeaning => 'অর্থ';

  @override
  String get namesShareList => 'প্রিয় নামগুলো শেয়ার করুন';

  @override
  String get namesShared => 'শেয়ার করা তালিকা';

  @override
  String get namesSubtitle => 'অক্ষর, নক্ষত্র ও উৎস অনুযায়ী অর্থবহ নাম';

  @override
  String get namesSearch => 'নাম বা অর্থ খুঁজুন';

  @override
  String get namesScript => 'লিপি';

  @override
  String namesClear(int n) {
    return 'ফিল্টার মুছুন ($n)';
  }

  @override
  String get namesEmpty => 'এই ফিল্টারে কোনো নাম নেই।';

  @override
  String namesSyllables(String list) {
    return 'প্রচলিত শুরুর ধ্বনি: $list';
  }

  @override
  String get namesNoFavorites =>
      'এখনও কোনো প্রিয় নাম নেই। নামের হৃদয় চিহ্নে চাপুন।';

  @override
  String get namesListTitle => 'তালিকার শিরোনাম';

  @override
  String namesSharedCount(int n, String date) {
    return '$nটি নাম · শেয়ার $date';
  }

  @override
  String get namesSignInToSave => 'পছন্দের নাম রাখতে সাইন ইন করুন।';

  @override
  String get namesOriginSanskrit => 'সংস্কৃত';

  @override
  String get namesOriginBengali => 'বাংলা';

  @override
  String get namesOriginHindi => 'হিন্দি';

  @override
  String get namesOriginTamil => 'তামিল';

  @override
  String get namesOriginTelugu => 'তেলুগু';

  @override
  String get namesOriginMarathi => 'মারাঠি';

  @override
  String get namesOriginGujarati => 'গুজরাটি';

  @override
  String get namesOriginOther => 'অন্যান্য';

  @override
  String get linkCopied => 'লিংক কপি হয়েছে';

  @override
  String get quizTitle => 'কুইজ';

  @override
  String get quizDaily => 'আজকের কুইজ';

  @override
  String get quizTopics => 'বিষয়';

  @override
  String quizQuestions(int n) {
    return '$nটি প্রশ্ন';
  }

  @override
  String get quizStart => 'কুইজ শুরু';

  @override
  String quizQuestion(int n, int total) {
    return '$totalটির মধ্যে $n নম্বর প্রশ্ন';
  }

  @override
  String get quizFinish => 'ফলাফল দেখুন';

  @override
  String quizResult(int correct, int total) {
    return '$totalটির মধ্যে $correctটি সঠিক';
  }

  @override
  String quizXpEarned(int n) {
    return '+$n XP';
  }

  @override
  String get quizHistory => 'ইতিহাস';

  @override
  String get quizLeaderboards => 'লিডারবোর্ড';

  @override
  String get quizBadges => 'ব্যাজ';

  @override
  String quizTimeLeft(int n) {
    return '$n সেকেন্ড বাকি';
  }

  @override
  String get quizSubtitle => 'যা শিখেছেন যাচাই করুন, XP অর্জন করুন';

  @override
  String get quizSignIn => 'কুইজ দিতে, XP ও ব্যাজ পেতে সাইন ইন করুন।';

  @override
  String get quizNoDaily => 'আজ কোনো দৈনিক কুইজ নেই।';

  @override
  String get quizDoneToday => 'আজ সম্পন্ন';

  @override
  String get quizCategories => 'বিভাগ';

  @override
  String get quizNoTopics => 'এই বিভাগে এখনও কুইজ নেই।';

  @override
  String quizBest(int n) {
    return 'সেরা $n%';
  }

  @override
  String get quizDifficultyEasy => 'সহজ';

  @override
  String get quizDifficultyMedium => 'মাঝারি';

  @override
  String get quizDifficultyHard => 'কঠিন';

  @override
  String quizLevel(int n) {
    return 'স্তর $n';
  }

  @override
  String quizXpTotal(int n) {
    return '$n XP';
  }

  @override
  String quizToNext(int n) {
    return 'পরের স্তরে যেতে $n XP';
  }

  @override
  String quizStreak(int n) {
    return '$n দিনের ধারা';
  }

  @override
  String quizLongest(int n) {
    return 'সেরা: $n দিন';
  }

  @override
  String quizBadgeCount(int n, int total) {
    return '$n/$total ব্যাজ';
  }

  @override
  String quizTimed(int n) {
    return '$n মিনিট সময়';
  }

  @override
  String get quizRules =>
      'প্রতিটি প্রশ্নে একটি উত্তর বাছুন। শেষ করার আগে পিছনে যেতে পারবেন। প্রতিটি কুইজের প্রথম চেষ্টায় XP মেলে।';

  @override
  String quizAnswered(int n, int total) {
    return '$n/$total উত্তর দেওয়া';
  }

  @override
  String get quizLate => 'সময় শেষ হয়েছিল: XP নেই';

  @override
  String get quizNoXp => 'এবার XP নেই';

  @override
  String get quizNewBadges => 'নতুন ব্যাজ!';

  @override
  String get quizRetry => 'আবার চেষ্টা';

  @override
  String get quizMore => 'আরও কুইজ';

  @override
  String get quizReview => 'উত্তর দেখুন';

  @override
  String quizYourAnswer(String a) {
    return 'আপনার উত্তর: $a';
  }

  @override
  String quizCorrectAnswer(String a) {
    return 'সঠিক উত্তর: $a';
  }

  @override
  String get quizSkipped => 'উত্তর দেওয়া হয়নি';

  @override
  String get quizNoHistory => 'এখনও কোনো কুইজ দেওয়া হয়নি।';

  @override
  String get quizNoBadges => 'এখনও কোনো ব্যাজ নেই।';

  @override
  String quizEarnedOn(String date) {
    return '$date-এ অর্জিত';
  }

  @override
  String get quizLocked => 'এখনও অর্জিত হয়নি';

  @override
  String get quizBoardNote =>
      'লিডারবোর্ড শুধু কুইজ ও সংস্কৃত শেখার জন্য, দৈনিক সাধনার জন্য নয়।';

  @override
  String get quizBoardSource => 'বোর্ড';

  @override
  String get quizBoardPeriod => 'সময়কাল';

  @override
  String quizYourRank(int rank, int xp) {
    return 'আপনার স্থান: #$rank · $xp XP';
  }

  @override
  String get quizNotRanked => 'এই বোর্ডে আসতে XP অর্জন করুন।';

  @override
  String get quizEmptyBoard => 'এই বোর্ডে এখনও কেউ নেই।';

  @override
  String get quizPlayer => 'নাম';

  @override
  String get leaderboardQuiz => 'কুইজ';

  @override
  String get leaderboardSanskrit => 'সংস্কৃত';

  @override
  String get leaderboardWeek => 'এই সপ্তাহ';

  @override
  String get leaderboardAll => 'সর্বকালের';

  @override
  String get leaderboardYou => 'আপনি';

  @override
  String get kidsTitle => 'ছোটদের কোণ';

  @override
  String get kidsGate => 'বড়দের জিজ্ঞাসা করো';

  @override
  String get kidsGateHelp => 'চালিয়ে যেতে এর উত্তর দিন।';

  @override
  String get kidsPin => 'অভিভাবকের পিন';

  @override
  String get kidsSetPin => 'অভিভাবকের পিন ঠিক করুন';

  @override
  String get kidsMoral => 'শিক্ষা';

  @override
  String get kidsQuiz => 'ছোট্ট কুইজ';

  @override
  String kidsReadMinutes(int n) {
    return '$n মিনিটের পাঠ';
  }

  @override
  String kidsAge(int min, int max) {
    return 'বয়স $min–$max';
  }

  @override
  String get kidsSettings => 'অভিভাবকের সেটিংস';

  @override
  String get kidsChildAge => 'শিশুর বয়স';

  @override
  String get kidsDailyLimit => 'দৈনিক সীমা (মিনিট)';

  @override
  String get kidsSubtitle => 'শিশুদের জন্য জ্ঞান ও সাহসের গল্প';

  @override
  String get kidsParents => 'অভিভাবকদের জন্য';

  @override
  String get kidsAgeFilter => 'বয়স';

  @override
  String kidsAgeN(int n) {
    return '$n বছর';
  }

  @override
  String get kidsEmpty => 'এই বয়সের জন্য এখনও গল্প নেই।';

  @override
  String get kidsDone => 'শেষ';

  @override
  String get kidsContinue => 'চালিয়ে যাও';

  @override
  String get kidsListen => 'গল্পটি শোনো';

  @override
  String kidsPageOf(int n, int total) {
    return 'পাতা $n / $total';
  }

  @override
  String kidsScore(int n, int total) {
    return '$totalটির মধ্যে $nটি ঠিক!';
  }

  @override
  String get kidsMoreStories => 'আরও গল্প';

  @override
  String get kidsBackToStory => 'গল্পে ফিরে যাও';

  @override
  String get kidsCheck => 'উত্তর মিলিয়ে দেখো';

  @override
  String get kidsAnswer => 'উত্তর';

  @override
  String get kidsWrongAnswer => 'ঠিক হয়নি। এই নতুন প্রশ্নটি দেখুন।';

  @override
  String kidsWrongPin(int n) {
    return 'ভুল পিন। আর $n বার চেষ্টা করা যাবে।';
  }

  @override
  String get kidsPinLocked => 'অনেকবার ভুল পিন। কয়েক মিনিট পরে চেষ্টা করুন।';

  @override
  String get kidsKidMode => 'শিশু মোড';

  @override
  String get kidsKidModeHelp =>
      'শিশু মোডে এই ডিভাইসে শুধু শিশুদের অংশ দেখা যায়। বের হতে অভিভাবকের অনুমতি লাগে।';

  @override
  String get kidsStartKidMode => 'শিশু মোড চালু করুন';

  @override
  String get kidsExitKidMode => 'শিশু মোড বন্ধ করুন';

  @override
  String get kidsSignInForSettings =>
      'পিন, শিশুর বয়স ও দৈনিক সীমা ঠিক করতে সাইন ইন করুন।';

  @override
  String get kidsNoLimit => 'সীমা নেই';

  @override
  String get kidsPinSet => 'পিন সেট করা আছে। শুধু পিন দিয়েই অভিভাবক অংশ খোলে।';

  @override
  String get kidsPinHelp =>
      'পিন না থাকলে একটি বড়দের অঙ্ক দিয়ে অভিভাবক অংশ খোলে।';

  @override
  String get kidsChangePin => 'নতুন পিন';

  @override
  String get kidsPinRule => '৪–৬ অঙ্ক';

  @override
  String get kidsRemovePin => 'পিন সরান';

  @override
  String get kidsPinWillClear => 'সংরক্ষণ করলে পিন সরে যাবে';

  @override
  String get kidsRemovePinConfirm =>
      'অভিভাবক পিন সরাবেন? তার বদলে অঙ্কের প্রশ্ন ব্যবহার হবে।';

  @override
  String kidsTimeLeft(int n) {
    return 'আজ আর $n মিনিট';
  }

  @override
  String get kidsTimeUp => 'আজকের গল্পের সময় শেষ';

  @override
  String get kidsTimeUpHelp => 'কাল আবার এসো! বড়রা সীমা বদলাতে পারেন।';

  @override
  String get submit => 'জমা দিন';
}
