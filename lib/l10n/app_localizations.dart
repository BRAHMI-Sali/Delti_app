import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Delti'**
  String get appName;

  /// No description provided for @navMyQueue.
  ///
  /// In en, this message translates to:
  /// **'My Queue'**
  String get navMyQueue;

  /// No description provided for @navVisitors.
  ///
  /// In en, this message translates to:
  /// **'Visitors'**
  String get navVisitors;

  /// No description provided for @navMyService.
  ///
  /// In en, this message translates to:
  /// **'My Service'**
  String get navMyService;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// No description provided for @myQueueTitle.
  ///
  /// In en, this message translates to:
  /// **'My Queue'**
  String get myQueueTitle;

  /// No description provided for @closesAt.
  ///
  /// In en, this message translates to:
  /// **'Closes at {time}'**
  String closesAt(String time);

  /// No description provided for @branchClosed.
  ///
  /// In en, this message translates to:
  /// **'Branch is closed'**
  String get branchClosed;

  /// No description provided for @queueIsActive.
  ///
  /// In en, this message translates to:
  /// **'Queue is active'**
  String get queueIsActive;

  /// No description provided for @queueIsPaused.
  ///
  /// In en, this message translates to:
  /// **'Queue is paused'**
  String get queueIsPaused;

  /// No description provided for @suspendQueue.
  ///
  /// In en, this message translates to:
  /// **'Suspend Queue'**
  String get suspendQueue;

  /// No description provided for @resumeQueue.
  ///
  /// In en, this message translates to:
  /// **'Resume Queue'**
  String get resumeQueue;

  /// No description provided for @nowServing.
  ///
  /// In en, this message translates to:
  /// **'Now Serving'**
  String get nowServing;

  /// No description provided for @waiting.
  ///
  /// In en, this message translates to:
  /// **'waiting'**
  String get waiting;

  /// No description provided for @inService.
  ///
  /// In en, this message translates to:
  /// **'In Service'**
  String get inService;

  /// No description provided for @completedToday.
  ///
  /// In en, this message translates to:
  /// **'Completed today'**
  String get completedToday;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @callNextSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Call the next waiting visitor'**
  String get callNextSubtitle;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @markAbsent.
  ///
  /// In en, this message translates to:
  /// **'Mark absent'**
  String get markAbsent;

  /// No description provided for @addWalkIn.
  ///
  /// In en, this message translates to:
  /// **'Add walk-in'**
  String get addWalkIn;

  /// No description provided for @registerVisitor.
  ///
  /// In en, this message translates to:
  /// **'Register visitor'**
  String get registerVisitor;

  /// No description provided for @addCustomerViaQr.
  ///
  /// In en, this message translates to:
  /// **'Add Customer via QR Code'**
  String get addCustomerViaQr;

  /// No description provided for @queueVisitors.
  ///
  /// In en, this message translates to:
  /// **'Queue Visitors'**
  String get queueVisitors;

  /// No description provided for @servedToday.
  ///
  /// In en, this message translates to:
  /// **'Served today'**
  String get servedToday;

  /// No description provided for @skippedToday.
  ///
  /// In en, this message translates to:
  /// **'Skipped today'**
  String get skippedToday;

  /// No description provided for @waitingTab.
  ///
  /// In en, this message translates to:
  /// **'Waiting ({count})'**
  String waitingTab(int count);

  /// No description provided for @historyTab.
  ///
  /// In en, this message translates to:
  /// **'History ({count})'**
  String historyTab(int count);

  /// No description provided for @noVisitorsWaiting.
  ///
  /// In en, this message translates to:
  /// **'No visitors waiting'**
  String get noVisitorsWaiting;

  /// No description provided for @noVisitorHistoryYet.
  ///
  /// In en, this message translates to:
  /// **'No visitor history yet'**
  String get noVisitorHistoryYet;

  /// No description provided for @ticket.
  ///
  /// In en, this message translates to:
  /// **'Ticket'**
  String get ticket;

  /// No description provided for @upNext.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get upNext;

  /// No description provided for @positionInLine.
  ///
  /// In en, this message translates to:
  /// **'#{position} in line'**
  String positionInLine(int position);

  /// No description provided for @servedAt.
  ///
  /// In en, this message translates to:
  /// **'Served at {time}'**
  String servedAt(String time);

  /// No description provided for @skippedAt.
  ///
  /// In en, this message translates to:
  /// **'Skipped at {time}'**
  String skippedAt(String time);

  /// No description provided for @visitorFallback.
  ///
  /// In en, this message translates to:
  /// **'Visitor'**
  String get visitorFallback;

  /// No description provided for @typeWalkIn.
  ///
  /// In en, this message translates to:
  /// **'Walk-in'**
  String get typeWalkIn;

  /// No description provided for @typeQr.
  ///
  /// In en, this message translates to:
  /// **'QR'**
  String get typeQr;

  /// No description provided for @typeApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get typeApp;

  /// No description provided for @registerWalkInTitle.
  ///
  /// In en, this message translates to:
  /// **'Register Walk-in Visitor'**
  String get registerWalkInTitle;

  /// No description provided for @walkInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Issue an instant ticket for an on-site visitor.'**
  String get walkInSubtitle;

  /// No description provided for @visitorNameOptional.
  ///
  /// In en, this message translates to:
  /// **'Visitor name (optional)'**
  String get visitorNameOptional;

  /// No description provided for @issueTicket.
  ///
  /// In en, this message translates to:
  /// **'Issue Ticket'**
  String get issueTicket;

  /// No description provided for @branchQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Branch QR Code'**
  String get branchQrTitle;

  /// No description provided for @branchQrSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Let customers scan this QR code to join your queue.'**
  String get branchQrSubtitle;

  /// No description provided for @branchId.
  ///
  /// In en, this message translates to:
  /// **'Branch ID: {id}'**
  String branchId(String id);

  /// No description provided for @simulateScan.
  ///
  /// In en, this message translates to:
  /// **'Simulate Customer Scan'**
  String get simulateScan;

  /// No description provided for @qrClient.
  ///
  /// In en, this message translates to:
  /// **'QR Client'**
  String get qrClient;

  /// No description provided for @walkInGuest.
  ///
  /// In en, this message translates to:
  /// **'Walk-in Guest'**
  String get walkInGuest;

  /// No description provided for @qrGuest.
  ///
  /// In en, this message translates to:
  /// **'QR Guest'**
  String get qrGuest;

  /// No description provided for @accountSettings.
  ///
  /// In en, this message translates to:
  /// **'Account Settings'**
  String get accountSettings;

  /// No description provided for @manageBranchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage branch & manager details'**
  String get manageBranchSubtitle;

  /// No description provided for @queueCounters.
  ///
  /// In en, this message translates to:
  /// **'Queue & Counters'**
  String get queueCounters;

  /// No description provided for @countersStatus.
  ///
  /// In en, this message translates to:
  /// **'{counters} counters â€¢ {status}'**
  String countersStatus(int counters, String status);

  /// No description provided for @closingHours.
  ///
  /// In en, this message translates to:
  /// **'Closing Hours'**
  String get closingHours;

  /// No description provided for @closingHoursSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Closes at {time}'**
  String closingHoursSubtitle(String time);

  /// No description provided for @privacyTerms.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Terms'**
  String get privacyTerms;

  /// No description provided for @privacySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your privacy matters'**
  String get privacySubtitle;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logOut;

  /// No description provided for @avgService.
  ///
  /// In en, this message translates to:
  /// **'Avg. service\nper visitor'**
  String get avgService;

  /// No description provided for @servedTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'Visitors served\ntoday'**
  String get servedTodayLabel;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @queueCountersTitle.
  ///
  /// In en, this message translates to:
  /// **'Queue & Counters'**
  String get queueCountersTitle;

  /// No description provided for @activeCounters.
  ///
  /// In en, this message translates to:
  /// **'Active Counters'**
  String get activeCounters;

  /// No description provided for @walkInVisitors.
  ///
  /// In en, this message translates to:
  /// **'Walk-in Visitors'**
  String get walkInVisitors;

  /// No description provided for @closeQueueNow.
  ///
  /// In en, this message translates to:
  /// **'Close Queue Now'**
  String get closeQueueNow;

  /// No description provided for @reopenQueue.
  ///
  /// In en, this message translates to:
  /// **'Reopen Queue'**
  String get reopenQueue;

  /// No description provided for @branchManagerInfo.
  ///
  /// In en, this message translates to:
  /// **'Branch & Manager Information'**
  String get branchManagerInfo;

  /// No description provided for @managerName.
  ///
  /// In en, this message translates to:
  /// **'Manager Name'**
  String get managerName;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @phoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone Number (optional)'**
  String get phoneOptional;

  /// No description provided for @branchName.
  ///
  /// In en, this message translates to:
  /// **'Branch Name'**
  String get branchName;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @municipality.
  ///
  /// In en, this message translates to:
  /// **'Municipality'**
  String get municipality;

  /// No description provided for @municipalityHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a municipality'**
  String get municipalityHint;

  /// No description provided for @wilaya.
  ///
  /// In en, this message translates to:
  /// **'Wilaya'**
  String get wilaya;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @categoryAlgeriePoste.
  ///
  /// In en, this message translates to:
  /// **'AlgÃ©rie Poste'**
  String get categoryAlgeriePoste;

  /// No description provided for @categoryBureau.
  ///
  /// In en, this message translates to:
  /// **'Bureau'**
  String get categoryBureau;

  /// No description provided for @categoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get categoryHealth;

  /// No description provided for @categoryBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get categoryBank;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @openingTime.
  ///
  /// In en, this message translates to:
  /// **'Opening Time'**
  String get openingTime;

  /// No description provided for @closingTime.
  ///
  /// In en, this message translates to:
  /// **'Closing Time'**
  String get closingTime;

  /// No description provided for @updateLoginPassword.
  ///
  /// In en, this message translates to:
  /// **'Update your login password'**
  String get updateLoginPassword;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get confirmNewPassword;

  /// No description provided for @passwordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated!'**
  String get passwordUpdated;

  /// No description provided for @accountUpdated.
  ///
  /// In en, this message translates to:
  /// **'Account details updated successfully!'**
  String get accountUpdated;

  /// No description provided for @validationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full name cannot be empty'**
  String get validationNameRequired;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get validationEmailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordRequired;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'New password must be at least 6 characters'**
  String get passwordTooShort;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'New passwords do not match'**
  String get passwordMismatch;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageFrench.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get languageFrench;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get languageArabic;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @errorNotProvider.
  ///
  /// In en, this message translates to:
  /// **'This account is not a provider account.'**
  String get errorNotProvider;

  /// No description provided for @errorMissingService.
  ///
  /// In en, this message translates to:
  /// **'No service branch is linked to this provider account. Please complete provider registration or add a branch in settings.'**
  String get errorMissingService;

  /// No description provided for @errorBranchClosed.
  ///
  /// In en, this message translates to:
  /// **'The branch is closed. Reopen it from settings first.'**
  String get errorBranchClosed;

  /// No description provided for @errorQueuePaused.
  ///
  /// In en, this message translates to:
  /// **'The queue is paused. Resume it before calling visitors.'**
  String get errorQueuePaused;

  /// No description provided for @errorQueueClosed.
  ///
  /// In en, this message translates to:
  /// **'The queue is closed or paused. New visitors cannot be added.'**
  String get errorQueueClosed;

  /// No description provided for @errorUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your changes. Please try again.'**
  String get errorUpdateFailed;

  /// No description provided for @errorLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load Provider account.'**
  String get errorLoad;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;

  /// No description provided for @noticeAccountUpdated.
  ///
  /// In en, this message translates to:
  /// **'Account updated.'**
  String get noticeAccountUpdated;

  /// No description provided for @noticeQueueUpdated.
  ///
  /// In en, this message translates to:
  /// **'Queue updated.'**
  String get noticeQueueUpdated;

  /// No description provided for @noticeVisitorAdded.
  ///
  /// In en, this message translates to:
  /// **'Visitor added to the queue.'**
  String get noticeVisitorAdded;

  /// No description provided for @noticeVisitorServed.
  ///
  /// In en, this message translates to:
  /// **'Visitor served.'**
  String get noticeVisitorServed;

  /// No description provided for @noticeVisitorSkipped.
  ///
  /// In en, this message translates to:
  /// **'Visitor skipped.'**
  String get noticeVisitorSkipped;

  /// No description provided for @providerProfile.
  ///
  /// In en, this message translates to:
  /// **'Provider Profile'**
  String get providerProfile;

  /// No description provided for @providerName.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get providerName;

  /// No description provided for @providerPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get providerPhone;

  /// No description provided for @linkedBranch.
  ///
  /// In en, this message translates to:
  /// **'Linked branch'**
  String get linkedBranch;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @providerRole.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get providerRole;

  /// No description provided for @noBranch.
  ///
  /// In en, this message translates to:
  /// **'No branch linked'**
  String get noBranch;

  /// No description provided for @deleteAccountQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete Account?'**
  String get deleteAccountQuestion;

  /// No description provided for @confirmPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordTitle;

  /// No description provided for @deleteAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please enter your account password to permanently delete your Delti account.'**
  String get deleteAccountPrompt;

  /// No description provided for @deleteAccountProviderWarning.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete your account? Your branch details and active queue will be permanently removed.'**
  String get deleteAccountProviderWarning;

  /// No description provided for @deleteAccountClientWarning.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete your account? All your active tickets and queue history will be permanently removed.'**
  String get deleteAccountClientWarning;

  /// No description provided for @yesContinue.
  ///
  /// In en, this message translates to:
  /// **'Yes, Continue'**
  String get yesContinue;

  /// No description provided for @deletePermanently.
  ///
  /// In en, this message translates to:
  /// **'Delete Permanently'**
  String get deletePermanently;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterPassword;

  /// No description provided for @enterPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get enterPasswordRequired;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get accountDeleted;

  /// No description provided for @noticeSyncCompleted.
  ///
  /// In en, this message translates to:
  /// **'Synchronization completed.'**
  String get noticeSyncCompleted;

  /// No description provided for @syncOnline.
  ///
  /// In en, this message translates to:
  /// **'Online — synchronized'**
  String get syncOnline;

  /// No description provided for @syncOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline — showing cached data'**
  String get syncOffline;

  /// No description provided for @syncPending.
  ///
  /// In en, this message translates to:
  /// **'Pending sync — changes waiting to synchronize'**
  String get syncPending;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed — needs attention'**
  String get syncFailed;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @pendingChanges.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No pending changes} =1{1 pending change} other{{count} pending changes}}'**
  String pendingChanges(int count);

  /// No description provided for @qrDemoNotice.
  ///
  /// In en, this message translates to:
  /// **'QR code ready. Scanning requires the hosted backend join endpoint.'**
  String get qrDemoNotice;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back!'**
  String get welcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your email to manage the queue system'**
  String get loginSubtitle;

  /// No description provided for @userRole.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get userRole;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Email (e.g. name@gmail.com)'**
  String get emailHint;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get emailInvalid;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordHint;

  /// No description provided for @signingIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in...'**
  String get signingIn;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get logIn;

  /// No description provided for @orText.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orText;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as Guest'**
  String get continueAsGuest;

  /// No description provided for @noAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?  '**
  String get noAccountPrompt;

  /// No description provided for @signUpPrompt.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUpPrompt;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
