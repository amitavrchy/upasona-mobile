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
}
