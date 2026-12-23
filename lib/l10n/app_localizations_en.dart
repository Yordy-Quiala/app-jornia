// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Jornia';

  @override
  String get loginTitle => 'Sign in to your account';

  @override
  String get loginSubtitle =>
      'Clock in, request leave and check your documents.';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get forgotPassword => 'Forgot your password?';

  @override
  String get forgotPasswordHelp =>
      'Type your email above and tap again to receive the link.';

  @override
  String get sessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get requiredField => 'This field is required.';

  @override
  String get twoFactorTitle => 'Two-step verification';

  @override
  String get code => '6-digit code';

  @override
  String get verify => 'Verify';

  @override
  String get resendCode => 'Resend the code';

  @override
  String get useOtherAccount => 'Use another account';

  @override
  String testCodeHint(String code) {
    return 'Test code: $code';
  }

  @override
  String hello(String name) {
    return 'Hi, $name';
  }

  @override
  String get logout => 'Sign out';

  @override
  String get logoutConfirm => 'Sign out on this phone?';

  @override
  String get cancel => 'Cancel';

  @override
  String get retry => 'Retry';

  @override
  String get clockOff => 'Not clocked in today';

  @override
  String clockWorking(String time) {
    return 'Working since $time';
  }

  @override
  String clockBreak(String time) {
    return 'On a break since $time';
  }

  @override
  String clockDone(String time) {
    return 'Day finished at $time';
  }

  @override
  String get clockStale =>
      'You have had an open entry for too long. Please contact HR.';

  @override
  String get clockIn => 'Clock in';

  @override
  String get resume => 'Back from break';

  @override
  String get pause => 'Break';

  @override
  String get clockOut => 'Finish day';

  @override
  String get clockOutConfirm => 'Finish today\'s working day?';

  @override
  String get today => 'Today';

  @override
  String get thisWeek => 'This week';

  @override
  String get vacation => 'Vacation';

  @override
  String vacationAvailable(String days) {
    return '$days days available';
  }

  @override
  String get noEmployeeRecord =>
      'Your user has no employee record in this company, so you cannot clock in.';

  @override
  String get pendingTitle => 'To decide';

  @override
  String get pendingLeaves => 'Leave to approve';

  @override
  String get pendingTimeDays => 'Time entries to approve';

  @override
  String get pendingMaterial => 'Material requests';

  @override
  String hoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get appDisabledTitle => 'App access not enabled';

  @override
  String get appDisabled =>
      'Your company has not enabled access from the app. You can still sign in on the web; if you need the app, please contact your company.';
}
