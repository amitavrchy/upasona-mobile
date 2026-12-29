// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'Daily Vedic Life';

  @override
  String get navToday => 'आज';

  @override
  String get navPractice => 'साधना';

  @override
  String get navNityakarma => 'नित्यकर्म';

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
  String get offlineSaved =>
      'इंटरनेट नहीं है, पहले सहेजी गई जानकारी दिख रही है';

  @override
  String offlineLastOnline(String time) {
    return 'पिछली बार ऑनलाइन $time';
  }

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
  String get signInTitle => 'साइन इन या साइन अप';

  @override
  String get signInSubtitle => 'अपना ईमेल डालें, हम 6 अंकों का कोड भेजेंगे।';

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
  String get signOut => 'साइन आउट';

  @override
  String get welcomeTitle => 'Daily Vedic Life में स्वागत है';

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

  @override
  String get inbox => 'इनबॉक्स';

  @override
  String get inboxEmpty => 'अभी कोई संदेश नहीं';

  @override
  String get signInPrompt => 'इसे देखने के लिए साइन इन करें';

  @override
  String get profile => 'प्रोफ़ाइल';

  @override
  String get name => 'नाम';

  @override
  String get saved => 'सहेजा गया';

  @override
  String get deleteAccount => 'खाता हटाएँ';

  @override
  String get deleteAccountConfirm =>
      'आपका खाता और सारा डेटा स्थायी रूप से हट जाएगा। क्या आप निश्चित हैं?';

  @override
  String get delete => 'हटाएँ';

  @override
  String get syncNow => 'अभी सिंक करें';

  @override
  String lastSynced(String time) {
    return 'अंतिम सिंक: $time';
  }

  @override
  String get neverSynced => 'अभी सिंक नहीं हुआ';

  @override
  String get notifications => 'नोटिफ़िकेशन';

  @override
  String get openSettings => 'सेटिंग्स खोलें';

  @override
  String get comingSoon => 'जल्द आ रहा है';

  @override
  String get loadMore => 'और देखें';

  @override
  String get about => 'परिचय';

  @override
  String get sectionCommunity => 'समुदाय';

  @override
  String get sectionAccount => 'खाता';

  @override
  String get featUpasona => 'दैनिक उपासना';

  @override
  String get featPranayam => 'प्राणायाम';

  @override
  String get featAshtanga => 'अष्टांग योग';

  @override
  String get featMantra => 'आज का मंत्र';

  @override
  String get featSandhya => 'वैदिक सन्ध्या';

  @override
  String get featNityakarma => 'नित्यकर्म के मंत्र';

  @override
  String get nityakarmaSearch => 'बांग्ला या Banglish में खोजें';

  @override
  String sandhyaStep(String n, String total) {
    return 'चरण $n / $total';
  }

  @override
  String get textSource => 'स्रोत';

  @override
  String get featScripture => 'शास्त्र';

  @override
  String get featSanskrit => 'संस्कृत सीखें';

  @override
  String get featLibrary => 'पुस्तकालय';

  @override
  String get featQuiz => 'क्विज़';

  @override
  String get featNames => 'नाम चुनें';

  @override
  String get featKids => 'बच्चों के लिए';

  @override
  String get featChatbot => 'Daily Vedic Life से पूछें';

  @override
  String get featBhajan => 'भजन और कीर्तन';

  @override
  String get featVideos => 'वीडियो';

  @override
  String get featPanjika => 'पंचांग';

  @override
  String get featTemples => 'मंदिर';

  @override
  String get featPandits => 'पंडित';

  @override
  String get featEvents => 'कार्यक्रम';

  @override
  String get featDonations => 'दान';

  @override
  String get featForum => 'चर्चा';

  @override
  String get unread => 'अपठित';

  @override
  String get region => 'क्षेत्र';

  @override
  String get exactReminders => 'समय पर रिमाइंडर';

  @override
  String get exactRemindersOff =>
      'रिमाइंडर ठीक समय पर आएँ, इसके लिए अनुमति दें';

  @override
  String get exactRemindersOn => 'उपासना रिमाइंडर समय पर आएँगे';

  @override
  String get play => 'चलाएँ';

  @override
  String get pause => 'रोकें';

  @override
  String get previous => 'पिछला';

  @override
  String get nowPlaying => 'अभी चल रहा है';

  @override
  String get speed => 'गति';

  @override
  String get stop => 'बंद करें';

  @override
  String get trackNext => 'अगला';

  @override
  String get upasonaMorning => 'प्रातःकालीन उपासना';

  @override
  String get upasonaEvening => 'सायंकालीन उपासना';

  @override
  String get stateCompleted => 'पूर्ण';

  @override
  String get stateSkipped => 'छोड़ा';

  @override
  String get stateUpcoming => 'आगामी';

  @override
  String get stateOpen => 'अभी';

  @override
  String get stateMissed => 'छूट गया';

  @override
  String get stateNone => 'निर्धारित नहीं';

  @override
  String get stateDisabled => 'बंद';

  @override
  String get begin => 'शुरू करें';

  @override
  String get complete => 'पूर्ण करें';

  @override
  String get skipToday => 'आज छोड़ें';

  @override
  String get skipConfirm => 'आज यह उपासना छोड़ें?';

  @override
  String get undo => 'वापस लें';

  @override
  String get signInToLog => 'लॉग रखने के लिए साइन इन करें';

  @override
  String windowAt(int n, String time) {
    return '$time से $n मिनट';
  }

  @override
  String minutesCount(int n) {
    return '$n मिनट';
  }

  @override
  String get history => 'इतिहास';

  @override
  String get currentStreak => 'वर्तमान क्रम';

  @override
  String get longestStreak => 'सबसे लंबा क्रम';

  @override
  String get totalSessions => 'कुल उपासना';

  @override
  String get totalMinutes => 'कुल मिनट';

  @override
  String get daysPracticed => 'अभ्यास के दिन';

  @override
  String thisMonthRate(int rate) {
    return 'इस महीने $rate%';
  }

  @override
  String get lyrics => 'स्तोत्र';

  @override
  String get transliteration => 'लिप्यंतरण';

  @override
  String get meaning => 'अर्थ';

  @override
  String get upasonaSettings => 'उपासना सेटिंग्स';

  @override
  String get slotEnabled => 'चालू';

  @override
  String offsetMinutes(int n) {
    return 'समय बदलें: $n मिनट';
  }

  @override
  String get preReminder => 'पूर्व-स्मरण';

  @override
  String get preReminderHelp => 'अलार्म से पहले एक हल्की याद';

  @override
  String get reminderDays => 'दिन';

  @override
  String get snoozeMinutes => 'स्नूज़ (मिनट)';

  @override
  String get missedNudge => 'छूटने पर याद दिलाएँ';

  @override
  String alarmsScheduled(int n) {
    return '$n रिमाइंडर तय';
  }

  @override
  String get benefitOfDay => 'आज का लाभ';

  @override
  String get alarmBody => 'उपासना का समय हो गया';

  @override
  String get preAlarmTitle => '10 मिनट में उपासना';

  @override
  String get elapsed => 'समय';

  @override
  String get legendGreen => 'सब पूर्ण';

  @override
  String get legendYellow => 'आंशिक';

  @override
  String get legendRed => 'छूटा';

  @override
  String get legendSkipped => 'छोड़ा';

  @override
  String get safetyFirst => 'सुरक्षा पहले';

  @override
  String get acceptSafety =>
      'मैंने पढ़ लिया है और अपनी क्षमता में अभ्यास करूँगा';

  @override
  String get strongWarning =>
      'यह तीव्र अभ्यास है। गर्भावस्था, उच्च रक्तचाप, हृदय रोग या हाल की सर्जरी में न करें।';

  @override
  String get levelBeginner => 'आरंभिक';

  @override
  String get levelIntermediate => 'मध्यम';

  @override
  String get levelAdvanced => 'उन्नत';

  @override
  String roundsCount(int n) {
    return '$n चक्र';
  }

  @override
  String get phaseInhale => 'साँस लें';

  @override
  String get phaseHoldIn => 'रोकें';

  @override
  String get phaseExhale => 'साँस छोड़ें';

  @override
  String get phaseHoldOut => 'बाहर रोकें';

  @override
  String get phaseStroke => 'ज़ोर से छोड़ें';

  @override
  String get phaseRest => 'विश्राम';

  @override
  String roundOf(int r, int total) {
    return 'चक्र $r/$total';
  }

  @override
  String get startSession => 'शुरू करें';

  @override
  String get resume => 'फिर शुरू करें';

  @override
  String get finish => 'समाप्त करें';

  @override
  String get sessionDone => 'अभ्यास पूर्ण';

  @override
  String get sessionSaved => 'सहेजा गया — सिंक होगा';

  @override
  String get instructions => 'निर्देश';

  @override
  String get benefits => 'लाभ';

  @override
  String get safetyNotes => 'सावधानियाँ';

  @override
  String get contraindications => 'किन्हें नहीं करना चाहिए';

  @override
  String sessionsCount(int n) {
    return '$n अभ्यास';
  }

  @override
  String get signInToSave => 'सहेजने के लिए साइन इन करें';

  @override
  String get stopIfDiscomfort =>
      'असुविधा हो तो तुरंत रुकें और सामान्य साँस लें।';

  @override
  String get overallStreak => 'कुल क्रम';

  @override
  String get week => 'सप्ताह';

  @override
  String get month => 'महीना';

  @override
  String get balance => 'संतुलन';

  @override
  String get journal => 'दैनंदिनी';

  @override
  String get journalPrivate =>
      'केवल आप पढ़ सकते हैं; एन्क्रिप्ट करके रखी जाती है';

  @override
  String get newEntry => 'नई प्रविष्टि';

  @override
  String get entryTitle => 'शीर्षक (वैकल्पिक)';

  @override
  String get entryBody => 'आज आपने क्या अनुभव किया?';

  @override
  String get todayPrompt => 'आज का प्रश्न';

  @override
  String get writeAboutIt => 'इस पर लिखें';

  @override
  String get startTimer => 'टाइमर शुरू करें';

  @override
  String timerMinutes(int n) {
    return '$n मिनट';
  }

  @override
  String get timerSaved => 'अभ्यास जोड़ा गया';

  @override
  String get autoFromPranayam => 'आपके प्राणायाम सत्रों से गिना गया';

  @override
  String get reflectedToday => 'आज मनन किया';

  @override
  String get allLimbs => 'सभी अंग';

  @override
  String streakDays(int n) {
    return '$n दिन का क्रम';
  }

  @override
  String get stopTimer => 'रोकें और सहेजें';

  @override
  String get previousPeriod => 'पिछली अवधि';

  @override
  String get minutesShort => 'मि';

  @override
  String get chapters => 'अध्याय';

  @override
  String chapterN(int n) {
    return 'अध्याय $n';
  }

  @override
  String versesCount(int n) {
    return '$n श्लोक';
  }

  @override
  String get plans => 'पाठ योजनाएँ';

  @override
  String get startPlan => 'योजना शुरू करें';

  @override
  String dayN(int n) {
    return 'दिन $n';
  }

  @override
  String get markDayDone => 'आज का पाठ पूर्ण';

  @override
  String get leavePlan => 'योजना छोड़ें';

  @override
  String get continueReading => 'पढ़ना जारी रखें';

  @override
  String get bookmarks => 'बुकमार्क';

  @override
  String get bookmark => 'बुकमार्क करें';

  @override
  String get removeBookmark => 'बुकमार्क हटाएँ';

  @override
  String get note => 'टिप्पणी';

  @override
  String get addNote => 'टिप्पणी लिखें';

  @override
  String get wordMeanings => 'शब्दार्थ';

  @override
  String get commentary => 'भाष्य';

  @override
  String get search => 'खोजें';

  @override
  String get searchHint => 'श्लोक या शब्द खोजें';

  @override
  String get noResults => 'कुछ नहीं मिला';

  @override
  String planProgress(int p) {
    return '$p% पूर्ण';
  }

  @override
  String get dayDone => 'दिन पूर्ण';

  @override
  String get myPlans => 'मेरी योजनाएँ';

  @override
  String get playChapter => 'अध्याय सुनें';

  @override
  String readCount(int read, int total) {
    return '$read/$total पढ़े';
  }

  @override
  String get wordOfDay => 'आज का शब्द';

  @override
  String get courses => 'पाठ्यक्रम';

  @override
  String lessonsCount(int n) {
    return '$n पाठ';
  }

  @override
  String get tests => 'परीक्षाएँ';

  @override
  String get takeTest => 'परीक्षा दें';

  @override
  String passingScore(int n) {
    return 'उत्तीर्ण अंक $n%';
  }

  @override
  String get check => 'जाँचें';

  @override
  String get correctAnswer => 'सही!';

  @override
  String get wrongAnswer => 'सही नहीं';

  @override
  String get continueLabel => 'आगे बढ़ें';

  @override
  String get lessonComplete => 'पाठ पूर्ण';

  @override
  String xpEarned(int n) {
    return '+$n XP';
  }

  @override
  String get reviewCards => 'कार्ड दोहराएँ';

  @override
  String dueCount(int n) {
    return '$n बाकी';
  }

  @override
  String get noDue => 'अभी दोहराने को कुछ नहीं';

  @override
  String get showAnswer => 'उत्तर देखें';

  @override
  String get grade0 => 'भूल गया';

  @override
  String get grade3 => 'कठिन';

  @override
  String get grade4 => 'अच्छा';

  @override
  String get grade5 => 'आसान';

  @override
  String get certificates => 'प्रमाणपत्र';

  @override
  String get share => 'साझा करें';

  @override
  String get download => 'डाउनलोड';

  @override
  String verifyAt(String url) {
    return 'सत्यापित करें: $url';
  }

  @override
  String get testPassed => 'उत्तीर्ण';

  @override
  String get testFailed => 'अभी उत्तीर्ण नहीं';

  @override
  String scorePercent(int n) {
    return '$n%';
  }

  @override
  String get record => 'रिकॉर्ड';

  @override
  String get stopRecording => 'रोकें';

  @override
  String get listenTarget => 'सुनें';

  @override
  String get selfGood => 'सही लगा';

  @override
  String get selfClose => 'करीब';

  @override
  String get selfPractice => 'और अभ्यास चाहिए';

  @override
  String get micDenied => 'रिकॉर्ड करने के लिए माइक्रोफ़ोन अनुमति चाहिए';

  @override
  String get matchHint => 'बाईं ओर किसी पर टैप करें, फिर उसकी जोड़ी';

  @override
  String get startLesson => 'पाठ शुरू करें';

  @override
  String get howDidItSound => 'कैसा लगा?';

  @override
  String get previousDay => 'पिछला दिन';

  @override
  String get nextDay => 'अगला दिन';

  @override
  String get allCategories => 'सभी';

  @override
  String get downloaded => 'डाउनलोड किए गए';

  @override
  String get downloadOffline => 'ऑफ़लाइन के लिए डाउनलोड';

  @override
  String get removeDownload => 'डाउनलोड हटाएँ';

  @override
  String get savedOffline => 'ऑफ़लाइन सहेजा गया';

  @override
  String get readNow => 'पढ़ें';

  @override
  String pagesCount(int n) {
    return '$n पृष्ठ';
  }

  @override
  String pageOf(int page, int total) {
    return 'पृष्ठ $page / $total';
  }

  @override
  String get goToPage => 'पृष्ठ पर जाएँ';

  @override
  String get addBookmark => 'बुकमार्क जोड़ें';

  @override
  String get bookmarkLabel => 'लेबल (वैकल्पिक)';

  @override
  String get noBookmarks => 'अभी कोई बुकमार्क नहीं';

  @override
  String get searchInBook => 'पुस्तक में खोजें';

  @override
  String get recentlyRead => 'हाल में पढ़ी गई';

  @override
  String get previousPage => 'पिछला पृष्ठ';

  @override
  String get nextPage => 'अगला पृष्ठ';

  @override
  String pageN(int n) {
    return 'पृष्ठ $n';
  }

  @override
  String get tithi => 'तिथि';

  @override
  String get nakshatra => 'नक्षत्र';

  @override
  String get sunrise => 'सूर्योदय';

  @override
  String get sunset => 'सूर्यास्त';

  @override
  String get moonrise => 'चंद्रोदय';

  @override
  String get moonset => 'चंद्रास्त';

  @override
  String get rahuKaal => 'राहुकाल';

  @override
  String untilTime(String time) {
    return '$time तक';
  }

  @override
  String get festivalsTitle => 'त्योहार';

  @override
  String get upcomingTitle => 'आगामी';

  @override
  String get follow => 'फ़ॉलो करें';

  @override
  String get following => 'फ़ॉलो कर रहे हैं';

  @override
  String get festivalReminders => 'त्योहार रिमाइंडर';

  @override
  String get remindFestivals => 'किन त्योहारों का रिमाइंडर';

  @override
  String get festivalsAll => 'सभी';

  @override
  String get festivalsFollowed => 'फ़ॉलो किए';

  @override
  String get festivalsNone => 'कोई नहीं';

  @override
  String get ekadashi => 'एकादशी';

  @override
  String get purnima => 'पूर्णिमा';

  @override
  String get amavasya => 'अमावस्या';

  @override
  String daysBeforeN(int n) {
    return '$n दिन पहले';
  }

  @override
  String get onTheDay => 'उसी दिन';

  @override
  String get reminderTime => 'रिमाइंडर का समय';

  @override
  String get reminderToday => 'आज';

  @override
  String reminderInDays(int n) {
    return '$n दिन बाद';
  }

  @override
  String get previousMonth => 'पिछला महीना';

  @override
  String get nextMonth => 'अगला महीना';

  @override
  String nextOn(String date) {
    return 'अगली: $date';
  }

  @override
  String get dateNotAnnounced => 'तिथि घोषित नहीं';

  @override
  String get noPanjikaDay => 'इस दिन का पंचांग नहीं है';

  @override
  String get localRemindersNote => 'रिमाइंडर इस डिवाइस पर निर्धारित होते हैं';

  @override
  String get signInToFollow => 'त्योहार फ़ॉलो करने के लिए साइन इन करें';

  @override
  String get goToToday => 'आज पर जाएँ';

  @override
  String get discover => 'खोजें';

  @override
  String get favorites => 'पसंदीदा';

  @override
  String get playlists => 'प्लेलिस्ट';

  @override
  String get downloads => 'डाउनलोड';

  @override
  String get popular => 'लोकप्रिय';

  @override
  String get albums => 'एल्बम';

  @override
  String get recentlyPlayed => 'हाल में सुने';

  @override
  String get playAll => 'सभी चलाएँ';

  @override
  String get addToFavorites => 'पसंदीदा में जोड़ें';

  @override
  String get removeFromFavorites => 'पसंदीदा से हटाएँ';

  @override
  String get addToPlaylist => 'प्लेलिस्ट में जोड़ें';

  @override
  String get newPlaylist => 'नई प्लेलिस्ट';

  @override
  String get renamePlaylist => 'नाम बदलें';

  @override
  String get removeFromPlaylist => 'प्लेलिस्ट से हटाएँ';

  @override
  String addedToPlaylist(String name) {
    return '$name में जोड़ा गया';
  }

  @override
  String get trackDetails => 'विवरण';

  @override
  String get searchBhajans => 'भजन खोजें';

  @override
  String tracksN(int n) {
    return '$n ट्रैक';
  }

  @override
  String get signInForPlaylists => 'पसंदीदा और प्लेलिस्ट के लिए साइन इन करें';

  @override
  String get downloadsUnsupported => 'यहाँ ऑफ़लाइन डाउनलोड उपलब्ध नहीं';

  @override
  String get moreActions => 'और';

  @override
  String get chatTitle => 'शास्त्रों के बारे में पूछें';

  @override
  String get chatIntro =>
      'उत्तर केवल स्वीकृत स्रोतों से, संदर्भ सहित आते हैं। अगर स्रोतों में प्रश्न का उत्तर नहीं है, तो उत्तर यही बताता है।';

  @override
  String get chatPlaceholder => 'प्रश्न पूछें';

  @override
  String get chatSend => 'पूछें';

  @override
  String get chatTraditions => 'परंपराएँ';

  @override
  String get chatSources => 'स्रोत';

  @override
  String get chatHelpful => 'उपयोगी';

  @override
  String get chatNotHelpful => 'उपयोगी नहीं';

  @override
  String get chatFlag => 'उत्तर की शिकायत करें';

  @override
  String get chatFlagReason => 'इस उत्तर में क्या ग़लत है?';

  @override
  String get chatFlagged => 'शिकायत दर्ज हुई। एक समीक्षक इसे देखेंगे।';

  @override
  String get chatConversations => 'पिछली बातचीत';

  @override
  String get chatNew => 'नई बातचीत';

  @override
  String get chatThinking => 'स्रोतों में खोज रहे हैं…';

  @override
  String get chatRateLimited =>
      'आपने कम समय में बहुत से प्रश्न पूछे हैं। थोड़ी देर बाद फिर कोशिश करें।';

  @override
  String get chatStop => 'रोकें';

  @override
  String get chatStopped => 'रोका गया।';

  @override
  String get chatScope =>
      'गीता, उपनिषद और लाइब्रेरी के अन्य ग्रंथों के बारे में पूछें। ज्योतिष, पूजा विधि या व्रत कथा जैसे विषय इस सहायक के दायरे से बाहर हैं।';

  @override
  String chatCitation(int n) {
    return 'स्रोत $n';
  }

  @override
  String get chatNotFoundHelp =>
      'दूसरे शब्दों में पूछें, या किसी विशेष ग्रंथ या श्लोक के बारे में पूछें।';

  @override
  String get chatPage => 'पृ.';

  @override
  String get chatNoConversations => 'अभी कोई बातचीत नहीं।';

  @override
  String get chatUntitled => 'बिना शीर्षक';

  @override
  String get tradGeneral => 'सामान्य';

  @override
  String get tradVaishnava => 'वैष्णव';

  @override
  String get tradShaiva => 'शैव';

  @override
  String get tradShakta => 'शाक्त';

  @override
  String get tradSmarta => 'स्मार्त';

  @override
  String get tradAdvaita => 'अद्वैत';

  @override
  String get tradDvaita => 'द्वैत';

  @override
  String get tradVishishtadvaita => 'विशिष्टाद्वैत';

  @override
  String get namesTitle => 'बच्चों के नाम';

  @override
  String get namesLetter => 'पहला अक्षर';

  @override
  String get namesGender => 'लिंग';

  @override
  String get namesGenderBoy => 'लड़का';

  @override
  String get namesGenderGirl => 'लड़की';

  @override
  String get namesGenderUnisex => 'दोनों के लिए';

  @override
  String get namesNakshatra => 'नक्षत्र';

  @override
  String get namesRashi => 'राशि';

  @override
  String get namesOrigin => 'मूल';

  @override
  String get namesMeaning => 'अर्थ';

  @override
  String get namesShareList => 'मेरे पसंदीदा साझा करें';

  @override
  String get namesShared => 'साझा सूची';

  @override
  String get namesSubtitle => 'अक्षर, नक्षत्र और मूल के अनुसार सार्थक नाम';

  @override
  String get namesSearch => 'नाम या अर्थ खोजें';

  @override
  String get namesScript => 'लिपि';

  @override
  String namesClear(int n) {
    return 'फ़िल्टर हटाएँ ($n)';
  }

  @override
  String get namesEmpty => 'इन फ़िल्टर से कोई नाम नहीं मिला।';

  @override
  String namesSyllables(String list) {
    return 'पारंपरिक आरंभिक ध्वनियाँ: $list';
  }

  @override
  String get namesNoFavorites => 'अभी कोई पसंदीदा नाम नहीं। नाम पर दिल दबाएँ।';

  @override
  String get namesListTitle => 'सूची का शीर्षक';

  @override
  String namesSharedCount(int n, String date) {
    return '$n नाम · साझा $date';
  }

  @override
  String get namesSignInToSave => 'पसंद के नाम सहेजने के लिए साइन इन करें।';

  @override
  String get namesOriginSanskrit => 'संस्कृत';

  @override
  String get namesOriginBengali => 'बांग्ला';

  @override
  String get namesOriginHindi => 'हिन्दी';

  @override
  String get namesOriginTamil => 'तमिल';

  @override
  String get namesOriginTelugu => 'तेलुगु';

  @override
  String get namesOriginMarathi => 'मराठी';

  @override
  String get namesOriginGujarati => 'गुजराती';

  @override
  String get namesOriginOther => 'अन्य';

  @override
  String get linkCopied => 'लिंक कॉपी हो गया';

  @override
  String get quizTitle => 'क्विज़';

  @override
  String get quizDaily => 'आज की क्विज़';

  @override
  String get quizTopics => 'विषय';

  @override
  String quizQuestions(int n) {
    return '$n प्रश्न';
  }

  @override
  String get quizStart => 'क्विज़ शुरू करें';

  @override
  String quizQuestion(int n, int total) {
    return '$total में से प्रश्न $n';
  }

  @override
  String get quizFinish => 'परिणाम देखें';

  @override
  String quizResult(int correct, int total) {
    return '$total में से $correct सही';
  }

  @override
  String quizXpEarned(int n) {
    return '+$n XP';
  }

  @override
  String get quizHistory => 'इतिहास';

  @override
  String get quizLeaderboards => 'लीडरबोर्ड';

  @override
  String get quizBadges => 'बैज';

  @override
  String quizTimeLeft(int n) {
    return '$n सेकंड बाकी';
  }

  @override
  String get quizSubtitle => 'जो सीखा है उसे परखें और XP कमाएँ';

  @override
  String get quizSignIn => 'क्विज़ देने, XP और बैज पाने के लिए साइन इन करें।';

  @override
  String get quizNoDaily => 'आज कोई दैनिक क्विज़ नहीं।';

  @override
  String get quizDoneToday => 'आज पूरी हुई';

  @override
  String get quizCategories => 'श्रेणियाँ';

  @override
  String get quizNoTopics => 'इस श्रेणी में अभी कोई क्विज़ नहीं।';

  @override
  String quizBest(int n) {
    return 'सर्वश्रेष्ठ $n%';
  }

  @override
  String get quizDifficultyEasy => 'आसान';

  @override
  String get quizDifficultyMedium => 'मध्यम';

  @override
  String get quizDifficultyHard => 'कठिन';

  @override
  String quizLevel(int n) {
    return 'स्तर $n';
  }

  @override
  String quizXpTotal(int n) {
    return '$n XP';
  }

  @override
  String quizToNext(int n) {
    return 'अगले स्तर के लिए $n XP';
  }

  @override
  String quizStreak(int n) {
    return '$n दिन की लय';
  }

  @override
  String quizLongest(int n) {
    return 'सर्वश्रेष्ठ: $n दिन';
  }

  @override
  String quizBadgeCount(int n, int total) {
    return '$n/$total बैज';
  }

  @override
  String quizTimed(int n) {
    return '$n मिनट की सीमा';
  }

  @override
  String get quizRules =>
      'हर प्रश्न का एक उत्तर चुनें। पूरा करने से पहले पीछे जा सकते हैं। हर क्विज़ के पहले प्रयास पर XP मिलता है।';

  @override
  String quizAnswered(int n, int total) {
    return '$n/$total उत्तर दिए';
  }

  @override
  String get quizLate => 'समय समाप्त: XP नहीं';

  @override
  String get quizNoXp => 'इस बार XP नहीं';

  @override
  String get quizNewBadges => 'नए बैज!';

  @override
  String get quizRetry => 'फिर कोशिश करें';

  @override
  String get quizMore => 'और क्विज़';

  @override
  String get quizReview => 'उत्तर देखें';

  @override
  String quizYourAnswer(String a) {
    return 'आपका उत्तर: $a';
  }

  @override
  String quizCorrectAnswer(String a) {
    return 'सही उत्तर: $a';
  }

  @override
  String get quizSkipped => 'उत्तर नहीं दिया';

  @override
  String get quizNoHistory => 'अभी कोई क्विज़ नहीं दी।';

  @override
  String get quizNoBadges => 'अभी कोई बैज नहीं।';

  @override
  String quizEarnedOn(String date) {
    return '$date को मिला';
  }

  @override
  String get quizLocked => 'अभी नहीं मिला';

  @override
  String get quizBoardNote =>
      'लीडरबोर्ड केवल क्विज़ और संस्कृत सीखने के लिए हैं, दैनिक साधना के लिए नहीं।';

  @override
  String get quizBoardSource => 'बोर्ड';

  @override
  String get quizBoardPeriod => 'अवधि';

  @override
  String quizYourRank(int rank, int xp) {
    return 'आपका स्थान: #$rank · $xp XP';
  }

  @override
  String get quizNotRanked => 'इस बोर्ड पर आने के लिए XP कमाएँ।';

  @override
  String get quizEmptyBoard => 'इस बोर्ड पर अभी कोई नहीं।';

  @override
  String get quizPlayer => 'नाम';

  @override
  String get leaderboardQuiz => 'क्विज़';

  @override
  String get leaderboardSanskrit => 'संस्कृत';

  @override
  String get leaderboardWeek => 'इस सप्ताह';

  @override
  String get leaderboardAll => 'अब तक';

  @override
  String get leaderboardYou => 'आप';

  @override
  String get kidsTitle => 'बच्चों का कोना';

  @override
  String get kidsGate => 'किसी बड़े से पूछें';

  @override
  String get kidsGateHelp => 'आगे बढ़ने के लिए इसका उत्तर दें।';

  @override
  String get kidsPin => 'अभिभावक पिन';

  @override
  String get kidsSetPin => 'अभिभावक पिन सेट करें';

  @override
  String get kidsMoral => 'सीख';

  @override
  String get kidsQuiz => 'छोटी-सी क्विज़';

  @override
  String kidsReadMinutes(int n) {
    return '$n मिनट में पढ़ें';
  }

  @override
  String kidsAge(int min, int max) {
    return 'उम्र $min–$max';
  }

  @override
  String get kidsSettings => 'अभिभावक सेटिंग';

  @override
  String get kidsChildAge => 'बच्चे की उम्र';

  @override
  String get kidsDailyLimit => 'रोज़ की सीमा (मिनट)';

  @override
  String get kidsSubtitle => 'बच्चों के लिए ज्ञान और साहस की कहानियाँ';

  @override
  String get kidsParents => 'अभिभावकों के लिए';

  @override
  String get kidsAgeFilter => 'आयु';

  @override
  String kidsAgeN(int n) {
    return '$n वर्ष';
  }

  @override
  String get kidsEmpty => 'इस आयु के लिए अभी कोई कहानी नहीं।';

  @override
  String get kidsDone => 'पूरी';

  @override
  String get kidsContinue => 'जारी रखें';

  @override
  String get kidsListen => 'कहानी सुनो';

  @override
  String kidsPageOf(int n, int total) {
    return 'पृष्ठ $n / $total';
  }

  @override
  String kidsScore(int n, int total) {
    return '$total में से $n सही!';
  }

  @override
  String get kidsMoreStories => 'और कहानियाँ';

  @override
  String get kidsBackToStory => 'कहानी पर लौटो';

  @override
  String get kidsCheck => 'उत्तर जाँचो';

  @override
  String get kidsAnswer => 'उत्तर';

  @override
  String get kidsWrongAnswer => 'सही नहीं है। यह नया प्रश्न देखें।';

  @override
  String kidsWrongPin(int n) {
    return 'गलत पिन। $n प्रयास बचे हैं।';
  }

  @override
  String get kidsPinLocked => 'बहुत बार गलत पिन। कुछ मिनट बाद कोशिश करें।';

  @override
  String get kidsKidMode => 'बाल मोड';

  @override
  String get kidsKidModeHelp =>
      'बाल मोड में यह डिवाइस केवल बच्चों का कोना दिखाता है। बाहर निकलने के लिए अभिभावक की अनुमति चाहिए।';

  @override
  String get kidsStartKidMode => 'बाल मोड शुरू करें';

  @override
  String get kidsExitKidMode => 'बाल मोड बंद करें';

  @override
  String get kidsSignInForSettings =>
      'पिन, बच्चे की आयु और दैनिक सीमा तय करने के लिए साइन इन करें।';

  @override
  String get kidsNoLimit => 'कोई सीमा नहीं';

  @override
  String get kidsPinSet => 'पिन सेट है। केवल पिन से अभिभावक क्षेत्र खुलता है।';

  @override
  String get kidsPinHelp =>
      'पिन न हो तो एक बड़ों वाला सवाल अभिभावक क्षेत्र खोलता है।';

  @override
  String get kidsChangePin => 'नया पिन';

  @override
  String get kidsPinRule => '4–6 अंक';

  @override
  String get kidsRemovePin => 'पिन हटाएँ';

  @override
  String get kidsPinWillClear => 'सहेजने पर पिन हट जाएगा';

  @override
  String get kidsRemovePinConfirm =>
      'अभिभावक पिन हटाएँ? इसके बदले गणित का प्रश्न इस्तेमाल होगा।';

  @override
  String kidsTimeLeft(int n) {
    return 'आज $n मिनट बाकी';
  }

  @override
  String get kidsTimeUp => 'आज कहानी का समय पूरा हुआ';

  @override
  String get kidsTimeUpHelp => 'कल फिर आना! बड़े सीमा बदल सकते हैं।';

  @override
  String get submit => 'भेजें';

  @override
  String get templesTitle => 'मंदिर';

  @override
  String get templesNearMe => 'मेरे पास';

  @override
  String get templesMap => 'नक्शा';

  @override
  String get templesList => 'सूची';

  @override
  String get templesArati => 'आरती का समय';

  @override
  String get templesContact => 'संपर्क';

  @override
  String get templesDirections => 'रास्ता';

  @override
  String get templesVerified => 'सत्यापित';

  @override
  String get templesSubmit => 'मंदिर जोड़ें';

  @override
  String get templesSubmitHelp =>
      'हर प्रविष्टि दिखने से पहले एक मॉडरेटर उसे जाँचता है।';

  @override
  String get templesSubmitted =>
      'धन्यवाद। आपकी प्रविष्टि समीक्षा की प्रतीक्षा में है।';

  @override
  String get templesAddress => 'पता';

  @override
  String get templesCity => 'शहर';

  @override
  String get templesCountry => 'देश (2 अक्षरों का कोड)';

  @override
  String get templesPickOnMap => 'जगह तय करने के लिए नक्शे पर टैप करें।';

  @override
  String get templesLocationDenied =>
      'लोकेशन बंद है। इसलिए सभी मंदिर दिखाए जा रहे हैं।';

  @override
  String get templesSubtitle => 'पास के या कहीं के भी मंदिर खोजें';

  @override
  String get templesView => 'दृश्य';

  @override
  String get templesSearch => 'नाम या शहर से खोजें';

  @override
  String get templesEmpty => 'कोई मंदिर नहीं मिला।';

  @override
  String get templesCenterOnMe => 'मेरे स्थान पर ले जाएँ';

  @override
  String templesInView(int n) {
    return 'दृश्य में $n मंदिर';
  }

  @override
  String get templesListInView => 'दृश्य के मंदिरों की सूची';

  @override
  String get templesMapFailed => 'नक्शा लोड नहीं हुआ। सूची का उपयोग करें।';

  @override
  String get templesNearHelp =>
      'आस-पास के मंदिर देखने के लिए स्थान साझा करें। यह केवल इस खोज के लिए है।';

  @override
  String get templesUseLocation => 'मेरा स्थान इस्तेमाल करें';

  @override
  String get templesRadius => 'दूरी';

  @override
  String templesNoneNear(int n) {
    return '$n किमी में कोई मंदिर नहीं।';
  }

  @override
  String get templesUnverified => 'अभी सत्यापित नहीं';

  @override
  String get templesSuggestEdit => 'सुधार सुझाएँ';

  @override
  String get templesName => 'मंदिर का नाम';

  @override
  String get templesPhone => 'फ़ोन';

  @override
  String get templesWebsite => 'वेबसाइट';

  @override
  String get templesAratiName => 'नाम (जैसे संध्या आरती)';

  @override
  String get templesAddArati => 'आरती का समय जोड़ें';

  @override
  String get templesNote => 'मॉडरेटर के लिए नोट';

  @override
  String get templesNoLocation => 'अभी स्थान नहीं';

  @override
  String get templesMySubmissions => 'मेरे सबमिशन';

  @override
  String get templesStatusPending => 'लंबित';

  @override
  String get templesStatusApproved => 'स्वीकृत';

  @override
  String get templesStatusRejected => 'स्वीकार नहीं';

  @override
  String get panditsTitle => 'पंडित';

  @override
  String get panditsBook => 'बुकिंग का अनुरोध करें';

  @override
  String get panditsService => 'सेवा';

  @override
  String get panditsDate => 'तारीख़';

  @override
  String get panditsTime => 'समय';

  @override
  String get panditsMode => 'माध्यम';

  @override
  String get panditsInPerson => 'प्रत्यक्ष';

  @override
  String get panditsOnline => 'ऑनलाइन';

  @override
  String get panditsAddress => 'पता';

  @override
  String get panditsNotes => 'टिप्पणी';

  @override
  String get panditsPhone => 'संपर्क फ़ोन';

  @override
  String get panditsRequested =>
      'अनुरोध भेजा गया। पंडित जी के उत्तर देने पर आपको सूचना मिलेगी।';

  @override
  String get panditsMyBookings => 'मेरी बुकिंग';

  @override
  String get panditsStatusRequested => 'अनुरोधित';

  @override
  String get panditsStatusAccepted => 'स्वीकृत';

  @override
  String get panditsStatusDeclined => 'अस्वीकृत';

  @override
  String get panditsStatusCancelled => 'रद्द';

  @override
  String get panditsStatusCompleted => 'पूरी हुई';

  @override
  String get panditsReview => 'समीक्षा लिखें';

  @override
  String get panditsRating => 'रेटिंग';

  @override
  String get panditsNoSlots => 'इस दिन कोई समय खाली नहीं है।';

  @override
  String get panditsDashboard => 'मेरे पंडित अनुरोध';

  @override
  String get panditsAccept => 'स्वीकार करें';

  @override
  String get panditsDecline => 'अस्वीकार करें';

  @override
  String get panditsComplete => 'पूरा हुआ चिह्नित करें';

  @override
  String get panditsSubtitle => 'पंडित खोजें और बुक करें';

  @override
  String get panditsSearch => 'नाम या सेवा से खोजें';

  @override
  String get panditsEmpty => 'कोई पंडित नहीं मिला।';

  @override
  String get panditsServices => 'सेवाएँ';

  @override
  String get panditsHours => 'समय';

  @override
  String panditsMinutes(int n) {
    return '$n मिनट';
  }

  @override
  String get panditsReviews => 'समीक्षाएँ';

  @override
  String get panditsNoReviews => 'अभी कोई समीक्षा नहीं';

  @override
  String get panditsNotAccepting => 'ये पंडित अभी बुकिंग नहीं ले रहे।';

  @override
  String get panditsSignInToBook => 'बुक करने के लिए साइन इन करें।';

  @override
  String get panditsNoBookings => 'अभी कोई बुकिंग नहीं।';

  @override
  String get panditsCancelConfirm => 'यह बुकिंग रद्द करें?';

  @override
  String get panditsComment => 'टिप्पणी (वैकल्पिक)';

  @override
  String get panditsReviewed => 'समीक्षा के लिए धन्यवाद।';

  @override
  String get panditsAccepting => 'नई बुकिंग ले रहे हैं';

  @override
  String get donateTitle => 'दान';

  @override
  String donateRaised(String raised, String goal) {
    return '$goal में से $raised जुटाए गए';
  }

  @override
  String donateDonors(int n) {
    return '$n दानदाता';
  }

  @override
  String get donateAmount => 'राशि';

  @override
  String get donateCurrency => 'मुद्रा';

  @override
  String get donateAnonymous => 'गुमनाम रूप से दान करें';

  @override
  String get donateMessage => 'संदेश';

  @override
  String get donateName => 'रसीद पर नाम';

  @override
  String get donateBeneficiary => 'लाभार्थी';

  @override
  String get donateStatusPending =>
      'आपकी ट्रांज़ैक्शन आईडी मिल गई। एक मॉडरेटर खाते के स्टेटमेंट से मिलाएगा, पुष्टि होने पर आपको सूचना मिलेगी।';

  @override
  String get donateStatusPaid => 'धन्यवाद। आपका दान प्राप्त हुआ।';

  @override
  String get donateStatusFailed => 'इस दान की पुष्टि नहीं हो सकी।';

  @override
  String get donateStatusCancelled => 'भुगतान रद्द किया गया।';

  @override
  String get donateReceipt => 'रसीद डाउनलोड करें';

  @override
  String get donateMine => 'मेरे दान';

  @override
  String get donateSubtitle => 'मंदिरों और सेवा परियोजनाओं को दान दें';

  @override
  String get donateEmpty => 'अभी कोई अभियान खुला नहीं है।';

  @override
  String donateEndsOn(String date) {
    return '$date को समाप्त';
  }

  @override
  String get donateClosed => 'यह अभियान बंद है।';

  @override
  String get donateRecent => 'हाल के दाता';

  @override
  String get donateAnonymousDonor => 'गुमनाम दाता';

  @override
  String get donateCustom => 'अन्य राशि';

  @override
  String donateMinimum(String amount) {
    return 'न्यूनतम $amount';
  }

  @override
  String get donateEmail => 'ईमेल';

  @override
  String get donateGuestHelp => 'रसीद भेजने के लिए ईमेल या फ़ोन दें।';

  @override
  String get donateCheck => 'फिर से जाँचें';

  @override
  String get donateNoDonations => 'अभी कोई दान नहीं।';

  @override
  String get donateStatusRefunded => 'यह दान वापस कर दिया गया।';

  @override
  String get donateStatePending => 'जाँच चल रही है';

  @override
  String get donateStateSucceeded => 'प्राप्त';

  @override
  String get donateStateFailed => 'पुष्टि नहीं हुई';

  @override
  String get donateStateCancelled => 'रद्द';

  @override
  String get donateStateRefunded => 'वापस';

  @override
  String get eventsTitle => 'कार्यक्रम';

  @override
  String get eventsGoing => 'जा रहे हैं';

  @override
  String get eventsInterested => 'रुचि है';

  @override
  String get eventsNotGoing => 'नहीं जा रहे';

  @override
  String eventsSeatsLeft(int n) {
    return '$n सीटें बाकी';
  }

  @override
  String get eventsFull => 'भर गया: आप प्रतीक्षा सूची में जुड़ेंगे';

  @override
  String get eventsCalendar => 'कैलेंडर में जोड़ें';

  @override
  String get eventsOnline => 'ऑनलाइन जुड़ें';

  @override
  String get eventsCancelled => 'रद्द';

  @override
  String get eventsMine => 'मेरे कार्यक्रम';

  @override
  String get eventsGuests => 'अतिथि';

  @override
  String get eventsSubtitle => 'सत्संग, कीर्तन और उत्सव';

  @override
  String get eventsEmpty => 'कोई आगामी कार्यक्रम नहीं।';

  @override
  String get eventsKindLabel => 'प्रकार';

  @override
  String get eventsKindSatsang => 'सत्संग';

  @override
  String get eventsKindKirtan => 'कीर्तन';

  @override
  String get eventsKindFestival => 'उत्सव';

  @override
  String get eventsKindClass => 'कक्षा';

  @override
  String get eventsKindSeva => 'सेवा';

  @override
  String get eventsKindRetreat => 'रिट्रीट';

  @override
  String get eventsKindOther => 'अन्य';

  @override
  String get eventsOnlineEvent => 'ऑनलाइन';

  @override
  String eventsGoingCount(int n) {
    return '$n जा रहे हैं';
  }

  @override
  String eventsInterestedCount(int n) {
    return '$n रुचि रखते हैं';
  }

  @override
  String get eventsFullShort => 'भरा हुआ';

  @override
  String get eventsWhen => 'कब';

  @override
  String get eventsWhere => 'कहाँ';

  @override
  String get eventsOrganizer => 'आयोजक';

  @override
  String get eventsRsvp => 'क्या आप आएँगे?';

  @override
  String get eventsOnWaitlist => 'आप प्रतीक्षा सूची में हैं।';

  @override
  String get eventsReminder => 'रिमाइंडर';

  @override
  String eventsReminderMinutes(int n) {
    return '$n मिनट पहले';
  }

  @override
  String eventsReminderHours(int n) {
    return '$n घंटे पहले';
  }

  @override
  String get eventsReminderDay => '1 दिन पहले';

  @override
  String get eventsSignInToRsvp => 'आरएसवीपी के लिए साइन इन करें।';

  @override
  String get eventsEnded => 'यह कार्यक्रम समाप्त हो गया।';

  @override
  String get eventsNoMine => 'आपने किसी कार्यक्रम का जवाब नहीं दिया।';

  @override
  String get forumTitle => 'सामुदायिक मंच';

  @override
  String get forumNewPost => 'समुदाय से पूछें';

  @override
  String get forumPostTitle => 'शीर्षक';

  @override
  String get forumPostBody => 'विवरण';

  @override
  String get forumCategory => 'श्रेणी';

  @override
  String get forumTags => 'टैग (अल्पविराम से अलग करें)';

  @override
  String forumAnswers(int n) {
    return '$n उत्तर';
  }

  @override
  String get forumAnswer => 'आपका उत्तर';

  @override
  String get forumPostAnswer => 'उत्तर भेजें';

  @override
  String get forumAccept => 'उत्तर स्वीकार करें';

  @override
  String get forumAccepted => 'स्वीकृत उत्तर';

  @override
  String get forumReport => 'शिकायत करें';

  @override
  String get forumReportReason => 'कारण';

  @override
  String get forumReported => 'शिकायत दर्ज हुई। धन्यवाद।';

  @override
  String get forumHeld => 'आपकी पोस्ट मॉडरेटर की प्रतीक्षा में है।';

  @override
  String get forumSortActive => 'सक्रिय';

  @override
  String get forumSortNew => 'नए';

  @override
  String get forumSortTop => 'शीर्ष';

  @override
  String get forumSortUnanswered => 'बिना उत्तर';

  @override
  String get forumReasonSpam => 'स्पैम';

  @override
  String get forumReasonHate => 'घृणा';

  @override
  String get forumReasonHarassment => 'उत्पीड़न';

  @override
  String get forumReasonOffTopic => 'विषय से हटकर';

  @override
  String get forumReasonMisinformation => 'ग़लत जानकारी';

  @override
  String get forumReasonOther => 'अन्य';

  @override
  String get forumLocked => 'यह चर्चा बंद है।';

  @override
  String get forumSubtitle => 'प्रश्न पूछें, अनुभव साझा करें';

  @override
  String get forumSearch => 'चर्चाएँ खोजें';

  @override
  String get forumSortLabel => 'क्रम';

  @override
  String get forumEmpty => 'यहाँ अभी कोई चर्चा नहीं।';

  @override
  String get forumGuidelines => 'सम्मानजनक रहें। निजी जानकारी साझा न करें।';

  @override
  String get forumUpvote => 'अपवोट';

  @override
  String get forumDownvote => 'डाउनवोट';

  @override
  String forumScore(int n) {
    return 'स्कोर $n';
  }

  @override
  String get forumEdited => 'संपादित';

  @override
  String get forumDeleteConfirm => 'हटाएँ?';

  @override
  String get forumNoAnswers => 'अभी कोई उत्तर नहीं। पहला उत्तर दें।';

  @override
  String get forumPending => 'समीक्षा की प्रतीक्षा';

  @override
  String get forumSignInToAnswer => 'उत्तर देने के लिए साइन इन करें।';

  @override
  String get videosTitle => 'वीडियो';

  @override
  String get videosSubtitle => 'प्रवचन, अभ्यास और भजन वीडियो';

  @override
  String get videosSearch => 'वीडियो खोजें';

  @override
  String get videosCategory => 'श्रेणी';

  @override
  String get videosEmpty => 'कोई वीडियो नहीं मिला।';

  @override
  String get videosRelated => 'संबंधित वीडियो';

  @override
  String get videosWatchExternal => 'वीडियो देखें';

  @override
  String get videosUnavailable => 'यह वीडियो अभी नहीं चल सकता।';

  @override
  String get videosNoFavorites => 'अभी कोई पसंदीदा वीडियो नहीं।';

  @override
  String get videosCatDiscourse => 'प्रवचन';

  @override
  String get videosCatGuidedPractice => 'निर्देशित अभ्यास';

  @override
  String get videosCatPranayam => 'प्राणायाम';

  @override
  String get videosCatYoga => 'योग';

  @override
  String get videosCatScripture => 'शास्त्र';

  @override
  String get videosCatSanskrit => 'संस्कृत';

  @override
  String get videosCatBhajan => 'भजन';

  @override
  String get videosCatFestival => 'उत्सव';

  @override
  String get videosCatKids => 'बच्चे';

  @override
  String get videosCatOther => 'अन्य';

  @override
  String get upasonaStatusTitle => 'आज की उपासना';

  @override
  String statusStartsIn(String slot) {
    return '$slot शुरू होने में';
  }

  @override
  String statusEndsIn(String slot) {
    return '$slot चल रही है · समाप्त होने में';
  }

  @override
  String get statusAllDone => 'आज की उपासना पूर्ण 🙏';

  @override
  String get statusDayOver => 'आज की उपासना का समय समाप्त';

  @override
  String get statusNoSchedule => 'आज कोई उपासना निर्धारित नहीं';

  @override
  String statusNextAt(String slot, String time) {
    return 'अगली: $slot, $time';
  }

  @override
  String statusDoneCount(int done, int total) {
    return '$done/$total पूर्ण';
  }

  @override
  String get statusDone => 'पूर्ण';

  @override
  String get statusPending => 'बाकी';

  @override
  String hoursMinutes(int h, int m) {
    return '$h घंटे $m मिनट';
  }

  @override
  String get widgetStartsIn => 'शुरू होने में';

  @override
  String get widgetEndsIn => 'समाप्त होने में';

  @override
  String get alarmSound => 'अलार्म की ध्वनि';

  @override
  String get soundConch => 'शंख';

  @override
  String get soundBell => 'घंटी';

  @override
  String get soundTempleBell => 'मंदिर की घंटी';

  @override
  String get soundFlute => 'बांसुरी';

  @override
  String get soundOm => 'ॐ';

  @override
  String get soundDefault => 'फ़ोन का डिफ़ॉल्ट';

  @override
  String get alarmHelpTitle => 'अलार्म ठीक से बजे';

  @override
  String get alarmHelpSubtitle => 'फ़ोन सेटिंग और सीमाएँ';

  @override
  String get alarmHelpIntro =>
      'उपासना अलार्म इसी फ़ोन पर सेट होते हैं, इसलिए इंटरनेट के बिना भी बजते हैं। नीचे की सेटिंग ठीक हों तो वे समय पर बजेंगे।';

  @override
  String get alarmHelpChecks => 'इस फ़ोन पर';

  @override
  String get alarmFullScreen => 'लॉक स्क्रीन पर पूर्ण-स्क्रीन अलार्म';

  @override
  String get alarmFullScreenHelp =>
      'Android 14 और बाद में इसे अलग से अनुमति देनी पड़ सकती है';

  @override
  String get batteryTitle => 'बैटरी ऑप्टिमाइज़ेशन';

  @override
  String get batteryExempt => 'Daily Vedic Life प्रतिबंधित नहीं है';

  @override
  String get batteryRestricted =>
      'फ़ोन अलार्म में देरी कर सकता है; \"Unrestricted\" करें';

  @override
  String get batteryStepsTitle => 'बैटरी सेटिंग कैसे बदलें';

  @override
  String get batteryStepGeneric =>
      'सेटिंग्स → ऐप्स → Daily Vedic Life → बैटरी → \"Unrestricted\" या \"Don\'t optimize\"';

  @override
  String get batteryStepSamsung =>
      'Samsung: बैटरी → \"Never sleeping apps\" में Daily Vedic Life जोड़ें';

  @override
  String get batteryStepXiaomi =>
      'Xiaomi/Redmi/POCO: \"Autostart\" चालू करें और Battery saver → \"No restrictions\"';

  @override
  String get batteryStepOppo =>
      'Oppo/Vivo/Realme: \"Allow background activity\" और \"Auto launch\" चालू करें';

  @override
  String get batteryStepHuawei =>
      'Huawei/Honor: App launch → Daily Vedic Life → \"Manage manually\", सब चालू रखें';

  @override
  String get alarmLimitsTitle => 'इस प्लेटफ़ॉर्म की सीमाएँ';

  @override
  String get androidLimitExact =>
      '\"सटीक रिमाइंडर\" बंद हो तो अलार्म कुछ मिनट देर से बज सकता है';

  @override
  String get androidLimitForceStop =>
      'सेटिंग्स से \"Force stop\" करने पर ऐप दोबारा खोलने तक अलार्म नहीं बजेंगे';

  @override
  String get androidLimitReboot =>
      'फ़ोन रीस्टार्ट के बाद अलार्म अपने आप फिर से सेट हो जाते हैं';

  @override
  String get iosLimitSound =>
      'iPhone पर अलार्म एक सूचना है; ध्वनि एक बार, अधिकतम 30 सेकंड बजती है';

  @override
  String get iosLimitSilent =>
      'साइलेंट स्विच चालू हो तो ध्वनि नहीं, केवल बैनर दिखेगा';

  @override
  String get iosLimitFocus =>
      'Focus/Do Not Disturb में \"Time Sensitive\" की अनुमति दें ताकि अलार्म फिर भी दिखें';

  @override
  String get iosLimitPending =>
      'iOS सीमित संख्या में अलार्म रखता है, इसलिए ऐप एक सप्ताह आगे तक सेट करता है; सप्ताह में कम से कम एक बार ऐप खोलें';

  @override
  String get iosLimitBackup =>
      'इंटरनेट होने पर सर्वर से पुश सूचना भी बैकअप के रूप में आती है';

  @override
  String get textSize => 'अक्षर का आकार';

  @override
  String get textSizeSmall => 'छोटा';

  @override
  String get textSizeNormal => 'सामान्य';

  @override
  String get textSizeLarge => 'बड़ा';

  @override
  String get textSizeXl => 'और बड़ा';

  @override
  String get textSizePreview => 'धर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सवः';

  @override
  String get notificationPrefs => 'सूचना प्राथमिकताएँ';

  @override
  String get notificationPrefsSubtitle => 'विषय, शांत समय और दैनिक सीमा';

  @override
  String get privacy => 'गोपनीयता';

  @override
  String get analyticsConsent => 'ऐप सुधारने के लिए उपयोग डेटा भेजें';

  @override
  String get analyticsConsentHelp =>
      'नाम या साधना का विवरण नहीं जाता; कभी भी बंद कर सकते हैं';

  @override
  String get pushEnabled => 'पुश सूचनाएँ';

  @override
  String get emailEnabled => 'ईमेल';

  @override
  String get notifCategories => 'विषय';

  @override
  String get catUpasona => 'उपासना रिमाइंडर';

  @override
  String get catPreReminder => '10 मिनट पहले का रिमाइंडर';

  @override
  String get catMissedNudge => 'छूटने पर कोमल याद';

  @override
  String get catDailyMantra => 'दैनिक मंत्र';

  @override
  String get catStudy => 'अध्ययन रिमाइंडर';

  @override
  String get catSanskrit => 'संस्कृत';

  @override
  String get catQuiz => 'क्विज़';

  @override
  String get catFestival => 'त्योहार और पंचांग';

  @override
  String get catCommunity => 'समुदाय';

  @override
  String get catPandit => 'पंडित बुकिंग';

  @override
  String get catDonation => 'दान';

  @override
  String get catCampaign => 'घोषणाएँ';

  @override
  String get quietHours => 'शांत समय';

  @override
  String get quietHoursHelp =>
      'इस समय पुश नहीं आएँगे (फ़ोन पर उपासना अलार्म फिर भी बजेंगे)';

  @override
  String get quietStart => 'शुरू';

  @override
  String get quietEnd => 'समाप्त';

  @override
  String get deliveryWindows => 'सूचना का समय';

  @override
  String get deliveryWindowsHelp => 'खाली छोड़ें तो कभी भी';

  @override
  String get addWindow => 'समय जोड़ें';

  @override
  String get scheduledPushes => 'निर्धारित सूचनाएँ';

  @override
  String get dailyMantraTime => 'दैनिक मंत्र का समय';

  @override
  String get studyReminderTime => 'अध्ययन रिमाइंडर का समय';

  @override
  String maxPerDay(int n) {
    return 'दिन में अधिकतम $n';
  }

  @override
  String get notSet => 'निर्धारित नहीं';

  @override
  String get clear => 'हटाएँ';

  @override
  String get refresh => 'रीफ़्रेश';

  @override
  String get exportTitle => 'मेरा सारा डेटा';

  @override
  String get exportHelp =>
      'आपके सारे निजी डेटा की प्रति तैयार होगी; तैयार होने पर यहाँ से डाउनलोड करें';

  @override
  String get exportRequest => 'प्रति माँगें';

  @override
  String get exportRequested => 'अनुरोध हो गया; थोड़ी देर बाद रीफ़्रेश करें';

  @override
  String get exportPending => 'तैयार हो रहा है';

  @override
  String get exportReady => 'तैयार';

  @override
  String get exportFailed => 'विफल, फिर कोशिश करें';

  @override
  String get exportDownload => 'डाउनलोड';

  @override
  String get sleepTimer => 'स्लीप टाइमर';

  @override
  String get sleepEndOfTrack => 'इस ट्रैक के अंत में';

  @override
  String sleepUntil(String time) {
    return '$time पर रुकेगा';
  }

  @override
  String get sleepOff => 'टाइमर बंद';

  @override
  String get nightMode => 'रात्रि मोड';

  @override
  String get zoomIn => 'बड़ा करें';

  @override
  String get zoomOut => 'छोटा करें';

  @override
  String get readAloud => 'पढ़कर सुनाएँ';

  @override
  String get stopReading => 'पढ़ना रोकें';

  @override
  String get featMembership => 'सदस्यता';

  @override
  String get memberSubtitle => 'संगठन के सदस्य बनें और मासिक शुल्क दें';

  @override
  String get memberSignIn => 'सदस्यता आवेदन या शुल्क के लिए साइन इन करें';

  @override
  String get memberApply => 'सदस्यता के लिए आवेदन';

  @override
  String get memberApplyIntro =>
      'सदस्यता प्रकार चुनें। समिति हर आवेदन देखकर आपको सूचित करेगी।';

  @override
  String get memberClosed => 'अभी सदस्यता आवेदन बंद हैं।';

  @override
  String get memberType => 'सदस्यता प्रकार';

  @override
  String memberPerMonth(String amount) {
    return '$amount प्रति माह';
  }

  @override
  String get memberNoDues => 'कोई मासिक शुल्क नहीं';

  @override
  String get memberFullName => 'पूरा नाम';

  @override
  String get memberPhone => 'फ़ोन';

  @override
  String get memberAddress => 'पता';

  @override
  String get memberNote => 'समिति के लिए संदेश';

  @override
  String get memberSubmit => 'आवेदन भेजें';

  @override
  String get memberApplied =>
      'आवेदन भेजा गया। समीक्षा के बाद आपको सूचित किया जाएगा।';

  @override
  String get memberPending => 'आपके आवेदन की समीक्षा हो रही है।';

  @override
  String get memberWithdraw => 'आवेदन वापस लें';

  @override
  String get memberRejected => 'आपका आवेदन स्वीकार नहीं हुआ।';

  @override
  String get memberApplyAgain => 'फिर से आवेदन करें';

  @override
  String get memberSuspended => 'आपकी सदस्यता निलंबित है।';

  @override
  String get memberCancelled => 'आपकी सदस्यता समाप्त हो गई है।';

  @override
  String memberNo(String no) {
    return 'सदस्य संख्या $no';
  }

  @override
  String memberSince(String date) {
    return '$date से सदस्य';
  }

  @override
  String get memberCard => 'सदस्यता कार्ड';

  @override
  String get memberStatusPending => 'समीक्षाधीन';

  @override
  String get memberStatusActive => 'सक्रिय';

  @override
  String get memberStatusRejected => 'स्वीकृत नहीं';

  @override
  String get memberStatusSuspended => 'निलंबित';

  @override
  String get memberStatusCancelled => 'समाप्त';

  @override
  String get memberOwed => 'बकाया शुल्क';

  @override
  String memberOwedMonths(int n) {
    return '$n महीने';
  }

  @override
  String get memberAllPaid => 'सारा शुल्क चुकाया गया';

  @override
  String memberPaidThrough(String month) {
    return '$month तक चुकाया गया';
  }

  @override
  String memberAwaiting(String amount) {
    return 'सत्यापन की प्रतीक्षा: $amount';
  }

  @override
  String get memberPay => 'शुल्क दें';

  @override
  String get memberDues => 'मासिक शुल्क';

  @override
  String get memberPayments => 'भुगतान';

  @override
  String get memberReceipt => 'रसीद';

  @override
  String memberMonthlyFee(String amount) {
    return 'मासिक शुल्क: $amount';
  }

  @override
  String memberDueBy(int day) {
    return 'हर महीने की $day तारीख तक';
  }

  @override
  String get dueDue => 'बकाया';

  @override
  String get duePaid => 'चुकाया';

  @override
  String get dueWaived => 'माफ़';

  @override
  String get payStatusSubmitted => 'सत्यापन की प्रतीक्षा';

  @override
  String get payStatusVerified => 'सत्यापित';

  @override
  String get payStatusRejected => 'मेल नहीं खाया';

  @override
  String get payTitle => 'शुल्क दें';

  @override
  String get paySteps =>
      'इनमें से किसी खाते में राशि भेजें, फिर नीचे ट्रांज़ैक्शन आईडी दर्ज करें। समिति जाँच कर रसीद भेजेगी।';

  @override
  String get payWhere => 'कहाँ भेजें';

  @override
  String get payWhereNone => 'शुल्क कहाँ भेजें, समिति से पूछें।';

  @override
  String get payCopy => 'नंबर कॉपी करें';

  @override
  String get payCopied => 'कॉपी हुआ';

  @override
  String get payMonths => 'किन महीनों का भुगतान';

  @override
  String get payAhead => 'अग्रिम';

  @override
  String get payNothing => 'अभी कुछ देय नहीं है।';

  @override
  String get payAmount => 'भेजी गई राशि';

  @override
  String payExpected(String amount) {
    return 'चुने गए महीनों का योग $amount';
  }

  @override
  String get payMethod => 'किससे भेजा';

  @override
  String get payTrx => 'ट्रांज़ैक्शन आईडी';

  @override
  String get payTrxHelp => 'पुष्टि एसएमएस या ऐप से, जैसे 9AB3CD4EF5';

  @override
  String get payTrxInvalid =>
      'मान्य ट्रांज़ैक्शन आईडी दर्ज करें (4 या अधिक अक्षर/अंक)';

  @override
  String get payPayer => 'किस नंबर/खाते से भेजा';

  @override
  String get payPaidOn => 'भुगतान की तारीख';

  @override
  String get payNote => 'नोट (वैकल्पिक)';

  @override
  String get paySubmit => 'भुगतान जमा करें';

  @override
  String get paySent => 'धन्यवाद। समिति आपका भुगतान सत्यापित करके रसीद भेजेगी।';

  @override
  String get payOnly => 'केवल सदस्य शुल्क दे सकते हैं।';

  @override
  String get appealRecent => 'अपीलें';

  @override
  String get appealTitle => 'दान अपील';

  @override
  String appealSuggested(String amount) {
    return 'सुझाई गई राशि: $amount';
  }

  @override
  String appealDeadline(String date) {
    return '$date तक दान करें';
  }

  @override
  String get appealGive => 'अभी दान करें';

  @override
  String get appealNoCampaign => 'दान के लिए समिति से संपर्क करें।';

  @override
  String get catDonationAppeal => 'दान अपीलें';

  @override
  String get catMembership => 'सदस्यता और शुल्क';

  @override
  String get sectionManage => 'प्रबंधन';

  @override
  String get messagePeople => 'लोगों को संदेश भेजें';

  @override
  String get messageLog => 'संदेश लॉग';

  @override
  String get aboutOrganisation => 'हमारे बारे में';

  @override
  String get noWhatsAppNumber => 'इस नंबर पर WhatsApp नहीं भेजा जा सकता';

  @override
  String get couldNotOpenSms => 'SMS ऐप नहीं खुल सका';

  @override
  String get couldNotOpenWhatsApp => 'WhatsApp नहीं खुल सका';

  @override
  String get couldNotOpenLink => 'यह नहीं खुल सका';

  @override
  String get audienceMembers => 'सदस्य';

  @override
  String get audienceOwing => 'बकाया है';

  @override
  String get audiencePending => 'स्वीकृति की प्रतीक्षा में';

  @override
  String get audienceStaff => 'स्टाफ़';

  @override
  String get audienceAll => 'सभी';

  @override
  String get messagingHowItWorks =>
      'किसी व्यक्ति पर टैप करें: फ़ोन का SMS ऐप या WhatsApp उनके नंबर और लिखे संदेश के साथ खुलेगा। भेजें आप दबाएँ।';

  @override
  String get messageTo => 'किसे भेजें';

  @override
  String get searchPeople => 'नाम, फ़ोन या सदस्य संख्या';

  @override
  String get messagingOff => 'इस संगठन के लिए संदेश भेजना बंद है।';

  @override
  String get channelSms => 'SMS';

  @override
  String get channelWhatsApp => 'WhatsApp';

  @override
  String get messageTemplate => 'टेम्पलेट';

  @override
  String get messageText => 'संदेश';

  @override
  String unknownPlaceholders(String list) {
    return 'भरा नहीं जाएगा: $list';
  }

  @override
  String signatureAdded(String signature) {
    return 'अंत में जुड़ेगा: $signature';
  }

  @override
  String groupSms(int count) {
    return 'सभी को एक SMS ($count)';
  }

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लोग',
      one: '1 व्यक्ति',
      zero: 'कोई नहीं',
    );
    return '$_temp0';
  }

  @override
  String openedCount(int count) {
    return '$count खोले गए';
  }

  @override
  String get noPeopleWithPhone => 'यहाँ किसी का फ़ोन नंबर सहेजा नहीं है';

  @override
  String owes(String amount) {
    return 'बकाया $amount';
  }

  @override
  String get sendSms => 'SMS भेजें';

  @override
  String get sendWhatsApp => 'WhatsApp पर भेजें';

  @override
  String get noMessagesYet => 'अभी कोई संदेश नहीं';

  @override
  String sentBy(String name) {
    return '$name द्वारा';
  }

  @override
  String get switchOrganisation => 'संगठन बदलें';

  @override
  String get switchOrganisationText =>
      'आप साइन आउट हो जाएँगे और इस फ़ोन से इस संगठन का डेटा हट जाएगा।';

  @override
  String orgPausedTitle(String name) {
    return '$name अभी रुका हुआ है';
  }

  @override
  String get orgPausedText =>
      'इस संगठन का ऐप अभी उपलब्ध नहीं है। कृपया उनसे संपर्क करें।';

  @override
  String get orgNotFoundTitle => 'संगठन नहीं मिला';

  @override
  String get orgNotFoundText => 'अपने संगठन से कोड की पुष्टि करें।';

  @override
  String get openMap => 'नक्शा खोलें';

  @override
  String get organisationCode => 'संगठन कोड';

  @override
  String get contactUs => 'संपर्क';

  @override
  String get orgCodeInvalid =>
      'कोड में छोटे अक्षर, अंक और डैश होते हैं (कम से कम 3)';

  @override
  String get joinOrganisationTitle => 'आपका संगठन';

  @override
  String get joinOrganisationText =>
      'अपने मंदिर या संगठन द्वारा दिया गया कोड दर्ज करें।';

  @override
  String get findOrganisation => 'या खोजें';

  @override
  String get searchByName => 'नाम से खोजें';

  @override
  String get noOrganisationsFound => 'कोई संगठन नहीं मिला';

  @override
  String get donateNoAccounts =>
      'इस संस्था ने अभी दान के लिए कोई खाता नहीं जोड़ा है।';

  @override
  String get donateSteps =>
      'इनमें से किसी एक खाते में राशि भेजें, फिर नीचे ट्रांज़ैक्शन आईडी डालें। एक मॉडरेटर जाँच कर आपको रसीद भेजेगा।';

  @override
  String get donateSend => 'विवरण भेजें';

  @override
  String donateReason(String reason) {
    return 'कारण: $reason';
  }

  @override
  String get donateAgain => 'फिर से भेजें';

  @override
  String get reviewPayments => 'जाँच के लिए भुगतान';

  @override
  String get reviewDues => 'सदस्यता शुल्क';

  @override
  String get reviewNone => 'जाँच के लिए कुछ भी बाकी नहीं है।';

  @override
  String get reviewHint =>
      'प्राप्त चिह्नित करने से पहले bKash, Nagad या बैंक स्टेटमेंट में ट्रांज़ैक्शन आईडी ढूँढें।';

  @override
  String get reviewVerify => 'प्राप्त चिह्नित करें';

  @override
  String get reviewReject => 'अस्वीकार करें';

  @override
  String get reviewAmountReceived => 'प्राप्त राशि';

  @override
  String get reviewReason => 'कारण (वे इसे देखेंगे)';

  @override
  String get reviewVerified => 'प्राप्त चिह्नित; रसीद भेजी गई';

  @override
  String get reviewRejected => 'अस्वीकार; उन्हें कारण बताया गया';

  @override
  String get navChat => 'प्रश्न';

  @override
  String get greetMorning => 'सुप्रभात';

  @override
  String get greetDay => 'शुभ दोपहर';

  @override
  String get greetEvening => 'शुभ संध्या';

  @override
  String get greetNight => 'शुभ रात्रि';

  @override
  String get dailyBlessings =>
      'तमसो मा ज्योतिर्गमय — अंधकार से प्रकाश की ओर ले चलो|सर्वे भवन्तु सुखिनः — सभी सुखी हों|योगः कर्मसु कौशलम् — कर्म में कुशलता ही योग है|असतो मा सद्गमय — असत्य से सत्य की ओर ले चलो|ईशावास्यमिदं सर्वम् — यह सब ईश्वर से व्याप्त है|सत्यमेव जयते — सत्य की ही विजय होती है|एकं सद् विप्रा बहुधा वदन्ति — सत्य एक है, ज्ञानी उसे अनेक नामों से पुकारते हैं|उत्तिष्ठत जाग्रत — उठो, जागो और लक्ष्य तक रुको मत|मृत्योर्मा अमृतं गमय — मृत्यु से अमरता की ओर ले चलो';

  @override
  String get openingBlessing => 'सर्वे भवन्तु सुखिनः\nसभी सुखी हों';

  @override
  String get recordTitle => 'साधना का लेखा';

  @override
  String get recordUpasona => 'उपासना, पिछले 20 सप्ताह';

  @override
  String get recordAshtanga => 'अष्टांग योग, पिछले 20 सप्ताह';

  @override
  String get recordSignIn => 'साधना का लेखा रखने के लिए साइन इन करें';

  @override
  String get recordBoth => 'दोनों समय';

  @override
  String get recordOne => 'एक समय';

  @override
  String get recordNone => 'छूट गया';

  @override
  String get recordToday => 'आज अभी बाकी';

  @override
  String recordSummary(int streak, int full) {
    return 'लगातार $streak दिन · पूर्ण $full दिन';
  }

  @override
  String recordLimbs(int n, int total) {
    return '$total में से $n अंग';
  }

  @override
  String recordFullDay(int n) {
    return '$n अंग';
  }

  @override
  String get recordSomeLimbs => 'कुछ अंग';

  @override
  String get todaySessions => 'आज की उपासना';

  @override
  String get chatSuggestions =>
      'ॐ का अर्थ क्या है?|सुबह और शाम संध्या-उपासना क्यों करते हैं?|गीता कर्तव्य के बारे में क्या कहती है?|ध्यान कैसे शुरू करें?';

  @override
  String get alarmWhen => 'कब बजे';

  @override
  String get alarmAtTime => 'ठीक समय पर';

  @override
  String alarmBefore(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return '$nString मिनट पहले';
  }

  @override
  String alarmAfter(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return '$nString मिनट बाद';
  }

  @override
  String get preReminderLead => 'याद दिलाएँ';

  @override
  String get toneHelp => 'संस्था की धुनें फ़ोन में डाउनलोड हो जाती हैं';

  @override
  String get tonePreview => 'सुनें';

  @override
  String get toneUnsupported =>
      'यह फ़ोन यह धुन नहीं बजा सकता (Android 10 या नया चाहिए; iPhone पर WAV)। कोई दूसरी चुनें।';

  @override
  String get toneDownloadFailed =>
      'धुन डाउनलोड नहीं हो सकी। कनेक्शन देखकर फिर कोशिश करें।';

  @override
  String get catNightMantra => 'शयन मंत्र (रात)';

  @override
  String get catSadhay => 'स्वाध्याय सूचना';

  @override
  String get catOnusthan => 'अनुष्ठान और निमंत्रण';

  @override
  String get nightMantraTime => 'शयन मंत्र का समय';

  @override
  String get nightMantra => 'शयन मंत्र';

  @override
  String get morningMantra => 'प्रातः मंत्र';

  @override
  String get mantraMeaning => 'अर्थ';

  @override
  String get trackerTitle => 'दैनिक आचरण';

  @override
  String get trackerSubtitle =>
      'हर दिन की साधना पर निशान लगाएँ, महीने की प्रगति देखें';

  @override
  String trackerTodayProgress(int done, int total) {
    return 'आज $done/$total पूर्ण';
  }

  @override
  String trackerMonthPercent(int percent) {
    return 'इस महीने $percent%';
  }

  @override
  String trackerStreak(int n) {
    return '$n दिन की लय';
  }

  @override
  String trackerFullDays(int n) {
    return '$n पूर्ण दिन';
  }

  @override
  String trackerLongest(int n) {
    return 'सर्वश्रेष्ठ लय $n दिन';
  }

  @override
  String get trackerFillToday => 'आज की सूची भरें';

  @override
  String get trackerSignIn =>
      'अपने दैनिक आचरण का हिसाब रखने के लिए साइन इन करें';

  @override
  String get trackerMonth => 'महीने का हिसाब';

  @override
  String get trackerToday => 'आज की सूची';

  @override
  String get trackerEmpty => 'अभी कोई विषय नहीं जोड़ा गया';

  @override
  String get trackerAllDone => 'बहुत अच्छा — आज सब पूर्ण';

  @override
  String get trackerLast7 => 'पिछले 7 दिन';

  @override
  String get trackerByPractice => 'विषयवार';

  @override
  String trackerDaysOf(int n, int total) {
    return '$n/$total दिन';
  }

  @override
  String get trackerMorning => 'प्रातः';

  @override
  String get trackerDay => 'दिन';

  @override
  String get trackerEvening => 'संध्या और रात';

  @override
  String get trackerAnyTime => 'किसी भी समय';

  @override
  String get trackerPastOnly => 'केवल आज और पिछले दो महीने भरे जा सकते हैं';

  @override
  String get premiumTitle => 'प्रीमियम';

  @override
  String get premiumHeadline => 'साधना का पूर्ण साथी';

  @override
  String get premiumActive => 'आपका प्रीमियम सक्रिय है';

  @override
  String premiumActiveUntil(String date) {
    return 'बकाया रहने पर भी $date तक चालू रहेगा';
  }

  @override
  String get premiumOff => 'प्रीमियम बंद है';

  @override
  String get premiumReasonOverdue =>
      'बकाया होने से प्रीमियम रुका है। चंदा देते ही फिर चालू होगा।';

  @override
  String get premiumReasonNotMember =>
      'सदस्य बनकर मासिक चंदा देने पर प्रीमियम मिलेगा।';

  @override
  String get premiumReasonInactive => 'आपकी सदस्यता अभी सक्रिय नहीं है।';

  @override
  String get premiumFree => 'आपकी सदस्यता में प्रीमियम शामिल है';

  @override
  String get premiumStaff => 'कर्मचारी के रूप में आपके लिए सब खुला है';

  @override
  String get premiumBenefits => 'प्रीमियम में क्या मिलेगा';

  @override
  String get premiumPackages => 'पैकेज चुनें';

  @override
  String premiumMonths(int n) {
    return '$n महीने';
  }

  @override
  String get premiumHowTo =>
      'bKash, Nagad, Rocket या बैंक से पैसे भेजकर ट्रांज़ैक्शन आईडी दें। एडमिन के सत्यापन के बाद प्रीमियम चालू होगा।';

  @override
  String get premiumBecomeMember => 'सदस्य बनें';

  @override
  String get premiumPay => 'चंदा देकर चालू करें';

  @override
  String get premiumPayMore => 'अग्रिम चंदा दें';

  @override
  String get premiumLockedTitle => 'यह प्रीमियम सुविधा है';

  @override
  String get premiumLockedBody =>
      'यह उन सदस्यों के लिए है जिनका मासिक चंदा जमा है। चंदा देकर सभी प्रीमियम सुविधाएँ खोलें।';

  @override
  String get premiumLockedSignIn =>
      'प्रीमियम सुविधाएँ खोलने के लिए साइन इन करें';

  @override
  String get premiumSee => 'प्रीमियम देखें';

  @override
  String premiumGrace(int days) {
    return 'देय तिथि के बाद $days दिन तक प्रीमियम चालू रहता है।';
  }

  @override
  String premiumDaysLeft(int n) {
    return 'प्रीमियम के $n दिन बचे — चंदा दें';
  }

  @override
  String get premiumBadge => 'प्रीमियम';

  @override
  String get eventsKindSadhay => 'स्वाध्याय';

  @override
  String get eventsKindOnusthan => 'अनुष्ठान';

  @override
  String get eventsWeekly => 'हर सप्ताह';

  @override
  String get eventsMonthly => 'हर महीने';

  @override
  String get eventsTimeline => 'कार्यक्रम सूची';

  @override
  String get eventsUpdates => 'ताज़ा समाचार';

  @override
  String get eventsInvited => 'आप आमंत्रित हैं';

  @override
  String get eventsAccept => 'आऊँगा';

  @override
  String get eventsDecline => 'नहीं आ पाऊँगा';

  @override
  String get eventsDeclined => 'आपने बताया कि आप नहीं आ पाएँगे';

  @override
  String get eventsAccepted => 'आप आ रहे हैं';

  @override
  String get eventsContribution => 'अंशदान';

  @override
  String eventsContributionDue(String amount) {
    return 'आपका अंशदान $amount';
  }

  @override
  String get eventsContributionPay => 'अंशदान दें';

  @override
  String get eventsContributionSubmitted => 'आपके भुगतान की जाँच हो रही है';

  @override
  String get eventsContributionConfirmed => 'अंशदान प्राप्त — धन्यवाद';

  @override
  String eventsContributionRejected(String reason) {
    return 'भुगतान स्वीकार नहीं हुआ: $reason। कृपया फिर भेजें।';
  }

  @override
  String get eventsContributionWaived => 'आपका अंशदान माफ़ किया गया';

  @override
  String get eventsStartsIn => 'शुरू होने में';

  @override
  String get eventsNowOn => 'अभी चल रहा है';

  @override
  String get countdownDays => 'दिन';

  @override
  String get countdownHours => 'घंटे';

  @override
  String get countdownMinutes => 'मिनट';

  @override
  String get homeInvites => 'आपके निमंत्रण';

  @override
  String get homeUpcoming => 'आगामी कार्यक्रम';

  @override
  String get homeQuickAccess => 'त्वरित पहुँच';

  @override
  String get homeSeeAll => 'सब देखें';

  @override
  String get featHindi => 'हिन्दी सीखें';

  @override
  String get featSadhayClass => 'स्वाध्याय कक्षा';

  @override
  String get sadhayClassSubtitle => 'साप्ताहिक स्वाध्याय कक्षा की रिकॉर्डिंग';

  @override
  String get panditServiceArea => 'सेवा क्षेत्र';

  @override
  String get panditRequirements => 'क्या तैयार रखें';

  @override
  String get panditAwayDates => 'इन दिनों उपलब्ध नहीं';

  @override
  String get panditAwayOnDate => 'पुरोहित इस दिन उपलब्ध नहीं हैं';

  @override
  String get divisionHelp => 'आपके विभाग के स्वाध्याय की सूचना मिलेगी';

  @override
  String get navSangathan => 'संगठन';

  @override
  String get sangathanSubtitle => 'सदस्यता, शुल्क, कार्यक्रम और सेवा एक जगह';

  @override
  String get sangathanManage => 'संगठन प्रबंधन';

  @override
  String get sangathanMine => 'मेरी सदस्यता';

  @override
  String get sangathanJoin => 'सदस्य बनें';

  @override
  String get sangathanJoinHint =>
      'संगठन के कार्य से जुड़ने के लिए सदस्यता का आवेदन करें।';

  @override
  String get sangathanOpenMembership => 'सदस्यता देखें';

  @override
  String get sangathanUpcoming => 'आगामी कार्यक्रम';

  @override
  String get sangathanCommittee => 'पदाधिकारी';

  @override
  String get sangathanReadFull => 'विस्तार से पढ़ें';

  @override
  String get sangathanWebsite => 'वेबसाइट';

  @override
  String get homePrinciples => 'हमारे सिद्धांत, लक्ष्य और उद्देश्य';

  @override
  String get homePrinciplesHint => 'जानने के लिए यहाँ देखें';

  @override
  String get homeVedavani => 'दैनिक वेदवाणी';

  @override
  String get homeReadScripture => 'शास्त्र पढ़ें';

  @override
  String get signInReturning => 'पहले से खाता है? कोड से साइन इन हो जाएगा।';

  @override
  String get signInNewUser => 'नए हैं? उसी कोड से आपका मुफ़्त खाता बन जाएगा।';

  @override
  String get brandByOrg => 'Daily Vedic Life · प्रस्तुति: बांग्लादेश अग्निवीर';

  @override
  String get orgName => 'बांग्लादेश अग्निवीर';

  @override
  String get appLogoLabel => 'Daily Vedic Life लोगो';

  @override
  String get orgLogoLabel => 'बांग्लादेश अग्निवीर का लोगो';
}
