// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appName => 'Daily Vedic Life';

  @override
  String get navToday => 'আজ';

  @override
  String get navPractice => 'সাধনা';

  @override
  String get navNityakarma => 'নিত্যকর্ম';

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
  String get offlineSaved => 'ইন্টারনেট নেই, আগে সংরক্ষিত তথ্য দেখানো হচ্ছে';

  @override
  String offlineLastOnline(String time) {
    return 'শেষ অনলাইন $time';
  }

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
  String get signInTitle => 'সাইন ইন বা সাইন আপ';

  @override
  String get signInSubtitle => 'আপনার ইমেইল দিন, আমরা একটি ৬ অঙ্কের কোড পাঠাব।';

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
  String get signOut => 'সাইন আউট';

  @override
  String get welcomeTitle => 'Daily Vedic Life-এ স্বাগতম';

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
  String get featSandhya => 'বৈদিক সন্ধ্যা';

  @override
  String get featNityakarma => 'নিত্যকর্মের মন্ত্র';

  @override
  String get nityakarmaSearch => 'বাংলা বা Banglish-এ খুঁজুন';

  @override
  String sandhyaStep(String n, String total) {
    return 'ধাপ $n / $total';
  }

  @override
  String get textSource => 'উৎস';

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
  String get preReminderHelp => 'অ্যালার্মের আগে একটি মৃদু স্মরণ';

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

  @override
  String get templesTitle => 'মন্দির';

  @override
  String get templesNearMe => 'আমার কাছে';

  @override
  String get templesMap => 'মানচিত্র';

  @override
  String get templesList => 'তালিকা';

  @override
  String get templesArati => 'আরতির সময়';

  @override
  String get templesContact => 'যোগাযোগ';

  @override
  String get templesDirections => 'পথনির্দেশ';

  @override
  String get templesVerified => 'যাচাইকৃত';

  @override
  String get templesSubmit => 'মন্দির যোগ করুন';

  @override
  String get templesSubmitHelp =>
      'প্রতিটি জমা একজন মডারেটর যাচাই করার পর দেখা যায়।';

  @override
  String get templesSubmitted => 'ধন্যবাদ। আপনার জমা পর্যালোচনার অপেক্ষায়।';

  @override
  String get templesAddress => 'ঠিকানা';

  @override
  String get templesCity => 'শহর';

  @override
  String get templesCountry => 'দেশ (২ অক্ষরের কোড)';

  @override
  String get templesPickOnMap => 'অবস্থান ঠিক করতে মানচিত্রে ট্যাপ করুন।';

  @override
  String get templesLocationDenied => 'অবস্থান বন্ধ। সব মন্দির দেখানো হচ্ছে।';

  @override
  String get templesSubtitle => 'কাছের বা যেকোনো জায়গার মন্দির খুঁজুন';

  @override
  String get templesView => 'দেখার ধরন';

  @override
  String get templesSearch => 'নাম বা শহর দিয়ে খুঁজুন';

  @override
  String get templesEmpty => 'কোনো মন্দির পাওয়া যায়নি।';

  @override
  String get templesCenterOnMe => 'আমার অবস্থানে নিন';

  @override
  String templesInView(int n) {
    return 'দৃশ্যে $nটি মন্দির';
  }

  @override
  String get templesListInView => 'দৃশ্যের মন্দিরগুলোর তালিকা';

  @override
  String get templesMapFailed => 'মানচিত্র লোড হয়নি। তালিকা ব্যবহার করুন।';

  @override
  String get templesNearHelp =>
      'আশপাশের মন্দির দেখতে অবস্থান দিন। শুধু এই খোঁজার জন্য ব্যবহার হবে।';

  @override
  String get templesUseLocation => 'আমার অবস্থান ব্যবহার করুন';

  @override
  String get templesRadius => 'দূরত্ব';

  @override
  String templesNoneNear(int n) {
    return '$n কিমির মধ্যে কোনো মন্দির নেই।';
  }

  @override
  String get templesUnverified => 'এখনও যাচাই হয়নি';

  @override
  String get templesSuggestEdit => 'সংশোধনের প্রস্তাব দিন';

  @override
  String get templesName => 'মন্দিরের নাম';

  @override
  String get templesPhone => 'ফোন';

  @override
  String get templesWebsite => 'ওয়েবসাইট';

  @override
  String get templesAratiName => 'নাম (যেমন সন্ধ্যা আরতি)';

  @override
  String get templesAddArati => 'আরতির সময় যোগ করুন';

  @override
  String get templesNote => 'মডারেটরের জন্য নোট';

  @override
  String get templesNoLocation => 'এখনও অবস্থান নেই';

  @override
  String get templesMySubmissions => 'আমার জমা';

  @override
  String get templesStatusPending => 'অপেক্ষমাণ';

  @override
  String get templesStatusApproved => 'অনুমোদিত';

  @override
  String get templesStatusRejected => 'গৃহীত হয়নি';

  @override
  String get panditsTitle => 'পুরোহিত';

  @override
  String get panditsBook => 'বুকিং অনুরোধ';

  @override
  String get panditsService => 'সেবা';

  @override
  String get panditsDate => 'তারিখ';

  @override
  String get panditsTime => 'সময়';

  @override
  String get panditsMode => 'ধরন';

  @override
  String get panditsInPerson => 'সরাসরি';

  @override
  String get panditsOnline => 'অনলাইন';

  @override
  String get panditsAddress => 'ঠিকানা';

  @override
  String get panditsNotes => 'নোট';

  @override
  String get panditsPhone => 'যোগাযোগের ফোন';

  @override
  String get panditsRequested =>
      'অনুরোধ পাঠানো হয়েছে। পুরোহিত উত্তর দিলে জানানো হবে।';

  @override
  String get panditsMyBookings => 'আমার বুকিং';

  @override
  String get panditsStatusRequested => 'অনুরোধ করা';

  @override
  String get panditsStatusAccepted => 'গৃহীত';

  @override
  String get panditsStatusDeclined => 'প্রত্যাখ্যাত';

  @override
  String get panditsStatusCancelled => 'বাতিল';

  @override
  String get panditsStatusCompleted => 'সম্পন্ন';

  @override
  String get panditsReview => 'মতামত দিন';

  @override
  String get panditsRating => 'রেটিং';

  @override
  String get panditsNoSlots => 'এই দিনে কোনো খালি সময় নেই।';

  @override
  String get panditsDashboard => 'আমার কাছে আসা অনুরোধ';

  @override
  String get panditsAccept => 'গ্রহণ';

  @override
  String get panditsDecline => 'প্রত্যাখ্যান';

  @override
  String get panditsComplete => 'সম্পন্ন চিহ্নিত করুন';

  @override
  String get panditsSubtitle =>
      'পূজা ও সংস্কারের জন্য পুরোহিত খুঁজুন ও বুক করুন';

  @override
  String get panditsSearch => 'নাম বা সেবা দিয়ে খুঁজুন';

  @override
  String get panditsEmpty => 'কোনো পুরোহিত পাওয়া যায়নি।';

  @override
  String get panditsServices => 'সেবা';

  @override
  String get panditsHours => 'সময়সূচি';

  @override
  String panditsMinutes(int n) {
    return '$n মিনিট';
  }

  @override
  String get panditsReviews => 'রিভিউ';

  @override
  String get panditsNoReviews => 'এখনো কোনো রিভিউ নেই';

  @override
  String get panditsNotAccepting => 'এই পুরোহিত এখন বুকিং নিচ্ছেন না।';

  @override
  String get panditsSignInToBook => 'বুক করতে সাইন ইন করুন।';

  @override
  String get panditsNoBookings => 'কোনো বুকিং নেই।';

  @override
  String get panditsCancelConfirm => 'এই বুকিং বাতিল করবেন?';

  @override
  String get panditsComment => 'মন্তব্য (ঐচ্ছিক)';

  @override
  String get panditsReviewed => 'রিভিউয়ের জন্য ধন্যবাদ।';

  @override
  String get panditsAccepting => 'নতুন বুকিং নিচ্ছি';

  @override
  String get donateTitle => 'দান';

  @override
  String donateRaised(String raised, String goal) {
    return '$goal এর মধ্যে $raised সংগৃহীত';
  }

  @override
  String donateDonors(int n) {
    return '$n জন দাতা';
  }

  @override
  String get donateAmount => 'পরিমাণ';

  @override
  String get donateCurrency => 'মুদ্রা';

  @override
  String get donateAnonymous => 'নাম গোপন রেখে দান';

  @override
  String get donateMessage => 'বার্তা';

  @override
  String get donateName => 'রসিদে নাম';

  @override
  String get donateBeneficiary => 'প্রাপক';

  @override
  String get donateStatusPending =>
      'আপনার ট্রানজেকশন আইডি পেয়েছি। একজন মডারেটর অ্যাকাউন্টের স্টেটমেন্টের সঙ্গে মিলিয়ে দেখবেন, নিশ্চিত হলে আপনাকে জানানো হবে।';

  @override
  String get donateStatusPaid => 'ধন্যবাদ। আপনার দান পৌঁছেছে।';

  @override
  String get donateStatusFailed => 'এই দানটি নিশ্চিত করা যায়নি।';

  @override
  String get donateStatusCancelled => 'পেমেন্ট বাতিল হয়েছে।';

  @override
  String get donateReceipt => 'রসিদ ডাউনলোড';

  @override
  String get donateMine => 'আমার দান';

  @override
  String get donateSubtitle => 'মন্দির ও সেবা প্রকল্পে দান করুন';

  @override
  String get donateEmpty => 'এখন কোনো চলমান প্রচারাভিযান নেই।';

  @override
  String donateEndsOn(String date) {
    return 'শেষ হবে $date';
  }

  @override
  String get donateClosed => 'এই প্রচারাভিযান বন্ধ।';

  @override
  String get donateRecent => 'সাম্প্রতিক দাতা';

  @override
  String get donateAnonymousDonor => 'বেনামী দাতা';

  @override
  String get donateCustom => 'অন্য পরিমাণ';

  @override
  String donateMinimum(String amount) {
    return 'সর্বনিম্ন $amount';
  }

  @override
  String get donateEmail => 'ইমেইল';

  @override
  String get donateGuestHelp => 'রসিদ পাঠাতে ইমেইল বা ফোন দিন।';

  @override
  String get donateCheck => 'আবার দেখুন';

  @override
  String get donateNoDonations => 'এখনো কোনো দান নেই।';

  @override
  String get donateStatusRefunded => 'এই দান ফেরত দেওয়া হয়েছে।';

  @override
  String get donateStatePending => 'যাচাই চলছে';

  @override
  String get donateStateSucceeded => 'প্রাপ্ত';

  @override
  String get donateStateFailed => 'নিশ্চিত হয়নি';

  @override
  String get donateStateCancelled => 'বাতিল';

  @override
  String get donateStateRefunded => 'ফেরত';

  @override
  String get eventsTitle => 'অনুষ্ঠান';

  @override
  String get eventsGoing => 'যাচ্ছি';

  @override
  String get eventsInterested => 'আগ্রহী';

  @override
  String get eventsNotGoing => 'যাচ্ছি না';

  @override
  String eventsSeatsLeft(int n) {
    return '$nটি আসন বাকি';
  }

  @override
  String get eventsFull => 'আসন পূর্ণ: অপেক্ষমাণ তালিকায় যোগ হবেন';

  @override
  String get eventsCalendar => 'ক্যালেন্ডারে যোগ করুন';

  @override
  String get eventsOnline => 'অনলাইনে যোগ দিন';

  @override
  String get eventsCancelled => 'বাতিল';

  @override
  String get eventsMine => 'আমার অনুষ্ঠান';

  @override
  String get eventsGuests => 'অতিথি';

  @override
  String get eventsSubtitle => 'সৎসঙ্গ, কীর্তন ও উৎসব';

  @override
  String get eventsEmpty => 'আসন্ন কোনো অনুষ্ঠান নেই।';

  @override
  String get eventsKindLabel => 'ধরন';

  @override
  String get eventsKindSatsang => 'সৎসঙ্গ';

  @override
  String get eventsKindKirtan => 'কীর্তন';

  @override
  String get eventsKindFestival => 'উৎসব';

  @override
  String get eventsKindClass => 'ক্লাস';

  @override
  String get eventsKindSeva => 'সেবা';

  @override
  String get eventsKindRetreat => 'রিট্রিট';

  @override
  String get eventsKindOther => 'অন্যান্য';

  @override
  String get eventsOnlineEvent => 'অনলাইন';

  @override
  String eventsGoingCount(int n) {
    return '$n জন যাচ্ছেন';
  }

  @override
  String eventsInterestedCount(int n) {
    return '$n জন আগ্রহী';
  }

  @override
  String get eventsFullShort => 'পূর্ণ';

  @override
  String get eventsWhen => 'কখন';

  @override
  String get eventsWhere => 'কোথায়';

  @override
  String get eventsOrganizer => 'আয়োজক';

  @override
  String get eventsRsvp => 'আপনি কি যাবেন?';

  @override
  String get eventsOnWaitlist => 'আপনি অপেক্ষা-তালিকায় আছেন।';

  @override
  String get eventsReminder => 'রিমাইন্ডার';

  @override
  String eventsReminderMinutes(int n) {
    return '$n মিনিট আগে';
  }

  @override
  String eventsReminderHours(int n) {
    return '$n ঘণ্টা আগে';
  }

  @override
  String get eventsReminderDay => '১ দিন আগে';

  @override
  String get eventsSignInToRsvp => 'সাড়া দিতে সাইন ইন করুন।';

  @override
  String get eventsEnded => 'এই অনুষ্ঠান শেষ হয়েছে।';

  @override
  String get eventsNoMine => 'আপনি কোনো অনুষ্ঠানে সাড়া দেননি।';

  @override
  String get forumTitle => 'আলোচনা';

  @override
  String get forumNewPost => 'প্রশ্ন করুন';

  @override
  String get forumPostTitle => 'শিরোনাম';

  @override
  String get forumPostBody => 'বিস্তারিত';

  @override
  String get forumCategory => 'বিভাগ';

  @override
  String get forumTags => 'ট্যাগ (কমা দিয়ে)';

  @override
  String forumAnswers(int n) {
    return '$nটি উত্তর';
  }

  @override
  String get forumAnswer => 'আপনার উত্তর';

  @override
  String get forumPostAnswer => 'উত্তর দিন';

  @override
  String get forumAccept => 'উত্তর গ্রহণ';

  @override
  String get forumAccepted => 'গৃহীত উত্তর';

  @override
  String get forumReport => 'রিপোর্ট';

  @override
  String get forumReportReason => 'কারণ';

  @override
  String get forumReported => 'রিপোর্ট হয়েছে। ধন্যবাদ।';

  @override
  String get forumHeld => 'আপনার পোস্ট মডারেটরের অপেক্ষায়।';

  @override
  String get forumSortActive => 'সক্রিয়';

  @override
  String get forumSortNew => 'নতুন';

  @override
  String get forumSortTop => 'শীর্ষ';

  @override
  String get forumSortUnanswered => 'উত্তরহীন';

  @override
  String get forumReasonSpam => 'স্প্যাম';

  @override
  String get forumReasonHate => 'বিদ্বেষ';

  @override
  String get forumReasonHarassment => 'হয়রানি';

  @override
  String get forumReasonOffTopic => 'অপ্রাসঙ্গিক';

  @override
  String get forumReasonMisinformation => 'ভুল তথ্য';

  @override
  String get forumReasonOther => 'অন্যান্য';

  @override
  String get forumLocked => 'এই আলোচনা বন্ধ।';

  @override
  String get forumSubtitle => 'প্রশ্ন করুন, অভিজ্ঞতা ভাগ করুন';

  @override
  String get forumSearch => 'আলোচনা খুঁজুন';

  @override
  String get forumSortLabel => 'সাজান';

  @override
  String get forumEmpty => 'এখানে এখনো কোনো আলোচনা নেই।';

  @override
  String get forumGuidelines =>
      'সম্মানজনক থাকুন। ব্যক্তিগত তথ্য শেয়ার করবেন না।';

  @override
  String get forumUpvote => 'উপযোগী';

  @override
  String get forumDownvote => 'অনুপযোগী';

  @override
  String forumScore(int n) {
    return 'স্কোর $n';
  }

  @override
  String get forumEdited => 'সম্পাদিত';

  @override
  String get forumDeleteConfirm => 'মুছে ফেলবেন?';

  @override
  String get forumNoAnswers => 'এখনো কোনো উত্তর নেই। প্রথম উত্তর দিন।';

  @override
  String get forumPending => 'পর্যালোচনার অপেক্ষায়';

  @override
  String get forumSignInToAnswer => 'উত্তর দিতে সাইন ইন করুন।';

  @override
  String get videosTitle => 'ভিডিও';

  @override
  String get videosSubtitle => 'প্রবচন, অনুশীলন ও ভজনের ভিডিও';

  @override
  String get videosSearch => 'ভিডিও খুঁজুন';

  @override
  String get videosCategory => 'বিভাগ';

  @override
  String get videosEmpty => 'কোনো ভিডিও পাওয়া যায়নি।';

  @override
  String get videosRelated => 'সম্পর্কিত ভিডিও';

  @override
  String get videosWatchExternal => 'ভিডিওটি দেখুন';

  @override
  String get videosUnavailable => 'এই ভিডিও এখন চালানো যাচ্ছে না।';

  @override
  String get videosNoFavorites => 'কোনো প্রিয় ভিডিও নেই।';

  @override
  String get videosCatDiscourse => 'প্রবচন';

  @override
  String get videosCatGuidedPractice => 'নির্দেশিত অনুশীলন';

  @override
  String get videosCatPranayam => 'প্রাণায়াম';

  @override
  String get videosCatYoga => 'যোগ';

  @override
  String get videosCatScripture => 'শাস্ত্র';

  @override
  String get videosCatSanskrit => 'সংস্কৃত';

  @override
  String get videosCatBhajan => 'ভজন';

  @override
  String get videosCatFestival => 'উৎসব';

  @override
  String get videosCatKids => 'শিশু';

  @override
  String get videosCatOther => 'অন্যান্য';

  @override
  String get upasonaStatusTitle => 'আজকের উপাসনা';

  @override
  String statusStartsIn(String slot) {
    return '$slot শুরু হতে বাকি';
  }

  @override
  String statusEndsIn(String slot) {
    return '$slot চলছে · শেষ হতে বাকি';
  }

  @override
  String get statusAllDone => 'আজকের উপাসনা সম্পূর্ণ 🙏';

  @override
  String get statusDayOver => 'আজকের উপাসনার সময় শেষ';

  @override
  String get statusNoSchedule => 'আজ কোনো উপাসনার সময় নেই';

  @override
  String statusNextAt(String slot, String time) {
    return 'পরবর্তী: $slot, $time';
  }

  @override
  String statusDoneCount(int done, int total) {
    return '$done/$total সম্পন্ন';
  }

  @override
  String get statusDone => 'সম্পন্ন';

  @override
  String get statusPending => 'বাকি';

  @override
  String hoursMinutes(int h, int m) {
    return '$h ঘণ্টা $m মিনিট';
  }

  @override
  String get widgetStartsIn => 'শুরু হতে বাকি';

  @override
  String get widgetEndsIn => 'শেষ হতে বাকি';

  @override
  String get alarmSound => 'অ্যালার্মের শব্দ';

  @override
  String get soundConch => 'শঙ্খ';

  @override
  String get soundBell => 'ঘণ্টা';

  @override
  String get soundTempleBell => 'মন্দিরের ঘণ্টা';

  @override
  String get soundFlute => 'বাঁশি';

  @override
  String get soundOm => 'ওঁ';

  @override
  String get soundDefault => 'ফোনের ডিফল্ট';

  @override
  String get alarmHelpTitle => 'অ্যালার্ম ঠিকমতো বাজছে তো?';

  @override
  String get alarmHelpSubtitle => 'ফোনের সেটিং ও সীমাবদ্ধতা';

  @override
  String get alarmHelpIntro =>
      'উপাসনার অ্যালার্ম ফোনেই নির্ধারিত থাকে, তাই ইন্টারনেট ছাড়াও বাজে। নিচের সেটিংগুলো ঠিক থাকলে অ্যালার্ম সময়মতো বাজবে।';

  @override
  String get alarmHelpChecks => 'এই ফোনে';

  @override
  String get alarmFullScreen => 'লক স্ক্রিনে পূর্ণ পর্দায় অ্যালার্ম';

  @override
  String get alarmFullScreenHelp =>
      'Android 14 থেকে এটি আলাদা করে চালু করতে হতে পারে';

  @override
  String get batteryTitle => 'ব্যাটারি অপ্টিমাইজেশন';

  @override
  String get batteryExempt => 'Daily Vedic Life ব্যাটারি সীমার বাইরে আছে';

  @override
  String get batteryRestricted =>
      'ফোন অ্যালার্ম দেরিতে দিতে পারে; \"Unrestricted\" করুন';

  @override
  String get batteryStepsTitle => 'ব্যাটারি সেটিং যেভাবে বদলাবেন';

  @override
  String get batteryStepGeneric =>
      'সেটিংস → অ্যাপস → Daily Vedic Life → ব্যাটারি → \"Unrestricted\" বা \"Don\'t optimize\"';

  @override
  String get batteryStepSamsung =>
      'Samsung: ব্যাটারি → \"Never sleeping apps\"-এ Daily Vedic Life যোগ করুন';

  @override
  String get batteryStepXiaomi =>
      'Xiaomi/Redmi/POCO: \"Autostart\" চালু করুন এবং Battery saver → \"No restrictions\"';

  @override
  String get batteryStepOppo =>
      'Oppo/Vivo/Realme: \"Allow background activity\" ও \"Auto launch\" চালু করুন';

  @override
  String get batteryStepHuawei =>
      'Huawei/Honor: App launch → Daily Vedic Life → \"Manage manually\", সব চালু রাখুন';

  @override
  String get alarmLimitsTitle => 'এই প্ল্যাটফর্মের সীমাবদ্ধতা';

  @override
  String get androidLimitExact =>
      '\"সঠিক সময়ে রিমাইন্ডার\" বন্ধ থাকলে অ্যালার্ম কয়েক মিনিট দেরিতে বাজতে পারে';

  @override
  String get androidLimitForceStop =>
      'সেটিংস থেকে \"Force stop\" করলে পরের বার অ্যাপ খোলা পর্যন্ত অ্যালার্ম বাজবে না';

  @override
  String get androidLimitReboot =>
      'ফোন রিস্টার্টের পর অ্যালার্ম নিজে থেকেই আবার সেট হয়';

  @override
  String get iosLimitSound =>
      'iPhone-এ অ্যালার্ম একটি নোটিফিকেশন; শব্দ একবার বাজে, সর্বোচ্চ ৩০ সেকেন্ড';

  @override
  String get iosLimitSilent =>
      'সাইলেন্ট সুইচ চালু থাকলে শব্দ হবে না, শুধু ব্যানার দেখাবে';

  @override
  String get iosLimitFocus =>
      'Focus/Do Not Disturb-এ \"Time Sensitive\" অনুমতি দিলে অ্যালার্ম তবুও দেখাবে';

  @override
  String get iosLimitPending =>
      'iOS একসাথে সীমিত সংখ্যক অ্যালার্ম রাখে, তাই অ্যাপ এক সপ্তাহ আগে পর্যন্ত সেট করে; সপ্তাহে অন্তত একবার অ্যাপ খুলুন';

  @override
  String get iosLimitBackup =>
      'ইন্টারনেট থাকলে সার্ভার থেকে পুশ নোটিফিকেশনও ব্যাকআপ হিসেবে আসে';

  @override
  String get textSize => 'লেখার আকার';

  @override
  String get textSizeSmall => 'ছোট';

  @override
  String get textSizeNormal => 'সাধারণ';

  @override
  String get textSizeLarge => 'বড়';

  @override
  String get textSizeXl => 'আরও বড়';

  @override
  String get textSizePreview => 'ধর্মক্ষেত্রে কুরুক্ষেত্রে সমবেতা যুযুৎসবঃ';

  @override
  String get notificationPrefs => 'নোটিফিকেশন পছন্দ';

  @override
  String get notificationPrefsSubtitle => 'বিষয়, নীরব সময় ও দৈনিক সীমা';

  @override
  String get privacy => 'গোপনীয়তা';

  @override
  String get analyticsConsent => 'অ্যাপ উন্নত করতে ব্যবহারের তথ্য পাঠান';

  @override
  String get analyticsConsentHelp =>
      'নাম বা সাধনার বিবরণ যায় না; যেকোনো সময় বন্ধ করা যায়';

  @override
  String get pushEnabled => 'পুশ নোটিফিকেশন';

  @override
  String get emailEnabled => 'ইমেইল';

  @override
  String get notifCategories => 'বিষয়';

  @override
  String get catUpasona => 'উপাসনার রিমাইন্ডার';

  @override
  String get catPreReminder => '১০ মিনিট আগের রিমাইন্ডার';

  @override
  String get catMissedNudge => 'মিস হলে মৃদু অনুস্মারক';

  @override
  String get catDailyMantra => 'দৈনিক মন্ত্র';

  @override
  String get catStudy => 'পাঠের রিমাইন্ডার';

  @override
  String get catSanskrit => 'সংস্কৃত';

  @override
  String get catQuiz => 'কুইজ';

  @override
  String get catFestival => 'উৎসব ও পঞ্জিকা';

  @override
  String get catCommunity => 'কমিউনিটি';

  @override
  String get catPandit => 'পণ্ডিত বুকিং';

  @override
  String get catDonation => 'দান';

  @override
  String get catCampaign => 'ঘোষণা';

  @override
  String get quietHours => 'নীরব সময়';

  @override
  String get quietHoursHelp =>
      'এই সময়ে পুশ আসবে না (উপাসনার অ্যালার্ম ফোনেই বাজবে)';

  @override
  String get quietStart => 'শুরু';

  @override
  String get quietEnd => 'শেষ';

  @override
  String get deliveryWindows => 'যে সময়ে নোটিফিকেশন চাই';

  @override
  String get deliveryWindowsHelp => 'ফাঁকা রাখলে যেকোনো সময়';

  @override
  String get addWindow => 'সময় যোগ করুন';

  @override
  String get scheduledPushes => 'নির্দিষ্ট সময়ের নোটিফিকেশন';

  @override
  String get dailyMantraTime => 'দৈনিক মন্ত্র পাঠানোর সময়';

  @override
  String get studyReminderTime => 'পাঠের রিমাইন্ডারের সময়';

  @override
  String maxPerDay(int n) {
    return 'দিনে সর্বোচ্চ $nটি';
  }

  @override
  String get notSet => 'নির্ধারিত নয়';

  @override
  String get clear => 'মুছুন';

  @override
  String get refresh => 'রিফ্রেশ';

  @override
  String get exportTitle => 'আমার সব তথ্য';

  @override
  String get exportHelp =>
      'আপনার সব ব্যক্তিগত তথ্যের একটি কপি তৈরি করা হবে; প্রস্তুত হলে এখান থেকে ডাউনলোড করুন';

  @override
  String get exportRequest => 'কপি চান';

  @override
  String get exportRequested =>
      'অনুরোধ নেওয়া হয়েছে; কিছুক্ষণ পর রিফ্রেশ করুন';

  @override
  String get exportPending => 'প্রস্তুত হচ্ছে';

  @override
  String get exportReady => 'প্রস্তুত';

  @override
  String get exportFailed => 'ব্যর্থ, আবার চেষ্টা করুন';

  @override
  String get exportDownload => 'ডাউনলোড';

  @override
  String get sleepTimer => 'স্লিপ টাইমার';

  @override
  String get sleepEndOfTrack => 'এই গান শেষে থামুন';

  @override
  String sleepUntil(String time) {
    return '$time-এ থামবে';
  }

  @override
  String get sleepOff => 'টাইমার বন্ধ';

  @override
  String get nightMode => 'রাতের মোড';

  @override
  String get zoomIn => 'বড় করুন';

  @override
  String get zoomOut => 'ছোট করুন';

  @override
  String get readAloud => 'জোরে পড়ে শোনান';

  @override
  String get stopReading => 'পড়া থামান';

  @override
  String get featMembership => 'সদস্যপদ';

  @override
  String get memberSubtitle => 'সংগঠনের সদস্য হোন ও মাসিক চাঁদা দিন';

  @override
  String get memberSignIn => 'সদস্যপদের আবেদন বা চাঁদা দিতে সাইন ইন করুন';

  @override
  String get memberApply => 'সদস্যপদের জন্য আবেদন';

  @override
  String get memberApplyIntro =>
      'সদস্যপদের ধরন বেছে নিন। কমিটি প্রতিটি আবেদন দেখে আপনাকে জানাবে।';

  @override
  String get memberClosed => 'এখন সদস্যপদের আবেদন বন্ধ আছে।';

  @override
  String get memberType => 'সদস্যপদের ধরন';

  @override
  String memberPerMonth(String amount) {
    return 'মাসে $amount';
  }

  @override
  String get memberNoDues => 'মাসিক চাঁদা নেই';

  @override
  String get memberFullName => 'পূর্ণ নাম';

  @override
  String get memberPhone => 'ফোন';

  @override
  String get memberAddress => 'ঠিকানা';

  @override
  String get memberNote => 'কমিটির জন্য বার্তা';

  @override
  String get memberSubmit => 'আবেদন পাঠান';

  @override
  String get memberApplied =>
      'আবেদন পাঠানো হয়েছে। পর্যালোচনার পর আপনাকে জানানো হবে।';

  @override
  String get memberPending => 'আপনার আবেদন পর্যালোচনা চলছে।';

  @override
  String get memberWithdraw => 'আবেদন প্রত্যাহার';

  @override
  String get memberRejected => 'আপনার আবেদন গৃহীত হয়নি।';

  @override
  String get memberApplyAgain => 'আবার আবেদন করুন';

  @override
  String get memberSuspended => 'আপনার সদস্যপদ স্থগিত আছে।';

  @override
  String get memberCancelled => 'আপনার সদস্যপদ শেষ হয়েছে।';

  @override
  String memberNo(String no) {
    return 'সদস্য নং $no';
  }

  @override
  String memberSince(String date) {
    return '$date থেকে সদস্য';
  }

  @override
  String get memberCard => 'সদস্য কার্ড';

  @override
  String get memberStatusPending => 'পর্যালোচনাধীন';

  @override
  String get memberStatusActive => 'সক্রিয়';

  @override
  String get memberStatusRejected => 'গৃহীত হয়নি';

  @override
  String get memberStatusSuspended => 'স্থগিত';

  @override
  String get memberStatusCancelled => 'শেষ';

  @override
  String get memberOwed => 'বকেয়া চাঁদা';

  @override
  String memberOwedMonths(int n) {
    return '$n মাস';
  }

  @override
  String get memberAllPaid => 'সব চাঁদা পরিশোধিত';

  @override
  String memberPaidThrough(String month) {
    return '$month পর্যন্ত পরিশোধিত';
  }

  @override
  String memberAwaiting(String amount) {
    return 'যাচাইয়ের অপেক্ষায়: $amount';
  }

  @override
  String get memberPay => 'চাঁদা দিন';

  @override
  String get memberDues => 'মাসিক চাঁদা';

  @override
  String get memberPayments => 'পেমেন্ট';

  @override
  String get memberReceipt => 'রসিদ';

  @override
  String memberMonthlyFee(String amount) {
    return 'মাসিক চাঁদা: $amount';
  }

  @override
  String memberDueBy(int day) {
    return 'প্রতি মাসের $day তারিখের মধ্যে';
  }

  @override
  String get dueDue => 'বাকি';

  @override
  String get duePaid => 'পরিশোধিত';

  @override
  String get dueWaived => 'মওকুফ';

  @override
  String get payStatusSubmitted => 'যাচাইয়ের অপেক্ষায়';

  @override
  String get payStatusVerified => 'যাচাইকৃত';

  @override
  String get payStatusRejected => 'মেলেনি';

  @override
  String get payTitle => 'চাঁদা দিন';

  @override
  String get paySteps =>
      'এই অ্যাকাউন্টগুলোর যেকোনো একটিতে টাকা পাঠান, তারপর নিচে ট্রানজেকশন আইডি দিন। কমিটি যাচাই করে রসিদ পাঠাবে।';

  @override
  String get payWhere => 'কোথায় পাঠাবেন';

  @override
  String get payWhereNone => 'চাঁদা কোথায় পাঠাবেন তা কমিটির কাছে জেনে নিন।';

  @override
  String get payCopy => 'নম্বর কপি করুন';

  @override
  String get payCopied => 'কপি হয়েছে';

  @override
  String get payMonths => 'যে মাসগুলোর চাঁদা দিচ্ছেন';

  @override
  String get payAhead => 'অগ্রিম';

  @override
  String get payNothing => 'এখন দেওয়ার মতো কিছু নেই।';

  @override
  String get payAmount => 'পাঠানো টাকা';

  @override
  String payExpected(String amount) {
    return 'বাছাই করা মাসগুলোর মোট $amount';
  }

  @override
  String get payMethod => 'যেভাবে পাঠিয়েছেন';

  @override
  String get payTrx => 'ট্রানজেকশন আইডি';

  @override
  String get payTrxHelp => 'নিশ্চিতকরণ এসএমএস বা অ্যাপ থেকে, যেমন 9AB3CD4EF5';

  @override
  String get payTrxInvalid =>
      'সঠিক ট্রানজেকশন আইডি দিন (৪টির বেশি অক্ষর/সংখ্যা)';

  @override
  String get payPayer => 'যে নম্বর/অ্যাকাউন্ট থেকে পাঠিয়েছেন';

  @override
  String get payPaidOn => 'পাঠানোর তারিখ';

  @override
  String get payNote => 'নোট (ঐচ্ছিক)';

  @override
  String get paySubmit => 'পেমেন্ট জমা দিন';

  @override
  String get paySent => 'ধন্যবাদ। কমিটি আপনার পেমেন্ট যাচাই করে রসিদ পাঠাবে।';

  @override
  String get payOnly => 'শুধু সদস্যরা চাঁদা দিতে পারেন।';

  @override
  String get appealRecent => 'দানের আবেদন';

  @override
  String get appealTitle => 'দানের আবেদন';

  @override
  String appealSuggested(String amount) {
    return 'প্রস্তাবিত: $amount';
  }

  @override
  String appealDeadline(String date) {
    return '$date-এর মধ্যে দান করুন';
  }

  @override
  String get appealGive => 'এখন দান করুন';

  @override
  String get appealNoCampaign => 'দান করতে কমিটির সাথে যোগাযোগ করুন।';

  @override
  String get catDonationAppeal => 'দানের আবেদন';

  @override
  String get catMembership => 'সদস্যপদ ও চাঁদা';

  @override
  String get sectionManage => 'পরিচালনা';

  @override
  String get messagePeople => 'সবাইকে বার্তা পাঠান';

  @override
  String get messageLog => 'বার্তার হিসাব';

  @override
  String get aboutOrganisation => 'আমাদের সম্পর্কে';

  @override
  String get noWhatsAppNumber => 'এই নম্বরে WhatsApp পাঠানো যাবে না';

  @override
  String get couldNotOpenSms => 'SMS অ্যাপ খোলা গেল না';

  @override
  String get couldNotOpenWhatsApp => 'WhatsApp খোলা গেল না';

  @override
  String get couldNotOpenLink => 'এটি খোলা গেল না';

  @override
  String get audienceMembers => 'সদস্য';

  @override
  String get audienceOwing => 'বকেয়া আছে';

  @override
  String get audiencePending => 'অনুমোদনের অপেক্ষায়';

  @override
  String get audienceStaff => 'কর্মী';

  @override
  String get audienceAll => 'সবাই';

  @override
  String get messagingHowItWorks =>
      'কারও নামে চাপ দিন: ফোনের SMS অ্যাপ বা WhatsApp তার নম্বর আর বার্তা লেখা অবস্থায় খুলবে। পাঠান চাপবেন আপনি।';

  @override
  String get messageTo => 'কাকে পাঠাবেন';

  @override
  String get searchPeople => 'নাম, ফোন বা সদস্য নম্বর';

  @override
  String get messagingOff => 'এই প্রতিষ্ঠানে বার্তা পাঠানো বন্ধ আছে।';

  @override
  String get channelSms => 'SMS';

  @override
  String get channelWhatsApp => 'WhatsApp';

  @override
  String get messageTemplate => 'টেমপ্লেট';

  @override
  String get messageText => 'বার্তা';

  @override
  String unknownPlaceholders(String list) {
    return 'পূরণ হবে না: $list';
  }

  @override
  String signatureAdded(String signature) {
    return 'শেষে যোগ হবে: $signature';
  }

  @override
  String groupSms(int count) {
    return 'সবাইকে একটি SMS ($count)';
  }

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count জন',
      zero: 'কেউ নেই',
    );
    return '$_temp0';
  }

  @override
  String openedCount(int count) {
    return '$count জনের জন্য খোলা হয়েছে';
  }

  @override
  String get noPeopleWithPhone => 'এখানে কারও ফোন নম্বর সংরক্ষিত নেই';

  @override
  String owes(String amount) {
    return 'বকেয়া $amount';
  }

  @override
  String get sendSms => 'SMS পাঠান';

  @override
  String get sendWhatsApp => 'WhatsApp-এ পাঠান';

  @override
  String get noMessagesYet => 'এখনও কোনো বার্তা নেই';

  @override
  String sentBy(String name) {
    return 'পাঠিয়েছেন $name';
  }

  @override
  String get switchOrganisation => 'প্রতিষ্ঠান বদলান';

  @override
  String get switchOrganisationText =>
      'আপনি সাইন আউট হবেন এবং এই ফোন থেকে এই প্রতিষ্ঠানের তথ্য মুছে যাবে।';

  @override
  String orgPausedTitle(String name) {
    return '$name সাময়িকভাবে বন্ধ';
  }

  @override
  String get orgPausedText =>
      'এই প্রতিষ্ঠানের অ্যাপ এখন চালু নেই। অনুগ্রহ করে তাদের সাথে যোগাযোগ করুন।';

  @override
  String get orgNotFoundTitle => 'প্রতিষ্ঠান পাওয়া যায়নি';

  @override
  String get orgNotFoundText => 'আপনার প্রতিষ্ঠানের কাছে কোডটি মিলিয়ে নিন।';

  @override
  String get openMap => 'ম্যাপ খুলুন';

  @override
  String get organisationCode => 'প্রতিষ্ঠানের কোড';

  @override
  String get contactUs => 'যোগাযোগ';

  @override
  String get orgCodeInvalid =>
      'কোডে ছোট হাতের অক্ষর, সংখ্যা আর ড্যাশ থাকে (কমপক্ষে ৩টি)';

  @override
  String get joinOrganisationTitle => 'আপনার প্রতিষ্ঠান';

  @override
  String get joinOrganisationText =>
      'আপনার মন্দির বা প্রতিষ্ঠান যে কোড দিয়েছে সেটি লিখুন।';

  @override
  String get findOrganisation => 'অথবা খুঁজে নিন';

  @override
  String get searchByName => 'নাম দিয়ে খুঁজুন';

  @override
  String get noOrganisationsFound => 'কোনো প্রতিষ্ঠান পাওয়া যায়নি';

  @override
  String get donateNoAccounts =>
      'এই প্রতিষ্ঠান এখনও দানের জন্য কোনো অ্যাকাউন্ট যোগ করেনি।';

  @override
  String get donateSteps =>
      'এর যেকোনো একটি অ্যাকাউন্টে টাকা পাঠিয়ে নিচে ট্রানজেকশন আইডি লিখুন। একজন মডারেটর যাচাই করে আপনাকে রসিদ পাঠাবেন।';

  @override
  String get donateSend => 'তথ্য পাঠান';

  @override
  String donateReason(String reason) {
    return 'কারণ: $reason';
  }

  @override
  String get donateAgain => 'আবার পাঠান';

  @override
  String get reviewPayments => 'যাচাইয়ের অপেক্ষায় পেমেন্ট';

  @override
  String get reviewDues => 'সদস্য চাঁদা';

  @override
  String get reviewNone => 'যাচাইয়ের অপেক্ষায় কিছু নেই।';

  @override
  String get reviewHint =>
      'প্রাপ্ত চিহ্নিত করার আগে বিকাশ, নগদ বা ব্যাংকের স্টেটমেন্টে ট্রানজেকশন আইডিটি খুঁজে নিন।';

  @override
  String get reviewVerify => 'প্রাপ্ত চিহ্নিত করুন';

  @override
  String get reviewReject => 'বাতিল করুন';

  @override
  String get reviewAmountReceived => 'প্রাপ্ত পরিমাণ';

  @override
  String get reviewReason => 'কারণ (তিনি দেখতে পাবেন)';

  @override
  String get reviewVerified => 'প্রাপ্ত চিহ্নিত হয়েছে; রসিদ পাঠানো হয়েছে';

  @override
  String get reviewRejected => 'বাতিল হয়েছে; কারণ জানানো হয়েছে';

  @override
  String get navChat => 'জিজ্ঞাসা';

  @override
  String get greetMorning => 'শুভ প্রভাত';

  @override
  String get greetDay => 'শুভ অপরাহ্ন';

  @override
  String get greetEvening => 'শুভ সন্ধ্যা';

  @override
  String get greetNight => 'শুভ রাত্রি';

  @override
  String get dailyBlessings =>
      'তমসো মা জ্যোতির্গময় — অন্ধকার থেকে আলোয় নিয়ে চলো|সর্বে ভবন্তু সুখিনঃ — সকলে সুখী হোক|যোগঃ কর্মসু কৌশলম্ — কর্মে নৈপুণ্যই যোগ|অসতো মা সদ্গময় — অসত্য থেকে সত্যে নিয়ে চলো|ঈশাবাস্যমিদং সর্বম্ — এই সবকিছুই ঈশ্বরে পরিব্যাপ্ত|সত্যমেব জয়তে — সত্যেরই জয় হয়|একং সদ্ বিপ্রা বহুধা বদন্তি — সত্য এক, জ্ঞানীরা তাকে নানা নামে ডাকেন|উত্তিষ্ঠত জাগ্রত — ওঠো, জাগো, লক্ষ্যে না পৌঁছানো পর্যন্ত থেমো না|মৃত্যোর্মা অমৃতং গময় — মৃত্যু থেকে অমৃতে নিয়ে চলো';

  @override
  String get openingBlessing => 'সর্বে ভবন্তু সুখিনঃ\nসকলে সুখী হোক';

  @override
  String get recordTitle => 'সাধনার খাতা';

  @override
  String get recordUpasona => 'উপাসনা, গত ২০ সপ্তাহ';

  @override
  String get recordAshtanga => 'অষ্টাঙ্গ যোগ, গত ২০ সপ্তাহ';

  @override
  String get recordSignIn => 'সাধনার খাতা রাখতে সাইন ইন করুন';

  @override
  String get recordBoth => 'দুবেলাই';

  @override
  String get recordOne => 'একবেলা';

  @override
  String get recordNone => 'হয়নি';

  @override
  String get recordToday => 'আজ এখনও বাকি';

  @override
  String recordSummary(int streak, int full) {
    return 'টানা $streak দিন · পূর্ণ $full দিন';
  }

  @override
  String recordLimbs(int n, int total) {
    return '$totalটির মধ্যে $nটি অঙ্গ';
  }

  @override
  String recordFullDay(int n) {
    return '$nটি অঙ্গ';
  }

  @override
  String get recordSomeLimbs => 'কিছু অঙ্গ';

  @override
  String get todaySessions => 'আজকের উপাসনা';

  @override
  String get chatSuggestions =>
      'ওঁ-এর অর্থ কী?|ভোরে ও সন্ধ্যায় সন্ধ্যা-উপাসনা কেন করি?|গীতায় কর্তব্য সম্পর্কে কী বলা আছে?|ধ্যান কীভাবে শুরু করব?';

  @override
  String get alarmWhen => 'কখন বাজবে';

  @override
  String get alarmAtTime => 'ঠিক সময়ে';

  @override
  String alarmBefore(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return '$nString মিনিট আগে';
  }

  @override
  String alarmAfter(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return '$nString মিনিট পরে';
  }

  @override
  String get preReminderLead => 'মনে করাবে';

  @override
  String get toneHelp => 'প্রতিষ্ঠানের দেওয়া সুর ফোনে নামিয়ে রাখা হয়';

  @override
  String get tonePreview => 'শুনুন';

  @override
  String get toneUnsupported =>
      'এই ফোনে এই সুর বাজানো যাবে না (Android 10 বা নতুন লাগে; iPhone-এ WAV লাগে)। অন্য সুর বেছে নিন।';

  @override
  String get toneDownloadFailed =>
      'সুরটি নামানো গেল না। সংযোগ দেখে আবার চেষ্টা করুন।';

  @override
  String get catNightMantra => 'শয়ন মন্ত্র (রাতে)';

  @override
  String get catSadhay => 'সাধ্যায়ের খবর';

  @override
  String get catOnusthan => 'অনুষ্ঠান ও আমন্ত্রণ';

  @override
  String get nightMantraTime => 'শয়ন মন্ত্রের সময়';

  @override
  String get nightMantra => 'শয়ন মন্ত্র';

  @override
  String get morningMantra => 'প্রভাতী মন্ত্র';

  @override
  String get mantraMeaning => 'অর্থ';

  @override
  String get trackerTitle => 'দৈনিক জীবনাচরণ';

  @override
  String get trackerSubtitle =>
      'প্রতিদিনের সাধনা টিক দিন, মাস শেষে নিজের অগ্রগতি দেখুন';

  @override
  String trackerTodayProgress(int done, int total) {
    return 'আজ $done/$total সম্পন্ন';
  }

  @override
  String trackerMonthPercent(int percent) {
    return 'এ মাসে $percent%';
  }

  @override
  String trackerStreak(int n) {
    return '$n দিনের ধারা';
  }

  @override
  String trackerFullDays(int n) {
    return '$n দিন পূর্ণ';
  }

  @override
  String trackerLongest(int n) {
    return 'সর্বোচ্চ ধারা $n দিন';
  }

  @override
  String get trackerFillToday => 'আজকের তালিকা পূরণ করুন';

  @override
  String get trackerSignIn => 'নিজের দৈনিক জীবনাচরণের হিসাব রাখতে সাইন ইন করুন';

  @override
  String get trackerMonth => 'মাসের হিসাব';

  @override
  String get trackerToday => 'আজকের তালিকা';

  @override
  String get trackerEmpty => 'এখনো কোনো বিষয় যোগ করা হয়নি';

  @override
  String get trackerAllDone => 'সাধু! আজকের সব সম্পন্ন';

  @override
  String get trackerLast7 => 'গত ৭ দিন';

  @override
  String get trackerByPractice => 'বিষয়ভিত্তিক';

  @override
  String trackerDaysOf(int n, int total) {
    return '$n/$total দিন';
  }

  @override
  String get trackerMorning => 'সকাল';

  @override
  String get trackerDay => 'দিন';

  @override
  String get trackerEvening => 'সন্ধ্যা ও রাত';

  @override
  String get trackerAnyTime => 'যেকোনো সময়';

  @override
  String get trackerPastOnly => 'শুধু আজ ও গত দুই মাস পূরণ করা যায়';

  @override
  String get premiumTitle => 'প্রিমিয়াম';

  @override
  String get premiumHeadline => 'সাধনার পূর্ণ সঙ্গী';

  @override
  String get premiumActive => 'আপনার প্রিমিয়াম চালু আছে';

  @override
  String premiumActiveUntil(String date) {
    return 'চাঁদা বাকি থাকলেও $date পর্যন্ত চালু থাকবে';
  }

  @override
  String get premiumOff => 'প্রিমিয়াম চালু নেই';

  @override
  String get premiumReasonOverdue =>
      'চাঁদা বাকি থাকায় প্রিমিয়াম বন্ধ হয়েছে। চাঁদা দিলেই আবার চালু হবে।';

  @override
  String get premiumReasonNotMember =>
      'সদস্য হয়ে মাসিক চাঁদা দিলে প্রিমিয়াম পাবেন।';

  @override
  String get premiumReasonInactive => 'আপনার সদস্যপদ এখন সক্রিয় নয়।';

  @override
  String get premiumFree => 'আপনার সদস্যপদে প্রিমিয়াম অন্তর্ভুক্ত';

  @override
  String get premiumStaff => 'কর্মী হিসেবে আপনার জন্য সব খোলা';

  @override
  String get premiumBenefits => 'প্রিমিয়ামে যা পাবেন';

  @override
  String get premiumPackages => 'প্যাকেজ বেছে নিন';

  @override
  String premiumMonths(int n) {
    return '$n মাস';
  }

  @override
  String get premiumHowTo =>
      'বিকাশ, নগদ, রকেট বা ব্যাংকে টাকা পাঠিয়ে ট্রানজেকশন আইডি দিন। অ্যাডমিন যাচাই করলেই প্রিমিয়াম চালু হবে।';

  @override
  String get premiumBecomeMember => 'সদস্য হোন';

  @override
  String get premiumPay => 'চাঁদা দিয়ে চালু করুন';

  @override
  String get premiumPayMore => 'অগ্রিম চাঁদা দিন';

  @override
  String get premiumLockedTitle => 'এটি প্রিমিয়াম বিষয়';

  @override
  String get premiumLockedBody =>
      'মাসিক চাঁদা পরিশোধিত সদস্যদের জন্য। চাঁদা দিয়ে সব প্রিমিয়াম বিষয় খুলুন।';

  @override
  String get premiumLockedSignIn => 'প্রিমিয়াম বিষয় দেখতে সাইন ইন করুন';

  @override
  String get premiumSee => 'প্রিমিয়াম দেখুন';

  @override
  String premiumGrace(int days) {
    return 'চাঁদার তারিখের পর $days দিন পর্যন্ত প্রিমিয়াম চালু থাকে।';
  }

  @override
  String premiumDaysLeft(int n) {
    return 'প্রিমিয়াম আর $n দিন — চাঁদা দিন';
  }

  @override
  String get premiumBadge => 'প্রিমিয়াম';

  @override
  String get eventsKindSadhay => 'সাধ্যায়';

  @override
  String get eventsKindOnusthan => 'অনুষ্ঠান';

  @override
  String get eventsWeekly => 'প্রতি সপ্তাহে';

  @override
  String get eventsMonthly => 'প্রতি মাসে';

  @override
  String get eventsTimeline => 'সময়সূচি';

  @override
  String get eventsUpdates => 'সর্বশেষ খবর';

  @override
  String get eventsInvited => 'আপনি আমন্ত্রিত';

  @override
  String get eventsAccept => 'যাব';

  @override
  String get eventsDecline => 'যেতে পারছি না';

  @override
  String get eventsDeclined => 'আপনি জানিয়েছেন যে যেতে পারছেন না';

  @override
  String get eventsAccepted => 'আপনি যাচ্ছেন';

  @override
  String get eventsContribution => 'অনুষ্ঠানের চাঁদা';

  @override
  String eventsContributionDue(String amount) {
    return 'আপনার চাঁদা $amount';
  }

  @override
  String get eventsContributionPay => 'চাঁদা দিন';

  @override
  String get eventsContributionSubmitted => 'আপনার পেমেন্ট যাচাই হচ্ছে';

  @override
  String get eventsContributionConfirmed => 'চাঁদা গৃহীত হয়েছে, ধন্যবাদ';

  @override
  String eventsContributionRejected(String reason) {
    return 'পেমেন্ট গ্রহণ হয়নি: $reason। আবার পাঠান।';
  }

  @override
  String get eventsContributionWaived => 'আপনার চাঁদা মওকুফ করা হয়েছে';

  @override
  String get eventsStartsIn => 'শুরু হতে বাকি';

  @override
  String get eventsNowOn => 'এখন চলছে';

  @override
  String get countdownDays => 'দিন';

  @override
  String get countdownHours => 'ঘণ্টা';

  @override
  String get countdownMinutes => 'মিনিট';

  @override
  String get homeInvites => 'আপনার আমন্ত্রণ';

  @override
  String get homeUpcoming => 'সামনের অনুষ্ঠান';

  @override
  String get homeQuickAccess => 'দ্রুত যান';

  @override
  String get homeSeeAll => 'সব দেখুন';

  @override
  String get featHindi => 'হিন্দি শিক্ষা';

  @override
  String get featSadhayClass => 'সাধ্যায় ক্লাস';

  @override
  String get sadhayClassSubtitle => 'সাপ্তাহিক সাধ্যায় ক্লাসের রেকর্ডিং';

  @override
  String get panditServiceArea => 'সেবা এলাকা';

  @override
  String get panditRequirements => 'যা প্রস্তুত রাখতে হবে';

  @override
  String get panditAwayDates => 'যেসব দিন পাওয়া যাবে না';

  @override
  String get panditAwayOnDate => 'পুরোহিত এই দিনে উপলব্ধ নন';

  @override
  String get divisionHelp => 'আপনার বিভাগের সাধ্যায়ের খবর পাবেন';

  @override
  String get navSangathan => 'সংগঠন';

  @override
  String get sangathanSubtitle => 'সদস্যপদ, চাঁদা, অনুষ্ঠান ও সেবা এক জায়গায়';

  @override
  String get sangathanManage => 'সংগঠন ব্যবস্থাপনা';

  @override
  String get sangathanMine => 'আমার সদস্যপদ';

  @override
  String get sangathanJoin => 'সদস্য হোন';

  @override
  String get sangathanJoinHint =>
      'সংগঠনের কাজে যুক্ত হতে সদস্যপদের আবেদন করুন।';

  @override
  String get sangathanOpenMembership => 'সদস্যপদ দেখুন';

  @override
  String get sangathanUpcoming => 'আসন্ন অনুষ্ঠান';

  @override
  String get sangathanCommittee => 'দায়িত্বপ্রাপ্ত সদস্য';

  @override
  String get sangathanReadFull => 'বিস্তারিত পড়ুন';

  @override
  String get sangathanWebsite => 'ওয়েবসাইট';

  @override
  String get homePrinciples => 'আমাদের মূলনীতি, লক্ষ্য ও উদ্দেশ্য';

  @override
  String get homePrinciplesHint => 'সম্পর্কে জানতে এখানে দেখুন';

  @override
  String get homeVedavani => 'দৈনিক বেদবাণী';

  @override
  String get homeReadScripture => 'শাস্ত্র পড়ুন';

  @override
  String get signInReturning =>
      'আগে থেকেই অ্যাকাউন্ট আছে? কোড দিয়েই সাইন ইন হবে।';

  @override
  String get signInNewUser =>
      'নতুন? একই কোডে আপনার বিনামূল্যের অ্যাকাউন্ট তৈরি হবে।';

  @override
  String get brandByOrg => 'Daily Vedic Life · নিবেদনে বাংলাদেশ অগ্নিবীর';

  @override
  String get orgName => 'বাংলাদেশ অগ্নিবীর';

  @override
  String get appLogoLabel => 'Daily Vedic Life লোগো';

  @override
  String get orgLogoLabel => 'বাংলাদেশ অগ্নিবীরের লোগো';
}
