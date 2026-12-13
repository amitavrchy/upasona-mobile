// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Upasona';

  @override
  String get navToday => 'Today';

  @override
  String get navPractice => 'Practice';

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
  String get signInTitle => 'Sign in';

  @override
  String get signInSubtitle =>
      'Sign in to keep your practice in sync across devices';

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
  String get continueAsGuest => 'Continue without signing in';

  @override
  String get signOut => 'Sign out';

  @override
  String get welcomeTitle => 'Welcome to Upasona';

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
  String get featChatbot => 'Ask Upasona';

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
  String get preReminderHelp => 'Reminds you 10 minutes before';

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
}
