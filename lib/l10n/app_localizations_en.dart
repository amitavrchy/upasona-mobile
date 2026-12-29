// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Daily Vedic Life';

  @override
  String get navToday => 'Today';

  @override
  String get navPractice => 'Practice';

  @override
  String get navNityakarma => 'Mantras';

  @override
  String get navLearn => 'Learn';

  @override
  String get navListen => 'Listen';

  @override
  String get navMore => 'More';

  @override
  String get loading => 'Loading…';

  @override
  String get retry => 'Try again';

  @override
  String get errorGeneric => 'Something went wrong';

  @override
  String get errorOffline => 'No internet connection';

  @override
  String get emptyList => 'Nothing here yet';

  @override
  String get offlineBanner => 'Offline — changes will sync later';

  @override
  String get offlineSaved => 'No internet, showing saved data';

  @override
  String offlineLastOnline(String time) {
    return 'last online $time';
  }

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting to sync',
      one: '1 change waiting to sync',
      zero: 'All synced',
    );
    return '$_temp0';
  }

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System default';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String get signInTitle => 'Sign in or sign up';

  @override
  String get signInSubtitle =>
      'Enter your email and we\'ll send you a 6-digit code.';

  @override
  String get email => 'Email';

  @override
  String get phone => 'Phone';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get phoneHint => '+8801… or 01XXXXXXXXX';

  @override
  String get sendCode => 'Send code';

  @override
  String codeSentTo(String destination) {
    return 'We sent a 6-digit code to $destination';
  }

  @override
  String get enterCode => 'Enter code';

  @override
  String get verify => 'Verify';

  @override
  String get resendCode => 'Resend code';

  @override
  String resendIn(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get changeDestination => 'Change';

  @override
  String get invalidEmail => 'Enter a valid email';

  @override
  String get invalidPhone => 'Enter a valid phone number';

  @override
  String get invalidCode => 'Enter the 6-digit code';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get or => 'or';

  @override
  String get signOut => 'Sign out';

  @override
  String get welcomeTitle => 'Welcome to Daily Vedic Life';

  @override
  String get welcomeBody =>
      'Daily upasona, pranayam, scripture and panjika in one place.';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get chooseRegion => 'Your region';

  @override
  String get regionHelp => 'Panjika times and festivals follow your region.';

  @override
  String get notificationsTitle => 'Reminders';

  @override
  String get notificationsBody =>
      'Allow notifications so we can remind you of upasona times and festivals.';

  @override
  String get allowNotifications => 'Allow';

  @override
  String get notNow => 'Not now';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get getStarted => 'Get started';

  @override
  String get notificationsAllowed => 'Notifications are on';

  @override
  String get notificationsDenied =>
      'Notifications are off — you can turn them on in Settings';

  @override
  String get inbox => 'Inbox';

  @override
  String get inboxEmpty => 'No messages yet';

  @override
  String get signInPrompt => 'Sign in to see this';

  @override
  String get profile => 'Profile';

  @override
  String get name => 'Name';

  @override
  String get saved => 'Saved';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountConfirm =>
      'Your account and all its data will be permanently deleted. Are you sure?';

  @override
  String get delete => 'Delete';

  @override
  String get syncNow => 'Sync now';

  @override
  String lastSynced(String time) {
    return 'Last synced $time';
  }

  @override
  String get neverSynced => 'Not synced yet';

  @override
  String get notifications => 'Notifications';

  @override
  String get openSettings => 'Open settings';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get loadMore => 'Load more';

  @override
  String get about => 'About';

  @override
  String get sectionCommunity => 'Community';

  @override
  String get sectionAccount => 'Account';

  @override
  String get featUpasona => 'Daily upasona';

  @override
  String get featPranayam => 'Pranayam';

  @override
  String get featAshtanga => 'Ashtanga yoga';

  @override
  String get featMantra => 'Today\'s mantra';

  @override
  String get featSandhya => 'Vedic sandhya';

  @override
  String get featNityakarma => 'Daily mantras';

  @override
  String get nityakarmaSearch => 'Search in Bangla or Banglish';

  @override
  String sandhyaStep(String n, String total) {
    return 'Step $n of $total';
  }

  @override
  String get textSource => 'Source';

  @override
  String get featScripture => 'Scripture';

  @override
  String get featSanskrit => 'Learn Sanskrit';

  @override
  String get featLibrary => 'Library';

  @override
  String get featQuiz => 'Quiz';

  @override
  String get featNames => 'Baby names';

  @override
  String get featKids => 'Kids';

  @override
  String get featChatbot => 'Ask Daily Vedic Life';

  @override
  String get featBhajan => 'Bhajan & kirtan';

  @override
  String get featVideos => 'Videos';

  @override
  String get featPanjika => 'Panjika';

  @override
  String get featTemples => 'Temples';

  @override
  String get featPandits => 'Pandits';

  @override
  String get featEvents => 'Events';

  @override
  String get featDonations => 'Donate';

  @override
  String get featForum => 'Forum';

  @override
  String get unread => 'Unread';

  @override
  String get region => 'Region';

  @override
  String get exactReminders => 'On-time reminders';

  @override
  String get exactRemindersOff =>
      'Allow exact alarms so reminders arrive on the minute';

  @override
  String get exactRemindersOn => 'Upasona reminders arrive on time';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get previous => 'Previous';

  @override
  String get nowPlaying => 'Now playing';

  @override
  String get speed => 'Speed';

  @override
  String get stop => 'Stop';

  @override
  String get trackNext => 'Next';

  @override
  String get upasonaMorning => 'Morning upasona';

  @override
  String get upasonaEvening => 'Evening upasona';

  @override
  String get stateCompleted => 'Done';

  @override
  String get stateSkipped => 'Skipped';

  @override
  String get stateUpcoming => 'Upcoming';

  @override
  String get stateOpen => 'Now';

  @override
  String get stateMissed => 'Missed';

  @override
  String get stateNone => 'Not scheduled';

  @override
  String get stateDisabled => 'Off';

  @override
  String get begin => 'Begin';

  @override
  String get complete => 'Complete';

  @override
  String get skipToday => 'Skip today';

  @override
  String get skipConfirm => 'Skip this upasona today?';

  @override
  String get undo => 'Undo';

  @override
  String get signInToLog => 'Sign in to keep a log';

  @override
  String windowAt(int n, String time) {
    return '$n min from $time';
  }

  @override
  String minutesCount(int n) {
    return '$n min';
  }

  @override
  String get history => 'History';

  @override
  String get currentStreak => 'Current streak';

  @override
  String get longestStreak => 'Longest streak';

  @override
  String get totalSessions => 'Total sessions';

  @override
  String get totalMinutes => 'Total minutes';

  @override
  String get daysPracticed => 'Days practiced';

  @override
  String thisMonthRate(int rate) {
    return '$rate% this month';
  }

  @override
  String get lyrics => 'Stotra';

  @override
  String get transliteration => 'Transliteration';

  @override
  String get meaning => 'Meaning';

  @override
  String get upasonaSettings => 'Upasona settings';

  @override
  String get slotEnabled => 'On';

  @override
  String offsetMinutes(int n) {
    return 'Shift: $n min';
  }

  @override
  String get preReminder => 'Early reminder';

  @override
  String get preReminderHelp => 'A gentle reminder before the alarm';

  @override
  String get reminderDays => 'Days';

  @override
  String get snoozeMinutes => 'Snooze (minutes)';

  @override
  String get missedNudge => 'Nudge me if I miss one';

  @override
  String alarmsScheduled(int n) {
    return '$n reminders set';
  }

  @override
  String get benefitOfDay => 'Benefit of the day';

  @override
  String get alarmBody => 'Time for upasona';

  @override
  String get preAlarmTitle => 'Upasona in 10 minutes';

  @override
  String get elapsed => 'Elapsed';

  @override
  String get legendGreen => 'All done';

  @override
  String get legendYellow => 'Partly';

  @override
  String get legendRed => 'Missed';

  @override
  String get legendSkipped => 'Skipped';

  @override
  String get safetyFirst => 'Safety first';

  @override
  String get acceptSafety =>
      'I have read this and will practise within my limits';

  @override
  String get strongWarning =>
      'This is a strong practice. Avoid it in pregnancy, high blood pressure, heart disease or after recent surgery.';

  @override
  String get levelBeginner => 'Beginner';

  @override
  String get levelIntermediate => 'Intermediate';

  @override
  String get levelAdvanced => 'Advanced';

  @override
  String roundsCount(int n) {
    return '$n rounds';
  }

  @override
  String get phaseInhale => 'Breathe in';

  @override
  String get phaseHoldIn => 'Hold';

  @override
  String get phaseExhale => 'Breathe out';

  @override
  String get phaseHoldOut => 'Hold out';

  @override
  String get phaseStroke => 'Exhale sharply';

  @override
  String get phaseRest => 'Rest';

  @override
  String roundOf(int r, int total) {
    return 'Round $r of $total';
  }

  @override
  String get startSession => 'Start';

  @override
  String get resume => 'Resume';

  @override
  String get finish => 'Finish';

  @override
  String get sessionDone => 'Practice complete';

  @override
  String get sessionSaved => 'Saved — it will sync';

  @override
  String get instructions => 'Instructions';

  @override
  String get benefits => 'Benefits';

  @override
  String get safetyNotes => 'Safety notes';

  @override
  String get contraindications => 'Who should avoid it';

  @override
  String sessionsCount(int n) {
    return '$n sessions';
  }

  @override
  String get signInToSave => 'Sign in to save your practice';

  @override
  String get stopIfDiscomfort =>
      'Stop at once and breathe normally if you feel discomfort.';

  @override
  String get overallStreak => 'Overall streak';

  @override
  String get week => 'Week';

  @override
  String get month => 'Month';

  @override
  String get balance => 'Balance';

  @override
  String get journal => 'Journal';

  @override
  String get journalPrivate => 'Only you can read this; it is stored encrypted';

  @override
  String get newEntry => 'New entry';

  @override
  String get entryTitle => 'Title (optional)';

  @override
  String get entryBody => 'What did you notice today?';

  @override
  String get todayPrompt => 'Today\'s prompt';

  @override
  String get writeAboutIt => 'Write about it';

  @override
  String get startTimer => 'Start timer';

  @override
  String timerMinutes(int n) {
    return '$n min';
  }

  @override
  String get timerSaved => 'Practice added';

  @override
  String get autoFromPranayam => 'Counted from your pranayam sessions';

  @override
  String get reflectedToday => 'I reflected today';

  @override
  String get allLimbs => 'All limbs';

  @override
  String streakDays(int n) {
    return '$n-day streak';
  }

  @override
  String get stopTimer => 'Stop and save';

  @override
  String get previousPeriod => 'Previous period';

  @override
  String get minutesShort => 'min';

  @override
  String get chapters => 'Chapters';

  @override
  String chapterN(int n) {
    return 'Chapter $n';
  }

  @override
  String versesCount(int n) {
    return '$n verses';
  }

  @override
  String get plans => 'Reading plans';

  @override
  String get startPlan => 'Start plan';

  @override
  String dayN(int n) {
    return 'Day $n';
  }

  @override
  String get markDayDone => 'Mark today\'s reading done';

  @override
  String get leavePlan => 'Leave plan';

  @override
  String get continueReading => 'Continue reading';

  @override
  String get bookmarks => 'Bookmarks';

  @override
  String get bookmark => 'Bookmark';

  @override
  String get removeBookmark => 'Remove bookmark';

  @override
  String get note => 'Note';

  @override
  String get addNote => 'Add a note';

  @override
  String get wordMeanings => 'Word meanings';

  @override
  String get commentary => 'Commentary';

  @override
  String get search => 'Search';

  @override
  String get searchHint => 'Search verses or words';

  @override
  String get noResults => 'No results';

  @override
  String planProgress(int p) {
    return '$p% done';
  }

  @override
  String get dayDone => 'Day done';

  @override
  String get myPlans => 'My plans';

  @override
  String get playChapter => 'Play chapter';

  @override
  String readCount(int read, int total) {
    return '$read/$total read';
  }

  @override
  String get wordOfDay => 'Word of the day';

  @override
  String get courses => 'Courses';

  @override
  String lessonsCount(int n) {
    return '$n lessons';
  }

  @override
  String get tests => 'Tests';

  @override
  String get takeTest => 'Take test';

  @override
  String passingScore(int n) {
    return 'Pass mark $n%';
  }

  @override
  String get check => 'Check';

  @override
  String get correctAnswer => 'Correct!';

  @override
  String get wrongAnswer => 'Not quite';

  @override
  String get continueLabel => 'Continue';

  @override
  String get lessonComplete => 'Lesson complete';

  @override
  String xpEarned(int n) {
    return '+$n XP';
  }

  @override
  String get reviewCards => 'Review cards';

  @override
  String dueCount(int n) {
    return '$n due';
  }

  @override
  String get noDue => 'Nothing to review now';

  @override
  String get showAnswer => 'Show answer';

  @override
  String get grade0 => 'Forgot';

  @override
  String get grade3 => 'Hard';

  @override
  String get grade4 => 'Good';

  @override
  String get grade5 => 'Easy';

  @override
  String get certificates => 'Certificates';

  @override
  String get share => 'Share';

  @override
  String get download => 'Download';

  @override
  String verifyAt(String url) {
    return 'Verify at $url';
  }

  @override
  String get testPassed => 'Passed';

  @override
  String get testFailed => 'Not passed yet';

  @override
  String scorePercent(int n) {
    return '$n%';
  }

  @override
  String get record => 'Record';

  @override
  String get stopRecording => 'Stop';

  @override
  String get listenTarget => 'Listen';

  @override
  String get selfGood => 'Sounded right';

  @override
  String get selfClose => 'Close';

  @override
  String get selfPractice => 'Needs practice';

  @override
  String get micDenied => 'Microphone permission is needed to record';

  @override
  String get matchHint => 'Tap an item on the left, then its match';

  @override
  String get startLesson => 'Start lesson';

  @override
  String get howDidItSound => 'How did it sound?';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String get allCategories => 'All';

  @override
  String get downloaded => 'Downloaded';

  @override
  String get downloadOffline => 'Download for offline';

  @override
  String get removeDownload => 'Remove download';

  @override
  String get savedOffline => 'Saved offline';

  @override
  String get readNow => 'Read';

  @override
  String pagesCount(int n) {
    return '$n pages';
  }

  @override
  String pageOf(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String get goToPage => 'Go to page';

  @override
  String get addBookmark => 'Add bookmark';

  @override
  String get bookmarkLabel => 'Label (optional)';

  @override
  String get noBookmarks => 'No bookmarks yet';

  @override
  String get searchInBook => 'Search in book';

  @override
  String get recentlyRead => 'Recently read';

  @override
  String get previousPage => 'Previous page';

  @override
  String get nextPage => 'Next page';

  @override
  String pageN(int n) {
    return 'Page $n';
  }

  @override
  String get tithi => 'Tithi';

  @override
  String get nakshatra => 'Nakshatra';

  @override
  String get sunrise => 'Sunrise';

  @override
  String get sunset => 'Sunset';

  @override
  String get moonrise => 'Moonrise';

  @override
  String get moonset => 'Moonset';

  @override
  String get rahuKaal => 'Rahu kaal';

  @override
  String untilTime(String time) {
    return 'until $time';
  }

  @override
  String get festivalsTitle => 'Festivals';

  @override
  String get upcomingTitle => 'Upcoming';

  @override
  String get follow => 'Follow';

  @override
  String get following => 'Following';

  @override
  String get festivalReminders => 'Festival reminders';

  @override
  String get remindFestivals => 'Remind me about';

  @override
  String get festivalsAll => 'All';

  @override
  String get festivalsFollowed => 'Followed';

  @override
  String get festivalsNone => 'None';

  @override
  String get ekadashi => 'Ekadashi';

  @override
  String get purnima => 'Purnima';

  @override
  String get amavasya => 'Amavasya';

  @override
  String daysBeforeN(int n) {
    return '$n days before';
  }

  @override
  String get onTheDay => 'On the day';

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get reminderToday => 'Today';

  @override
  String reminderInDays(int n) {
    return 'In $n days';
  }

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String nextOn(String date) {
    return 'Next: $date';
  }

  @override
  String get dateNotAnnounced => 'Date not announced';

  @override
  String get noPanjikaDay => 'No panjika for this day';

  @override
  String get localRemindersNote => 'Reminders are scheduled on this device';

  @override
  String get signInToFollow => 'Sign in to follow festivals';

  @override
  String get goToToday => 'Go to today';

  @override
  String get discover => 'Discover';

  @override
  String get favorites => 'Favorites';

  @override
  String get playlists => 'Playlists';

  @override
  String get downloads => 'Downloads';

  @override
  String get popular => 'Popular';

  @override
  String get albums => 'Albums';

  @override
  String get recentlyPlayed => 'Recently played';

  @override
  String get playAll => 'Play all';

  @override
  String get addToFavorites => 'Add to favorites';

  @override
  String get removeFromFavorites => 'Remove from favorites';

  @override
  String get addToPlaylist => 'Add to playlist';

  @override
  String get newPlaylist => 'New playlist';

  @override
  String get renamePlaylist => 'Rename';

  @override
  String get removeFromPlaylist => 'Remove from playlist';

  @override
  String addedToPlaylist(String name) {
    return 'Added to $name';
  }

  @override
  String get trackDetails => 'Details';

  @override
  String get searchBhajans => 'Search bhajans';

  @override
  String tracksN(int n) {
    return '$n tracks';
  }

  @override
  String get signInForPlaylists => 'Sign in for favorites and playlists';

  @override
  String get downloadsUnsupported => 'Offline downloads aren\'t available here';

  @override
  String get moreActions => 'More';

  @override
  String get chatTitle => 'Ask about the scriptures';

  @override
  String get chatIntro =>
      'Answers come only from approved sources, with citations. If the sources do not cover a question, the answer says so.';

  @override
  String get chatPlaceholder => 'Ask a question';

  @override
  String get chatSend => 'Ask';

  @override
  String get chatTraditions => 'Traditions';

  @override
  String get chatSources => 'Sources';

  @override
  String get chatHelpful => 'Helpful';

  @override
  String get chatNotHelpful => 'Not helpful';

  @override
  String get chatFlag => 'Report answer';

  @override
  String get chatFlagReason => 'What is wrong with this answer?';

  @override
  String get chatFlagged => 'Reported. A reviewer will look at it.';

  @override
  String get chatConversations => 'Past conversations';

  @override
  String get chatNew => 'New conversation';

  @override
  String get chatThinking => 'Searching the sources…';

  @override
  String get chatRateLimited =>
      'You have asked many questions in a short time. Try again in a little while.';

  @override
  String get chatStop => 'Stop';

  @override
  String get chatStopped => 'Stopped.';

  @override
  String get chatScope =>
      'Ask about the Gita, Upanishads and other texts in the library. Topics such as astrology, puja procedures or vrata katha are outside this assistant.';

  @override
  String chatCitation(int n) {
    return 'Source $n';
  }

  @override
  String get chatNotFoundHelp =>
      'Try rephrasing, or ask about a specific text or verse.';

  @override
  String get chatPage => 'p.';

  @override
  String get chatNoConversations => 'No conversations yet.';

  @override
  String get chatUntitled => 'Untitled';

  @override
  String get tradGeneral => 'General';

  @override
  String get tradVaishnava => 'Vaishnava';

  @override
  String get tradShaiva => 'Shaiva';

  @override
  String get tradShakta => 'Shakta';

  @override
  String get tradSmarta => 'Smarta';

  @override
  String get tradAdvaita => 'Advaita';

  @override
  String get tradDvaita => 'Dvaita';

  @override
  String get tradVishishtadvaita => 'Vishishtadvaita';

  @override
  String get namesTitle => 'Baby names';

  @override
  String get namesLetter => 'First letter';

  @override
  String get namesGender => 'Gender';

  @override
  String get namesGenderBoy => 'Boy';

  @override
  String get namesGenderGirl => 'Girl';

  @override
  String get namesGenderUnisex => 'Unisex';

  @override
  String get namesNakshatra => 'Nakshatra';

  @override
  String get namesRashi => 'Rashi';

  @override
  String get namesOrigin => 'Origin';

  @override
  String get namesMeaning => 'Meaning';

  @override
  String get namesShareList => 'Share my favorites';

  @override
  String get namesShared => 'Shared list';

  @override
  String get namesSubtitle =>
      'Meaningful names by letter, nakshatra and origin';

  @override
  String get namesSearch => 'Search names or meanings';

  @override
  String get namesScript => 'Script';

  @override
  String namesClear(int n) {
    return 'Clear filters ($n)';
  }

  @override
  String get namesEmpty => 'No names match these filters.';

  @override
  String namesSyllables(String list) {
    return 'Traditional starting sounds: $list';
  }

  @override
  String get namesNoFavorites =>
      'No favorite names yet. Tap the heart on a name.';

  @override
  String get namesListTitle => 'List title';

  @override
  String namesSharedCount(int n, String date) {
    return '$n names · shared $date';
  }

  @override
  String get namesSignInToSave => 'Sign in to save names you like.';

  @override
  String get namesOriginSanskrit => 'Sanskrit';

  @override
  String get namesOriginBengali => 'Bengali';

  @override
  String get namesOriginHindi => 'Hindi';

  @override
  String get namesOriginTamil => 'Tamil';

  @override
  String get namesOriginTelugu => 'Telugu';

  @override
  String get namesOriginMarathi => 'Marathi';

  @override
  String get namesOriginGujarati => 'Gujarati';

  @override
  String get namesOriginOther => 'Other';

  @override
  String get linkCopied => 'Link copied';

  @override
  String get quizTitle => 'Quiz';

  @override
  String get quizDaily => 'Today’s quiz';

  @override
  String get quizTopics => 'Topics';

  @override
  String quizQuestions(int n) {
    return '$n questions';
  }

  @override
  String get quizStart => 'Start quiz';

  @override
  String quizQuestion(int n, int total) {
    return 'Question $n of $total';
  }

  @override
  String get quizFinish => 'See results';

  @override
  String quizResult(int correct, int total) {
    return '$correct of $total correct';
  }

  @override
  String quizXpEarned(int n) {
    return '+$n XP';
  }

  @override
  String get quizHistory => 'History';

  @override
  String get quizLeaderboards => 'Leaderboards';

  @override
  String get quizBadges => 'Badges';

  @override
  String quizTimeLeft(int n) {
    return '${n}s left';
  }

  @override
  String get quizSubtitle => 'Test what you have learned and earn XP';

  @override
  String get quizSignIn => 'Sign in to take quizzes, earn XP and badges.';

  @override
  String get quizNoDaily => 'No daily quiz today.';

  @override
  String get quizDoneToday => 'Done today';

  @override
  String get quizCategories => 'Categories';

  @override
  String get quizNoTopics => 'No quizzes in this category yet.';

  @override
  String quizBest(int n) {
    return 'Best $n%';
  }

  @override
  String get quizDifficultyEasy => 'Easy';

  @override
  String get quizDifficultyMedium => 'Medium';

  @override
  String get quizDifficultyHard => 'Hard';

  @override
  String quizLevel(int n) {
    return 'Level $n';
  }

  @override
  String quizXpTotal(int n) {
    return '$n XP';
  }

  @override
  String quizToNext(int n) {
    return '$n XP to the next level';
  }

  @override
  String quizStreak(int n) {
    return '$n-day streak';
  }

  @override
  String quizLongest(int n) {
    return 'Best: $n days';
  }

  @override
  String quizBadgeCount(int n, int total) {
    return '$n/$total badges';
  }

  @override
  String quizTimed(int n) {
    return '$n min limit';
  }

  @override
  String get quizRules =>
      'Pick one answer per question. You can go back before you finish. XP is earned on your first attempt of each quiz.';

  @override
  String quizAnswered(int n, int total) {
    return '$n/$total answered';
  }

  @override
  String get quizLate => 'Time was up: no XP';

  @override
  String get quizNoXp => 'No XP this time';

  @override
  String get quizNewBadges => 'New badges!';

  @override
  String get quizRetry => 'Try again';

  @override
  String get quizMore => 'More quizzes';

  @override
  String get quizReview => 'Review answers';

  @override
  String quizYourAnswer(String a) {
    return 'Your answer: $a';
  }

  @override
  String quizCorrectAnswer(String a) {
    return 'Correct answer: $a';
  }

  @override
  String get quizSkipped => 'Not answered';

  @override
  String get quizNoHistory => 'No quizzes taken yet.';

  @override
  String get quizNoBadges => 'No badges yet.';

  @override
  String quizEarnedOn(String date) {
    return 'Earned $date';
  }

  @override
  String get quizLocked => 'Not earned yet';

  @override
  String get quizBoardNote =>
      'Leaderboards cover quiz and Sanskrit learning only, never daily practice.';

  @override
  String get quizBoardSource => 'Board';

  @override
  String get quizBoardPeriod => 'Period';

  @override
  String quizYourRank(int rank, int xp) {
    return 'Your rank: #$rank · $xp XP';
  }

  @override
  String get quizNotRanked => 'Earn XP to appear on this board.';

  @override
  String get quizEmptyBoard => 'No one on this board yet.';

  @override
  String get quizPlayer => 'Name';

  @override
  String get leaderboardQuiz => 'Quiz';

  @override
  String get leaderboardSanskrit => 'Sanskrit';

  @override
  String get leaderboardWeek => 'This week';

  @override
  String get leaderboardAll => 'All time';

  @override
  String get leaderboardYou => 'You';

  @override
  String get kidsTitle => 'Kids corner';

  @override
  String get kidsGate => 'Ask a grown-up';

  @override
  String get kidsGateHelp => 'Answer this to continue.';

  @override
  String get kidsPin => 'Parent PIN';

  @override
  String get kidsSetPin => 'Set a parent PIN';

  @override
  String get kidsMoral => 'The lesson';

  @override
  String get kidsQuiz => 'Little quiz';

  @override
  String kidsReadMinutes(int n) {
    return '$n min read';
  }

  @override
  String kidsAge(int min, int max) {
    return 'Ages $min–$max';
  }

  @override
  String get kidsSettings => 'Parent settings';

  @override
  String get kidsChildAge => 'Child’s age';

  @override
  String get kidsDailyLimit => 'Daily limit (minutes)';

  @override
  String get kidsSubtitle => 'Stories of wisdom and courage for children';

  @override
  String get kidsParents => 'For parents';

  @override
  String get kidsAgeFilter => 'Age';

  @override
  String kidsAgeN(int n) {
    return 'Age $n';
  }

  @override
  String get kidsEmpty => 'No stories for this age yet.';

  @override
  String get kidsDone => 'Done';

  @override
  String get kidsContinue => 'Continue';

  @override
  String get kidsListen => 'Listen to the story';

  @override
  String kidsPageOf(int n, int total) {
    return 'Page $n of $total';
  }

  @override
  String kidsScore(int n, int total) {
    return '$n of $total right!';
  }

  @override
  String get kidsMoreStories => 'More stories';

  @override
  String get kidsBackToStory => 'Back to the story';

  @override
  String get kidsCheck => 'Check my answers';

  @override
  String get kidsAnswer => 'Answer';

  @override
  String get kidsWrongAnswer => 'That is not right. Here is a new question.';

  @override
  String kidsWrongPin(int n) {
    return 'Wrong PIN. $n tries left.';
  }

  @override
  String get kidsPinLocked =>
      'Too many wrong PINs. Try again in a few minutes.';

  @override
  String get kidsKidMode => 'Kid mode';

  @override
  String get kidsKidModeHelp =>
      'In kid mode this device shows only the kids corner. Leaving it needs the parental gate.';

  @override
  String get kidsStartKidMode => 'Start kid mode';

  @override
  String get kidsExitKidMode => 'Leave kid mode';

  @override
  String get kidsSignInForSettings =>
      'Sign in to set a PIN, the child’s age and a daily limit.';

  @override
  String get kidsNoLimit => 'No limit';

  @override
  String get kidsPinSet => 'A PIN is set. Only the PIN opens the parent area.';

  @override
  String get kidsPinHelp =>
      'Without a PIN, a grown-up sum opens the parent area.';

  @override
  String get kidsChangePin => 'New PIN';

  @override
  String get kidsPinRule => '4–6 digits';

  @override
  String get kidsRemovePin => 'Remove PIN';

  @override
  String get kidsPinWillClear => 'PIN will be removed when you save';

  @override
  String get kidsRemovePinConfirm =>
      'Remove the parent PIN? The arithmetic question will be used instead.';

  @override
  String kidsTimeLeft(int n) {
    return '$n min left today';
  }

  @override
  String get kidsTimeUp => 'Story time is over for today';

  @override
  String get kidsTimeUpHelp =>
      'Come back tomorrow! A grown-up can change the limit.';

  @override
  String get submit => 'Submit';

  @override
  String get templesTitle => 'Temples';

  @override
  String get templesNearMe => 'Near me';

  @override
  String get templesMap => 'Map';

  @override
  String get templesList => 'List';

  @override
  String get templesArati => 'Arati times';

  @override
  String get templesContact => 'Contact';

  @override
  String get templesDirections => 'Directions';

  @override
  String get templesVerified => 'Verified';

  @override
  String get templesSubmit => 'Add a temple';

  @override
  String get templesSubmitHelp =>
      'A moderator checks every submission before it appears.';

  @override
  String get templesSubmitted =>
      'Thank you. Your submission is waiting for review.';

  @override
  String get templesAddress => 'Address';

  @override
  String get templesCity => 'City';

  @override
  String get templesCountry => 'Country (2-letter code)';

  @override
  String get templesPickOnMap => 'Tap the map to set the location.';

  @override
  String get templesLocationDenied =>
      'Location is off. Showing all temples instead.';

  @override
  String get templesSubtitle => 'Find temples near you or anywhere';

  @override
  String get templesView => 'View';

  @override
  String get templesSearch => 'Search by name or city';

  @override
  String get templesEmpty => 'No temples found.';

  @override
  String get templesCenterOnMe => 'Center on me';

  @override
  String templesInView(int n) {
    return '$n temples in view';
  }

  @override
  String get templesListInView => 'List the temples in view';

  @override
  String get templesMapFailed =>
      'The map could not load. Use the list instead.';

  @override
  String get templesNearHelp =>
      'Share your location to see temples around you. It is used only for this search.';

  @override
  String get templesUseLocation => 'Use my location';

  @override
  String get templesRadius => 'Within';

  @override
  String templesNoneNear(int n) {
    return 'No temples within $n km.';
  }

  @override
  String get templesUnverified => 'Not yet verified';

  @override
  String get templesSuggestEdit => 'Suggest a correction';

  @override
  String get templesName => 'Temple name';

  @override
  String get templesPhone => 'Phone';

  @override
  String get templesWebsite => 'Website';

  @override
  String get templesAratiName => 'Name (e.g. Sandhya arati)';

  @override
  String get templesAddArati => 'Add arati time';

  @override
  String get templesNote => 'Note for the moderator';

  @override
  String get templesNoLocation => 'No location yet';

  @override
  String get templesMySubmissions => 'My submissions';

  @override
  String get templesStatusPending => 'Pending';

  @override
  String get templesStatusApproved => 'Approved';

  @override
  String get templesStatusRejected => 'Not accepted';

  @override
  String get panditsTitle => 'Pandits';

  @override
  String get panditsBook => 'Request a booking';

  @override
  String get panditsService => 'Service';

  @override
  String get panditsDate => 'Date';

  @override
  String get panditsTime => 'Time';

  @override
  String get panditsMode => 'Mode';

  @override
  String get panditsInPerson => 'In person';

  @override
  String get panditsOnline => 'Online';

  @override
  String get panditsAddress => 'Address';

  @override
  String get panditsNotes => 'Notes';

  @override
  String get panditsPhone => 'Contact phone';

  @override
  String get panditsRequested =>
      'Request sent. You will be notified when the pandit replies.';

  @override
  String get panditsMyBookings => 'My bookings';

  @override
  String get panditsStatusRequested => 'Requested';

  @override
  String get panditsStatusAccepted => 'Accepted';

  @override
  String get panditsStatusDeclined => 'Declined';

  @override
  String get panditsStatusCancelled => 'Cancelled';

  @override
  String get panditsStatusCompleted => 'Completed';

  @override
  String get panditsReview => 'Leave a review';

  @override
  String get panditsRating => 'Rating';

  @override
  String get panditsNoSlots => 'No free times on this day.';

  @override
  String get panditsDashboard => 'My pandit requests';

  @override
  String get panditsAccept => 'Accept';

  @override
  String get panditsDecline => 'Decline';

  @override
  String get panditsComplete => 'Mark completed';

  @override
  String get panditsSubtitle => 'Find and book a pandit';

  @override
  String get panditsSearch => 'Search by name or service';

  @override
  String get panditsEmpty => 'No pandits found.';

  @override
  String get panditsServices => 'Services';

  @override
  String get panditsHours => 'Hours';

  @override
  String panditsMinutes(int n) {
    return '$n min';
  }

  @override
  String get panditsReviews => 'Reviews';

  @override
  String get panditsNoReviews => 'No reviews yet';

  @override
  String get panditsNotAccepting => 'This pandit is not taking bookings now.';

  @override
  String get panditsSignInToBook => 'Sign in to request a booking.';

  @override
  String get panditsNoBookings => 'No bookings yet.';

  @override
  String get panditsCancelConfirm => 'Cancel this booking?';

  @override
  String get panditsComment => 'Comment (optional)';

  @override
  String get panditsReviewed => 'Thanks for your review.';

  @override
  String get panditsAccepting => 'Accepting new bookings';

  @override
  String get donateTitle => 'Donations';

  @override
  String donateRaised(String raised, String goal) {
    return '$raised raised of $goal';
  }

  @override
  String donateDonors(int n) {
    return '$n donors';
  }

  @override
  String get donateAmount => 'Amount';

  @override
  String get donateCurrency => 'Currency';

  @override
  String get donateAnonymous => 'Donate anonymously';

  @override
  String get donateMessage => 'Message';

  @override
  String get donateName => 'Name on receipt';

  @override
  String get donateBeneficiary => 'Beneficiary';

  @override
  String get donateStatusPending =>
      'We got your transaction ID. A moderator will check it against the account statement, and you will be notified when it is confirmed.';

  @override
  String get donateStatusPaid => 'Thank you. Your donation was received.';

  @override
  String get donateStatusFailed => 'This donation could not be confirmed.';

  @override
  String get donateStatusCancelled => 'The payment was cancelled.';

  @override
  String get donateReceipt => 'Download receipt';

  @override
  String get donateMine => 'My donations';

  @override
  String get donateSubtitle => 'Give to temples and seva projects';

  @override
  String get donateEmpty => 'No open campaigns right now.';

  @override
  String donateEndsOn(String date) {
    return 'Ends on $date';
  }

  @override
  String get donateClosed => 'This campaign is closed.';

  @override
  String get donateRecent => 'Recent donors';

  @override
  String get donateAnonymousDonor => 'Anonymous donor';

  @override
  String get donateCustom => 'Other amount';

  @override
  String donateMinimum(String amount) {
    return 'Minimum $amount';
  }

  @override
  String get donateEmail => 'Email';

  @override
  String get donateGuestHelp =>
      'Give an email or phone so we can send the receipt.';

  @override
  String get donateCheck => 'Check again';

  @override
  String get donateNoDonations => 'No donations yet.';

  @override
  String get donateStatusRefunded => 'This donation was refunded.';

  @override
  String get donateStatePending => 'Being checked';

  @override
  String get donateStateSucceeded => 'Received';

  @override
  String get donateStateFailed => 'Not confirmed';

  @override
  String get donateStateCancelled => 'Cancelled';

  @override
  String get donateStateRefunded => 'Refunded';

  @override
  String get eventsTitle => 'Events';

  @override
  String get eventsGoing => 'Going';

  @override
  String get eventsInterested => 'Interested';

  @override
  String get eventsNotGoing => 'Not going';

  @override
  String eventsSeatsLeft(int n) {
    return '$n seats left';
  }

  @override
  String get eventsFull => 'Full: you will join the waitlist';

  @override
  String get eventsCalendar => 'Add to calendar';

  @override
  String get eventsOnline => 'Join online';

  @override
  String get eventsCancelled => 'Cancelled';

  @override
  String get eventsMine => 'My events';

  @override
  String get eventsGuests => 'Guests';

  @override
  String get eventsSubtitle => 'Satsang, kirtan and festivals';

  @override
  String get eventsEmpty => 'No upcoming events.';

  @override
  String get eventsKindLabel => 'Type';

  @override
  String get eventsKindSatsang => 'Satsang';

  @override
  String get eventsKindKirtan => 'Kirtan';

  @override
  String get eventsKindFestival => 'Festival';

  @override
  String get eventsKindClass => 'Class';

  @override
  String get eventsKindSeva => 'Seva';

  @override
  String get eventsKindRetreat => 'Retreat';

  @override
  String get eventsKindOther => 'Other';

  @override
  String get eventsOnlineEvent => 'Online';

  @override
  String eventsGoingCount(int n) {
    return '$n going';
  }

  @override
  String eventsInterestedCount(int n) {
    return '$n interested';
  }

  @override
  String get eventsFullShort => 'Full';

  @override
  String get eventsWhen => 'When';

  @override
  String get eventsWhere => 'Where';

  @override
  String get eventsOrganizer => 'Organizer';

  @override
  String get eventsRsvp => 'Will you attend?';

  @override
  String get eventsOnWaitlist => 'You are on the waitlist.';

  @override
  String get eventsReminder => 'Reminder';

  @override
  String eventsReminderMinutes(int n) {
    return '$n minutes before';
  }

  @override
  String eventsReminderHours(int n) {
    return '$n hours before';
  }

  @override
  String get eventsReminderDay => '1 day before';

  @override
  String get eventsSignInToRsvp => 'Sign in to RSVP.';

  @override
  String get eventsEnded => 'This event has ended.';

  @override
  String get eventsNoMine => 'You have not responded to any events.';

  @override
  String get forumTitle => 'Community forum';

  @override
  String get forumNewPost => 'Ask the community';

  @override
  String get forumPostTitle => 'Title';

  @override
  String get forumPostBody => 'Details';

  @override
  String get forumCategory => 'Category';

  @override
  String get forumTags => 'Tags (comma separated)';

  @override
  String forumAnswers(int n) {
    return '$n answers';
  }

  @override
  String get forumAnswer => 'Your answer';

  @override
  String get forumPostAnswer => 'Post answer';

  @override
  String get forumAccept => 'Accept answer';

  @override
  String get forumAccepted => 'Accepted answer';

  @override
  String get forumReport => 'Report';

  @override
  String get forumReportReason => 'Reason';

  @override
  String get forumReported => 'Reported. Thank you.';

  @override
  String get forumHeld => 'Your post is waiting for a moderator.';

  @override
  String get forumSortActive => 'Active';

  @override
  String get forumSortNew => 'New';

  @override
  String get forumSortTop => 'Top';

  @override
  String get forumSortUnanswered => 'Unanswered';

  @override
  String get forumReasonSpam => 'Spam';

  @override
  String get forumReasonHate => 'Hate';

  @override
  String get forumReasonHarassment => 'Harassment';

  @override
  String get forumReasonOffTopic => 'Off topic';

  @override
  String get forumReasonMisinformation => 'Misinformation';

  @override
  String get forumReasonOther => 'Other';

  @override
  String get forumLocked => 'This thread is locked.';

  @override
  String get forumSubtitle => 'Ask questions and share experience';

  @override
  String get forumSearch => 'Search discussions';

  @override
  String get forumSortLabel => 'Sort';

  @override
  String get forumEmpty => 'No discussions here yet.';

  @override
  String get forumGuidelines => 'Be respectful. Do not share personal details.';

  @override
  String get forumUpvote => 'Upvote';

  @override
  String get forumDownvote => 'Downvote';

  @override
  String forumScore(int n) {
    return 'Score $n';
  }

  @override
  String get forumEdited => 'edited';

  @override
  String get forumDeleteConfirm => 'Delete this?';

  @override
  String get forumNoAnswers => 'No answers yet. Be the first to answer.';

  @override
  String get forumPending => 'Waiting for review';

  @override
  String get forumSignInToAnswer => 'Sign in to answer.';

  @override
  String get videosTitle => 'Videos';

  @override
  String get videosSubtitle => 'Discourses, guided practice and bhajans';

  @override
  String get videosSearch => 'Search videos';

  @override
  String get videosCategory => 'Category';

  @override
  String get videosEmpty => 'No videos found.';

  @override
  String get videosRelated => 'Related videos';

  @override
  String get videosWatchExternal => 'Watch the video';

  @override
  String get videosUnavailable => 'This video cannot be played right now.';

  @override
  String get videosNoFavorites => 'No favorite videos yet.';

  @override
  String get videosCatDiscourse => 'Discourse';

  @override
  String get videosCatGuidedPractice => 'Guided practice';

  @override
  String get videosCatPranayam => 'Pranayam';

  @override
  String get videosCatYoga => 'Yoga';

  @override
  String get videosCatScripture => 'Scripture';

  @override
  String get videosCatSanskrit => 'Sanskrit';

  @override
  String get videosCatBhajan => 'Bhajan';

  @override
  String get videosCatFestival => 'Festival';

  @override
  String get videosCatKids => 'Kids';

  @override
  String get videosCatOther => 'Other';

  @override
  String get upasonaStatusTitle => 'Today\'s upasona';

  @override
  String statusStartsIn(String slot) {
    return '$slot starts in';
  }

  @override
  String statusEndsIn(String slot) {
    return '$slot is open · ends in';
  }

  @override
  String get statusAllDone => 'Today\'s upasona is complete 🙏';

  @override
  String get statusDayOver => 'Today\'s upasona time is over';

  @override
  String get statusNoSchedule => 'No upasona scheduled today';

  @override
  String statusNextAt(String slot, String time) {
    return 'Next: $slot, $time';
  }

  @override
  String statusDoneCount(int done, int total) {
    return '$done/$total done';
  }

  @override
  String get statusDone => 'Done';

  @override
  String get statusPending => 'Pending';

  @override
  String hoursMinutes(int h, int m) {
    return '$h h $m min';
  }

  @override
  String get widgetStartsIn => 'Starts in';

  @override
  String get widgetEndsIn => 'Ends in';

  @override
  String get alarmSound => 'Alarm sound';

  @override
  String get soundConch => 'Conch';

  @override
  String get soundBell => 'Bell';

  @override
  String get soundTempleBell => 'Temple bell';

  @override
  String get soundFlute => 'Flute';

  @override
  String get soundOm => 'Om';

  @override
  String get soundDefault => 'Phone default';

  @override
  String get alarmHelpTitle => 'Alarm reliability';

  @override
  String get alarmHelpSubtitle => 'Phone settings and limits';

  @override
  String get alarmHelpIntro =>
      'Upasona alarms are set on this phone, so they ring without internet. With the settings below in place they ring on time.';

  @override
  String get alarmHelpChecks => 'On this phone';

  @override
  String get alarmFullScreen => 'Full-screen alarm on the lock screen';

  @override
  String get alarmFullScreenHelp =>
      'Android 14 and later may ask you to allow this separately';

  @override
  String get batteryTitle => 'Battery optimization';

  @override
  String get batteryExempt => 'Daily Vedic Life is not restricted';

  @override
  String get batteryRestricted =>
      'The phone may delay alarms; set it to \"Unrestricted\"';

  @override
  String get batteryStepsTitle => 'How to change the battery setting';

  @override
  String get batteryStepGeneric =>
      'Settings → Apps → Daily Vedic Life → Battery → \"Unrestricted\" or \"Don\'t optimize\"';

  @override
  String get batteryStepSamsung =>
      'Samsung: Battery → add Daily Vedic Life to \"Never sleeping apps\"';

  @override
  String get batteryStepXiaomi =>
      'Xiaomi/Redmi/POCO: turn on \"Autostart\" and set Battery saver to \"No restrictions\"';

  @override
  String get batteryStepOppo =>
      'Oppo/Vivo/Realme: turn on \"Allow background activity\" and \"Auto launch\"';

  @override
  String get batteryStepHuawei =>
      'Huawei/Honor: App launch → Daily Vedic Life → \"Manage manually\", keep all on';

  @override
  String get alarmLimitsTitle => 'What this platform cannot do';

  @override
  String get androidLimitExact =>
      'Without \"exact reminders\" an alarm can ring a few minutes late';

  @override
  String get androidLimitForceStop =>
      'After \"Force stop\" in settings, alarms stay off until you open the app again';

  @override
  String get androidLimitReboot =>
      'Alarms are set again by themselves after a restart';

  @override
  String get iosLimitSound =>
      'On iPhone an alarm is a notification: its sound plays once, for up to 30 seconds';

  @override
  String get iosLimitSilent =>
      'With the silent switch on there is no sound, only the banner';

  @override
  String get iosLimitFocus =>
      'Allow \"Time Sensitive\" notifications in Focus / Do Not Disturb so alarms still show';

  @override
  String get iosLimitPending =>
      'iOS keeps a limited number of pending alarms, so the app sets one week ahead; open it at least once a week';

  @override
  String get iosLimitBackup =>
      'With internet, a push notification from the server also arrives as a backup';

  @override
  String get textSize => 'Text size';

  @override
  String get textSizeSmall => 'Small';

  @override
  String get textSizeNormal => 'Normal';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get textSizeXl => 'Larger';

  @override
  String get textSizePreview => 'Sample text at the chosen size';

  @override
  String get notificationPrefs => 'Notification preferences';

  @override
  String get notificationPrefsSubtitle => 'Topics, quiet hours and daily limit';

  @override
  String get privacy => 'Privacy';

  @override
  String get analyticsConsent => 'Share usage data to improve the app';

  @override
  String get analyticsConsentHelp =>
      'No name or practice details; you can turn it off any time';

  @override
  String get pushEnabled => 'Push notifications';

  @override
  String get emailEnabled => 'Email';

  @override
  String get notifCategories => 'Topics';

  @override
  String get catUpasona => 'Upasona reminders';

  @override
  String get catPreReminder => '10-minute pre-reminder';

  @override
  String get catMissedNudge => 'Gentle nudge when missed';

  @override
  String get catDailyMantra => 'Daily mantra';

  @override
  String get catStudy => 'Study reminders';

  @override
  String get catSanskrit => 'Sanskrit';

  @override
  String get catQuiz => 'Quiz';

  @override
  String get catFestival => 'Festivals and panjika';

  @override
  String get catCommunity => 'Community';

  @override
  String get catPandit => 'Pandit bookings';

  @override
  String get catDonation => 'Donations';

  @override
  String get catCampaign => 'Announcements';

  @override
  String get quietHours => 'Quiet hours';

  @override
  String get quietHoursHelp =>
      'No pushes during this time (upasona alarms on the phone still ring)';

  @override
  String get quietStart => 'Starts';

  @override
  String get quietEnd => 'Ends';

  @override
  String get deliveryWindows => 'Delivery windows';

  @override
  String get deliveryWindowsHelp => 'Leave empty for any time';

  @override
  String get addWindow => 'Add a window';

  @override
  String get scheduledPushes => 'Timed notifications';

  @override
  String get dailyMantraTime => 'Daily mantra time';

  @override
  String get studyReminderTime => 'Study reminder time';

  @override
  String maxPerDay(int n) {
    return 'At most $n a day';
  }

  @override
  String get notSet => 'Not set';

  @override
  String get clear => 'Clear';

  @override
  String get refresh => 'Refresh';

  @override
  String get exportTitle => 'My data';

  @override
  String get exportHelp =>
      'We prepare a copy of all your personal data; download it here when ready';

  @override
  String get exportRequest => 'Request a copy';

  @override
  String get exportRequested => 'Requested; refresh in a little while';

  @override
  String get exportPending => 'Being prepared';

  @override
  String get exportReady => 'Ready';

  @override
  String get exportFailed => 'Failed, try again';

  @override
  String get exportDownload => 'Download';

  @override
  String get sleepTimer => 'Sleep timer';

  @override
  String get sleepEndOfTrack => 'End of this track';

  @override
  String sleepUntil(String time) {
    return 'Stops at $time';
  }

  @override
  String get sleepOff => 'Turn off timer';

  @override
  String get nightMode => 'Night mode';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get readAloud => 'Read aloud';

  @override
  String get stopReading => 'Stop reading';

  @override
  String get featMembership => 'Membership';

  @override
  String get memberSubtitle =>
      'Join the organisation and pay your monthly dues';

  @override
  String get memberSignIn => 'Sign in to apply for membership or pay dues';

  @override
  String get memberApply => 'Apply for membership';

  @override
  String get memberApplyIntro =>
      'Choose a membership type. The committee reviews each application and you are notified.';

  @override
  String get memberClosed => 'Membership applications are closed right now.';

  @override
  String get memberType => 'Membership type';

  @override
  String memberPerMonth(String amount) {
    return '$amount a month';
  }

  @override
  String get memberNoDues => 'No monthly dues';

  @override
  String get memberFullName => 'Full name';

  @override
  String get memberPhone => 'Phone';

  @override
  String get memberAddress => 'Address';

  @override
  String get memberNote => 'Message to the committee';

  @override
  String get memberSubmit => 'Send application';

  @override
  String get memberApplied =>
      'Application sent. You will be notified when it is reviewed.';

  @override
  String get memberPending => 'Your application is being reviewed.';

  @override
  String get memberWithdraw => 'Withdraw application';

  @override
  String get memberRejected => 'Your application was not accepted.';

  @override
  String get memberApplyAgain => 'Apply again';

  @override
  String get memberSuspended => 'Your membership is suspended.';

  @override
  String get memberCancelled => 'Your membership has ended.';

  @override
  String memberNo(String no) {
    return 'Member no. $no';
  }

  @override
  String memberSince(String date) {
    return 'Member since $date';
  }

  @override
  String get memberCard => 'Membership card';

  @override
  String get memberStatusPending => 'Under review';

  @override
  String get memberStatusActive => 'Active';

  @override
  String get memberStatusRejected => 'Not accepted';

  @override
  String get memberStatusSuspended => 'Suspended';

  @override
  String get memberStatusCancelled => 'Ended';

  @override
  String get memberOwed => 'Dues owed';

  @override
  String memberOwedMonths(int n) {
    return '$n months';
  }

  @override
  String get memberAllPaid => 'All dues paid';

  @override
  String memberPaidThrough(String month) {
    return 'Paid through $month';
  }

  @override
  String memberAwaiting(String amount) {
    return 'Awaiting verification: $amount';
  }

  @override
  String get memberPay => 'Pay dues';

  @override
  String get memberDues => 'Monthly dues';

  @override
  String get memberPayments => 'Payments';

  @override
  String get memberReceipt => 'Receipt';

  @override
  String memberMonthlyFee(String amount) {
    return 'Monthly dues: $amount';
  }

  @override
  String memberDueBy(int day) {
    return 'Due by day $day of each month';
  }

  @override
  String get dueDue => 'Due';

  @override
  String get duePaid => 'Paid';

  @override
  String get dueWaived => 'Waived';

  @override
  String get payStatusSubmitted => 'Awaiting verification';

  @override
  String get payStatusVerified => 'Verified';

  @override
  String get payStatusRejected => 'Not matched';

  @override
  String get payTitle => 'Pay dues';

  @override
  String get paySteps =>
      'Send the money to one of these accounts, then enter the transaction ID below. The committee checks it and sends you a receipt.';

  @override
  String get payWhere => 'Where to pay';

  @override
  String get payWhereNone => 'Ask the committee where to send your dues.';

  @override
  String get payCopy => 'Copy number';

  @override
  String get payCopied => 'Copied';

  @override
  String get payMonths => 'Months you are paying for';

  @override
  String get payAhead => 'in advance';

  @override
  String get payNothing => 'Nothing to pay right now.';

  @override
  String get payAmount => 'Amount paid';

  @override
  String payExpected(String amount) {
    return 'The months you chose add up to $amount';
  }

  @override
  String get payMethod => 'Paid with';

  @override
  String get payTrx => 'Transaction ID';

  @override
  String get payTrxHelp => 'From the confirmation SMS or app, e.g. 9AB3CD4EF5';

  @override
  String get payTrxInvalid =>
      'Enter a valid transaction ID (4 or more letters/digits)';

  @override
  String get payPayer => 'Paid from (your number or account)';

  @override
  String get payPaidOn => 'Date paid';

  @override
  String get payNote => 'Note (optional)';

  @override
  String get paySubmit => 'Submit payment';

  @override
  String get paySent =>
      'Thank you. The committee will verify your payment and send you a receipt.';

  @override
  String get payOnly => 'Only members can pay dues.';

  @override
  String get appealRecent => 'Appeals';

  @override
  String get appealTitle => 'Donation appeal';

  @override
  String appealSuggested(String amount) {
    return 'Suggested: $amount';
  }

  @override
  String appealDeadline(String date) {
    return 'Please give by $date';
  }

  @override
  String get appealGive => 'Give now';

  @override
  String get appealNoCampaign => 'Contact the committee to give.';

  @override
  String get catDonationAppeal => 'Donation appeals';

  @override
  String get catMembership => 'Membership and dues';

  @override
  String get sectionManage => 'Manage';

  @override
  String get messagePeople => 'Message people';

  @override
  String get messageLog => 'Message log';

  @override
  String get aboutOrganisation => 'About us';

  @override
  String get noWhatsAppNumber => 'This number can\'t be used on WhatsApp';

  @override
  String get couldNotOpenSms => 'Couldn\'t open the SMS app';

  @override
  String get couldNotOpenWhatsApp => 'Couldn\'t open WhatsApp';

  @override
  String get couldNotOpenLink => 'Couldn\'t open this';

  @override
  String get audienceMembers => 'Members';

  @override
  String get audienceOwing => 'Dues owed';

  @override
  String get audiencePending => 'Waiting for approval';

  @override
  String get audienceStaff => 'Staff';

  @override
  String get audienceAll => 'Everyone';

  @override
  String get messagingHowItWorks =>
      'Tap a person: your phone\'s SMS app or WhatsApp opens with their number and the message typed in. You press send.';

  @override
  String get messageTo => 'Send to';

  @override
  String get searchPeople => 'Name, phone or member no.';

  @override
  String get messagingOff => 'Messaging is turned off for this organisation.';

  @override
  String get channelSms => 'SMS';

  @override
  String get channelWhatsApp => 'WhatsApp';

  @override
  String get messageTemplate => 'Template';

  @override
  String get messageText => 'Message';

  @override
  String unknownPlaceholders(String list) {
    return 'Not filled in: $list';
  }

  @override
  String signatureAdded(String signature) {
    return 'Added at the end: $signature';
  }

  @override
  String groupSms(int count) {
    return 'One SMS to all ($count)';
  }

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
      zero: 'No one',
    );
    return '$_temp0';
  }

  @override
  String openedCount(int count) {
    return '$count opened';
  }

  @override
  String get noPeopleWithPhone => 'No one here has a phone number saved';

  @override
  String owes(String amount) {
    return 'owes $amount';
  }

  @override
  String get sendSms => 'Send SMS';

  @override
  String get sendWhatsApp => 'Send on WhatsApp';

  @override
  String get noMessagesYet => 'No messages yet';

  @override
  String sentBy(String name) {
    return 'by $name';
  }

  @override
  String get switchOrganisation => 'Switch organisation';

  @override
  String get switchOrganisationText =>
      'You will be signed out and this organisation\'s data removed from this phone.';

  @override
  String orgPausedTitle(String name) {
    return '$name is paused';
  }

  @override
  String get orgPausedText =>
      'This organisation\'s app is not available right now. Please contact them.';

  @override
  String get orgNotFoundTitle => 'Organisation not found';

  @override
  String get orgNotFoundText => 'Check the code with your organisation.';

  @override
  String get openMap => 'Open map';

  @override
  String get organisationCode => 'Organisation code';

  @override
  String get contactUs => 'Contact';

  @override
  String get orgCodeInvalid =>
      'Codes use small letters, digits and dashes (at least 3)';

  @override
  String get joinOrganisationTitle => 'Your organisation';

  @override
  String get joinOrganisationText =>
      'Enter the code your temple or organisation gave you.';

  @override
  String get findOrganisation => 'Or find it';

  @override
  String get searchByName => 'Search by name';

  @override
  String get noOrganisationsFound => 'No organisations found';

  @override
  String get donateNoAccounts =>
      'This organisation has not added an account to donate to yet.';

  @override
  String get donateSteps =>
      'Send the amount to one of these accounts, then enter the transaction ID below. A moderator checks it and sends your receipt.';

  @override
  String get donateSend => 'Send details';

  @override
  String donateReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get donateAgain => 'Send again';

  @override
  String get reviewPayments => 'Payments to review';

  @override
  String get reviewDues => 'Membership dues';

  @override
  String get reviewNone => 'Nothing is waiting to be checked.';

  @override
  String get reviewHint =>
      'Find the transaction ID in your bKash, Nagad or bank statement before marking it received.';

  @override
  String get reviewVerify => 'Mark received';

  @override
  String get reviewReject => 'Reject';

  @override
  String get reviewAmountReceived => 'Amount received';

  @override
  String get reviewReason => 'Reason (they will see it)';

  @override
  String get reviewVerified => 'Marked received; a receipt was sent';

  @override
  String get reviewRejected => 'Rejected; they were told why';

  @override
  String get navChat => 'Ask';

  @override
  String get greetMorning => 'Good morning';

  @override
  String get greetDay => 'Good afternoon';

  @override
  String get greetEvening => 'Good evening';

  @override
  String get greetNight => 'Good night';

  @override
  String get dailyBlessings =>
      'Tamaso mā jyotir gamaya — lead me from darkness to light|Sarve bhavantu sukhinaḥ — may all be happy|Yogaḥ karmasu kauśalam — yoga is skill in action|Asato mā sad gamaya — lead me from the unreal to the real|Īśāvāsyam idaṁ sarvam — all this is pervaded by the Lord|Satyam eva jayate — truth alone triumphs|Ekaṁ sat viprā bahudhā vadanti — truth is one, the wise call it by many names|Uttiṣṭhata jāgrata — arise, awake, and stop not till the goal is reached|Mṛtyor mā amṛtaṁ gamaya — lead me from death to immortality';

  @override
  String get openingBlessing => 'Sarve bhavantu sukhinaḥ\nMay all be happy';

  @override
  String get recordTitle => 'Practice record';

  @override
  String get recordUpasona => 'Upasona, last 20 weeks';

  @override
  String get recordAshtanga => 'Ashtanga yoga, last 20 weeks';

  @override
  String get recordSignIn => 'Sign in to keep a record of your practice';

  @override
  String get recordBoth => 'Both sessions';

  @override
  String get recordOne => 'One session';

  @override
  String get recordNone => 'Missed';

  @override
  String get recordToday => 'Not yet today';

  @override
  String recordSummary(int streak, int full) {
    return 'Streak: $streak days · $full full days';
  }

  @override
  String recordLimbs(int n, int total) {
    return '$n of $total limbs';
  }

  @override
  String recordFullDay(int n) {
    return '$n limbs';
  }

  @override
  String get recordSomeLimbs => 'Some limbs';

  @override
  String get todaySessions => 'Today\'s sessions';

  @override
  String get chatSuggestions =>
      'What is the meaning of Om?|Why do we do sandhya at dawn and dusk?|What does the Gita say about duty?|How do I begin meditation?';

  @override
  String get alarmWhen => 'When to ring';

  @override
  String get alarmAtTime => 'At the time';

  @override
  String alarmBefore(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return '$nString min before';
  }

  @override
  String alarmAfter(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return '$nString min after';
  }

  @override
  String get preReminderLead => 'Remind me';

  @override
  String get toneHelp => 'Tones from your organisation download to the phone';

  @override
  String get tonePreview => 'Play';

  @override
  String get toneUnsupported =>
      'This phone cannot ring this tone (Android 10 or newer is needed; iPhones need WAV). Pick another.';

  @override
  String get toneDownloadFailed =>
      'Could not download the tone. Check the connection and try again.';

  @override
  String get catNightMantra => 'Bedtime mantra (night)';

  @override
  String get catSadhay => 'Sadhay reminders';

  @override
  String get catOnusthan => 'Programmes and invitations';

  @override
  String get nightMantraTime => 'Bedtime mantra time';

  @override
  String get nightMantra => 'Bedtime mantra';

  @override
  String get morningMantra => 'Morning mantra';

  @override
  String get mantraMeaning => 'Meaning';

  @override
  String get trackerTitle => 'Daily conduct';

  @override
  String get trackerSubtitle =>
      'Tick each day\'s practice and watch your month take shape';

  @override
  String trackerTodayProgress(int done, int total) {
    return '$done of $total done today';
  }

  @override
  String trackerMonthPercent(int percent) {
    return '$percent% this month';
  }

  @override
  String trackerStreak(int n) {
    return '$n-day streak';
  }

  @override
  String trackerFullDays(int n) {
    return '$n full days';
  }

  @override
  String trackerLongest(int n) {
    return 'Best streak $n days';
  }

  @override
  String get trackerFillToday => 'Fill in today';

  @override
  String get trackerSignIn => 'Sign in to keep your daily conduct record';

  @override
  String get trackerMonth => 'This month';

  @override
  String get trackerToday => 'Today\'s list';

  @override
  String get trackerEmpty => 'No practices have been added yet';

  @override
  String get trackerAllDone => 'Wonderful — everything done today';

  @override
  String get trackerLast7 => 'Last 7 days';

  @override
  String get trackerByPractice => 'By practice';

  @override
  String trackerDaysOf(int n, int total) {
    return '$n of $total days';
  }

  @override
  String get trackerMorning => 'Morning';

  @override
  String get trackerDay => 'Day';

  @override
  String get trackerEvening => 'Evening and night';

  @override
  String get trackerAnyTime => 'Any time';

  @override
  String get trackerPastOnly =>
      'Only today and the past two months can be filled in';

  @override
  String get premiumTitle => 'Premium';

  @override
  String get premiumHeadline => 'Your complete companion for practice';

  @override
  String get premiumActive => 'Your premium is active';

  @override
  String premiumActiveUntil(String date) {
    return 'Stays on until $date even if dues are unpaid';
  }

  @override
  String get premiumOff => 'Premium is off';

  @override
  String get premiumReasonOverdue =>
      'Premium is paused because dues are overdue. Pay them and it turns back on.';

  @override
  String get premiumReasonNotMember =>
      'Become a member and pay the monthly dues to get premium.';

  @override
  String get premiumReasonInactive =>
      'Your membership isn\'t active right now.';

  @override
  String get premiumFree => 'Premium is included with your membership';

  @override
  String get premiumStaff => 'Everything is open to you as staff';

  @override
  String get premiumBenefits => 'What premium includes';

  @override
  String get premiumPackages => 'Choose a package';

  @override
  String premiumMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get premiumHowTo =>
      'Send the money by bKash, Nagad, Rocket or bank and enter the transaction ID. Premium turns on as soon as an admin verifies it.';

  @override
  String get premiumBecomeMember => 'Become a member';

  @override
  String get premiumPay => 'Pay dues to activate';

  @override
  String get premiumPayMore => 'Pay ahead';

  @override
  String get premiumLockedTitle => 'This is a premium feature';

  @override
  String get premiumLockedBody =>
      'It\'s for members whose monthly dues are paid. Pay your dues to open every premium feature.';

  @override
  String get premiumLockedSignIn => 'Sign in to open premium features';

  @override
  String get premiumSee => 'See premium';

  @override
  String premiumGrace(int days) {
    return 'Premium stays on for $days days after the due day.';
  }

  @override
  String premiumDaysLeft(int n) {
    return '$n days of premium left — pay your dues';
  }

  @override
  String get premiumBadge => 'PRO';

  @override
  String get eventsKindSadhay => 'Sadhay';

  @override
  String get eventsKindOnusthan => 'Programme';

  @override
  String get eventsWeekly => 'Every week';

  @override
  String get eventsMonthly => 'Every month';

  @override
  String get eventsTimeline => 'Programme schedule';

  @override
  String get eventsUpdates => 'Updates';

  @override
  String get eventsInvited => 'You\'re invited';

  @override
  String get eventsAccept => 'I\'ll attend';

  @override
  String get eventsDecline => 'Can\'t attend';

  @override
  String get eventsDeclined => 'You said you can\'t attend';

  @override
  String get eventsAccepted => 'You\'re attending';

  @override
  String get eventsContribution => 'Contribution';

  @override
  String eventsContributionDue(String amount) {
    return 'Your contribution: $amount';
  }

  @override
  String get eventsContributionPay => 'Pay contribution';

  @override
  String get eventsContributionSubmitted => 'Your payment is being checked';

  @override
  String get eventsContributionConfirmed => 'Contribution received — thank you';

  @override
  String eventsContributionRejected(String reason) {
    return 'Payment not accepted: $reason. Please send it again.';
  }

  @override
  String get eventsContributionWaived => 'Your contribution was waived';

  @override
  String get eventsStartsIn => 'Starts in';

  @override
  String get eventsNowOn => 'Happening now';

  @override
  String get countdownDays => 'days';

  @override
  String get countdownHours => 'hours';

  @override
  String get countdownMinutes => 'min';

  @override
  String get homeInvites => 'Your invitations';

  @override
  String get homeUpcoming => 'Coming up';

  @override
  String get homeQuickAccess => 'Quick access';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get featHindi => 'Hindi lessons';

  @override
  String get featSadhayClass => 'Sadhay classes';

  @override
  String get sadhayClassSubtitle => 'Recordings of the weekly sadhay class';

  @override
  String get panditServiceArea => 'Service area';

  @override
  String get panditRequirements => 'What to arrange';

  @override
  String get panditAwayDates => 'Not available on';

  @override
  String get panditAwayOnDate => 'The purohit isn\'t available on this day';

  @override
  String get divisionHelp =>
      'You\'ll get reminders for the sadhay in your division';

  @override
  String get navSangathan => 'Songothon';

  @override
  String get sangathanSubtitle =>
      'Membership, dues, events and seva in one place';

  @override
  String get sangathanManage => 'Songothon management';

  @override
  String get sangathanMine => 'My membership';

  @override
  String get sangathanJoin => 'Become a member';

  @override
  String get sangathanJoinHint =>
      'Apply for membership to take part in the work.';

  @override
  String get sangathanOpenMembership => 'View membership';

  @override
  String get sangathanUpcoming => 'Upcoming events';

  @override
  String get sangathanCommittee => 'Office bearers';

  @override
  String get sangathanReadFull => 'Read in full';

  @override
  String get sangathanWebsite => 'Website';

  @override
  String get homePrinciples => 'Our principles, goals and aims';

  @override
  String get homePrinciplesHint => 'Read about them here';

  @override
  String get homeVedavani => 'Daily Vedavani';

  @override
  String get homeReadScripture => 'Read scripture';

  @override
  String get signInReturning =>
      'Already have an account? The code signs you in.';

  @override
  String get signInNewUser =>
      'New here? The same code creates your free account.';

  @override
  String get brandByOrg => 'Daily Vedic Life by Bangladesh Agniveer';

  @override
  String get orgName => 'Bangladesh Agniveer';

  @override
  String get appLogoLabel => 'Daily Vedic Life logo';

  @override
  String get orgLogoLabel => 'Bangladesh Agniveer logo';
}
