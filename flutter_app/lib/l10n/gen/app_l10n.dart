import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_l10n_de.dart';
import 'app_l10n_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppL10n
/// returned by `AppL10n.of(context)`.
///
/// Applications need to include `AppL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppL10n.localizationsDelegates,
///   supportedLocales: AppL10n.supportedLocales,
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
/// be consistent with the languages listed in the AppL10n.supportedLocales
/// property.
abstract class AppL10n {
  AppL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppL10n of(BuildContext context) {
    return Localizations.of<AppL10n>(context, AppL10n)!;
  }

  static const LocalizationsDelegate<AppL10n> delegate = _AppL10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud'**
  String get appName;

  /// No description provided for @appEyebrow.
  ///
  /// In en, this message translates to:
  /// **'PRIVATE CLOUD'**
  String get appEyebrow;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get genericError;

  /// No description provided for @connectionError.
  ///
  /// In en, this message translates to:
  /// **'Can’t reach NeoCloud. Check your connection and try again.'**
  String get connectionError;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @authSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authSignInTitle;

  /// No description provided for @authSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue.'**
  String get authSignInSubtitle;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @createTheFirstAccount.
  ///
  /// In en, this message translates to:
  /// **'Create the first account'**
  String get createTheFirstAccount;

  /// No description provided for @firstAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You’re the first one here. With this account you set up NeoCloud and invite others.'**
  String get firstAccountSubtitle;

  /// No description provided for @createAnotherAccount.
  ///
  /// In en, this message translates to:
  /// **'Create another NeoCloud account.'**
  String get createAnotherAccount;

  /// No description provided for @usernameOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Username or email'**
  String get usernameOrEmail;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @forgotPasswordAskAdmin.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud doesn\'t send emails yet. Ask the person who runs your NeoCloud to reset your password.'**
  String get forgotPasswordAskAdmin;

  /// No description provided for @alreadyHaveAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get alreadyHaveAnAccount;

  /// No description provided for @needANewAccount.
  ///
  /// In en, this message translates to:
  /// **'Need a new account? Register'**
  String get needANewAccount;

  /// No description provided for @enter2faCode.
  ///
  /// In en, this message translates to:
  /// **'Enter your 2FA code'**
  String get enter2faCode;

  /// No description provided for @openYourAuthenticator.
  ///
  /// In en, this message translates to:
  /// **'Open your authenticator app and enter the 6-digit code, or use a recovery code.'**
  String get openYourAuthenticator;

  /// No description provided for @twoFactorOrRecoveryCode.
  ///
  /// In en, this message translates to:
  /// **'2FA or recovery code'**
  String get twoFactorOrRecoveryCode;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backToSignIn;

  /// No description provided for @enterAUsername.
  ///
  /// In en, this message translates to:
  /// **'Enter a username.'**
  String get enterAUsername;

  /// No description provided for @usernameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 3 characters.'**
  String get usernameTooShort;

  /// No description provided for @enterAValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get enterAValidEmail;

  /// No description provided for @enterAPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter a password.'**
  String get enterAPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don’t match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @enterYourUsernameOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your username or email.'**
  String get enterYourUsernameOrEmail;

  /// No description provided for @enterYour2faCode.
  ///
  /// In en, this message translates to:
  /// **'Enter your 2FA or recovery code.'**
  String get enterYour2faCode;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @passwordStrength.
  ///
  /// In en, this message translates to:
  /// **'Password strength: {label}'**
  String passwordStrength(String label);

  /// No description provided for @strengthEmpty.
  ///
  /// In en, this message translates to:
  /// **'empty'**
  String get strengthEmpty;

  /// No description provided for @strengthRejected.
  ///
  /// In en, this message translates to:
  /// **'too weak, will be rejected'**
  String get strengthRejected;

  /// No description provided for @strengthGood.
  ///
  /// In en, this message translates to:
  /// **'good'**
  String get strengthGood;

  /// No description provided for @strengthStrong.
  ///
  /// In en, this message translates to:
  /// **'strong'**
  String get strengthStrong;

  /// No description provided for @passwordHintEmpty.
  ///
  /// In en, this message translates to:
  /// **'Use 8+ characters. Longer passphrases work well.'**
  String get passwordHintEmpty;

  /// No description provided for @passwordHintLength.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get passwordHintLength;

  /// No description provided for @passwordHintUserInfo.
  ///
  /// In en, this message translates to:
  /// **'Do not include your username or email.'**
  String get passwordHintUserInfo;

  /// No description provided for @passwordHintPattern.
  ///
  /// In en, this message translates to:
  /// **'Avoid repeated characters and obvious sequences.'**
  String get passwordHintPattern;

  /// No description provided for @passwordHintMore.
  ///
  /// In en, this message translates to:
  /// **'Add more length or another character type.'**
  String get passwordHintMore;

  /// No description provided for @passwordHintStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong password.'**
  String get passwordHintStrong;

  /// No description provided for @passwordHintGood.
  ///
  /// In en, this message translates to:
  /// **'Good password. A little more length makes it stronger.'**
  String get passwordHintGood;

  /// No description provided for @navFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get navFiles;

  /// No description provided for @navAllFiles.
  ///
  /// In en, this message translates to:
  /// **'All files'**
  String get navAllFiles;

  /// No description provided for @navRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get navRecent;

  /// No description provided for @navTrash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get navTrash;

  /// No description provided for @navAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get navAdmin;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @storageUsedOf.
  ///
  /// In en, this message translates to:
  /// **'{used} of {total}'**
  String storageUsedOf(String used, String total);

  /// No description provided for @storageUsedUnlimited.
  ///
  /// In en, this message translates to:
  /// **'{used} used'**
  String storageUsedUnlimited(String used);

  /// No description provided for @storageLabel.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get storageLabel;

  /// No description provided for @unlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get unlimited;

  /// No description provided for @filesTitle.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get filesTitle;

  /// No description provided for @filesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Everything you keep here is encrypted.'**
  String get filesSubtitle;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @newFolder.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get newFolder;

  /// No description provided for @folderName.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get folderName;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @newName.
  ///
  /// In en, this message translates to:
  /// **'New name'**
  String get newName;

  /// No description provided for @moveTo.
  ///
  /// In en, this message translates to:
  /// **'Move to…'**
  String get moveTo;

  /// No description provided for @moveHere.
  ///
  /// In en, this message translates to:
  /// **'Move here'**
  String get moveHere;

  /// No description provided for @makeCopy.
  ///
  /// In en, this message translates to:
  /// **'Make a copy'**
  String get makeCopy;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @downloadZip.
  ///
  /// In en, this message translates to:
  /// **'Download as ZIP'**
  String get downloadZip;

  /// No description provided for @versions.
  ///
  /// In en, this message translates to:
  /// **'Versions'**
  String get versions;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @moveToTrash.
  ///
  /// In en, this message translates to:
  /// **'Move to trash'**
  String get moveToTrash;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @columnName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get columnName;

  /// No description provided for @columnSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get columnSize;

  /// No description provided for @columnModified.
  ///
  /// In en, this message translates to:
  /// **'Modified'**
  String get columnModified;

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No items} =1{1 item} other{{count} items}}'**
  String itemsCount(int count);

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);

  /// No description provided for @emptyFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'This folder is empty'**
  String get emptyFolderTitle;

  /// No description provided for @emptyFolderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Drop files anywhere on this page, or use Upload.'**
  String get emptyFolderSubtitle;

  /// No description provided for @dropToUpload.
  ///
  /// In en, this message translates to:
  /// **'Drop to upload to “{folder}”'**
  String dropToUpload(String folder);

  /// No description provided for @searchFiles.
  ///
  /// In en, this message translates to:
  /// **'Search files and folders'**
  String get searchFiles;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches “{query}”.'**
  String noSearchResults(String query);

  /// No description provided for @trashConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Move to trash?'**
  String get trashConfirmTitle;

  /// No description provided for @trashConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{“{name}” moves to the trash. You can restore it from there.} other{{count} items move to the trash. You can restore them from there.}}'**
  String trashConfirmMessage(int count, String name);

  /// No description provided for @nameExistsTitle.
  ///
  /// In en, this message translates to:
  /// **'“{name}” already exists'**
  String nameExistsTitle(String name);

  /// No description provided for @nameExistsMessage.
  ///
  /// In en, this message translates to:
  /// **'A file with this name is already in this folder.'**
  String get nameExistsMessage;

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @keepBoth.
  ///
  /// In en, this message translates to:
  /// **'Keep both'**
  String get keepBoth;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @applyToAll.
  ///
  /// In en, this message translates to:
  /// **'Do this for the remaining files'**
  String get applyToAll;

  /// No description provided for @uploadsTitle.
  ///
  /// In en, this message translates to:
  /// **'Uploads'**
  String get uploadsTitle;

  /// No description provided for @uploadsActive.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Uploading 1 file} other{Uploading {count} files}}'**
  String uploadsActive(int count);

  /// No description provided for @uploadsDone.
  ///
  /// In en, this message translates to:
  /// **'Uploads finished'**
  String get uploadsDone;

  /// No description provided for @uploadWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get uploadWaiting;

  /// No description provided for @uploadDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get uploadDone;

  /// No description provided for @uploadSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get uploadSkipped;

  /// No description provided for @uploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get uploadFailed;

  /// No description provided for @uploadCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel upload'**
  String get uploadCancel;

  /// No description provided for @uploadClearFinished.
  ///
  /// In en, this message translates to:
  /// **'Clear finished'**
  String get uploadClearFinished;

  /// No description provided for @recentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recentTitle;

  /// No description provided for @recentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Files you changed or added most recently.'**
  String get recentSubtitle;

  /// No description provided for @recentEmpty.
  ///
  /// In en, this message translates to:
  /// **'No files yet'**
  String get recentEmpty;

  /// No description provided for @recentEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Upload something and it shows up here.'**
  String get recentEmptySubtitle;

  /// No description provided for @trashTitle.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get trashTitle;

  /// No description provided for @trashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Deleted items wait here before they are removed for good.'**
  String get trashSubtitle;

  /// No description provided for @trashRetention.
  ///
  /// In en, this message translates to:
  /// **'Items are removed automatically after {days} days.'**
  String trashRetention(int days);

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @deleteForever.
  ///
  /// In en, this message translates to:
  /// **'Delete forever'**
  String get deleteForever;

  /// No description provided for @emptyTrash.
  ///
  /// In en, this message translates to:
  /// **'Empty trash'**
  String get emptyTrash;

  /// No description provided for @emptyTrashConfirm.
  ///
  /// In en, this message translates to:
  /// **'Everything in the trash is deleted for good. This can’t be undone.'**
  String get emptyTrashConfirm;

  /// No description provided for @deleteForeverConfirm.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is deleted for good. This can’t be undone.'**
  String deleteForeverConfirm(String name);

  /// No description provided for @trashIsEmpty.
  ///
  /// In en, this message translates to:
  /// **'The trash is empty'**
  String get trashIsEmpty;

  /// No description provided for @trashIsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Deleted files and folders show up here.'**
  String get trashIsEmptySubtitle;

  /// No description provided for @deletedOn.
  ///
  /// In en, this message translates to:
  /// **'Deleted {date} · from {path}'**
  String deletedOn(String date, String path);

  /// No description provided for @versionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Versions of “{name}”'**
  String versionsTitle(String name);

  /// No description provided for @versionCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current version'**
  String get versionCurrent;

  /// No description provided for @versionNumber.
  ///
  /// In en, this message translates to:
  /// **'Version {number}'**
  String versionNumber(int number);

  /// No description provided for @noVersions.
  ///
  /// In en, this message translates to:
  /// **'No earlier versions yet. Replacing the file keeps the old one here.'**
  String get noVersions;

  /// No description provided for @noPreview.
  ///
  /// In en, this message translates to:
  /// **'No preview for this file type yet.'**
  String get noPreview;

  /// No description provided for @previewTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is too large to preview here.'**
  String get previewTooLarge;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsScopeAccount.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get settingsScopeAccount;

  /// No description provided for @settingsScopeApp.
  ///
  /// In en, this message translates to:
  /// **'This app'**
  String get settingsScopeApp;

  /// No description provided for @settingsAccountHint.
  ///
  /// In en, this message translates to:
  /// **'Saved to your account'**
  String get settingsAccountHint;

  /// No description provided for @settingsDeviceHint.
  ///
  /// In en, this message translates to:
  /// **'Applies to this device'**
  String get settingsDeviceHint;

  /// No description provided for @settingsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search settings'**
  String get settingsSearchHint;

  /// No description provided for @settingsTwoFactorOn.
  ///
  /// In en, this message translates to:
  /// **'2FA on'**
  String get settingsTwoFactorOn;

  /// No description provided for @settingsTwoFactorOff.
  ///
  /// In en, this message translates to:
  /// **'2FA off'**
  String get settingsTwoFactorOff;

  /// No description provided for @settingsSaveHint.
  ///
  /// In en, this message translates to:
  /// **'Changes save automatically'**
  String get settingsSaveHint;

  /// No description provided for @settingsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save the last change'**
  String get settingsSaveFailed;

  /// No description provided for @pageProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get pageProfile;

  /// No description provided for @pageProfileDescription.
  ///
  /// In en, this message translates to:
  /// **'Your name and sign-in details.'**
  String get pageProfileDescription;

  /// No description provided for @pageSecurity.
  ///
  /// In en, this message translates to:
  /// **'Sign-in & security'**
  String get pageSecurity;

  /// No description provided for @pageSecurityDescription.
  ///
  /// In en, this message translates to:
  /// **'Password, two-factor authentication and active sessions.'**
  String get pageSecurityDescription;

  /// No description provided for @pageDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get pageDevices;

  /// No description provided for @pageDevicesDescription.
  ///
  /// In en, this message translates to:
  /// **'Desktop and mobile apps connected to your account.'**
  String get pageDevicesDescription;

  /// No description provided for @pageStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get pageStorage;

  /// No description provided for @pageStorageDescription.
  ///
  /// In en, this message translates to:
  /// **'How much space you use and what takes it.'**
  String get pageStorageDescription;

  /// No description provided for @pageGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get pageGeneral;

  /// No description provided for @pageGeneralDescription.
  ///
  /// In en, this message translates to:
  /// **'Appearance, language and how files are shown.'**
  String get pageGeneralDescription;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayName;

  /// No description provided for @displayNameHint.
  ///
  /// In en, this message translates to:
  /// **'Shown instead of your username.'**
  String get displayNameHint;

  /// No description provided for @accountUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get accountUsername;

  /// No description provided for @accountEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get accountEmail;

  /// No description provided for @accountRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get accountRole;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get roleAdmin;

  /// No description provided for @roleUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get roleUser;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutDescription.
  ///
  /// In en, this message translates to:
  /// **'End this session on this device.'**
  String get signOutDescription;

  /// No description provided for @disconnectDescription.
  ///
  /// In en, this message translates to:
  /// **'Sign this phone out of NeoCloud; it forgets its access and camera upload turns off.'**
  String get disconnectDescription;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed.'**
  String get passwordChanged;

  /// No description provided for @twoFactorTitle.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication'**
  String get twoFactorTitle;

  /// No description provided for @twoFactorOn.
  ///
  /// In en, this message translates to:
  /// **'On · {count} recovery codes left'**
  String twoFactorOn(int count);

  /// No description provided for @twoFactorOff.
  ///
  /// In en, this message translates to:
  /// **'Off. Add a code from an authenticator app to every sign-in.'**
  String get twoFactorOff;

  /// No description provided for @twoFactorEnable.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get twoFactorEnable;

  /// No description provided for @twoFactorDisable.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get twoFactorDisable;

  /// No description provided for @twoFactorSetupStep.
  ///
  /// In en, this message translates to:
  /// **'Scan this QR code with your authenticator app, or enter the key manually. Then enter the code it shows.'**
  String get twoFactorSetupStep;

  /// No description provided for @twoFactorCode.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get twoFactorCode;

  /// No description provided for @recoveryCodesTitle.
  ///
  /// In en, this message translates to:
  /// **'Save your recovery codes'**
  String get recoveryCodesTitle;

  /// No description provided for @recoveryCodesMessage.
  ///
  /// In en, this message translates to:
  /// **'Each code signs you in once if you lose your phone. They won’t be shown again.'**
  String get recoveryCodesMessage;

  /// No description provided for @sessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Active sessions'**
  String get sessionsTitle;

  /// No description provided for @sessionCurrent.
  ///
  /// In en, this message translates to:
  /// **'This session'**
  String get sessionCurrent;

  /// No description provided for @deviceCurrent.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get deviceCurrent;

  /// No description provided for @sessionLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last active {date}'**
  String sessionLastSeen(String date);

  /// No description provided for @sessionRevoke.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get sessionRevoke;

  /// No description provided for @sessionsSignOutEverywhere.
  ///
  /// In en, this message translates to:
  /// **'Sign out everywhere else'**
  String get sessionsSignOutEverywhere;

  /// No description provided for @sessionsSignOutEverywhereMessage.
  ///
  /// In en, this message translates to:
  /// **'Every other browser, device, WebDAV app password and connected app is signed out. You stay signed in here.'**
  String get sessionsSignOutEverywhereMessage;

  /// No description provided for @sessionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No browser sessions.'**
  String get sessionsEmpty;

  /// No description provided for @devicesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No devices connected yet.'**
  String get devicesEmpty;

  /// No description provided for @deviceConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect a device'**
  String get deviceConnect;

  /// No description provided for @deviceName.
  ///
  /// In en, this message translates to:
  /// **'Device name'**
  String get deviceName;

  /// No description provided for @deviceTokenTitle.
  ///
  /// In en, this message translates to:
  /// **'Device token'**
  String get deviceTokenTitle;

  /// No description provided for @deviceTokenMessage.
  ///
  /// In en, this message translates to:
  /// **'Paste this token into the NeoCloud app on that device. It is shown only once.'**
  String get deviceTokenMessage;

  /// No description provided for @deviceRevoke.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get deviceRevoke;

  /// No description provided for @deviceLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen {date}'**
  String deviceLastSeen(String date);

  /// No description provided for @deviceNeverSeen.
  ///
  /// In en, this message translates to:
  /// **'Not used yet'**
  String get deviceNeverSeen;

  /// No description provided for @storageUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get storageUsed;

  /// No description provided for @storageQuota.
  ///
  /// In en, this message translates to:
  /// **'Quota'**
  String get storageQuota;

  /// No description provided for @storageCurrentFiles.
  ///
  /// In en, this message translates to:
  /// **'Current files'**
  String get storageCurrentFiles;

  /// No description provided for @storageVersions.
  ///
  /// In en, this message translates to:
  /// **'Earlier versions'**
  String get storageVersions;

  /// No description provided for @storageTrash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get storageTrash;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @festiveThemes.
  ///
  /// In en, this message translates to:
  /// **'Festive themes'**
  String get festiveThemes;

  /// No description provided for @festiveThemesDescription.
  ///
  /// In en, this message translates to:
  /// **'Show subtle seasonal effects during holidays and winter.'**
  String get festiveThemesDescription;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @fileView.
  ///
  /// In en, this message translates to:
  /// **'File view'**
  String get fileView;

  /// No description provided for @fileViewList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get fileViewList;

  /// No description provided for @fileViewGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get fileViewGrid;

  /// No description provided for @uploadConflict.
  ///
  /// In en, this message translates to:
  /// **'When a file already exists'**
  String get uploadConflict;

  /// No description provided for @uploadConflictAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get uploadConflictAsk;

  /// No description provided for @adminTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get adminTitle;

  /// No description provided for @adminSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts, storage limits and how this server runs.'**
  String get adminSubtitle;

  /// No description provided for @adminTabUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get adminTabUsers;

  /// No description provided for @adminTabStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get adminTabStorage;

  /// No description provided for @adminTabAccess.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get adminTabAccess;

  /// No description provided for @adminTabServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get adminTabServer;

  /// No description provided for @adminUsersTitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get adminUsersTitle;

  /// No description provided for @adminUsersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 account} other{{count} accounts}}'**
  String adminUsersCount(int count);

  /// No description provided for @adminUserYou.
  ///
  /// In en, this message translates to:
  /// **'{name} (you)'**
  String adminUserYou(String name);

  /// No description provided for @adminSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search admin settings'**
  String get adminSearchHint;

  /// No description provided for @adminSearchUsers.
  ///
  /// In en, this message translates to:
  /// **'Search by name or email'**
  String get adminSearchUsers;

  /// No description provided for @adminQuotaDefault.
  ///
  /// In en, this message translates to:
  /// **'Default ({size})'**
  String adminQuotaDefault(String size);

  /// No description provided for @adminSetQuota.
  ///
  /// In en, this message translates to:
  /// **'Storage limit'**
  String get adminSetQuota;

  /// No description provided for @adminQuotaModeDefault.
  ///
  /// In en, this message translates to:
  /// **'Server default'**
  String get adminQuotaModeDefault;

  /// No description provided for @adminQuotaModeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get adminQuotaModeCustom;

  /// No description provided for @adminQuotaModeUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get adminQuotaModeUnlimited;

  /// No description provided for @adminQuotaCustomHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 50GB or 500MB'**
  String get adminQuotaCustomHint;

  /// No description provided for @adminMakeAdmin.
  ///
  /// In en, this message translates to:
  /// **'Make admin'**
  String get adminMakeAdmin;

  /// No description provided for @adminRemoveAdmin.
  ///
  /// In en, this message translates to:
  /// **'Remove admin'**
  String get adminRemoveAdmin;

  /// No description provided for @adminResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get adminResetPassword;

  /// No description provided for @adminResetPasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'Sets a new password for {name} and signs them out everywhere.'**
  String adminResetPasswordMessage(String name);

  /// No description provided for @adminDeleteUser.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get adminDeleteUser;

  /// No description provided for @adminDeleteUserMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} and all their files are deleted for good.'**
  String adminDeleteUserMessage(String name);

  /// No description provided for @adminUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get adminUserDisabled;

  /// No description provided for @adminDisableUser.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get adminDisableUser;

  /// No description provided for @adminEnableUser.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get adminEnableUser;

  /// No description provided for @adminSignOutEverywhere.
  ///
  /// In en, this message translates to:
  /// **'Sign out everywhere'**
  String get adminSignOutEverywhere;

  /// No description provided for @adminSignOutEverywhereTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out {name} everywhere?'**
  String adminSignOutEverywhereTitle(String name);

  /// No description provided for @adminSignOutEverywhereMessage.
  ///
  /// In en, this message translates to:
  /// **'Every active session for this account ends, and its devices and WebDAV app passwords stop working. They can sign in again right away.'**
  String get adminSignOutEverywhereMessage;

  /// No description provided for @adminSignedOutEverywhere.
  ///
  /// In en, this message translates to:
  /// **'Signed {name} out of every session.'**
  String adminSignedOutEverywhere(String name);

  /// No description provided for @accountDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get accountDataTitle;

  /// No description provided for @accountExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export account data'**
  String get accountExportTitle;

  /// No description provided for @accountExportHint.
  ///
  /// In en, this message translates to:
  /// **'Your profile, sessions, devices, links, shares and the list of your files and folders as one file. File contents are not included: download your files, or a folder as ZIP, to keep them. Passwords and keys are not included.'**
  String get accountExportHint;

  /// No description provided for @accountExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get accountExport;

  /// No description provided for @accountExported.
  ///
  /// In en, this message translates to:
  /// **'Downloaded.'**
  String get accountExported;

  /// No description provided for @accountDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDeleteTitle;

  /// No description provided for @accountDeleteHint.
  ///
  /// In en, this message translates to:
  /// **'Deletes your account with all files, versions, links, shares and devices. People you shared with lose access. This cannot be undone.'**
  String get accountDeleteHint;

  /// No description provided for @accountDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDelete;

  /// No description provided for @accountDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Everything in this account is deleted for good. Export your data first if you want to keep it.'**
  String get accountDeleteConfirm;

  /// No description provided for @accountDeleteTypeUsername.
  ///
  /// In en, this message translates to:
  /// **'Type your username {name} to confirm.'**
  String accountDeleteTypeUsername(String name);

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted.'**
  String get accountDeleted;

  /// No description provided for @accountWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'The password is not correct.'**
  String get accountWrongPassword;

  /// No description provided for @accountWrongCode.
  ///
  /// In en, this message translates to:
  /// **'The code is not valid.'**
  String get accountWrongCode;

  /// No description provided for @accountLastAdmin.
  ///
  /// In en, this message translates to:
  /// **'You’re the only admin, so your account can’t be deleted yet. Make someone else an admin first.'**
  String get accountLastAdmin;

  /// No description provided for @accountConfirmMismatch.
  ///
  /// In en, this message translates to:
  /// **'The username doesn\'t match.'**
  String get accountConfirmMismatch;

  /// No description provided for @adminFilesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} files'**
  String adminFilesCount(int count);

  /// No description provided for @adminStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Storage policy'**
  String get adminStorageTitle;

  /// No description provided for @adminDefaultQuota.
  ///
  /// In en, this message translates to:
  /// **'Default quota per account'**
  String get adminDefaultQuota;

  /// No description provided for @adminDefaultQuotaDescription.
  ///
  /// In en, this message translates to:
  /// **'A size like 10GB, or “unlimited”.'**
  String get adminDefaultQuotaDescription;

  /// No description provided for @adminMaxUpload.
  ///
  /// In en, this message translates to:
  /// **'Largest single file'**
  String get adminMaxUpload;

  /// No description provided for @adminMaxUploadDescription.
  ///
  /// In en, this message translates to:
  /// **'0 means no limit beyond the quota.'**
  String get adminMaxUploadDescription;

  /// No description provided for @adminTrashDays.
  ///
  /// In en, this message translates to:
  /// **'Days in trash'**
  String get adminTrashDays;

  /// No description provided for @adminTrashDaysDescription.
  ///
  /// In en, this message translates to:
  /// **'0 keeps items until the trash is emptied.'**
  String get adminTrashDaysDescription;

  /// No description provided for @adminVersions.
  ///
  /// In en, this message translates to:
  /// **'Versions kept per file'**
  String get adminVersions;

  /// No description provided for @adminRecalculate.
  ///
  /// In en, this message translates to:
  /// **'Recalculate usage'**
  String get adminRecalculate;

  /// No description provided for @adminAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get adminAccessTitle;

  /// No description provided for @adminAllowSignup.
  ///
  /// In en, this message translates to:
  /// **'Open sign-up'**
  String get adminAllowSignup;

  /// No description provided for @adminAllowSignupDescription.
  ///
  /// In en, this message translates to:
  /// **'When off, nobody can register. The first account on a new server always can.'**
  String get adminAllowSignupDescription;

  /// No description provided for @adminServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get adminServerTitle;

  /// No description provided for @adminVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get adminVersion;

  /// No description provided for @adminUptime.
  ///
  /// In en, this message translates to:
  /// **'Uptime'**
  String get adminUptime;

  /// No description provided for @adminDatabase.
  ///
  /// In en, this message translates to:
  /// **'Database'**
  String get adminDatabase;

  /// No description provided for @adminAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get adminAccounts;

  /// No description provided for @adminFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get adminFiles;

  /// No description provided for @adminStored.
  ///
  /// In en, this message translates to:
  /// **'Stored'**
  String get adminStored;

  /// No description provided for @adminDiskFree.
  ///
  /// In en, this message translates to:
  /// **'Free on storage disk'**
  String get adminDiskFree;

  /// No description provided for @adminLogs.
  ///
  /// In en, this message translates to:
  /// **'Recent logs'**
  String get adminLogs;

  /// No description provided for @adminMasterKey.
  ///
  /// In en, this message translates to:
  /// **'Master key'**
  String get adminMasterKey;

  /// No description provided for @adminMasterKeyDescription.
  ///
  /// In en, this message translates to:
  /// **'Every file is encrypted under this key. Keep a copy offline: without it, files and backups can’t be decrypted.'**
  String get adminMasterKeyDescription;

  /// No description provided for @adminShowMasterKey.
  ///
  /// In en, this message translates to:
  /// **'Show master key'**
  String get adminShowMasterKey;

  /// No description provided for @officePreviewUnavailable.
  ///
  /// In en, this message translates to:
  /// **'There’s no preview for this file. Download it to open it.'**
  String get officePreviewUnavailable;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @mediaUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This file can’t be played here.'**
  String get mediaUnavailable;

  /// No description provided for @adminTabBackups.
  ///
  /// In en, this message translates to:
  /// **'Backups'**
  String get adminTabBackups;

  /// No description provided for @backupTargets.
  ///
  /// In en, this message translates to:
  /// **'Backup targets'**
  String get backupTargets;

  /// No description provided for @backupTargetsDescription.
  ///
  /// In en, this message translates to:
  /// **'Copies of every file and the database, encrypted, on another disk or server. Only new files are uploaded each time.'**
  String get backupTargetsDescription;

  /// No description provided for @backupAddTarget.
  ///
  /// In en, this message translates to:
  /// **'Add target'**
  String get backupAddTarget;

  /// No description provided for @backupEditTarget.
  ///
  /// In en, this message translates to:
  /// **'Edit target'**
  String get backupEditTarget;

  /// No description provided for @backupNoTargets.
  ///
  /// In en, this message translates to:
  /// **'No backup targets yet.'**
  String get backupNoTargets;

  /// No description provided for @backupName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get backupName;

  /// No description provided for @backupType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get backupType;

  /// No description provided for @backupTypeLocal.
  ///
  /// In en, this message translates to:
  /// **'Folder / NAS'**
  String get backupTypeLocal;

  /// No description provided for @backupTypeSftp.
  ///
  /// In en, this message translates to:
  /// **'SFTP'**
  String get backupTypeSftp;

  /// No description provided for @backupTypeS3.
  ///
  /// In en, this message translates to:
  /// **'S3-compatible'**
  String get backupTypeS3;

  /// No description provided for @backupTypeWebdav.
  ///
  /// In en, this message translates to:
  /// **'WebDAV'**
  String get backupTypeWebdav;

  /// No description provided for @backupPath.
  ///
  /// In en, this message translates to:
  /// **'Folder path'**
  String get backupPath;

  /// No description provided for @backupPathHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. /mnt/nas/neocloud'**
  String get backupPathHint;

  /// No description provided for @backupHost.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get backupHost;

  /// No description provided for @backupPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get backupPort;

  /// No description provided for @backupUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get backupUsername;

  /// No description provided for @backupPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get backupPassword;

  /// No description provided for @backupPrivateKey.
  ///
  /// In en, this message translates to:
  /// **'Private key (optional)'**
  String get backupPrivateKey;

  /// No description provided for @backupSecretKept.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to keep the saved one'**
  String get backupSecretKept;

  /// No description provided for @backupEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Endpoint (empty for AWS)'**
  String get backupEndpoint;

  /// No description provided for @backupRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get backupRegion;

  /// No description provided for @backupBucket.
  ///
  /// In en, this message translates to:
  /// **'Bucket'**
  String get backupBucket;

  /// No description provided for @backupAccessKey.
  ///
  /// In en, this message translates to:
  /// **'Access key'**
  String get backupAccessKey;

  /// No description provided for @backupSecretKey.
  ///
  /// In en, this message translates to:
  /// **'Secret key'**
  String get backupSecretKey;

  /// No description provided for @backupPrefix.
  ///
  /// In en, this message translates to:
  /// **'Prefix (optional)'**
  String get backupPrefix;

  /// No description provided for @backupPathStyle.
  ///
  /// In en, this message translates to:
  /// **'Path-style URLs (MinIO)'**
  String get backupPathStyle;

  /// No description provided for @backupStorageClass.
  ///
  /// In en, this message translates to:
  /// **'Storage class (AWS)'**
  String get backupStorageClass;

  /// No description provided for @backupClassStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard: readable at once'**
  String get backupClassStandard;

  /// No description provided for @backupClassStandardIa.
  ///
  /// In en, this message translates to:
  /// **'Standard-IA: cheaper, readable at once, 30-day minimum'**
  String get backupClassStandardIa;

  /// No description provided for @backupClassGlacierIr.
  ///
  /// In en, this message translates to:
  /// **'Glacier Instant Retrieval: cheap, readable at once, 90-day minimum'**
  String get backupClassGlacierIr;

  /// No description provided for @backupClassGlacier.
  ///
  /// In en, this message translates to:
  /// **'Glacier Flexible Retrieval: cheapest for rarely needed backups; restore takes hours'**
  String get backupClassGlacier;

  /// No description provided for @backupClassDeepArchive.
  ///
  /// In en, this message translates to:
  /// **'Glacier Deep Archive: lowest price; restore takes up to two days'**
  String get backupClassDeepArchive;

  /// No description provided for @backupMoveExisting.
  ///
  /// In en, this message translates to:
  /// **'Move existing backups to {storageClass}'**
  String backupMoveExisting(String storageClass);

  /// No description provided for @backupMoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Every backup already on this target is copied once into {storageClass}. AWS charges a request fee per object and the transition, and Glacier Flexible Retrieval bills each object for at least 90 days, even if it is deleted sooner. Backups already in Glacier or Deep Archive stay where they are. Nothing is deleted.'**
  String backupMoveConfirm(String storageClass);

  /// No description provided for @backupMoveAction.
  ///
  /// In en, this message translates to:
  /// **'Move backups'**
  String get backupMoveAction;

  /// No description provided for @backupMoveStarted.
  ///
  /// In en, this message translates to:
  /// **'Moving the existing backups in the background.'**
  String get backupMoveStarted;

  /// No description provided for @backupMoving.
  ///
  /// In en, this message translates to:
  /// **'Moving backups… {done} of {total} objects'**
  String backupMoving(int done, int total);

  /// No description provided for @backupMoveDone.
  ///
  /// In en, this message translates to:
  /// **'Existing backups moved: {done} objects, {archived} already archived and left as they are'**
  String backupMoveDone(int done, int archived);

  /// No description provided for @backupMoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Moving the backups stopped: {error}. Start it again to continue.'**
  String backupMoveFailed(String error);

  /// No description provided for @backupUrl.
  ///
  /// In en, this message translates to:
  /// **'WebDAV folder URL'**
  String get backupUrl;

  /// No description provided for @backupSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get backupSchedule;

  /// No description provided for @backupScheduleManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get backupScheduleManual;

  /// No description provided for @backupScheduleDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get backupScheduleDaily;

  /// No description provided for @backupScheduleWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get backupScheduleWeekly;

  /// No description provided for @backupHour.
  ///
  /// In en, this message translates to:
  /// **'At hour (server time)'**
  String get backupHour;

  /// No description provided for @backupWeekday.
  ///
  /// In en, this message translates to:
  /// **'Weekday'**
  String get backupWeekday;

  /// No description provided for @backupRetention.
  ///
  /// In en, this message translates to:
  /// **'Snapshots to keep'**
  String get backupRetention;

  /// No description provided for @backupRunNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backupRunNow;

  /// No description provided for @backupTest.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get backupTest;

  /// No description provided for @backupTestOk.
  ///
  /// In en, this message translates to:
  /// **'Connection works.'**
  String get backupTestOk;

  /// No description provided for @backupStarted.
  ///
  /// In en, this message translates to:
  /// **'Backup started.'**
  String get backupStarted;

  /// No description provided for @backupNeverRun.
  ///
  /// In en, this message translates to:
  /// **'Never backed up'**
  String get backupNeverRun;

  /// No description provided for @backupLastOk.
  ///
  /// In en, this message translates to:
  /// **'Last backup {date} · {count} new files'**
  String backupLastOk(String date, int count);

  /// No description provided for @backupLastFailed.
  ///
  /// In en, this message translates to:
  /// **'Last backup failed: {error}'**
  String backupLastFailed(String error);

  /// No description provided for @backupRunning.
  ///
  /// In en, this message translates to:
  /// **'Backing up…'**
  String get backupRunning;

  /// No description provided for @backupRunningProgress.
  ///
  /// In en, this message translates to:
  /// **'Backing up… {percent} % · {done} of {total}'**
  String backupRunningProgress(int percent, String done, String total);

  /// No description provided for @backupDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'The target is removed from NeoCloud. Backups already on it stay there.'**
  String get backupDeleteMessage;

  /// No description provided for @backupHistory.
  ///
  /// In en, this message translates to:
  /// **'Recent runs'**
  String get backupHistory;

  /// No description provided for @adminBackupRunOk.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get adminBackupRunOk;

  /// No description provided for @adminBackupRunFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get adminBackupRunFailed;

  /// No description provided for @backupRestoreHint.
  ///
  /// In en, this message translates to:
  /// **'Restore with the CLI while NeoCloud is stopped: neocloud backup restore <id> <snapshot>. You need the master key.'**
  String get backupRestoreHint;

  /// No description provided for @adminPreviews.
  ///
  /// In en, this message translates to:
  /// **'Previews'**
  String get adminPreviews;

  /// No description provided for @adminPreviewsValue.
  ///
  /// In en, this message translates to:
  /// **'Images: yes · Office: {office}'**
  String adminPreviewsValue(String office);

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'yes'**
  String get yes;

  /// No description provided for @noLibreOffice.
  ///
  /// In en, this message translates to:
  /// **'no (install LibreOffice)'**
  String get noLibreOffice;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get forgotPasswordTitle;

  /// No description provided for @newMenu.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newMenu;

  /// No description provided for @uploadFiles.
  ///
  /// In en, this message translates to:
  /// **'Upload files'**
  String get uploadFiles;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortBy;

  /// No description provided for @sortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortName;

  /// No description provided for @sortSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get sortSize;

  /// No description provided for @sortModified.
  ///
  /// In en, this message translates to:
  /// **'Last modified'**
  String get sortModified;

  /// No description provided for @sortType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get sortType;

  /// No description provided for @sortRelevance.
  ///
  /// In en, this message translates to:
  /// **'Relevance'**
  String get sortRelevance;

  /// No description provided for @sortAscending.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get sortAscending;

  /// No description provided for @sortDescending.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get sortDescending;

  /// No description provided for @movedTo.
  ///
  /// In en, this message translates to:
  /// **'Moved to “{folder}”.'**
  String movedTo(String folder);

  /// No description provided for @dragItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String dragItems(int count);

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @openFolder.
  ///
  /// In en, this message translates to:
  /// **'Open folder'**
  String get openFolder;

  /// No description provided for @showInFolder.
  ///
  /// In en, this message translates to:
  /// **'Show in folder'**
  String get showInFolder;

  /// No description provided for @copied2.
  ///
  /// In en, this message translates to:
  /// **'Copied.'**
  String get copied2;

  /// No description provided for @deviceApprovalTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect a device'**
  String get deviceApprovalTitle;

  /// No description provided for @deviceApprovalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A device asks for access to your files.'**
  String get deviceApprovalSubtitle;

  /// No description provided for @deviceApprovalEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the code the device shows.'**
  String get deviceApprovalEnterCode;

  /// No description provided for @deviceCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Device code'**
  String get deviceCodeLabel;

  /// No description provided for @deviceCodeUnknown.
  ///
  /// In en, this message translates to:
  /// **'This code is unknown or has expired. Start the sign-in on the device again.'**
  String get deviceCodeUnknown;

  /// No description provided for @deviceApproveHint.
  ///
  /// In en, this message translates to:
  /// **'Only approve it if you started the sign-in yourself. It will reach the files of {account}.'**
  String deviceApproveHint(String account);

  /// No description provided for @deviceApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get deviceApprove;

  /// No description provided for @deviceDeny.
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get deviceDeny;

  /// No description provided for @deviceApproved.
  ///
  /// In en, this message translates to:
  /// **'{name} is connected. You can return to the device.'**
  String deviceApproved(String name);

  /// No description provided for @deviceDenied.
  ///
  /// In en, this message translates to:
  /// **'{name} was denied access.'**
  String deviceDenied(String name);

  /// No description provided for @openNeoCloud.
  ///
  /// In en, this message translates to:
  /// **'Open NeoCloud'**
  String get openNeoCloud;

  /// No description provided for @connectTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect to NeoCloud'**
  String get connectTitle;

  /// No description provided for @connectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the address of your NeoCloud server, then sign in.'**
  String get connectSubtitle;

  /// No description provided for @connectServerLabel.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get connectServerLabel;

  /// No description provided for @connectButton.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connectButton;

  /// No description provided for @connectInvalidServer.
  ///
  /// In en, this message translates to:
  /// **'Enter a server address such as https://cloud.example.com.'**
  String get connectInvalidServer;

  /// No description provided for @connectApproveTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve in your browser'**
  String get connectApproveTitle;

  /// No description provided for @connectApproveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to NeoCloud in the browser window that opened and check that it shows this code.'**
  String get connectApproveSubtitle;

  /// No description provided for @connectWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval…'**
  String get connectWaiting;

  /// No description provided for @connectOpenBrowser.
  ///
  /// In en, this message translates to:
  /// **'Open browser again'**
  String get connectOpenBrowser;

  /// No description provided for @connectDenied.
  ///
  /// In en, this message translates to:
  /// **'The sign-in was denied in the browser.'**
  String get connectDenied;

  /// No description provided for @connectExpired.
  ///
  /// In en, this message translates to:
  /// **'The code expired before it was approved. Connect again.'**
  String get connectExpired;

  /// No description provided for @deviceRevokedNotice.
  ///
  /// In en, this message translates to:
  /// **'This device was signed out. Connect it again to continue.'**
  String get deviceRevokedNotice;

  /// No description provided for @vaultBoundaryError.
  ///
  /// In en, this message translates to:
  /// **'Items can’t be moved into or out of a vault. Download and upload them instead.'**
  String get vaultBoundaryError;

  /// No description provided for @uploadHere.
  ///
  /// In en, this message translates to:
  /// **'Upload here'**
  String get uploadHere;

  /// No description provided for @shareRejected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 shared item couldn’t be received.} other{{count} shared items couldn’t be received.}}'**
  String shareRejected(int count);

  /// No description provided for @shareTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This share is larger than 2 GB and wasn’t received. Upload big files from the Files page.'**
  String get shareTooLarge;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @editorDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get editorDone;

  /// No description provided for @editorSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved as a new version'**
  String get editorSaved;

  /// No description provided for @editorUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get editorUnsaved;

  /// No description provided for @editorDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard your changes?'**
  String get editorDiscardTitle;

  /// No description provided for @editorDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'What you changed since the last save will be lost.'**
  String get editorDiscardMessage;

  /// No description provided for @editorKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get editorKeepEditing;

  /// No description provided for @editorDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get editorDiscard;

  /// No description provided for @editorConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'Changed elsewhere'**
  String get editorConflictTitle;

  /// No description provided for @editorConflictMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} was changed since you opened it. Save anyway? The other version stays in the version history.'**
  String editorConflictMessage(String name);

  /// No description provided for @editorOverwrite.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get editorOverwrite;

  /// No description provided for @vaultNoMediaPreview.
  ///
  /// In en, this message translates to:
  /// **'Vault videos and audio can’t be played directly. Download the file to play it.'**
  String get vaultNoMediaPreview;

  /// No description provided for @shareLink.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareLink;

  /// No description provided for @newVault.
  ///
  /// In en, this message translates to:
  /// **'New vault'**
  String get newVault;

  /// No description provided for @vaultLock.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get vaultLock;

  /// No description provided for @vaultSubtitle.
  ///
  /// In en, this message translates to:
  /// **'End-to-end encrypted. Names and contents are encrypted on this device; NeoCloud can’t read them.'**
  String get vaultSubtitle;

  /// No description provided for @vaultIntro.
  ///
  /// In en, this message translates to:
  /// **'A vault is a folder whose names and contents are encrypted on your device with a passphrase only you know.'**
  String get vaultIntro;

  /// No description provided for @vaultPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Passphrase'**
  String get vaultPassphrase;

  /// No description provided for @vaultPassphraseRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat passphrase'**
  String get vaultPassphraseRepeat;

  /// No description provided for @vaultNoRecovery.
  ///
  /// In en, this message translates to:
  /// **'The passphrase can’t be recovered or reset, not even by NeoCloud. If you forget it, the files in this vault are lost.'**
  String get vaultNoRecovery;

  /// No description provided for @vaultCreate.
  ///
  /// In en, this message translates to:
  /// **'Create vault'**
  String get vaultCreate;

  /// No description provided for @vaultNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give the vault a name.'**
  String get vaultNameRequired;

  /// No description provided for @vaultPassphraseTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least {count} characters.'**
  String vaultPassphraseTooShort(int count);

  /// No description provided for @vaultWrongPassphrase.
  ///
  /// In en, this message translates to:
  /// **'That passphrase doesn’t open this vault.'**
  String get vaultWrongPassphrase;

  /// No description provided for @vaultLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} is locked'**
  String vaultLockedTitle(String name);

  /// No description provided for @vaultLockedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the passphrase to see and add files. It stays unlocked until you lock it or close NeoCloud.'**
  String get vaultLockedSubtitle;

  /// No description provided for @vaultUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get vaultUnlock;

  /// No description provided for @shareLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Share “{name}”'**
  String shareLinkTitle(String name);

  /// No description provided for @shareExpiry.
  ///
  /// In en, this message translates to:
  /// **'Link expires'**
  String get shareExpiry;

  /// No description provided for @shareExpiryNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get shareExpiryNever;

  /// No description provided for @shareExpiryDay.
  ///
  /// In en, this message translates to:
  /// **'1 day'**
  String get shareExpiryDay;

  /// No description provided for @shareExpiryWeek.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get shareExpiryWeek;

  /// No description provided for @shareExpiryMonth.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get shareExpiryMonth;

  /// No description provided for @sharePasswordToggle.
  ///
  /// In en, this message translates to:
  /// **'Protect with a password'**
  String get sharePasswordToggle;

  /// No description provided for @sharePasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Visitors need it to open the link.'**
  String get sharePasswordHint;

  /// No description provided for @sharePassword.
  ///
  /// In en, this message translates to:
  /// **'Link password'**
  String get sharePassword;

  /// No description provided for @sharePasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a password or turn the protection off.'**
  String get sharePasswordRequired;

  /// No description provided for @shareAllowUpload.
  ///
  /// In en, this message translates to:
  /// **'Allow uploads'**
  String get shareAllowUpload;

  /// No description provided for @shareAllowUploadHint.
  ///
  /// In en, this message translates to:
  /// **'Anyone with the link can add files to this folder.'**
  String get shareAllowUploadHint;

  /// No description provided for @shareCreate.
  ///
  /// In en, this message translates to:
  /// **'Create link'**
  String get shareCreate;

  /// No description provided for @shareExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get shareExpired;

  /// No description provided for @shareNeverExpires.
  ///
  /// In en, this message translates to:
  /// **'Never expires'**
  String get shareNeverExpires;

  /// No description provided for @shareExpiresOn.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String shareExpiresOn(String date);

  /// No description provided for @sharePasswordTag.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get sharePasswordTag;

  /// No description provided for @shareUploadTag.
  ///
  /// In en, this message translates to:
  /// **'Uploads allowed'**
  String get shareUploadTag;

  /// No description provided for @shareFolderTag.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get shareFolderTag;

  /// No description provided for @shareRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get shareRevoke;

  /// No description provided for @shareRevokeConfirm.
  ///
  /// In en, this message translates to:
  /// **'The link to {name} stops working right away for everyone who has it.'**
  String shareRevokeConfirm(String name);

  /// No description provided for @shareRevoked.
  ///
  /// In en, this message translates to:
  /// **'Link revoked.'**
  String get shareRevoked;

  /// No description provided for @shareCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied.'**
  String get shareCopied;

  /// No description provided for @pageSharedLinks.
  ///
  /// In en, this message translates to:
  /// **'Shared links'**
  String get pageSharedLinks;

  /// No description provided for @pageSharedLinksDescription.
  ///
  /// In en, this message translates to:
  /// **'Public links to your files and folders.'**
  String get pageSharedLinksDescription;

  /// No description provided for @sharedLinksHint.
  ///
  /// In en, this message translates to:
  /// **'Create a link from a file’s actions. Revoking stops it at once.'**
  String get sharedLinksHint;

  /// No description provided for @sharedLinksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No shared links yet.'**
  String get sharedLinksEmpty;

  /// No description provided for @pageCameraUpload.
  ///
  /// In en, this message translates to:
  /// **'Camera upload'**
  String get pageCameraUpload;

  /// No description provided for @pageCameraUploadDescription.
  ///
  /// In en, this message translates to:
  /// **'Upload new photos and videos from this phone automatically.'**
  String get pageCameraUploadDescription;

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @disconnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect this device?'**
  String get disconnectTitle;

  /// No description provided for @disconnectMessage.
  ///
  /// In en, this message translates to:
  /// **'This device forgets its access to {server} and camera upload turns off. To connect again you sign in once more.'**
  String disconnectMessage(String server);

  /// No description provided for @syncChooseThisFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose this folder'**
  String get syncChooseThisFolder;

  /// No description provided for @syncChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get syncChoose;

  /// No description provided for @syncNothingChosen.
  ///
  /// In en, this message translates to:
  /// **'Not chosen yet'**
  String get syncNothingChosen;

  /// No description provided for @cameraAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow access to your photos'**
  String get cameraAccessTitle;

  /// No description provided for @cameraAccessMessage.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud reads new photos and videos from your library to upload them to your NeoCloud. Nothing else leaves the phone. You can choose “All photos” or a selection in the next step.'**
  String get cameraAccessMessage;

  /// No description provided for @cameraAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud has no access to your photos. Allow it in the system settings to use camera upload.'**
  String get cameraAccessDenied;

  /// No description provided for @cameraUploadOn.
  ///
  /// In en, this message translates to:
  /// **'Camera upload is on. New photos are uploaded from now on.'**
  String get cameraUploadOn;

  /// No description provided for @cameraReconfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn camera upload back on?'**
  String get cameraReconfirmTitle;

  /// No description provided for @cameraReconfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Camera upload was turned off because this device signed out or connected to another server or account. Photos go to {server} only after you set it up again.'**
  String cameraReconfirmMessage(String server);

  /// No description provided for @cameraReconfirmLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get cameraReconfirmLater;

  /// No description provided for @cameraReconfirmSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get cameraReconfirmSetUp;

  /// No description provided for @cameraUploadFolder.
  ///
  /// In en, this message translates to:
  /// **'Upload to'**
  String get cameraUploadFolder;

  /// No description provided for @cameraUploadEnable.
  ///
  /// In en, this message translates to:
  /// **'Upload new photos'**
  String get cameraUploadEnable;

  /// No description provided for @cameraUploadEnableDescription.
  ///
  /// In en, this message translates to:
  /// **'Photos taken after you turn this on; older ones stay on the phone only.'**
  String get cameraUploadEnableDescription;

  /// No description provided for @cameraUploadWifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Only on Wi-Fi'**
  String get cameraUploadWifiOnly;

  /// No description provided for @cameraUploadVideos.
  ///
  /// In en, this message translates to:
  /// **'Include videos'**
  String get cameraUploadVideos;

  /// No description provided for @cameraUploadStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get cameraUploadStatus;

  /// No description provided for @cameraUploadBackgroundHint.
  ///
  /// In en, this message translates to:
  /// **'In the background the system decides when NeoCloud may run: on Android about hourly at most, on iOS a few times a day. Opening the app uploads right away.'**
  String get cameraUploadBackgroundHint;

  /// No description provided for @cameraUploadOffState.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get cameraUploadOffState;

  /// No description provided for @cameraUploadFailedState.
  ///
  /// In en, this message translates to:
  /// **'Last run failed'**
  String get cameraUploadFailedState;

  /// No description provided for @cameraUploadFailedHint.
  ///
  /// In en, this message translates to:
  /// **'Check the network and that NeoCloud may still read your photos.'**
  String get cameraUploadFailedHint;

  /// No description provided for @cameraUploadCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing uploaded yet} =1{1 file uploaded} other{{count} files uploaded}}'**
  String cameraUploadCount(int count);

  /// No description provided for @cameraUploadSince.
  ///
  /// In en, this message translates to:
  /// **'since {date}'**
  String cameraUploadSince(String date);

  /// No description provided for @cameraUploadLastRun.
  ///
  /// In en, this message translates to:
  /// **'last run {date}'**
  String cameraUploadLastRun(String date);

  /// No description provided for @cameraUploadRunNow.
  ///
  /// In en, this message translates to:
  /// **'Upload now'**
  String get cameraUploadRunNow;

  /// No description provided for @cameraAccessSettings.
  ///
  /// In en, this message translates to:
  /// **'Photo access'**
  String get cameraAccessSettings;

  /// No description provided for @cameraOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get cameraOpenSettings;

  /// No description provided for @shareSummaryView.
  ///
  /// In en, this message translates to:
  /// **'Anyone with this link can view and download'**
  String get shareSummaryView;

  /// No description provided for @shareSummaryViewUpload.
  ///
  /// In en, this message translates to:
  /// **'Anyone with this link can view, download and add files'**
  String get shareSummaryViewUpload;

  /// No description provided for @shareSummaryUploadOnly.
  ///
  /// In en, this message translates to:
  /// **'Anyone with this link can add files but can’t see what’s in the folder'**
  String get shareSummaryUploadOnly;

  /// No description provided for @shareSummaryPassword.
  ///
  /// In en, this message translates to:
  /// **'password required'**
  String get shareSummaryPassword;

  /// No description provided for @shareSummaryExpires.
  ///
  /// In en, this message translates to:
  /// **'expires {date}'**
  String shareSummaryExpires(String date);

  /// No description provided for @shareSummaryNoExpiry.
  ///
  /// In en, this message translates to:
  /// **'no expiry'**
  String get shareSummaryNoExpiry;

  /// No description provided for @shareSummaryExpired.
  ///
  /// In en, this message translates to:
  /// **'expired'**
  String get shareSummaryExpired;

  /// No description provided for @shareSummaryOneTime.
  ///
  /// In en, this message translates to:
  /// **'one-time link'**
  String get shareSummaryOneTime;

  /// No description provided for @shareSummaryDownloadsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 download left} other{{count} downloads left}}'**
  String shareSummaryDownloadsLeft(int count);

  /// No description provided for @shareSummaryUsedUp.
  ///
  /// In en, this message translates to:
  /// **'download limit reached'**
  String get shareSummaryUsedUp;

  /// No description provided for @shareDownloadedTimes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Not downloaded yet} other{Downloaded {count}×}}'**
  String shareDownloadedTimes(int count);

  /// No description provided for @shareExpiresInDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{expires tomorrow} other{expires in {count} days}}'**
  String shareExpiresInDays(int count);

  /// No description provided for @shareExpiresInHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{expires within the hour} =1{expires in 1 hour} other{expires in {count} hours}}'**
  String shareExpiresInHours(int count);

  /// No description provided for @shareExpiredOn.
  ///
  /// In en, this message translates to:
  /// **'expired {date}'**
  String shareExpiredOn(String date);

  /// No description provided for @shareModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Visitors can'**
  String get shareModeTitle;

  /// No description provided for @shareModeView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get shareModeView;

  /// No description provided for @shareModeViewUpload.
  ///
  /// In en, this message translates to:
  /// **'View + upload'**
  String get shareModeViewUpload;

  /// No description provided for @shareModeUploadOnly.
  ///
  /// In en, this message translates to:
  /// **'Request files'**
  String get shareModeUploadOnly;

  /// No description provided for @shareModeViewHint.
  ///
  /// In en, this message translates to:
  /// **'See, preview and download what you share.'**
  String get shareModeViewHint;

  /// No description provided for @shareModeViewUploadHint.
  ///
  /// In en, this message translates to:
  /// **'Also add files to this folder. Nothing is ever replaced.'**
  String get shareModeViewUploadHint;

  /// No description provided for @shareModeUploadOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Anyone with the link can upload files into this folder, but can’t see what’s inside.'**
  String get shareModeUploadOnlyHint;

  /// No description provided for @shareExpiryCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom…'**
  String get shareExpiryCustom;

  /// No description provided for @shareExpiryPick.
  ///
  /// In en, this message translates to:
  /// **'Expires on'**
  String get shareExpiryPick;

  /// No description provided for @sharePasswordGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get sharePasswordGenerate;

  /// No description provided for @sharePasswordCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy password'**
  String get sharePasswordCopy;

  /// No description provided for @sharePasswordCopied.
  ///
  /// In en, this message translates to:
  /// **'Password copied.'**
  String get sharePasswordCopied;

  /// No description provided for @sharePasswordSendSeparately.
  ///
  /// In en, this message translates to:
  /// **'Send the password another way than the link, e.g. by phone or another messenger.'**
  String get sharePasswordSendSeparately;

  /// No description provided for @sharePasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least {count} characters.'**
  String sharePasswordTooShort(int count);

  /// No description provided for @sharePasswordKeep.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to keep the current password.'**
  String get sharePasswordKeep;

  /// No description provided for @shareLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Download limit'**
  String get shareLimitTitle;

  /// No description provided for @shareLimitNone.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get shareLimitNone;

  /// No description provided for @shareLimitOnce.
  ///
  /// In en, this message translates to:
  /// **'One-time'**
  String get shareLimitOnce;

  /// No description provided for @shareLimitCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get shareLimitCustom;

  /// No description provided for @shareLimitCount.
  ///
  /// In en, this message translates to:
  /// **'Downloads allowed'**
  String get shareLimitCount;

  /// No description provided for @shareLimitHint.
  ///
  /// In en, this message translates to:
  /// **'Every file or ZIP download counts. The link stops working after the last one.'**
  String get shareLimitHint;

  /// No description provided for @shareLimitInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number of downloads from 1 to 1,000,000.'**
  String get shareLimitInvalid;

  /// No description provided for @shareNote.
  ///
  /// In en, this message translates to:
  /// **'Note for visitors (optional)'**
  String get shareNote;

  /// No description provided for @shareNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Shown on the share page.'**
  String get shareNoteHint;

  /// No description provided for @shareSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get shareSave;

  /// No description provided for @shareSaved.
  ///
  /// In en, this message translates to:
  /// **'Link updated.'**
  String get shareSaved;

  /// No description provided for @shareEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit link'**
  String get shareEdit;

  /// No description provided for @shareNewLink.
  ///
  /// In en, this message translates to:
  /// **'New link'**
  String get shareNewLink;

  /// No description provided for @shareMoreLinks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more active link for this item in Settings › Shared links.} other{{count} more active links for this item in Settings › Shared links.}}'**
  String shareMoreLinks(int count);

  /// No description provided for @shareGroupActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get shareGroupActive;

  /// No description provided for @shareGroupInactive.
  ///
  /// In en, this message translates to:
  /// **'Expired or used up'**
  String get shareGroupInactive;

  /// No description provided for @shareNoteTag.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get shareNoteTag;

  /// No description provided for @shareModeFileRequestTag.
  ///
  /// In en, this message translates to:
  /// **'File request'**
  String get shareModeFileRequestTag;

  /// No description provided for @shareExpiryInPast.
  ///
  /// In en, this message translates to:
  /// **'Pick an expiry date in the future.'**
  String get shareExpiryInPast;

  /// No description provided for @vaultShowPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Show or hide'**
  String get vaultShowPassphrase;

  /// No description provided for @vaultGeneratePassphrase.
  ///
  /// In en, this message translates to:
  /// **'Generate passphrase'**
  String get vaultGeneratePassphrase;

  /// No description provided for @vaultGeneratedHint.
  ///
  /// In en, this message translates to:
  /// **'Six random words. Write them down — the vault can only be opened with them or the recovery key.'**
  String get vaultGeneratedHint;

  /// No description provided for @vaultCopyPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Copy passphrase'**
  String get vaultCopyPassphrase;

  /// No description provided for @vaultStrengthTooWeak.
  ///
  /// In en, this message translates to:
  /// **'Too weak'**
  String get vaultStrengthTooWeak;

  /// No description provided for @vaultStrengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get vaultStrengthWeak;

  /// No description provided for @vaultStrengthGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get vaultStrengthGood;

  /// No description provided for @vaultStrengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get vaultStrengthStrong;

  /// No description provided for @vaultStrengthLabel.
  ///
  /// In en, this message translates to:
  /// **'Strength: {label}'**
  String vaultStrengthLabel(String label);

  /// No description provided for @vaultHintTooWeak.
  ///
  /// In en, this message translates to:
  /// **'Easy to guess. Add more words or characters, avoid names, years and common passwords.'**
  String get vaultHintTooWeak;

  /// No description provided for @vaultHintGood.
  ///
  /// In en, this message translates to:
  /// **'Good. Longer is stronger: four or more unrelated words work well.'**
  String get vaultHintGood;

  /// No description provided for @vaultHintStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong passphrase.'**
  String get vaultHintStrong;

  /// No description provided for @vaultWarningCallout.
  ///
  /// In en, this message translates to:
  /// **'Only you hold the key. If you lose both the passphrase and the recovery key, nobody, not even NeoCloud, can open this vault again.'**
  String get vaultWarningCallout;

  /// No description provided for @vaultNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get vaultNext;

  /// No description provided for @vaultBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get vaultBack;

  /// No description provided for @vaultStepDetails.
  ///
  /// In en, this message translates to:
  /// **'Step 1 of 3 · Name and passphrase'**
  String get vaultStepDetails;

  /// No description provided for @vaultStepRecovery.
  ///
  /// In en, this message translates to:
  /// **'Step 2 of 3 · Recovery key'**
  String get vaultStepRecovery;

  /// No description provided for @vaultStepConfirm.
  ///
  /// In en, this message translates to:
  /// **'Step 3 of 3 · Check the recovery key'**
  String get vaultStepConfirm;

  /// No description provided for @vaultRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Recovery key'**
  String get vaultRecoveryTitle;

  /// No description provided for @vaultRecoveryIntro.
  ///
  /// In en, this message translates to:
  /// **'These 24 words open the vault if you forget the passphrase. Write them down or print the sheet and keep it somewhere safe, offline.'**
  String get vaultRecoveryIntro;

  /// No description provided for @vaultRecoveryDontStore.
  ///
  /// In en, this message translates to:
  /// **'Don’t store the recovery key in NeoCloud. Anyone who has it can open the vault.'**
  String get vaultRecoveryDontStore;

  /// No description provided for @vaultRecoveryCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy words'**
  String get vaultRecoveryCopy;

  /// No description provided for @vaultRecoveryDownload.
  ///
  /// In en, this message translates to:
  /// **'Download recovery sheet'**
  String get vaultRecoveryDownload;

  /// No description provided for @vaultRecoverySaved.
  ///
  /// In en, this message translates to:
  /// **'I saved the recovery key somewhere safe'**
  String get vaultRecoverySaved;

  /// No description provided for @vaultRecoveryCheckIntro.
  ///
  /// In en, this message translates to:
  /// **'Type these words from your recovery key to make sure you have it.'**
  String get vaultRecoveryCheckIntro;

  /// No description provided for @vaultRecoveryWordNumber.
  ///
  /// In en, this message translates to:
  /// **'Word {number}'**
  String vaultRecoveryWordNumber(String number);

  /// No description provided for @vaultRecoveryCheckWrong.
  ///
  /// In en, this message translates to:
  /// **'That doesn’t match the recovery key. Check what you saved.'**
  String get vaultRecoveryCheckWrong;

  /// No description provided for @vaultSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud vault recovery key'**
  String get vaultSheetTitle;

  /// No description provided for @vaultSheetVault.
  ///
  /// In en, this message translates to:
  /// **'Vault: {name}'**
  String vaultSheetVault(String name);

  /// No description provided for @vaultSheetServer.
  ///
  /// In en, this message translates to:
  /// **'Server: {server}'**
  String vaultSheetServer(String server);

  /// No description provided for @vaultSheetCreated.
  ///
  /// In en, this message translates to:
  /// **'Created: {date}'**
  String vaultSheetCreated(String date);

  /// No description provided for @vaultSheetUse.
  ///
  /// In en, this message translates to:
  /// **'If you forget the passphrase: open the vault in NeoCloud, choose “Forgot passphrase?” and enter these 24 words in order.'**
  String get vaultSheetUse;

  /// No description provided for @vaultSheetKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep this sheet offline, e.g. printed with your important papers. Don’t store it in NeoCloud. Anyone with these words can open the vault.'**
  String get vaultSheetKeep;

  /// No description provided for @vaultRecoveryCopied.
  ///
  /// In en, this message translates to:
  /// **'Recovery words copied. Paste them somewhere offline and clear the clipboard.'**
  String get vaultRecoveryCopied;

  /// No description provided for @vaultForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot passphrase?'**
  String get vaultForgot;

  /// No description provided for @vaultRecoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset the passphrase'**
  String get vaultRecoverTitle;

  /// No description provided for @vaultRecoverIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter the 24 words of the recovery key you saved when you created this vault, then choose a new passphrase.'**
  String get vaultRecoverIntro;

  /// No description provided for @vaultRecoverWords.
  ///
  /// In en, this message translates to:
  /// **'Recovery key (24 words)'**
  String get vaultRecoverWords;

  /// No description provided for @vaultRecoverWordCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of 24 words'**
  String vaultRecoverWordCount(int count);

  /// No description provided for @vaultRecoverUnknownWord.
  ///
  /// In en, this message translates to:
  /// **'Word {number} isn’t a recovery word. Check the spelling.'**
  String vaultRecoverUnknownWord(String number);

  /// No description provided for @vaultRecoverChecksum.
  ///
  /// In en, this message translates to:
  /// **'These words don’t form a valid recovery key. Check their order and spelling.'**
  String get vaultRecoverChecksum;

  /// No description provided for @vaultRecoverWordsOk.
  ///
  /// In en, this message translates to:
  /// **'Recovery key looks right.'**
  String get vaultRecoverWordsOk;

  /// No description provided for @vaultRecoverMismatch.
  ///
  /// In en, this message translates to:
  /// **'This recovery key belongs to a different vault.'**
  String get vaultRecoverMismatch;

  /// No description provided for @vaultNewPassphrase.
  ///
  /// In en, this message translates to:
  /// **'New passphrase'**
  String get vaultNewPassphrase;

  /// No description provided for @vaultRecoverSubmit.
  ///
  /// In en, this message translates to:
  /// **'Reset and unlock'**
  String get vaultRecoverSubmit;

  /// No description provided for @vaultRecovered.
  ///
  /// In en, this message translates to:
  /// **'New passphrase set. The vault is unlocked; your recovery key stays the same.'**
  String get vaultRecovered;

  /// No description provided for @vaultShowRecovery.
  ///
  /// In en, this message translates to:
  /// **'Show recovery key'**
  String get vaultShowRecovery;

  /// No description provided for @vaultShowRecoveryIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter the vault’s passphrase to see its recovery key.'**
  String get vaultShowRecoveryIntro;

  /// No description provided for @vaultBanner.
  ///
  /// In en, this message translates to:
  /// **'No previews, search or sharing in vaults — by design. Names and contents are encrypted on this device before upload.'**
  String get vaultBanner;

  /// No description provided for @vaultUnlocking.
  ///
  /// In en, this message translates to:
  /// **'Unlocking…'**
  String get vaultUnlocking;

  /// No description provided for @vaultConvertAction.
  ///
  /// In en, this message translates to:
  /// **'Convert to vault…'**
  String get vaultConvertAction;

  /// No description provided for @vaultConvertResumeAction.
  ///
  /// In en, this message translates to:
  /// **'Continue converting to vault…'**
  String get vaultConvertResumeAction;

  /// No description provided for @vaultConvertTitle.
  ///
  /// In en, this message translates to:
  /// **'Convert “{name}” to a vault'**
  String vaultConvertTitle(String name);

  /// No description provided for @vaultConvertIntro.
  ///
  /// In en, this message translates to:
  /// **'Everything in this folder is encrypted on this device and copied into a new vault that only you can open.'**
  String get vaultConvertIntro;

  /// No description provided for @vaultConvertStepCopy.
  ///
  /// In en, this message translates to:
  /// **'Each file is downloaded, encrypted here and uploaded again. Large folders can take a while; you can stop and continue later.'**
  String get vaultConvertStepCopy;

  /// No description provided for @vaultConvertStepPassphrase.
  ///
  /// In en, this message translates to:
  /// **'You choose a passphrase and get a recovery key. Without one of them nobody can open these files again, not even NeoCloud.'**
  String get vaultConvertStepPassphrase;

  /// No description provided for @vaultConvertStepTrash.
  ///
  /// In en, this message translates to:
  /// **'Only when every file is safely in the vault does the original folder go to the trash. Delete it from there for full protection.'**
  String get vaultConvertStepTrash;

  /// No description provided for @vaultConvertSummary.
  ///
  /// In en, this message translates to:
  /// **'{files, plural, =0{No files} =1{1 file} other{{files} files}} · {size}'**
  String vaultConvertSummary(int files, String size);

  /// No description provided for @vaultConvertTrashSpace.
  ///
  /// In en, this message translates to:
  /// **'Until you empty the trash, the originals still count towards your storage.'**
  String get vaultConvertTrashSpace;

  /// No description provided for @vaultConvertNoSpace.
  ///
  /// In en, this message translates to:
  /// **'There isn’t enough space for the encrypted copy: it needs {needed}, {free} is free. Free up space or ask for more storage.'**
  String vaultConvertNoSpace(String needed, String free);

  /// No description provided for @vaultConvertStart.
  ///
  /// In en, this message translates to:
  /// **'Choose passphrase'**
  String get vaultConvertStart;

  /// No description provided for @vaultConvertRefusedTitle.
  ///
  /// In en, this message translates to:
  /// **'This folder can’t become a vault'**
  String get vaultConvertRefusedTitle;

  /// No description provided for @vaultConvertProblemShared.
  ///
  /// In en, this message translates to:
  /// **'It’s shared with other people, who would lose access. Stop sharing it first.'**
  String get vaultConvertProblemShared;

  /// No description provided for @vaultConvertProblemLink.
  ///
  /// In en, this message translates to:
  /// **'It, or something in it, has a public link. Remove the link first.'**
  String get vaultConvertProblemLink;

  /// No description provided for @vaultConvertProblemContainsVault.
  ///
  /// In en, this message translates to:
  /// **'It already contains a vault, and vaults can’t be inside other vaults.'**
  String get vaultConvertProblemContainsVault;

  /// No description provided for @vaultConvertProblemInVault.
  ///
  /// In en, this message translates to:
  /// **'It’s already in a vault.'**
  String get vaultConvertProblemInVault;

  /// No description provided for @vaultConvertProblemOther.
  ///
  /// In en, this message translates to:
  /// **'It can’t be converted right now.'**
  String get vaultConvertProblemOther;

  /// No description provided for @vaultConvertProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Converting “{name}”'**
  String vaultConvertProgressTitle(String name);

  /// No description provided for @vaultConvertProgressFiles.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} files'**
  String vaultConvertProgressFiles(int done, int total);

  /// No description provided for @vaultConvertProgressBytes.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String vaultConvertProgressBytes(String done, String total);

  /// No description provided for @vaultConvertFinishing.
  ///
  /// In en, this message translates to:
  /// **'Checking and finishing…'**
  String get vaultConvertFinishing;

  /// No description provided for @vaultConvertKeepOpen.
  ///
  /// In en, this message translates to:
  /// **'Keep this open until it’s done. If the app closes, choose Convert to vault… on the folder again to continue.'**
  String get vaultConvertKeepOpen;

  /// No description provided for @vaultConvertStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get vaultConvertStop;

  /// No description provided for @vaultConvertDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is now a vault'**
  String vaultConvertDoneTitle(String name);

  /// No description provided for @vaultConvertDoneBody.
  ///
  /// In en, this message translates to:
  /// **'The original files are in the trash. Until you delete them there, they can still be opened without the passphrase.'**
  String get vaultConvertDoneBody;

  /// No description provided for @vaultConvertDoneSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file that couldn’t be copied is} other{{count} files that couldn’t be copied are}} in the trash with the originals.'**
  String vaultConvertDoneSkipped(int count);

  /// No description provided for @vaultConvertOpenVault.
  ///
  /// In en, this message translates to:
  /// **'Open vault'**
  String get vaultConvertOpenVault;

  /// No description provided for @vaultConvertStoppedTitle.
  ///
  /// In en, this message translates to:
  /// **'Conversion paused'**
  String get vaultConvertStoppedTitle;

  /// No description provided for @vaultConvertStoppedBody.
  ///
  /// In en, this message translates to:
  /// **'Your original folder hasn’t changed. The partly filled vault stays next to it; choose Convert to vault… on the folder to continue, or delete the vault.'**
  String get vaultConvertStoppedBody;

  /// No description provided for @vaultConvertOffline.
  ///
  /// In en, this message translates to:
  /// **'The connection was lost. Your original folder hasn’t changed; continue when you’re back online.'**
  String get vaultConvertOffline;

  /// No description provided for @vaultConvertQuota.
  ///
  /// In en, this message translates to:
  /// **'Your storage is full. Your original folder hasn’t changed; free up space, then continue.'**
  String get vaultConvertQuota;

  /// No description provided for @vaultConvertChanging.
  ///
  /// In en, this message translates to:
  /// **'Files in the folder keep changing. Wait until they’re done, then continue.'**
  String get vaultConvertChanging;

  /// No description provided for @vaultConvertVerifyFailed.
  ///
  /// In en, this message translates to:
  /// **'A file didn’t read back correctly from the vault, so the originals stay where they are. Try again; if it happens again, delete the vault.'**
  String get vaultConvertVerifyFailed;

  /// No description provided for @vaultConvertError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {error}. Your original folder hasn’t changed.'**
  String vaultConvertError(String error);

  /// No description provided for @vaultConvertFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Some files couldn’t be copied'**
  String get vaultConvertFailedTitle;

  /// No description provided for @vaultConvertFailedBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file couldn’t be copied} other{{count} files couldn’t be copied}}; everything else is in the vault. Try again, or finish without them: they go to the trash with the other originals.'**
  String vaultConvertFailedBody(int count);

  /// No description provided for @vaultConvertRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get vaultConvertRetry;

  /// No description provided for @vaultConvertFinishAnyway.
  ///
  /// In en, this message translates to:
  /// **'Finish without them'**
  String get vaultConvertFinishAnyway;

  /// No description provided for @vaultConvertContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get vaultConvertContinue;

  /// No description provided for @vaultConvertLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get vaultConvertLater;

  /// No description provided for @vaultConvertResumeIntro.
  ///
  /// In en, this message translates to:
  /// **'Converting this folder was started earlier. Enter the vault’s passphrase to continue.'**
  String get vaultConvertResumeIntro;

  /// No description provided for @vaultConvertForget.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get vaultConvertForget;

  /// No description provided for @vaultConvertForgetNote.
  ///
  /// In en, this message translates to:
  /// **'Starting over leaves the partly filled vault in place; delete it yourself if you don’t need it.'**
  String get vaultConvertForgetNote;

  /// No description provided for @securityChecklistTitle.
  ///
  /// In en, this message translates to:
  /// **'Make this server recoverable'**
  String get securityChecklistTitle;

  /// No description provided for @securityChecklistSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Three things that decide whether your files survive a lost disk or server.'**
  String get securityChecklistSubtitle;

  /// No description provided for @securityMasterKeyItem.
  ///
  /// In en, this message translates to:
  /// **'Master key exported'**
  String get securityMasterKeyItem;

  /// No description provided for @securityMasterKeyItemHint.
  ///
  /// In en, this message translates to:
  /// **'Every file and backup is encrypted under it. Keep a copy offline, outside this server.'**
  String get securityMasterKeyItemHint;

  /// No description provided for @securityBackupTargetItem.
  ///
  /// In en, this message translates to:
  /// **'Backup target set up'**
  String get securityBackupTargetItem;

  /// No description provided for @securityBackupTargetItemHint.
  ///
  /// In en, this message translates to:
  /// **'A second place – another disk, SFTP, S3 or WebDAV – that gets an encrypted copy.'**
  String get securityBackupTargetItemHint;

  /// No description provided for @securityBackupVerifiedItem.
  ///
  /// In en, this message translates to:
  /// **'Backup verified'**
  String get securityBackupVerifiedItem;

  /// No description provided for @securityBackupVerifiedItemHint.
  ///
  /// In en, this message translates to:
  /// **'A test restore of the latest snapshot worked.'**
  String get securityBackupVerifiedItemHint;

  /// No description provided for @securityBackupRanItem.
  ///
  /// In en, this message translates to:
  /// **'A backup ran successfully'**
  String get securityBackupRanItem;

  /// No description provided for @securityExportKey.
  ///
  /// In en, this message translates to:
  /// **'Export master key'**
  String get securityExportKey;

  /// No description provided for @securitySetUpBackup.
  ///
  /// In en, this message translates to:
  /// **'Set up backups'**
  String get securitySetUpBackup;

  /// No description provided for @securityVerifyNow.
  ///
  /// In en, this message translates to:
  /// **'Verify now'**
  String get securityVerifyNow;

  /// No description provided for @securityVerifyOk.
  ///
  /// In en, this message translates to:
  /// **'Backup verified.'**
  String get securityVerifyOk;

  /// No description provided for @securityVerifyFailed.
  ///
  /// In en, this message translates to:
  /// **'Verification failed: {error}'**
  String securityVerifyFailed(String error);

  /// No description provided for @securityDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get securityDone;

  /// No description provided for @securityOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get securityOpen;

  /// No description provided for @securityBanner.
  ///
  /// In en, this message translates to:
  /// **'Export the master key and keep it offline. Without it, files and backups can’t be decrypted if this server is lost.'**
  String get securityBanner;

  /// No description provided for @securityKeyStored.
  ///
  /// In en, this message translates to:
  /// **'I stored the master key somewhere safe, outside this server'**
  String get securityKeyStored;

  /// No description provided for @securityKeyDownload.
  ///
  /// In en, this message translates to:
  /// **'Download as file'**
  String get securityKeyDownload;

  /// No description provided for @securityDatabaseOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get securityDatabaseOk;

  /// No description provided for @securityDatabasePending.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get securityDatabasePending;

  /// No description provided for @securityDatabaseDamaged.
  ///
  /// In en, this message translates to:
  /// **'Damaged'**
  String get securityDatabaseDamaged;

  /// No description provided for @securityDatabaseCheckedAt.
  ///
  /// In en, this message translates to:
  /// **'checked {date}'**
  String securityDatabaseCheckedAt(String date);

  /// No description provided for @securityDamagedBlobs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 damaged file found by the background check} other{{count} damaged files found by the background check}}'**
  String securityDamagedBlobs(int count);

  /// No description provided for @securityDiskFull.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud is out of space right now, so nothing was saved. Try again later or contact the person who runs it.'**
  String get securityDiskFull;

  /// No description provided for @securityServerStopping.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud is restarting. Try again in a moment.'**
  String get securityServerStopping;

  /// No description provided for @filesFavoritesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get filesFavoritesEmpty;

  /// No description provided for @filesFavoritesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Star files and folders you use often; they show up here.'**
  String get filesFavoritesEmptySubtitle;

  /// No description provided for @filesFavoritesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Files and folders you starred.'**
  String get filesFavoritesSubtitle;

  /// No description provided for @filesNavFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get filesNavFavorites;

  /// No description provided for @filesTrashExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{deleted permanently today} =1{deleted permanently in 1 day} other{deleted permanently in {days} days}}'**
  String filesTrashExpiresIn(int days);

  /// No description provided for @filesAndMore.
  ///
  /// In en, this message translates to:
  /// **'{names} and {count} more'**
  String filesAndMore(String names, int count);

  /// No description provided for @filesCut.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item cut · paste it in another folder} other{{count} items cut · paste them in another folder}}'**
  String filesCut(int count);

  /// No description provided for @filesCutAction.
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get filesCutAction;

  /// No description provided for @filesFavorite.
  ///
  /// In en, this message translates to:
  /// **'favorite'**
  String get filesFavorite;

  /// No description provided for @filesFavoriteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the star of {names}.'**
  String filesFavoriteFailed(String names);

  /// No description provided for @filesKindFolder.
  ///
  /// In en, this message translates to:
  /// **'folder'**
  String get filesKindFolder;

  /// No description provided for @filesModifiedOn.
  ///
  /// In en, this message translates to:
  /// **'modified {date}'**
  String filesModifiedOn(String date);

  /// No description provided for @filesModifiedToday.
  ///
  /// In en, this message translates to:
  /// **'modified today'**
  String get filesModifiedToday;

  /// No description provided for @filesModifiedYesterday.
  ///
  /// In en, this message translates to:
  /// **'modified yesterday'**
  String get filesModifiedYesterday;

  /// No description provided for @filesMoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t move {names} to “{folder}”.'**
  String filesMoveFailed(String names, String folder);

  /// No description provided for @filesPasteHere.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Paste 1 item here} other{Paste {count} items here}}'**
  String filesPasteHere(int count);

  /// No description provided for @filesRenameFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t rename “{name}”.'**
  String filesRenameFailed(String name);

  /// No description provided for @filesRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t restore {names}.'**
  String filesRestoreFailed(String names);

  /// No description provided for @filesShortcutsHint.
  ///
  /// In en, this message translates to:
  /// **'Press ? for keyboard shortcuts · Ctrl/⌘+K for commands · drag items onto a folder to move them'**
  String get filesShortcutsHint;

  /// No description provided for @filesStar.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get filesStar;

  /// No description provided for @filesStarred.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added to favorites} other{{count} items added to favorites}}'**
  String filesStarred(int count);

  /// No description provided for @filesTrashFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t move {names} to the trash.'**
  String filesTrashFailed(String names);

  /// No description provided for @filesUndoFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t undo for {names}.'**
  String filesUndoFailed(String names);

  /// No description provided for @filesUnstar.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get filesUnstar;

  /// No description provided for @filesUnstarred.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Removed from favorites} other{{count} items removed from favorites}}'**
  String filesUnstarred(int count);

  /// No description provided for @filesWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to your cloud'**
  String get filesWelcomeTitle;

  /// No description provided for @filesWelcomeUploadBody.
  ///
  /// In en, this message translates to:
  /// **'Upload files or drop them anywhere on this page.'**
  String get filesWelcomeUploadBody;

  /// No description provided for @filesWelcomeUploadBodyPhone.
  ///
  /// In en, this message translates to:
  /// **'Upload files from the New menu, or turn on camera upload.'**
  String get filesWelcomeUploadBodyPhone;

  /// No description provided for @filesWelcomeDesktopBody.
  ///
  /// In en, this message translates to:
  /// **'Keep a folder on your computer in sync.'**
  String get filesWelcomeDesktopBody;

  /// No description provided for @filesWelcomeDesktopAction.
  ///
  /// In en, this message translates to:
  /// **'Get the app'**
  String get filesWelcomeDesktopAction;

  /// No description provided for @filesWelcomeKeyBody.
  ///
  /// In en, this message translates to:
  /// **'Without it, a restored server can\'t read any file. Store it somewhere safe.'**
  String get filesWelcomeKeyBody;

  /// No description provided for @filesWelcomeKeyAction.
  ///
  /// In en, this message translates to:
  /// **'Open admin'**
  String get filesWelcomeKeyAction;

  /// No description provided for @paletteActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get paletteActions;

  /// No description provided for @paletteFolders.
  ///
  /// In en, this message translates to:
  /// **'Go to folder'**
  String get paletteFolders;

  /// No description provided for @paletteHint.
  ///
  /// In en, this message translates to:
  /// **'Type a command, folder or page'**
  String get paletteHint;

  /// No description provided for @paletteNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches.'**
  String get paletteNothing;

  /// No description provided for @palettePlaces.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get palettePlaces;

  /// No description provided for @paletteRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent files'**
  String get paletteRecent;

  /// No description provided for @paletteSearchFiles.
  ///
  /// In en, this message translates to:
  /// **'Search files'**
  String get paletteSearchFiles;

  /// No description provided for @paletteShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts'**
  String get paletteShortcuts;

  /// No description provided for @paletteTitle.
  ///
  /// In en, this message translates to:
  /// **'Command palette'**
  String get paletteTitle;

  /// No description provided for @paletteShortcutClear.
  ///
  /// In en, this message translates to:
  /// **'Clear selection or search'**
  String get paletteShortcutClear;

  /// No description provided for @paletteShortcutCutPaste.
  ///
  /// In en, this message translates to:
  /// **'Cut and paste into another folder'**
  String get paletteShortcutCutPaste;

  /// No description provided for @paletteShortcutExtend.
  ///
  /// In en, this message translates to:
  /// **'Extend the selection'**
  String get paletteShortcutExtend;

  /// No description provided for @paletteShortcutHomeEnd.
  ///
  /// In en, this message translates to:
  /// **'First or last item'**
  String get paletteShortcutHomeEnd;

  /// No description provided for @paletteShortcutMove.
  ///
  /// In en, this message translates to:
  /// **'Move between items'**
  String get paletteShortcutMove;

  /// No description provided for @paletteShortcutSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get paletteShortcutSelectAll;

  /// No description provided for @paletteShortcutToggle.
  ///
  /// In en, this message translates to:
  /// **'Select or deselect'**
  String get paletteShortcutToggle;

  /// No description provided for @paletteShortcutTypeAhead.
  ///
  /// In en, this message translates to:
  /// **'Jump to a name by typing it'**
  String get paletteShortcutTypeAhead;

  /// No description provided for @searchAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get searchAny;

  /// No description provided for @searchClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get searchClearFilters;

  /// No description provided for @searchEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Try fewer words, other filters, or search all folders.'**
  String get searchEmptyHint;

  /// No description provided for @searchEverywhere.
  ///
  /// In en, this message translates to:
  /// **'Search all folders'**
  String get searchEverywhere;

  /// No description provided for @searchLookInTrash.
  ///
  /// In en, this message translates to:
  /// **'Look in the trash'**
  String get searchLookInTrash;

  /// No description provided for @searchModified.
  ///
  /// In en, this message translates to:
  /// **'Modified'**
  String get searchModified;

  /// No description provided for @searchModifiedDay.
  ///
  /// In en, this message translates to:
  /// **'Last 24 hours'**
  String get searchModifiedDay;

  /// No description provided for @searchModifiedWeek.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get searchModifiedWeek;

  /// No description provided for @searchModifiedMonth.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get searchModifiedMonth;

  /// No description provided for @searchModifiedYear.
  ///
  /// In en, this message translates to:
  /// **'Last year'**
  String get searchModifiedYear;

  /// No description provided for @searchNothingFiltered.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches these filters.'**
  String get searchNothingFiltered;

  /// No description provided for @searchOpenFolder.
  ///
  /// In en, this message translates to:
  /// **'Open containing folder'**
  String get searchOpenFolder;

  /// No description provided for @searchResultsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No results} =1{1 result} other{{count} results}}'**
  String searchResultsCount(int count);

  /// No description provided for @searchSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get searchSize;

  /// No description provided for @searchSize10m.
  ///
  /// In en, this message translates to:
  /// **'Over 10 MB'**
  String get searchSize10m;

  /// No description provided for @searchSize100m.
  ///
  /// In en, this message translates to:
  /// **'Over 100 MB'**
  String get searchSize100m;

  /// No description provided for @searchSize1g.
  ///
  /// In en, this message translates to:
  /// **'Over 1 GB'**
  String get searchSize1g;

  /// No description provided for @searchThisFolder.
  ///
  /// In en, this message translates to:
  /// **'This folder'**
  String get searchThisFolder;

  /// No description provided for @searchType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get searchType;

  /// No description provided for @searchTypeArchives.
  ///
  /// In en, this message translates to:
  /// **'Archives'**
  String get searchTypeArchives;

  /// No description provided for @searchTypeAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get searchTypeAudio;

  /// No description provided for @searchTypeDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get searchTypeDocuments;

  /// No description provided for @searchTypeFolders.
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get searchTypeFolders;

  /// No description provided for @searchTypeImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get searchTypeImages;

  /// No description provided for @searchTypePdf.
  ///
  /// In en, this message translates to:
  /// **'PDFs'**
  String get searchTypePdf;

  /// No description provided for @searchTypeVideos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get searchTypeVideos;

  /// No description provided for @storageAlmostFull.
  ///
  /// In en, this message translates to:
  /// **'Almost full'**
  String get storageAlmostFull;

  /// No description provided for @storageByType.
  ///
  /// In en, this message translates to:
  /// **'By type'**
  String get storageByType;

  /// No description provided for @storageDetailsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'A detailed breakdown isn’t available right now.'**
  String get storageDetailsUnavailable;

  /// No description provided for @storageDuplicateGroup.
  ///
  /// In en, this message translates to:
  /// **'{count} identical copies · {size} each'**
  String storageDuplicateGroup(int count, String size);

  /// No description provided for @storageDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Duplicates'**
  String get storageDuplicates;

  /// No description provided for @storageKeepNewest.
  ///
  /// In en, this message translates to:
  /// **'Keep newest'**
  String get storageKeepNewest;

  /// No description provided for @storageLargest.
  ///
  /// In en, this message translates to:
  /// **'Largest files'**
  String get storageLargest;

  /// No description provided for @storageNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get storageNewest;

  /// No description provided for @storageNoDuplicates.
  ///
  /// In en, this message translates to:
  /// **'No identical files found.'**
  String get storageNoDuplicates;

  /// No description provided for @storageReclaimable.
  ///
  /// In en, this message translates to:
  /// **'{size} can be freed'**
  String storageReclaimable(String size);

  /// No description provided for @storageTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get storageTypeOther;

  /// No description provided for @storageTypeVaults.
  ///
  /// In en, this message translates to:
  /// **'Vaults'**
  String get storageTypeVaults;

  /// No description provided for @undoAction.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoAction;

  /// No description provided for @undoMoved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item moved to “{folder}”} other{{count} items moved to “{folder}”}}'**
  String undoMoved(int count, String folder);

  /// No description provided for @undoRenamed.
  ///
  /// In en, this message translates to:
  /// **'Renamed to “{name}”'**
  String undoRenamed(String name);

  /// No description provided for @undoRestored.
  ///
  /// In en, this message translates to:
  /// **'“{name}” restored'**
  String undoRestored(String name);

  /// No description provided for @undoTrashed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{“{name}” moved to trash} other{{count} items moved to trash}}'**
  String undoTrashed(int count, String name);

  /// No description provided for @uploadAnnounceFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed: {name}'**
  String uploadAnnounceFailed(String name);

  /// No description provided for @uploadAnnounceFinishedWithFailures.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Uploads finished, 1 failed} other{Uploads finished, {count} failed}}'**
  String uploadAnnounceFinishedWithFailures(int count);

  /// No description provided for @uploadConflictApplyToAll.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Do this for the 1 remaining upload} other{Do this for all {count} remaining uploads}}'**
  String uploadConflictApplyToAll(int count);

  /// No description provided for @uploadConflictExisting.
  ///
  /// In en, this message translates to:
  /// **'ALREADY THERE'**
  String get uploadConflictExisting;

  /// No description provided for @uploadConflictIncoming.
  ///
  /// In en, this message translates to:
  /// **'NEW UPLOAD'**
  String get uploadConflictIncoming;

  /// No description provided for @uploadConflictKeepBothAs.
  ///
  /// In en, this message translates to:
  /// **'Keep both saves the new file as “{name}”.'**
  String uploadConflictKeepBothAs(String name);

  /// No description provided for @uploadDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get uploadDismiss;

  /// No description provided for @uploadEtaHours.
  ///
  /// In en, this message translates to:
  /// **'about {count} h'**
  String uploadEtaHours(int count);

  /// No description provided for @uploadEtaMinutes.
  ///
  /// In en, this message translates to:
  /// **'about {count} min'**
  String uploadEtaMinutes(int count);

  /// No description provided for @uploadEtaUnderMinute.
  ///
  /// In en, this message translates to:
  /// **'less than a minute'**
  String get uploadEtaUnderMinute;

  /// No description provided for @uploadFinalizing.
  ///
  /// In en, this message translates to:
  /// **'Finishing…'**
  String get uploadFinalizing;

  /// No description provided for @uploadInterrupted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 upload was interrupted} other{{count} uploads were interrupted}}'**
  String uploadInterrupted(int count);

  /// No description provided for @uploadInterruptedHint.
  ///
  /// In en, this message translates to:
  /// **'Pick the same files again to continue where they stopped.'**
  String get uploadInterruptedHint;

  /// No description provided for @uploadPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get uploadPause;

  /// No description provided for @uploadPauseAll.
  ///
  /// In en, this message translates to:
  /// **'Pause all'**
  String get uploadPauseAll;

  /// No description provided for @uploadPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get uploadPaused;

  /// No description provided for @uploadProgressCount.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String uploadProgressCount(int done, int total);

  /// No description provided for @uploadResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get uploadResume;

  /// No description provided for @uploadResumeAll.
  ///
  /// In en, this message translates to:
  /// **'Resume all'**
  String get uploadResumeAll;

  /// No description provided for @uploadResumeReselect.
  ///
  /// In en, this message translates to:
  /// **'Resume (re-select files)'**
  String get uploadResumeReselect;

  /// No description provided for @uploadWaitingForConnection.
  ///
  /// In en, this message translates to:
  /// **'Waiting for connection'**
  String get uploadWaitingForConnection;

  /// No description provided for @cameraStatusOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get cameraStatusOff;

  /// No description provided for @cameraStatusUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get cameraStatusUpToDate;

  /// No description provided for @cameraStatusUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading {current} of {total}'**
  String cameraStatusUploading(int current, int total);

  /// No description provided for @cameraStatusPending.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file waiting} other{{count} files waiting}}'**
  String cameraStatusPending(int count);

  /// No description provided for @cameraStatusWaitingWifi.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Wi-Fi'**
  String get cameraStatusWaitingWifi;

  /// No description provided for @cameraStatusWaitingCharger.
  ///
  /// In en, this message translates to:
  /// **'Waiting for charger'**
  String get cameraStatusWaitingCharger;

  /// No description provided for @cameraStatusLimited.
  ///
  /// In en, this message translates to:
  /// **'Limited photo access'**
  String get cameraStatusLimited;

  /// No description provided for @cameraStatusNoAccess.
  ///
  /// In en, this message translates to:
  /// **'No photo access'**
  String get cameraStatusNoAccess;

  /// No description provided for @cameraStatusNoFolder.
  ///
  /// In en, this message translates to:
  /// **'No folder chosen'**
  String get cameraStatusNoFolder;

  /// No description provided for @cameraStatusUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Can’t reach NeoCloud'**
  String get cameraStatusUnreachable;

  /// No description provided for @cameraStatusSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Signed out'**
  String get cameraStatusSignedOut;

  /// No description provided for @cameraStatusServerFull.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud is full'**
  String get cameraStatusServerFull;

  /// No description provided for @cameraStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 failed} other{{count} failed}}'**
  String cameraStatusFailed(int count);

  /// No description provided for @cameraCountOnPhone.
  ///
  /// In en, this message translates to:
  /// **'On phone'**
  String get cameraCountOnPhone;

  /// No description provided for @cameraCountBackedUp.
  ///
  /// In en, this message translates to:
  /// **'Backed up'**
  String get cameraCountBackedUp;

  /// No description provided for @cameraCountPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get cameraCountPending;

  /// No description provided for @cameraCountFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get cameraCountFailed;

  /// No description provided for @cameraWaitingCloud.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 waiting on iCloud} other{{count} waiting on iCloud}}'**
  String cameraWaitingCloud(int count);

  /// No description provided for @cameraBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo backup'**
  String get cameraBackupTitle;

  /// No description provided for @cameraBackupEnableDescription.
  ///
  /// In en, this message translates to:
  /// **'Back up the photos on this phone to NeoCloud. Nothing is ever deleted from the phone.'**
  String get cameraBackupEnableDescription;

  /// No description provided for @cameraScopeTitle.
  ///
  /// In en, this message translates to:
  /// **'What should be backed up?'**
  String get cameraScopeTitle;

  /// No description provided for @cameraScopeNew.
  ///
  /// In en, this message translates to:
  /// **'New photos only'**
  String get cameraScopeNew;

  /// No description provided for @cameraScopeNewHint.
  ///
  /// In en, this message translates to:
  /// **'Photos and videos taken from now on.'**
  String get cameraScopeNewHint;

  /// No description provided for @cameraScopeEverything.
  ///
  /// In en, this message translates to:
  /// **'Everything ({count} items, about {size})'**
  String cameraScopeEverything(int count, String size);

  /// No description provided for @cameraScopeEverythingCount.
  ///
  /// In en, this message translates to:
  /// **'Everything ({count} items)'**
  String cameraScopeEverythingCount(int count);

  /// No description provided for @cameraScopeEverythingHint.
  ///
  /// In en, this message translates to:
  /// **'Your whole library, newest first. The first run takes a while.'**
  String get cameraScopeEverythingHint;

  /// No description provided for @cameraScopeCounting.
  ///
  /// In en, this message translates to:
  /// **'Counting your library…'**
  String get cameraScopeCounting;

  /// No description provided for @cameraScopeSetting.
  ///
  /// In en, this message translates to:
  /// **'Back up'**
  String get cameraScopeSetting;

  /// No description provided for @cameraScopeNewShort.
  ///
  /// In en, this message translates to:
  /// **'New only'**
  String get cameraScopeNewShort;

  /// No description provided for @cameraScopeEverythingShort.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get cameraScopeEverythingShort;

  /// No description provided for @cameraChargingOnly.
  ///
  /// In en, this message translates to:
  /// **'Only while charging'**
  String get cameraChargingOnly;

  /// No description provided for @cameraChargingHint.
  ///
  /// In en, this message translates to:
  /// **'In the background Android waits for the charger. iOS can’t tell apps, so it backs up when you open NeoCloud or tap Back up now.'**
  String get cameraChargingHint;

  /// No description provided for @cameraVideosWifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Videos only on Wi-Fi'**
  String get cameraVideosWifiOnly;

  /// No description provided for @cameraVideosWifiOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Photos may use mobile data, videos wait for Wi-Fi.'**
  String get cameraVideosWifiOnlyHint;

  /// No description provided for @cameraSkipSimilar.
  ///
  /// In en, this message translates to:
  /// **'Skip photos that are almost identical to ones already in NeoCloud'**
  String get cameraSkipSimilar;

  /// No description provided for @cameraLimitedMessage.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud can only see the photos you selected. The others aren’t backed up.'**
  String get cameraLimitedMessage;

  /// No description provided for @cameraAllowFullAccess.
  ///
  /// In en, this message translates to:
  /// **'Allow full access'**
  String get cameraAllowFullAccess;

  /// No description provided for @cameraIosBackgroundTip.
  ///
  /// In en, this message translates to:
  /// **'iOS runs background tasks rarely. Open NeoCloud now and then, best on Wi-Fi and while charging.'**
  String get cameraIosBackgroundTip;

  /// No description provided for @backgroundNotificationChannel.
  ///
  /// In en, this message translates to:
  /// **'Backup progress'**
  String get backgroundNotificationChannel;

  /// No description provided for @backgroundNotificationProgress.
  ///
  /// In en, this message translates to:
  /// **'Backing up {current} of {total}'**
  String backgroundNotificationProgress(int current, int total);

  /// No description provided for @backgroundNotificationPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get backgroundNotificationPause;

  /// No description provided for @backgroundNotificationChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking for new photos'**
  String get backgroundNotificationChecking;

  /// No description provided for @backgroundCameraPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get backgroundCameraPaused;

  /// No description provided for @backgroundTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep backup running'**
  String get backgroundTitle;

  /// No description provided for @backgroundIntroAndroid.
  ///
  /// In en, this message translates to:
  /// **'Camera upload keeps going while NeoCloud is closed. To save battery, Android and your phone’s maker stop apps in the background; these settings keep NeoCloud running.'**
  String get backgroundIntroAndroid;

  /// No description provided for @backgroundIntroIos.
  ///
  /// In en, this message translates to:
  /// **'iOS decides when NeoCloud may run in the background: a few times a day, most often overnight on the charger. These settings give it every chance.'**
  String get backgroundIntroIos;

  /// No description provided for @backgroundStatusGranted.
  ///
  /// In en, this message translates to:
  /// **'Granted'**
  String get backgroundStatusGranted;

  /// No description provided for @backgroundStatusNeeded.
  ///
  /// In en, this message translates to:
  /// **'Needed'**
  String get backgroundStatusNeeded;

  /// No description provided for @backgroundStatusRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get backgroundStatusRecommended;

  /// No description provided for @backgroundStatusOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get backgroundStatusOff;

  /// No description provided for @backgroundPhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos and videos'**
  String get backgroundPhotosTitle;

  /// No description provided for @backgroundPhotosDetail.
  ///
  /// In en, this message translates to:
  /// **'Access to the whole library, not only selected photos, so every new photo is backed up.'**
  String get backgroundPhotosDetail;

  /// No description provided for @backgroundBatteryTitle.
  ///
  /// In en, this message translates to:
  /// **'Unrestricted battery'**
  String get backgroundBatteryTitle;

  /// No description provided for @backgroundBatteryDetail.
  ///
  /// In en, this message translates to:
  /// **'Lets Android run NeoCloud in the background and start a backup soon after you take a photo.'**
  String get backgroundBatteryDetail;

  /// No description provided for @backgroundManufacturerTitle.
  ///
  /// In en, this message translates to:
  /// **'{maker} settings'**
  String backgroundManufacturerTitle(String maker);

  /// No description provided for @backgroundManufacturerDetail.
  ///
  /// In en, this message translates to:
  /// **'{maker} stops apps in the background on top of Android. Change these so it leaves NeoCloud running:'**
  String backgroundManufacturerDetail(String maker);

  /// No description provided for @backgroundManufacturerGuide.
  ///
  /// In en, this message translates to:
  /// **'Guide for your phone on dontkillmyapp.com'**
  String get backgroundManufacturerGuide;

  /// No description provided for @backgroundNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get backgroundNotificationsTitle;

  /// No description provided for @backgroundNotificationsDetailAndroid.
  ///
  /// In en, this message translates to:
  /// **'Shows the backup’s progress, with a Pause button.'**
  String get backgroundNotificationsDetailAndroid;

  /// No description provided for @backgroundNotificationsDetailIos.
  ///
  /// In en, this message translates to:
  /// **'Lets NeoCloud tell you when backup needs you.'**
  String get backgroundNotificationsDetailIos;

  /// No description provided for @backgroundDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Background data'**
  String get backgroundDataTitle;

  /// No description provided for @backgroundDataDetail.
  ///
  /// In en, this message translates to:
  /// **'Data Saver blocks uploads while NeoCloud is closed unless it may use data without restriction.'**
  String get backgroundDataDetail;

  /// No description provided for @backgroundRefreshTitle.
  ///
  /// In en, this message translates to:
  /// **'Background App Refresh'**
  String get backgroundRefreshTitle;

  /// No description provided for @backgroundRefreshDetail.
  ///
  /// In en, this message translates to:
  /// **'Without it, iOS never runs NeoCloud in the background.'**
  String get backgroundRefreshDetail;

  /// No description provided for @backgroundRefreshRestricted.
  ///
  /// In en, this message translates to:
  /// **'Turned off by Screen Time or a device profile; it can only be turned on there.'**
  String get backgroundRefreshRestricted;

  /// No description provided for @backgroundLowPowerTitle.
  ///
  /// In en, this message translates to:
  /// **'Low Power Mode'**
  String get backgroundLowPowerTitle;

  /// No description provided for @backgroundLowPowerDetail.
  ///
  /// In en, this message translates to:
  /// **'While it is on, iOS pauses background tasks. Turn it off in Settings › Battery to let a backup run.'**
  String get backgroundLowPowerDetail;

  /// No description provided for @backgroundSwipeHint.
  ///
  /// In en, this message translates to:
  /// **'Don’t swipe NeoCloud away in the app switcher: iOS then stops its background tasks until you open it again.'**
  String get backgroundSwipeHint;

  /// No description provided for @backgroundAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get backgroundAllow;

  /// No description provided for @backgroundAllowAll.
  ///
  /// In en, this message translates to:
  /// **'Allow all'**
  String get backgroundAllowAll;

  /// No description provided for @backgroundOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get backgroundOpenSettings;

  /// No description provided for @backgroundNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get backgroundNotNow;

  /// No description provided for @backgroundBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup may not run in the background'**
  String get backgroundBannerTitle;

  /// No description provided for @backgroundBannerMissing.
  ///
  /// In en, this message translates to:
  /// **'Something NeoCloud needs to run in the background is turned off.'**
  String get backgroundBannerMissing;

  /// No description provided for @backgroundBannerStale.
  ///
  /// In en, this message translates to:
  /// **'No complete backup since {date}. The system may be stopping NeoCloud in the background.'**
  String backgroundBannerStale(String date);

  /// No description provided for @backgroundBannerFix.
  ///
  /// In en, this message translates to:
  /// **'Check settings'**
  String get backgroundBannerFix;

  /// No description provided for @backgroundReliabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Background reliability'**
  String get backgroundReliabilityTitle;

  /// No description provided for @backgroundReliabilityAllSet.
  ///
  /// In en, this message translates to:
  /// **'Everything NeoCloud needs is set.'**
  String get backgroundReliabilityAllSet;

  /// No description provided for @backgroundReliabilityOpen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 setting to check} other{{count} settings to check}}'**
  String backgroundReliabilityOpen(int count);

  /// No description provided for @backgroundReliabilityCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get backgroundReliabilityCheck;

  /// No description provided for @backgroundStepSamsungUnrestricted.
  ///
  /// In en, this message translates to:
  /// **'Settings › Apps › NeoCloud › Battery › Unrestricted'**
  String get backgroundStepSamsungUnrestricted;

  /// No description provided for @backgroundStepSamsungNeverSleeping.
  ///
  /// In en, this message translates to:
  /// **'Settings › Battery › Background usage limits › Never sleeping apps › add NeoCloud'**
  String get backgroundStepSamsungNeverSleeping;

  /// No description provided for @backgroundStepXiaomiAutostart.
  ///
  /// In en, this message translates to:
  /// **'Settings › Apps › Manage apps › NeoCloud › turn on Autostart'**
  String get backgroundStepXiaomiAutostart;

  /// No description provided for @backgroundStepXiaomiNoRestrictions.
  ///
  /// In en, this message translates to:
  /// **'Settings › Apps › Manage apps › NeoCloud › Battery saver › No restrictions'**
  String get backgroundStepXiaomiNoRestrictions;

  /// No description provided for @backgroundStepHuaweiAppLaunch.
  ///
  /// In en, this message translates to:
  /// **'Settings › Battery › App launch › NeoCloud › Manage manually, with Auto-launch, Secondary launch and Run in background on'**
  String get backgroundStepHuaweiAppLaunch;

  /// No description provided for @backgroundStepOppoBatteryUsage.
  ///
  /// In en, this message translates to:
  /// **'Settings › Apps › NeoCloud › Battery usage › allow background activity and auto launch'**
  String get backgroundStepOppoBatteryUsage;

  /// No description provided for @backgroundStepOppoDontOptimise.
  ///
  /// In en, this message translates to:
  /// **'Settings › Battery › Battery optimisation › NeoCloud › Don’t optimise'**
  String get backgroundStepOppoDontOptimise;

  /// No description provided for @backgroundStepVivoBackgroundPower.
  ///
  /// In en, this message translates to:
  /// **'Settings › Battery › Background power consumption management › NeoCloud › Allow'**
  String get backgroundStepVivoBackgroundPower;

  /// No description provided for @backgroundStepVivoAutostart.
  ///
  /// In en, this message translates to:
  /// **'i Manager › App manager › Autostart manager › turn on NeoCloud'**
  String get backgroundStepVivoAutostart;

  /// No description provided for @backgroundStepAsusAutostart.
  ///
  /// In en, this message translates to:
  /// **'Mobile Manager › PowerMaster › Auto-start manager › NeoCloud › Allow'**
  String get backgroundStepAsusAutostart;

  /// No description provided for @backgroundStepLockInRecents.
  ///
  /// In en, this message translates to:
  /// **'Open the recent apps and lock NeoCloud there, so clearing them leaves it running'**
  String get backgroundStepLockInRecents;

  /// No description provided for @cameraBackUpNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get cameraBackUpNow;

  /// No description provided for @cameraRetryFailed.
  ///
  /// In en, this message translates to:
  /// **'Retry failed'**
  String get cameraRetryFailed;

  /// No description provided for @cameraExportLog.
  ///
  /// In en, this message translates to:
  /// **'Export upload log'**
  String get cameraExportLog;

  /// No description provided for @cameraLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload log'**
  String get cameraLogTitle;

  /// No description provided for @cameraLogEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged yet.'**
  String get cameraLogEmpty;

  /// No description provided for @cameraListEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here.'**
  String get cameraListEmpty;

  /// No description provided for @cameraReasonWifi.
  ///
  /// In en, this message translates to:
  /// **'waiting for Wi-Fi'**
  String get cameraReasonWifi;

  /// No description provided for @cameraReasonIcloud.
  ///
  /// In en, this message translates to:
  /// **'waiting on iCloud'**
  String get cameraReasonIcloud;

  /// No description provided for @cameraReasonNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'the system couldn’t provide this file'**
  String get cameraReasonNotAvailable;

  /// No description provided for @cameraReasonSimilar.
  ///
  /// In en, this message translates to:
  /// **'similar to a photo already in NeoCloud'**
  String get cameraReasonSimilar;

  /// No description provided for @cameraAttempts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 attempt} other{{count} attempts}}'**
  String cameraAttempts(int count);

  /// No description provided for @cameraNeverRun.
  ///
  /// In en, this message translates to:
  /// **'Not run yet'**
  String get cameraNeverRun;

  /// No description provided for @cameraUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Not read yet'**
  String get cameraUnnamed;

  /// No description provided for @cameraOptions.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get cameraOptions;

  /// No description provided for @mobilePermissionsSet.
  ///
  /// In en, this message translates to:
  /// **'{granted} of {total} set'**
  String mobilePermissionsSet(int granted, int total);

  /// No description provided for @mobilePermissionStep.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String mobilePermissionStep(int step, int total);

  /// No description provided for @mobileQrLoginExpiresAt.
  ///
  /// In en, this message translates to:
  /// **'Expires {time}'**
  String mobileQrLoginExpiresAt(String time);

  /// No description provided for @mobileRecentServers.
  ///
  /// In en, this message translates to:
  /// **'Recent servers'**
  String get mobileRecentServers;

  /// No description provided for @mobileForgetServer.
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get mobileForgetServer;

  /// No description provided for @filesQuickAccess.
  ///
  /// In en, this message translates to:
  /// **'Quick access'**
  String get filesQuickAccess;

  /// No description provided for @filesMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get filesMoreActions;

  /// No description provided for @filesMenuShare.
  ///
  /// In en, this message translates to:
  /// **'Share and send'**
  String get filesMenuShare;

  /// No description provided for @filesMenuOrganize.
  ///
  /// In en, this message translates to:
  /// **'Organize'**
  String get filesMenuOrganize;

  /// No description provided for @filesMenuSign.
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get filesMenuSign;

  /// No description provided for @filesMemberRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'{name} will no longer be able to open “{item}”.'**
  String filesMemberRemoveConfirm(String name, String item);

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @deviceRevokeTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect {name}?'**
  String deviceRevokeTitle(String name);

  /// No description provided for @deviceRevokeMessage.
  ///
  /// In en, this message translates to:
  /// **'The app on that device is signed out and has to be connected again.'**
  String get deviceRevokeMessage;

  /// No description provided for @qrPairing.
  ///
  /// In en, this message translates to:
  /// **'QR pairing'**
  String get qrPairing;

  /// No description provided for @pairPhoneDescription.
  ///
  /// In en, this message translates to:
  /// **'Show a QR code that signs the NeoCloud app on a phone in to this account, without typing an address or a password.'**
  String get pairPhoneDescription;

  /// No description provided for @showQrCode.
  ///
  /// In en, this message translates to:
  /// **'Show QR code'**
  String get showQrCode;

  /// No description provided for @pairPhone.
  ///
  /// In en, this message translates to:
  /// **'Pair a phone'**
  String get pairPhone;

  /// No description provided for @pairTitle.
  ///
  /// In en, this message translates to:
  /// **'Pair a phone'**
  String get pairTitle;

  /// No description provided for @pairInstructions.
  ///
  /// In en, this message translates to:
  /// **'Open the NeoCloud app on your phone, tap “Scan QR code” and point the camera at this code.'**
  String get pairInstructions;

  /// No description provided for @pairQrSemantics.
  ///
  /// In en, this message translates to:
  /// **'QR code to pair a phone'**
  String get pairQrSemantics;

  /// No description provided for @pairWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the phone'**
  String get pairWaiting;

  /// No description provided for @pairExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'Expires in {time}'**
  String pairExpiresIn(String time);

  /// No description provided for @pairExpired.
  ///
  /// In en, this message translates to:
  /// **'Code expired'**
  String get pairExpired;

  /// No description provided for @pairNewCode.
  ///
  /// In en, this message translates to:
  /// **'New code'**
  String get pairNewCode;

  /// No description provided for @pairPairedWith.
  ///
  /// In en, this message translates to:
  /// **'Paired with {device} ✓'**
  String pairPairedWith(String device);

  /// No description provided for @pairUnknownDevice.
  ///
  /// In en, this message translates to:
  /// **'your phone'**
  String get pairUnknownDevice;

  /// No description provided for @pairCantScan.
  ///
  /// In en, this message translates to:
  /// **'Can\'t scan? Open this link on the phone:'**
  String get pairCantScan;

  /// No description provided for @pairLandingTitle.
  ///
  /// In en, this message translates to:
  /// **'Pair with the NeoCloud app'**
  String get pairLandingTitle;

  /// No description provided for @pairLandingPhoneBody.
  ///
  /// In en, this message translates to:
  /// **'This link signs in the NeoCloud app on this phone. Install the app if you haven\'t, then open the link in it. The code works for five minutes.'**
  String get pairLandingPhoneBody;

  /// No description provided for @pairLandingOpenApp.
  ///
  /// In en, this message translates to:
  /// **'Open in NeoCloud app'**
  String get pairLandingOpenApp;

  /// No description provided for @pairLandingAppStore.
  ///
  /// In en, this message translates to:
  /// **'Get it on the App Store'**
  String get pairLandingAppStore;

  /// No description provided for @pairLandingPlayStore.
  ///
  /// In en, this message translates to:
  /// **'Get it on Google Play'**
  String get pairLandingPlayStore;

  /// No description provided for @pairLandingComputerBody.
  ///
  /// In en, this message translates to:
  /// **'This link is meant for your phone. Open it there, or scan the QR code in Settings › Sign-in & security with the NeoCloud app.'**
  String get pairLandingComputerBody;

  /// No description provided for @pairLandingInvalid.
  ///
  /// In en, this message translates to:
  /// **'This pairing link is incomplete. Show a new code in Settings › Sign-in & security.'**
  String get pairLandingInvalid;

  /// No description provided for @connectOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get connectOr;

  /// No description provided for @connectScanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get connectScanQr;

  /// No description provided for @connectScanQrHint.
  ///
  /// In en, this message translates to:
  /// **'In the web app, open Settings › Sign-in & security › Pair a phone.'**
  String get connectScanQrHint;

  /// No description provided for @scanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get scanTitle;

  /// No description provided for @scanPrimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Use the camera to scan'**
  String get scanPrimeTitle;

  /// No description provided for @scanPrimeBody.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud needs the camera only to read NeoCloud QR codes. Nothing is recorded or uploaded.'**
  String get scanPrimeBody;

  /// No description provided for @scanPrimeAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow camera'**
  String get scanPrimeAllow;

  /// No description provided for @scanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the QR code in Settings › Sign-in & security'**
  String get scanHint;

  /// No description provided for @scanWrongCode.
  ///
  /// In en, this message translates to:
  /// **'That\'s not a NeoCloud QR code'**
  String get scanWrongCode;

  /// No description provided for @scanTorchOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on the light'**
  String get scanTorchOn;

  /// No description provided for @scanTorchOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off the light'**
  String get scanTorchOff;

  /// No description provided for @scanDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off'**
  String get scanDeniedTitle;

  /// No description provided for @scanDeniedBodyIos.
  ///
  /// In en, this message translates to:
  /// **'Allow NeoCloud to use the camera in Settings, or connect with the server address instead.'**
  String get scanDeniedBodyIos;

  /// No description provided for @scanDeniedBodyAndroid.
  ///
  /// In en, this message translates to:
  /// **'Allow the camera when asked, or turn it on under Settings › Apps › NeoCloud › Permissions. You can also connect with the server address.'**
  String get scanDeniedBodyAndroid;

  /// No description provided for @scanOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get scanOpenSettings;

  /// No description provided for @scanFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The camera didn\'t start'**
  String get scanFailedTitle;

  /// No description provided for @scanFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Close other apps that use the camera and try again.'**
  String get scanFailedBody;

  /// No description provided for @webDavTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect apps (WebDAV)'**
  String get webDavTitle;

  /// No description provided for @webDavDescription.
  ///
  /// In en, this message translates to:
  /// **'Finder, Windows Explorer, rclone and many other apps open NeoCloud as a network drive. They sign in with an app password, not your account password.'**
  String get webDavDescription;

  /// No description provided for @webDavAddress.
  ///
  /// In en, this message translates to:
  /// **'WebDAV address'**
  String get webDavAddress;

  /// No description provided for @webDavPassword.
  ///
  /// In en, this message translates to:
  /// **'App password'**
  String get webDavPassword;

  /// No description provided for @webDavPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'One per app, so you can disconnect each on its own. App passwords are listed above with a WebDAV tag.'**
  String get webDavPasswordHint;

  /// No description provided for @webDavCreatePassword.
  ///
  /// In en, this message translates to:
  /// **'Create app password'**
  String get webDavCreatePassword;

  /// No description provided for @webDavPasswordName.
  ///
  /// In en, this message translates to:
  /// **'Which app is it for?'**
  String get webDavPasswordName;

  /// No description provided for @webDavPasswordDefaultName.
  ///
  /// In en, this message translates to:
  /// **'WebDAV'**
  String get webDavPasswordDefaultName;

  /// No description provided for @webDavPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Your app password'**
  String get webDavPasswordTitle;

  /// No description provided for @webDavPasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter it in the app together with your user name. It is shown only once.'**
  String get webDavPasswordMessage;

  /// No description provided for @webDavRevokeMessage.
  ///
  /// In en, this message translates to:
  /// **'Apps that use this app password can\'t reach your files any more.'**
  String get webDavRevokeMessage;

  /// No description provided for @webDavTag.
  ///
  /// In en, this message translates to:
  /// **'WebDAV'**
  String get webDavTag;

  /// No description provided for @webDavHowTo.
  ///
  /// In en, this message translates to:
  /// **'How to connect common apps'**
  String get webDavHowTo;

  /// No description provided for @webDavHintFinderTitle.
  ///
  /// In en, this message translates to:
  /// **'Finder (macOS)'**
  String get webDavHintFinderTitle;

  /// No description provided for @webDavHintFinder.
  ///
  /// In en, this message translates to:
  /// **'Go › Connect to Server (⌘K), paste the address, then sign in with your user name and an app password.'**
  String get webDavHintFinder;

  /// No description provided for @webDavHintWindowsTitle.
  ///
  /// In en, this message translates to:
  /// **'Windows'**
  String get webDavHintWindowsTitle;

  /// No description provided for @webDavHintWindows.
  ///
  /// In en, this message translates to:
  /// **'In File Explorer, right-click This PC › Map network drive, paste the address and tick “Connect using different credentials”. Needs HTTPS.'**
  String get webDavHintWindows;

  /// No description provided for @webDavHintRcloneTitle.
  ///
  /// In en, this message translates to:
  /// **'rclone'**
  String get webDavHintRcloneTitle;

  /// No description provided for @webDavHintRclone.
  ///
  /// In en, this message translates to:
  /// **'rclone config › New remote › WebDAV, vendor “owncloud”, then the address, user name and app password.'**
  String get webDavHintRclone;

  /// No description provided for @webDavHintObsidianTitle.
  ///
  /// In en, this message translates to:
  /// **'Obsidian'**
  String get webDavHintObsidianTitle;

  /// No description provided for @webDavHintObsidian.
  ///
  /// In en, this message translates to:
  /// **'Install the Remotely Save plugin, choose WebDAV and enter the address, user name and app password.'**
  String get webDavHintObsidian;

  /// No description provided for @webDavHintKeepassTitle.
  ///
  /// In en, this message translates to:
  /// **'KeePassXC and KeePass apps'**
  String get webDavHintKeepassTitle;

  /// No description provided for @webDavHintKeepass.
  ///
  /// In en, this message translates to:
  /// **'Open the database from the mounted drive in KeePassXC; on phones, KeePassDX and Strongbox open WebDAV addresses directly.'**
  String get webDavHintKeepass;

  /// No description provided for @pageImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get pageImport;

  /// No description provided for @pageImportDescription.
  ///
  /// In en, this message translates to:
  /// **'Move your files over from Nextcloud or another WebDAV server.'**
  String get pageImportDescription;

  /// No description provided for @importNextcloudTitle.
  ///
  /// In en, this message translates to:
  /// **'Move from Nextcloud'**
  String get importNextcloudTitle;

  /// No description provided for @importNextcloudDescription.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud copies your files with their folders and dates. Nothing on the other server is changed.'**
  String get importNextcloudDescription;

  /// No description provided for @importServerUrl.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get importServerUrl;

  /// No description provided for @importAppPassword.
  ///
  /// In en, this message translates to:
  /// **'App password'**
  String get importAppPassword;

  /// No description provided for @importAppPasswordHelpLink.
  ///
  /// In en, this message translates to:
  /// **'How do I create an app password?'**
  String get importAppPasswordHelpLink;

  /// No description provided for @importAppPasswordHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'App password in Nextcloud'**
  String get importAppPasswordHelpTitle;

  /// No description provided for @importAppPasswordHelp.
  ///
  /// In en, this message translates to:
  /// **'In Nextcloud, open your avatar › Personal settings › Security. Under “Devices & sessions”, enter a name such as NeoCloud and click “Create new app password”. Copy the password shown and paste it here. NeoCloud keeps it encrypted and deletes it when the import ends.'**
  String get importAppPasswordHelp;

  /// No description provided for @importAppPasswordDocs.
  ///
  /// In en, this message translates to:
  /// **'Nextcloud help'**
  String get importAppPasswordDocs;

  /// No description provided for @importSource.
  ///
  /// In en, this message translates to:
  /// **'Source folder'**
  String get importSource;

  /// No description provided for @importSourceHint.
  ///
  /// In en, this message translates to:
  /// **'The folder on the other server; / takes everything.'**
  String get importSourceHint;

  /// No description provided for @importTarget.
  ///
  /// In en, this message translates to:
  /// **'Import into'**
  String get importTarget;

  /// No description provided for @importChooseFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose folder'**
  String get importChooseFolder;

  /// No description provided for @importTest.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get importTest;

  /// No description provided for @importTestFound.
  ///
  /// In en, this message translates to:
  /// **'Connected. {files} items in this folder, {size} in total.'**
  String importTestFound(String files, String size);

  /// No description provided for @importTestFailed.
  ///
  /// In en, this message translates to:
  /// **'The server could not be read. Check the address, user name and app password.'**
  String get importTestFailed;

  /// No description provided for @importQuotaWarning.
  ///
  /// In en, this message translates to:
  /// **'This won\'t fit: you need {size} more space than your storage has left. The import stops when it is full.'**
  String importQuotaWarning(String size);

  /// No description provided for @importStart.
  ///
  /// In en, this message translates to:
  /// **'Start import'**
  String get importStart;

  /// No description provided for @importStarted.
  ///
  /// In en, this message translates to:
  /// **'Import started. You can leave this page; it keeps running.'**
  String get importStarted;

  /// No description provided for @importJobsTitle.
  ///
  /// In en, this message translates to:
  /// **'Imports'**
  String get importJobsTitle;

  /// No description provided for @importJobsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No imports yet.'**
  String get importJobsEmpty;

  /// No description provided for @importInto.
  ///
  /// In en, this message translates to:
  /// **'Into {folder}'**
  String importInto(String folder);

  /// No description provided for @importFilesOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} files'**
  String importFilesOf(String done, String total);

  /// No description provided for @importFilesDone.
  ///
  /// In en, this message translates to:
  /// **'{done} files'**
  String importFilesDone(String done);

  /// No description provided for @importBytesOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String importBytesOf(String done, String total);

  /// No description provided for @importSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 skipped (already there)} other{{count} skipped (already there)}}'**
  String importSkipped(int count);

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 failed} other{{count} failed}}'**
  String importFailed(int count);

  /// No description provided for @importShowErrors.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 error} other{Show {count} errors}}'**
  String importShowErrors(int count);

  /// No description provided for @importHideErrors.
  ///
  /// In en, this message translates to:
  /// **'Hide errors'**
  String get importHideErrors;

  /// No description provided for @importPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get importPause;

  /// No description provided for @importResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get importResume;

  /// No description provided for @importCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel import'**
  String get importCancel;

  /// No description provided for @importCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this import?'**
  String get importCancelTitle;

  /// No description provided for @importCancelMessage.
  ///
  /// In en, this message translates to:
  /// **'Files copied so far stay in NeoCloud. You can resume later; files already there are skipped.'**
  String get importCancelMessage;

  /// No description provided for @importOpenFolder.
  ///
  /// In en, this message translates to:
  /// **'Open folder'**
  String get importOpenFolder;

  /// No description provided for @importRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from list'**
  String get importRemove;

  /// No description provided for @importStatusQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get importStatusQueued;

  /// No description provided for @importStatusScanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning'**
  String get importStatusScanning;

  /// No description provided for @importStatusRunning.
  ///
  /// In en, this message translates to:
  /// **'Importing'**
  String get importStatusRunning;

  /// No description provided for @importStatusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get importStatusPaused;

  /// No description provided for @importStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get importStatusDone;

  /// No description provided for @importStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get importStatusFailed;

  /// No description provided for @importStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get importStatusCancelled;

  /// No description provided for @filesWelcomeImportBody.
  ///
  /// In en, this message translates to:
  /// **'Import your files with their folders and dates.'**
  String get filesWelcomeImportBody;

  /// No description provided for @filesWelcomeImportAction.
  ///
  /// In en, this message translates to:
  /// **'Import your files'**
  String get filesWelcomeImportAction;

  /// No description provided for @searchFileContents.
  ///
  /// In en, this message translates to:
  /// **'File contents'**
  String get searchFileContents;

  /// No description provided for @searchFileContentsHint.
  ///
  /// In en, this message translates to:
  /// **'Also find files by the words inside them'**
  String get searchFileContentsHint;

  /// No description provided for @searchMatchName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get searchMatchName;

  /// No description provided for @searchMatchContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get searchMatchContent;

  /// No description provided for @searchMatchBoth.
  ///
  /// In en, this message translates to:
  /// **'Name + content'**
  String get searchMatchBoth;

  /// No description provided for @searchSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchSettingsTitle;

  /// No description provided for @searchSettingsContents.
  ///
  /// In en, this message translates to:
  /// **'Search inside my files'**
  String get searchSettingsContents;

  /// No description provided for @searchSettingsContentsHint.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud indexes the text in your documents so search finds the words in them. Turn this off to keep your files out of the index.'**
  String get searchSettingsContentsHint;

  /// No description provided for @searchSettingsContentsOff.
  ///
  /// In en, this message translates to:
  /// **'Searching inside documents isn’t turned on in your NeoCloud yet. Once it is, this decides whether your files are included.'**
  String get searchSettingsContentsOff;

  /// No description provided for @adminSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Full-text search'**
  String get adminSearchTitle;

  /// No description provided for @adminSearchDescription.
  ///
  /// In en, this message translates to:
  /// **'Lets people find files by the words inside them: text, PDF and Office documents. Vault files are never indexed.'**
  String get adminSearchDescription;

  /// No description provided for @adminSearchToggle.
  ///
  /// In en, this message translates to:
  /// **'Full-text search'**
  String get adminSearchToggle;

  /// No description provided for @adminSearchPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Trade-off: the index stores which words each file contains. The text itself is encrypted, but anyone holding the database can tell whether a file contains a given word. Each user can opt out in their settings.'**
  String get adminSearchPrivacy;

  /// No description provided for @adminSearchState.
  ///
  /// In en, this message translates to:
  /// **'Index'**
  String get adminSearchState;

  /// No description provided for @adminSearchOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get adminSearchOff;

  /// No description provided for @adminSearchIndexing.
  ///
  /// In en, this message translates to:
  /// **'Indexing'**
  String get adminSearchIndexing;

  /// No description provided for @adminSearchUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get adminSearchUpToDate;

  /// No description provided for @adminSearchIndexed.
  ///
  /// In en, this message translates to:
  /// **'Indexed files'**
  String get adminSearchIndexed;

  /// No description provided for @adminSearchPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get adminSearchPending;

  /// No description provided for @adminSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get adminSearchFailed;

  /// No description provided for @adminSearchFailedHint.
  ///
  /// In en, this message translates to:
  /// **'Damaged or password-protected files can\'t be read.'**
  String get adminSearchFailedHint;

  /// No description provided for @adminSearchSize.
  ///
  /// In en, this message translates to:
  /// **'Index size'**
  String get adminSearchSize;

  /// No description provided for @adminSearchPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF text'**
  String get adminSearchPdf;

  /// No description provided for @adminSearchPdfFallback.
  ///
  /// In en, this message translates to:
  /// **'Install poppler-utils for better PDF text; the built-in reader is used until then.'**
  String get adminSearchPdfFallback;

  /// No description provided for @adminSearchOffice.
  ///
  /// In en, this message translates to:
  /// **'Office documents'**
  String get adminSearchOffice;

  /// No description provided for @adminSearchToolPdftotext.
  ///
  /// In en, this message translates to:
  /// **'pdftotext'**
  String get adminSearchToolPdftotext;

  /// No description provided for @adminSearchToolAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get adminSearchToolAvailable;

  /// No description provided for @adminSearchToolMissing.
  ///
  /// In en, this message translates to:
  /// **'Not installed'**
  String get adminSearchToolMissing;

  /// No description provided for @adminSearchRebuild.
  ///
  /// In en, this message translates to:
  /// **'Rebuild index'**
  String get adminSearchRebuild;

  /// No description provided for @adminSearchRebuildHint.
  ///
  /// In en, this message translates to:
  /// **'Reads every file again, in the background.'**
  String get adminSearchRebuildHint;

  /// No description provided for @adminSearchRebuildStarted.
  ///
  /// In en, this message translates to:
  /// **'The index is being rebuilt in the background.'**
  String get adminSearchRebuildStarted;

  /// No description provided for @importTargetHint.
  ///
  /// In en, this message translates to:
  /// **'Without a folder, files go into a new “Nextcloud” folder in Home.'**
  String get importTargetHint;

  /// No description provided for @importHostBlocked.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud can’t import from an address on your local network.'**
  String get importHostBlocked;

  /// No description provided for @filesWelcomeDontShowAgain.
  ///
  /// In en, this message translates to:
  /// **'Don’t show again'**
  String get filesWelcomeDontShowAgain;

  /// No description provided for @filesQuickAccessShow.
  ///
  /// In en, this message translates to:
  /// **'Show quick access'**
  String get filesQuickAccessShow;

  /// No description provided for @filesQuickAccessHide.
  ///
  /// In en, this message translates to:
  /// **'Hide quick access'**
  String get filesQuickAccessHide;

  /// No description provided for @adminSafetyAllDone.
  ///
  /// In en, this message translates to:
  /// **'All done'**
  String get adminSafetyAllDone;

  /// No description provided for @adminSafetyProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String adminSafetyProgress(int done, int total);

  /// No description provided for @adminSafetyExpand.
  ///
  /// In en, this message translates to:
  /// **'Show checklist'**
  String get adminSafetyExpand;

  /// No description provided for @adminSafetyCollapse.
  ///
  /// In en, this message translates to:
  /// **'Hide checklist'**
  String get adminSafetyCollapse;

  /// No description provided for @authSignInWithSecurityKey.
  ///
  /// In en, this message translates to:
  /// **'Sign in with security key'**
  String get authSignInWithSecurityKey;

  /// No description provided for @authOrContinueWith.
  ///
  /// In en, this message translates to:
  /// **'or continue with'**
  String get authOrContinueWith;

  /// No description provided for @passkeyWebOnly.
  ///
  /// In en, this message translates to:
  /// **'Security keys are only available in the NeoCloud web app.'**
  String get passkeyWebOnly;

  /// No description provided for @passkeyNoneProvided.
  ///
  /// In en, this message translates to:
  /// **'No security key was provided.'**
  String get passkeyNoneProvided;

  /// No description provided for @passkeyPromptDismissed.
  ///
  /// In en, this message translates to:
  /// **'Security key prompt was dismissed.'**
  String get passkeyPromptDismissed;

  /// No description provided for @passkeyAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'That security key is already registered on this account.'**
  String get passkeyAlreadyRegistered;

  /// No description provided for @passkeyCouldNotBeUsed.
  ///
  /// In en, this message translates to:
  /// **'The security key could not be used.'**
  String get passkeyCouldNotBeUsed;

  /// No description provided for @passkeySignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Security key sign-in could not be started.'**
  String get passkeySignInFailed;

  /// No description provided for @passkeyRegistrationFailed.
  ///
  /// In en, this message translates to:
  /// **'The security key registration could not be started.'**
  String get passkeyRegistrationFailed;

  /// No description provided for @passkeysTitle.
  ///
  /// In en, this message translates to:
  /// **'Security keys'**
  String get passkeysTitle;

  /// No description provided for @passkeysDescription.
  ///
  /// In en, this message translates to:
  /// **'Sign in with a hardware key or passkey instead of your password. A key that asks for a PIN or fingerprint also replaces your two-factor code.'**
  String get passkeysDescription;

  /// No description provided for @passkeysNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get passkeysNone;

  /// No description provided for @passkeysRegistered.
  ///
  /// In en, this message translates to:
  /// **'{count} registered'**
  String passkeysRegistered(int count);

  /// No description provided for @passkeyAdd.
  ///
  /// In en, this message translates to:
  /// **'Add security key'**
  String get passkeyAdd;

  /// No description provided for @passkeyNameOptional.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get passkeyNameOptional;

  /// No description provided for @passkeyNameHint.
  ///
  /// In en, this message translates to:
  /// **'YubiKey, MacBook Touch ID, …'**
  String get passkeyNameHint;

  /// No description provided for @passkeyDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Security key {number}'**
  String passkeyDefaultName(int number);

  /// No description provided for @passkeyRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename security key'**
  String get passkeyRenameTitle;

  /// No description provided for @passkeyName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get passkeyName;

  /// No description provided for @passkeyRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get passkeyRemove;

  /// No description provided for @settingsPasskeyRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove “{name}”?'**
  String settingsPasskeyRemoveTitle(String name);

  /// No description provided for @settingsPasskeyRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'This key can no longer sign in to your account. Keep at least one other way in.'**
  String get settingsPasskeyRemoveMessage;

  /// No description provided for @passkeyAddedLastUsed.
  ///
  /// In en, this message translates to:
  /// **'Added {added} · Last used {lastUsed}'**
  String passkeyAddedLastUsed(String added, String lastUsed);

  /// No description provided for @passkeyNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get passkeyNotRecorded;

  /// No description provided for @passkeyNeverUsed.
  ///
  /// In en, this message translates to:
  /// **'Never used'**
  String get passkeyNeverUsed;

  /// No description provided for @passkeyUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This device cannot register security keys. Open NeoCloud in a browser over HTTPS to add one.'**
  String get passkeyUnsupported;

  /// No description provided for @passkeyAddInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Security keys and passkeys are added in the NeoCloud web app in a browser. Keys added there are listed here, and you can rename or remove them.'**
  String get passkeyAddInBrowser;

  /// No description provided for @navSharedWithMe.
  ///
  /// In en, this message translates to:
  /// **'Shared with me'**
  String get navSharedWithMe;

  /// No description provided for @sharedWithMeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Files and folders other people on NeoCloud shared with you.'**
  String get sharedWithMeSubtitle;

  /// No description provided for @sharedWithMeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing shared with you yet'**
  String get sharedWithMeEmpty;

  /// No description provided for @sharedWithMeEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'When someone shares a file or folder with you, it shows up here.'**
  String get sharedWithMeEmptySubtitle;

  /// No description provided for @sharedBy.
  ///
  /// In en, this message translates to:
  /// **'Shared by {owner}'**
  String sharedBy(String owner);

  /// No description provided for @sharedByCanEdit.
  ///
  /// In en, this message translates to:
  /// **'Shared by {owner} · you can edit'**
  String sharedByCanEdit(String owner);

  /// No description provided for @sharedByReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Shared by {owner} · view only'**
  String sharedByReadOnly(String owner);

  /// No description provided for @sharedWithPeople.
  ///
  /// In en, this message translates to:
  /// **'Shared with people'**
  String get sharedWithPeople;

  /// No description provided for @sharedLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave share'**
  String get sharedLeave;

  /// No description provided for @sharedLeaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'You will no longer see “{name}”. Only {owner} can share it with you again.'**
  String sharedLeaveConfirm(String name, String owner);

  /// No description provided for @sharedSaveToMyFiles.
  ///
  /// In en, this message translates to:
  /// **'Save to my files'**
  String get sharedSaveToMyFiles;

  /// No description provided for @sharedSavedToMyFiles.
  ///
  /// In en, this message translates to:
  /// **'“{name}” copied to your files.'**
  String sharedSavedToMyFiles(String name);

  /// No description provided for @sharedReadOnlyError.
  ///
  /// In en, this message translates to:
  /// **'This folder is shared with you to view only.'**
  String get sharedReadOnlyError;

  /// No description provided for @sharedBoundaryError.
  ///
  /// In en, this message translates to:
  /// **'Items can’t be moved into or out of a shared folder. Copy them instead.'**
  String get sharedBoundaryError;

  /// No description provided for @sharedRootError.
  ///
  /// In en, this message translates to:
  /// **'The shared folder itself belongs to its owner.'**
  String get sharedRootError;

  /// No description provided for @sharedZipMixedError.
  ///
  /// In en, this message translates to:
  /// **'Download your own files and shared files separately.'**
  String get sharedZipMixedError;

  /// No description provided for @sharePeopleTitle.
  ///
  /// In en, this message translates to:
  /// **'Share with people'**
  String get sharePeopleTitle;

  /// No description provided for @sharePeopleHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter the exact email address or username of someone who uses this NeoCloud.'**
  String get sharePeopleHelp;

  /// No description provided for @sharePublicLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Public link'**
  String get sharePublicLinkTitle;

  /// No description provided for @memberRecipientHint.
  ///
  /// In en, this message translates to:
  /// **'Email address or username'**
  String get memberRecipientHint;

  /// No description provided for @memberAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get memberAdd;

  /// No description provided for @memberCanView.
  ///
  /// In en, this message translates to:
  /// **'Can view'**
  String get memberCanView;

  /// No description provided for @memberCanEdit.
  ///
  /// In en, this message translates to:
  /// **'Can edit'**
  String get memberCanEdit;

  /// No description provided for @memberChange.
  ///
  /// In en, this message translates to:
  /// **'Change access'**
  String get memberChange;

  /// No description provided for @memberRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove access'**
  String get memberRemove;

  /// No description provided for @memberExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get memberExpired;

  /// No description provided for @membersEmpty.
  ///
  /// In en, this message translates to:
  /// **'Not shared with anyone yet.'**
  String get membersEmpty;

  /// No description provided for @memberNotFound.
  ///
  /// In en, this message translates to:
  /// **'No account found that this can be shared with. Check the exact email address or username.'**
  String get memberNotFound;

  /// No description provided for @memberAlreadyAdded.
  ///
  /// In en, this message translates to:
  /// **'Already shared with this person.'**
  String get memberAlreadyAdded;

  /// No description provided for @authOrUsePassword.
  ///
  /// In en, this message translates to:
  /// **'or use your password'**
  String get authOrUsePassword;

  /// No description provided for @qrLoginScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan with NeoCloud on your phone'**
  String get qrLoginScanTitle;

  /// No description provided for @qrLoginScanBody.
  ///
  /// In en, this message translates to:
  /// **'Open the NeoCloud app on a signed-in phone and tap Scan QR code.'**
  String get qrLoginScanBody;

  /// No description provided for @qrLoginRefreshesIn.
  ///
  /// In en, this message translates to:
  /// **'New code in {seconds}s'**
  String qrLoginRefreshesIn(int seconds);

  /// No description provided for @qrLoginPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing code…'**
  String get qrLoginPreparing;

  /// No description provided for @qrLoginNewCode.
  ///
  /// In en, this message translates to:
  /// **'New code'**
  String get qrLoginNewCode;

  /// No description provided for @qrLoginShowCode.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your phone'**
  String get qrLoginShowCode;

  /// No description provided for @qrLoginWaitingTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your phone'**
  String get qrLoginWaitingTitle;

  /// No description provided for @qrLoginWaitingBody.
  ///
  /// In en, this message translates to:
  /// **'Approve the sign-in on your phone to continue here.'**
  String get qrLoginWaitingBody;

  /// No description provided for @qrLoginSigningInOn.
  ///
  /// In en, this message translates to:
  /// **'Signing in on'**
  String get qrLoginSigningInOn;

  /// No description provided for @qrLoginFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get qrLoginFrom;

  /// No description provided for @qrLoginWaitingForApproval.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get qrLoginWaitingForApproval;

  /// No description provided for @qrLoginCancelAndUsePassword.
  ///
  /// In en, this message translates to:
  /// **'Cancel and use password'**
  String get qrLoginCancelAndUsePassword;

  /// No description provided for @qrLoginCouldNotStart.
  ///
  /// In en, this message translates to:
  /// **'The QR code couldn\'t be prepared.'**
  String get qrLoginCouldNotStart;

  /// No description provided for @qrLoginRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many QR codes in a short time. Wait a moment, then try again.'**
  String get qrLoginRateLimited;

  /// No description provided for @qrLoginDeclinedOnPhone.
  ///
  /// In en, this message translates to:
  /// **'The sign-in was declined on the phone.'**
  String get qrLoginDeclinedOnPhone;

  /// No description provided for @qrLoginExpired.
  ///
  /// In en, this message translates to:
  /// **'That code expired. Scan the new one.'**
  String get qrLoginExpired;

  /// No description provided for @scanQrSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in a browser or approve a device'**
  String get scanQrSubtitle;

  /// No description provided for @scanAnyHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the QR code on the other device'**
  String get scanAnyHint;

  /// No description provided for @qrLoginApproveTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve sign-in?'**
  String get qrLoginApproveTitle;

  /// No description provided for @qrLoginApproveHint.
  ///
  /// In en, this message translates to:
  /// **'Only approve if you started this sign-in yourself. It will be signed in as {account}.'**
  String qrLoginApproveHint(String account);

  /// No description provided for @qrLoginApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get qrLoginApprove;

  /// No description provided for @qrLoginDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get qrLoginDecline;

  /// No description provided for @qrLoginRequestedAt.
  ///
  /// In en, this message translates to:
  /// **'Requested {time}'**
  String qrLoginRequestedAt(String time);

  /// No description provided for @qrLoginPreviewExpired.
  ///
  /// In en, this message translates to:
  /// **'This request has expired. Show a new code on the other device.'**
  String get qrLoginPreviewExpired;

  /// No description provided for @qrLoginPreviewUsed.
  ///
  /// In en, this message translates to:
  /// **'This request has already been used.'**
  String get qrLoginPreviewUsed;

  /// No description provided for @qrLoginApproved.
  ///
  /// In en, this message translates to:
  /// **'{device} is signed in.'**
  String qrLoginApproved(String device);

  /// No description provided for @qrLoginDeclined.
  ///
  /// In en, this message translates to:
  /// **'Sign-in declined.'**
  String get qrLoginDeclined;

  /// No description provided for @qrLoginCouldNotApprove.
  ///
  /// In en, this message translates to:
  /// **'The sign-in couldn\'t be approved.'**
  String get qrLoginCouldNotApprove;

  /// No description provided for @scanOtherServer.
  ///
  /// In en, this message translates to:
  /// **'This code belongs to another server ({server}).'**
  String scanOtherServer(String server);

  /// No description provided for @cameraOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Back up your photos?'**
  String get cameraOfferTitle;

  /// No description provided for @cameraOfferBody.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud can upload new photos and videos from this phone automatically, encrypted like every other file.'**
  String get cameraOfferBody;

  /// No description provided for @cameraOfferSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get cameraOfferSetUp;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @connectWithBrowser.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the browser'**
  String get connectWithBrowser;

  /// No description provided for @connectChangeServer.
  ///
  /// In en, this message translates to:
  /// **'Change server'**
  String get connectChangeServer;

  /// No description provided for @signInInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong username, email or password.'**
  String get signInInvalidCredentials;

  /// No description provided for @signInInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'That code isn\'t right. Check your authenticator app and try again.'**
  String get signInInvalidCode;

  /// No description provided for @signInLockedMinutes.
  ///
  /// In en, this message translates to:
  /// **'Too many failed sign-in attempts for this account. Try again in {minutes} min.'**
  String signInLockedMinutes(int minutes);

  /// No description provided for @signInLockedSeconds.
  ///
  /// In en, this message translates to:
  /// **'Too many failed sign-in attempts for this account. Try again in {seconds} s.'**
  String signInLockedSeconds(int seconds);

  /// No description provided for @signInRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a few minutes, then try again.'**
  String get signInRateLimited;

  /// No description provided for @confirmLockedMinutes.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong passwords or codes for this account. Try again in {minutes} min.'**
  String confirmLockedMinutes(int minutes);

  /// No description provided for @confirmLockedSeconds.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong passwords or codes for this account. Try again in {seconds} s.'**
  String confirmLockedSeconds(int seconds);

  /// No description provided for @passkeyConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'A security key signs in on its own and stays when you change your password, so confirm it\'s you first.'**
  String get passkeyConfirmMessage;

  /// No description provided for @approvalNeedsServerUpdate.
  ///
  /// In en, this message translates to:
  /// **'Approving sign-ins in the app isn\'t available yet. Approve in a browser where you\'re signed in instead.'**
  String get approvalNeedsServerUpdate;

  /// No description provided for @serverUpdateNeeded.
  ///
  /// In en, this message translates to:
  /// **'This feature isn\'t available yet.'**
  String get serverUpdateNeeded;

  /// No description provided for @approvalNeedsPhone.
  ///
  /// In en, this message translates to:
  /// **'Approve sign-ins from the NeoCloud phone app or a browser where you\'re signed in.'**
  String get approvalNeedsPhone;

  /// No description provided for @connectReadyToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Ready to sign in'**
  String get connectReadyToSignIn;

  /// No description provided for @connectEnterAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter an address manually'**
  String get connectEnterAddress;

  /// No description provided for @connectEnterAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Your server\'s address, such as cloud.example.com'**
  String get connectEnterAddressHint;

  /// No description provided for @connectServerAddress.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud server address'**
  String get connectServerAddress;

  /// No description provided for @connectConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get connectConnecting;

  /// No description provided for @connectToThisServer.
  ///
  /// In en, this message translates to:
  /// **'Connect to this server'**
  String get connectToThisServer;

  /// No description provided for @connectForgetServerBody.
  ///
  /// In en, this message translates to:
  /// **'Remove this server from the list? You can still enter its address.'**
  String get connectForgetServerBody;

  /// No description provided for @authSigningInTo.
  ///
  /// In en, this message translates to:
  /// **'Signing in to {host}'**
  String authSigningInTo(String host);

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authForgotPasswordAskAdmin.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password? Ask the person who runs your NeoCloud to reset it.'**
  String get authForgotPasswordAskAdmin;

  /// No description provided for @authPhoneSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to NeoCloud'**
  String get authPhoneSignInTitle;

  /// No description provided for @authPhoneSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scan the code on a signed-in computer, or use your password.'**
  String get authPhoneSignInSubtitle;

  /// No description provided for @aiPage.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get aiPage;

  /// No description provided for @aiPageDescription.
  ///
  /// In en, this message translates to:
  /// **'Let AI suggest names, folders and tags for your files.'**
  String get aiPageDescription;

  /// No description provided for @aiOptInTitle.
  ///
  /// In en, this message translates to:
  /// **'AI features'**
  String get aiOptInTitle;

  /// No description provided for @aiOptIn.
  ///
  /// In en, this message translates to:
  /// **'Use AI features'**
  String get aiOptIn;

  /// No description provided for @aiPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'When AI looks at a file, its name, text and preview are sent to the AI service. Files in a vault never are, and nothing changes until you approve a suggestion.'**
  String get aiPrivacyNote;

  /// No description provided for @aiModelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Models'**
  String get aiModelsTitle;

  /// No description provided for @aiModelsDescription.
  ///
  /// In en, this message translates to:
  /// **'Which AI model handles each kind of work. Auto picks the best one available.'**
  String get aiModelsDescription;

  /// No description provided for @aiRoleText.
  ///
  /// In en, this message translates to:
  /// **'Everyday tasks'**
  String get aiRoleText;

  /// No description provided for @aiRoleTextDescription.
  ///
  /// In en, this message translates to:
  /// **'Names, tags and sorting.'**
  String get aiRoleTextDescription;

  /// No description provided for @aiRoleSmart.
  ///
  /// In en, this message translates to:
  /// **'Summaries'**
  String get aiRoleSmart;

  /// No description provided for @aiRoleSmartDescription.
  ///
  /// In en, this message translates to:
  /// **'Summaries and questions about a file.'**
  String get aiRoleSmartDescription;

  /// No description provided for @aiRoleVision.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get aiRoleVision;

  /// No description provided for @aiRoleVisionDescription.
  ///
  /// In en, this message translates to:
  /// **'Reads photos, screenshots and scans. Only models that can see images.'**
  String get aiRoleVisionDescription;

  /// No description provided for @aiRoleEmbedding.
  ///
  /// In en, this message translates to:
  /// **'Similar files'**
  String get aiRoleEmbedding;

  /// No description provided for @aiRoleEmbeddingDescription.
  ///
  /// In en, this message translates to:
  /// **'Finds similar files and folders for sorting.'**
  String get aiRoleEmbeddingDescription;

  /// No description provided for @aiRoleNotReady.
  ///
  /// In en, this message translates to:
  /// **'No model is available for this yet.'**
  String get aiRoleNotReady;

  /// No description provided for @aiAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get aiAuto;

  /// No description provided for @aiAutoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The best available model'**
  String get aiAutoSubtitle;

  /// No description provided for @aiSelectModel.
  ///
  /// In en, this message translates to:
  /// **'Select {name}'**
  String aiSelectModel(String name);

  /// No description provided for @aiSearchModels.
  ///
  /// In en, this message translates to:
  /// **'Search…'**
  String get aiSearchModels;

  /// No description provided for @aiNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\"'**
  String aiNoResults(String query);

  /// No description provided for @aiNoModelsForRole.
  ///
  /// In en, this message translates to:
  /// **'No model can do this yet.'**
  String get aiNoModelsForRole;

  /// No description provided for @aiAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get aiAll;

  /// No description provided for @aiOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get aiOther;

  /// No description provided for @aiProviderCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom OpenAI-compatible'**
  String get aiProviderCustom;

  /// No description provided for @aiGranted.
  ///
  /// In en, this message translates to:
  /// **'Granted'**
  String get aiGranted;

  /// No description provided for @aiGrantedHint.
  ///
  /// In en, this message translates to:
  /// **'This model was unlocked just for you. It is switched off for everyone else.'**
  String get aiGrantedHint;

  /// No description provided for @aiByokTag.
  ///
  /// In en, this message translates to:
  /// **'Your key'**
  String get aiByokTag;

  /// No description provided for @aiPriceFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get aiPriceFree;

  /// No description provided for @aiPriceUnknown.
  ///
  /// In en, this message translates to:
  /// **'Price unknown'**
  String get aiPriceUnknown;

  /// No description provided for @aiPricePerMillion.
  ///
  /// In en, this message translates to:
  /// **'\${price} / 1M input'**
  String aiPricePerMillion(String price);

  /// No description provided for @aiNoModelTitle.
  ///
  /// In en, this message translates to:
  /// **'AI isn\'t set up yet'**
  String get aiNoModelTitle;

  /// No description provided for @aiNoModelBody.
  ///
  /// In en, this message translates to:
  /// **'Ask the person who runs your NeoCloud, or use your own NeoRouter account or API key under Advanced.'**
  String get aiNoModelBody;

  /// No description provided for @aiNoModelAdminHint.
  ///
  /// In en, this message translates to:
  /// **'Set up AI for everyone in Admin, or use your own NeoRouter account or API key under Advanced.'**
  String get aiNoModelAdminHint;

  /// No description provided for @aiOpenAdmin.
  ///
  /// In en, this message translates to:
  /// **'Open Admin'**
  String get aiOpenAdmin;

  /// No description provided for @aiDisabledTitle.
  ///
  /// In en, this message translates to:
  /// **'AI is turned off'**
  String get aiDisabledTitle;

  /// No description provided for @aiDisabledBody.
  ///
  /// In en, this message translates to:
  /// **'AI features aren\'t turned on. Ask the person who runs your NeoCloud if you\'d like to use them.'**
  String get aiDisabledBody;

  /// No description provided for @aiDisabledAdminHint.
  ///
  /// In en, this message translates to:
  /// **'AI features aren\'t turned on. You can turn them on for everyone in Admin.'**
  String get aiDisabledAdminHint;

  /// No description provided for @aiNotAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'AI isn\'t available yet'**
  String get aiNotAvailableTitle;

  /// No description provided for @aiNotAvailableBody.
  ///
  /// In en, this message translates to:
  /// **'This feature isn\'t available yet.'**
  String get aiNotAvailableBody;

  /// No description provided for @aiAdminNotAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'AI isn\'t available on this server'**
  String get aiAdminNotAvailableTitle;

  /// No description provided for @aiAdminNotAvailableBody.
  ///
  /// In en, this message translates to:
  /// **'Update NeoCloud on the server to use AI features.'**
  String get aiAdminNotAvailableBody;

  /// No description provided for @aiFeaturesTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get aiFeaturesTitle;

  /// No description provided for @aiFeaturesDescription.
  ///
  /// In en, this message translates to:
  /// **'What AI may suggest. You review every suggestion before anything changes.'**
  String get aiFeaturesDescription;

  /// No description provided for @aiFeatureNames.
  ///
  /// In en, this message translates to:
  /// **'Suggest names'**
  String get aiFeatureNames;

  /// No description provided for @aiFeatureNamesDescription.
  ///
  /// In en, this message translates to:
  /// **'For files with meaningless names like IMG_1234 or scan.pdf.'**
  String get aiFeatureNamesDescription;

  /// No description provided for @aiFeatureFolders.
  ///
  /// In en, this message translates to:
  /// **'Suggest folders'**
  String get aiFeatureFolders;

  /// No description provided for @aiFeatureFoldersDescription.
  ///
  /// In en, this message translates to:
  /// **'Where a file belongs among your existing folders.'**
  String get aiFeatureFoldersDescription;

  /// No description provided for @aiFeatureSummaries.
  ///
  /// In en, this message translates to:
  /// **'Summaries'**
  String get aiFeatureSummaries;

  /// No description provided for @aiFeatureSummariesDescription.
  ///
  /// In en, this message translates to:
  /// **'A short summary in a file\'s details.'**
  String get aiFeatureSummariesDescription;

  /// No description provided for @aiFeatureOnUpload.
  ///
  /// In en, this message translates to:
  /// **'On upload'**
  String get aiFeatureOnUpload;

  /// No description provided for @aiFeatureOnUploadDescription.
  ///
  /// In en, this message translates to:
  /// **'Suggest for new files as they arrive.'**
  String get aiFeatureOnUploadDescription;

  /// No description provided for @aiNamingTemplate.
  ///
  /// In en, this message translates to:
  /// **'Naming template'**
  String get aiNamingTemplate;

  /// No description provided for @aiNamingTemplateDescription.
  ///
  /// In en, this message translates to:
  /// **'How suggested names are built from the date, issuer and subject the AI finds.'**
  String get aiNamingTemplateDescription;

  /// No description provided for @aiUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'AI usage this month'**
  String get aiUsageTitle;

  /// No description provided for @aiUsageOf.
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit} tokens'**
  String aiUsageOf(String used, String limit);

  /// No description provided for @aiUsageUnlimited.
  ///
  /// In en, this message translates to:
  /// **'{used} tokens · no limit'**
  String aiUsageUnlimited(String used);

  /// No description provided for @aiUsagePercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% used · resets on the 1st'**
  String aiUsagePercent(int percent);

  /// No description provided for @aiUsageNoLimit.
  ///
  /// In en, this message translates to:
  /// **'No monthly limit'**
  String get aiUsageNoLimit;

  /// No description provided for @aiAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get aiAdvanced;

  /// No description provided for @aiAdvancedDescription.
  ///
  /// In en, this message translates to:
  /// **'Models, your own NeoRouter account and API keys.'**
  String get aiAdvancedDescription;

  /// No description provided for @aiByokTitle.
  ///
  /// In en, this message translates to:
  /// **'Your own AI service'**
  String get aiByokTitle;

  /// No description provided for @aiByokDescription.
  ///
  /// In en, this message translates to:
  /// **'Use your own NeoRouter account or API keys for your AI features. Keys are stored encrypted and never shown again.'**
  String get aiByokDescription;

  /// No description provided for @aiByokNoProviders.
  ///
  /// In en, this message translates to:
  /// **'There\'s nothing to connect yet.'**
  String get aiByokNoProviders;

  /// No description provided for @aiByokUsingYourKey.
  ///
  /// In en, this message translates to:
  /// **'Using your key'**
  String get aiByokUsingYourKey;

  /// No description provided for @aiNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'Not set up'**
  String get aiNotSetUp;

  /// No description provided for @aiUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get aiUpdate;

  /// No description provided for @aiConnectEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Connect endpoint'**
  String get aiConnectEndpoint;

  /// No description provided for @aiAddKey.
  ///
  /// In en, this message translates to:
  /// **'Add key'**
  String get aiAddKey;

  /// No description provided for @aiRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get aiRemove;

  /// No description provided for @aiRemoveKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {provider} key?'**
  String aiRemoveKeyTitle(String provider);

  /// No description provided for @aiRemoveKeyBody.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud stops using your {provider} key. This can’t be undone.'**
  String aiRemoveKeyBody(String provider);

  /// No description provided for @aiKeyRemoved.
  ///
  /// In en, this message translates to:
  /// **'{provider} key removed.'**
  String aiKeyRemoved(String provider);

  /// No description provided for @aiEnterKeyFirst.
  ///
  /// In en, this message translates to:
  /// **'Enter an API key first.'**
  String get aiEnterKeyFirst;

  /// No description provided for @aiConnectionGood.
  ///
  /// In en, this message translates to:
  /// **'Connection looks good.'**
  String get aiConnectionGood;

  /// No description provided for @aiCouldNotConnect.
  ///
  /// In en, this message translates to:
  /// **'Could not connect.'**
  String get aiCouldNotConnect;

  /// No description provided for @aiKeyRequired.
  ///
  /// In en, this message translates to:
  /// **'An API key is required.'**
  String get aiKeyRequired;

  /// No description provided for @aiBaseUrlRequired.
  ///
  /// In en, this message translates to:
  /// **'A base URL is required for this endpoint.'**
  String get aiBaseUrlRequired;

  /// No description provided for @aiCustomEndpointTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect a custom endpoint'**
  String get aiCustomEndpointTitle;

  /// No description provided for @aiCustomEndpointBody.
  ///
  /// In en, this message translates to:
  /// **'Point NeoCloud at any OpenAI-compatible Chat Completions API, such as a self-hosted model or another hosted service.'**
  String get aiCustomEndpointBody;

  /// No description provided for @aiYourKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your {provider} key'**
  String aiYourKeyTitle(String provider);

  /// No description provided for @aiYourKeyBody.
  ///
  /// In en, this message translates to:
  /// **'Paste your {provider} API key below. It’s stored encrypted and only used for your own AI features.'**
  String aiYourKeyBody(String provider);

  /// No description provided for @aiNameOptional.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get aiNameOptional;

  /// No description provided for @aiNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. My own model'**
  String get aiNameHint;

  /// No description provided for @aiBaseUrl.
  ///
  /// In en, this message translates to:
  /// **'Base URL'**
  String get aiBaseUrl;

  /// No description provided for @aiBaseUrlOptional.
  ///
  /// In en, this message translates to:
  /// **'Base URL (optional)'**
  String get aiBaseUrlOptional;

  /// No description provided for @aiBaseUrlHelper.
  ///
  /// In en, this message translates to:
  /// **'Must be reachable on the public internet. Local and private network addresses aren\'t allowed.'**
  String get aiBaseUrlHelper;

  /// No description provided for @aiApiKey.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get aiApiKey;

  /// No description provided for @aiTestConnection.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get aiTestConnection;

  /// No description provided for @aiByokLimitsNote.
  ///
  /// In en, this message translates to:
  /// **'The monthly AI limit doesn\'t apply to models running on your own key.'**
  String get aiByokLimitsNote;

  /// No description provided for @aiShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get aiShow;

  /// No description provided for @aiHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get aiHide;

  /// No description provided for @aiNeoRouterConnected.
  ///
  /// In en, this message translates to:
  /// **'NeoRouter is connected.'**
  String get aiNeoRouterConnected;

  /// No description provided for @aiNeoRouterDisconnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect NeoRouter?'**
  String get aiNeoRouterDisconnectTitle;

  /// No description provided for @aiNeoRouterDisconnectBody.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud stops using this NeoRouter. To withdraw its key as well, revoke it under API keys in NeoRouter.'**
  String get aiNeoRouterDisconnectBody;

  /// No description provided for @aiNeoRouterWaiting.
  ///
  /// In en, this message translates to:
  /// **'Approve NeoCloud in NeoRouter. It shows the code {code}.'**
  String aiNeoRouterWaiting(String code);

  /// No description provided for @aiNeoRouterOpenAgain.
  ///
  /// In en, this message translates to:
  /// **'Open again'**
  String get aiNeoRouterOpenAgain;

  /// No description provided for @aiNeoRouterServerInUse.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud already uses a NeoRouter for everyone. Connect your own NeoRouter account to use your own models and limit.'**
  String get aiNeoRouterServerInUse;

  /// No description provided for @aiNeoRouterUserDescription.
  ///
  /// In en, this message translates to:
  /// **'Use your own NeoRouter account for the work you pick under Manage.'**
  String get aiNeoRouterUserDescription;

  /// No description provided for @aiNeoRouterServerDescription.
  ///
  /// In en, this message translates to:
  /// **'Connect your NeoRouter once and every account here uses it for the work switched on under Manage.'**
  String get aiNeoRouterServerDescription;

  /// No description provided for @aiNeoRouterUnreachable.
  ///
  /// In en, this message translates to:
  /// **'NeoRouter cannot be reached right now.'**
  String get aiNeoRouterUnreachable;

  /// No description provided for @aiNeoRouterConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect NeoRouter'**
  String get aiNeoRouterConnect;

  /// No description provided for @aiNeoRouterAddress.
  ///
  /// In en, this message translates to:
  /// **'NeoRouter address'**
  String get aiNeoRouterAddress;

  /// No description provided for @aiNeoRouterRoleChat.
  ///
  /// In en, this message translates to:
  /// **'Text and vision'**
  String get aiNeoRouterRoleChat;

  /// No description provided for @aiNeoRouterRoleEmbeddings.
  ///
  /// In en, this message translates to:
  /// **'Similarity search'**
  String get aiNeoRouterRoleEmbeddings;

  /// No description provided for @aiNeoRouterRoleTranscription.
  ///
  /// In en, this message translates to:
  /// **'Speech to text'**
  String get aiNeoRouterRoleTranscription;

  /// No description provided for @aiNeoRouterRoleImages.
  ///
  /// In en, this message translates to:
  /// **'Image generation'**
  String get aiNeoRouterRoleImages;

  /// No description provided for @aiNeoRouterModelCount.
  ///
  /// In en, this message translates to:
  /// **'{count} available in your NeoRouter'**
  String aiNeoRouterModelCount(int count);

  /// No description provided for @aiNeoRouterNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'{count} in your NeoRouter, but NeoCloud’s key may not use them yet (for example paid ones). Allow them for NeoCloud under API keys in NeoRouter.'**
  String aiNeoRouterNotAllowed(int count);

  /// No description provided for @aiNeoRouterNoModels.
  ///
  /// In en, this message translates to:
  /// **'Nothing available in your NeoRouter yet.'**
  String get aiNeoRouterNoModels;

  /// No description provided for @aiNeoRouterCancelled.
  ///
  /// In en, this message translates to:
  /// **'The sign-in was cancelled.'**
  String get aiNeoRouterCancelled;

  /// No description provided for @aiNeoRouterExpired.
  ///
  /// In en, this message translates to:
  /// **'This sign-in expired. Start again.'**
  String get aiNeoRouterExpired;

  /// No description provided for @aiNeoRouterFailed.
  ///
  /// In en, this message translates to:
  /// **'NeoRouter didn\'t approve the sign-in.'**
  String get aiNeoRouterFailed;

  /// No description provided for @aiNeoRouterCouldNotOpen.
  ///
  /// In en, this message translates to:
  /// **'NeoRouter couldn\'t be opened. Use Open again.'**
  String get aiNeoRouterCouldNotOpen;

  /// No description provided for @aiConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get aiConnect;

  /// No description provided for @aiConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get aiConnected;

  /// No description provided for @aiManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get aiManage;

  /// No description provided for @aiAdminTitle.
  ///
  /// In en, this message translates to:
  /// **'AI features'**
  String get aiAdminTitle;

  /// No description provided for @aiAdminDescription.
  ///
  /// In en, this message translates to:
  /// **'Suggestions for names and folders, for accounts that opt in. Vault files are never processed.'**
  String get aiAdminDescription;

  /// No description provided for @aiAdminEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable AI features'**
  String get aiAdminEnable;

  /// No description provided for @aiAdminEnableDescription.
  ///
  /// In en, this message translates to:
  /// **'Each account still turns them on for itself in Settings → AI.'**
  String get aiAdminEnableDescription;

  /// No description provided for @aiAdminBudget.
  ///
  /// In en, this message translates to:
  /// **'Monthly token budget'**
  String get aiAdminBudget;

  /// No description provided for @aiAdminBudgetDescription.
  ///
  /// In en, this message translates to:
  /// **'Per account, unless an account has its own under Users. Empty means no limit.'**
  String get aiAdminBudgetDescription;

  /// No description provided for @aiBudgetInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number of tokens.'**
  String get aiBudgetInvalid;

  /// No description provided for @aiNoLimit.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get aiNoLimit;

  /// No description provided for @aiProvidersTitle.
  ///
  /// In en, this message translates to:
  /// **'Server provider credentials'**
  String get aiProvidersTitle;

  /// No description provided for @aiProvidersDescription.
  ///
  /// In en, this message translates to:
  /// **'API keys and endpoints for AI providers. They are shared by every account on this server; accounts can still add their own keys in Settings → AI.'**
  String get aiProvidersDescription;

  /// No description provided for @aiProvidersSetCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} set'**
  String aiProvidersSetCount(int count, int total);

  /// No description provided for @aiProvidersEmpty.
  ///
  /// In en, this message translates to:
  /// **'This server reports no provider settings.'**
  String get aiProvidersEmpty;

  /// No description provided for @aiSet.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get aiSet;

  /// No description provided for @aiNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get aiNotSet;

  /// No description provided for @aiReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get aiReplace;

  /// No description provided for @aiChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get aiChange;

  /// No description provided for @aiSetUrl.
  ///
  /// In en, this message translates to:
  /// **'Set URL'**
  String get aiSetUrl;

  /// No description provided for @aiEndpointUrl.
  ///
  /// In en, this message translates to:
  /// **'Endpoint URL'**
  String get aiEndpointUrl;

  /// No description provided for @aiUrl.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get aiUrl;

  /// No description provided for @aiClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear {name}?'**
  String aiClearTitle(String name);

  /// No description provided for @aiClearUrlBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the address for every account on this server.'**
  String get aiClearUrlBody;

  /// No description provided for @aiClearKeyBody.
  ///
  /// In en, this message translates to:
  /// **'Every account on this server loses this shared key. Accounts that added their own key keep using it.'**
  String get aiClearKeyBody;

  /// No description provided for @aiCleared.
  ///
  /// In en, this message translates to:
  /// **'{name} cleared.'**
  String aiCleared(String name);

  /// No description provided for @aiSavedName.
  ///
  /// In en, this message translates to:
  /// **'{name} saved.'**
  String aiSavedName(String name);

  /// No description provided for @aiPasteAKey.
  ///
  /// In en, this message translates to:
  /// **'Paste a key.'**
  String get aiPasteAKey;

  /// No description provided for @aiEnterAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter an address.'**
  String get aiEnterAddress;

  /// No description provided for @aiUrlInvalid.
  ///
  /// In en, this message translates to:
  /// **'The address must be an http:// or https:// address.'**
  String get aiUrlInvalid;

  /// No description provided for @aiPasteNewKey.
  ///
  /// In en, this message translates to:
  /// **'Paste a new key to replace {hint}'**
  String aiPasteNewKey(String hint);

  /// No description provided for @aiPasteTheKey.
  ///
  /// In en, this message translates to:
  /// **'Paste the key'**
  String get aiPasteTheKey;

  /// No description provided for @aiProviderUrlBody.
  ///
  /// In en, this message translates to:
  /// **'Every account on this server uses this address for {name}.'**
  String aiProviderUrlBody(String name);

  /// No description provided for @aiProviderKeyBody.
  ///
  /// In en, this message translates to:
  /// **'Used by every account on this server that has no key of its own. It is never shown again after saving.'**
  String get aiProviderKeyBody;

  /// No description provided for @aiModelAvailability.
  ///
  /// In en, this message translates to:
  /// **'Model availability'**
  String get aiModelAvailability;

  /// No description provided for @aiModelAvailabilityDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose which models every account on this server can pick and run. While any model is switched off, models that providers add later start switched off too.'**
  String get aiModelAvailabilityDescription;

  /// No description provided for @aiAutoEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable new models automatically'**
  String get aiAutoEnable;

  /// No description provided for @aiAutoEnableHint.
  ///
  /// In en, this message translates to:
  /// **'When off, models a provider adds later stay disabled until you enable them.'**
  String get aiAutoEnableHint;

  /// No description provided for @aiSearchModelsOrProviders.
  ///
  /// In en, this message translates to:
  /// **'Search models or providers'**
  String get aiSearchModelsOrProviders;

  /// No description provided for @aiFilterEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get aiFilterEnabled;

  /// No description provided for @aiFilterDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get aiFilterDisabled;

  /// No description provided for @aiShownCount.
  ///
  /// In en, this message translates to:
  /// **'{count} shown'**
  String aiShownCount(int count);

  /// No description provided for @aiEnableAll.
  ///
  /// In en, this message translates to:
  /// **'Enable all'**
  String get aiEnableAll;

  /// No description provided for @aiEnableShown.
  ///
  /// In en, this message translates to:
  /// **'Enable shown'**
  String get aiEnableShown;

  /// No description provided for @aiDisableAll.
  ///
  /// In en, this message translates to:
  /// **'Disable all'**
  String get aiDisableAll;

  /// No description provided for @aiDisableShown.
  ///
  /// In en, this message translates to:
  /// **'Disable shown'**
  String get aiDisableShown;

  /// No description provided for @aiCollapseAll.
  ///
  /// In en, this message translates to:
  /// **'Collapse all'**
  String get aiCollapseAll;

  /// No description provided for @aiExpandAll.
  ///
  /// In en, this message translates to:
  /// **'Expand all'**
  String get aiExpandAll;

  /// No description provided for @aiNoModelsYet.
  ///
  /// In en, this message translates to:
  /// **'Add a provider credential first. Its models show up here once the provider answers.'**
  String get aiNoModelsYet;

  /// No description provided for @aiNoModelMatches.
  ///
  /// In en, this message translates to:
  /// **'No model matches \"{query}\".'**
  String aiNoModelMatches(String query);

  /// No description provided for @aiUnsavedChanges.
  ///
  /// In en, this message translates to:
  /// **'{count} unsaved changes'**
  String aiUnsavedChanges(int count);

  /// No description provided for @aiDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get aiDiscard;

  /// No description provided for @aiSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get aiSaveChanges;

  /// No description provided for @aiModelsSaved.
  ///
  /// In en, this message translates to:
  /// **'Model availability saved.'**
  String get aiModelsSaved;

  /// No description provided for @aiEnabledCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} enabled'**
  String aiEnabledCount(int count, int total);

  /// No description provided for @aiKindVision.
  ///
  /// In en, this message translates to:
  /// **'Vision'**
  String get aiKindVision;

  /// No description provided for @aiKindEmbedding.
  ///
  /// In en, this message translates to:
  /// **'Embedding'**
  String get aiKindEmbedding;

  /// No description provided for @aiKindTranscription.
  ///
  /// In en, this message translates to:
  /// **'Speech'**
  String get aiKindTranscription;

  /// No description provided for @aiAdminUsageDescription.
  ///
  /// In en, this message translates to:
  /// **'Metadata only: who used which model and how many tokens, never what was sent.'**
  String get aiAdminUsageDescription;

  /// No description provided for @aiUsageRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get aiUsageRequests;

  /// No description provided for @aiUsageTokens.
  ///
  /// In en, this message translates to:
  /// **'Tokens'**
  String get aiUsageTokens;

  /// No description provided for @aiUsageErrors.
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get aiUsageErrors;

  /// No description provided for @aiUsageAccounts.
  ///
  /// In en, this message translates to:
  /// **'Busiest accounts'**
  String get aiUsageAccounts;

  /// No description provided for @aiUsageModels.
  ///
  /// In en, this message translates to:
  /// **'Busiest models'**
  String get aiUsageModels;

  /// No description provided for @aiUsageNone.
  ///
  /// In en, this message translates to:
  /// **'No AI use this month yet.'**
  String get aiUsageNone;

  /// No description provided for @aiTokenCount.
  ///
  /// In en, this message translates to:
  /// **'{count} tokens'**
  String aiTokenCount(String count);

  /// No description provided for @aiAdminUserMenu.
  ///
  /// In en, this message translates to:
  /// **'AI models and budget'**
  String get aiAdminUserMenu;

  /// No description provided for @aiAdminUserTitle.
  ///
  /// In en, this message translates to:
  /// **'AI · {name}'**
  String aiAdminUserTitle(String name);

  /// No description provided for @aiAdminUserSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved AI settings for {name}'**
  String aiAdminUserSaved(String name);

  /// No description provided for @aiUserBudgetDefault.
  ///
  /// In en, this message translates to:
  /// **'Server default'**
  String get aiUserBudgetDefault;

  /// No description provided for @aiUserBudgetCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get aiUserBudgetCustom;

  /// No description provided for @aiUserBudgetDefaultValue.
  ///
  /// In en, this message translates to:
  /// **'Server default: {value}'**
  String aiUserBudgetDefaultValue(String value);

  /// No description provided for @aiTokensPerMonth.
  ///
  /// In en, this message translates to:
  /// **'Tokens per month'**
  String get aiTokensPerMonth;

  /// No description provided for @aiExtraModels.
  ///
  /// In en, this message translates to:
  /// **'Extra models'**
  String get aiExtraModels;

  /// No description provided for @aiExtraModelsIntro.
  ///
  /// In en, this message translates to:
  /// **'These models are switched off for everyone. Tick the ones {name} may use anyway. Their use still counts toward this account\'s budget.'**
  String aiExtraModelsIntro(String name);

  /// No description provided for @aiExtraModelsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No models are switched off for everyone, so there is nothing extra to grant.'**
  String get aiExtraModelsEmpty;

  /// No description provided for @aiAdminTabProviders.
  ///
  /// In en, this message translates to:
  /// **'Providers'**
  String get aiAdminTabProviders;

  /// No description provided for @aiAdminTabModels.
  ///
  /// In en, this message translates to:
  /// **'Models'**
  String get aiAdminTabModels;

  /// No description provided for @aiRoleRequestedUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your choice isn’t available right now, so another model is used.'**
  String get aiRoleRequestedUnavailable;

  /// No description provided for @aiFeatureTags.
  ///
  /// In en, this message translates to:
  /// **'Suggest tags'**
  String get aiFeatureTags;

  /// No description provided for @aiFeatureTagsDescription.
  ///
  /// In en, this message translates to:
  /// **'Tags from a file’s content, like invoice or contract.'**
  String get aiFeatureTagsDescription;

  /// No description provided for @aiFeatureAutoApply.
  ///
  /// In en, this message translates to:
  /// **'Apply high-confidence suggestions automatically'**
  String get aiFeatureAutoApply;

  /// No description provided for @aiFeatureAutoApplyDescription.
  ///
  /// In en, this message translates to:
  /// **'Otherwise every suggestion waits for you. Never creates folders. Each applied change can be undone.'**
  String get aiFeatureAutoApplyDescription;

  /// No description provided for @aiUsageFeatures.
  ///
  /// In en, this message translates to:
  /// **'By feature'**
  String get aiUsageFeatures;

  /// No description provided for @aiErrorDisabled.
  ///
  /// In en, this message translates to:
  /// **'AI features aren\'t turned on.'**
  String get aiErrorDisabled;

  /// No description provided for @aiErrorNotOptedIn.
  ///
  /// In en, this message translates to:
  /// **'Turn on AI features in Settings → AI first.'**
  String get aiErrorNotOptedIn;

  /// No description provided for @aiErrorBudget.
  ///
  /// In en, this message translates to:
  /// **'This month’s AI budget is used up. It resets on the 1st.'**
  String get aiErrorBudget;

  /// No description provided for @aiErrorNoModel.
  ///
  /// In en, this message translates to:
  /// **'No AI model is available right now.'**
  String get aiErrorNoModel;

  /// No description provided for @aiErrorProvider.
  ///
  /// In en, this message translates to:
  /// **'The AI service didn’t answer properly. Try again later.'**
  String get aiErrorProvider;

  /// No description provided for @aiErrorVault.
  ///
  /// In en, this message translates to:
  /// **'Files in a vault are never sent to AI.'**
  String get aiErrorVault;

  /// No description provided for @aiErrorExcluded.
  ///
  /// In en, this message translates to:
  /// **'This folder is excluded from AI.'**
  String get aiErrorExcluded;

  /// No description provided for @aiErrorUrlNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This address isn’t allowed. Use one on the public internet.'**
  String get aiErrorUrlNotAllowed;

  /// No description provided for @aiFolderExclude.
  ///
  /// In en, this message translates to:
  /// **'Exclude from AI'**
  String get aiFolderExclude;

  /// No description provided for @aiFolderInclude.
  ///
  /// In en, this message translates to:
  /// **'Include in AI'**
  String get aiFolderInclude;

  /// No description provided for @aiFolderExcluded.
  ///
  /// In en, this message translates to:
  /// **'{name} is excluded from AI.'**
  String aiFolderExcluded(String name);

  /// No description provided for @aiFolderIncluded.
  ///
  /// In en, this message translates to:
  /// **'{name} is included in AI again.'**
  String aiFolderIncluded(String name);

  /// No description provided for @aiFolderExcludedTag.
  ///
  /// In en, this message translates to:
  /// **'excluded from AI'**
  String get aiFolderExcludedTag;

  /// No description provided for @aiReviewNav.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get aiReviewNav;

  /// No description provided for @aiReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get aiReviewTitle;

  /// No description provided for @aiReviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'AI suggestions wait here until you decide. Nothing changes before you accept, and everything accepted can be undone.'**
  String get aiReviewSubtitle;

  /// No description provided for @aiReviewTabNames.
  ///
  /// In en, this message translates to:
  /// **'Names'**
  String get aiReviewTabNames;

  /// No description provided for @aiReviewTabFolders.
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get aiReviewTabFolders;

  /// No description provided for @aiReviewTabTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get aiReviewTabTags;

  /// No description provided for @aiAcceptHigh.
  ///
  /// In en, this message translates to:
  /// **'Accept all high-confidence ({count})'**
  String aiAcceptHigh(int count);

  /// No description provided for @aiAcceptHighTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Accept 1 high-confidence suggestion?} other{Accept {count} high-confidence suggestions?}}'**
  String aiAcceptHighTitle(int count);

  /// No description provided for @aiAcceptHighBody.
  ///
  /// In en, this message translates to:
  /// **'The high-confidence suggestions on this tab are applied at once. Moves into new folders always wait for you. You can undo them right after.'**
  String get aiAcceptHighBody;

  /// No description provided for @aiAcceptHighFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 suggestion couldn’t be applied; it stays in the list.} other{{count} suggestions couldn’t be applied; they stay in the list.}}'**
  String aiAcceptHighFailed(int count);

  /// No description provided for @aiAcceptedMany.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 suggestion accepted} other{{count} suggestions accepted}}'**
  String aiAcceptedMany(int count);

  /// No description provided for @aiAcceptedRename.
  ///
  /// In en, this message translates to:
  /// **'Renamed to “{name}”'**
  String aiAcceptedRename(String name);

  /// No description provided for @aiAcceptedMove.
  ///
  /// In en, this message translates to:
  /// **'Moved to {folder}'**
  String aiAcceptedMove(String folder);

  /// No description provided for @aiAcceptedTags.
  ///
  /// In en, this message translates to:
  /// **'Tags added to “{name}”'**
  String aiAcceptedTags(String name);

  /// No description provided for @aiAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get aiAccept;

  /// No description provided for @aiReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get aiReject;

  /// No description provided for @aiEditName.
  ///
  /// In en, this message translates to:
  /// **'Use another name'**
  String get aiEditName;

  /// No description provided for @aiEditFolder.
  ///
  /// In en, this message translates to:
  /// **'Move somewhere else'**
  String get aiEditFolder;

  /// No description provided for @aiEditTags.
  ///
  /// In en, this message translates to:
  /// **'Edit tags'**
  String get aiEditTags;

  /// No description provided for @aiTagsLabel.
  ///
  /// In en, this message translates to:
  /// **'Tags, separated by commas'**
  String get aiTagsLabel;

  /// No description provided for @aiTierHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get aiTierHigh;

  /// No description provided for @aiTierMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get aiTierMedium;

  /// No description provided for @aiTierLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get aiTierLow;

  /// No description provided for @aiConfidence.
  ///
  /// In en, this message translates to:
  /// **'{percent} % confident'**
  String aiConfidence(int percent);

  /// No description provided for @aiSourceAi.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get aiSourceAi;

  /// No description provided for @aiSourceRule.
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get aiSourceRule;

  /// No description provided for @aiSourceModel.
  ///
  /// In en, this message translates to:
  /// **'Suggested by {model}'**
  String aiSourceModel(String model);

  /// No description provided for @aiSourceRuleHint.
  ///
  /// In en, this message translates to:
  /// **'One of your sorting rules matched; no model was asked.'**
  String get aiSourceRuleHint;

  /// No description provided for @aiNewFolder.
  ///
  /// In en, this message translates to:
  /// **'new folder'**
  String get aiNewFolder;

  /// No description provided for @aiCleanupBanner.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 empty folder created by AI} other{{count} empty folders created by AI}}'**
  String aiCleanupBanner(int count);

  /// No description provided for @aiCleanupRecentBanner.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 empty folder from the last 7 days} other{{count} empty folders from the last 7 days}}'**
  String aiCleanupRecentBanner(int count);

  /// No description provided for @aiCleanupRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get aiCleanupRemove;

  /// No description provided for @aiCleanupRecentAction.
  ///
  /// In en, this message translates to:
  /// **'Remove empty folders'**
  String get aiCleanupRecentAction;

  /// No description provided for @aiCleanupTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove empty folders?'**
  String get aiCleanupTitle;

  /// No description provided for @aiCleanupBodyAi.
  ///
  /// In en, this message translates to:
  /// **'AI created these folders and they are empty now. They go to the trash.'**
  String get aiCleanupBodyAi;

  /// No description provided for @aiCleanupBodyRecent.
  ///
  /// In en, this message translates to:
  /// **'These empty folders at the top level were created in the last 7 days. Choose the ones to remove; they go to the trash.'**
  String get aiCleanupBodyRecent;

  /// No description provided for @aiCleanupDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 folder moved to the trash} other{{count} folders moved to the trash}}'**
  String aiCleanupDone(int count);

  /// No description provided for @aiFileTypesTitle.
  ///
  /// In en, this message translates to:
  /// **'File types'**
  String get aiFileTypesTitle;

  /// No description provided for @aiFileTypesDescription.
  ///
  /// In en, this message translates to:
  /// **'AI leaves files of the types you switch off alone: no names, tags, folders or summaries.'**
  String get aiFileTypesDescription;

  /// No description provided for @aiFileTypesChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose formats'**
  String get aiFileTypesChoose;

  /// No description provided for @aiFileTypesSome.
  ///
  /// In en, this message translates to:
  /// **'{on} of {total} formats'**
  String aiFileTypesSome(int on, int total);

  /// No description provided for @aiFileTypeImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get aiFileTypeImages;

  /// No description provided for @aiFileTypeVideos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get aiFileTypeVideos;

  /// No description provided for @aiFileTypeDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get aiFileTypeDocuments;

  /// No description provided for @aiFileTypeSpreadsheets.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheets'**
  String get aiFileTypeSpreadsheets;

  /// No description provided for @aiFileTypePresentations.
  ///
  /// In en, this message translates to:
  /// **'Presentations'**
  String get aiFileTypePresentations;

  /// No description provided for @aiFileTypeArchives.
  ///
  /// In en, this message translates to:
  /// **'Archives'**
  String get aiFileTypeArchives;

  /// No description provided for @aiFileTypeAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get aiFileTypeAudio;

  /// No description provided for @aiFileTypeCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get aiFileTypeCode;

  /// No description provided for @aiFileTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get aiFileTypeOther;

  /// No description provided for @aiFileTypeOtherDescription.
  ///
  /// In en, this message translates to:
  /// **'Every format not listed above'**
  String get aiFileTypeOtherDescription;

  /// No description provided for @aiShowLow.
  ///
  /// In en, this message translates to:
  /// **'Show low-confidence ({count})'**
  String aiShowLow(int count);

  /// No description provided for @aiHideLow.
  ///
  /// In en, this message translates to:
  /// **'Hide low-confidence'**
  String get aiHideLow;

  /// No description provided for @aiLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get aiLoadMore;

  /// No description provided for @aiReviewEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to review'**
  String get aiReviewEmptyTitle;

  /// No description provided for @aiReviewEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'New suggestions appear here. Ask for some from a file’s ⋯ menu, or with Organize this folder.'**
  String get aiReviewEmptyBody;

  /// No description provided for @aiReviewOffTitle.
  ///
  /// In en, this message translates to:
  /// **'AI is off for you'**
  String get aiReviewOffTitle;

  /// No description provided for @aiReviewOffBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on AI features in Settings › AI to get suggestions for names, folders and tags.'**
  String get aiReviewOffBody;

  /// No description provided for @aiOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get aiOpenSettings;

  /// No description provided for @aiOpenReview.
  ///
  /// In en, this message translates to:
  /// **'Open Review'**
  String get aiOpenReview;

  /// No description provided for @aiSuggestionStale.
  ///
  /// In en, this message translates to:
  /// **'The file changed since this was suggested, so the suggestion was removed.'**
  String get aiSuggestionStale;

  /// No description provided for @aiSuggestionDecided.
  ///
  /// In en, this message translates to:
  /// **'This suggestion was already decided elsewhere.'**
  String get aiSuggestionDecided;

  /// No description provided for @aiUndoConflict.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Can’t undo: the file changed since.} other{{count} changes can’t be undone: the files changed since.}}'**
  String aiUndoConflict(int count);

  /// No description provided for @aiRuleProposalTitle.
  ///
  /// In en, this message translates to:
  /// **'Always move {type} from {issuer} to {folder}?'**
  String aiRuleProposalTitle(String type, String issuer, String folder);

  /// No description provided for @aiRuleProposalBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You accepted 1 move like this.} other{You accepted {count} moves like this. A rule does it without asking AI.}}'**
  String aiRuleProposalBody(int count);

  /// No description provided for @aiCreateRule.
  ///
  /// In en, this message translates to:
  /// **'Create rule'**
  String get aiCreateRule;

  /// No description provided for @aiDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get aiDismiss;

  /// No description provided for @aiRuleCreated.
  ///
  /// In en, this message translates to:
  /// **'Rule created. Find it under Settings › AI.'**
  String get aiRuleCreated;

  /// No description provided for @aiSuggestionChip.
  ///
  /// In en, this message translates to:
  /// **'AI suggestion'**
  String get aiSuggestionChip;

  /// No description provided for @aiSuggestionChipHint.
  ///
  /// In en, this message translates to:
  /// **'Show the AI suggestion'**
  String get aiSuggestionChipHint;

  /// No description provided for @aiSuggestionTitle.
  ///
  /// In en, this message translates to:
  /// **'AI suggestion'**
  String get aiSuggestionTitle;

  /// No description provided for @aiMenu.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get aiMenu;

  /// No description provided for @aiSuggestName.
  ///
  /// In en, this message translates to:
  /// **'Suggest a name'**
  String get aiSuggestName;

  /// No description provided for @aiSuggestFolder.
  ///
  /// In en, this message translates to:
  /// **'Suggest a folder'**
  String get aiSuggestFolder;

  /// No description provided for @aiSuggestNames.
  ///
  /// In en, this message translates to:
  /// **'Suggest names'**
  String get aiSuggestNames;

  /// No description provided for @aiSuggestFolders.
  ///
  /// In en, this message translates to:
  /// **'Suggest folders'**
  String get aiSuggestFolders;

  /// No description provided for @aiSuggestTags.
  ///
  /// In en, this message translates to:
  /// **'Suggest tags'**
  String get aiSuggestTags;

  /// No description provided for @aiSummarize.
  ///
  /// In en, this message translates to:
  /// **'Summarize'**
  String get aiSummarize;

  /// No description provided for @aiRequested.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Asked AI for a suggestion. It appears in Review.} other{Asked AI about {count} files. Suggestions appear in Review.}}'**
  String aiRequested(int count);

  /// No description provided for @aiNothingSuggested.
  ///
  /// In en, this message translates to:
  /// **'AI has no suggestion for “{name}”.'**
  String aiNothingSuggested(String name);

  /// No description provided for @aiOrganizeFolder.
  ///
  /// In en, this message translates to:
  /// **'Organize this folder…'**
  String get aiOrganizeFolder;

  /// No description provided for @aiOrganizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Organize “{name}”'**
  String aiOrganizeTitle(String name);

  /// No description provided for @aiOrganizeIntro.
  ///
  /// In en, this message translates to:
  /// **'AI looks at every file in this folder and its subfolders and suggests what you pick. You decide each suggestion in Review.'**
  String get aiOrganizeIntro;

  /// No description provided for @aiOrganizeNames.
  ///
  /// In en, this message translates to:
  /// **'Names for files with meaningless names'**
  String get aiOrganizeNames;

  /// No description provided for @aiOrganizeFolders.
  ///
  /// In en, this message translates to:
  /// **'A better folder for each file'**
  String get aiOrganizeFolders;

  /// No description provided for @aiOrganizeTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get aiOrganizeTags;

  /// No description provided for @aiOrganizeKindOff.
  ///
  /// In en, this message translates to:
  /// **'Off in Settings › AI'**
  String get aiOrganizeKindOff;

  /// No description provided for @aiOrganizeNote.
  ///
  /// In en, this message translates to:
  /// **'Vaults and folders excluded from AI are skipped. Up to 5,000 files.'**
  String get aiOrganizeNote;

  /// No description provided for @aiOrganizeStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get aiOrganizeStart;

  /// No description provided for @aiOrganizeRunning.
  ///
  /// In en, this message translates to:
  /// **'AI is looking at the files…'**
  String get aiOrganizeRunning;

  /// No description provided for @aiOrganizeDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get aiOrganizeDone;

  /// No description provided for @aiOrganizeQueued.
  ///
  /// In en, this message translates to:
  /// **'Waiting to start…'**
  String get aiOrganizeQueued;

  /// No description provided for @aiOrganizeProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} files'**
  String aiOrganizeProgress(int done, int total);

  /// No description provided for @aiOrganizeSkipped.
  ///
  /// In en, this message translates to:
  /// **'{skipped} skipped, {failed} failed'**
  String aiOrganizeSkipped(int skipped, int failed);

  /// No description provided for @aiOrganizePaused.
  ///
  /// In en, this message translates to:
  /// **'The work is paused for now.'**
  String get aiOrganizePaused;

  /// No description provided for @aiOrganizeWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 suggestion is waiting in Review.} other{{count} suggestions are waiting in Review.}}'**
  String aiOrganizeWaiting(int count);

  /// No description provided for @aiOrganizeNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to suggest: these files look fine.'**
  String get aiOrganizeNothing;

  /// No description provided for @aiOrganizeBackground.
  ///
  /// In en, this message translates to:
  /// **'You can close this; the work goes on and suggestions arrive in Review.'**
  String get aiOrganizeBackground;

  /// No description provided for @aiSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get aiSummaryTitle;

  /// No description provided for @aiSummaryWorking.
  ///
  /// In en, this message translates to:
  /// **'Summarizing…'**
  String get aiSummaryWorking;

  /// No description provided for @aiSummaryRefresh.
  ///
  /// In en, this message translates to:
  /// **'Summarize again'**
  String get aiSummaryRefresh;

  /// No description provided for @aiSummaryBy.
  ///
  /// In en, this message translates to:
  /// **'Written by {model}'**
  String aiSummaryBy(String model);

  /// No description provided for @aiSummaryByAi.
  ///
  /// In en, this message translates to:
  /// **'Written by AI'**
  String get aiSummaryByAi;

  /// No description provided for @aiDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'AI details'**
  String get aiDetailsTitle;

  /// No description provided for @aiTagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get aiTagsTitle;

  /// No description provided for @aiFieldsTitle.
  ///
  /// In en, this message translates to:
  /// **'Read from the file'**
  String get aiFieldsTitle;

  /// No description provided for @aiFieldsBy.
  ///
  /// In en, this message translates to:
  /// **'Read by {model}'**
  String aiFieldsBy(String model);

  /// No description provided for @aiFieldType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get aiFieldType;

  /// No description provided for @aiFieldIssuer.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get aiFieldIssuer;

  /// No description provided for @aiFieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get aiFieldDate;

  /// No description provided for @aiFieldSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get aiFieldSubject;

  /// No description provided for @aiFieldAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get aiFieldAmount;

  /// No description provided for @aiFieldCaption.
  ///
  /// In en, this message translates to:
  /// **'Caption'**
  String get aiFieldCaption;

  /// No description provided for @aiDocTypeInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get aiDocTypeInvoice;

  /// No description provided for @aiDocTypeReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get aiDocTypeReceipt;

  /// No description provided for @aiDocTypeContract.
  ///
  /// In en, this message translates to:
  /// **'Contract'**
  String get aiDocTypeContract;

  /// No description provided for @aiDocTypePayslip.
  ///
  /// In en, this message translates to:
  /// **'Payslip'**
  String get aiDocTypePayslip;

  /// No description provided for @aiDocTypeLetter.
  ///
  /// In en, this message translates to:
  /// **'Letter'**
  String get aiDocTypeLetter;

  /// No description provided for @aiDocTypeStatement.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get aiDocTypeStatement;

  /// No description provided for @aiDocTypeCertificate.
  ///
  /// In en, this message translates to:
  /// **'Certificate'**
  String get aiDocTypeCertificate;

  /// No description provided for @aiDocTypeManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get aiDocTypeManual;

  /// No description provided for @aiDocTypeReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get aiDocTypeReport;

  /// No description provided for @aiDocTypeNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get aiDocTypeNotes;

  /// No description provided for @aiDocTypePresentation.
  ///
  /// In en, this message translates to:
  /// **'Presentation'**
  String get aiDocTypePresentation;

  /// No description provided for @aiDocTypeSpreadsheet.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheet'**
  String get aiDocTypeSpreadsheet;

  /// No description provided for @aiDocTypeScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Screenshot'**
  String get aiDocTypeScreenshot;

  /// No description provided for @aiDocTypePhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get aiDocTypePhoto;

  /// No description provided for @aiDocTypeScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get aiDocTypeScan;

  /// No description provided for @aiDocTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get aiDocTypeOther;

  /// No description provided for @aiFeatureNewTags.
  ///
  /// In en, this message translates to:
  /// **'Suggest new tags'**
  String get aiFeatureNewTags;

  /// No description provided for @aiFeatureNewTagsDescription.
  ///
  /// In en, this message translates to:
  /// **'Otherwise AI only uses tags you already have.'**
  String get aiFeatureNewTagsDescription;

  /// No description provided for @aiFeatureNewFolders.
  ///
  /// In en, this message translates to:
  /// **'Suggest new folders'**
  String get aiFeatureNewFolders;

  /// No description provided for @aiFeatureNewFoldersDescription.
  ///
  /// In en, this message translates to:
  /// **'Lets AI propose a folder that doesn’t exist yet when at least three files belong in it. It is created only when you accept.'**
  String get aiFeatureNewFoldersDescription;

  /// No description provided for @aiReviewSettingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Suggestions to review'**
  String get aiReviewSettingsLabel;

  /// No description provided for @aiReviewSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing waiting right now.} =1{1 suggestion is waiting.} other{{count} suggestions are waiting.}}'**
  String aiReviewSettingsDescription(int count);

  /// No description provided for @aiRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Sorting rules'**
  String get aiRulesTitle;

  /// No description provided for @aiRulesDescription.
  ///
  /// In en, this message translates to:
  /// **'Checked before any model: a file that matches every condition of a rule is suggested for its folder.'**
  String get aiRulesDescription;

  /// No description provided for @aiRulesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No rules yet. Review offers one after you accept a few similar moves.'**
  String get aiRulesEmpty;

  /// No description provided for @aiRuleAdd.
  ///
  /// In en, this message translates to:
  /// **'Add rule'**
  String get aiRuleAdd;

  /// No description provided for @aiRuleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit rule'**
  String get aiRuleEdit;

  /// No description provided for @aiRuleName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get aiRuleName;

  /// No description provided for @aiRuleWhen.
  ///
  /// In en, this message translates to:
  /// **'When a file is'**
  String get aiRuleWhen;

  /// No description provided for @aiRuleAnyType.
  ///
  /// In en, this message translates to:
  /// **'Any type'**
  String get aiRuleAnyType;

  /// No description provided for @aiRuleExtension.
  ///
  /// In en, this message translates to:
  /// **'Extension'**
  String get aiRuleExtension;

  /// No description provided for @aiRulePattern.
  ///
  /// In en, this message translates to:
  /// **'Name pattern (* and ?)'**
  String get aiRulePattern;

  /// No description provided for @aiRuleTarget.
  ///
  /// In en, this message translates to:
  /// **'Move it to'**
  String get aiRuleTarget;

  /// No description provided for @aiRuleChooseFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose folder'**
  String get aiRuleChooseFolder;

  /// No description provided for @aiRuleSummary.
  ///
  /// In en, this message translates to:
  /// **'{conditions} → {folder}'**
  String aiRuleSummary(String conditions, String folder);

  /// No description provided for @aiRuleNeedsName.
  ///
  /// In en, this message translates to:
  /// **'Give the rule a name.'**
  String get aiRuleNeedsName;

  /// No description provided for @aiRuleNeedsCondition.
  ///
  /// In en, this message translates to:
  /// **'Set at least one condition.'**
  String get aiRuleNeedsCondition;

  /// No description provided for @aiRuleNeedsFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose the folder files go to.'**
  String get aiRuleNeedsFolder;

  /// No description provided for @aiRuleDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete rule?'**
  String get aiRuleDeleteTitle;

  /// No description provided for @aiRuleDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'“{name}” stops sorting files. Suggestions it already made stay.'**
  String aiRuleDeleteBody(String name);

  /// No description provided for @aiErrorFeatureOff.
  ///
  /// In en, this message translates to:
  /// **'This AI feature is turned off in Settings › AI.'**
  String get aiErrorFeatureOff;

  /// No description provided for @aiErrorNoContent.
  ///
  /// In en, this message translates to:
  /// **'There is no text in this file to work with.'**
  String get aiErrorNoContent;

  /// No description provided for @aiErrorTooManyFiles.
  ///
  /// In en, this message translates to:
  /// **'That folder has too many files for one go. Pick a smaller folder.'**
  String get aiErrorTooManyFiles;

  /// No description provided for @aiErrorTargetNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'AI can’t put files there: it is a vault or excluded from AI.'**
  String get aiErrorTargetNotAllowed;

  /// No description provided for @aiErrorShareBoundary.
  ///
  /// In en, this message translates to:
  /// **'That move would change who can see the file, so AI doesn’t make it.'**
  String get aiErrorShareBoundary;

  /// No description provided for @aiErrorNotUndoable.
  ///
  /// In en, this message translates to:
  /// **'This change can’t be undone.'**
  String get aiErrorNotUndoable;

  /// No description provided for @photosNav.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photosNav;

  /// No description provided for @photosEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No photos yet'**
  String get photosEmptyTitle;

  /// No description provided for @photosEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Photos and videos you keep in NeoCloud show up here, newest first.'**
  String get photosEmptyBody;

  /// No description provided for @photosEmptyBackup.
  ///
  /// In en, this message translates to:
  /// **'Back up this phone'**
  String get photosEmptyBackup;

  /// No description provided for @photosEmptyOpenFiles.
  ///
  /// In en, this message translates to:
  /// **'Go to Files'**
  String get photosEmptyOpenFiles;

  /// No description provided for @photosLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your photos.'**
  String get photosLoadFailed;

  /// No description provided for @photosSorting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Sorting 1 new photo by date…} other{Sorting {count} new photos by date…}}'**
  String photosSorting(int count);

  /// No description provided for @photosBackupOff.
  ///
  /// In en, this message translates to:
  /// **'Backup is off'**
  String get photosBackupOff;

  /// No description provided for @photosBackupTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get photosBackupTurnOn;

  /// No description provided for @photosToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get photosToday;

  /// No description provided for @photosSortingSection.
  ///
  /// In en, this message translates to:
  /// **'Sorting new photos…'**
  String get photosSortingSection;

  /// No description provided for @photosUnknownDate.
  ///
  /// In en, this message translates to:
  /// **'Unknown date'**
  String get photosUnknownDate;

  /// No description provided for @photosYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get photosYesterday;

  /// No description provided for @photosZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Bigger photos'**
  String get photosZoomIn;

  /// No description provided for @photosZoomOut.
  ///
  /// In en, this message translates to:
  /// **'More photos at once'**
  String get photosZoomOut;

  /// No description provided for @photosSelectGroup.
  ///
  /// In en, this message translates to:
  /// **'Select all here'**
  String get photosSelectGroup;

  /// No description provided for @photosBlurOn.
  ///
  /// In en, this message translates to:
  /// **'Blur photos'**
  String get photosBlurOn;

  /// No description provided for @photosBlurOff.
  ///
  /// In en, this message translates to:
  /// **'Show photos sharp'**
  String get photosBlurOff;

  /// No description provided for @photosShareOne.
  ///
  /// In en, this message translates to:
  /// **'Pick one photo to share a link to it.'**
  String get photosShareOne;

  /// No description provided for @photosPhotoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This photo can’t be shown.'**
  String get photosPhotoUnavailable;

  /// No description provided for @photosLocalOnPhone.
  ///
  /// In en, this message translates to:
  /// **'On this phone'**
  String get photosLocalOnPhone;

  /// No description provided for @photosLocalBackUp.
  ///
  /// In en, this message translates to:
  /// **'Back up to NeoCloud'**
  String get photosLocalBackUp;

  /// No description provided for @photosLocalBackedUp.
  ///
  /// In en, this message translates to:
  /// **'Backed up'**
  String get photosLocalBackedUp;

  /// No description provided for @photosLocalChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get photosLocalChecking;

  /// No description provided for @photosLocalBackingUp.
  ///
  /// In en, this message translates to:
  /// **'Backing up…'**
  String get photosLocalBackingUp;

  /// No description provided for @photosLocalSignIn.
  ///
  /// In en, this message translates to:
  /// **'Connect to NeoCloud to back this up.'**
  String get photosLocalSignIn;

  /// No description provided for @photosLocalBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t back this up. Try again.'**
  String get photosLocalBackupFailed;

  /// No description provided for @aiMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get aiMoreActions;

  /// No description provided for @aiAcceptAllTab.
  ///
  /// In en, this message translates to:
  /// **'Accept all on this tab'**
  String get aiAcceptAllTab;

  /// No description provided for @aiRejectAllTab.
  ///
  /// In en, this message translates to:
  /// **'Reject all on this tab'**
  String get aiRejectAllTab;

  /// No description provided for @aiAcceptAllTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Accept 1 suggestion?} other{Accept {count} suggestions?}}'**
  String aiAcceptAllTitle(int count);

  /// No description provided for @aiAcceptAllBody.
  ///
  /// In en, this message translates to:
  /// **'Every suggestion on this tab is applied at once. You can undo them right after.'**
  String get aiAcceptAllBody;

  /// No description provided for @aiRejectAllTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Reject 1 suggestion?} other{Reject {count} suggestions?}}'**
  String aiRejectAllTitle(int count);

  /// No description provided for @aiRejectAllBody.
  ///
  /// In en, this message translates to:
  /// **'Every suggestion on this tab is dismissed. Your files stay as they are.'**
  String get aiRejectAllBody;

  /// No description provided for @aiRejectedMany.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 suggestion rejected} other{{count} suggestions rejected}}'**
  String aiRejectedMany(int count);

  /// No description provided for @duplicatesTab.
  ///
  /// In en, this message translates to:
  /// **'Duplicates'**
  String get duplicatesTab;

  /// No description provided for @duplicatesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Copies of the same file and photos that look alike. Remove the extras to free up space.'**
  String get duplicatesSubtitle;

  /// No description provided for @duplicatesExactTitle.
  ///
  /// In en, this message translates to:
  /// **'Identical copies'**
  String get duplicatesExactTitle;

  /// No description provided for @duplicatesSimilarTitle.
  ///
  /// In en, this message translates to:
  /// **'Similar photos · {percent} % alike'**
  String duplicatesSimilarTitle(int percent);

  /// No description provided for @duplicatesGroupSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} files · {size} can be freed'**
  String duplicatesGroupSummary(int count, String size);

  /// No description provided for @duplicatesKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get duplicatesKeep;

  /// No description provided for @duplicatesRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get duplicatesRemove;

  /// No description provided for @duplicatesToggleHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to switch between Keep and Remove'**
  String get duplicatesToggleHint;

  /// No description provided for @duplicatesTrashGroup.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Move 1 to trash} other{Move {count} to trash}}'**
  String duplicatesTrashGroup(int count);

  /// No description provided for @duplicatesNotDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Not duplicates'**
  String get duplicatesNotDuplicates;

  /// No description provided for @duplicatesCleanUpAll.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Clean up all (1 file)} other{Clean up all ({count} files)}}'**
  String duplicatesCleanUpAll(int count);

  /// No description provided for @duplicatesCleanUpTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Move 1 file to the trash?} other{Move {count} files to the trash?}}'**
  String duplicatesCleanUpTitle(int count);

  /// No description provided for @duplicatesCleanUpBody.
  ///
  /// In en, this message translates to:
  /// **'In every group the file marked Keep stays and the others go to the trash. You can undo this right after, or restore them from the trash later.'**
  String get duplicatesCleanUpBody;

  /// No description provided for @duplicatesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No duplicates found'**
  String get duplicatesEmptyTitle;

  /// No description provided for @duplicatesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Copies of the same file and photos that look alike show up here.'**
  String get duplicatesEmptyBody;

  /// No description provided for @duplicatesChecking.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Checking your photos… 1 left} other{Checking your photos… {count} left}}'**
  String duplicatesChecking(int count);

  /// No description provided for @duplicatesTrashFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file couldn’t be moved to the trash.} other{{count} files couldn’t be moved to the trash.}}'**
  String duplicatesTrashFailed(int count);

  /// No description provided for @signingFieldText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get signingFieldText;

  /// No description provided for @signingFieldSignature.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get signingFieldSignature;

  /// No description provided for @signingFieldInitials.
  ///
  /// In en, this message translates to:
  /// **'Initials'**
  String get signingFieldInitials;

  /// No description provided for @signingFieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get signingFieldDate;

  /// No description provided for @signingFieldNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get signingFieldNumber;

  /// No description provided for @signingFieldImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get signingFieldImage;

  /// No description provided for @signingFieldCheckbox.
  ///
  /// In en, this message translates to:
  /// **'Checkbox'**
  String get signingFieldCheckbox;

  /// No description provided for @signingFieldMultiple.
  ///
  /// In en, this message translates to:
  /// **'Multiple choice'**
  String get signingFieldMultiple;

  /// No description provided for @signingFieldRadio.
  ///
  /// In en, this message translates to:
  /// **'Single choice'**
  String get signingFieldRadio;

  /// No description provided for @signingFieldSelect.
  ///
  /// In en, this message translates to:
  /// **'Dropdown'**
  String get signingFieldSelect;

  /// No description provided for @signingFieldCells.
  ///
  /// In en, this message translates to:
  /// **'Character boxes'**
  String get signingFieldCells;

  /// No description provided for @signingFieldStamp.
  ///
  /// In en, this message translates to:
  /// **'Stamp'**
  String get signingFieldStamp;

  /// No description provided for @signingFieldPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get signingFieldPhone;

  /// No description provided for @signingFieldFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get signingFieldFile;

  /// No description provided for @signingFieldHeading.
  ///
  /// In en, this message translates to:
  /// **'Heading'**
  String get signingFieldHeading;

  /// No description provided for @signingPrefFontSize.
  ///
  /// In en, this message translates to:
  /// **'Font size'**
  String get signingPrefFontSize;

  /// No description provided for @signingPrefAlign.
  ///
  /// In en, this message translates to:
  /// **'Alignment'**
  String get signingPrefAlign;

  /// No description provided for @signingPrefAlignLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get signingPrefAlignLeft;

  /// No description provided for @signingPrefAlignCenter.
  ///
  /// In en, this message translates to:
  /// **'Center'**
  String get signingPrefAlignCenter;

  /// No description provided for @signingPrefAlignRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get signingPrefAlignRight;

  /// No description provided for @signingPrefPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Hint text'**
  String get signingPrefPlaceholder;

  /// No description provided for @signingPrefOptions.
  ///
  /// In en, this message translates to:
  /// **'Choices'**
  String get signingPrefOptions;

  /// No description provided for @signingPrefMultiline.
  ///
  /// In en, this message translates to:
  /// **'Allow several lines'**
  String get signingPrefMultiline;

  /// No description provided for @signingPrefDateFormat.
  ///
  /// In en, this message translates to:
  /// **'Date format'**
  String get signingPrefDateFormat;

  /// No description provided for @signingPrefDefaultToday.
  ///
  /// In en, this message translates to:
  /// **'Default to today\'s date'**
  String get signingPrefDefaultToday;

  /// No description provided for @signingPrefMin.
  ///
  /// In en, this message translates to:
  /// **'Smallest value'**
  String get signingPrefMin;

  /// No description provided for @signingPrefMax.
  ///
  /// In en, this message translates to:
  /// **'Largest value'**
  String get signingPrefMax;

  /// No description provided for @signingPrefDecimals.
  ///
  /// In en, this message translates to:
  /// **'Decimal places'**
  String get signingPrefDecimals;

  /// No description provided for @signingPrefCells.
  ///
  /// In en, this message translates to:
  /// **'Number of boxes'**
  String get signingPrefCells;

  /// No description provided for @signingIssueRequired.
  ///
  /// In en, this message translates to:
  /// **'This is required.'**
  String get signingIssueRequired;

  /// No description provided for @signingIssueTooLong.
  ///
  /// In en, this message translates to:
  /// **'Please use at most {limit} characters.'**
  String signingIssueTooLong(String limit);

  /// No description provided for @signingIssueInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a number.'**
  String get signingIssueInvalidNumber;

  /// No description provided for @signingIssueBelowMin.
  ///
  /// In en, this message translates to:
  /// **'Please enter {limit} or more.'**
  String signingIssueBelowMin(String limit);

  /// No description provided for @signingIssueAboveMax.
  ///
  /// In en, this message translates to:
  /// **'Please enter {limit} or less.'**
  String signingIssueAboveMax(String limit);

  /// No description provided for @signingIssueDecimals.
  ///
  /// In en, this message translates to:
  /// **'Please use at most {limit} decimal places.'**
  String signingIssueDecimals(String limit);

  /// No description provided for @signingIssueInvalidDate.
  ///
  /// In en, this message translates to:
  /// **'Please enter a real date.'**
  String get signingIssueInvalidDate;

  /// No description provided for @signingIssueInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone number.'**
  String get signingIssueInvalidPhone;

  /// No description provided for @signingIssueCells.
  ///
  /// In en, this message translates to:
  /// **'Please fill all {limit} boxes.'**
  String signingIssueCells(String limit);

  /// No description provided for @signingIssueNotAnOption.
  ///
  /// In en, this message translates to:
  /// **'Please pick one of the choices.'**
  String get signingIssueNotAnOption;

  /// No description provided for @signingOptionDefault.
  ///
  /// In en, this message translates to:
  /// **'Option {number}'**
  String signingOptionDefault(String number);

  /// No description provided for @signingPartyDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Party {number}'**
  String signingPartyDefaultName(String number);

  /// No description provided for @signingSignatureTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your signature'**
  String get signingSignatureTitle;

  /// No description provided for @signingInitialsTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your initials'**
  String get signingInitialsTitle;

  /// No description provided for @signingTabDraw.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get signingTabDraw;

  /// No description provided for @signingTabType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get signingTabType;

  /// No description provided for @signingTabUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get signingTabUpload;

  /// No description provided for @signingPadHint.
  ///
  /// In en, this message translates to:
  /// **'Sign here'**
  String get signingPadHint;

  /// No description provided for @signingPadUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get signingPadUndo;

  /// No description provided for @signingPadClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get signingPadClear;

  /// No description provided for @signingTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Type your name'**
  String get signingTypeHint;

  /// No description provided for @signingTypePreview.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get signingTypePreview;

  /// No description provided for @signingUploadHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a picture of your signature, ideally dark ink on a plain background.'**
  String get signingUploadHint;

  /// No description provided for @signingUploadChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a picture'**
  String get signingUploadChoose;

  /// No description provided for @signingUploadChange.
  ///
  /// In en, this message translates to:
  /// **'Choose another picture'**
  String get signingUploadChange;

  /// No description provided for @signingUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'That picture couldn\'t be read. Try another one.'**
  String get signingUploadFailed;

  /// No description provided for @signingApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get signingApply;

  /// No description provided for @signingUseForInitials.
  ///
  /// In en, this message translates to:
  /// **'Use this for my initials too'**
  String get signingUseForInitials;

  /// No description provided for @signingPdfLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The document couldn\'t be shown.'**
  String get signingPdfLoadFailed;

  /// No description provided for @signingPrefFontType.
  ///
  /// In en, this message translates to:
  /// **'Font style'**
  String get signingPrefFontType;

  /// No description provided for @signingPrefFontRegular.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get signingPrefFontRegular;

  /// No description provided for @signingPrefFontBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get signingPrefFontBold;

  /// No description provided for @signingPrefColor.
  ///
  /// In en, this message translates to:
  /// **'Text color'**
  String get signingPrefColor;

  /// No description provided for @signingPrefBackground.
  ///
  /// In en, this message translates to:
  /// **'Background color'**
  String get signingPrefBackground;

  /// No description provided for @signingPrefValign.
  ///
  /// In en, this message translates to:
  /// **'Vertical alignment'**
  String get signingPrefValign;

  /// No description provided for @signingPrefValignTop.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get signingPrefValignTop;

  /// No description provided for @signingPrefValignMiddle.
  ///
  /// In en, this message translates to:
  /// **'Middle'**
  String get signingPrefValignMiddle;

  /// No description provided for @signingPrefValignBottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get signingPrefValignBottom;

  /// No description provided for @signingNav.
  ///
  /// In en, this message translates to:
  /// **'Signing'**
  String get signingNav;

  /// No description provided for @signingPrepare.
  ///
  /// In en, this message translates to:
  /// **'Prepare for signing…'**
  String get signingPrepare;

  /// No description provided for @signingPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing the document…'**
  String get signingPreparing;

  /// No description provided for @signingPrepareFailed.
  ///
  /// In en, this message translates to:
  /// **'The document couldn\'t be prepared.'**
  String get signingPrepareFailed;

  /// No description provided for @signingUnsupportedFile.
  ///
  /// In en, this message translates to:
  /// **'This kind of file can\'t be signed. Use a document, a PDF or an image.'**
  String get signingUnsupportedFile;

  /// No description provided for @signingOfficeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This document can\'t be converted here. Save the file as a PDF first.'**
  String get signingOfficeUnavailable;

  /// No description provided for @signingFlattened.
  ///
  /// In en, this message translates to:
  /// **'This PDF had form fields. They were merged into the page, so people can\'t type into them. Use \"Autodetect fields\" in the editor to add boxes at the same places.'**
  String get signingFlattened;

  /// No description provided for @signingSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search documents'**
  String get signingSearchHint;

  /// No description provided for @signingFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get signingFilterAll;

  /// No description provided for @signingStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get signingStatusDraft;

  /// No description provided for @signingStatusSent.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get signingStatusSent;

  /// No description provided for @signingStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get signingStatusInProgress;

  /// No description provided for @signingStatusFinalizing.
  ///
  /// In en, this message translates to:
  /// **'Finishing'**
  String get signingStatusFinalizing;

  /// No description provided for @signingStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get signingStatusCompleted;

  /// No description provided for @signingStatusDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get signingStatusDeclined;

  /// No description provided for @signingStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get signingStatusExpired;

  /// No description provided for @signingStatusCanceled.
  ///
  /// In en, this message translates to:
  /// **'Canceled'**
  String get signingStatusCanceled;

  /// No description provided for @signingEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to sign yet'**
  String get signingEmptyTitle;

  /// No description provided for @signingEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Pick a PDF or an image from your files, place signature and text fields on it and send each person their own link. They don\'t need an account.'**
  String get signingEmptyBody;

  /// No description provided for @signingChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get signingChooseFile;

  /// No description provided for @signingPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a file to sign'**
  String get signingPickerTitle;

  /// No description provided for @signingPickerEmpty.
  ///
  /// In en, this message translates to:
  /// **'No PDF or image in this folder.'**
  String get signingPickerEmpty;

  /// No description provided for @signingQuickAction.
  ///
  /// In en, this message translates to:
  /// **'Sign it yourself…'**
  String get signingQuickAction;

  /// No description provided for @signingQuickTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign yourself'**
  String get signingQuickTitle;

  /// No description provided for @signingQuickPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a file to sign yourself'**
  String get signingQuickPickerTitle;

  /// No description provided for @signingQuickUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload a file here'**
  String get signingQuickUpload;

  /// No description provided for @signingQuickUploadHint.
  ///
  /// In en, this message translates to:
  /// **'Saved in this folder; the signed copy goes next to it.'**
  String get signingQuickUploadHint;

  /// No description provided for @signingQuickUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get signingQuickUploading;

  /// No description provided for @signingQuickHint.
  ///
  /// In en, this message translates to:
  /// **'Choose what to add, then tap the page where it goes. Drag a box to move it.'**
  String get signingQuickHint;

  /// No description provided for @signingQuickName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get signingQuickName;

  /// No description provided for @signingQuickYourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get signingQuickYourName;

  /// No description provided for @signingQuickNameHint.
  ///
  /// In en, this message translates to:
  /// **'Goes into name boxes and the audit trail.'**
  String get signingQuickNameHint;

  /// No description provided for @signingQuickYourSignature.
  ///
  /// In en, this message translates to:
  /// **'Your signature'**
  String get signingQuickYourSignature;

  /// No description provided for @signingQuickYourInitials.
  ///
  /// In en, this message translates to:
  /// **'Your initials'**
  String get signingQuickYourInitials;

  /// No description provided for @signingQuickAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get signingQuickAdd;

  /// No description provided for @signingQuickChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get signingQuickChange;

  /// No description provided for @signingQuickFromProfile.
  ///
  /// In en, this message translates to:
  /// **'From your signing profile'**
  String get signingQuickFromProfile;

  /// No description provided for @signingQuickOnlyNow.
  ///
  /// In en, this message translates to:
  /// **'Only for this document'**
  String get signingQuickOnlyNow;

  /// No description provided for @signingQuickDrawNew.
  ///
  /// In en, this message translates to:
  /// **'Make a new one'**
  String get signingQuickDrawNew;

  /// No description provided for @signingQuickKeepTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep it for next time?'**
  String get signingQuickKeepTitle;

  /// No description provided for @signingQuickKeepBody.
  ///
  /// In en, this message translates to:
  /// **'It is saved encrypted in your signing profile and offered whenever you sign. You can remove it in Settings › Signing profile.'**
  String get signingQuickKeepBody;

  /// No description provided for @signingQuickKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get signingQuickKeep;

  /// No description provided for @signingQuickDontKeep.
  ///
  /// In en, this message translates to:
  /// **'Only this time'**
  String get signingQuickDontKeep;

  /// No description provided for @signingQuickSavedTo.
  ///
  /// In en, this message translates to:
  /// **'The signed copy is saved as “{file}” next to the original, with a digital seal and an audit trail.'**
  String signingQuickSavedTo(String file);

  /// No description provided for @signingQuickConsent.
  ///
  /// In en, this message translates to:
  /// **'By choosing “Sign and save” you agree to sign this document electronically.'**
  String get signingQuickConsent;

  /// No description provided for @signingQuickSubmit.
  ///
  /// In en, this message translates to:
  /// **'Sign and save'**
  String get signingQuickSubmit;

  /// No description provided for @signingQuickNothingPlaced.
  ///
  /// In en, this message translates to:
  /// **'Place at least one box on the page first.'**
  String get signingQuickNothingPlaced;

  /// No description provided for @signingQuickNeedName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get signingQuickNeedName;

  /// No description provided for @signingQuickTooMany.
  ///
  /// In en, this message translates to:
  /// **'Signing yourself takes at most {count} boxes.'**
  String signingQuickTooMany(String count);

  /// No description provided for @signingQuickDone.
  ///
  /// In en, this message translates to:
  /// **'Signed. The signed copy is being saved next to the original.'**
  String get signingQuickDone;

  /// No description provided for @signingQuickFailed.
  ///
  /// In en, this message translates to:
  /// **'The document couldn\'t be signed.'**
  String get signingQuickFailed;

  /// No description provided for @signingOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get signingOpen;

  /// No description provided for @signingDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get signingDuplicate;

  /// No description provided for @signingDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard draft'**
  String get signingDiscard;

  /// No description provided for @signingDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this draft?'**
  String get signingDiscardTitle;

  /// No description provided for @signingDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'The draft, its parties and fields are deleted. The original file stays in your folder.'**
  String get signingDiscardBody;

  /// No description provided for @signingDeleteDoc.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get signingDeleteDoc;

  /// No description provided for @signingCancelDoc.
  ///
  /// In en, this message translates to:
  /// **'Cancel signing'**
  String get signingCancelDoc;

  /// No description provided for @signingCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this document?'**
  String get signingCancelTitle;

  /// No description provided for @signingCancelBody.
  ///
  /// In en, this message translates to:
  /// **'All links stop working. People who already signed keep nothing; you can duplicate the document to start again.'**
  String get signingCancelBody;

  /// No description provided for @signingDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this document?'**
  String get signingDeleteTitle;

  /// No description provided for @signingDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The document and its history are removed. A signed file in your folder stays.'**
  String get signingDeleteBody;

  /// No description provided for @signingKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get signingKeep;

  /// No description provided for @signingProgressCount.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} signed'**
  String signingProgressCount(String done, String total);

  /// No description provided for @signingUpdatedAt.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String signingUpdatedAt(String time);

  /// No description provided for @signingLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The documents couldn\'t be loaded.'**
  String get signingLoadFailed;

  /// No description provided for @signingRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get signingRetry;

  /// No description provided for @signingSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get signingSaved;

  /// No description provided for @signingSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get signingSaving;

  /// No description provided for @signingUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get signingUnsaved;

  /// No description provided for @signingSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Trying again…'**
  String get signingSaveFailed;

  /// No description provided for @signingSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get signingSend;

  /// No description provided for @signingTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Document title'**
  String get signingTitleHint;

  /// No description provided for @signingLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave with unsaved changes?'**
  String get signingLeaveTitle;

  /// No description provided for @signingLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'Your latest changes haven\'t been saved yet.'**
  String get signingLeaveBody;

  /// No description provided for @signingLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get signingLeave;

  /// No description provided for @signingStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get signingStay;

  /// No description provided for @signingParties.
  ///
  /// In en, this message translates to:
  /// **'Parties'**
  String get signingParties;

  /// No description provided for @signingAddParty.
  ///
  /// In en, this message translates to:
  /// **'Add a party'**
  String get signingAddParty;

  /// No description provided for @signingRenameParty.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get signingRenameParty;

  /// No description provided for @signingDeleteParty.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get signingDeleteParty;

  /// No description provided for @signingDeletePartyTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String signingDeletePartyTitle(String name);

  /// No description provided for @signingDeletePartyBody.
  ///
  /// In en, this message translates to:
  /// **'The fields of this party are removed too.'**
  String get signingDeletePartyBody;

  /// No description provided for @signingPartyName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get signingPartyName;

  /// No description provided for @signingPartyEmail.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get signingPartyEmail;

  /// No description provided for @signingFields.
  ///
  /// In en, this message translates to:
  /// **'Fields'**
  String get signingFields;

  /// No description provided for @signingAutodetect.
  ///
  /// In en, this message translates to:
  /// **'Autodetect fields'**
  String get signingAutodetect;

  /// No description provided for @signingRotateLeft.
  ///
  /// In en, this message translates to:
  /// **'Rotate page left'**
  String get signingRotateLeft;

  /// No description provided for @signingRotateRight.
  ///
  /// In en, this message translates to:
  /// **'Rotate page right'**
  String get signingRotateRight;

  /// No description provided for @signingRotateAll.
  ///
  /// In en, this message translates to:
  /// **'Rotate all pages'**
  String get signingRotateAll;

  /// No description provided for @signingRotateAllLeft.
  ///
  /// In en, this message translates to:
  /// **'Rotate all pages left'**
  String get signingRotateAllLeft;

  /// No description provided for @signingRotateAllRight.
  ///
  /// In en, this message translates to:
  /// **'Rotate all pages right'**
  String get signingRotateAllRight;

  /// No description provided for @signingRotateAllHalf.
  ///
  /// In en, this message translates to:
  /// **'Turn all pages upside down'**
  String get signingRotateAllHalf;

  /// No description provided for @signingRotateFailed.
  ///
  /// In en, this message translates to:
  /// **'The pages couldn\'t be rotated.'**
  String get signingRotateFailed;

  /// No description provided for @signingEventPagesRotated.
  ///
  /// In en, this message translates to:
  /// **'Pages rotated'**
  String get signingEventPagesRotated;

  /// No description provided for @signingPlaceHint.
  ///
  /// In en, this message translates to:
  /// **'Drag a field onto the page, or tap one and then tap the page.'**
  String get signingPlaceHint;

  /// No description provided for @signingPlaceArmed.
  ///
  /// In en, this message translates to:
  /// **'Tap the page to place: {type}'**
  String signingPlaceArmed(String type);

  /// No description provided for @signingPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get signingPages;

  /// No description provided for @signingZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get signingZoomIn;

  /// No description provided for @signingZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get signingZoomOut;

  /// No description provided for @signingZoomFit.
  ///
  /// In en, this message translates to:
  /// **'Fit to width'**
  String get signingZoomFit;

  /// No description provided for @signingUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get signingUndo;

  /// No description provided for @signingRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get signingRedo;

  /// No description provided for @signingDuplicateField.
  ///
  /// In en, this message translates to:
  /// **'Duplicate field'**
  String get signingDuplicateField;

  /// No description provided for @signingDeleteField.
  ///
  /// In en, this message translates to:
  /// **'Delete field'**
  String get signingDeleteField;

  /// No description provided for @signingFieldSettings.
  ///
  /// In en, this message translates to:
  /// **'Field settings'**
  String get signingFieldSettings;

  /// No description provided for @signingNoSelection.
  ///
  /// In en, this message translates to:
  /// **'Select a field to change its settings.'**
  String get signingNoSelection;

  /// No description provided for @signingFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get signingFieldLabel;

  /// No description provided for @signingRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get signingRequired;

  /// No description provided for @signingReadonly.
  ///
  /// In en, this message translates to:
  /// **'Filled in by you, read-only'**
  String get signingReadonly;

  /// No description provided for @signingDefaultValue.
  ///
  /// In en, this message translates to:
  /// **'Default value'**
  String get signingDefaultValue;

  /// No description provided for @signingFieldParty.
  ///
  /// In en, this message translates to:
  /// **'Belongs to'**
  String get signingFieldParty;

  /// No description provided for @signingAddChoice.
  ///
  /// In en, this message translates to:
  /// **'Add a choice'**
  String get signingAddChoice;

  /// No description provided for @signingChoiceLabel.
  ///
  /// In en, this message translates to:
  /// **'Choice {number}'**
  String signingChoiceLabel(String number);

  /// No description provided for @signingRemoveChoice.
  ///
  /// In en, this message translates to:
  /// **'Remove choice'**
  String get signingRemoveChoice;

  /// No description provided for @signingProblemOptions.
  ///
  /// In en, this message translates to:
  /// **'Add at least one choice.'**
  String get signingProblemOptions;

  /// No description provided for @signingProblemOptionsUnique.
  ///
  /// In en, this message translates to:
  /// **'Every choice must be different and not empty.'**
  String get signingProblemOptionsUnique;

  /// No description provided for @signingProblemRange.
  ///
  /// In en, this message translates to:
  /// **'The smallest value is above the largest.'**
  String get signingProblemRange;

  /// No description provided for @signingProblemLength.
  ///
  /// In en, this message translates to:
  /// **'The shortest length is above the longest.'**
  String get signingProblemLength;

  /// No description provided for @signingProblemSelect.
  ///
  /// In en, this message translates to:
  /// **'The fewest choices are above the most.'**
  String get signingProblemSelect;

  /// No description provided for @signingProblemFontSize.
  ///
  /// In en, this message translates to:
  /// **'Font size is from 6 to 72.'**
  String get signingProblemFontSize;

  /// No description provided for @signingProblemCells.
  ///
  /// In en, this message translates to:
  /// **'Use 1 to 50 boxes.'**
  String get signingProblemCells;

  /// No description provided for @signingProblemDefault.
  ///
  /// In en, this message translates to:
  /// **'The default value doesn\'t fit these settings.'**
  String get signingProblemDefault;

  /// No description provided for @signingProblemsBlock.
  ///
  /// In en, this message translates to:
  /// **'Some fields need attention first. They are marked in the list.'**
  String get signingProblemsBlock;

  /// No description provided for @signingLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'This document is locked'**
  String get signingLockedTitle;

  /// No description provided for @signingLockedBody.
  ///
  /// In en, this message translates to:
  /// **'Someone already opened a link, so fields and parties can\'t change anymore. Duplicate it to make a new version.'**
  String get signingLockedBody;

  /// No description provided for @signingDuplicateAsNew.
  ///
  /// In en, this message translates to:
  /// **'Duplicate as new'**
  String get signingDuplicateAsNew;

  /// No description provided for @signingConflict.
  ///
  /// In en, this message translates to:
  /// **'This document can\'t be edited anymore. Reload it to see what changed.'**
  String get signingConflict;

  /// No description provided for @signingReload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get signingReload;

  /// No description provided for @signingSendTitle.
  ///
  /// In en, this message translates to:
  /// **'Recipients'**
  String get signingSendTitle;

  /// No description provided for @signingSendIntro.
  ///
  /// In en, this message translates to:
  /// **'Check who signs and how. Each person gets their own link.'**
  String get signingSendIntro;

  /// No description provided for @signingOrderLabel.
  ///
  /// In en, this message translates to:
  /// **'Signing order'**
  String get signingOrderLabel;

  /// No description provided for @signingOrderPreserved.
  ///
  /// In en, this message translates to:
  /// **'One after another'**
  String get signingOrderPreserved;

  /// No description provided for @signingOrderRandom.
  ///
  /// In en, this message translates to:
  /// **'Any order'**
  String get signingOrderRandom;

  /// No description provided for @signingExpiry.
  ///
  /// In en, this message translates to:
  /// **'Links valid until'**
  String get signingExpiry;

  /// No description provided for @signingNoExpiry.
  ///
  /// In en, this message translates to:
  /// **'No expiry'**
  String get signingNoExpiry;

  /// No description provided for @signingLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language of the signing page'**
  String get signingLanguage;

  /// No description provided for @signingNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name.'**
  String get signingNameRequired;

  /// No description provided for @signingEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'That email address doesn\'t look right.'**
  String get signingEmailInvalid;

  /// No description provided for @signingPartyNoFields.
  ///
  /// In en, this message translates to:
  /// **'{name} has nothing to fill in yet. Add a field for them first.'**
  String signingPartyNoFields(String name);

  /// No description provided for @signingPartyNoRequired.
  ///
  /// In en, this message translates to:
  /// **'{name} has no required fields, so they could finish without doing anything.'**
  String signingPartyNoRequired(String name);

  /// No description provided for @signingSendAnyway.
  ///
  /// In en, this message translates to:
  /// **'Send anyway'**
  String get signingSendAnyway;

  /// No description provided for @signingSendFailed.
  ///
  /// In en, this message translates to:
  /// **'The document couldn\'t be sent.'**
  String get signingSendFailed;

  /// No description provided for @signingLinksTitle.
  ///
  /// In en, this message translates to:
  /// **'Links are ready'**
  String get signingLinksTitle;

  /// No description provided for @signingLinksWarning.
  ///
  /// In en, this message translates to:
  /// **'These links are shown only now. If you lose one, make a new link for that person; the old one stops working then.'**
  String get signingLinksWarning;

  /// No description provided for @signingCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get signingCopyLink;

  /// No description provided for @signingLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get signingLinkCopied;

  /// No description provided for @signingShowQr.
  ///
  /// In en, this message translates to:
  /// **'QR code'**
  String get signingShowQr;

  /// No description provided for @signingDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get signingDone;

  /// No description provided for @signingTimeline.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get signingTimeline;

  /// No description provided for @signingEventCreated.
  ///
  /// In en, this message translates to:
  /// **'Document created'**
  String get signingEventCreated;

  /// No description provided for @signingEventUpdated.
  ///
  /// In en, this message translates to:
  /// **'Fields changed after sending'**
  String get signingEventUpdated;

  /// No description provided for @signingEventSent.
  ///
  /// In en, this message translates to:
  /// **'Sent for signing'**
  String get signingEventSent;

  /// No description provided for @signingEventLinkRegenerated.
  ///
  /// In en, this message translates to:
  /// **'New link for {party}'**
  String signingEventLinkRegenerated(String party);

  /// No description provided for @signingEventRevoked.
  ///
  /// In en, this message translates to:
  /// **'Link of {party} turned off'**
  String signingEventRevoked(String party);

  /// No description provided for @signingEventOpened.
  ///
  /// In en, this message translates to:
  /// **'{party} opened the document'**
  String signingEventOpened(String party);

  /// No description provided for @signingEventConsented.
  ///
  /// In en, this message translates to:
  /// **'{party} agreed to sign electronically'**
  String signingEventConsented(String party);

  /// No description provided for @signingEventPartyCompleted.
  ///
  /// In en, this message translates to:
  /// **'{party} signed'**
  String signingEventPartyCompleted(String party);

  /// No description provided for @signingEventPartyDeclined.
  ///
  /// In en, this message translates to:
  /// **'{party} declined'**
  String signingEventPartyDeclined(String party);

  /// No description provided for @signingEventCompleted.
  ///
  /// In en, this message translates to:
  /// **'Everyone signed'**
  String get signingEventCompleted;

  /// No description provided for @signingEventFinalized.
  ///
  /// In en, this message translates to:
  /// **'Signed file created'**
  String get signingEventFinalized;

  /// No description provided for @signingEventCanceled.
  ///
  /// In en, this message translates to:
  /// **'Document canceled'**
  String get signingEventCanceled;

  /// No description provided for @signingEventExpired.
  ///
  /// In en, this message translates to:
  /// **'Document expired'**
  String get signingEventExpired;

  /// No description provided for @signingEventFinalDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Signed file downloaded'**
  String get signingEventFinalDownloaded;

  /// No description provided for @signingEventOther.
  ///
  /// In en, this message translates to:
  /// **'Something happened'**
  String get signingEventOther;

  /// No description provided for @signingPartyPending.
  ///
  /// In en, this message translates to:
  /// **'Hasn\'t opened it yet'**
  String get signingPartyPending;

  /// No description provided for @signingPartyWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for their turn'**
  String get signingPartyWaiting;

  /// No description provided for @signingPartyOpened.
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get signingPartyOpened;

  /// No description provided for @signingPartyCompleted.
  ///
  /// In en, this message translates to:
  /// **'Signed'**
  String get signingPartyCompleted;

  /// No description provided for @signingPartyDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get signingPartyDeclined;

  /// No description provided for @signingDeclineReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String signingDeclineReason(String reason);

  /// No description provided for @signingRegenerate.
  ///
  /// In en, this message translates to:
  /// **'New link'**
  String get signingRegenerate;

  /// No description provided for @signingRegenerateTitle.
  ///
  /// In en, this message translates to:
  /// **'Make a new link?'**
  String get signingRegenerateTitle;

  /// No description provided for @signingRegenerateBody.
  ///
  /// In en, this message translates to:
  /// **'The old link stops working right away. The new one is shown once.'**
  String get signingRegenerateBody;

  /// No description provided for @signingRevoke.
  ///
  /// In en, this message translates to:
  /// **'Turn link off'**
  String get signingRevoke;

  /// No description provided for @signingRevokeTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn this link off?'**
  String get signingRevokeTitle;

  /// No description provided for @signingRevokeBody.
  ///
  /// In en, this message translates to:
  /// **'The person can\'t open the document anymore until you make a new link.'**
  String get signingRevokeBody;

  /// No description provided for @signingNewLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'New link for {name}'**
  String signingNewLinkTitle(String name);

  /// No description provided for @signingNoLink.
  ///
  /// In en, this message translates to:
  /// **'No active link'**
  String get signingNoLink;

  /// No description provided for @signingLinkHint.
  ///
  /// In en, this message translates to:
  /// **'Link ending in {hint}'**
  String signingLinkHint(String hint);

  /// No description provided for @signingAuditDownload.
  ///
  /// In en, this message translates to:
  /// **'Download audit (JSON)'**
  String get signingAuditDownload;

  /// No description provided for @signingAuditSaved.
  ///
  /// In en, this message translates to:
  /// **'Audit saved'**
  String get signingAuditSaved;

  /// No description provided for @signingVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify audit trail'**
  String get signingVerify;

  /// No description provided for @signingChainOk.
  ///
  /// In en, this message translates to:
  /// **'The audit trail is intact ({count} entries).'**
  String signingChainOk(String count);

  /// No description provided for @signingChainBroken.
  ///
  /// In en, this message translates to:
  /// **'The audit trail doesn\'t check out (entry {id}).'**
  String signingChainBroken(String id);

  /// No description provided for @signingOpenSigned.
  ///
  /// In en, this message translates to:
  /// **'Open signed file'**
  String get signingOpenSigned;

  /// No description provided for @signingDownloadSigned.
  ///
  /// In en, this message translates to:
  /// **'Download signed PDF'**
  String get signingDownloadSigned;

  /// No description provided for @signingFinalizing.
  ///
  /// In en, this message translates to:
  /// **'Creating the signed file…'**
  String get signingFinalizing;

  /// No description provided for @signingFinalizeFailed.
  ///
  /// In en, this message translates to:
  /// **'The signed file isn\'t ready yet. NeoCloud keeps trying.'**
  String get signingFinalizeFailed;

  /// No description provided for @signingRetryNow.
  ///
  /// In en, this message translates to:
  /// **'Try now'**
  String get signingRetryNow;

  /// No description provided for @signingPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get signingPreview;

  /// No description provided for @signingExpiresOn.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String signingExpiresOn(String date);

  /// No description provided for @signingSignedBadge.
  ///
  /// In en, this message translates to:
  /// **'Signed'**
  String get signingSignedBadge;

  /// No description provided for @signingPrefMinLength.
  ///
  /// In en, this message translates to:
  /// **'Shortest length'**
  String get signingPrefMinLength;

  /// No description provided for @signingPrefMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Longest length'**
  String get signingPrefMaxLength;

  /// No description provided for @signingPrefTextFormat.
  ///
  /// In en, this message translates to:
  /// **'Allowed text'**
  String get signingPrefTextFormat;

  /// No description provided for @signingPrefFormatAny.
  ///
  /// In en, this message translates to:
  /// **'Any text'**
  String get signingPrefFormatAny;

  /// No description provided for @signingPrefFormatEmail.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get signingPrefFormatEmail;

  /// No description provided for @signingPrefNumberFormat.
  ///
  /// In en, this message translates to:
  /// **'Number format'**
  String get signingPrefNumberFormat;

  /// No description provided for @signingPrefFormatPlain.
  ///
  /// In en, this message translates to:
  /// **'Plain'**
  String get signingPrefFormatPlain;

  /// No description provided for @signingPrefFormatComma.
  ///
  /// In en, this message translates to:
  /// **'1,234.56'**
  String get signingPrefFormatComma;

  /// No description provided for @signingPrefFormatDot.
  ///
  /// In en, this message translates to:
  /// **'1.234,56'**
  String get signingPrefFormatDot;

  /// No description provided for @signingPrefFormatSpace.
  ///
  /// In en, this message translates to:
  /// **'1 234,56'**
  String get signingPrefFormatSpace;

  /// No description provided for @signingPrefFormatUsd.
  ///
  /// In en, this message translates to:
  /// **'US dollars'**
  String get signingPrefFormatUsd;

  /// No description provided for @signingPrefFormatEur.
  ///
  /// In en, this message translates to:
  /// **'Euros'**
  String get signingPrefFormatEur;

  /// No description provided for @signingPrefFormatGbp.
  ///
  /// In en, this message translates to:
  /// **'Pounds'**
  String get signingPrefFormatGbp;

  /// No description provided for @signingPrefCharset.
  ///
  /// In en, this message translates to:
  /// **'Allowed characters'**
  String get signingPrefCharset;

  /// No description provided for @signingPrefCharsAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get signingPrefCharsAny;

  /// No description provided for @signingPrefCharsDigits.
  ///
  /// In en, this message translates to:
  /// **'Digits'**
  String get signingPrefCharsDigits;

  /// No description provided for @signingPrefCharsLetters.
  ///
  /// In en, this message translates to:
  /// **'Letters'**
  String get signingPrefCharsLetters;

  /// No description provided for @signingPrefMinSelect.
  ///
  /// In en, this message translates to:
  /// **'Fewest choices'**
  String get signingPrefMinSelect;

  /// No description provided for @signingPrefMaxSelect.
  ///
  /// In en, this message translates to:
  /// **'Most choices'**
  String get signingPrefMaxSelect;

  /// No description provided for @signingFinish.
  ///
  /// In en, this message translates to:
  /// **'Back to the list'**
  String get signingFinish;

  /// No description provided for @signingSourceGone.
  ///
  /// In en, this message translates to:
  /// **'The original file is gone, but the document still works.'**
  String get signingSourceGone;

  /// No description provided for @signingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Documents you send out for signature, and how far each one is.'**
  String get signingSubtitle;

  /// No description provided for @signingLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get signingLoadMore;

  /// No description provided for @signingNoResults.
  ///
  /// In en, this message translates to:
  /// **'No documents match.'**
  String get signingNoResults;

  /// No description provided for @signingPublicLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get signingPublicLanguage;

  /// No description provided for @signingPublicMore.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get signingPublicMore;

  /// No description provided for @signingPublicDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline to sign'**
  String get signingPublicDecline;

  /// No description provided for @signingPublicDeclineTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline to sign?'**
  String get signingPublicDeclineTitle;

  /// No description provided for @signingPublicDeclineBody.
  ///
  /// In en, this message translates to:
  /// **'The sender will be told that you didn\'t sign. Nobody can sign this document afterwards.'**
  String get signingPublicDeclineBody;

  /// No description provided for @signingPublicDeclineReason.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get signingPublicDeclineReason;

  /// No description provided for @signingPublicDeclineConfirm.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get signingPublicDeclineConfirm;

  /// No description provided for @signingPublicInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'This link isn\'t valid anymore'**
  String get signingPublicInvalidTitle;

  /// No description provided for @signingPublicInvalidBody.
  ///
  /// In en, this message translates to:
  /// **'It may have been replaced or switched off. Ask the sender for a new link.'**
  String get signingPublicInvalidBody;

  /// No description provided for @signingPublicRateTitle.
  ///
  /// In en, this message translates to:
  /// **'Too many requests'**
  String get signingPublicRateTitle;

  /// No description provided for @signingPublicRateBody.
  ///
  /// In en, this message translates to:
  /// **'Please wait a moment and try again.'**
  String get signingPublicRateBody;

  /// No description provided for @signingPublicInProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Someone else is signing'**
  String get signingPublicInProgressTitle;

  /// No description provided for @signingPublicInProgressBody.
  ///
  /// In en, this message translates to:
  /// **'Someone else is currently signing this document. Please try again in a few minutes.'**
  String get signingPublicInProgressBody;

  /// No description provided for @signingPublicAlreadySignedTitle.
  ///
  /// In en, this message translates to:
  /// **'Already signed'**
  String get signingPublicAlreadySignedTitle;

  /// No description provided for @signingPublicAlreadySignedBody.
  ///
  /// In en, this message translates to:
  /// **'Someone else has already completed signing with this link.'**
  String get signingPublicAlreadySignedBody;

  /// No description provided for @signingPublicOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server'**
  String get signingPublicOfflineTitle;

  /// No description provided for @signingPublicOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get signingPublicOfflineBody;

  /// No description provided for @signingPublicServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get signingPublicServerTitle;

  /// No description provided for @signingPublicServerBody.
  ///
  /// In en, this message translates to:
  /// **'This page couldn\'t be loaded. Please try again in a moment.'**
  String get signingPublicServerBody;

  /// No description provided for @signingPublicWaitingTitle.
  ///
  /// In en, this message translates to:
  /// **'It\'s not your turn yet'**
  String get signingPublicWaitingTitle;

  /// No description provided for @signingPublicWaitingBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more person has to sign first} other{{count} more people have to sign first}}. You can keep this page open, it updates by itself.'**
  String signingPublicWaitingBody(int count);

  /// No description provided for @signingPublicCheckNow.
  ///
  /// In en, this message translates to:
  /// **'Check now'**
  String get signingPublicCheckNow;

  /// No description provided for @signingPublicToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get signingPublicToday;

  /// No description provided for @signingSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device'**
  String get signingSavedTitle;

  /// No description provided for @signingSavedUse.
  ///
  /// In en, this message translates to:
  /// **'Use this one'**
  String get signingSavedUse;

  /// No description provided for @signingSavedRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get signingSavedRemove;

  /// No description provided for @signingSavedRemoveAll.
  ///
  /// In en, this message translates to:
  /// **'Remove all'**
  String get signingSavedRemoveAll;

  /// No description provided for @signingSaveOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Save on this device'**
  String get signingSaveOnDevice;

  /// No description provided for @signingSaveOnDeviceNote.
  ///
  /// In en, this message translates to:
  /// **'It stays on this device only. Nobody else can see it.'**
  String get signingSaveOnDeviceNote;

  /// No description provided for @signingDownloadWithCertificate.
  ///
  /// In en, this message translates to:
  /// **'Download with signature pages'**
  String get signingDownloadWithCertificate;

  /// No description provided for @signingDownloadWithoutCertificate.
  ///
  /// In en, this message translates to:
  /// **'Download without signature pages'**
  String get signingDownloadWithoutCertificate;

  /// No description provided for @signingDownloadMore.
  ///
  /// In en, this message translates to:
  /// **'More download options'**
  String get signingDownloadMore;

  /// No description provided for @signingPublicPartDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'ve signed this document'**
  String get signingPublicPartDoneTitle;

  /// No description provided for @signingPublicPartDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Thanks! {done} of {total} have signed. Once everyone has signed, you can download the signed copy here.'**
  String signingPublicPartDoneBody(int done, int total);

  /// No description provided for @signingPublicAllDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Document completed'**
  String get signingPublicAllDoneTitle;

  /// No description provided for @signingPublicAllDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Everyone has signed. Download your copy of the signed document.'**
  String get signingPublicAllDoneBody;

  /// No description provided for @signingPublicPreparing.
  ///
  /// In en, this message translates to:
  /// **'Everyone has signed. The signed copy is being prepared, this usually takes a few seconds.'**
  String get signingPublicPreparing;

  /// No description provided for @signingPublicDownload.
  ///
  /// In en, this message translates to:
  /// **'Download signed document'**
  String get signingPublicDownload;

  /// No description provided for @signingPublicDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'The download didn\'t work. Please try again.'**
  String get signingPublicDownloadFailed;

  /// No description provided for @signingPublicClosedNote.
  ///
  /// In en, this message translates to:
  /// **'You can close this page now.'**
  String get signingPublicClosedNote;

  /// No description provided for @signingPublicDeclinedTitle.
  ///
  /// In en, this message translates to:
  /// **'This document was declined'**
  String get signingPublicDeclinedTitle;

  /// No description provided for @signingPublicDeclinedBody.
  ///
  /// In en, this message translates to:
  /// **'Someone declined to sign, so it can no longer be signed. Ask the sender if you need a new one.'**
  String get signingPublicDeclinedBody;

  /// No description provided for @signingPublicExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'This request has expired'**
  String get signingPublicExpiredTitle;

  /// No description provided for @signingPublicExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'The time to sign has run out. Ask the sender for a new link.'**
  String get signingPublicExpiredBody;

  /// No description provided for @signingPublicCanceledTitle.
  ///
  /// In en, this message translates to:
  /// **'The sender canceled this request'**
  String get signingPublicCanceledTitle;

  /// No description provided for @signingPublicCanceledBody.
  ///
  /// In en, this message translates to:
  /// **'There\'s nothing to sign here anymore. Ask the sender if you think this is a mistake.'**
  String get signingPublicCanceledBody;

  /// No description provided for @signingPublicLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'This document can\'t be signed right now'**
  String get signingPublicLockedTitle;

  /// No description provided for @signingPublicLockedBody.
  ///
  /// In en, this message translates to:
  /// **'Please try again later or ask the sender.'**
  String get signingPublicLockedBody;

  /// No description provided for @signingPublicIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign “{title}”'**
  String signingPublicIntroTitle(String title);

  /// No description provided for @signingPublicIntroLead.
  ///
  /// In en, this message translates to:
  /// **'Read the document, fill in your fields and sign. It only takes a few minutes.'**
  String get signingPublicIntroLead;

  /// No description provided for @signingPublicFieldCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 field to fill in} other{{count} fields to fill in}}'**
  String signingPublicFieldCount(int count);

  /// No description provided for @signingPublicExpires.
  ///
  /// In en, this message translates to:
  /// **'Open until {date}'**
  String signingPublicExpires(String date);

  /// No description provided for @signingPublicConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign electronically'**
  String get signingPublicConsentTitle;

  /// No description provided for @signingPublicConsentCheck.
  ///
  /// In en, this message translates to:
  /// **'I agree to sign this document electronically.'**
  String get signingPublicConsentCheck;

  /// No description provided for @signingPublicNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your full name'**
  String get signingPublicNameLabel;

  /// No description provided for @signingPublicNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name.'**
  String get signingPublicNameRequired;

  /// No description provided for @signingPublicConsentRequired.
  ///
  /// In en, this message translates to:
  /// **'Please agree to continue.'**
  String get signingPublicConsentRequired;

  /// No description provided for @signingPublicProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String signingPublicProgress(int current, int total);

  /// No description provided for @signingPublicProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Field {current} of {total}: {name}'**
  String signingPublicProgressLabel(int current, int total, String name);

  /// No description provided for @signingPublicNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get signingPublicNext;

  /// No description provided for @signingPublicBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get signingPublicBack;

  /// No description provided for @signingPublicSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get signingPublicSkip;

  /// No description provided for @signingPublicReviewAction.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get signingPublicReviewAction;

  /// No description provided for @signingPublicRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get signingPublicRequired;

  /// No description provided for @signingPublicOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get signingPublicOptional;

  /// No description provided for @signingPublicAllFields.
  ///
  /// In en, this message translates to:
  /// **'All fields'**
  String get signingPublicAllFields;

  /// No description provided for @signingPublicStateDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get signingPublicStateDone;

  /// No description provided for @signingPublicStateOpen.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get signingPublicStateOpen;

  /// No description provided for @signingPublicStateEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get signingPublicStateEmpty;

  /// No description provided for @signingPublicTypeHere.
  ///
  /// In en, this message translates to:
  /// **'Type here'**
  String get signingPublicTypeHere;

  /// No description provided for @signingPublicPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get signingPublicPickDate;

  /// No description provided for @signingPublicDateFormat.
  ///
  /// In en, this message translates to:
  /// **'Format: {format}'**
  String signingPublicDateFormat(String format);

  /// No description provided for @signingPublicCellsHint.
  ///
  /// In en, this message translates to:
  /// **'{count} characters'**
  String signingPublicCellsHint(int count);

  /// No description provided for @signingPublicChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose…'**
  String get signingPublicChoose;

  /// No description provided for @signingPublicAddSignature.
  ///
  /// In en, this message translates to:
  /// **'Add your signature'**
  String get signingPublicAddSignature;

  /// No description provided for @signingPublicAddInitials.
  ///
  /// In en, this message translates to:
  /// **'Add your initials'**
  String get signingPublicAddInitials;

  /// No description provided for @signingPublicChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get signingPublicChange;

  /// No description provided for @signingPublicRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get signingPublicRemove;

  /// No description provided for @signingPublicChoosePicture.
  ///
  /// In en, this message translates to:
  /// **'Choose a picture'**
  String get signingPublicChoosePicture;

  /// No description provided for @signingPublicChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get signingPublicChooseFile;

  /// No description provided for @signingPublicReplaceFile.
  ///
  /// In en, this message translates to:
  /// **'Choose another'**
  String get signingPublicReplaceFile;

  /// No description provided for @signingPublicPickFailed.
  ///
  /// In en, this message translates to:
  /// **'That couldn\'t be read. Please try another one.'**
  String get signingPublicPickFailed;

  /// No description provided for @signingPublicTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That file is too large. Please choose one up to {size}.'**
  String signingPublicTooLarge(String size);

  /// No description provided for @signingPublicUploaded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get signingPublicUploaded;

  /// No description provided for @signingPublicSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get signingPublicSaving;

  /// No description provided for @signingPublicSavedAll.
  ///
  /// In en, this message translates to:
  /// **'All entries saved'**
  String get signingPublicSavedAll;

  /// No description provided for @signingPublicOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'No connection. Your entries are kept and will be saved as soon as you\'re back online.'**
  String get signingPublicOfflineBanner;

  /// No description provided for @signingPublicRetryNow.
  ///
  /// In en, this message translates to:
  /// **'Try now'**
  String get signingPublicRetryNow;

  /// No description provided for @signingPublicReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review your entries'**
  String get signingPublicReviewTitle;

  /// No description provided for @signingPublicReviewLead.
  ///
  /// In en, this message translates to:
  /// **'Check everything before you finish. You can\'t change your entries afterwards.'**
  String get signingPublicReviewLead;

  /// No description provided for @signingPublicMissing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 required field is missing} other{{count} required fields are missing}}'**
  String signingPublicMissing(int count);

  /// No description provided for @signingPublicFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get signingPublicFinish;

  /// No description provided for @signingPublicFinishing.
  ///
  /// In en, this message translates to:
  /// **'Finishing…'**
  String get signingPublicFinishing;

  /// No description provided for @signingPublicEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get signingPublicEdit;

  /// No description provided for @signingPublicFinishFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t finish. Please try again.'**
  String get signingPublicFinishFailed;

  /// No description provided for @signingPublicFinishOffline.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your entries because there is no connection. They are kept, try again when you\'re online.'**
  String get signingPublicFinishOffline;

  /// No description provided for @signingPublicChanged.
  ///
  /// In en, this message translates to:
  /// **'This document changed in the meantime. We reloaded it.'**
  String get signingPublicChanged;

  /// No description provided for @signingPublicLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this page?'**
  String get signingPublicLeaveTitle;

  /// No description provided for @signingPublicLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'Some entries haven\'t been saved yet. If you leave now, they are lost.'**
  String get signingPublicLeaveBody;

  /// No description provided for @signingPublicLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get signingPublicLeave;

  /// No description provided for @signingPublicStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get signingPublicStay;

  /// No description provided for @signingPublicDocumentPage.
  ///
  /// In en, this message translates to:
  /// **'Page {number}'**
  String signingPublicDocumentPage(int number);

  /// No description provided for @signingPublicNoFields.
  ///
  /// In en, this message translates to:
  /// **'There is nothing to fill in for you. Review and finish.'**
  String get signingPublicNoFields;

  /// No description provided for @signingPublicLoadingDocument.
  ///
  /// In en, this message translates to:
  /// **'Loading the document…'**
  String get signingPublicLoadingDocument;

  /// No description provided for @signingPublicSignatureSaved.
  ///
  /// In en, this message translates to:
  /// **'Signature added'**
  String get signingPublicSignatureSaved;

  /// No description provided for @signingProblemPrefRange.
  ///
  /// In en, this message translates to:
  /// **'One of the settings is outside its allowed range.'**
  String get signingProblemPrefRange;

  /// No description provided for @signingPaletteHint.
  ///
  /// In en, this message translates to:
  /// **'Drag onto the page, or tap and then tap the page'**
  String get signingPaletteHint;

  /// No description provided for @signingPartyEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit party'**
  String get signingPartyEditTitle;

  /// No description provided for @signingColorNone.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get signingColorNone;

  /// No description provided for @signingSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get signingSave;

  /// No description provided for @signingTabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get signingTabSettings;

  /// No description provided for @emailResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get emailResetTitle;

  /// No description provided for @emailResetBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your username or account email. NeoCloud will send a reset link if it can match the account.'**
  String get emailResetBody;

  /// No description provided for @emailSendLink.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get emailSendLink;

  /// No description provided for @emailResetLinkSent.
  ///
  /// In en, this message translates to:
  /// **'If that account has a confirmed email, NeoCloud will send a password reset link.'**
  String get emailResetLinkSent;

  /// No description provided for @emailCheckInbox.
  ///
  /// In en, this message translates to:
  /// **'We sent a confirmation link to {email}. Confirm your address, then sign in.'**
  String emailCheckInbox(String email);

  /// No description provided for @emailCheckInboxNoAddress.
  ///
  /// In en, this message translates to:
  /// **'Check your email to confirm your NeoCloud account before signing in.'**
  String get emailCheckInboxNoAddress;

  /// No description provided for @emailResendConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Resend confirmation email'**
  String get emailResendConfirmation;

  /// No description provided for @emailConfirmationResent.
  ///
  /// In en, this message translates to:
  /// **'If that account is waiting for confirmation, we sent a new link.'**
  String get emailConfirmationResent;

  /// No description provided for @emailNotConfirmedError.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email address before signing in. We sent you a link when you registered.'**
  String get emailNotConfirmedError;

  /// No description provided for @emailSendFailedError.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send the confirmation email. Please try again later.'**
  String get emailSendFailedError;

  /// No description provided for @emailVerifiedLabel.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get emailVerifiedLabel;

  /// No description provided for @emailUnverifiedLabel.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed'**
  String get emailUnverifiedLabel;

  /// No description provided for @emailCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current email: {email}'**
  String emailCurrent(String email);

  /// No description provided for @emailNone.
  ///
  /// In en, this message translates to:
  /// **'No email address yet.'**
  String get emailNone;

  /// No description provided for @emailSave.
  ///
  /// In en, this message translates to:
  /// **'Save email'**
  String get emailSave;

  /// No description provided for @emailSaved.
  ///
  /// In en, this message translates to:
  /// **'Email saved.'**
  String get emailSaved;

  /// No description provided for @emailPending.
  ///
  /// In en, this message translates to:
  /// **'We sent a confirmation link to {email}. Your current address stays in use until you confirm.'**
  String emailPending(String email);

  /// No description provided for @emailConfirmationSent.
  ///
  /// In en, this message translates to:
  /// **'Confirmation email sent.'**
  String get emailConfirmationSent;

  /// No description provided for @emailAdminTitle.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailAdminTitle;

  /// No description provided for @emailAdminDescription.
  ///
  /// In en, this message translates to:
  /// **'The mail account NeoCloud sends sign-up confirmations, password resets and account alerts from.'**
  String get emailAdminDescription;

  /// No description provided for @emailReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get emailReady;

  /// No description provided for @emailNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Not configured'**
  String get emailNotConfigured;

  /// No description provided for @emailSendWith.
  ///
  /// In en, this message translates to:
  /// **'Send with'**
  String get emailSendWith;

  /// No description provided for @emailSendWithSmtp.
  ///
  /// In en, this message translates to:
  /// **'SMTP server (below)'**
  String get emailSendWithSmtp;

  /// No description provided for @emailSendWithMailboxHelper.
  ///
  /// In en, this message translates to:
  /// **'Mail is sent from this NeoRouter mailbox, so no SMTP server is needed.'**
  String get emailSendWithMailboxHelper;

  /// No description provided for @emailNeoRouterMailboxHint.
  ///
  /// In en, this message translates to:
  /// **'To use a NeoRouter mailbox, allow this app to send from it in NeoRouter under API keys → Email access.'**
  String get emailNeoRouterMailboxHint;

  /// No description provided for @emailNeoRouterOff.
  ///
  /// In en, this message translates to:
  /// **'Email is turned off in NeoRouter. Turn it on there under Extensions, or send with an SMTP server.'**
  String get emailNeoRouterOff;

  /// No description provided for @emailOffInNeoRouter.
  ///
  /// In en, this message translates to:
  /// **'Off in NeoRouter'**
  String get emailOffInNeoRouter;

  /// No description provided for @emailNeoRouterConnection.
  ///
  /// In en, this message translates to:
  /// **'NeoRouter connection'**
  String get emailNeoRouterConnection;

  /// No description provided for @emailMissingNote.
  ///
  /// In en, this message translates to:
  /// **'Account email is off until these are set: {fields}.'**
  String emailMissingNote(String fields);

  /// No description provided for @emailSenderAddress.
  ///
  /// In en, this message translates to:
  /// **'Sender address'**
  String get emailSenderAddress;

  /// No description provided for @emailSenderHint.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud <no-reply@example.com>'**
  String get emailSenderHint;

  /// No description provided for @emailSmtpHost.
  ///
  /// In en, this message translates to:
  /// **'SMTP host'**
  String get emailSmtpHost;

  /// No description provided for @emailSmtpPort.
  ///
  /// In en, this message translates to:
  /// **'SMTP port'**
  String get emailSmtpPort;

  /// No description provided for @emailSmtpUser.
  ///
  /// In en, this message translates to:
  /// **'SMTP username'**
  String get emailSmtpUser;

  /// No description provided for @emailSmtpPassword.
  ///
  /// In en, this message translates to:
  /// **'SMTP password'**
  String get emailSmtpPassword;

  /// No description provided for @emailReplyTo.
  ///
  /// In en, this message translates to:
  /// **'Reply-To address'**
  String get emailReplyTo;

  /// No description provided for @emailBrandName.
  ///
  /// In en, this message translates to:
  /// **'Brand name'**
  String get emailBrandName;

  /// No description provided for @emailPublicUrl.
  ///
  /// In en, this message translates to:
  /// **'Public URL override'**
  String get emailPublicUrl;

  /// No description provided for @emailPublicUrlHelper.
  ///
  /// In en, this message translates to:
  /// **'For links in emails. Blank uses the server public URL.'**
  String get emailPublicUrlHelper;

  /// No description provided for @emailSupportUrl.
  ///
  /// In en, this message translates to:
  /// **'Support URL'**
  String get emailSupportUrl;

  /// No description provided for @emailLinkLifetime.
  ///
  /// In en, this message translates to:
  /// **'Link lifetime (hours)'**
  String get emailLinkLifetime;

  /// No description provided for @emailLinkLifetimeHelper.
  ///
  /// In en, this message translates to:
  /// **'How long confirmation links stay valid.'**
  String get emailLinkLifetimeHelper;

  /// No description provided for @emailValueStored.
  ///
  /// In en, this message translates to:
  /// **'A value is stored.'**
  String get emailValueStored;

  /// No description provided for @emailNothingStored.
  ///
  /// In en, this message translates to:
  /// **'Nothing stored yet.'**
  String get emailNothingStored;

  /// No description provided for @emailLeaveBlank.
  ///
  /// In en, this message translates to:
  /// **'Leave blank to keep the stored value'**
  String get emailLeaveBlank;

  /// No description provided for @emailImplicitTls.
  ///
  /// In en, this message translates to:
  /// **'Implicit TLS'**
  String get emailImplicitTls;

  /// No description provided for @emailImplicitTlsHelper.
  ///
  /// In en, this message translates to:
  /// **'Use TLS from the start of the connection, usually on port 465.'**
  String get emailImplicitTlsHelper;

  /// No description provided for @emailRequireStarttls.
  ///
  /// In en, this message translates to:
  /// **'Require STARTTLS'**
  String get emailRequireStarttls;

  /// No description provided for @emailRequireStarttlsHelper.
  ///
  /// In en, this message translates to:
  /// **'Refuse to send unless the connection upgrades to TLS.'**
  String get emailRequireStarttlsHelper;

  /// No description provided for @emailRejectInvalidTls.
  ///
  /// In en, this message translates to:
  /// **'Reject invalid TLS certificates'**
  String get emailRejectInvalidTls;

  /// No description provided for @emailRejectInvalidTlsHelper.
  ///
  /// In en, this message translates to:
  /// **'Turn off only for a mail server with a self-signed certificate.'**
  String get emailRejectInvalidTlsHelper;

  /// No description provided for @emailConfirmSignups.
  ///
  /// In en, this message translates to:
  /// **'Confirm new sign-ups'**
  String get emailConfirmSignups;

  /// No description provided for @emailConfirmSignupsHelper.
  ///
  /// In en, this message translates to:
  /// **'New accounts confirm their email address before signing in.'**
  String get emailConfirmSignupsHelper;

  /// No description provided for @emailConfirmChanges.
  ///
  /// In en, this message translates to:
  /// **'Confirm email changes'**
  String get emailConfirmChanges;

  /// No description provided for @emailConfirmChangesHelper.
  ///
  /// In en, this message translates to:
  /// **'A changed email address is confirmed before it is used.'**
  String get emailConfirmChangesHelper;

  /// No description provided for @emailNotifyLogin.
  ///
  /// In en, this message translates to:
  /// **'New sign-in alerts'**
  String get emailNotifyLogin;

  /// No description provided for @emailNotifyLoginHelper.
  ///
  /// In en, this message translates to:
  /// **'Email account owners about sign-ins from a new device.'**
  String get emailNotifyLoginHelper;

  /// No description provided for @emailNotifyChanges.
  ///
  /// In en, this message translates to:
  /// **'Account change alerts'**
  String get emailNotifyChanges;

  /// No description provided for @emailNotifyChangesHelper.
  ///
  /// In en, this message translates to:
  /// **'Email account owners when their account details change.'**
  String get emailNotifyChangesHelper;

  /// No description provided for @emailSaveSettings.
  ///
  /// In en, this message translates to:
  /// **'Save email settings'**
  String get emailSaveSettings;

  /// No description provided for @emailSettingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Email settings saved.'**
  String get emailSettingsSaved;

  /// No description provided for @emailRemovePassword.
  ///
  /// In en, this message translates to:
  /// **'Remove SMTP password'**
  String get emailRemovePassword;

  /// No description provided for @emailRemovePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove the SMTP password?'**
  String get emailRemovePasswordTitle;

  /// No description provided for @emailRemovePasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Mail servers that need a password will refuse to send until a new one is saved. Other changes in this form are saved too.'**
  String get emailRemovePasswordBody;

  /// No description provided for @emailRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get emailRemove;

  /// No description provided for @emailPasswordRemoved.
  ///
  /// In en, this message translates to:
  /// **'SMTP password removed.'**
  String get emailPasswordRemoved;

  /// No description provided for @emailPortInvalid.
  ///
  /// In en, this message translates to:
  /// **'SMTP port must be a whole number from 1 to 65535.'**
  String get emailPortInvalid;

  /// No description provided for @emailLifetimeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Link lifetime must be from 1 to 8760 hours.'**
  String get emailLifetimeInvalid;

  /// No description provided for @emailUrlInvalid.
  ///
  /// In en, this message translates to:
  /// **'{field} must be an http or https address.'**
  String emailUrlInvalid(String field);

  /// No description provided for @emailTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Send a test email'**
  String get emailTestTitle;

  /// No description provided for @emailTestHelper.
  ///
  /// In en, this message translates to:
  /// **'Uses the saved settings. Save your changes first.'**
  String get emailTestHelper;

  /// No description provided for @emailTestTo.
  ///
  /// In en, this message translates to:
  /// **'Send to'**
  String get emailTestTo;

  /// No description provided for @emailTestSend.
  ///
  /// In en, this message translates to:
  /// **'Send test email'**
  String get emailTestSend;

  /// No description provided for @emailTestSent.
  ///
  /// In en, this message translates to:
  /// **'Test email sent to {to}.'**
  String emailTestSent(String to);

  /// No description provided for @emailTestSentGeneric.
  ///
  /// In en, this message translates to:
  /// **'Test email sent.'**
  String get emailTestSentGeneric;

  /// No description provided for @emailTestNeedsAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter an address to send the test to.'**
  String get emailTestNeedsAddress;

  /// No description provided for @emailUnverified.
  ///
  /// In en, this message translates to:
  /// **'Email unverified'**
  String get emailUnverified;

  /// No description provided for @emailMarkVerified.
  ///
  /// In en, this message translates to:
  /// **'Mark email as verified'**
  String get emailMarkVerified;

  /// No description provided for @emailMarkedVerified.
  ///
  /// In en, this message translates to:
  /// **'{user}\'s email is marked as verified.'**
  String emailMarkedVerified(String user);

  /// No description provided for @signingTabMine.
  ///
  /// In en, this message translates to:
  /// **'My documents'**
  String get signingTabMine;

  /// No description provided for @signingTabTodo.
  ///
  /// In en, this message translates to:
  /// **'To sign'**
  String get signingTabTodo;

  /// No description provided for @signingTabDone.
  ///
  /// In en, this message translates to:
  /// **'Signed by me'**
  String get signingTabDone;

  /// No description provided for @signingInboxEmptyTodoTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to sign right now'**
  String get signingInboxEmptyTodoTitle;

  /// No description provided for @signingInboxEmptyTodoBody.
  ///
  /// In en, this message translates to:
  /// **'When someone asks you to sign a document, it shows up here. This works for requests sent to your confirmed email address.'**
  String get signingInboxEmptyTodoBody;

  /// No description provided for @signingInboxEmptyDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing signed yet'**
  String get signingInboxEmptyDoneTitle;

  /// No description provided for @signingInboxEmptyDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Documents you sign with this account appear here.'**
  String get signingInboxEmptyDoneBody;

  /// No description provided for @signingInboxFrom.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String signingInboxFrom(String name);

  /// No description provided for @signingInboxReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to sign'**
  String get signingInboxReady;

  /// No description provided for @signingInboxWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for others'**
  String get signingInboxWaiting;

  /// No description provided for @signingInboxOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get signingInboxOpen;

  /// No description provided for @signingInboxSignedOn.
  ///
  /// In en, this message translates to:
  /// **'Signed {date}'**
  String signingInboxSignedOn(String date);

  /// No description provided for @signingInboxOpenSaved.
  ///
  /// In en, this message translates to:
  /// **'Open saved copy'**
  String get signingInboxOpenSaved;

  /// No description provided for @signingInboxOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this request. Please try again.'**
  String get signingInboxOpenFailed;

  /// No description provided for @signingMailInvitationHint.
  ///
  /// In en, this message translates to:
  /// **'The invitation goes to this address'**
  String get signingMailInvitationHint;

  /// No description provided for @signingMailSend.
  ///
  /// In en, this message translates to:
  /// **'Send invitation emails'**
  String get signingMailSend;

  /// No description provided for @signingMailSendHint.
  ///
  /// In en, this message translates to:
  /// **'Everyone with an email address gets their link by mail.'**
  String get signingMailSendHint;

  /// No description provided for @signingMailSendNoAddress.
  ///
  /// In en, this message translates to:
  /// **'Add an email address above to send the invitation by mail.'**
  String get signingMailSendNoAddress;

  /// No description provided for @signingMailMessage.
  ///
  /// In en, this message translates to:
  /// **'Personal message (optional)'**
  String get signingMailMessage;

  /// No description provided for @signingMailMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Shown in the invitation email'**
  String get signingMailMessageHint;

  /// No description provided for @signingMailReminders.
  ///
  /// In en, this message translates to:
  /// **'Remind automatically'**
  String get signingMailReminders;

  /// No description provided for @signingMailRemindOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get signingMailRemindOff;

  /// No description provided for @signingMailRemindEvery.
  ///
  /// In en, this message translates to:
  /// **'Every {days} days'**
  String signingMailRemindEvery(int days);

  /// No description provided for @signingThisIsMe.
  ///
  /// In en, this message translates to:
  /// **'This is me'**
  String get signingThisIsMe;

  /// No description provided for @signingThisIsMeOn.
  ///
  /// In en, this message translates to:
  /// **'This is you'**
  String get signingThisIsMeOn;

  /// No description provided for @signingAddMe.
  ///
  /// In en, this message translates to:
  /// **'Add me as a party'**
  String get signingAddMe;

  /// No description provided for @signingSignNow.
  ///
  /// In en, this message translates to:
  /// **'Sign yourself now'**
  String get signingSignNow;

  /// No description provided for @signingSignNowFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open your signing page. You can try again from the progress page.'**
  String get signingSignNowFailed;

  /// No description provided for @signingMailSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitations are on their way'**
  String get signingMailSentTitle;

  /// No description provided for @signingMailSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 invitation email is on its way} other{{count} invitation emails are on their way}}'**
  String signingMailSummary(int count);

  /// No description provided for @signingMailSomeFailed.
  ///
  /// In en, this message translates to:
  /// **'Some emails couldn\'t be sent. Copy their link below and share it yourself.'**
  String get signingMailSomeFailed;

  /// No description provided for @signingDeliverySent.
  ///
  /// In en, this message translates to:
  /// **'Email sent'**
  String get signingDeliverySent;

  /// No description provided for @signingDeliveryQueued.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get signingDeliveryQueued;

  /// No description provided for @signingDeliveryFailed.
  ///
  /// In en, this message translates to:
  /// **'Email failed'**
  String get signingDeliveryFailed;

  /// No description provided for @signingDeliveryNoEmail.
  ///
  /// In en, this message translates to:
  /// **'No email address'**
  String get signingDeliveryNoEmail;

  /// No description provided for @signingDeliverySkipped.
  ///
  /// In en, this message translates to:
  /// **'Not emailed'**
  String get signingDeliverySkipped;

  /// No description provided for @signingDeliveryFailedHelp.
  ///
  /// In en, this message translates to:
  /// **'The invitation could not be sent. Copy the link instead.'**
  String get signingDeliveryFailedHelp;

  /// No description provided for @signingDeliveryLastSent.
  ///
  /// In en, this message translates to:
  /// **'Last sent {date}'**
  String signingDeliveryLastSent(String date);

  /// No description provided for @signingRemindersSent.
  ///
  /// In en, this message translates to:
  /// **'Reminders sent: {count}'**
  String signingRemindersSent(int count);

  /// No description provided for @signingNextReminder.
  ///
  /// In en, this message translates to:
  /// **'Next automatic reminder {date}'**
  String signingNextReminder(String date);

  /// No description provided for @signingAutoRemind.
  ///
  /// In en, this message translates to:
  /// **'Automatic reminders every {days} days'**
  String signingAutoRemind(int days);

  /// No description provided for @signingRemindSend.
  ///
  /// In en, this message translates to:
  /// **'Send reminder'**
  String get signingRemindSend;

  /// No description provided for @signingRemindSent.
  ///
  /// In en, this message translates to:
  /// **'Reminder sent to {name}'**
  String signingRemindSent(String name);

  /// No description provided for @signingRemindWait.
  ///
  /// In en, this message translates to:
  /// **'Next reminder in {time}'**
  String signingRemindWait(String time);

  /// No description provided for @signingRemindNotActive.
  ///
  /// In en, this message translates to:
  /// **'{name} can\'t sign right now, so there is nothing to remind.'**
  String signingRemindNotActive(String name);

  /// No description provided for @signingRemindNoEmail.
  ///
  /// In en, this message translates to:
  /// **'There is no email address for {name}.'**
  String signingRemindNoEmail(String name);

  /// No description provided for @signingRemindNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'This server can\'t send email right now.'**
  String get signingRemindNotConfigured;

  /// No description provided for @signingRemindFailed.
  ///
  /// In en, this message translates to:
  /// **'The reminder couldn\'t be sent. Please try again later.'**
  String get signingRemindFailed;

  /// No description provided for @signingRemindOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. The reminder wasn\'t sent.'**
  String get signingRemindOffline;

  /// No description provided for @signingRemindAll.
  ///
  /// In en, this message translates to:
  /// **'Remind everyone who hasn\'t signed'**
  String get signingRemindAll;

  /// No description provided for @signingRemindAllDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No reminders sent.} =1{1 reminder sent.} other{{count} reminders sent.}}'**
  String signingRemindAllDone(int count);

  /// No description provided for @signingRemindAllSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person could not be reminded yet.} other{{count} people could not be reminded yet.}}'**
  String signingRemindAllSkipped(int count);

  /// No description provided for @signingMailFailedBanner.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Mail delivery failed for 1 party} other{Mail delivery failed for {count} parties}}'**
  String signingMailFailedBanner(int count);

  /// No description provided for @signingMailResend.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get signingMailResend;

  /// No description provided for @signingMailResent.
  ///
  /// In en, this message translates to:
  /// **'The invitation was sent again.'**
  String get signingMailResent;

  /// No description provided for @signingMailCopies.
  ///
  /// In en, this message translates to:
  /// **'Completed. Copies were emailed to {emails}.'**
  String signingMailCopies(String emails);

  /// No description provided for @signingClaimTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re signed in as {name}'**
  String signingClaimTitle(String name);

  /// No description provided for @signingClaimBody.
  ///
  /// In en, this message translates to:
  /// **'Use your saved details to sign faster.'**
  String get signingClaimBody;

  /// No description provided for @signingClaimUse.
  ///
  /// In en, this message translates to:
  /// **'Use my details'**
  String get signingClaimUse;

  /// No description provided for @signingClaimSkip.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get signingClaimSkip;

  /// No description provided for @signingClaimFailed.
  ///
  /// In en, this message translates to:
  /// **'Your saved details couldn\'t be loaded. You can fill in the form by hand.'**
  String get signingClaimFailed;

  /// No description provided for @signingClaimFilled.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 field filled in from your profile. You can still change it.} other{{count} fields filled in from your profile. You can still change them.}}'**
  String signingClaimFilled(int count);

  /// No description provided for @signingClaimNothing.
  ///
  /// In en, this message translates to:
  /// **'There was nothing to fill in yet. Add details in Settings under Signing profile.'**
  String get signingClaimNothing;

  /// No description provided for @signingSignInHint.
  ///
  /// In en, this message translates to:
  /// **'Have an account? Sign in to fill this in faster'**
  String get signingSignInHint;

  /// No description provided for @signingFromProfile.
  ///
  /// In en, this message translates to:
  /// **'From your profile'**
  String get signingFromProfile;

  /// No description provided for @signingReviewFromProfile.
  ///
  /// In en, this message translates to:
  /// **'Everything is filled in. Review and finish.'**
  String get signingReviewFromProfile;

  /// No description provided for @signingSavedCopy.
  ///
  /// In en, this message translates to:
  /// **'A copy was saved to Signed documents in your cloud.'**
  String get signingSavedCopy;

  /// No description provided for @signingSavedCopyOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get signingSavedCopyOpen;

  /// No description provided for @signingOpenNeoCloud.
  ///
  /// In en, this message translates to:
  /// **'Open NeoCloud'**
  String get signingOpenNeoCloud;

  /// No description provided for @signingProfilePage.
  ///
  /// In en, this message translates to:
  /// **'Signing profile'**
  String get signingProfilePage;

  /// No description provided for @signingProfilePageDescription.
  ///
  /// In en, this message translates to:
  /// **'Details and signatures NeoCloud fills in when you sign, and where signed copies go.'**
  String get signingProfilePageDescription;

  /// No description provided for @signingProfileDetails.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get signingProfileDetails;

  /// No description provided for @signingProfileDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Used to fill in name, email and phone fields.'**
  String get signingProfileDetailsHint;

  /// No description provided for @signingProfilePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get signingProfilePhone;

  /// No description provided for @signingProfileSignatures.
  ///
  /// In en, this message translates to:
  /// **'Signatures'**
  String get signingProfileSignatures;

  /// No description provided for @signingProfileSignaturesHint.
  ///
  /// In en, this message translates to:
  /// **'Kept encrypted on your server. The default one is used first.'**
  String get signingProfileSignaturesHint;

  /// No description provided for @signingProfileInitials.
  ///
  /// In en, this message translates to:
  /// **'Initials'**
  String get signingProfileInitials;

  /// No description provided for @signingProfileInitialsHint.
  ///
  /// In en, this message translates to:
  /// **'For fields that ask for your initials.'**
  String get signingProfileInitialsHint;

  /// No description provided for @signingProfileAddSignature.
  ///
  /// In en, this message translates to:
  /// **'Add a signature'**
  String get signingProfileAddSignature;

  /// No description provided for @signingProfileAddInitials.
  ///
  /// In en, this message translates to:
  /// **'Add initials'**
  String get signingProfileAddInitials;

  /// No description provided for @signingProfileLimit.
  ///
  /// In en, this message translates to:
  /// **'You can keep up to {count}.'**
  String signingProfileLimit(int count);

  /// No description provided for @signingProfileUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Unnamed'**
  String get signingProfileUnnamed;

  /// No description provided for @signingProfileDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get signingProfileDefault;

  /// No description provided for @signingProfileMakeDefault.
  ///
  /// In en, this message translates to:
  /// **'Make default'**
  String get signingProfileMakeDefault;

  /// No description provided for @signingProfileRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get signingProfileRename;

  /// No description provided for @signingProfileDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get signingProfileDelete;

  /// No description provided for @signingProfileDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this picture?'**
  String get signingProfileDeleteTitle;

  /// No description provided for @signingProfileDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It is removed from your profile. Documents you already signed keep theirs.'**
  String get signingProfileDeleteBody;

  /// No description provided for @signingProfileLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get signingProfileLabel;

  /// No description provided for @signingProfileValue.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get signingProfileValue;

  /// No description provided for @signingProfilePresets.
  ///
  /// In en, this message translates to:
  /// **'Saved details'**
  String get signingProfilePresets;

  /// No description provided for @signingProfilePresetsHint.
  ///
  /// In en, this message translates to:
  /// **'Text like your address or company, filled into matching fields.'**
  String get signingProfilePresetsHint;

  /// No description provided for @signingProfileAddDetail.
  ///
  /// In en, this message translates to:
  /// **'Add a detail'**
  String get signingProfileAddDetail;

  /// No description provided for @signingProfileAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get signingProfileAddress;

  /// No description provided for @signingProfileCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get signingProfileCompany;

  /// No description provided for @signingProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get signingProfileTitle;

  /// No description provided for @signingProfileBehavior.
  ///
  /// In en, this message translates to:
  /// **'What happens when you sign'**
  String get signingProfileBehavior;

  /// No description provided for @signingProfileAutoFill.
  ///
  /// In en, this message translates to:
  /// **'Fill in my details automatically'**
  String get signingProfileAutoFill;

  /// No description provided for @signingProfileAutoFillHint.
  ///
  /// In en, this message translates to:
  /// **'You can still change everything before you finish.'**
  String get signingProfileAutoFillHint;

  /// No description provided for @signingProfileAutoSave.
  ///
  /// In en, this message translates to:
  /// **'Save signed documents to my cloud'**
  String get signingProfileAutoSave;

  /// No description provided for @signingProfileAutoSaveHint.
  ///
  /// In en, this message translates to:
  /// **'A copy of each finished document is filed for you.'**
  String get signingProfileAutoSaveHint;

  /// No description provided for @signingProfileFolder.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get signingProfileFolder;

  /// No description provided for @signingProfileFolderDefault.
  ///
  /// In en, this message translates to:
  /// **'Signed documents'**
  String get signingProfileFolderDefault;

  /// No description provided for @signingProfileFolderChange.
  ///
  /// In en, this message translates to:
  /// **'Choose folder'**
  String get signingProfileFolderChange;

  /// No description provided for @signingProfileFolderPick.
  ///
  /// In en, this message translates to:
  /// **'Folder for signed documents'**
  String get signingProfileFolderPick;

  /// No description provided for @signingProfileFolderHere.
  ///
  /// In en, this message translates to:
  /// **'Use this folder'**
  String get signingProfileFolderHere;

  /// No description provided for @signingProfileNotify.
  ///
  /// In en, this message translates to:
  /// **'Email me when someone signs'**
  String get signingProfileNotify;

  /// No description provided for @signingProfileNotifyHint.
  ///
  /// In en, this message translates to:
  /// **'One mail for every signature on your documents.'**
  String get signingProfileNotifyHint;

  /// No description provided for @signingProfileUnsaved.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes.'**
  String get signingProfileUnsaved;

  /// No description provided for @signingProfileSaved.
  ///
  /// In en, this message translates to:
  /// **'All changes are saved.'**
  String get signingProfileSaved;

  /// No description provided for @signingRemindLimit.
  ///
  /// In en, this message translates to:
  /// **'{name} has already been reminded as often as possible.'**
  String signingRemindLimit(String name);

  /// No description provided for @signingDeliveryWaitsTurn.
  ///
  /// In en, this message translates to:
  /// **'Email follows when it is their turn'**
  String get signingDeliveryWaitsTurn;

  /// No description provided for @signingMailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email address in Settings before sending requests by email. You can still copy the links.'**
  String get signingMailNotVerified;

  /// No description provided for @signingMailQuota.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached today\'s limit for signing emails, or this address has received enough for today. Try again tomorrow, or copy the links and send them yourself.'**
  String get signingMailQuota;

  /// No description provided for @signingDeliveryErrorUnreachable.
  ///
  /// In en, this message translates to:
  /// **'The mail server could not be reached.'**
  String get signingDeliveryErrorUnreachable;

  /// No description provided for @signingDeliveryErrorRejected.
  ///
  /// In en, this message translates to:
  /// **'The mail server refused the message.'**
  String get signingDeliveryErrorRejected;

  /// No description provided for @signingDeliveryErrorInvalidAddress.
  ///
  /// In en, this message translates to:
  /// **'The address was not accepted.'**
  String get signingDeliveryErrorInvalidAddress;

  /// No description provided for @signingDeliveryErrorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many emails were sent just now.'**
  String get signingDeliveryErrorRateLimited;

  /// No description provided for @signingDeliveryErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'The email could not be sent.'**
  String get signingDeliveryErrorUnknown;

  /// No description provided for @emailSigningMails.
  ///
  /// In en, this message translates to:
  /// **'Signing emails'**
  String get emailSigningMails;

  /// No description provided for @emailSigningMailsHelper.
  ///
  /// In en, this message translates to:
  /// **'Invitations, reminders and completion emails for signing requests. Switch off to stop all of them at once.'**
  String get emailSigningMailsHelper;

  /// No description provided for @signingClaimWillFill.
  ///
  /// In en, this message translates to:
  /// **'These saved details will be filled in:'**
  String get signingClaimWillFill;

  /// No description provided for @signingClaimFillLine.
  ///
  /// In en, this message translates to:
  /// **'{field}: {value}'**
  String signingClaimFillLine(String field, String value);

  /// No description provided for @signingClaimFillSignature.
  ///
  /// In en, this message translates to:
  /// **'{field}: your saved signature'**
  String signingClaimFillSignature(String field);

  /// No description provided for @signingClaimFillMore.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String signingClaimFillMore(int count);

  /// No description provided for @deviceWipeAction.
  ///
  /// In en, this message translates to:
  /// **'Erase…'**
  String get deviceWipeAction;

  /// No description provided for @deviceWipeTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out “{name}” and erase its data?'**
  String deviceWipeTitle(String name);

  /// No description provided for @deviceWipeMessage.
  ///
  /// In en, this message translates to:
  /// **'This device is signed out right away. The next time it connects to NeoCloud, it removes the NeoCloud data stored on it.'**
  String get deviceWipeMessage;

  /// No description provided for @deviceWipeSignOutOnly.
  ///
  /// In en, this message translates to:
  /// **'Sign out only'**
  String get deviceWipeSignOutOnly;

  /// No description provided for @deviceWipeEraseFiles.
  ///
  /// In en, this message translates to:
  /// **'Sign out and erase NeoCloud files on that device'**
  String get deviceWipeEraseFiles;

  /// No description provided for @deviceWipeNeverConnects.
  ///
  /// In en, this message translates to:
  /// **'A device that never connects again can’t erase anything. It stays signed out either way.'**
  String get deviceWipeNeverConnects;

  /// No description provided for @deviceWipeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out and erase'**
  String get deviceWipeConfirm;

  /// No description provided for @deviceWipeRequested.
  ///
  /// In en, this message translates to:
  /// **'{name} is signed out. It will erase its NeoCloud data the next time it connects.'**
  String deviceWipeRequested(String name);

  /// No description provided for @deviceWipePending.
  ///
  /// In en, this message translates to:
  /// **'Signed out. Waiting to erase its data when it connects.'**
  String get deviceWipePending;

  /// No description provided for @deviceWipeCancel.
  ///
  /// In en, this message translates to:
  /// **'Call off'**
  String get deviceWipeCancel;

  /// No description provided for @deviceErasedOn.
  ///
  /// In en, this message translates to:
  /// **'Erased {date}'**
  String deviceErasedOn(String date);

  /// No description provided for @deviceWipeDelivered.
  ///
  /// In en, this message translates to:
  /// **'{name} has erased its NeoCloud data.'**
  String deviceWipeDelivered(String name);

  /// No description provided for @deviceWipedNotice.
  ///
  /// In en, this message translates to:
  /// **'This device was signed out remotely and its NeoCloud data was erased.'**
  String get deviceWipedNotice;

  /// No description provided for @requestFiles.
  ///
  /// In en, this message translates to:
  /// **'Request files'**
  String get requestFiles;

  /// No description provided for @requestFilesHere.
  ///
  /// In en, this message translates to:
  /// **'Request files into this folder'**
  String get requestFilesHere;

  /// No description provided for @requestFilesCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied. Anyone with it can send files to “{name}” without seeing what’s inside.'**
  String requestFilesCopied(String name);

  /// No description provided for @requestFilesOptions.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get requestFilesOptions;

  /// No description provided for @shareUploadCapTitle.
  ///
  /// In en, this message translates to:
  /// **'Total upload size'**
  String get shareUploadCapTitle;

  /// No description provided for @shareUploadCapHint.
  ///
  /// In en, this message translates to:
  /// **'Visitors can send up to this much through the link in total.'**
  String get shareUploadCapHint;

  /// No description provided for @officeEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get officeEdit;

  /// No description provided for @officeViewOnly.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get officeViewOnly;

  /// No description provided for @officeOpenInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get officeOpenInBrowser;

  /// No description provided for @officeOpenInBrowserHint.
  ///
  /// In en, this message translates to:
  /// **'The document opens in your browser.'**
  String get officeOpenInBrowserHint;

  /// No description provided for @officeOpenedInBrowser.
  ///
  /// In en, this message translates to:
  /// **'The document is open in your browser. You can come back here when you are done.'**
  String get officeOpenedInBrowser;

  /// No description provided for @officeAdminTitle.
  ///
  /// In en, this message translates to:
  /// **'Document editor'**
  String get officeAdminTitle;

  /// No description provided for @officeAdminDescription.
  ///
  /// In en, this message translates to:
  /// **'Let people edit Word, Excel and PowerPoint files in the browser, together, with a Collabora Online you run yourself.'**
  String get officeAdminDescription;

  /// No description provided for @officeAdminUrl.
  ///
  /// In en, this message translates to:
  /// **'Editor address'**
  String get officeAdminUrl;

  /// No description provided for @officeAdminUrlHelper.
  ///
  /// In en, this message translates to:
  /// **'Where Collabora Online can be reached, for example https://office.example.com.'**
  String get officeAdminUrlHelper;

  /// No description provided for @officeAdminHostUrl.
  ///
  /// In en, this message translates to:
  /// **'Address of NeoCloud for the editor'**
  String get officeAdminHostUrl;

  /// No description provided for @officeAdminHostUrlHelper.
  ///
  /// In en, this message translates to:
  /// **'Only if the editor reaches NeoCloud differently than people do, for example inside Docker. Leave empty otherwise.'**
  String get officeAdminHostUrlHelper;

  /// No description provided for @officeAdminEnable.
  ///
  /// In en, this message translates to:
  /// **'Edit documents in the browser'**
  String get officeAdminEnable;

  /// No description provided for @officeAdminEnableHelper.
  ///
  /// In en, this message translates to:
  /// **'Saving checks that the editor answers before this turns on.'**
  String get officeAdminEnableHelper;

  /// No description provided for @officeAdminFormats.
  ///
  /// In en, this message translates to:
  /// **'Opens: {formats}'**
  String officeAdminFormats(String formats);

  /// No description provided for @officeAdminSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get officeAdminSave;

  /// No description provided for @officeAdminCheck.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get officeAdminCheck;

  /// No description provided for @officeAdminSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get officeAdminSaved;

  /// No description provided for @officeAdminChecked.
  ///
  /// In en, this message translates to:
  /// **'The editor answered.'**
  String get officeAdminChecked;

  /// No description provided for @officeAdminStateOk.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get officeAdminStateOk;

  /// No description provided for @officeAdminStateError.
  ///
  /// In en, this message translates to:
  /// **'Not reachable'**
  String get officeAdminStateError;

  /// No description provided for @officeAdminStateOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get officeAdminStateOff;

  /// No description provided for @officeAdminStateUnconfigured.
  ///
  /// In en, this message translates to:
  /// **'Not set up'**
  String get officeAdminStateUnconfigured;

  /// No description provided for @activityNav.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activityNav;

  /// No description provided for @activityTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activityTitle;

  /// No description provided for @activitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'What happened to your files and to files shared with you.'**
  String get activitySubtitle;

  /// No description provided for @activityScopeAll.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get activityScopeAll;

  /// No description provided for @activityScopeMine.
  ///
  /// In en, this message translates to:
  /// **'My files'**
  String get activityScopeMine;

  /// No description provided for @activityScopeShared.
  ///
  /// In en, this message translates to:
  /// **'Shared with me'**
  String get activityScopeShared;

  /// No description provided for @activityEmpty.
  ///
  /// In en, this message translates to:
  /// **'No activity yet'**
  String get activityEmpty;

  /// No description provided for @activityEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Uploads, changes and comments show up here.'**
  String get activityEmptySubtitle;

  /// No description provided for @activityLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get activityLoadMore;

  /// No description provided for @activityIn.
  ///
  /// In en, this message translates to:
  /// **'in {folder}'**
  String activityIn(String folder);

  /// No description provided for @activityUploaded.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, self{You uploaded {name}} other{{who} uploaded {name}}}'**
  String activityUploaded(String actor, String who, String name);

  /// No description provided for @activityUploadedMany.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, self{You uploaded {count} files} other{{who} uploaded {count} files}}'**
  String activityUploadedMany(String actor, String who, int count);

  /// No description provided for @activityFolder.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, self{You created the folder {name}} other{{who} created the folder {name}}}'**
  String activityFolder(String actor, String who, String name);

  /// No description provided for @activityFolderMany.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, self{You created {count} folders} other{{who} created {count} folders}}'**
  String activityFolderMany(String actor, String who, int count);

  /// No description provided for @activityCopied.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, self{You copied {name}} other{{who} copied {name}}}'**
  String activityCopied(String actor, String who, String name);

  /// No description provided for @activityCopiedMany.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, self{You copied {count} items} other{{who} copied {count} items}}'**
  String activityCopiedMany(String actor, String who, int count);

  /// No description provided for @activityVersion.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, self{You saved a new version of {name}} other{{who} saved a new version of {name}}}'**
  String activityVersion(String actor, String who, String name);

  /// No description provided for @activityRenamed.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, self{You renamed {from} to {name}} other{{who} renamed {from} to {name}}}'**
  String activityRenamed(String actor, String who, String from, String name);

  /// No description provided for @activityMoved.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, self{You moved {name}} other{{who} moved {name}}}'**
  String activityMoved(String actor, String who, String name);

  /// No description provided for @activityMovedMany.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, self{You moved {count} items} other{{who} moved {count} items}}'**
  String activityMovedMany(String actor, String who, int count);

  /// No description provided for @activityDeleted.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, self{You deleted {name}} other{{who} deleted {name}}}'**
  String activityDeleted(String actor, String who, String name);

  /// No description provided for @activityDeletedMany.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, self{You deleted {count} items} other{{who} deleted {count} items}}'**
  String activityDeletedMany(String actor, String who, int count);

  /// No description provided for @activityRestored.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, self{You restored {name}} other{{who} restored {name}}}'**
  String activityRestored(String actor, String who, String name);

  /// No description provided for @activityRestoredMany.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, self{You restored {count} items} other{{who} restored {count} items}}'**
  String activityRestoredMany(String actor, String who, int count);

  /// No description provided for @activitySharedWith.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, self{You shared {name} with {member}} other{{who} shared {name} with {member}}}'**
  String activitySharedWith(
    String actor,
    String who,
    String name,
    String member,
  );

  /// No description provided for @activitySharedWithYou.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, self{You shared {name}} other{{who} shared {name} with you}}'**
  String activitySharedWithYou(String actor, String who, String name);

  /// No description provided for @activityCommented.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, self{You commented on {name}} other{{who} commented on {name}}}'**
  String activityCommented(String actor, String who, String name);

  /// No description provided for @commentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get commentsTitle;

  /// No description provided for @commentsHint.
  ///
  /// In en, this message translates to:
  /// **'Write a comment…'**
  String get commentsHint;

  /// No description provided for @commentsPost.
  ///
  /// In en, this message translates to:
  /// **'Post comment'**
  String get commentsPost;

  /// No description provided for @commentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No comments yet'**
  String get commentsEmpty;

  /// No description provided for @commentsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Everyone who can open this item can read and write comments here.'**
  String get commentsEmptySubtitle;

  /// No description provided for @commentsEdited.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get commentsEdited;

  /// No description provided for @commentsLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Show older comments'**
  String get commentsLoadMore;

  /// No description provided for @commentsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this comment?'**
  String get commentsDeleteTitle;

  /// No description provided for @commentsDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This can’t be undone.'**
  String get commentsDeleteMessage;

  /// No description provided for @nodeDetailsAction.
  ///
  /// In en, this message translates to:
  /// **'Comments and activity'**
  String get nodeDetailsAction;

  /// No description provided for @pageCloudStorage.
  ///
  /// In en, this message translates to:
  /// **'Cloud storage'**
  String get pageCloudStorage;

  /// No description provided for @pageCloudStorageDescription.
  ///
  /// In en, this message translates to:
  /// **'Connect your own cloud storage, like Amazon S3, a WebDAV server or another Nextcloud, and browse it next to your files.'**
  String get pageCloudStorageDescription;

  /// No description provided for @cloudSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud storage'**
  String get cloudSectionTitle;

  /// No description provided for @cloudConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect cloud storage'**
  String get cloudConnect;

  /// No description provided for @cloudConnectAction.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get cloudConnectAction;

  /// No description provided for @cloudConnectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Connected storage'**
  String get cloudConnectedTitle;

  /// No description provided for @cloudConnectedDescription.
  ///
  /// In en, this message translates to:
  /// **'Your files stay where they are. NeoCloud only shows them here: they are not searched, synced or backed up by NeoCloud.'**
  String get cloudConnectedDescription;

  /// No description provided for @cloudNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing connected yet.'**
  String get cloudNone;

  /// No description provided for @cloudEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit connection'**
  String get cloudEdit;

  /// No description provided for @cloudDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get cloudDisconnect;

  /// No description provided for @cloudDisconnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect “{name}”?'**
  String cloudDisconnectTitle(String name);

  /// No description provided for @cloudDisconnectMessage.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud forgets this connection and its saved password. Your files at the provider are not touched.'**
  String get cloudDisconnectMessage;

  /// No description provided for @cloudProviderS3.
  ///
  /// In en, this message translates to:
  /// **'S3 (Amazon, Backblaze, Wasabi, MinIO …)'**
  String get cloudProviderS3;

  /// No description provided for @cloudProviderWebdav.
  ///
  /// In en, this message translates to:
  /// **'WebDAV or Nextcloud'**
  String get cloudProviderWebdav;

  /// No description provided for @cloudProviderSftp.
  ///
  /// In en, this message translates to:
  /// **'SFTP'**
  String get cloudProviderSftp;

  /// No description provided for @cloudName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get cloudName;

  /// No description provided for @cloudNameHint.
  ///
  /// In en, this message translates to:
  /// **'Shown as the folder name'**
  String get cloudNameHint;

  /// No description provided for @cloudEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Endpoint'**
  String get cloudEndpoint;

  /// No description provided for @cloudEndpointHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for Amazon S3'**
  String get cloudEndpointHint;

  /// No description provided for @cloudRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get cloudRegion;

  /// No description provided for @cloudBucket.
  ///
  /// In en, this message translates to:
  /// **'Bucket'**
  String get cloudBucket;

  /// No description provided for @cloudPrefix.
  ///
  /// In en, this message translates to:
  /// **'Folder in the bucket (optional)'**
  String get cloudPrefix;

  /// No description provided for @cloudAccessKey.
  ///
  /// In en, this message translates to:
  /// **'Access key ID'**
  String get cloudAccessKey;

  /// No description provided for @cloudSecretKey.
  ///
  /// In en, this message translates to:
  /// **'Secret access key'**
  String get cloudSecretKey;

  /// No description provided for @cloudWebdavUrl.
  ///
  /// In en, this message translates to:
  /// **'Address of the folder'**
  String get cloudWebdavUrl;

  /// No description provided for @cloudWebdavHelp.
  ///
  /// In en, this message translates to:
  /// **'For Nextcloud, use the WebDAV address from the Files settings and an app password.'**
  String get cloudWebdavHelp;

  /// No description provided for @cloudPassword.
  ///
  /// In en, this message translates to:
  /// **'Password or app password'**
  String get cloudPassword;

  /// No description provided for @cloudHost.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get cloudHost;

  /// No description provided for @cloudPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get cloudPort;

  /// No description provided for @cloudPrivateKey.
  ///
  /// In en, this message translates to:
  /// **'Private key (instead of a password)'**
  String get cloudPrivateKey;

  /// No description provided for @cloudSftpFolder.
  ///
  /// In en, this message translates to:
  /// **'Folder on the server'**
  String get cloudSftpFolder;

  /// No description provided for @cloudKeepSecret.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to keep the saved one'**
  String get cloudKeepSecret;

  /// No description provided for @cloudReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Read-only'**
  String get cloudReadOnly;

  /// No description provided for @cloudReadOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing can be uploaded, changed or deleted through NeoCloud.'**
  String get cloudReadOnlyHint;

  /// No description provided for @cloudTest.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get cloudTest;

  /// No description provided for @cloudTestOk.
  ///
  /// In en, this message translates to:
  /// **'Connected. {count} items found.'**
  String cloudTestOk(int count);

  /// No description provided for @cloudTestFailed.
  ///
  /// In en, this message translates to:
  /// **'The connection did not work. Check the details and try again.'**
  String get cloudTestFailed;

  /// No description provided for @cloudHostBlocked.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud is not allowed to connect to this address. Use an address that is reachable from the internet.'**
  String get cloudHostBlocked;

  /// No description provided for @cloudReadOnlyError.
  ///
  /// In en, this message translates to:
  /// **'This storage is read-only.'**
  String get cloudReadOnlyError;

  /// No description provided for @cloudLimitError.
  ///
  /// In en, this message translates to:
  /// **'You can connect up to 10 cloud storages.'**
  String get cloudLimitError;

  /// No description provided for @cloudNameExists.
  ///
  /// In en, this message translates to:
  /// **'That name is already taken here.'**
  String get cloudNameExists;

  /// No description provided for @cloudNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists at the provider.'**
  String get cloudNotFound;

  /// No description provided for @cloudFolderEmpty.
  ///
  /// In en, this message translates to:
  /// **'This folder is empty.'**
  String get cloudFolderEmpty;

  /// No description provided for @cloudTruncated.
  ///
  /// In en, this message translates to:
  /// **'Only the first {count} items are shown.'**
  String cloudTruncated(int count);

  /// No description provided for @cloudUploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded.'**
  String get cloudUploaded;

  /// No description provided for @cloudUploadTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Files over {size} can’t be uploaded here yet.'**
  String cloudUploadTooLarge(String size);

  /// No description provided for @cloudDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String cloudDeleteTitle(String name);

  /// No description provided for @cloudDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'It is deleted at the provider and can’t be recovered here.'**
  String get cloudDeleteMessage;

  /// No description provided for @cloudCopyToNeoCloud.
  ///
  /// In en, this message translates to:
  /// **'Copy to NeoCloud'**
  String get cloudCopyToNeoCloud;

  /// No description provided for @cloudCopyHere.
  ///
  /// In en, this message translates to:
  /// **'Copy here'**
  String get cloudCopyHere;

  /// No description provided for @cloudCopyFromNeoCloud.
  ///
  /// In en, this message translates to:
  /// **'Copy a file from NeoCloud'**
  String get cloudCopyFromNeoCloud;

  /// No description provided for @cloudPickFileTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a file to copy'**
  String get cloudPickFileTitle;

  /// No description provided for @cloudCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied.'**
  String get cloudCopied;

  /// No description provided for @deviceRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get deviceRename;

  /// No description provided for @deviceRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename this device'**
  String get deviceRenameTitle;

  /// No description provided for @handoffTitle.
  ///
  /// In en, this message translates to:
  /// **'Send to device'**
  String get handoffTitle;

  /// No description provided for @handoffSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{count} files}} · {size}'**
  String handoffSummary(int count, String size);

  /// No description provided for @handoffChooseFiles.
  ///
  /// In en, this message translates to:
  /// **'Choose files'**
  String get handoffChooseFiles;

  /// No description provided for @handoffPickDevice.
  ///
  /// In en, this message translates to:
  /// **'Send to…'**
  String get handoffPickDevice;

  /// No description provided for @handoffNoDevices.
  ///
  /// In en, this message translates to:
  /// **'No other device is online right now. Open NeoCloud on your other device and sign in to this account.'**
  String get handoffNoDevices;

  /// No description provided for @handoffKindPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get handoffKindPhone;

  /// No description provided for @handoffKindDesktop.
  ///
  /// In en, this message translates to:
  /// **'Computer'**
  String get handoffKindDesktop;

  /// No description provided for @handoffKindBrowser.
  ///
  /// In en, this message translates to:
  /// **'Browser'**
  String get handoffKindBrowser;

  /// No description provided for @handoffKindApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get handoffKindApp;

  /// No description provided for @handoffSending.
  ///
  /// In en, this message translates to:
  /// **'Sending to {name}…'**
  String handoffSending(String name);

  /// No description provided for @handoffWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to accept'**
  String handoffWaiting(String name);

  /// No description provided for @handoffDelivered.
  ///
  /// In en, this message translates to:
  /// **'{name} received your files.'**
  String handoffDelivered(String name);

  /// No description provided for @handoffDeclined.
  ///
  /// In en, this message translates to:
  /// **'{name} declined the files.'**
  String handoffDeclined(String name);

  /// No description provided for @handoffCancelled.
  ///
  /// In en, this message translates to:
  /// **'The send was cancelled.'**
  String get handoffCancelled;

  /// No description provided for @handoffExpired.
  ///
  /// In en, this message translates to:
  /// **'Nobody picked the files up in time.'**
  String get handoffExpired;

  /// No description provided for @handoffCancelSend.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get handoffCancelSend;

  /// No description provided for @handoffFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t send. Check your connection and try again.'**
  String get handoffFailed;

  /// No description provided for @handoffTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That is more than can be sent at once (2 GB, 50 files).'**
  String get handoffTooLarge;

  /// No description provided for @handoffDeviceGone.
  ///
  /// In en, this message translates to:
  /// **'That device went offline. Choose another one.'**
  String get handoffDeviceGone;

  /// No description provided for @handoffSaveToCloud.
  ///
  /// In en, this message translates to:
  /// **'Save to my NeoCloud'**
  String get handoffSaveToCloud;

  /// No description provided for @handoffIncomingTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{name} sent you a file} other{{name} sent you {count} files}}'**
  String handoffIncomingTitle(String name, int count);

  /// No description provided for @handoffAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get handoffAccept;

  /// No description provided for @handoffDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get handoffDecline;

  /// No description provided for @handoffSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get handoffSaved;

  /// No description provided for @handoffSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save the files. Ask to send them again.'**
  String get handoffSaveFailed;

  /// No description provided for @handoffNotifySwitch.
  ///
  /// In en, this message translates to:
  /// **'Notify me about incoming files'**
  String get handoffNotifySwitch;

  /// No description provided for @handoffNotifyHint.
  ///
  /// In en, this message translates to:
  /// **'Shows a notification in this browser when another of your devices sends you something.'**
  String get handoffNotifyHint;

  /// No description provided for @handoffNotifyBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked for this site in your browser settings.'**
  String get handoffNotifyBlocked;

  /// No description provided for @handoffReceiveSwitch.
  ///
  /// In en, this message translates to:
  /// **'Let my other devices send files here'**
  String get handoffReceiveSwitch;

  /// No description provided for @handoffReceiveHint.
  ///
  /// In en, this message translates to:
  /// **'Your other signed-in devices can then send files to this one, wherever they are.'**
  String get handoffReceiveHint;

  /// No description provided for @handoffSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Send to device'**
  String get handoffSectionTitle;

  /// No description provided for @handoffChannelOffers.
  ///
  /// In en, this message translates to:
  /// **'Incoming files'**
  String get handoffChannelOffers;

  /// No description provided for @handoffChannelService.
  ///
  /// In en, this message translates to:
  /// **'Ready to receive'**
  String get handoffChannelService;

  /// No description provided for @handoffChannelTransfers.
  ///
  /// In en, this message translates to:
  /// **'Receiving files'**
  String get handoffChannelTransfers;

  /// No description provided for @handoffServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud is ready to receive files'**
  String get handoffServiceTitle;

  /// No description provided for @handoffBackgroundOfferOne.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to send you a file'**
  String handoffBackgroundOfferOne(String name);

  /// No description provided for @handoffBackgroundOfferMany.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to send you {count} files'**
  String handoffBackgroundOfferMany(String name, String count);

  /// No description provided for @handoffReceivingFrom.
  ///
  /// In en, this message translates to:
  /// **'Receiving from {name}'**
  String handoffReceivingFrom(String name);

  /// No description provided for @handoffReceivedOne.
  ///
  /// In en, this message translates to:
  /// **'File received'**
  String get handoffReceivedOne;

  /// No description provided for @handoffReceivedMany.
  ///
  /// In en, this message translates to:
  /// **'{count} files received'**
  String handoffReceivedMany(String count);

  /// No description provided for @handoffSavedIn.
  ///
  /// In en, this message translates to:
  /// **'Saved in Downloads/NeoCloud'**
  String get handoffSavedIn;

  /// No description provided for @handoffOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get handoffOpen;

  /// No description provided for @handoffReceiveFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t receive the files'**
  String get handoffReceiveFailedTitle;

  /// No description provided for @handoffReceiveFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Ask {name} to send them again.'**
  String handoffReceiveFailedBody(String name);

  /// No description provided for @handoffBackgroundSwitch.
  ///
  /// In en, this message translates to:
  /// **'Receive files in the background'**
  String get handoffBackgroundSwitch;

  /// No description provided for @handoffBackgroundHint.
  ///
  /// In en, this message translates to:
  /// **'Get a popup to accept files from your other devices, even when NeoCloud is closed. Shows a small notification while it listens.'**
  String get handoffBackgroundHint;

  /// No description provided for @handoffBackgroundNeedsReceive.
  ///
  /// In en, this message translates to:
  /// **'Turn on “Let my other devices send files here” first.'**
  String get handoffBackgroundNeedsReceive;

  /// No description provided for @handoffBackgroundHintTitle.
  ///
  /// In en, this message translates to:
  /// **'Get files even when NeoCloud is closed?'**
  String get handoffBackgroundHintTitle;

  /// No description provided for @handoffBackgroundHintBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on “Receive files in the background” and your other devices can send you files at any time: you get a popup to accept them, and they land in your Downloads folder.'**
  String get handoffBackgroundHintBody;

  /// No description provided for @backgroundTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get backgroundTurnOn;

  /// No description provided for @backgroundTitleReceive.
  ///
  /// In en, this message translates to:
  /// **'Keep receiving files'**
  String get backgroundTitleReceive;

  /// No description provided for @backgroundTitleBoth.
  ///
  /// In en, this message translates to:
  /// **'Keep NeoCloud running'**
  String get backgroundTitleBoth;

  /// No description provided for @backgroundIntroReceiveAndroid.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud can tell you when another of your devices sends you files, even while the app is closed. To save battery, Android and your phone’s maker stop apps in the background; these settings keep NeoCloud listening.'**
  String get backgroundIntroReceiveAndroid;

  /// No description provided for @backgroundIntroBothAndroid.
  ///
  /// In en, this message translates to:
  /// **'Camera upload and receiving files keep going while NeoCloud is closed. To save battery, Android and your phone’s maker stop apps in the background; these settings keep NeoCloud running.'**
  String get backgroundIntroBothAndroid;

  /// No description provided for @backgroundReceiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Receive files in the background'**
  String get backgroundReceiveTitle;

  /// No description provided for @backgroundReceiveDetail.
  ///
  /// In en, this message translates to:
  /// **'Shows a small “ready to receive” notification so Android keeps NeoCloud listening. Files from your other devices then arrive with a popup.'**
  String get backgroundReceiveDetail;

  /// No description provided for @backgroundBatteryDetailReceive.
  ///
  /// In en, this message translates to:
  /// **'Lets Android keep NeoCloud listening while the screen is off, so files arrive within seconds instead of minutes.'**
  String get backgroundBatteryDetailReceive;

  /// No description provided for @backgroundBatteryDetailBoth.
  ///
  /// In en, this message translates to:
  /// **'Lets Android run NeoCloud in the background: backups start soon after you take a photo and files from your other devices arrive within seconds.'**
  String get backgroundBatteryDetailBoth;

  /// No description provided for @backgroundNotificationsDetailReceive.
  ///
  /// In en, this message translates to:
  /// **'Needed for the popup that asks you to accept files, and for the small “ready to receive” notification.'**
  String get backgroundNotificationsDetailReceive;

  /// No description provided for @backgroundNotificationsDetailBoth.
  ///
  /// In en, this message translates to:
  /// **'Shows the backup’s progress and the popup that asks you to accept files.'**
  String get backgroundNotificationsDetailBoth;

  /// No description provided for @backgroundBannerTitleReceive.
  ///
  /// In en, this message translates to:
  /// **'Files may not arrive in the background'**
  String get backgroundBannerTitleReceive;

  /// No description provided for @notesNav.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesNav;

  /// No description provided for @notesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesTitle;

  /// No description provided for @notesArchiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get notesArchiveTitle;

  /// No description provided for @notesSearch.
  ///
  /// In en, this message translates to:
  /// **'Search notes'**
  String get notesSearch;

  /// No description provided for @notesArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get notesArchive;

  /// No description provided for @notesUnarchive.
  ///
  /// In en, this message translates to:
  /// **'Move out of archive'**
  String get notesUnarchive;

  /// No description provided for @notesArchived.
  ///
  /// In en, this message translates to:
  /// **'Note archived.'**
  String get notesArchived;

  /// No description provided for @notesUnarchived.
  ///
  /// In en, this message translates to:
  /// **'Note moved out of the archive.'**
  String get notesUnarchived;

  /// No description provided for @notesBackToNotes.
  ///
  /// In en, this message translates to:
  /// **'Back to notes'**
  String get notesBackToNotes;

  /// No description provided for @notesAll.
  ///
  /// In en, this message translates to:
  /// **'All notes'**
  String get notesAll;

  /// No description provided for @notesNewNotebook.
  ///
  /// In en, this message translates to:
  /// **'New notebook'**
  String get notesNewNotebook;

  /// No description provided for @notesNewNotebookChip.
  ///
  /// In en, this message translates to:
  /// **'Notebook'**
  String get notesNewNotebookChip;

  /// No description provided for @notesNotebookName.
  ///
  /// In en, this message translates to:
  /// **'Name of the notebook'**
  String get notesNotebookName;

  /// No description provided for @notesNoNotebook.
  ///
  /// In en, this message translates to:
  /// **'No notebook'**
  String get notesNoNotebook;

  /// No description provided for @notesMoveTo.
  ///
  /// In en, this message translates to:
  /// **'Move to notebook'**
  String get notesMoveTo;

  /// No description provided for @notesTakeNote.
  ///
  /// In en, this message translates to:
  /// **'Take a note…'**
  String get notesTakeNote;

  /// No description provided for @notesNewChecklist.
  ///
  /// In en, this message translates to:
  /// **'New checklist'**
  String get notesNewChecklist;

  /// No description provided for @notesOpenEditor.
  ///
  /// In en, this message translates to:
  /// **'Open in the editor'**
  String get notesOpenEditor;

  /// No description provided for @notesNew.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get notesNew;

  /// No description provided for @notesNewShort.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get notesNewShort;

  /// No description provided for @notesPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get notesPinned;

  /// No description provided for @notesOthers.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get notesOthers;

  /// No description provided for @notesPin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get notesPin;

  /// No description provided for @notesUnpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get notesUnpin;

  /// No description provided for @notesColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get notesColor;

  /// No description provided for @notesColorNone.
  ///
  /// In en, this message translates to:
  /// **'No color'**
  String get notesColorNone;

  /// No description provided for @notesColorRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get notesColorRed;

  /// No description provided for @notesColorOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get notesColorOrange;

  /// No description provided for @notesColorAmber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get notesColorAmber;

  /// No description provided for @notesColorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get notesColorGreen;

  /// No description provided for @notesColorTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get notesColorTeal;

  /// No description provided for @notesColorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get notesColorBlue;

  /// No description provided for @notesColorPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get notesColorPurple;

  /// No description provided for @notesColorGray.
  ///
  /// In en, this message translates to:
  /// **'Gray'**
  String get notesColorGray;

  /// No description provided for @notesMoveToTrash.
  ///
  /// In en, this message translates to:
  /// **'Move to trash'**
  String get notesMoveToTrash;

  /// No description provided for @notesDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Move this note to the trash?'**
  String get notesDeleteTitle;

  /// No description provided for @notesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Notes could not be loaded'**
  String get notesLoadFailed;

  /// No description provided for @notesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notes yet'**
  String get notesEmptyTitle;

  /// No description provided for @notesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Write something in the bar above. Notes are saved as files in your Notes folder.'**
  String get notesEmptyBody;

  /// No description provided for @notesNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get notesNoMatchTitle;

  /// No description provided for @notesNoMatchBody.
  ///
  /// In en, this message translates to:
  /// **'No note matches this search or filter.'**
  String get notesNoMatchBody;

  /// No description provided for @notesArchiveEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'The archive is empty'**
  String get notesArchiveEmptyTitle;

  /// No description provided for @notesArchiveEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Archived notes wait here, out of the way.'**
  String get notesArchiveEmptyBody;

  /// No description provided for @notesEmptyNote.
  ///
  /// In en, this message translates to:
  /// **'This note is empty.'**
  String get notesEmptyNote;

  /// No description provided for @notesTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get notesTitleHint;

  /// No description provided for @notesBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Write, or type / for blocks'**
  String get notesBodyHint;

  /// No description provided for @notesAddTag.
  ///
  /// In en, this message translates to:
  /// **'Add a tag'**
  String get notesAddTag;

  /// No description provided for @notesAddTagChip.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get notesAddTagChip;

  /// No description provided for @notesTagName.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get notesTagName;

  /// No description provided for @notesBack.
  ///
  /// In en, this message translates to:
  /// **'Back to notes'**
  String get notesBack;

  /// No description provided for @notesSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get notesSaved;

  /// No description provided for @notesUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Not saved yet'**
  String get notesUnsaved;

  /// No description provided for @notesSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get notesSaving;

  /// No description provided for @notesSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Not saved – will try again when you type'**
  String get notesSaveFailed;

  /// No description provided for @notesConflict.
  ///
  /// In en, this message translates to:
  /// **'Changed elsewhere'**
  String get notesConflict;

  /// No description provided for @notesConflictMessage.
  ///
  /// In en, this message translates to:
  /// **'This note was changed on another device. Your text is not saved yet.'**
  String get notesConflictMessage;

  /// No description provided for @notesKeepMine.
  ///
  /// In en, this message translates to:
  /// **'Keep my text'**
  String get notesKeepMine;

  /// No description provided for @notesTakeTheirs.
  ///
  /// In en, this message translates to:
  /// **'Load the other version'**
  String get notesTakeTheirs;

  /// No description provided for @notesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get notesEdit;

  /// No description provided for @notesRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get notesRead;

  /// No description provided for @notesAi.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get notesAi;

  /// No description provided for @notesAskAi.
  ///
  /// In en, this message translates to:
  /// **'Ask AI'**
  String get notesAskAi;

  /// No description provided for @notesSuggestedTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggested title:'**
  String get notesSuggestedTitle;

  /// No description provided for @notesUseTitle.
  ///
  /// In en, this message translates to:
  /// **'Use title'**
  String get notesUseTitle;

  /// No description provided for @notesBlocks.
  ///
  /// In en, this message translates to:
  /// **'Blocks'**
  String get notesBlocks;

  /// No description provided for @notesBlockChecklist.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get notesBlockChecklist;

  /// No description provided for @notesBlockHeading1.
  ///
  /// In en, this message translates to:
  /// **'Heading'**
  String get notesBlockHeading1;

  /// No description provided for @notesBlockHeading2.
  ///
  /// In en, this message translates to:
  /// **'Subheading'**
  String get notesBlockHeading2;

  /// No description provided for @notesBlockBullets.
  ///
  /// In en, this message translates to:
  /// **'Bulleted list'**
  String get notesBlockBullets;

  /// No description provided for @notesBlockNumbered.
  ///
  /// In en, this message translates to:
  /// **'Numbered list'**
  String get notesBlockNumbered;

  /// No description provided for @notesBlockQuote.
  ///
  /// In en, this message translates to:
  /// **'Quote'**
  String get notesBlockQuote;

  /// No description provided for @notesBlockCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get notesBlockCode;

  /// No description provided for @notesBlockDivider.
  ///
  /// In en, this message translates to:
  /// **'Divider'**
  String get notesBlockDivider;

  /// No description provided for @notesBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get notesBold;

  /// No description provided for @notesItalic.
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get notesItalic;

  /// No description provided for @notesStrike.
  ///
  /// In en, this message translates to:
  /// **'Strikethrough'**
  String get notesStrike;

  /// No description provided for @notesCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get notesCode;

  /// No description provided for @notesLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get notesLink;

  /// No description provided for @notesAiTitle.
  ///
  /// In en, this message translates to:
  /// **'AI help'**
  String get notesAiTitle;

  /// No description provided for @notesAiOnSelection.
  ///
  /// In en, this message translates to:
  /// **'On the selected text'**
  String get notesAiOnSelection;

  /// No description provided for @notesAiOnNoteText.
  ///
  /// In en, this message translates to:
  /// **'On the note'**
  String get notesAiOnNoteText;

  /// No description provided for @notesAiOnWholeNote.
  ///
  /// In en, this message translates to:
  /// **'On the whole note'**
  String get notesAiOnWholeNote;

  /// No description provided for @notesAiImprove.
  ///
  /// In en, this message translates to:
  /// **'Improve writing'**
  String get notesAiImprove;

  /// No description provided for @notesAiShorten.
  ///
  /// In en, this message translates to:
  /// **'Make shorter'**
  String get notesAiShorten;

  /// No description provided for @notesAiContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue writing'**
  String get notesAiContinue;

  /// No description provided for @notesAiSummarize.
  ///
  /// In en, this message translates to:
  /// **'Summarize'**
  String get notesAiSummarize;

  /// No description provided for @notesAiActionItems.
  ///
  /// In en, this message translates to:
  /// **'Action items'**
  String get notesAiActionItems;

  /// No description provided for @notesAiSuggestTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggest a title'**
  String get notesAiSuggestTitle;

  /// No description provided for @notesAiSuggestTags.
  ///
  /// In en, this message translates to:
  /// **'Suggest tags'**
  String get notesAiSuggestTags;

  /// No description provided for @notesAiAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get notesAiAsk;

  /// No description provided for @notesAiAskHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about this note…'**
  String get notesAiAskHint;

  /// No description provided for @notesAiWorking.
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get notesAiWorking;

  /// No description provided for @notesAiTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get notesAiTryAgain;

  /// No description provided for @notesAiInsert.
  ///
  /// In en, this message translates to:
  /// **'Insert below'**
  String get notesAiInsert;

  /// No description provided for @notesAiReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace selection'**
  String get notesAiReplace;

  /// No description provided for @notesAiAddTags.
  ///
  /// In en, this message translates to:
  /// **'Add tags'**
  String get notesAiAddTags;

  /// No description provided for @notesAiNoTags.
  ///
  /// In en, this message translates to:
  /// **'No tags fit this note.'**
  String get notesAiNoTags;

  /// No description provided for @notesAiNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing came back for this note.'**
  String get notesAiNothing;

  /// No description provided for @notesDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'“{title}” goes to the trash; you can restore it from there.'**
  String notesDeleteMessage(String title);

  /// No description provided for @notesRemoveTag.
  ///
  /// In en, this message translates to:
  /// **'Remove tag {tag}'**
  String notesRemoveTag(String tag);

  /// No description provided for @notesAiBy.
  ///
  /// In en, this message translates to:
  /// **'Written by {model}'**
  String notesAiBy(String model);

  /// No description provided for @vaultPassphraseRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a passphrase.'**
  String get vaultPassphraseRequired;

  /// No description provided for @vaultShortPassphraseWarning.
  ///
  /// In en, this message translates to:
  /// **'Shorter than {count} characters: highly discouraged. Nobody can reset a vault passphrase, and a short one is far easier to guess.'**
  String vaultShortPassphraseWarning(int count);

  /// No description provided for @notesDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get notesDone;

  /// No description provided for @notesNewEncryptedChip.
  ///
  /// In en, this message translates to:
  /// **'Encrypted notebook'**
  String get notesNewEncryptedChip;

  /// No description provided for @notesEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Encrypted'**
  String get notesEncrypted;

  /// No description provided for @vaultSkipCheck.
  ///
  /// In en, this message translates to:
  /// **'Skip the check and create the vault'**
  String get vaultSkipCheck;

  /// No description provided for @notesEncryptAction.
  ///
  /// In en, this message translates to:
  /// **'Move to encrypted notebook'**
  String get notesEncryptAction;

  /// No description provided for @notesEncryptTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypt this note'**
  String get notesEncryptTitle;

  /// No description provided for @notesEncryptBody.
  ///
  /// In en, this message translates to:
  /// **'The note is encrypted on this device with the notebook’s passphrase; the server only stores ciphertext and AI can’t read it. The unencrypted copy goes to the trash – empty the trash to remove it for good.'**
  String get notesEncryptBody;

  /// No description provided for @notesEncryptedDone.
  ///
  /// In en, this message translates to:
  /// **'Note encrypted. Its unencrypted copy is in the trash until you empty it.'**
  String get notesEncryptedDone;

  /// No description provided for @updatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get updatesTitle;

  /// No description provided for @updatesHint.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud updates itself from GitHub. Your settings, accounts and files are kept.'**
  String get updatesHint;

  /// No description provided for @updateVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get updateVersionLabel;

  /// No description provided for @updateChannel.
  ///
  /// In en, this message translates to:
  /// **'Channel'**
  String get updateChannel;

  /// No description provided for @updateChannelHint.
  ///
  /// In en, this message translates to:
  /// **'Stable follows main. Beta gets new features first.'**
  String get updateChannelHint;

  /// No description provided for @updateChannelStable.
  ///
  /// In en, this message translates to:
  /// **'Stable'**
  String get updateChannelStable;

  /// No description provided for @updateChannelBeta.
  ///
  /// In en, this message translates to:
  /// **'Beta'**
  String get updateChannelBeta;

  /// No description provided for @updateCheckNow.
  ///
  /// In en, this message translates to:
  /// **'Check now'**
  String get updateCheckNow;

  /// No description provided for @updateNeverChecked.
  ///
  /// In en, this message translates to:
  /// **'Not checked yet'**
  String get updateNeverChecked;

  /// No description provided for @updateLastChecked.
  ///
  /// In en, this message translates to:
  /// **'Checked {time}'**
  String updateLastChecked(String time);

  /// No description provided for @updateUpToDate.
  ///
  /// In en, this message translates to:
  /// **'You have the latest version'**
  String get updateUpToDate;

  /// No description provided for @updateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach GitHub. Showing the last result.'**
  String get updateCheckFailed;

  /// No description provided for @updateContainerTitle.
  ///
  /// In en, this message translates to:
  /// **'Runs from a container image'**
  String get updateContainerTitle;

  /// No description provided for @updateContainerHint.
  ///
  /// In en, this message translates to:
  /// **'Update the image instead of the code inside it. Data on the volume is kept.'**
  String get updateContainerHint;

  /// No description provided for @updateDetails.
  ///
  /// In en, this message translates to:
  /// **'Details of the last update'**
  String get updateDetails;

  /// No description provided for @updateReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Version {version} is ready'**
  String updateReadyTitle(String version);

  /// No description provided for @updateReadySubtitle.
  ///
  /// In en, this message translates to:
  /// **'You have {current} · {channel} channel'**
  String updateReadySubtitle(String current, String channel);

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// No description provided for @updateWhatsNew.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get updateWhatsNew;

  /// No description provided for @updateConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Update to {version}?'**
  String updateConfirmTitle(String version);

  /// No description provided for @updateConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'NeoCloud saves a backup, installs the new version and restarts. This takes a few minutes. If anything fails, it goes back to the current version.'**
  String get updateConfirmMessage;

  /// No description provided for @updatingTitle.
  ///
  /// In en, this message translates to:
  /// **'Updating NeoCloud'**
  String get updatingTitle;

  /// No description provided for @updatingToTitle.
  ///
  /// In en, this message translates to:
  /// **'Updating to {version}'**
  String updatingToTitle(String version);

  /// No description provided for @updateReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Restarting NeoCloud…'**
  String get updateReconnecting;

  /// No description provided for @updateHandsOff.
  ///
  /// In en, this message translates to:
  /// **'Nothing to do here. This page reconnects by itself when NeoCloud is back.'**
  String get updateHandsOff;

  /// No description provided for @updateDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Updated to {version}'**
  String updateDoneTitle(String version);

  /// No description provided for @updateDoneReloading.
  ///
  /// In en, this message translates to:
  /// **'Reloading the app to load the new version…'**
  String get updateDoneReloading;

  /// No description provided for @updateReload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get updateReload;

  /// No description provided for @updateFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The update did not finish'**
  String get updateFailedTitle;

  /// No description provided for @incomingTitle.
  ///
  /// In en, this message translates to:
  /// **'What should happen with this?'**
  String get incomingTitle;

  /// No description provided for @incomingShareLink.
  ///
  /// In en, this message translates to:
  /// **'Share a link'**
  String get incomingShareLink;

  /// No description provided for @incomingSaveHint.
  ///
  /// In en, this message translates to:
  /// **'Upload into a folder you choose.'**
  String get incomingSaveHint;

  /// No description provided for @incomingSignHint.
  ///
  /// In en, this message translates to:
  /// **'Upload it, then add your signature, name or date.'**
  String get incomingSignHint;

  /// No description provided for @incomingSendHint.
  ///
  /// In en, this message translates to:
  /// **'Straight to your computer or another phone, signed in to NeoCloud.'**
  String get incomingSendHint;

  /// No description provided for @incomingLinkHint.
  ///
  /// In en, this message translates to:
  /// **'Upload it and get a link anyone can open.'**
  String get incomingLinkHint;

  /// No description provided for @incomingPickSaveFolder.
  ///
  /// In en, this message translates to:
  /// **'Save to which folder?'**
  String get incomingPickSaveFolder;

  /// No description provided for @incomingPickSignFolder.
  ///
  /// In en, this message translates to:
  /// **'Where should the file and its signed copy go?'**
  String get incomingPickSignFolder;

  /// No description provided for @incomingPickLinkFolder.
  ///
  /// In en, this message translates to:
  /// **'Save the shared file in which folder?'**
  String get incomingPickLinkFolder;

  /// No description provided for @incomingNotUploaded.
  ///
  /// In en, this message translates to:
  /// **'The file was not uploaded, so this can’t be done yet. See the uploads panel.'**
  String get incomingNotUploaded;

  /// No description provided for @incomingUploadingTo.
  ///
  /// In en, this message translates to:
  /// **'Uploading to “{folder}”'**
  String incomingUploadingTo(String folder);

  /// No description provided for @incomingUploadedTo.
  ///
  /// In en, this message translates to:
  /// **'Uploaded to “{folder}”'**
  String incomingUploadedTo(String folder);

  /// No description provided for @incomingFileCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{count} files}}'**
  String incomingFileCount(int count);

  /// No description provided for @incomingSomeFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 upload failed} other{{count} uploads failed}}'**
  String incomingSomeFailed(int count);

  /// No description provided for @signingDetecting.
  ///
  /// In en, this message translates to:
  /// **'Looking for fields…'**
  String get signingDetecting;

  /// No description provided for @signingDetectFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 field found and placed} other{{count} fields found and placed}}'**
  String signingDetectFound(int count);

  /// No description provided for @signingDetectNone.
  ///
  /// In en, this message translates to:
  /// **'No fields found. Place them yourself.'**
  String get signingDetectNone;

  /// No description provided for @signingDetectRun.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get signingDetectRun;

  /// No description provided for @signingDetectAgain.
  ///
  /// In en, this message translates to:
  /// **'Search again'**
  String get signingDetectAgain;

  /// No description provided for @signingDetectRevert.
  ///
  /// In en, this message translates to:
  /// **'Remove detected fields'**
  String get signingDetectRevert;

  /// No description provided for @signingQuickYou.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get signingQuickYou;

  /// No description provided for @signingQuickEmpty.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 box is still empty} other{{count} boxes are still empty}}'**
  String signingQuickEmpty(int count);

  /// No description provided for @signingQuickEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Empty boxes stay blank in the signed copy.'**
  String get signingQuickEmptyHint;

  /// No description provided for @signingQuickAllFilled.
  ///
  /// In en, this message translates to:
  /// **'Everything is filled in.'**
  String get signingQuickAllFilled;

  /// No description provided for @signingQuickSubmitShort.
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get signingQuickSubmitShort;

  /// No description provided for @signingQuickNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get signingQuickNext;

  /// No description provided for @signingQuickTypeHere.
  ///
  /// In en, this message translates to:
  /// **'Type here'**
  String get signingQuickTypeHere;

  /// No description provided for @signingQuickTicked.
  ///
  /// In en, this message translates to:
  /// **'Ticked'**
  String get signingQuickTicked;

  /// No description provided for @signingQuickTapToSign.
  ///
  /// In en, this message translates to:
  /// **'Tap to sign'**
  String get signingQuickTapToSign;

  /// No description provided for @signingQuickNameOrText.
  ///
  /// In en, this message translates to:
  /// **'Name or text'**
  String get signingQuickNameOrText;

  /// No description provided for @convertAction.
  ///
  /// In en, this message translates to:
  /// **'Convert…'**
  String get convertAction;

  /// No description provided for @convertTitle.
  ///
  /// In en, this message translates to:
  /// **'Convert'**
  String get convertTitle;

  /// No description provided for @convertStart.
  ///
  /// In en, this message translates to:
  /// **'Convert to {format}'**
  String convertStart(String format);

  /// No description provided for @convertFamilyDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get convertFamilyDocuments;

  /// No description provided for @convertFamilySpreadsheets.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheets'**
  String get convertFamilySpreadsheets;

  /// No description provided for @convertFamilyPresentations.
  ///
  /// In en, this message translates to:
  /// **'Presentations'**
  String get convertFamilyPresentations;

  /// No description provided for @convertFamilyImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get convertFamilyImages;

  /// No description provided for @convertFamilyAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get convertFamilyAudio;

  /// No description provided for @convertFamilyVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get convertFamilyVideo;

  /// No description provided for @convertHintExact.
  ///
  /// In en, this message translates to:
  /// **'Content and look are kept. The new file is saved next to the original.'**
  String get convertHintExact;

  /// No description provided for @convertHintLayout.
  ///
  /// In en, this message translates to:
  /// **'Content and structure are kept; the look may differ a little.'**
  String get convertHintLayout;

  /// No description provided for @convertHintText.
  ///
  /// In en, this message translates to:
  /// **'Only the text is kept: formatting, layout and pictures are lost.'**
  String get convertHintText;

  /// No description provided for @convertHintArchive.
  ///
  /// In en, this message translates to:
  /// **'Each page becomes its own picture. With several pages, they are saved together as one ZIP file.'**
  String get convertHintArchive;

  /// No description provided for @convertBadgeText.
  ///
  /// In en, this message translates to:
  /// **'Text only'**
  String get convertBadgeText;

  /// No description provided for @convertBadgeArchive.
  ///
  /// In en, this message translates to:
  /// **'Per page'**
  String get convertBadgeArchive;

  /// No description provided for @convertNone.
  ///
  /// In en, this message translates to:
  /// **'This file can\'t be converted to another format.'**
  String get convertNone;

  /// No description provided for @convertNoneCommon.
  ///
  /// In en, this message translates to:
  /// **'These files have no format in common. Select files of one kind to convert them together.'**
  String get convertNoneCommon;

  /// No description provided for @convertSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file can\'t be converted and is left out.} other{{count} files can\'t be converted and are left out.}}'**
  String convertSkipped(int count);

  /// No description provided for @convertRunning.
  ///
  /// In en, this message translates to:
  /// **'Converting {name} to {format}…'**
  String convertRunning(String name, String format);

  /// No description provided for @convertRunningMany.
  ///
  /// In en, this message translates to:
  /// **'Converting {count} files to {format}…'**
  String convertRunningMany(int count, String format);

  /// No description provided for @convertDone.
  ///
  /// In en, this message translates to:
  /// **'Saved as {name}'**
  String convertDone(String name);

  /// No description provided for @convertDoneMany.
  ///
  /// In en, this message translates to:
  /// **'{count} files converted to {format}'**
  String convertDoneMany(int count, String format);

  /// No description provided for @convertPartly.
  ///
  /// In en, this message translates to:
  /// **'{done} converted, {failed} failed.'**
  String convertPartly(int done, int failed);

  /// No description provided for @convertFailed.
  ///
  /// In en, this message translates to:
  /// **'The conversion failed.'**
  String get convertFailed;

  /// No description provided for @convertCancelled.
  ///
  /// In en, this message translates to:
  /// **'Conversion cancelled'**
  String get convertCancelled;

  /// No description provided for @convertShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get convertShow;

  /// No description provided for @assistTitle.
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get assistTitle;

  /// No description provided for @assistSubtitle.
  ///
  /// In en, this message translates to:
  /// **'/ neocloud'**
  String get assistSubtitle;

  /// No description provided for @assistMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get assistMorning;

  /// No description provided for @assistAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get assistAfternoon;

  /// No description provided for @assistEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get assistEvening;

  /// No description provided for @assistIntro.
  ///
  /// In en, this message translates to:
  /// **'Ask about NeoCloud or your files. I can also tidy up for you: every change waits for your OK.'**
  String get assistIntro;

  /// No description provided for @assistPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Ask or tell me what to do…'**
  String get assistPlaceholder;

  /// No description provided for @assistStatus.
  ///
  /// In en, this message translates to:
  /// **'Your AI model · changes need your OK'**
  String get assistStatus;

  /// No description provided for @assistSendHint.
  ///
  /// In en, this message translates to:
  /// **'↵ to send'**
  String get assistSendHint;

  /// No description provided for @assistOpen.
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get assistOpen;

  /// No description provided for @assistNewChat.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get assistNewChat;

  /// No description provided for @assistThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get assistThinking;

  /// No description provided for @assistSteps.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 step} other{{count} steps}}'**
  String assistSteps(int count);

  /// No description provided for @assistWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your OK:'**
  String get assistWaiting;

  /// No description provided for @assistAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow once'**
  String get assistAllow;

  /// No description provided for @assistNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get assistNotNow;

  /// No description provided for @assistCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get assistCopied;

  /// No description provided for @assistFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get assistFailed;

  /// No description provided for @assistMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get assistMessage;

  /// No description provided for @assistSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get assistSend;

  /// No description provided for @assistShownOnce.
  ///
  /// In en, this message translates to:
  /// **'Shown once and no longer visible here. Find your links again under Share.'**
  String get assistShownOnce;

  /// No description provided for @assistStepDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get assistStepDone;

  /// No description provided for @assistStepRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get assistStepRunning;

  /// No description provided for @assistStepFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get assistStepFailed;

  /// No description provided for @assistStepNeedsOk.
  ///
  /// In en, this message translates to:
  /// **'Needs OK'**
  String get assistStepNeedsOk;

  /// No description provided for @assistApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get assistApproved;

  /// No description provided for @assistDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get assistDeclined;

  /// No description provided for @assistStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped.'**
  String get assistStopped;

  /// No description provided for @assistLimit.
  ///
  /// In en, this message translates to:
  /// **'That took too many steps. Ask again in smaller parts.'**
  String get assistLimit;

  /// No description provided for @assistStartSpace.
  ///
  /// In en, this message translates to:
  /// **'What\'s taking up my space?'**
  String get assistStartSpace;

  /// No description provided for @assistStartSpaceHint.
  ///
  /// In en, this message translates to:
  /// **'By type, folder and largest files'**
  String get assistStartSpaceHint;

  /// No description provided for @assistStartFind.
  ///
  /// In en, this message translates to:
  /// **'Find a document'**
  String get assistStartFind;

  /// No description provided for @assistStartFindHint.
  ///
  /// In en, this message translates to:
  /// **'By name, tag or the words inside'**
  String get assistStartFindHint;

  /// No description provided for @assistStartShare.
  ///
  /// In en, this message translates to:
  /// **'Share a folder with a link'**
  String get assistStartShare;

  /// No description provided for @assistStartShareHint.
  ///
  /// In en, this message translates to:
  /// **'With an expiry date'**
  String get assistStartShareHint;

  /// No description provided for @assistStartTidy.
  ///
  /// In en, this message translates to:
  /// **'Help me tidy up'**
  String get assistStartTidy;

  /// No description provided for @assistStartTidyHint.
  ///
  /// In en, this message translates to:
  /// **'Folders, names and what waits in Review'**
  String get assistStartTidyHint;

  /// No description provided for @aiFeatureAssistant.
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get aiFeatureAssistant;

  /// No description provided for @aiFeatureAssistantDescription.
  ///
  /// In en, this message translates to:
  /// **'The chat in the corner that answers questions and makes changes after your OK. It counts toward your AI usage.'**
  String get aiFeatureAssistantDescription;
}

class _AppL10nDelegate extends LocalizationsDelegate<AppL10n> {
  const _AppL10nDelegate();

  @override
  Future<AppL10n> load(Locale locale) {
    return SynchronousFuture<AppL10n>(lookupAppL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppL10nDelegate old) => false;
}

AppL10n lookupAppL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppL10nDe();
    case 'en':
      return AppL10nEn();
  }

  throw FlutterError(
    'AppL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
