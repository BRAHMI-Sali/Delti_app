// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Delti';

  @override
  String get navMyQueue => 'My Queue';

  @override
  String get navVisitors => 'Visitors';

  @override
  String get navMyService => 'My Service';

  @override
  String get cancel => 'Cancel';

  @override
  String get update => 'Update';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get saving => 'Saving...';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get changePassword => 'Change Password';

  @override
  String get retry => 'Retry';

  @override
  String get open => 'Open';

  @override
  String get closed => 'Closed';

  @override
  String get myQueueTitle => 'My Queue';

  @override
  String closesAt(String time) {
    return 'Closes at $time';
  }

  @override
  String get branchClosed => 'Branch is closed';

  @override
  String get queueIsActive => 'Queue is active';

  @override
  String get queueIsPaused => 'Queue is paused';

  @override
  String get suspendQueue => 'Suspend Queue';

  @override
  String get resumeQueue => 'Resume Queue';

  @override
  String get nowServing => 'Now Serving';

  @override
  String get waiting => 'waiting';

  @override
  String get inService => 'In Service';

  @override
  String get completedToday => 'Completed today';

  @override
  String get next => 'Next';

  @override
  String get callNextSubtitle => 'Call the next waiting visitor';

  @override
  String get skip => 'Skip';

  @override
  String get markAbsent => 'Mark absent';

  @override
  String get addWalkIn => 'Add walk-in';

  @override
  String get registerVisitor => 'Register visitor';

  @override
  String get addCustomerViaQr => 'Add Customer via QR Code';

  @override
  String get queueVisitors => 'Queue Visitors';

  @override
  String get servedToday => 'Served today';

  @override
  String get skippedToday => 'Skipped today';

  @override
  String waitingTab(int count) {
    return 'Waiting ($count)';
  }

  @override
  String historyTab(int count) {
    return 'History ($count)';
  }

  @override
  String get noVisitorsWaiting => 'No visitors waiting';

  @override
  String get noVisitorHistoryYet => 'No visitor history yet';

  @override
  String get ticket => 'Ticket';

  @override
  String get upNext => 'Up next';

  @override
  String positionInLine(int position) {
    return '#$position in line';
  }

  @override
  String servedAt(String time) {
    return 'Served at $time';
  }

  @override
  String skippedAt(String time) {
    return 'Skipped at $time';
  }

  @override
  String get visitorFallback => 'Visitor';

  @override
  String get typeWalkIn => 'Walk-in';

  @override
  String get typeQr => 'QR';

  @override
  String get typeApp => 'App';

  @override
  String get registerWalkInTitle => 'Register Walk-in Visitor';

  @override
  String get walkInSubtitle =>
      'Issue an instant ticket for an on-site visitor.';

  @override
  String get visitorNameOptional => 'Visitor name (optional)';

  @override
  String get issueTicket => 'Issue Ticket';

  @override
  String get branchQrTitle => 'Branch QR Code';

  @override
  String get branchQrSubtitle =>
      'Let customers scan this QR code to join your queue.';

  @override
  String branchId(String id) {
    return 'Branch ID: $id';
  }

  @override
  String get simulateScan => 'Simulate Customer Scan';

  @override
  String get qrClient => 'QR Client';

  @override
  String get walkInGuest => 'Walk-in Guest';

  @override
  String get qrGuest => 'QR Guest';

  @override
  String get accountSettings => 'Account Settings';

  @override
  String get manageBranchSubtitle => 'Manage branch & manager details';

  @override
  String get queueCounters => 'Queue & Counters';

  @override
  String countersStatus(int counters, String status) {
    return '$counters counters â€¢ $status';
  }

  @override
  String get closingHours => 'Closing Hours';

  @override
  String closingHoursSubtitle(String time) {
    return 'Closes at $time';
  }

  @override
  String get privacyTerms => 'Privacy & Terms';

  @override
  String get privacySubtitle => 'Your privacy matters';

  @override
  String get logOut => 'Log Out';

  @override
  String get avgService => 'Avg. service\nper visitor';

  @override
  String get servedTodayLabel => 'Visitors served\ntoday';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get queueCountersTitle => 'Queue & Counters';

  @override
  String get activeCounters => 'Active Counters';

  @override
  String get walkInVisitors => 'Walk-in Visitors';

  @override
  String get closeQueueNow => 'Close Queue Now';

  @override
  String get reopenQueue => 'Reopen Queue';

  @override
  String get branchManagerInfo => 'Branch & Manager Information';

  @override
  String get managerName => 'Manager Name';

  @override
  String get emailAddress => 'Email Address';

  @override
  String get phoneOptional => 'Phone Number (optional)';

  @override
  String get branchName => 'Branch Name';

  @override
  String get address => 'Address';

  @override
  String get city => 'City';

  @override
  String get municipality => 'Municipality';

  @override
  String get municipalityHint => 'Choose a municipality';

  @override
  String get wilaya => 'Wilaya';

  @override
  String get category => 'Category';

  @override
  String get categoryAlgeriePoste => 'AlgÃ©rie Poste';

  @override
  String get categoryBureau => 'Bureau';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryBank => 'Bank';

  @override
  String get categoryOther => 'Other';

  @override
  String get openingTime => 'Opening Time';

  @override
  String get closingTime => 'Closing Time';

  @override
  String get updateLoginPassword => 'Update your login password';

  @override
  String get currentPassword => 'Current Password';

  @override
  String get newPassword => 'New Password';

  @override
  String get confirmNewPassword => 'Confirm New Password';

  @override
  String get passwordUpdated => 'Password updated!';

  @override
  String get accountUpdated => 'Account details updated successfully!';

  @override
  String get validationNameRequired => 'Full name cannot be empty';

  @override
  String get validationEmailInvalid => 'Please enter a valid email address';

  @override
  String get passwordRequired => 'Enter your password';

  @override
  String get passwordTooShort => 'New password must be at least 6 characters';

  @override
  String get passwordMismatch => 'New passwords do not match';

  @override
  String get language => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageFrench => 'French';

  @override
  String get languageArabic => 'Arabic';

  @override
  String get languageSystem => 'System default';

  @override
  String get errorNotProvider => 'This account is not a provider account.';

  @override
  String get errorMissingService =>
      'No service branch is linked to this provider account. Please complete provider registration or add a branch in settings.';

  @override
  String get errorBranchClosed =>
      'The branch is closed. Reopen it from settings first.';

  @override
  String get errorQueuePaused =>
      'The queue is paused. Resume it before calling visitors.';

  @override
  String get errorQueueClosed =>
      'The queue is closed or paused. New visitors cannot be added.';

  @override
  String get errorUpdateFailed =>
      'Could not save your changes. Please try again.';

  @override
  String get errorLoad => 'Could not load Provider account.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get noticeAccountUpdated => 'Account updated.';

  @override
  String get noticeQueueUpdated => 'Queue updated.';

  @override
  String get noticeVisitorAdded => 'Visitor added to the queue.';

  @override
  String get noticeVisitorServed => 'Visitor served.';

  @override
  String get noticeVisitorSkipped => 'Visitor skipped.';

  @override
  String get providerProfile => 'Provider Profile';

  @override
  String get providerName => 'Manager';

  @override
  String get providerPhone => 'Phone';

  @override
  String get linkedBranch => 'Linked branch';

  @override
  String get role => 'Role';

  @override
  String get providerRole => 'Provider';

  @override
  String get noBranch => 'No branch linked';

  @override
  String get deleteAccountQuestion => 'Delete Account?';

  @override
  String get confirmPasswordTitle => 'Confirm Password';

  @override
  String get deleteAccountPrompt =>
      'Please enter your account password to permanently delete your Delti account.';

  @override
  String get deleteAccountProviderWarning =>
      'Are you sure you want to delete your account? Your branch details and active queue will be permanently removed.';

  @override
  String get deleteAccountClientWarning =>
      'Are you sure you want to delete your account? All your active tickets and queue history will be permanently removed.';

  @override
  String get yesContinue => 'Yes, Continue';

  @override
  String get deletePermanently => 'Delete Permanently';

  @override
  String get enterPassword => 'Enter your password';

  @override
  String get enterPasswordRequired => 'Please enter your password';

  @override
  String get accountDeleted => 'Your account has been deleted.';

  @override
  String get noticeSyncCompleted => 'Synchronization completed.';

  @override
  String get syncOnline => 'Online — synchronized';

  @override
  String get syncOffline => 'Offline — showing cached data';

  @override
  String get syncPending => 'Pending sync — changes waiting to synchronize';

  @override
  String get syncFailed => 'Sync failed — needs attention';

  @override
  String get syncNow => 'Sync now';

  @override
  String pendingChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending changes',
      one: '1 pending change',
      zero: 'No pending changes',
    );
    return '$_temp0';
  }

  @override
  String get qrDemoNotice =>
      'QR code ready. Scanning requires the hosted backend join endpoint.';

  @override
  String get welcomeBack => 'Welcome Back!';

  @override
  String get loginSubtitle =>
      'Sign in with your email to manage the queue system';

  @override
  String get userRole => 'User';

  @override
  String get emailHint => 'Email (e.g. name@gmail.com)';

  @override
  String get emailRequired => 'Enter your email address';

  @override
  String get emailInvalid => 'Enter a valid email address';

  @override
  String get passwordHint => 'Password';

  @override
  String get signingIn => 'Signing in...';

  @override
  String get logIn => 'Log In';

  @override
  String get orText => 'or';

  @override
  String get continueAsGuest => 'Continue as Guest';

  @override
  String get noAccountPrompt => 'Don\'t have an account?  ';

  @override
  String get signUpPrompt => 'Sign Up';
}
