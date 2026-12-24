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

  @override
  String get absencesThisMonth => 'Absences this month';

  @override
  String get absent => 'Absent';

  @override
  String get addSegment => 'Add segment';

  @override
  String get approve => 'Approve';

  @override
  String get attachmentHelp => 'PDF, JPG or PNG up to 5 MB';

  @override
  String get attachmentOptional => 'Supporting document (optional)';

  @override
  String get available => 'Available';

  @override
  String get awaitingStock => 'Awaiting stock';

  @override
  String get breaks => 'Breaks';

  @override
  String get calendarCompany => 'Calendar';

  @override
  String get calendarTeam => 'Team';

  @override
  String get cancelLeave => 'Cancel request';

  @override
  String get cancelLeaveConfirm => 'Cancel this leave request?';

  @override
  String get cancelReasonLabel => 'Cancellation reason';

  @override
  String get cancelRequest => 'Cancel request';

  @override
  String get cancelRequestConfirm => 'Cancel this material request?';

  @override
  String get cannotOpenFile =>
      'There is no app on this phone to open this file.';

  @override
  String get changePassword => 'Change password';

  @override
  String get changePasswordHelp =>
      'Changing it signs you out of your other sessions, in the app and on the web.';

  @override
  String get choose => 'Choose';

  @override
  String get chooseDates => 'Choose the dates of the leave.';

  @override
  String get closeSession => 'Sign out';

  @override
  String get confidential => 'Confidential';

  @override
  String get confirmPassword => 'Repeat the new password';

  @override
  String get copied => 'Copied';

  @override
  String get copy => 'Copy';

  @override
  String get corrected => 'Corrected by HR';

  @override
  String get currentPassword => 'Current password';

  @override
  String get currentPasswordForEmail =>
      'Your current password is required to change your email.';

  @override
  String get dailyAverage => 'Daily average';

  @override
  String get date => 'Date';

  @override
  String get dates => 'Dates';

  @override
  String get daysWorked => 'Days worked';

  @override
  String get deductsBalance => 'Deducts from balance';

  @override
  String get deliveredOn => 'Delivered';

  @override
  String get department => 'Department';

  @override
  String get downloading => 'Downloading…';

  @override
  String get duration => 'Duration';

  @override
  String get employee => 'Employee';

  @override
  String get employeeCode => 'Code';

  @override
  String get employeeDataHelp => 'HR manages these details on the web.';

  @override
  String get emptyCatalog => 'There is no material available to request.';

  @override
  String get endsHalfDay => 'The last day is a half day';

  @override
  String get filterAll => 'All';

  @override
  String get firstDayHalf => 'First day, half day only';

  @override
  String get halfDay => 'Half day';

  @override
  String get halfDayOnly => 'Half day only';

  @override
  String get history => 'History';

  @override
  String get holiday => 'Holiday';

  @override
  String get holidays => 'Holidays';

  @override
  String get invalidEmail => 'Enter a valid email.';

  @override
  String get jobTitle => 'Job title';

  @override
  String get language => 'Language';

  @override
  String get lastDayHalf => 'Last day, half day only';

  @override
  String get leaveDetail => 'Leave request';

  @override
  String get leaveType => 'Leave type';

  @override
  String get markDelivered => 'Mark as delivered';

  @override
  String get markDeliveredConfirm => 'Mark this request as delivered?';

  @override
  String get material => 'Material';

  @override
  String get myDevices => 'My devices';

  @override
  String get myEquipment => 'Assigned equipment';

  @override
  String get myRequests => 'My requests';

  @override
  String get name => 'Name';

  @override
  String get navAccount => 'Account';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navDocuments => 'Documents';

  @override
  String get navEmployees => 'Employees';

  @override
  String get navHome => 'Home';

  @override
  String get navLeaves => 'Leave';

  @override
  String get navManagement => 'Management';

  @override
  String get navMaterial => 'My material';

  @override
  String get navMaterialInbox => 'Material requests';

  @override
  String get navProfile => 'My profile';

  @override
  String get navTeam => 'Team today';

  @override
  String get navTime => 'Time tracking';

  @override
  String get navTimeApprovals => 'Time to approve';

  @override
  String get newEndDate => 'New last day';

  @override
  String get newPassword => 'New password';

  @override
  String get noAbsencesThisMonth => 'No absences this month.';

  @override
  String get noDaysInMonth => 'No time entries this month.';

  @override
  String get noDocuments => 'You have no documents yet.';

  @override
  String get noEntriesToday => 'You have not clocked in today.';

  @override
  String get noEquipment => 'You have no assigned equipment.';

  @override
  String get noLeaves => 'No requests.';

  @override
  String get noMaterialRequests => 'No material requests.';

  @override
  String get noRecentDays => 'No days recorded yet.';

  @override
  String get noResults => 'No results.';

  @override
  String get notes => 'Notes';

  @override
  String get nothingToApprove => 'Nothing waiting for approval.';

  @override
  String get now => 'now';

  @override
  String get openRequests => 'Already requested';

  @override
  String get outOfStock => 'Out of stock';

  @override
  String get overtime => 'Overtime';

  @override
  String get passwordsDontMatch => 'Passwords do not match.';

  @override
  String get pending => 'Pending';

  @override
  String get pendingApproval => 'Pending approval';

  @override
  String get personalData => 'Personal details';

  @override
  String get phone => 'Phone';

  @override
  String get quantity => 'Quantity';

  @override
  String get quickActions => 'Shortcuts';

  @override
  String get reason => 'Reason';

  @override
  String get reasonOptional => 'Reason (optional)';

  @override
  String get recentDays => 'Recent days';

  @override
  String get registerDay => 'Record a day';

  @override
  String get registerDayHelp =>
      'Record a full day you did not clock in time. It will be pending approval.';

  @override
  String get reject => 'Reject';

  @override
  String get rejectDay => 'Reject day';

  @override
  String get rejectReason => 'Reason for rejecting';

  @override
  String get remove => 'Remove';

  @override
  String get replaceAttachment => 'Replace supporting document';

  @override
  String get requestLeave => 'Request leave';

  @override
  String get requestMaterial => 'Request material';

  @override
  String get requestedOn => 'Requested';

  @override
  String get requiresApproval => 'Requires approval';

  @override
  String get reviewNote => 'Review note';

  @override
  String get reviewNoteOptional => 'Note (optional)';

  @override
  String get reviewedBy => 'Reviewed by';

  @override
  String get reviewedOn => 'Reviewed';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get searchDocuments => 'Search documents';

  @override
  String get searchPeople => 'Search people';

  @override
  String get seeAll => 'See all';

  @override
  String get segmentBreak => 'Break';

  @override
  String get segmentWork => 'Work';

  @override
  String get segments => 'Segments';

  @override
  String get send => 'Send';

  @override
  String get severalDays => 'Several days';

  @override
  String get shorten => 'Shorten leave';

  @override
  String get startsHalfDay => 'The first day is a half day';

  @override
  String get status => 'Status';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get teamAbsent => 'Absent';

  @override
  String get teamDone => 'Finished';

  @override
  String get teamNotClocked => 'Not clocked in';

  @override
  String get teamWorking => 'Working';

  @override
  String get thisDevice => 'This device';

  @override
  String get thisMonth => 'This month';

  @override
  String get timeRange => 'Time';

  @override
  String get todayEntries => 'Today\'s entries';

  @override
  String get total => 'Total';

  @override
  String get unitDays => 'days';

  @override
  String get unitHours => 'hours';

  @override
  String get until => 'Until';

  @override
  String get upcomingLeaves => 'Upcoming leave';

  @override
  String get updatePassword => 'Update password';

  @override
  String get uploadAttachment => 'Upload supporting document';

  @override
  String get used => 'Used';

  @override
  String get viewAttachment => 'View supporting document';

  @override
  String get viewTimeHistory => 'View time entries';

  @override
  String get voidRequest => 'Void';

  @override
  String get voidRequestConfirm =>
      'Void this request? The stock will be returned.';

  @override
  String get workdaysOnly => 'Working days only';

  @override
  String get worked => 'Worked';

  @override
  String availableBalance(String value, String unit) {
    return 'Available: $value $unit';
  }

  @override
  String balancesOf(String year) {
    return 'My balances $year';
  }

  @override
  String breakOf(String duration) {
    return 'Break: $duration';
  }

  @override
  String carriedOver(String days, String year) {
    return 'Includes $days days carried over from $year';
  }

  @override
  String closeSessionConfirm(String name) {
    return 'Sign out of \"$name\"?';
  }

  @override
  String daysCount(String count) {
    return '$count d';
  }

  @override
  String hoursCount(String count) {
    return '$count h';
  }

  @override
  String expiredOn(String date) {
    return 'Expired on $date';
  }

  @override
  String expiresOn(String date) {
    return 'Expires on $date';
  }

  @override
  String inStock(int count) {
    return '$count in stock';
  }

  @override
  String lastUsed(String when) {
    return 'Last used: $when';
  }

  @override
  String minLength(int count) {
    return 'Enter at least $count characters.';
  }

  @override
  String quantityShort(int count) {
    return 'Quantity: $count';
  }

  @override
  String totalWorked(String duration) {
    return 'Total: $duration';
  }

  @override
  String usedNoLimit(String used, String unit) {
    return '$used $unit used';
  }

  @override
  String usedOfTotal(String used, String total, String unit) {
    return '$used of $total $unit';
  }

  @override
  String vacationUsedOf(String used, String total, String pending) {
    return '$used of $total days used · $pending pending approval';
  }

  @override
  String get filterEveryone => 'All';

  @override
  String vacationBalanceOf(String year) {
    return 'Vacation balance $year';
  }

  @override
  String get locationTitle => 'Location';

  @override
  String get locationServiceDisabled => 'Location is turned off on this phone.';

  @override
  String get locationDenied =>
      'Jornia does not have permission to use your location.';

  @override
  String get locationUnavailable => 'Your location could not be determined.';

  @override
  String get locationClockAnyway =>
      'Your company requires clocking in at the workplace. If you clock without your location, the entry will be marked as outside the workplace.';

  @override
  String get locationClockAnywayButton => 'Clock anyway';

  @override
  String get locationOpenSettings => 'Open settings';

  @override
  String get locationRequired => 'Your location will be sent when you clock.';

  @override
  String locationRequiredAt(String name) {
    return 'Your location will be sent when you clock ($name).';
  }
}
