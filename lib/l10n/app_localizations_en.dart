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
}
