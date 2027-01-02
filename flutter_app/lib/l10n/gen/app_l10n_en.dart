// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppL10nEn extends AppL10n {
  AppL10nEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'NeoCloud';

  @override
  String get appEyebrow => 'PRIVATE CLOUD';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get saving => 'Saving…';

  @override
  String get saved => 'Saved';

  @override
  String get close => 'Close';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get retry => 'Try again';

  @override
  String get refresh => 'Refresh';

  @override
  String get create => 'Create';

  @override
  String get delete => 'Delete';

  @override
  String get clear => 'Clear';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get continueLabel => 'Continue';

  @override
  String get genericError => 'Something went wrong. Please try again.';

  @override
  String get connectionError =>
      'Can’t reach NeoCloud. Check your connection and try again.';

  @override
  String get signIn => 'Sign in';

  @override
  String get authSignInTitle => 'Welcome back';

  @override
  String get authSignInSubtitle => 'Sign in to continue.';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get createTheFirstAccount => 'Create the first account';

  @override
  String get firstAccountSubtitle =>
      'You’re the first one here. With this account you set up NeoCloud and invite others.';

  @override
  String get createAnotherAccount => 'Create another NeoCloud account.';

  @override
  String get usernameOrEmail => 'Username or email';

  @override
  String get username => 'Username';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get forgotPasswordAskAdmin =>
      'NeoCloud doesn\'t send emails yet. Ask the person who runs your NeoCloud to reset your password.';

  @override
  String get alreadyHaveAnAccount => 'Already have an account? Sign in';

  @override
  String get needANewAccount => 'Need a new account? Register';

  @override
  String get enter2faCode => 'Enter your 2FA code';

  @override
  String get openYourAuthenticator =>
      'Open your authenticator app and enter the 6-digit code, or use a recovery code.';

  @override
  String get twoFactorOrRecoveryCode => '2FA or recovery code';

  @override
  String get verify => 'Verify';

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get enterAUsername => 'Enter a username.';

  @override
  String get usernameTooShort => 'Use at least 3 characters.';

  @override
  String get enterAValidEmail => 'Enter a valid email address.';

  @override
  String get enterAPassword => 'Enter a password.';

  @override
  String get passwordsDoNotMatch => 'Passwords don’t match.';

  @override
  String get enterYourUsernameOrEmail => 'Enter your username or email.';

  @override
  String get enterYour2faCode => 'Enter your 2FA or recovery code.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String passwordStrength(String label) {
    return 'Password strength: $label';
  }

  @override
  String get strengthEmpty => 'empty';

  @override
  String get strengthRejected => 'too weak, will be rejected';

  @override
  String get strengthGood => 'good';

  @override
  String get strengthStrong => 'strong';

  @override
  String get passwordHintEmpty =>
      'Use 8+ characters. Longer passphrases work well.';

  @override
  String get passwordHintLength => 'Use at least 8 characters.';

  @override
  String get passwordHintUserInfo => 'Do not include your username or email.';

  @override
  String get passwordHintPattern =>
      'Avoid repeated characters and obvious sequences.';

  @override
  String get passwordHintMore => 'Add more length or another character type.';

  @override
  String get passwordHintStrong => 'Strong password.';

  @override
  String get passwordHintGood =>
      'Good password. A little more length makes it stronger.';

  @override
  String get navFiles => 'Files';

  @override
  String get navAllFiles => 'All files';

  @override
  String get navRecent => 'Recent';

  @override
  String get navTrash => 'Trash';

  @override
  String get navAdmin => 'Admin';

  @override
  String get navSettings => 'Settings';

  @override
  String storageUsedOf(String used, String total) {
    return '$used of $total';
  }

  @override
  String storageUsedUnlimited(String used) {
    return '$used used';
  }

  @override
  String get storageLabel => 'Storage';

  @override
  String get unlimited => 'Unlimited';

  @override
  String get filesTitle => 'Files';

  @override
  String get filesSubtitle => 'Everything you keep here is encrypted.';

  @override
  String get upload => 'Upload';

  @override
  String get newFolder => 'New folder';

  @override
  String get folderName => 'Folder name';

  @override
  String get rename => 'Rename';

  @override
  String get newName => 'New name';

  @override
  String get moveTo => 'Move to…';

  @override
  String get moveHere => 'Move here';

  @override
  String get makeCopy => 'Make a copy';

  @override
  String get download => 'Download';

  @override
  String get downloadZip => 'Download as ZIP';

  @override
  String get versions => 'Versions';

  @override
  String get open => 'Open';

  @override
  String get moveToTrash => 'Move to trash';

  @override
  String get home => 'Home';

  @override
  String get columnName => 'Name';

  @override
  String get columnSize => 'Size';

  @override
  String get columnModified => 'Modified';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'No items',
    );
    return '$_temp0';
  }

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get emptyFolderTitle => 'This folder is empty';

  @override
  String get emptyFolderSubtitle =>
      'Drop files anywhere on this page, or use Upload.';

  @override
  String dropToUpload(String folder) {
    return 'Drop to upload to “$folder”';
  }

  @override
  String get searchFiles => 'Search files and folders';

  @override
  String noSearchResults(String query) {
    return 'Nothing matches “$query”.';
  }

  @override
  String get trashConfirmTitle => 'Move to trash?';

  @override
  String trashConfirmMessage(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items move to the trash. You can restore them from there.',
      one: '“$name” moves to the trash. You can restore it from there.',
    );
    return '$_temp0';
  }

  @override
  String nameExistsTitle(String name) {
    return '“$name” already exists';
  }

  @override
  String get nameExistsMessage =>
      'A file with this name is already in this folder.';

  @override
  String get replace => 'Replace';

  @override
  String get keepBoth => 'Keep both';

  @override
  String get skip => 'Skip';

  @override
  String get applyToAll => 'Do this for the remaining files';

  @override
  String get uploadsTitle => 'Uploads';

  @override
  String uploadsActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uploading $count files',
      one: 'Uploading 1 file',
    );
    return '$_temp0';
  }

  @override
  String get uploadsDone => 'Uploads finished';

  @override
  String get uploadWaiting => 'Waiting';

  @override
  String get uploadDone => 'Done';

  @override
  String get uploadSkipped => 'Skipped';

  @override
  String get uploadFailed => 'Failed';

  @override
  String get uploadCancel => 'Cancel upload';

  @override
  String get uploadClearFinished => 'Clear finished';

  @override
  String get recentTitle => 'Recent';

  @override
  String get recentSubtitle => 'Files you changed or added most recently.';

  @override
  String get recentEmpty => 'No files yet';

  @override
  String get recentEmptySubtitle => 'Upload something and it shows up here.';

  @override
  String get trashTitle => 'Trash';

  @override
  String get trashSubtitle =>
      'Deleted items wait here before they are removed for good.';

  @override
  String trashRetention(int days) {
    return 'Items are removed automatically after $days days.';
  }

  @override
  String get restore => 'Restore';

  @override
  String get deleteForever => 'Delete forever';

  @override
  String get emptyTrash => 'Empty trash';

  @override
  String get emptyTrashConfirm =>
      'Everything in the trash is deleted for good. This can’t be undone.';

  @override
  String deleteForeverConfirm(String name) {
    return '“$name” is deleted for good. This can’t be undone.';
  }

  @override
  String get trashIsEmpty => 'The trash is empty';

  @override
  String get trashIsEmptySubtitle => 'Deleted files and folders show up here.';

  @override
  String deletedOn(String date, String path) {
    return 'Deleted $date · from $path';
  }

  @override
  String versionsTitle(String name) {
    return 'Versions of “$name”';
  }

  @override
  String get versionCurrent => 'Current version';

  @override
  String versionNumber(int number) {
    return 'Version $number';
  }

  @override
  String get noVersions =>
      'No earlier versions yet. Replacing the file keeps the old one here.';

  @override
  String get noPreview => 'No preview for this file type yet.';

  @override
  String get previewTooLarge => 'This file is too large to preview here.';

  @override
  String get details => 'Details';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsScopeAccount => 'You';

  @override
  String get settingsScopeApp => 'This app';

  @override
  String get settingsAccountHint => 'Saved to your account';

  @override
  String get settingsDeviceHint => 'Applies to this device';

  @override
  String get settingsSearchHint => 'Search settings';

  @override
  String get settingsTwoFactorOn => '2FA on';

  @override
  String get settingsTwoFactorOff => '2FA off';

  @override
  String get settingsSaveHint => 'Changes save automatically';

  @override
  String get settingsSaveFailed => 'Couldn’t save the last change';

  @override
  String get pageProfile => 'Profile';

  @override
  String get pageProfileDescription => 'Your name and sign-in details.';

  @override
  String get pageSecurity => 'Sign-in & security';

  @override
  String get pageSecurityDescription =>
      'Password, two-factor authentication and active sessions.';

  @override
  String get pageDevices => 'Devices';

  @override
  String get pageDevicesDescription =>
      'Desktop and mobile apps connected to your account.';

  @override
  String get pageStorage => 'Storage';

  @override
  String get pageStorageDescription =>
      'How much space you use and what takes it.';

  @override
  String get pageGeneral => 'General';

  @override
  String get pageGeneralDescription =>
      'Appearance, language and how files are shown.';

  @override
  String get displayName => 'Display name';

  @override
  String get displayNameHint => 'Shown instead of your username.';

  @override
  String get accountUsername => 'Username';

  @override
  String get accountEmail => 'Email';

  @override
  String get accountRole => 'Role';

  @override
  String get roleAdmin => 'Administrator';

  @override
  String get roleUser => 'User';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutDescription => 'End this session on this device.';

  @override
  String get disconnectDescription =>
      'Sign this phone out of NeoCloud; it forgets its access and camera upload turns off.';

  @override
  String get changePassword => 'Change password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get passwordChanged => 'Password changed.';

  @override
  String get twoFactorTitle => 'Two-factor authentication';

  @override
  String twoFactorOn(int count) {
    return 'On · $count recovery codes left';
  }

  @override
  String get twoFactorOff =>
      'Off. Add a code from an authenticator app to every sign-in.';

  @override
  String get twoFactorEnable => 'Set up';

  @override
  String get twoFactorDisable => 'Turn off';

  @override
  String get twoFactorSetupStep =>
      'Scan this QR code with your authenticator app, or enter the key manually. Then enter the code it shows.';

  @override
  String get twoFactorCode => '6-digit code';

  @override
  String get recoveryCodesTitle => 'Save your recovery codes';

  @override
  String get recoveryCodesMessage =>
      'Each code signs you in once if you lose your phone. They won’t be shown again.';

  @override
  String get sessionsTitle => 'Active sessions';

  @override
  String get sessionCurrent => 'This session';

  @override
  String get deviceCurrent => 'This device';

  @override
  String sessionLastSeen(String date) {
    return 'Last active $date';
  }

  @override
  String get sessionRevoke => 'Sign out';

  @override
  String get sessionsSignOutEverywhere => 'Sign out everywhere else';

  @override
  String get sessionsSignOutEverywhereMessage =>
      'Every other browser, device, WebDAV app password and connected app is signed out. You stay signed in here.';

  @override
  String get sessionsEmpty => 'No browser sessions.';

  @override
  String get devicesEmpty => 'No devices connected yet.';

  @override
  String get deviceConnect => 'Connect a device';

  @override
  String get deviceName => 'Device name';

  @override
  String get deviceTokenTitle => 'Device token';

  @override
  String get deviceTokenMessage =>
      'Paste this token into the NeoCloud app on that device. It is shown only once.';

  @override
  String get deviceRevoke => 'Disconnect';

  @override
  String deviceLastSeen(String date) {
    return 'Last seen $date';
  }

  @override
  String get deviceNeverSeen => 'Not used yet';

  @override
  String get storageUsed => 'Used';

  @override
  String get storageQuota => 'Quota';

  @override
  String get storageCurrentFiles => 'Current files';

  @override
  String get storageVersions => 'Earlier versions';

  @override
  String get storageTrash => 'Trash';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get festiveThemes => 'Festive themes';

  @override
  String get festiveThemesDescription =>
      'Show subtle seasonal effects during holidays and winter.';

  @override
  String get language => 'Language';

  @override
  String get fileView => 'File view';

  @override
  String get fileViewList => 'List';

  @override
  String get fileViewGrid => 'Grid';

  @override
  String get uploadConflict => 'When a file already exists';

  @override
  String get uploadConflictAsk => 'Ask';

  @override
  String get adminTitle => 'Admin';

  @override
  String get adminSubtitle =>
      'Accounts, storage limits and how this server runs.';

  @override
  String get adminTabUsers => 'Users';

  @override
  String get adminTabStorage => 'Storage';

  @override
  String get adminTabAccess => 'Access';

  @override
  String get adminTabServer => 'Server';

  @override
  String get adminUsersTitle => 'Accounts';

  @override
  String adminUsersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count accounts',
      one: '1 account',
    );
    return '$_temp0';
  }

  @override
  String adminUserYou(String name) {
    return '$name (you)';
  }

  @override
  String get adminSearchHint => 'Search admin settings';

  @override
  String get adminSearchUsers => 'Search by name or email';

  @override
  String adminQuotaDefault(String size) {
    return 'Default ($size)';
  }

  @override
  String get adminSetQuota => 'Storage limit';

  @override
  String get adminQuotaModeDefault => 'Server default';

  @override
  String get adminQuotaModeCustom => 'Custom';

  @override
  String get adminQuotaModeUnlimited => 'Unlimited';

  @override
  String get adminQuotaCustomHint => 'e.g. 50GB or 500MB';

  @override
  String get adminMakeAdmin => 'Make admin';

  @override
  String get adminRemoveAdmin => 'Remove admin';

  @override
  String get adminResetPassword => 'Reset password';

  @override
  String adminResetPasswordMessage(String name) {
    return 'Sets a new password for $name and signs them out everywhere.';
  }

  @override
  String get adminDeleteUser => 'Delete account';

  @override
  String adminDeleteUserMessage(String name) {
    return '$name and all their files are deleted for good.';
  }

  @override
  String get adminUserDisabled => 'Disabled';

  @override
  String get adminDisableUser => 'Disable';

  @override
  String get adminEnableUser => 'Enable';

  @override
  String get adminSignOutEverywhere => 'Sign out everywhere';

  @override
  String adminSignOutEverywhereTitle(String name) {
    return 'Sign out $name everywhere?';
  }

  @override
  String get adminSignOutEverywhereMessage =>
      'Every active session for this account ends, and its devices and WebDAV app passwords stop working. They can sign in again right away.';

  @override
  String adminSignedOutEverywhere(String name) {
    return 'Signed $name out of every session.';
  }

  @override
  String get accountDataTitle => 'Your data';

  @override
  String get accountExportTitle => 'Export account data';

  @override
  String get accountExportHint =>
      'Your profile, sessions, devices, links, shares and the list of your files and folders as one file. File contents are not included: download your files, or a folder as ZIP, to keep them. Passwords and keys are not included.';

  @override
  String get accountExport => 'Export';

  @override
  String get accountExported => 'Downloaded.';

  @override
  String get accountDeleteTitle => 'Delete account';

  @override
  String get accountDeleteHint =>
      'Deletes your account with all files, versions, links, shares and devices. People you shared with lose access. This cannot be undone.';

  @override
  String get accountDelete => 'Delete account';

  @override
  String get accountDeleteConfirm =>
      'Everything in this account is deleted for good. Export your data first if you want to keep it.';

  @override
  String accountDeleteTypeUsername(String name) {
    return 'Type your username $name to confirm.';
  }

  @override
  String get accountDeleted => 'Your account was deleted.';

  @override
  String get accountWrongPassword => 'The password is not correct.';

  @override
  String get accountWrongCode => 'The code is not valid.';

  @override
  String get accountLastAdmin =>
      'You’re the only admin, so your account can’t be deleted yet. Make someone else an admin first.';

  @override
  String get accountConfirmMismatch => 'The username doesn\'t match.';

  @override
  String adminFilesCount(int count) {
    return '$count files';
  }

  @override
  String get adminStorageTitle => 'Storage policy';

  @override
  String get adminDefaultQuota => 'Default quota per account';

  @override
  String get adminDefaultQuotaDescription =>
      'A size like 10GB, or “unlimited”.';

  @override
  String get adminMaxUpload => 'Largest single file';

  @override
  String get adminMaxUploadDescription => '0 means no limit beyond the quota.';

  @override
  String get adminTrashDays => 'Days in trash';

  @override
  String get adminTrashDaysDescription =>
      '0 keeps items until the trash is emptied.';

  @override
  String get adminVersions => 'Versions kept per file';

  @override
  String get adminRecalculate => 'Recalculate usage';

  @override
  String get adminAccessTitle => 'Registration';

  @override
  String get adminAllowSignup => 'Open sign-up';

  @override
  String get adminAllowSignupDescription =>
      'When off, nobody can register. The first account on a new server always can.';

  @override
  String get adminServerTitle => 'Server';

  @override
  String get adminVersion => 'Version';

  @override
  String get adminUptime => 'Uptime';

  @override
  String get adminDatabase => 'Database';

  @override
  String get adminAccounts => 'Accounts';

  @override
  String get adminFiles => 'Files';

  @override
  String get adminStored => 'Stored';

  @override
  String get adminDiskFree => 'Free on storage disk';

  @override
  String get adminLogs => 'Recent logs';

  @override
  String get adminMasterKey => 'Master key';

  @override
  String get adminMasterKeyDescription =>
      'Every file is encrypted under this key. Keep a copy offline: without it, files and backups can’t be decrypted.';

  @override
  String get adminShowMasterKey => 'Show master key';

  @override
  String get officePreviewUnavailable =>
      'There’s no preview for this file. Download it to open it.';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get mediaUnavailable => 'This file can’t be played here.';

  @override
  String get adminTabBackups => 'Backups';

  @override
  String get backupTargets => 'Backup targets';

  @override
  String get backupTargetsDescription =>
      'Copies of every file and the database, encrypted, on another disk or server. Only new files are uploaded each time.';

  @override
  String get backupAddTarget => 'Add target';

  @override
  String get backupEditTarget => 'Edit target';

  @override
  String get backupNoTargets => 'No backup targets yet.';

  @override
  String get backupName => 'Name';

  @override
  String get backupType => 'Type';

  @override
  String get backupTypeLocal => 'Folder / NAS';

  @override
  String get backupTypeSftp => 'SFTP';

  @override
  String get backupTypeS3 => 'S3-compatible';

  @override
  String get backupTypeWebdav => 'WebDAV';

  @override
  String get backupPath => 'Folder path';

  @override
  String get backupPathHint => 'e.g. /mnt/nas/neocloud';

  @override
  String get backupHost => 'Host';

  @override
  String get backupPort => 'Port';

  @override
  String get backupUsername => 'Username';

  @override
  String get backupPassword => 'Password';

  @override
  String get backupPrivateKey => 'Private key (optional)';

  @override
  String get backupSecretKept => 'Leave empty to keep the saved one';

  @override
  String get backupEndpoint => 'Endpoint (empty for AWS)';

  @override
  String get backupRegion => 'Region';

  @override
  String get backupBucket => 'Bucket';

  @override
  String get backupAccessKey => 'Access key';

  @override
  String get backupSecretKey => 'Secret key';

  @override
  String get backupPrefix => 'Prefix (optional)';

  @override
  String get backupPathStyle => 'Path-style URLs (MinIO)';

  @override
  String get backupStorageClass => 'Storage class (AWS)';

  @override
  String get backupClassStandard => 'Standard: readable at once';

  @override
  String get backupClassStandardIa =>
      'Standard-IA: cheaper, readable at once, 30-day minimum';

  @override
  String get backupClassGlacierIr =>
      'Glacier Instant Retrieval: cheap, readable at once, 90-day minimum';

  @override
  String get backupClassGlacier =>
      'Glacier Flexible Retrieval: cheapest for rarely needed backups; restore takes hours';

  @override
  String get backupClassDeepArchive =>
      'Glacier Deep Archive: lowest price; restore takes up to two days';

  @override
  String backupMoveExisting(String storageClass) {
    return 'Move existing backups to $storageClass';
  }

  @override
  String backupMoveConfirm(String storageClass) {
    return 'Every backup already on this target is copied once into $storageClass. AWS charges a request fee per object and the transition, and Glacier Flexible Retrieval bills each object for at least 90 days, even if it is deleted sooner. Backups already in Glacier or Deep Archive stay where they are. Nothing is deleted.';
  }

  @override
  String get backupMoveAction => 'Move backups';

  @override
  String get backupMoveStarted =>
      'Moving the existing backups in the background.';

  @override
  String backupMoving(int done, int total) {
    return 'Moving backups… $done of $total objects';
  }

  @override
  String backupMoveDone(int done, int archived) {
    return 'Existing backups moved: $done objects, $archived already archived and left as they are';
  }

  @override
  String backupMoveFailed(String error) {
    return 'Moving the backups stopped: $error. Start it again to continue.';
  }

  @override
  String get backupUrl => 'WebDAV folder URL';

  @override
  String get backupSchedule => 'Schedule';

  @override
  String get backupScheduleManual => 'Manual';

  @override
  String get backupScheduleDaily => 'Daily';

  @override
  String get backupScheduleWeekly => 'Weekly';

  @override
  String get backupHour => 'At hour (server time)';

  @override
  String get backupWeekday => 'Weekday';

  @override
  String get backupRetention => 'Snapshots to keep';

  @override
  String get backupRunNow => 'Back up now';

  @override
  String get backupTest => 'Test connection';

  @override
  String get backupTestOk => 'Connection works.';

  @override
  String get backupStarted => 'Backup started.';

  @override
  String get backupNeverRun => 'Never backed up';

  @override
  String backupLastOk(String date, int count) {
    return 'Last backup $date · $count new files';
  }

  @override
  String backupLastFailed(String error) {
    return 'Last backup failed: $error';
  }

  @override
  String get backupRunning => 'Backing up…';

  @override
  String backupRunningProgress(int percent, String done, String total) {
    return 'Backing up… $percent % · $done of $total';
  }

  @override
  String get backupDeleteMessage =>
      'The target is removed from NeoCloud. Backups already on it stay there.';

  @override
  String get backupHistory => 'Recent runs';

  @override
  String get adminBackupRunOk => 'Finished';

  @override
  String get adminBackupRunFailed => 'Failed';

  @override
  String get backupRestoreHint =>
      'Restore with the CLI while NeoCloud is stopped: neocloud backup restore <id> <snapshot>. You need the master key.';

  @override
  String get adminPreviews => 'Previews';

  @override
  String adminPreviewsValue(String office) {
    return 'Images: yes · Office: $office';
  }

  @override
  String get yes => 'yes';

  @override
  String get noLibreOffice => 'no (install LibreOffice)';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordTitle => 'Reset your password';

  @override
  String get newMenu => 'New';

  @override
  String get uploadFiles => 'Upload files';

  @override
  String get sortBy => 'Sort';

  @override
  String get sortName => 'Name';

  @override
  String get sortSize => 'Size';

  @override
  String get sortModified => 'Last modified';

  @override
  String get sortType => 'Type';

  @override
  String get sortRelevance => 'Relevance';

  @override
  String get sortAscending => 'Ascending';

  @override
  String get sortDescending => 'Descending';

  @override
  String movedTo(String folder) {
    return 'Moved to “$folder”.';
  }

  @override
  String dragItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get selectAll => 'Select all';

  @override
  String get openFolder => 'Open folder';

  @override
  String get showInFolder => 'Show in folder';

  @override
  String get copied2 => 'Copied.';

  @override
  String get deviceApprovalTitle => 'Connect a device';

  @override
  String get deviceApprovalSubtitle =>
      'A device asks for access to your files.';

  @override
  String get deviceApprovalEnterCode => 'Enter the code the device shows.';

  @override
  String get deviceCodeLabel => 'Device code';

  @override
  String get deviceCodeUnknown =>
      'This code is unknown or has expired. Start the sign-in on the device again.';

  @override
  String deviceApproveHint(String account) {
    return 'Only approve it if you started the sign-in yourself. It will reach the files of $account.';
  }

  @override
  String get deviceApprove => 'Approve';

  @override
  String get deviceDeny => 'Deny';

  @override
  String deviceApproved(String name) {
    return '$name is connected. You can return to the device.';
  }

  @override
  String deviceDenied(String name) {
    return '$name was denied access.';
  }

  @override
  String get openNeoCloud => 'Open NeoCloud';

  @override
  String get connectTitle => 'Connect to NeoCloud';

  @override
  String get connectSubtitle =>
      'Enter the address of your NeoCloud server, then sign in.';

  @override
  String get connectServerLabel => 'Server address';

  @override
  String get connectButton => 'Connect';

  @override
  String get connectInvalidServer =>
      'Enter a server address such as https://cloud.example.com.';

  @override
  String get connectApproveTitle => 'Approve in your browser';

  @override
  String get connectApproveSubtitle =>
      'Sign in to NeoCloud in the browser window that opened and check that it shows this code.';

  @override
  String get connectWaiting => 'Waiting for approval…';

  @override
  String get connectOpenBrowser => 'Open browser again';

  @override
  String get connectDenied => 'The sign-in was denied in the browser.';

  @override
  String get connectExpired =>
      'The code expired before it was approved. Connect again.';

  @override
  String get deviceRevokedNotice =>
      'This device was signed out. Connect it again to continue.';

  @override
  String get vaultBoundaryError =>
      'Items can’t be moved into or out of a vault. Download and upload them instead.';

  @override
  String get uploadHere => 'Upload here';

  @override
  String shareRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shared items couldn’t be received.',
      one: '1 shared item couldn’t be received.',
    );
    return '$_temp0';
  }

  @override
  String get shareTooLarge =>
      'This share is larger than 2 GB and wasn’t received. Upload big files from the Files page.';

  @override
  String get edit => 'Edit';

  @override
  String get editorDone => 'Done';

  @override
  String get editorSaved => 'Saved as a new version';

  @override
  String get editorUnsaved => 'Unsaved changes';

  @override
  String get editorDiscardTitle => 'Discard your changes?';

  @override
  String get editorDiscardMessage =>
      'What you changed since the last save will be lost.';

  @override
  String get editorKeepEditing => 'Keep editing';

  @override
  String get editorDiscard => 'Discard';

  @override
  String get editorConflictTitle => 'Changed elsewhere';

  @override
  String editorConflictMessage(String name) {
    return '$name was changed since you opened it. Save anyway? The other version stays in the version history.';
  }

  @override
  String get editorOverwrite => 'Save anyway';

  @override
  String get vaultNoMediaPreview =>
      'Vault videos and audio can’t be played directly. Download the file to play it.';

  @override
  String get shareLink => 'Share';

  @override
  String get newVault => 'New vault';

  @override
  String get vaultLock => 'Lock';

  @override
  String get vaultSubtitle =>
      'End-to-end encrypted. Names and contents are encrypted on this device; NeoCloud can’t read them.';

  @override
  String get vaultIntro =>
      'A vault is a folder whose names and contents are encrypted on your device with a passphrase only you know.';

  @override
  String get vaultPassphrase => 'Passphrase';

  @override
  String get vaultPassphraseRepeat => 'Repeat passphrase';

  @override
  String get vaultNoRecovery =>
      'The passphrase can’t be recovered or reset, not even by NeoCloud. If you forget it, the files in this vault are lost.';

  @override
  String get vaultCreate => 'Create vault';

  @override
  String get vaultNameRequired => 'Give the vault a name.';

  @override
  String vaultPassphraseTooShort(int count) {
    return 'Use at least $count characters.';
  }

  @override
  String get vaultWrongPassphrase => 'That passphrase doesn’t open this vault.';

  @override
  String vaultLockedTitle(String name) {
    return '$name is locked';
  }

  @override
  String get vaultLockedSubtitle =>
      'Enter the passphrase to see and add files. It stays unlocked until you lock it or close NeoCloud.';

  @override
  String get vaultUnlock => 'Unlock';

  @override
  String shareLinkTitle(String name) {
    return 'Share “$name”';
  }

  @override
  String get shareExpiry => 'Link expires';

  @override
  String get shareExpiryNever => 'Never';

  @override
  String get shareExpiryDay => '1 day';

  @override
  String get shareExpiryWeek => '7 days';

  @override
  String get shareExpiryMonth => '30 days';

  @override
  String get sharePasswordToggle => 'Protect with a password';

  @override
  String get sharePasswordHint => 'Visitors need it to open the link.';

  @override
  String get sharePassword => 'Link password';

  @override
  String get sharePasswordRequired =>
      'Enter a password or turn the protection off.';

  @override
  String get shareAllowUpload => 'Allow uploads';

  @override
  String get shareAllowUploadHint =>
      'Anyone with the link can add files to this folder.';

  @override
  String get shareCreate => 'Create link';

  @override
  String get shareExpired => 'Expired';

  @override
  String get shareNeverExpires => 'Never expires';

  @override
  String shareExpiresOn(String date) {
    return 'Expires $date';
  }

  @override
  String get sharePasswordTag => 'Password';

  @override
  String get shareUploadTag => 'Uploads allowed';

  @override
  String get shareFolderTag => 'Folder';

  @override
  String get shareRevoke => 'Revoke';

  @override
  String shareRevokeConfirm(String name) {
    return 'The link to $name stops working right away for everyone who has it.';
  }

  @override
  String get shareRevoked => 'Link revoked.';

  @override
  String get shareCopied => 'Link copied.';

  @override
  String get pageSharedLinks => 'Shared links';

  @override
  String get pageSharedLinksDescription =>
      'Public links to your files and folders.';

  @override
  String get sharedLinksHint =>
      'Create a link from a file’s actions. Revoking stops it at once.';

  @override
  String get sharedLinksEmpty => 'No shared links yet.';

  @override
  String get pageCameraUpload => 'Camera upload';

  @override
  String get pageCameraUploadDescription =>
      'Upload new photos and videos from this phone automatically.';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get disconnectTitle => 'Disconnect this device?';

  @override
  String disconnectMessage(String server) {
    return 'This device forgets its access to $server and camera upload turns off. To connect again you sign in once more.';
  }

  @override
  String get syncChooseThisFolder => 'Choose this folder';

  @override
  String get syncChoose => 'Choose';

  @override
  String get syncNothingChosen => 'Not chosen yet';

  @override
  String get cameraAccessTitle => 'Allow access to your photos';

  @override
  String get cameraAccessMessage =>
      'NeoCloud reads new photos and videos from your library to upload them to your NeoCloud. Nothing else leaves the phone. You can choose “All photos” or a selection in the next step.';

  @override
  String get cameraAccessDenied =>
      'NeoCloud has no access to your photos. Allow it in the system settings to use camera upload.';

  @override
  String get cameraUploadOn =>
      'Camera upload is on. New photos are uploaded from now on.';

  @override
  String get cameraReconfirmTitle => 'Turn camera upload back on?';

  @override
  String cameraReconfirmMessage(String server) {
    return 'Camera upload was turned off because this device signed out or connected to another server or account. Photos go to $server only after you set it up again.';
  }

  @override
  String get cameraReconfirmLater => 'Not now';

  @override
  String get cameraReconfirmSetUp => 'Set up';

  @override
  String get cameraUploadFolder => 'Upload to';

  @override
  String get cameraUploadEnable => 'Upload new photos';

  @override
  String get cameraUploadEnableDescription =>
      'Photos taken after you turn this on; older ones stay on the phone only.';

  @override
  String get cameraUploadWifiOnly => 'Only on Wi-Fi';

  @override
  String get cameraUploadVideos => 'Include videos';

  @override
  String get cameraUploadStatus => 'Status';

  @override
  String get cameraUploadBackgroundHint =>
      'In the background the system decides when NeoCloud may run: on Android about hourly at most, on iOS a few times a day. Opening the app uploads right away.';

  @override
  String get cameraUploadOffState => 'Off';

  @override
  String get cameraUploadFailedState => 'Last run failed';

  @override
  String get cameraUploadFailedHint =>
      'Check the network and that NeoCloud may still read your photos.';

  @override
  String cameraUploadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files uploaded',
      one: '1 file uploaded',
      zero: 'Nothing uploaded yet',
    );
    return '$_temp0';
  }

  @override
  String cameraUploadSince(String date) {
    return 'since $date';
  }

  @override
  String cameraUploadLastRun(String date) {
    return 'last run $date';
  }

  @override
  String get cameraUploadRunNow => 'Upload now';

  @override
  String get cameraAccessSettings => 'Photo access';

  @override
  String get cameraOpenSettings => 'Open settings';

  @override
  String get shareSummaryView => 'Anyone with this link can view and download';

  @override
  String get shareSummaryViewUpload =>
      'Anyone with this link can view, download and add files';

  @override
  String get shareSummaryUploadOnly =>
      'Anyone with this link can add files but can’t see what’s in the folder';

  @override
  String get shareSummaryPassword => 'password required';

  @override
  String shareSummaryExpires(String date) {
    return 'expires $date';
  }

  @override
  String get shareSummaryNoExpiry => 'no expiry';

  @override
  String get shareSummaryExpired => 'expired';

  @override
  String get shareSummaryOneTime => 'one-time link';

  @override
  String shareSummaryDownloadsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count downloads left',
      one: '1 download left',
    );
    return '$_temp0';
  }

  @override
  String get shareSummaryUsedUp => 'download limit reached';

  @override
  String shareDownloadedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Downloaded $count×',
      zero: 'Not downloaded yet',
    );
    return '$_temp0';
  }

  @override
  String shareExpiresInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'expires in $count days',
      one: 'expires tomorrow',
    );
    return '$_temp0';
  }

  @override
  String shareExpiresInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'expires in $count hours',
      one: 'expires in 1 hour',
      zero: 'expires within the hour',
    );
    return '$_temp0';
  }

  @override
  String shareExpiredOn(String date) {
    return 'expired $date';
  }

  @override
  String get shareModeTitle => 'Visitors can';

  @override
  String get shareModeView => 'View';

  @override
  String get shareModeViewUpload => 'View + upload';

  @override
  String get shareModeUploadOnly => 'Request files';

  @override
  String get shareModeViewHint => 'See, preview and download what you share.';

  @override
  String get shareModeViewUploadHint =>
      'Also add files to this folder. Nothing is ever replaced.';

  @override
  String get shareModeUploadOnlyHint =>
      'Anyone with the link can upload files into this folder, but can’t see what’s inside.';

  @override
  String get shareExpiryCustom => 'Custom…';

  @override
  String get shareExpiryPick => 'Expires on';

  @override
  String get sharePasswordGenerate => 'Generate';

  @override
  String get sharePasswordCopy => 'Copy password';

  @override
  String get sharePasswordCopied => 'Password copied.';

  @override
  String get sharePasswordSendSeparately =>
      'Send the password another way than the link, e.g. by phone or another messenger.';

  @override
  String sharePasswordTooShort(int count) {
    return 'Use at least $count characters.';
  }

  @override
  String get sharePasswordKeep => 'Leave empty to keep the current password.';

  @override
  String get shareLimitTitle => 'Download limit';

  @override
  String get shareLimitNone => 'No limit';

  @override
  String get shareLimitOnce => 'One-time';

  @override
  String get shareLimitCustom => 'Custom';

  @override
  String get shareLimitCount => 'Downloads allowed';

  @override
  String get shareLimitHint =>
      'Every file or ZIP download counts. The link stops working after the last one.';

  @override
  String get shareLimitInvalid =>
      'Enter a number of downloads from 1 to 1,000,000.';

  @override
  String get shareNote => 'Note for visitors (optional)';

  @override
  String get shareNoteHint => 'Shown on the share page.';

  @override
  String get shareSave => 'Save changes';

  @override
  String get shareSaved => 'Link updated.';

  @override
  String get shareEdit => 'Edit link';

  @override
  String get shareNewLink => 'New link';

  @override
  String shareMoreLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count more active links for this item in Settings › Shared links.',
      one: '1 more active link for this item in Settings › Shared links.',
    );
    return '$_temp0';
  }

  @override
  String get shareGroupActive => 'Active';

  @override
  String get shareGroupInactive => 'Expired or used up';

  @override
  String get shareNoteTag => 'Note';

  @override
  String get shareModeFileRequestTag => 'File request';

  @override
  String get shareExpiryInPast => 'Pick an expiry date in the future.';

  @override
  String get vaultShowPassphrase => 'Show or hide';

  @override
  String get vaultGeneratePassphrase => 'Generate passphrase';

  @override
  String get vaultGeneratedHint =>
      'Six random words. Write them down — the vault can only be opened with them or the recovery key.';

  @override
  String get vaultCopyPassphrase => 'Copy passphrase';

  @override
  String get vaultStrengthTooWeak => 'Too weak';

  @override
  String get vaultStrengthWeak => 'Weak';

  @override
  String get vaultStrengthGood => 'Good';

  @override
  String get vaultStrengthStrong => 'Strong';

  @override
  String vaultStrengthLabel(String label) {
    return 'Strength: $label';
  }

  @override
  String get vaultHintTooWeak =>
      'Easy to guess. Add more words or characters, avoid names, years and common passwords.';

  @override
  String get vaultHintGood =>
      'Good. Longer is stronger: four or more unrelated words work well.';

  @override
  String get vaultHintStrong => 'Strong passphrase.';

  @override
  String get vaultWarningCallout =>
      'Only you hold the key. If you lose both the passphrase and the recovery key, nobody, not even NeoCloud, can open this vault again.';

  @override
  String get vaultNext => 'Next';

  @override
  String get vaultBack => 'Back';

  @override
  String get vaultStepDetails => 'Step 1 of 3 · Name and passphrase';

  @override
  String get vaultStepRecovery => 'Step 2 of 3 · Recovery key';

  @override
  String get vaultStepConfirm => 'Step 3 of 3 · Check the recovery key';

  @override
  String get vaultRecoveryTitle => 'Recovery key';

  @override
  String get vaultRecoveryIntro =>
      'These 24 words open the vault if you forget the passphrase. Write them down or print the sheet and keep it somewhere safe, offline.';

  @override
  String get vaultRecoveryDontStore =>
      'Don’t store the recovery key in NeoCloud. Anyone who has it can open the vault.';

  @override
  String get vaultRecoveryCopy => 'Copy words';

  @override
  String get vaultRecoveryDownload => 'Download recovery sheet';

  @override
  String get vaultRecoverySaved => 'I saved the recovery key somewhere safe';

  @override
  String get vaultRecoveryCheckIntro =>
      'Type these words from your recovery key to make sure you have it.';

  @override
  String vaultRecoveryWordNumber(String number) {
    return 'Word $number';
  }

  @override
  String get vaultRecoveryCheckWrong =>
      'That doesn’t match the recovery key. Check what you saved.';

  @override
  String get vaultSheetTitle => 'NeoCloud vault recovery key';

  @override
  String vaultSheetVault(String name) {
    return 'Vault: $name';
  }

  @override
  String vaultSheetServer(String server) {
    return 'Server: $server';
  }

  @override
  String vaultSheetCreated(String date) {
    return 'Created: $date';
  }

  @override
  String get vaultSheetUse =>
      'If you forget the passphrase: open the vault in NeoCloud, choose “Forgot passphrase?” and enter these 24 words in order.';

  @override
  String get vaultSheetKeep =>
      'Keep this sheet offline, e.g. printed with your important papers. Don’t store it in NeoCloud. Anyone with these words can open the vault.';

  @override
  String get vaultRecoveryCopied =>
      'Recovery words copied. Paste them somewhere offline and clear the clipboard.';

  @override
  String get vaultForgot => 'Forgot passphrase?';

  @override
  String get vaultRecoverTitle => 'Reset the passphrase';

  @override
  String get vaultRecoverIntro =>
      'Enter the 24 words of the recovery key you saved when you created this vault, then choose a new passphrase.';

  @override
  String get vaultRecoverWords => 'Recovery key (24 words)';

  @override
  String vaultRecoverWordCount(int count) {
    return '$count of 24 words';
  }

  @override
  String vaultRecoverUnknownWord(String number) {
    return 'Word $number isn’t a recovery word. Check the spelling.';
  }

  @override
  String get vaultRecoverChecksum =>
      'These words don’t form a valid recovery key. Check their order and spelling.';

  @override
  String get vaultRecoverWordsOk => 'Recovery key looks right.';

  @override
  String get vaultRecoverMismatch =>
      'This recovery key belongs to a different vault.';

  @override
  String get vaultNewPassphrase => 'New passphrase';

  @override
  String get vaultRecoverSubmit => 'Reset and unlock';

  @override
  String get vaultRecovered =>
      'New passphrase set. The vault is unlocked; your recovery key stays the same.';

  @override
  String get vaultShowRecovery => 'Show recovery key';

  @override
  String get vaultShowRecoveryIntro =>
      'Enter the vault’s passphrase to see its recovery key.';

  @override
  String get vaultBanner =>
      'No previews, search or sharing in vaults — by design. Names and contents are encrypted on this device before upload.';

  @override
  String get vaultUnlocking => 'Unlocking…';

  @override
  String get vaultConvertAction => 'Convert to vault…';

  @override
  String get vaultConvertResumeAction => 'Continue converting to vault…';

  @override
  String vaultConvertTitle(String name) {
    return 'Convert “$name” to a vault';
  }

  @override
  String get vaultConvertIntro =>
      'Everything in this folder is encrypted on this device and copied into a new vault that only you can open.';

  @override
  String get vaultConvertStepCopy =>
      'Each file is downloaded, encrypted here and uploaded again. Large folders can take a while; you can stop and continue later.';

  @override
  String get vaultConvertStepPassphrase =>
      'You choose a passphrase and get a recovery key. Without one of them nobody can open these files again, not even NeoCloud.';

  @override
  String get vaultConvertStepTrash =>
      'Only when every file is safely in the vault does the original folder go to the trash. Delete it from there for full protection.';

  @override
  String vaultConvertSummary(int files, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: '$files files',
      one: '1 file',
      zero: 'No files',
    );
    return '$_temp0 · $size';
  }

  @override
  String get vaultConvertTrashSpace =>
      'Until you empty the trash, the originals still count towards your storage.';

  @override
  String vaultConvertNoSpace(String needed, String free) {
    return 'There isn’t enough space for the encrypted copy: it needs $needed, $free is free. Free up space or ask for more storage.';
  }

  @override
  String get vaultConvertStart => 'Choose passphrase';

  @override
  String get vaultConvertRefusedTitle => 'This folder can’t become a vault';

  @override
  String get vaultConvertProblemShared =>
      'It’s shared with other people, who would lose access. Stop sharing it first.';

  @override
  String get vaultConvertProblemLink =>
      'It, or something in it, has a public link. Remove the link first.';

  @override
  String get vaultConvertProblemContainsVault =>
      'It already contains a vault, and vaults can’t be inside other vaults.';

  @override
  String get vaultConvertProblemInVault => 'It’s already in a vault.';

  @override
  String get vaultConvertProblemOther => 'It can’t be converted right now.';

  @override
  String vaultConvertProgressTitle(String name) {
    return 'Converting “$name”';
  }

  @override
  String vaultConvertProgressFiles(int done, int total) {
    return '$done of $total files';
  }

  @override
  String vaultConvertProgressBytes(String done, String total) {
    return '$done of $total';
  }

  @override
  String get vaultConvertFinishing => 'Checking and finishing…';

  @override
  String get vaultConvertKeepOpen =>
      'Keep this open until it’s done. If the app closes, choose Convert to vault… on the folder again to continue.';

  @override
  String get vaultConvertStop => 'Stop';

  @override
  String vaultConvertDoneTitle(String name) {
    return '“$name” is now a vault';
  }

  @override
  String get vaultConvertDoneBody =>
      'The original files are in the trash. Until you delete them there, they can still be opened without the passphrase.';

  @override
  String vaultConvertDoneSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files that couldn’t be copied are',
      one: '1 file that couldn’t be copied is',
    );
    return '$_temp0 in the trash with the originals.';
  }

  @override
  String get vaultConvertOpenVault => 'Open vault';

  @override
  String get vaultConvertStoppedTitle => 'Conversion paused';

  @override
  String get vaultConvertStoppedBody =>
      'Your original folder hasn’t changed. The partly filled vault stays next to it; choose Convert to vault… on the folder to continue, or delete the vault.';

  @override
  String get vaultConvertOffline =>
      'The connection was lost. Your original folder hasn’t changed; continue when you’re back online.';

  @override
  String get vaultConvertQuota =>
      'Your storage is full. Your original folder hasn’t changed; free up space, then continue.';

  @override
  String get vaultConvertChanging =>
      'Files in the folder keep changing. Wait until they’re done, then continue.';

  @override
  String get vaultConvertVerifyFailed =>
      'A file didn’t read back correctly from the vault, so the originals stay where they are. Try again; if it happens again, delete the vault.';

  @override
  String vaultConvertError(String error) {
    return 'Something went wrong: $error. Your original folder hasn’t changed.';
  }

  @override
  String get vaultConvertFailedTitle => 'Some files couldn’t be copied';

  @override
  String vaultConvertFailedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files couldn’t be copied',
      one: '1 file couldn’t be copied',
    );
    return '$_temp0; everything else is in the vault. Try again, or finish without them: they go to the trash with the other originals.';
  }

  @override
  String get vaultConvertRetry => 'Try again';

  @override
  String get vaultConvertFinishAnyway => 'Finish without them';

  @override
  String get vaultConvertContinue => 'Continue';

  @override
  String get vaultConvertLater => 'Later';

  @override
  String get vaultConvertResumeIntro =>
      'Converting this folder was started earlier. Enter the vault’s passphrase to continue.';

  @override
  String get vaultConvertForget => 'Start over';

  @override
  String get vaultConvertForgetNote =>
      'Starting over leaves the partly filled vault in place; delete it yourself if you don’t need it.';

  @override
  String get securityChecklistTitle => 'Make this server recoverable';

  @override
  String get securityChecklistSubtitle =>
      'Three things that decide whether your files survive a lost disk or server.';

  @override
  String get securityMasterKeyItem => 'Master key exported';

  @override
  String get securityMasterKeyItemHint =>
      'Every file and backup is encrypted under it. Keep a copy offline, outside this server.';

  @override
  String get securityBackupTargetItem => 'Backup target set up';

  @override
  String get securityBackupTargetItemHint =>
      'A second place – another disk, SFTP, S3 or WebDAV – that gets an encrypted copy.';

  @override
  String get securityBackupVerifiedItem => 'Backup verified';

  @override
  String get securityBackupVerifiedItemHint =>
      'A test restore of the latest snapshot worked.';

  @override
  String get securityBackupRanItem => 'A backup ran successfully';

  @override
  String get securityExportKey => 'Export master key';

  @override
  String get securitySetUpBackup => 'Set up backups';

  @override
  String get securityVerifyNow => 'Verify now';

  @override
  String get securityVerifyOk => 'Backup verified.';

  @override
  String securityVerifyFailed(String error) {
    return 'Verification failed: $error';
  }

  @override
  String get securityDone => 'Done';

  @override
  String get securityOpen => 'Open';

  @override
  String get securityBanner =>
      'Export the master key and keep it offline. Without it, files and backups can’t be decrypted if this server is lost.';

  @override
  String get securityKeyStored =>
      'I stored the master key somewhere safe, outside this server';

  @override
  String get securityKeyDownload => 'Download as file';

  @override
  String get securityDatabaseOk => 'OK';

  @override
  String get securityDatabasePending => 'Checking…';

  @override
  String get securityDatabaseDamaged => 'Damaged';

  @override
  String securityDatabaseCheckedAt(String date) {
    return 'checked $date';
  }

  @override
  String securityDamagedBlobs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count damaged files found by the background check',
      one: '1 damaged file found by the background check',
    );
    return '$_temp0';
  }

  @override
  String get securityDiskFull =>
      'NeoCloud is out of space right now, so nothing was saved. Try again later or contact the person who runs it.';

  @override
  String get securityServerStopping =>
      'NeoCloud is restarting. Try again in a moment.';

  @override
  String get filesFavoritesEmpty => 'No favorites yet';

  @override
  String get filesFavoritesEmptySubtitle =>
      'Star files and folders you use often; they show up here.';

  @override
  String get filesFavoritesSubtitle => 'Files and folders you starred.';

  @override
  String get filesNavFavorites => 'Favorites';

  @override
  String filesTrashExpiresIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'deleted permanently in $days days',
      one: 'deleted permanently in 1 day',
      zero: 'deleted permanently today',
    );
    return '$_temp0';
  }

  @override
  String filesAndMore(String names, int count) {
    return '$names and $count more';
  }

  @override
  String filesCut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items cut · paste them in another folder',
      one: '1 item cut · paste it in another folder',
    );
    return '$_temp0';
  }

  @override
  String get filesCutAction => 'Cut';

  @override
  String get filesFavorite => 'favorite';

  @override
  String filesFavoriteFailed(String names) {
    return 'Couldn\'t change the star of $names.';
  }

  @override
  String get filesKindFolder => 'folder';

  @override
  String filesModifiedOn(String date) {
    return 'modified $date';
  }

  @override
  String get filesModifiedToday => 'modified today';

  @override
  String get filesModifiedYesterday => 'modified yesterday';

  @override
  String filesMoveFailed(String names, String folder) {
    return 'Couldn\'t move $names to “$folder”.';
  }

  @override
  String filesPasteHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Paste $count items here',
      one: 'Paste 1 item here',
    );
    return '$_temp0';
  }

  @override
  String filesRenameFailed(String name) {
    return 'Couldn\'t rename “$name”.';
  }

  @override
  String filesRestoreFailed(String names) {
    return 'Couldn\'t restore $names.';
  }

  @override
  String get filesShortcutsHint =>
      'Press ? for keyboard shortcuts · Ctrl/⌘+K for commands · drag items onto a folder to move them';

  @override
  String get filesStar => 'Add to favorites';

  @override
  String filesStarred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items added to favorites',
      one: 'Added to favorites',
    );
    return '$_temp0';
  }

  @override
  String filesTrashFailed(String names) {
    return 'Couldn\'t move $names to the trash.';
  }

  @override
  String filesUndoFailed(String names) {
    return 'Couldn\'t undo for $names.';
  }

  @override
  String get filesUnstar => 'Remove from favorites';

  @override
  String filesUnstarred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items removed from favorites',
      one: 'Removed from favorites',
    );
    return '$_temp0';
  }

  @override
  String get filesWelcomeTitle => 'Welcome to your cloud';

  @override
  String get filesWelcomeUploadBody =>
      'Upload files or drop them anywhere on this page.';

  @override
  String get filesWelcomeUploadBodyPhone =>
      'Upload files from the New menu, or turn on camera upload.';

  @override
  String get filesWelcomeDesktopBody =>
      'Keep a folder on your computer in sync.';

  @override
  String get filesWelcomeDesktopAction => 'Get the app';

  @override
  String get filesWelcomeKeyBody =>
      'Without it, a restored server can\'t read any file. Store it somewhere safe.';

  @override
  String get filesWelcomeKeyAction => 'Open admin';

  @override
  String get paletteActions => 'Actions';

  @override
  String get paletteFolders => 'Go to folder';

  @override
  String get paletteHint => 'Type a command, folder or page';

  @override
  String get paletteNothing => 'Nothing matches.';

  @override
  String get palettePlaces => 'Places';

  @override
  String get paletteRecent => 'Recent files';

  @override
  String get paletteSearchFiles => 'Search files';

  @override
  String get paletteShortcuts => 'Keyboard shortcuts';

  @override
  String get paletteTitle => 'Command palette';

  @override
  String get paletteShortcutClear => 'Clear selection or search';

  @override
  String get paletteShortcutCutPaste => 'Cut and paste into another folder';

  @override
  String get paletteShortcutExtend => 'Extend the selection';

  @override
  String get paletteShortcutHomeEnd => 'First or last item';

  @override
  String get paletteShortcutMove => 'Move between items';

  @override
  String get paletteShortcutSelectAll => 'Select all';

  @override
  String get paletteShortcutToggle => 'Select or deselect';

  @override
  String get paletteShortcutTypeAhead => 'Jump to a name by typing it';

  @override
  String get searchAny => 'Any';

  @override
  String get searchClearFilters => 'Clear filters';

  @override
  String get searchEmptyHint =>
      'Try fewer words, other filters, or search all folders.';

  @override
  String get searchEverywhere => 'Search all folders';

  @override
  String get searchLookInTrash => 'Look in the trash';

  @override
  String get searchModified => 'Modified';

  @override
  String get searchModifiedDay => 'Last 24 hours';

  @override
  String get searchModifiedWeek => 'Last 7 days';

  @override
  String get searchModifiedMonth => 'Last 30 days';

  @override
  String get searchModifiedYear => 'Last year';

  @override
  String get searchNothingFiltered => 'Nothing matches these filters.';

  @override
  String get searchOpenFolder => 'Open containing folder';

  @override
  String searchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String get searchSize => 'Size';

  @override
  String get searchSize10m => 'Over 10 MB';

  @override
  String get searchSize100m => 'Over 100 MB';

  @override
  String get searchSize1g => 'Over 1 GB';

  @override
  String get searchThisFolder => 'This folder';

  @override
  String get searchType => 'Type';

  @override
  String get searchTypeArchives => 'Archives';

  @override
  String get searchTypeAudio => 'Audio';

  @override
  String get searchTypeDocuments => 'Documents';

  @override
  String get searchTypeFolders => 'Folders';

  @override
  String get searchTypeImages => 'Images';

  @override
  String get searchTypePdf => 'PDFs';

  @override
  String get searchTypeVideos => 'Videos';

  @override
  String get storageAlmostFull => 'Almost full';

  @override
  String get storageByType => 'By type';

  @override
  String get storageDetailsUnavailable =>
      'A detailed breakdown isn’t available right now.';

  @override
  String storageDuplicateGroup(int count, String size) {
    return '$count identical copies · $size each';
  }

  @override
  String get storageDuplicates => 'Duplicates';

  @override
  String get storageKeepNewest => 'Keep newest';

  @override
  String get storageLargest => 'Largest files';

  @override
  String get storageNewest => 'Newest';

  @override
  String get storageNoDuplicates => 'No identical files found.';

  @override
  String storageReclaimable(String size) {
    return '$size can be freed';
  }

  @override
  String get storageTypeOther => 'Other';

  @override
  String get storageTypeVaults => 'Vaults';

  @override
  String get undoAction => 'Undo';

  @override
  String undoMoved(int count, String folder) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items moved to “$folder”',
      one: '1 item moved to “$folder”',
    );
    return '$_temp0';
  }

  @override
  String undoRenamed(String name) {
    return 'Renamed to “$name”';
  }

  @override
  String undoRestored(String name) {
    return '“$name” restored';
  }

  @override
  String undoTrashed(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items moved to trash',
      one: '“$name” moved to trash',
    );
    return '$_temp0';
  }

  @override
  String uploadAnnounceFailed(String name) {
    return 'Upload failed: $name';
  }

  @override
  String uploadAnnounceFinishedWithFailures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uploads finished, $count failed',
      one: 'Uploads finished, 1 failed',
    );
    return '$_temp0';
  }

  @override
  String uploadConflictApplyToAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Do this for all $count remaining uploads',
      one: 'Do this for the 1 remaining upload',
    );
    return '$_temp0';
  }

  @override
  String get uploadConflictExisting => 'ALREADY THERE';

  @override
  String get uploadConflictIncoming => 'NEW UPLOAD';

  @override
  String uploadConflictKeepBothAs(String name) {
    return 'Keep both saves the new file as “$name”.';
  }

  @override
  String get uploadDismiss => 'Dismiss';

  @override
  String uploadEtaHours(int count) {
    return 'about $count h';
  }

  @override
  String uploadEtaMinutes(int count) {
    return 'about $count min';
  }

  @override
  String get uploadEtaUnderMinute => 'less than a minute';

  @override
  String get uploadFinalizing => 'Finishing…';

  @override
  String uploadInterrupted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uploads were interrupted',
      one: '1 upload was interrupted',
    );
    return '$_temp0';
  }

  @override
  String get uploadInterruptedHint =>
      'Pick the same files again to continue where they stopped.';

  @override
  String get uploadPause => 'Pause';

  @override
  String get uploadPauseAll => 'Pause all';

  @override
  String get uploadPaused => 'Paused';

  @override
  String uploadProgressCount(int done, int total) {
    return '$done of $total';
  }

  @override
  String get uploadResume => 'Resume';

  @override
  String get uploadResumeAll => 'Resume all';

  @override
  String get uploadResumeReselect => 'Resume (re-select files)';

  @override
  String get uploadWaitingForConnection => 'Waiting for connection';

  @override
  String get cameraStatusOff => 'Off';

  @override
  String get cameraStatusUpToDate => 'Up to date';

  @override
  String cameraStatusUploading(int current, int total) {
    return 'Uploading $current of $total';
  }

  @override
  String cameraStatusPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files waiting',
      one: '1 file waiting',
    );
    return '$_temp0';
  }

  @override
  String get cameraStatusWaitingWifi => 'Waiting for Wi-Fi';

  @override
  String get cameraStatusWaitingCharger => 'Waiting for charger';

  @override
  String get cameraStatusLimited => 'Limited photo access';

  @override
  String get cameraStatusNoAccess => 'No photo access';

  @override
  String get cameraStatusNoFolder => 'No folder chosen';

  @override
  String get cameraStatusUnreachable => 'Can’t reach NeoCloud';

  @override
  String get cameraStatusSignedOut => 'Signed out';

  @override
  String get cameraStatusServerFull => 'NeoCloud is full';

  @override
  String cameraStatusFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count failed',
      one: '1 failed',
    );
    return '$_temp0';
  }

  @override
  String get cameraCountOnPhone => 'On phone';

  @override
  String get cameraCountBackedUp => 'Backed up';

  @override
  String get cameraCountPending => 'Pending';

  @override
  String get cameraCountFailed => 'Failed';

  @override
  String cameraWaitingCloud(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waiting on iCloud',
      one: '1 waiting on iCloud',
    );
    return '$_temp0';
  }

  @override
  String get cameraBackupTitle => 'Photo backup';

  @override
  String get cameraBackupEnableDescription =>
      'Back up the photos on this phone to NeoCloud. Nothing is ever deleted from the phone.';

  @override
  String get cameraScopeTitle => 'What should be backed up?';

  @override
  String get cameraScopeNew => 'New photos only';

  @override
  String get cameraScopeNewHint => 'Photos and videos taken from now on.';

  @override
  String cameraScopeEverything(int count, String size) {
    return 'Everything ($count items, about $size)';
  }

  @override
  String cameraScopeEverythingCount(int count) {
    return 'Everything ($count items)';
  }

  @override
  String get cameraScopeEverythingHint =>
      'Your whole library, newest first. The first run takes a while.';

  @override
  String get cameraScopeCounting => 'Counting your library…';

  @override
  String get cameraScopeSetting => 'Back up';

  @override
  String get cameraScopeNewShort => 'New only';

  @override
  String get cameraScopeEverythingShort => 'Everything';

  @override
  String get cameraChargingOnly => 'Only while charging';

  @override
  String get cameraChargingHint =>
      'In the background Android waits for the charger. iOS can’t tell apps, so it backs up when you open NeoCloud or tap Back up now.';

  @override
  String get cameraVideosWifiOnly => 'Videos only on Wi-Fi';

  @override
  String get cameraVideosWifiOnlyHint =>
      'Photos may use mobile data, videos wait for Wi-Fi.';

  @override
  String get cameraSkipSimilar =>
      'Skip photos that are almost identical to ones already in NeoCloud';

  @override
  String get cameraLimitedMessage =>
      'NeoCloud can only see the photos you selected. The others aren’t backed up.';

  @override
  String get cameraAllowFullAccess => 'Allow full access';

  @override
  String get cameraIosBackgroundTip =>
      'iOS runs background tasks rarely. Open NeoCloud now and then, best on Wi-Fi and while charging.';

  @override
  String get backgroundNotificationChannel => 'Backup progress';

  @override
  String backgroundNotificationProgress(int current, int total) {
    return 'Backing up $current of $total';
  }

  @override
  String get backgroundNotificationPause => 'Pause';

  @override
  String get backgroundNotificationChecking => 'Checking for new photos';

  @override
  String get backgroundCameraPaused => 'Paused';

  @override
  String get backgroundTitle => 'Keep backup running';

  @override
  String get backgroundIntroAndroid =>
      'Camera upload keeps going while NeoCloud is closed. To save battery, Android and your phone’s maker stop apps in the background; these settings keep NeoCloud running.';

  @override
  String get backgroundIntroIos =>
      'iOS decides when NeoCloud may run in the background: a few times a day, most often overnight on the charger. These settings give it every chance.';

  @override
  String get backgroundStatusGranted => 'Granted';

  @override
  String get backgroundStatusNeeded => 'Needed';

  @override
  String get backgroundStatusRecommended => 'Recommended';

  @override
  String get backgroundStatusOff => 'Off';

  @override
  String get backgroundPhotosTitle => 'Photos and videos';

  @override
  String get backgroundPhotosDetail =>
      'Access to the whole library, not only selected photos, so every new photo is backed up.';

  @override
  String get backgroundBatteryTitle => 'Unrestricted battery';

  @override
  String get backgroundBatteryDetail =>
      'Lets Android run NeoCloud in the background and start a backup soon after you take a photo.';

  @override
  String backgroundManufacturerTitle(String maker) {
    return '$maker settings';
  }

  @override
  String backgroundManufacturerDetail(String maker) {
    return '$maker stops apps in the background on top of Android. Change these so it leaves NeoCloud running:';
  }

  @override
  String get backgroundManufacturerGuide =>
      'Guide for your phone on dontkillmyapp.com';

  @override
  String get backgroundNotificationsTitle => 'Notifications';

  @override
  String get backgroundNotificationsDetailAndroid =>
      'Shows the backup’s progress, with a Pause button.';

  @override
  String get backgroundNotificationsDetailIos =>
      'Lets NeoCloud tell you when backup needs you.';

  @override
  String get backgroundDataTitle => 'Background data';

  @override
  String get backgroundDataDetail =>
      'Data Saver blocks uploads while NeoCloud is closed unless it may use data without restriction.';

  @override
  String get backgroundRefreshTitle => 'Background App Refresh';

  @override
  String get backgroundRefreshDetail =>
      'Without it, iOS never runs NeoCloud in the background.';

  @override
  String get backgroundRefreshRestricted =>
      'Turned off by Screen Time or a device profile; it can only be turned on there.';

  @override
  String get backgroundLowPowerTitle => 'Low Power Mode';

  @override
  String get backgroundLowPowerDetail =>
      'While it is on, iOS pauses background tasks. Turn it off in Settings › Battery to let a backup run.';

  @override
  String get backgroundSwipeHint =>
      'Don’t swipe NeoCloud away in the app switcher: iOS then stops its background tasks until you open it again.';

  @override
  String get backgroundAllow => 'Allow';

  @override
  String get backgroundAllowAll => 'Allow all';

  @override
  String get backgroundOpenSettings => 'Open settings';

  @override
  String get backgroundNotNow => 'Not now';

  @override
  String get backgroundBannerTitle => 'Backup may not run in the background';

  @override
  String get backgroundBannerMissing =>
      'Something NeoCloud needs to run in the background is turned off.';

  @override
  String backgroundBannerStale(String date) {
    return 'No complete backup since $date. The system may be stopping NeoCloud in the background.';
  }

  @override
  String get backgroundBannerFix => 'Check settings';

  @override
  String get backgroundReliabilityTitle => 'Background reliability';

  @override
  String get backgroundReliabilityAllSet => 'Everything NeoCloud needs is set.';

  @override
  String backgroundReliabilityOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count settings to check',
      one: '1 setting to check',
    );
    return '$_temp0';
  }

  @override
  String get backgroundReliabilityCheck => 'Check';

  @override
  String get backgroundStepSamsungUnrestricted =>
      'Settings › Apps › NeoCloud › Battery › Unrestricted';

  @override
  String get backgroundStepSamsungNeverSleeping =>
      'Settings › Battery › Background usage limits › Never sleeping apps › add NeoCloud';

  @override
  String get backgroundStepXiaomiAutostart =>
      'Settings › Apps › Manage apps › NeoCloud › turn on Autostart';

  @override
  String get backgroundStepXiaomiNoRestrictions =>
      'Settings › Apps › Manage apps › NeoCloud › Battery saver › No restrictions';

  @override
  String get backgroundStepHuaweiAppLaunch =>
      'Settings › Battery › App launch › NeoCloud › Manage manually, with Auto-launch, Secondary launch and Run in background on';

  @override
  String get backgroundStepOppoBatteryUsage =>
      'Settings › Apps › NeoCloud › Battery usage › allow background activity and auto launch';

  @override
  String get backgroundStepOppoDontOptimise =>
      'Settings › Battery › Battery optimisation › NeoCloud › Don’t optimise';

  @override
  String get backgroundStepVivoBackgroundPower =>
      'Settings › Battery › Background power consumption management › NeoCloud › Allow';

  @override
  String get backgroundStepVivoAutostart =>
      'i Manager › App manager › Autostart manager › turn on NeoCloud';

  @override
  String get backgroundStepAsusAutostart =>
      'Mobile Manager › PowerMaster › Auto-start manager › NeoCloud › Allow';

  @override
  String get backgroundStepLockInRecents =>
      'Open the recent apps and lock NeoCloud there, so clearing them leaves it running';

  @override
  String get cameraBackUpNow => 'Back up now';

  @override
  String get cameraRetryFailed => 'Retry failed';

  @override
  String get cameraExportLog => 'Export upload log';

  @override
  String get cameraLogTitle => 'Upload log';

  @override
  String get cameraLogEmpty => 'Nothing logged yet.';

  @override
  String get cameraListEmpty => 'Nothing here.';

  @override
  String get cameraReasonWifi => 'waiting for Wi-Fi';

  @override
  String get cameraReasonIcloud => 'waiting on iCloud';

  @override
  String get cameraReasonNotAvailable =>
      'the system couldn’t provide this file';

  @override
  String get cameraReasonSimilar => 'similar to a photo already in NeoCloud';

  @override
  String cameraAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attempts',
      one: '1 attempt',
    );
    return '$_temp0';
  }

  @override
  String get cameraNeverRun => 'Not run yet';

  @override
  String get cameraUnnamed => 'Not read yet';

  @override
  String get cameraOptions => 'Options';

  @override
  String mobilePermissionsSet(int granted, int total) {
    return '$granted of $total set';
  }

  @override
  String mobilePermissionStep(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String mobileQrLoginExpiresAt(String time) {
    return 'Expires $time';
  }

  @override
  String get mobileRecentServers => 'Recent servers';

  @override
  String get mobileForgetServer => 'Forget';

  @override
  String get filesQuickAccess => 'Quick access';

  @override
  String get filesMoreActions => 'More actions';

  @override
  String get filesMenuShare => 'Share and send';

  @override
  String get filesMenuOrganize => 'Organize';

  @override
  String get filesMenuSign => 'Sign';

  @override
  String filesMemberRemoveConfirm(String name, String item) {
    return '$name will no longer be able to open “$item”.';
  }

  @override
  String get done => 'Done';

  @override
  String deviceRevokeTitle(String name) {
    return 'Disconnect $name?';
  }

  @override
  String get deviceRevokeMessage =>
      'The app on that device is signed out and has to be connected again.';

  @override
  String get qrPairing => 'QR pairing';

  @override
  String get pairPhoneDescription =>
      'Show a QR code that signs the NeoCloud app on a phone in to this account, without typing an address or a password.';

  @override
  String get showQrCode => 'Show QR code';

  @override
  String get pairPhone => 'Pair a phone';

  @override
  String get pairTitle => 'Pair a phone';

  @override
  String get pairInstructions =>
      'Open the NeoCloud app on your phone, tap “Scan QR code” and point the camera at this code.';

  @override
  String get pairQrSemantics => 'QR code to pair a phone';

  @override
  String get pairWaiting => 'Waiting for the phone';

  @override
  String pairExpiresIn(String time) {
    return 'Expires in $time';
  }

  @override
  String get pairExpired => 'Code expired';

  @override
  String get pairNewCode => 'New code';

  @override
  String pairPairedWith(String device) {
    return 'Paired with $device ✓';
  }

  @override
  String get pairUnknownDevice => 'your phone';

  @override
  String get pairCantScan => 'Can\'t scan? Open this link on the phone:';

  @override
  String get pairLandingTitle => 'Pair with the NeoCloud app';

  @override
  String get pairLandingPhoneBody =>
      'This link signs in the NeoCloud app on this phone. Install the app if you haven\'t, then open the link in it. The code works for five minutes.';

  @override
  String get pairLandingOpenApp => 'Open in NeoCloud app';

  @override
  String get pairLandingAppStore => 'Get it on the App Store';

  @override
  String get pairLandingPlayStore => 'Get it on Google Play';

  @override
  String get pairLandingComputerBody =>
      'This link is meant for your phone. Open it there, or scan the QR code in Settings › Sign-in & security with the NeoCloud app.';

  @override
  String get pairLandingInvalid =>
      'This pairing link is incomplete. Show a new code in Settings › Sign-in & security.';

  @override
  String get connectOr => 'or';

  @override
  String get connectScanQr => 'Scan QR code';

  @override
  String get connectScanQrHint =>
      'In the web app, open Settings › Sign-in & security › Pair a phone.';

  @override
  String get scanTitle => 'Scan QR code';

  @override
  String get scanPrimeTitle => 'Use the camera to scan';

  @override
  String get scanPrimeBody =>
      'NeoCloud needs the camera only to read NeoCloud QR codes. Nothing is recorded or uploaded.';

  @override
  String get scanPrimeAllow => 'Allow camera';

  @override
  String get scanHint =>
      'Point the camera at the QR code in Settings › Sign-in & security';

  @override
  String get scanWrongCode => 'That\'s not a NeoCloud QR code';

  @override
  String get scanTorchOn => 'Turn on the light';

  @override
  String get scanTorchOff => 'Turn off the light';

  @override
  String get scanDeniedTitle => 'Camera access is off';

  @override
  String get scanDeniedBodyIos =>
      'Allow NeoCloud to use the camera in Settings, or connect with the server address instead.';

  @override
  String get scanDeniedBodyAndroid =>
      'Allow the camera when asked, or turn it on under Settings › Apps › NeoCloud › Permissions. You can also connect with the server address.';

  @override
  String get scanOpenSettings => 'Open Settings';

  @override
  String get scanFailedTitle => 'The camera didn\'t start';

  @override
  String get scanFailedBody =>
      'Close other apps that use the camera and try again.';

  @override
  String get webDavTitle => 'Connect apps (WebDAV)';

  @override
  String get webDavDescription =>
      'Finder, Windows Explorer, rclone and many other apps open NeoCloud as a network drive. They sign in with an app password, not your account password.';

  @override
  String get webDavAddress => 'WebDAV address';

  @override
  String get webDavPassword => 'App password';

  @override
  String get webDavPasswordHint =>
      'One per app, so you can disconnect each on its own. App passwords are listed above with a WebDAV tag.';

  @override
  String get webDavCreatePassword => 'Create app password';

  @override
  String get webDavPasswordName => 'Which app is it for?';

  @override
  String get webDavPasswordDefaultName => 'WebDAV';

  @override
  String get webDavPasswordTitle => 'Your app password';

  @override
  String get webDavPasswordMessage =>
      'Enter it in the app together with your user name. It is shown only once.';

  @override
  String get webDavRevokeMessage =>
      'Apps that use this app password can\'t reach your files any more.';

  @override
  String get webDavTag => 'WebDAV';

  @override
  String get webDavHowTo => 'How to connect common apps';

  @override
  String get webDavHintFinderTitle => 'Finder (macOS)';

  @override
  String get webDavHintFinder =>
      'Go › Connect to Server (⌘K), paste the address, then sign in with your user name and an app password.';

  @override
  String get webDavHintWindowsTitle => 'Windows';

  @override
  String get webDavHintWindows =>
      'In File Explorer, right-click This PC › Map network drive, paste the address and tick “Connect using different credentials”. Needs HTTPS.';

  @override
  String get webDavHintRcloneTitle => 'rclone';

  @override
  String get webDavHintRclone =>
      'rclone config › New remote › WebDAV, vendor “owncloud”, then the address, user name and app password.';

  @override
  String get webDavHintObsidianTitle => 'Obsidian';

  @override
  String get webDavHintObsidian =>
      'Install the Remotely Save plugin, choose WebDAV and enter the address, user name and app password.';

  @override
  String get webDavHintKeepassTitle => 'KeePassXC and KeePass apps';

  @override
  String get webDavHintKeepass =>
      'Open the database from the mounted drive in KeePassXC; on phones, KeePassDX and Strongbox open WebDAV addresses directly.';

  @override
  String get pageImport => 'Import';

  @override
  String get pageImportDescription =>
      'Move your files over from Nextcloud or another WebDAV server.';

  @override
  String get importNextcloudTitle => 'Move from Nextcloud';

  @override
  String get importNextcloudDescription =>
      'NeoCloud copies your files with their folders and dates. Nothing on the other server is changed.';

  @override
  String get importServerUrl => 'Server address';

  @override
  String get importAppPassword => 'App password';

  @override
  String get importAppPasswordHelpLink => 'How do I create an app password?';

  @override
  String get importAppPasswordHelpTitle => 'App password in Nextcloud';

  @override
  String get importAppPasswordHelp =>
      'In Nextcloud, open your avatar › Personal settings › Security. Under “Devices & sessions”, enter a name such as NeoCloud and click “Create new app password”. Copy the password shown and paste it here. NeoCloud keeps it encrypted and deletes it when the import ends.';

  @override
  String get importAppPasswordDocs => 'Nextcloud help';

  @override
  String get importSource => 'Source folder';

  @override
  String get importSourceHint =>
      'The folder on the other server; / takes everything.';

  @override
  String get importTarget => 'Import into';

  @override
  String get importChooseFolder => 'Choose folder';

  @override
  String get importTest => 'Test connection';

  @override
  String importTestFound(String files, String size) {
    return 'Connected. $files items in this folder, $size in total.';
  }

  @override
  String get importTestFailed =>
      'The server could not be read. Check the address, user name and app password.';

  @override
  String importQuotaWarning(String size) {
    return 'This won\'t fit: you need $size more space than your storage has left. The import stops when it is full.';
  }

  @override
  String get importStart => 'Start import';

  @override
  String get importStarted =>
      'Import started. You can leave this page; it keeps running.';

  @override
  String get importJobsTitle => 'Imports';

  @override
  String get importJobsEmpty => 'No imports yet.';

  @override
  String importInto(String folder) {
    return 'Into $folder';
  }

  @override
  String importFilesOf(String done, String total) {
    return '$done of $total files';
  }

  @override
  String importFilesDone(String done) {
    return '$done files';
  }

  @override
  String importBytesOf(String done, String total) {
    return '$done of $total';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skipped (already there)',
      one: '1 skipped (already there)',
    );
    return '$_temp0';
  }

  @override
  String importFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count failed',
      one: '1 failed',
    );
    return '$_temp0';
  }

  @override
  String importShowErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count errors',
      one: 'Show 1 error',
    );
    return '$_temp0';
  }

  @override
  String get importHideErrors => 'Hide errors';

  @override
  String get importPause => 'Pause';

  @override
  String get importResume => 'Resume';

  @override
  String get importCancel => 'Cancel import';

  @override
  String get importCancelTitle => 'Cancel this import?';

  @override
  String get importCancelMessage =>
      'Files copied so far stay in NeoCloud. You can resume later; files already there are skipped.';

  @override
  String get importOpenFolder => 'Open folder';

  @override
  String get importRemove => 'Remove from list';

  @override
  String get importStatusQueued => 'Queued';

  @override
  String get importStatusScanning => 'Scanning';

  @override
  String get importStatusRunning => 'Importing';

  @override
  String get importStatusPaused => 'Paused';

  @override
  String get importStatusDone => 'Done';

  @override
  String get importStatusFailed => 'Failed';

  @override
  String get importStatusCancelled => 'Cancelled';

  @override
  String get filesWelcomeImportBody =>
      'Import your files with their folders and dates.';

  @override
  String get filesWelcomeImportAction => 'Import your files';

  @override
  String get searchFileContents => 'File contents';

  @override
  String get searchFileContentsHint =>
      'Also find files by the words inside them';

  @override
  String get searchMatchName => 'Name';

  @override
  String get searchMatchContent => 'Content';

  @override
  String get searchMatchBoth => 'Name + content';

  @override
  String get searchSettingsTitle => 'Search';

  @override
  String get searchSettingsContents => 'Search inside my files';

  @override
  String get searchSettingsContentsHint =>
      'NeoCloud indexes the text in your documents so search finds the words in them. Turn this off to keep your files out of the index.';

  @override
  String get searchSettingsContentsOff =>
      'Searching inside documents isn’t turned on in your NeoCloud yet. Once it is, this decides whether your files are included.';

  @override
  String get adminSearchTitle => 'Full-text search';

  @override
  String get adminSearchDescription =>
      'Lets people find files by the words inside them: text, PDF and Office documents. Vault files are never indexed.';

  @override
  String get adminSearchToggle => 'Full-text search';

  @override
  String get adminSearchPrivacy =>
      'Trade-off: the index stores which words each file contains. The text itself is encrypted, but anyone holding the database can tell whether a file contains a given word. Each user can opt out in their settings.';

  @override
  String get adminSearchState => 'Index';

  @override
  String get adminSearchOff => 'Off';

  @override
  String get adminSearchIndexing => 'Indexing';

  @override
  String get adminSearchUpToDate => 'Up to date';

  @override
  String get adminSearchIndexed => 'Indexed files';

  @override
  String get adminSearchPending => 'Waiting';

  @override
  String get adminSearchFailed => 'Failed';

  @override
  String get adminSearchFailedHint =>
      'Damaged or password-protected files can\'t be read.';

  @override
  String get adminSearchSize => 'Index size';

  @override
  String get adminSearchPdf => 'PDF text';

  @override
  String get adminSearchPdfFallback =>
      'Install poppler-utils for better PDF text; the built-in reader is used until then.';

  @override
  String get adminSearchOffice => 'Office documents';

  @override
  String get adminSearchToolPdftotext => 'pdftotext';

  @override
  String get adminSearchToolAvailable => 'Available';

  @override
  String get adminSearchToolMissing => 'Not installed';

  @override
  String get adminSearchRebuild => 'Rebuild index';

  @override
  String get adminSearchRebuildHint =>
      'Reads every file again, in the background.';

  @override
  String get adminSearchRebuildStarted =>
      'The index is being rebuilt in the background.';

  @override
  String get importTargetHint =>
      'Without a folder, files go into a new “Nextcloud” folder in Home.';

  @override
  String get importHostBlocked =>
      'NeoCloud can’t import from an address on your local network.';

  @override
  String get filesWelcomeDontShowAgain => 'Don’t show again';

  @override
  String get filesQuickAccessShow => 'Show quick access';

  @override
  String get filesQuickAccessHide => 'Hide quick access';

  @override
  String get adminSafetyAllDone => 'All done';

  @override
  String adminSafetyProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get adminSafetyExpand => 'Show checklist';

  @override
  String get adminSafetyCollapse => 'Hide checklist';

  @override
  String get authSignInWithSecurityKey => 'Sign in with security key';

  @override
  String get authOrContinueWith => 'or continue with';

  @override
  String get passkeyWebOnly =>
      'Security keys are only available in the NeoCloud web app.';

  @override
  String get passkeyNoneProvided => 'No security key was provided.';

  @override
  String get passkeyPromptDismissed => 'Security key prompt was dismissed.';

  @override
  String get passkeyAlreadyRegistered =>
      'That security key is already registered on this account.';

  @override
  String get passkeyCouldNotBeUsed => 'The security key could not be used.';

  @override
  String get passkeySignInFailed =>
      'Security key sign-in could not be started.';

  @override
  String get passkeyRegistrationFailed =>
      'The security key registration could not be started.';

  @override
  String get passkeysTitle => 'Security keys';

  @override
  String get passkeysDescription =>
      'Sign in with a hardware key or passkey instead of your password. A key that asks for a PIN or fingerprint also replaces your two-factor code.';

  @override
  String get passkeysNone => 'None';

  @override
  String passkeysRegistered(int count) {
    return '$count registered';
  }

  @override
  String get passkeyAdd => 'Add security key';

  @override
  String get passkeyNameOptional => 'Name (optional)';

  @override
  String get passkeyNameHint => 'YubiKey, MacBook Touch ID, …';

  @override
  String passkeyDefaultName(int number) {
    return 'Security key $number';
  }

  @override
  String get passkeyRenameTitle => 'Rename security key';

  @override
  String get passkeyName => 'Name';

  @override
  String get passkeyRemove => 'Remove';

  @override
  String settingsPasskeyRemoveTitle(String name) {
    return 'Remove “$name”?';
  }

  @override
  String get settingsPasskeyRemoveMessage =>
      'This key can no longer sign in to your account. Keep at least one other way in.';

  @override
  String passkeyAddedLastUsed(String added, String lastUsed) {
    return 'Added $added · Last used $lastUsed';
  }

  @override
  String get passkeyNotRecorded => 'Not recorded';

  @override
  String get passkeyNeverUsed => 'Never used';

  @override
  String get passkeyUnsupported =>
      'This device cannot register security keys. Open NeoCloud in a browser over HTTPS to add one.';

  @override
  String get passkeyAddInBrowser =>
      'Security keys and passkeys are added in the NeoCloud web app in a browser. Keys added there are listed here, and you can rename or remove them.';

  @override
  String get navSharedWithMe => 'Shared with me';

  @override
  String get sharedWithMeSubtitle =>
      'Files and folders other people on NeoCloud shared with you.';

  @override
  String get sharedWithMeEmpty => 'Nothing shared with you yet';

  @override
  String get sharedWithMeEmptySubtitle =>
      'When someone shares a file or folder with you, it shows up here.';

  @override
  String sharedBy(String owner) {
    return 'Shared by $owner';
  }

  @override
  String sharedByCanEdit(String owner) {
    return 'Shared by $owner · you can edit';
  }

  @override
  String sharedByReadOnly(String owner) {
    return 'Shared by $owner · view only';
  }

  @override
  String get sharedWithPeople => 'Shared with people';

  @override
  String get sharedLeave => 'Leave share';

  @override
  String sharedLeaveConfirm(String name, String owner) {
    return 'You will no longer see “$name”. Only $owner can share it with you again.';
  }

  @override
  String get sharedSaveToMyFiles => 'Save to my files';

  @override
  String sharedSavedToMyFiles(String name) {
    return '“$name” copied to your files.';
  }

  @override
  String get sharedReadOnlyError =>
      'This folder is shared with you to view only.';

  @override
  String get sharedBoundaryError =>
      'Items can’t be moved into or out of a shared folder. Copy them instead.';

  @override
  String get sharedRootError =>
      'The shared folder itself belongs to its owner.';

  @override
  String get sharedZipMixedError =>
      'Download your own files and shared files separately.';

  @override
  String get sharePeopleTitle => 'Share with people';

  @override
  String get sharePeopleHelp =>
      'Enter the exact email address or username of someone who uses this NeoCloud.';

  @override
  String get sharePublicLinkTitle => 'Public link';

  @override
  String get memberRecipientHint => 'Email address or username';

  @override
  String get memberAdd => 'Add';

  @override
  String get memberCanView => 'Can view';

  @override
  String get memberCanEdit => 'Can edit';

  @override
  String get memberChange => 'Change access';

  @override
  String get memberRemove => 'Remove access';

  @override
  String get memberExpired => 'Expired';

  @override
  String get membersEmpty => 'Not shared with anyone yet.';

  @override
  String get memberNotFound =>
      'No account found that this can be shared with. Check the exact email address or username.';

  @override
  String get memberAlreadyAdded => 'Already shared with this person.';

  @override
  String get authOrUsePassword => 'or use your password';

  @override
  String get qrLoginScanTitle => 'Scan with NeoCloud on your phone';

  @override
  String get qrLoginScanBody =>
      'Open the NeoCloud app on a signed-in phone and tap Scan QR code.';

  @override
  String qrLoginRefreshesIn(int seconds) {
    return 'New code in ${seconds}s';
  }

  @override
  String get qrLoginPreparing => 'Preparing code…';

  @override
  String get qrLoginNewCode => 'New code';

  @override
  String get qrLoginShowCode => 'Sign in with your phone';

  @override
  String get qrLoginWaitingTitle => 'Check your phone';

  @override
  String get qrLoginWaitingBody =>
      'Approve the sign-in on your phone to continue here.';

  @override
  String get qrLoginSigningInOn => 'Signing in on';

  @override
  String get qrLoginFrom => 'From';

  @override
  String get qrLoginWaitingForApproval => 'Waiting for approval';

  @override
  String get qrLoginCancelAndUsePassword => 'Cancel and use password';

  @override
  String get qrLoginCouldNotStart => 'The QR code couldn\'t be prepared.';

  @override
  String get qrLoginRateLimited =>
      'Too many QR codes in a short time. Wait a moment, then try again.';

  @override
  String get qrLoginDeclinedOnPhone => 'The sign-in was declined on the phone.';

  @override
  String get qrLoginExpired => 'That code expired. Scan the new one.';

  @override
  String get scanQrSubtitle => 'Sign in a browser or approve a device';

  @override
  String get scanAnyHint =>
      'Point the camera at the QR code on the other device';

  @override
  String get qrLoginApproveTitle => 'Approve sign-in?';

  @override
  String qrLoginApproveHint(String account) {
    return 'Only approve if you started this sign-in yourself. It will be signed in as $account.';
  }

  @override
  String get qrLoginApprove => 'Approve';

  @override
  String get qrLoginDecline => 'Decline';

  @override
  String qrLoginRequestedAt(String time) {
    return 'Requested $time';
  }

  @override
  String get qrLoginPreviewExpired =>
      'This request has expired. Show a new code on the other device.';

  @override
  String get qrLoginPreviewUsed => 'This request has already been used.';

  @override
  String qrLoginApproved(String device) {
    return '$device is signed in.';
  }

  @override
  String get qrLoginDeclined => 'Sign-in declined.';

  @override
  String get qrLoginCouldNotApprove => 'The sign-in couldn\'t be approved.';

  @override
  String scanOtherServer(String server) {
    return 'This code belongs to another server ($server).';
  }

  @override
  String get cameraOfferTitle => 'Back up your photos?';

  @override
  String get cameraOfferBody =>
      'NeoCloud can upload new photos and videos from this phone automatically, encrypted like every other file.';

  @override
  String get cameraOfferSetUp => 'Set up';

  @override
  String get notNow => 'Not now';

  @override
  String get connectWithBrowser => 'Sign in with the browser';

  @override
  String get connectChangeServer => 'Change server';

  @override
  String get signInInvalidCredentials => 'Wrong username, email or password.';

  @override
  String get signInInvalidCode =>
      'That code isn\'t right. Check your authenticator app and try again.';

  @override
  String signInLockedMinutes(int minutes) {
    return 'Too many failed sign-in attempts for this account. Try again in $minutes min.';
  }

  @override
  String signInLockedSeconds(int seconds) {
    return 'Too many failed sign-in attempts for this account. Try again in $seconds s.';
  }

  @override
  String get signInRateLimited =>
      'Too many attempts. Wait a few minutes, then try again.';

  @override
  String confirmLockedMinutes(int minutes) {
    return 'Too many wrong passwords or codes for this account. Try again in $minutes min.';
  }

  @override
  String confirmLockedSeconds(int seconds) {
    return 'Too many wrong passwords or codes for this account. Try again in $seconds s.';
  }

  @override
  String get passkeyConfirmMessage =>
      'A security key signs in on its own and stays when you change your password, so confirm it\'s you first.';

  @override
  String get approvalNeedsServerUpdate =>
      'Approving sign-ins in the app isn\'t available yet. Approve in a browser where you\'re signed in instead.';

  @override
  String get serverUpdateNeeded => 'This feature isn\'t available yet.';

  @override
  String get approvalNeedsPhone =>
      'Approve sign-ins from the NeoCloud phone app or a browser where you\'re signed in.';

  @override
  String get connectReadyToSignIn => 'Ready to sign in';

  @override
  String get connectEnterAddress => 'Enter an address manually';

  @override
  String get connectEnterAddressHint =>
      'Your server\'s address, such as cloud.example.com';

  @override
  String get connectServerAddress => 'NeoCloud server address';

  @override
  String get connectConnecting => 'Connecting…';

  @override
  String get connectToThisServer => 'Connect to this server';

  @override
  String get connectForgetServerBody =>
      'Remove this server from the list? You can still enter its address.';

  @override
  String authSigningInTo(String host) {
    return 'Signing in to $host';
  }

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authForgotPasswordAskAdmin =>
      'Forgot your password? Ask the person who runs your NeoCloud to reset it.';

  @override
  String get authPhoneSignInTitle => 'Sign in to NeoCloud';

  @override
  String get authPhoneSignInSubtitle =>
      'Scan the code on a signed-in computer, or use your password.';

  @override
  String get aiPage => 'AI';

  @override
  String get aiPageDescription =>
      'Let AI suggest names, folders and tags for your files.';

  @override
  String get aiOptInTitle => 'AI features';

  @override
  String get aiOptIn => 'Use AI features';

  @override
  String get aiPrivacyNote =>
      'When AI looks at a file, its name, text and preview are sent to the AI service. Files in a vault never are, and nothing changes until you approve a suggestion.';

  @override
  String get aiModelsTitle => 'Models';

  @override
  String get aiModelsDescription =>
      'Which AI model handles each kind of work. Auto picks the best one available.';

  @override
  String get aiRoleText => 'Everyday tasks';

  @override
  String get aiRoleTextDescription => 'Names, tags and sorting.';

  @override
  String get aiRoleSmart => 'Summaries';

  @override
  String get aiRoleSmartDescription => 'Summaries and questions about a file.';

  @override
  String get aiRoleVision => 'Images';

  @override
  String get aiRoleVisionDescription =>
      'Reads photos, screenshots and scans. Only models that can see images.';

  @override
  String get aiRoleEmbedding => 'Similar files';

  @override
  String get aiRoleEmbeddingDescription =>
      'Finds similar files and folders for sorting.';

  @override
  String get aiRoleNotReady => 'No model is available for this yet.';

  @override
  String get aiAuto => 'Auto';

  @override
  String get aiAutoSubtitle => 'The best available model';

  @override
  String aiSelectModel(String name) {
    return 'Select $name';
  }

  @override
  String get aiSearchModels => 'Search…';

  @override
  String aiNoResults(String query) {
    return 'No results for \"$query\"';
  }

  @override
  String get aiNoModelsForRole => 'No model can do this yet.';

  @override
  String get aiAll => 'All';

  @override
  String get aiOther => 'Other';

  @override
  String get aiProviderCustom => 'Custom OpenAI-compatible';

  @override
  String get aiGranted => 'Granted';

  @override
  String get aiGrantedHint =>
      'This model was unlocked just for you. It is switched off for everyone else.';

  @override
  String get aiByokTag => 'Your key';

  @override
  String get aiPriceFree => 'Free';

  @override
  String get aiPriceUnknown => 'Price unknown';

  @override
  String aiPricePerMillion(String price) {
    return '\$$price / 1M input';
  }

  @override
  String get aiNoModelTitle => 'AI isn\'t set up yet';

  @override
  String get aiNoModelBody =>
      'Ask the person who runs your NeoCloud, or use your own NeoRouter account or API key under Advanced.';

  @override
  String get aiNoModelAdminHint =>
      'Set up AI for everyone in Admin, or use your own NeoRouter account or API key under Advanced.';

  @override
  String get aiOpenAdmin => 'Open Admin';

  @override
  String get aiDisabledTitle => 'AI is turned off';

  @override
  String get aiDisabledBody =>
      'AI features aren\'t turned on. Ask the person who runs your NeoCloud if you\'d like to use them.';

  @override
  String get aiDisabledAdminHint =>
      'AI features aren\'t turned on. You can turn them on for everyone in Admin.';

  @override
  String get aiNotAvailableTitle => 'AI isn\'t available yet';

  @override
  String get aiNotAvailableBody => 'This feature isn\'t available yet.';

  @override
  String get aiAdminNotAvailableTitle => 'AI isn\'t available on this server';

  @override
  String get aiAdminNotAvailableBody =>
      'Update NeoCloud on the server to use AI features.';

  @override
  String get aiFeaturesTitle => 'Suggestions';

  @override
  String get aiFeaturesDescription =>
      'What AI may suggest. You review every suggestion before anything changes.';

  @override
  String get aiFeatureNames => 'Suggest names';

  @override
  String get aiFeatureNamesDescription =>
      'For files with meaningless names like IMG_1234 or scan.pdf.';

  @override
  String get aiFeatureFolders => 'Suggest folders';

  @override
  String get aiFeatureFoldersDescription =>
      'Where a file belongs among your existing folders.';

  @override
  String get aiFeatureSummaries => 'Summaries';

  @override
  String get aiFeatureSummariesDescription =>
      'A short summary in a file\'s details.';

  @override
  String get aiFeatureOnUpload => 'On upload';

  @override
  String get aiFeatureOnUploadDescription =>
      'Suggest for new files as they arrive.';

  @override
  String get aiNamingTemplate => 'Naming template';

  @override
  String get aiNamingTemplateDescription =>
      'How suggested names are built from the date, issuer and subject the AI finds.';

  @override
  String get aiUsageTitle => 'AI usage this month';

  @override
  String aiUsageOf(String used, String limit) {
    return '$used of $limit tokens';
  }

  @override
  String aiUsageUnlimited(String used) {
    return '$used tokens · no limit';
  }

  @override
  String aiUsagePercent(int percent) {
    return '$percent% used · resets on the 1st';
  }

  @override
  String get aiUsageNoLimit => 'No monthly limit';

  @override
  String get aiAdvanced => 'Advanced';

  @override
  String get aiAdvancedDescription =>
      'Models, your own NeoRouter account and API keys.';

  @override
  String get aiByokTitle => 'Your own AI service';

  @override
  String get aiByokDescription =>
      'Use your own NeoRouter account or API keys for your AI features. Keys are stored encrypted and never shown again.';

  @override
  String get aiByokNoProviders => 'There\'s nothing to connect yet.';

  @override
  String get aiByokUsingYourKey => 'Using your key';

  @override
  String get aiNotSetUp => 'Not set up';

  @override
  String get aiUpdate => 'Update';

  @override
  String get aiConnectEndpoint => 'Connect endpoint';

  @override
  String get aiAddKey => 'Add key';

  @override
  String get aiRemove => 'Remove';

  @override
  String aiRemoveKeyTitle(String provider) {
    return 'Remove $provider key?';
  }

  @override
  String aiRemoveKeyBody(String provider) {
    return 'NeoCloud stops using your $provider key. This can’t be undone.';
  }

  @override
  String aiKeyRemoved(String provider) {
    return '$provider key removed.';
  }

  @override
  String get aiEnterKeyFirst => 'Enter an API key first.';

  @override
  String get aiConnectionGood => 'Connection looks good.';

  @override
  String get aiCouldNotConnect => 'Could not connect.';

  @override
  String get aiKeyRequired => 'An API key is required.';

  @override
  String get aiBaseUrlRequired => 'A base URL is required for this endpoint.';

  @override
  String get aiCustomEndpointTitle => 'Connect a custom endpoint';

  @override
  String get aiCustomEndpointBody =>
      'Point NeoCloud at any OpenAI-compatible Chat Completions API, such as a self-hosted model or another hosted service.';

  @override
  String aiYourKeyTitle(String provider) {
    return 'Your $provider key';
  }

  @override
  String aiYourKeyBody(String provider) {
    return 'Paste your $provider API key below. It’s stored encrypted and only used for your own AI features.';
  }

  @override
  String get aiNameOptional => 'Name (optional)';

  @override
  String get aiNameHint => 'e.g. My own model';

  @override
  String get aiBaseUrl => 'Base URL';

  @override
  String get aiBaseUrlOptional => 'Base URL (optional)';

  @override
  String get aiBaseUrlHelper =>
      'Must be reachable on the public internet. Local and private network addresses aren\'t allowed.';

  @override
  String get aiApiKey => 'API key';

  @override
  String get aiTestConnection => 'Test connection';

  @override
  String get aiByokLimitsNote =>
      'The monthly AI limit doesn\'t apply to models running on your own key.';

  @override
  String get aiShow => 'Show';

  @override
  String get aiHide => 'Hide';

  @override
  String get aiNeoRouterConnected => 'NeoRouter is connected.';

  @override
  String get aiNeoRouterDisconnectTitle => 'Disconnect NeoRouter?';

  @override
  String get aiNeoRouterDisconnectBody =>
      'NeoCloud stops using this NeoRouter. To withdraw its key as well, revoke it under API keys in NeoRouter.';

  @override
  String aiNeoRouterWaiting(String code) {
    return 'Approve NeoCloud in NeoRouter. It shows the code $code.';
  }

  @override
  String get aiNeoRouterOpenAgain => 'Open again';

  @override
  String get aiNeoRouterServerInUse =>
      'NeoCloud already uses a NeoRouter for everyone. Connect your own NeoRouter account to use your own models and limit.';

  @override
  String get aiNeoRouterUserDescription =>
      'Use your own NeoRouter account for the work you pick under Manage.';

  @override
  String get aiNeoRouterServerDescription =>
      'Connect your NeoRouter once and every account here uses it for the work switched on under Manage.';

  @override
  String get aiNeoRouterUnreachable => 'NeoRouter cannot be reached right now.';

  @override
  String get aiNeoRouterConnect => 'Connect NeoRouter';

  @override
  String get aiNeoRouterAddress => 'NeoRouter address';

  @override
  String get aiNeoRouterRoleChat => 'Text and vision';

  @override
  String get aiNeoRouterRoleEmbeddings => 'Similarity search';

  @override
  String get aiNeoRouterRoleTranscription => 'Speech to text';

  @override
  String get aiNeoRouterRoleImages => 'Image generation';

  @override
  String aiNeoRouterModelCount(int count) {
    return '$count available in your NeoRouter';
  }

  @override
  String aiNeoRouterNotAllowed(int count) {
    return '$count in your NeoRouter, but NeoCloud’s key may not use them yet (for example paid ones). Allow them for NeoCloud under API keys in NeoRouter.';
  }

  @override
  String get aiNeoRouterNoModels => 'Nothing available in your NeoRouter yet.';

  @override
  String get aiNeoRouterCancelled => 'The sign-in was cancelled.';

  @override
  String get aiNeoRouterExpired => 'This sign-in expired. Start again.';

  @override
  String get aiNeoRouterFailed => 'NeoRouter didn\'t approve the sign-in.';

  @override
  String get aiNeoRouterCouldNotOpen =>
      'NeoRouter couldn\'t be opened. Use Open again.';

  @override
  String get aiConnect => 'Connect';

  @override
  String get aiConnected => 'Connected';

  @override
  String get aiManage => 'Manage';

  @override
  String get aiAdminTitle => 'AI features';

  @override
  String get aiAdminDescription =>
      'Suggestions for names and folders, for accounts that opt in. Vault files are never processed.';

  @override
  String get aiAdminEnable => 'Enable AI features';

  @override
  String get aiAdminEnableDescription =>
      'Each account still turns them on for itself in Settings → AI.';

  @override
  String get aiAdminBudget => 'Monthly token budget';

  @override
  String get aiAdminBudgetDescription =>
      'Per account, unless an account has its own under Users. Empty means no limit.';

  @override
  String get aiBudgetInvalid => 'Enter a whole number of tokens.';

  @override
  String get aiNoLimit => 'No limit';

  @override
  String get aiProvidersTitle => 'Server provider credentials';

  @override
  String get aiProvidersDescription =>
      'API keys and endpoints for AI providers. They are shared by every account on this server; accounts can still add their own keys in Settings → AI.';

  @override
  String aiProvidersSetCount(int count, int total) {
    return '$count of $total set';
  }

  @override
  String get aiProvidersEmpty => 'This server reports no provider settings.';

  @override
  String get aiSet => 'Set';

  @override
  String get aiNotSet => 'Not set';

  @override
  String get aiReplace => 'Replace';

  @override
  String get aiChange => 'Change';

  @override
  String get aiSetUrl => 'Set URL';

  @override
  String get aiEndpointUrl => 'Endpoint URL';

  @override
  String get aiUrl => 'URL';

  @override
  String aiClearTitle(String name) {
    return 'Clear $name?';
  }

  @override
  String get aiClearUrlBody =>
      'This removes the address for every account on this server.';

  @override
  String get aiClearKeyBody =>
      'Every account on this server loses this shared key. Accounts that added their own key keep using it.';

  @override
  String aiCleared(String name) {
    return '$name cleared.';
  }

  @override
  String aiSavedName(String name) {
    return '$name saved.';
  }

  @override
  String get aiPasteAKey => 'Paste a key.';

  @override
  String get aiEnterAddress => 'Enter an address.';

  @override
  String get aiUrlInvalid =>
      'The address must be an http:// or https:// address.';

  @override
  String aiPasteNewKey(String hint) {
    return 'Paste a new key to replace $hint';
  }

  @override
  String get aiPasteTheKey => 'Paste the key';

  @override
  String aiProviderUrlBody(String name) {
    return 'Every account on this server uses this address for $name.';
  }

  @override
  String get aiProviderKeyBody =>
      'Used by every account on this server that has no key of its own. It is never shown again after saving.';

  @override
  String get aiModelAvailability => 'Model availability';

  @override
  String get aiModelAvailabilityDescription =>
      'Choose which models every account on this server can pick and run. While any model is switched off, models that providers add later start switched off too.';

  @override
  String get aiAutoEnable => 'Enable new models automatically';

  @override
  String get aiAutoEnableHint =>
      'When off, models a provider adds later stay disabled until you enable them.';

  @override
  String get aiSearchModelsOrProviders => 'Search models or providers';

  @override
  String get aiFilterEnabled => 'Enabled';

  @override
  String get aiFilterDisabled => 'Disabled';

  @override
  String aiShownCount(int count) {
    return '$count shown';
  }

  @override
  String get aiEnableAll => 'Enable all';

  @override
  String get aiEnableShown => 'Enable shown';

  @override
  String get aiDisableAll => 'Disable all';

  @override
  String get aiDisableShown => 'Disable shown';

  @override
  String get aiCollapseAll => 'Collapse all';

  @override
  String get aiExpandAll => 'Expand all';

  @override
  String get aiNoModelsYet =>
      'Add a provider credential first. Its models show up here once the provider answers.';

  @override
  String aiNoModelMatches(String query) {
    return 'No model matches \"$query\".';
  }

  @override
  String aiUnsavedChanges(int count) {
    return '$count unsaved changes';
  }

  @override
  String get aiDiscard => 'Discard';

  @override
  String get aiSaveChanges => 'Save changes';

  @override
  String get aiModelsSaved => 'Model availability saved.';

  @override
  String aiEnabledCount(int count, int total) {
    return '$count of $total enabled';
  }

  @override
  String get aiKindVision => 'Vision';

  @override
  String get aiKindEmbedding => 'Embedding';

  @override
  String get aiKindTranscription => 'Speech';

  @override
  String get aiAdminUsageDescription =>
      'Metadata only: who used which model and how many tokens, never what was sent.';

  @override
  String get aiUsageRequests => 'Requests';

  @override
  String get aiUsageTokens => 'Tokens';

  @override
  String get aiUsageErrors => 'Errors';

  @override
  String get aiUsageAccounts => 'Busiest accounts';

  @override
  String get aiUsageModels => 'Busiest models';

  @override
  String get aiUsageNone => 'No AI use this month yet.';

  @override
  String aiTokenCount(String count) {
    return '$count tokens';
  }

  @override
  String get aiAdminUserMenu => 'AI models and budget';

  @override
  String aiAdminUserTitle(String name) {
    return 'AI · $name';
  }

  @override
  String aiAdminUserSaved(String name) {
    return 'Saved AI settings for $name';
  }

  @override
  String get aiUserBudgetDefault => 'Server default';

  @override
  String get aiUserBudgetCustom => 'Custom';

  @override
  String aiUserBudgetDefaultValue(String value) {
    return 'Server default: $value';
  }

  @override
  String get aiTokensPerMonth => 'Tokens per month';

  @override
  String get aiExtraModels => 'Extra models';

  @override
  String aiExtraModelsIntro(String name) {
    return 'These models are switched off for everyone. Tick the ones $name may use anyway. Their use still counts toward this account\'s budget.';
  }

  @override
  String get aiExtraModelsEmpty =>
      'No models are switched off for everyone, so there is nothing extra to grant.';

  @override
  String get aiAdminTabProviders => 'Providers';

  @override
  String get aiAdminTabModels => 'Models';

  @override
  String get aiRoleRequestedUnavailable =>
      'Your choice isn’t available right now, so another model is used.';

  @override
  String get aiFeatureTags => 'Suggest tags';

  @override
  String get aiFeatureTagsDescription =>
      'Tags from a file’s content, like invoice or contract.';

  @override
  String get aiFeatureAutoApply =>
      'Apply high-confidence suggestions automatically';

  @override
  String get aiFeatureAutoApplyDescription =>
      'Otherwise every suggestion waits for you. Never creates folders. Each applied change can be undone.';

  @override
  String get aiUsageFeatures => 'By feature';

  @override
  String get aiErrorDisabled => 'AI features aren\'t turned on.';

  @override
  String get aiErrorNotOptedIn => 'Turn on AI features in Settings → AI first.';

  @override
  String get aiErrorBudget =>
      'This month’s AI budget is used up. It resets on the 1st.';

  @override
  String get aiErrorNoModel => 'No AI model is available right now.';

  @override
  String get aiErrorProvider =>
      'The AI service didn’t answer properly. Try again later.';

  @override
  String get aiErrorVault => 'Files in a vault are never sent to AI.';

  @override
  String get aiErrorExcluded => 'This folder is excluded from AI.';

  @override
  String get aiErrorUrlNotAllowed =>
      'This address isn’t allowed. Use one on the public internet.';

  @override
  String get aiFolderExclude => 'Exclude from AI';

  @override
  String get aiFolderInclude => 'Include in AI';

  @override
  String aiFolderExcluded(String name) {
    return '$name is excluded from AI.';
  }

  @override
  String aiFolderIncluded(String name) {
    return '$name is included in AI again.';
  }

  @override
  String get aiFolderExcludedTag => 'excluded from AI';

  @override
  String get aiReviewNav => 'Review';

  @override
  String get aiReviewTitle => 'Review';

  @override
  String get aiReviewSubtitle =>
      'AI suggestions wait here until you decide. Nothing changes before you accept, and everything accepted can be undone.';

  @override
  String get aiReviewTabNames => 'Names';

  @override
  String get aiReviewTabFolders => 'Folders';

  @override
  String get aiReviewTabTags => 'Tags';

  @override
  String aiAcceptHigh(int count) {
    return 'Accept all high-confidence ($count)';
  }

  @override
  String aiAcceptHighTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Accept $count high-confidence suggestions?',
      one: 'Accept 1 high-confidence suggestion?',
    );
    return '$_temp0';
  }

  @override
  String get aiAcceptHighBody =>
      'The high-confidence suggestions on this tab are applied at once. Moves into new folders always wait for you. You can undo them right after.';

  @override
  String aiAcceptHighFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suggestions couldn’t be applied; they stay in the list.',
      one: '1 suggestion couldn’t be applied; it stays in the list.',
    );
    return '$_temp0';
  }

  @override
  String aiAcceptedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suggestions accepted',
      one: '1 suggestion accepted',
    );
    return '$_temp0';
  }

  @override
  String aiAcceptedRename(String name) {
    return 'Renamed to “$name”';
  }

  @override
  String aiAcceptedMove(String folder) {
    return 'Moved to $folder';
  }

  @override
  String aiAcceptedTags(String name) {
    return 'Tags added to “$name”';
  }

  @override
  String get aiAccept => 'Accept';

  @override
  String get aiReject => 'Reject';

  @override
  String get aiEditName => 'Use another name';

  @override
  String get aiEditFolder => 'Move somewhere else';

  @override
  String get aiEditTags => 'Edit tags';

  @override
  String get aiTagsLabel => 'Tags, separated by commas';

  @override
  String get aiTierHigh => 'High';

  @override
  String get aiTierMedium => 'Medium';

  @override
  String get aiTierLow => 'Low';

  @override
  String aiConfidence(int percent) {
    return '$percent % confident';
  }

  @override
  String get aiSourceAi => 'AI';

  @override
  String get aiSourceRule => 'Rule';

  @override
  String aiSourceModel(String model) {
    return 'Suggested by $model';
  }

  @override
  String get aiSourceRuleHint =>
      'One of your sorting rules matched; no model was asked.';

  @override
  String get aiNewFolder => 'new folder';

  @override
  String aiCleanupBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count empty folders created by AI',
      one: '1 empty folder created by AI',
    );
    return '$_temp0';
  }

  @override
  String aiCleanupRecentBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count empty folders from the last 7 days',
      one: '1 empty folder from the last 7 days',
    );
    return '$_temp0';
  }

  @override
  String get aiCleanupRemove => 'Remove';

  @override
  String get aiCleanupRecentAction => 'Remove empty folders';

  @override
  String get aiCleanupTitle => 'Remove empty folders?';

  @override
  String get aiCleanupBodyAi =>
      'AI created these folders and they are empty now. They go to the trash.';

  @override
  String get aiCleanupBodyRecent =>
      'These empty folders at the top level were created in the last 7 days. Choose the ones to remove; they go to the trash.';

  @override
  String aiCleanupDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folders moved to the trash',
      one: '1 folder moved to the trash',
    );
    return '$_temp0';
  }

  @override
  String get aiFileTypesTitle => 'File types';

  @override
  String get aiFileTypesDescription =>
      'AI leaves files of the types you switch off alone: no names, tags, folders or summaries.';

  @override
  String get aiFileTypesChoose => 'Choose formats';

  @override
  String aiFileTypesSome(int on, int total) {
    return '$on of $total formats';
  }

  @override
  String get aiFileTypeImages => 'Images';

  @override
  String get aiFileTypeVideos => 'Videos';

  @override
  String get aiFileTypeDocuments => 'Documents';

  @override
  String get aiFileTypeSpreadsheets => 'Spreadsheets';

  @override
  String get aiFileTypePresentations => 'Presentations';

  @override
  String get aiFileTypeArchives => 'Archives';

  @override
  String get aiFileTypeAudio => 'Audio';

  @override
  String get aiFileTypeCode => 'Code';

  @override
  String get aiFileTypeOther => 'Other';

  @override
  String get aiFileTypeOtherDescription => 'Every format not listed above';

  @override
  String aiShowLow(int count) {
    return 'Show low-confidence ($count)';
  }

  @override
  String get aiHideLow => 'Hide low-confidence';

  @override
  String get aiLoadMore => 'Load more';

  @override
  String get aiReviewEmptyTitle => 'Nothing to review';

  @override
  String get aiReviewEmptyBody =>
      'New suggestions appear here. Ask for some from a file’s ⋯ menu, or with Organize this folder.';

  @override
  String get aiReviewOffTitle => 'AI is off for you';

  @override
  String get aiReviewOffBody =>
      'Turn on AI features in Settings › AI to get suggestions for names, folders and tags.';

  @override
  String get aiOpenSettings => 'Open settings';

  @override
  String get aiOpenReview => 'Open Review';

  @override
  String get aiSuggestionStale =>
      'The file changed since this was suggested, so the suggestion was removed.';

  @override
  String get aiSuggestionDecided =>
      'This suggestion was already decided elsewhere.';

  @override
  String aiUndoConflict(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes can’t be undone: the files changed since.',
      one: 'Can’t undo: the file changed since.',
    );
    return '$_temp0';
  }

  @override
  String aiRuleProposalTitle(String type, String issuer, String folder) {
    return 'Always move $type from $issuer to $folder?';
  }

  @override
  String aiRuleProposalBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'You accepted $count moves like this. A rule does it without asking AI.',
      one: 'You accepted 1 move like this.',
    );
    return '$_temp0';
  }

  @override
  String get aiCreateRule => 'Create rule';

  @override
  String get aiDismiss => 'Dismiss';

  @override
  String get aiRuleCreated => 'Rule created. Find it under Settings › AI.';

  @override
  String get aiSuggestionChip => 'AI suggestion';

  @override
  String get aiSuggestionChipHint => 'Show the AI suggestion';

  @override
  String get aiSuggestionTitle => 'AI suggestion';

  @override
  String get aiMenu => 'AI';

  @override
  String get aiSuggestName => 'Suggest a name';

  @override
  String get aiSuggestFolder => 'Suggest a folder';

  @override
  String get aiSuggestNames => 'Suggest names';

  @override
  String get aiSuggestFolders => 'Suggest folders';

  @override
  String get aiSuggestTags => 'Suggest tags';

  @override
  String get aiSummarize => 'Summarize';

  @override
  String aiRequested(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Asked AI about $count files. Suggestions appear in Review.',
      one: 'Asked AI for a suggestion. It appears in Review.',
    );
    return '$_temp0';
  }

  @override
  String aiNothingSuggested(String name) {
    return 'AI has no suggestion for “$name”.';
  }

  @override
  String get aiOrganizeFolder => 'Organize this folder…';

  @override
  String aiOrganizeTitle(String name) {
    return 'Organize “$name”';
  }

  @override
  String get aiOrganizeIntro =>
      'AI looks at every file in this folder and its subfolders and suggests what you pick. You decide each suggestion in Review.';

  @override
  String get aiOrganizeNames => 'Names for files with meaningless names';

  @override
  String get aiOrganizeFolders => 'A better folder for each file';

  @override
  String get aiOrganizeTags => 'Tags';

  @override
  String get aiOrganizeKindOff => 'Off in Settings › AI';

  @override
  String get aiOrganizeNote =>
      'Vaults and folders excluded from AI are skipped. Up to 5,000 files.';

  @override
  String get aiOrganizeStart => 'Start';

  @override
  String get aiOrganizeRunning => 'AI is looking at the files…';

  @override
  String get aiOrganizeDone => 'Done';

  @override
  String get aiOrganizeQueued => 'Waiting to start…';

  @override
  String aiOrganizeProgress(int done, int total) {
    return '$done of $total files';
  }

  @override
  String aiOrganizeSkipped(int skipped, int failed) {
    return '$skipped skipped, $failed failed';
  }

  @override
  String get aiOrganizePaused => 'The work is paused for now.';

  @override
  String aiOrganizeWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suggestions are waiting in Review.',
      one: '1 suggestion is waiting in Review.',
    );
    return '$_temp0';
  }

  @override
  String get aiOrganizeNothing => 'Nothing to suggest: these files look fine.';

  @override
  String get aiOrganizeBackground =>
      'You can close this; the work goes on and suggestions arrive in Review.';

  @override
  String get aiSummaryTitle => 'Summary';

  @override
  String get aiSummaryWorking => 'Summarizing…';

  @override
  String get aiSummaryRefresh => 'Summarize again';

  @override
  String aiSummaryBy(String model) {
    return 'Written by $model';
  }

  @override
  String get aiSummaryByAi => 'Written by AI';

  @override
  String get aiDetailsTitle => 'AI details';

  @override
  String get aiTagsTitle => 'Tags';

  @override
  String get aiFieldsTitle => 'Read from the file';

  @override
  String aiFieldsBy(String model) {
    return 'Read by $model';
  }

  @override
  String get aiFieldType => 'Type';

  @override
  String get aiFieldIssuer => 'From';

  @override
  String get aiFieldDate => 'Date';

  @override
  String get aiFieldSubject => 'Subject';

  @override
  String get aiFieldAmount => 'Amount';

  @override
  String get aiFieldCaption => 'Caption';

  @override
  String get aiDocTypeInvoice => 'Invoice';

  @override
  String get aiDocTypeReceipt => 'Receipt';

  @override
  String get aiDocTypeContract => 'Contract';

  @override
  String get aiDocTypePayslip => 'Payslip';

  @override
  String get aiDocTypeLetter => 'Letter';

  @override
  String get aiDocTypeStatement => 'Statement';

  @override
  String get aiDocTypeCertificate => 'Certificate';

  @override
  String get aiDocTypeManual => 'Manual';

  @override
  String get aiDocTypeReport => 'Report';

  @override
  String get aiDocTypeNotes => 'Notes';

  @override
  String get aiDocTypePresentation => 'Presentation';

  @override
  String get aiDocTypeSpreadsheet => 'Spreadsheet';

  @override
  String get aiDocTypeScreenshot => 'Screenshot';

  @override
  String get aiDocTypePhoto => 'Photo';

  @override
  String get aiDocTypeScan => 'Scan';

  @override
  String get aiDocTypeOther => 'Other';

  @override
  String get aiFeatureNewTags => 'Suggest new tags';

  @override
  String get aiFeatureNewTagsDescription =>
      'Otherwise AI only uses tags you already have.';

  @override
  String get aiFeatureNewFolders => 'Suggest new folders';

  @override
  String get aiFeatureNewFoldersDescription =>
      'Lets AI propose a folder that doesn’t exist yet when at least three files belong in it. It is created only when you accept.';

  @override
  String get aiReviewSettingsLabel => 'Suggestions to review';

  @override
  String aiReviewSettingsDescription(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suggestions are waiting.',
      one: '1 suggestion is waiting.',
      zero: 'Nothing waiting right now.',
    );
    return '$_temp0';
  }

  @override
  String get aiRulesTitle => 'Sorting rules';

  @override
  String get aiRulesDescription =>
      'Checked before any model: a file that matches every condition of a rule is suggested for its folder.';

  @override
  String get aiRulesEmpty =>
      'No rules yet. Review offers one after you accept a few similar moves.';

  @override
  String get aiRuleAdd => 'Add rule';

  @override
  String get aiRuleEdit => 'Edit rule';

  @override
  String get aiRuleName => 'Name';

  @override
  String get aiRuleWhen => 'When a file is';

  @override
  String get aiRuleAnyType => 'Any type';

  @override
  String get aiRuleExtension => 'Extension';

  @override
  String get aiRulePattern => 'Name pattern (* and ?)';

  @override
  String get aiRuleTarget => 'Move it to';

  @override
  String get aiRuleChooseFolder => 'Choose folder';

  @override
  String aiRuleSummary(String conditions, String folder) {
    return '$conditions → $folder';
  }

  @override
  String get aiRuleNeedsName => 'Give the rule a name.';

  @override
  String get aiRuleNeedsCondition => 'Set at least one condition.';

  @override
  String get aiRuleNeedsFolder => 'Choose the folder files go to.';

  @override
  String get aiRuleDeleteTitle => 'Delete rule?';

  @override
  String aiRuleDeleteBody(String name) {
    return '“$name” stops sorting files. Suggestions it already made stay.';
  }

  @override
  String get aiErrorFeatureOff =>
      'This AI feature is turned off in Settings › AI.';

  @override
  String get aiErrorNoContent => 'There is no text in this file to work with.';

  @override
  String get aiErrorTooManyFiles =>
      'That folder has too many files for one go. Pick a smaller folder.';

  @override
  String get aiErrorTargetNotAllowed =>
      'AI can’t put files there: it is a vault or excluded from AI.';

  @override
  String get aiErrorShareBoundary =>
      'That move would change who can see the file, so AI doesn’t make it.';

  @override
  String get aiErrorNotUndoable => 'This change can’t be undone.';

  @override
  String get photosNav => 'Photos';

  @override
  String get photosEmptyTitle => 'No photos yet';

  @override
  String get photosEmptyBody =>
      'Photos and videos you keep in NeoCloud show up here, newest first.';

  @override
  String get photosEmptyBackup => 'Back up this phone';

  @override
  String get photosEmptyOpenFiles => 'Go to Files';

  @override
  String get photosLoadFailed => 'Couldn’t load your photos.';

  @override
  String photosSorting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sorting $count new photos by date…',
      one: 'Sorting 1 new photo by date…',
    );
    return '$_temp0';
  }

  @override
  String get photosBackupOff => 'Backup is off';

  @override
  String get photosBackupTurnOn => 'Turn on';

  @override
  String get photosToday => 'Today';

  @override
  String get photosSortingSection => 'Sorting new photos…';

  @override
  String get photosUnknownDate => 'Unknown date';

  @override
  String get photosYesterday => 'Yesterday';

  @override
  String get photosZoomIn => 'Bigger photos';

  @override
  String get photosZoomOut => 'More photos at once';

  @override
  String get photosSelectGroup => 'Select all here';

  @override
  String get photosBlurOn => 'Blur photos';

  @override
  String get photosBlurOff => 'Show photos sharp';

  @override
  String get photosShareOne => 'Pick one photo to share a link to it.';

  @override
  String get photosPhotoUnavailable => 'This photo can’t be shown.';

  @override
  String get photosLocalOnPhone => 'On this phone';

  @override
  String get photosLocalBackUp => 'Back up to NeoCloud';

  @override
  String get photosLocalBackedUp => 'Backed up';

  @override
  String get photosLocalChecking => 'Checking…';

  @override
  String get photosLocalBackingUp => 'Backing up…';

  @override
  String get photosLocalSignIn => 'Connect to NeoCloud to back this up.';

  @override
  String get photosLocalBackupFailed => 'Couldn’t back this up. Try again.';

  @override
  String get aiMoreActions => 'More actions';

  @override
  String get aiAcceptAllTab => 'Accept all on this tab';

  @override
  String get aiRejectAllTab => 'Reject all on this tab';

  @override
  String aiAcceptAllTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Accept $count suggestions?',
      one: 'Accept 1 suggestion?',
    );
    return '$_temp0';
  }

  @override
  String get aiAcceptAllBody =>
      'Every suggestion on this tab is applied at once. You can undo them right after.';

  @override
  String aiRejectAllTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reject $count suggestions?',
      one: 'Reject 1 suggestion?',
    );
    return '$_temp0';
  }

  @override
  String get aiRejectAllBody =>
      'Every suggestion on this tab is dismissed. Your files stay as they are.';

  @override
  String aiRejectedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suggestions rejected',
      one: '1 suggestion rejected',
    );
    return '$_temp0';
  }

  @override
  String get duplicatesTab => 'Duplicates';

  @override
  String get duplicatesSubtitle =>
      'Copies of the same file and photos that look alike. Remove the extras to free up space.';

  @override
  String get duplicatesExactTitle => 'Identical copies';

  @override
  String duplicatesSimilarTitle(int percent) {
    return 'Similar photos · $percent % alike';
  }

  @override
  String duplicatesGroupSummary(int count, String size) {
    return '$count files · $size can be freed';
  }

  @override
  String get duplicatesKeep => 'Keep';

  @override
  String get duplicatesRemove => 'Remove';

  @override
  String get duplicatesToggleHint => 'Tap to switch between Keep and Remove';

  @override
  String duplicatesTrashGroup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Move $count to trash',
      one: 'Move 1 to trash',
    );
    return '$_temp0';
  }

  @override
  String get duplicatesNotDuplicates => 'Not duplicates';

  @override
  String duplicatesCleanUpAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Clean up all ($count files)',
      one: 'Clean up all (1 file)',
    );
    return '$_temp0';
  }

  @override
  String duplicatesCleanUpTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Move $count files to the trash?',
      one: 'Move 1 file to the trash?',
    );
    return '$_temp0';
  }

  @override
  String get duplicatesCleanUpBody =>
      'In every group the file marked Keep stays and the others go to the trash. You can undo this right after, or restore them from the trash later.';

  @override
  String get duplicatesEmptyTitle => 'No duplicates found';

  @override
  String get duplicatesEmptyBody =>
      'Copies of the same file and photos that look alike show up here.';

  @override
  String duplicatesChecking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Checking your photos… $count left',
      one: 'Checking your photos… 1 left',
    );
    return '$_temp0';
  }

  @override
  String duplicatesTrashFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files couldn’t be moved to the trash.',
      one: '1 file couldn’t be moved to the trash.',
    );
    return '$_temp0';
  }

  @override
  String get signingFieldText => 'Text';

  @override
  String get signingFieldSignature => 'Signature';

  @override
  String get signingFieldInitials => 'Initials';

  @override
  String get signingFieldDate => 'Date';

  @override
  String get signingFieldNumber => 'Number';

  @override
  String get signingFieldImage => 'Image';

  @override
  String get signingFieldCheckbox => 'Checkbox';

  @override
  String get signingFieldMultiple => 'Multiple choice';

  @override
  String get signingFieldRadio => 'Single choice';

  @override
  String get signingFieldSelect => 'Dropdown';

  @override
  String get signingFieldCells => 'Character boxes';

  @override
  String get signingFieldStamp => 'Stamp';

  @override
  String get signingFieldPhone => 'Phone number';

  @override
  String get signingFieldFile => 'File';

  @override
  String get signingFieldHeading => 'Heading';

  @override
  String get signingPrefFontSize => 'Font size';

  @override
  String get signingPrefAlign => 'Alignment';

  @override
  String get signingPrefAlignLeft => 'Left';

  @override
  String get signingPrefAlignCenter => 'Center';

  @override
  String get signingPrefAlignRight => 'Right';

  @override
  String get signingPrefPlaceholder => 'Hint text';

  @override
  String get signingPrefOptions => 'Choices';

  @override
  String get signingPrefMultiline => 'Allow several lines';

  @override
  String get signingPrefDateFormat => 'Date format';

  @override
  String get signingPrefDefaultToday => 'Default to today\'s date';

  @override
  String get signingPrefMin => 'Smallest value';

  @override
  String get signingPrefMax => 'Largest value';

  @override
  String get signingPrefDecimals => 'Decimal places';

  @override
  String get signingPrefCells => 'Number of boxes';

  @override
  String get signingIssueRequired => 'This is required.';

  @override
  String signingIssueTooLong(String limit) {
    return 'Please use at most $limit characters.';
  }

  @override
  String get signingIssueInvalidNumber => 'Please enter a number.';

  @override
  String signingIssueBelowMin(String limit) {
    return 'Please enter $limit or more.';
  }

  @override
  String signingIssueAboveMax(String limit) {
    return 'Please enter $limit or less.';
  }

  @override
  String signingIssueDecimals(String limit) {
    return 'Please use at most $limit decimal places.';
  }

  @override
  String get signingIssueInvalidDate => 'Please enter a real date.';

  @override
  String get signingIssueInvalidPhone => 'Please enter a valid phone number.';

  @override
  String signingIssueCells(String limit) {
    return 'Please fill all $limit boxes.';
  }

  @override
  String get signingIssueNotAnOption => 'Please pick one of the choices.';

  @override
  String signingOptionDefault(String number) {
    return 'Option $number';
  }

  @override
  String signingPartyDefaultName(String number) {
    return 'Party $number';
  }

  @override
  String get signingSignatureTitle => 'Add your signature';

  @override
  String get signingInitialsTitle => 'Add your initials';

  @override
  String get signingTabDraw => 'Draw';

  @override
  String get signingTabType => 'Type';

  @override
  String get signingTabUpload => 'Upload';

  @override
  String get signingPadHint => 'Sign here';

  @override
  String get signingPadUndo => 'Undo';

  @override
  String get signingPadClear => 'Clear';

  @override
  String get signingTypeHint => 'Type your name';

  @override
  String get signingTypePreview => 'Your name';

  @override
  String get signingUploadHint =>
      'Choose a picture of your signature, ideally dark ink on a plain background.';

  @override
  String get signingUploadChoose => 'Choose a picture';

  @override
  String get signingUploadChange => 'Choose another picture';

  @override
  String get signingUploadFailed =>
      'That picture couldn\'t be read. Try another one.';

  @override
  String get signingApply => 'Apply';

  @override
  String get signingUseForInitials => 'Use this for my initials too';

  @override
  String get signingPdfLoadFailed => 'The document couldn\'t be shown.';

  @override
  String get signingPrefFontType => 'Font style';

  @override
  String get signingPrefFontRegular => 'Regular';

  @override
  String get signingPrefFontBold => 'Bold';

  @override
  String get signingPrefColor => 'Text color';

  @override
  String get signingPrefBackground => 'Background color';

  @override
  String get signingPrefValign => 'Vertical alignment';

  @override
  String get signingPrefValignTop => 'Top';

  @override
  String get signingPrefValignMiddle => 'Middle';

  @override
  String get signingPrefValignBottom => 'Bottom';

  @override
  String get signingNav => 'Signing';

  @override
  String get signingPrepare => 'Prepare for signing…';

  @override
  String get signingPreparing => 'Preparing the document…';

  @override
  String get signingPrepareFailed => 'The document couldn\'t be prepared.';

  @override
  String get signingUnsupportedFile =>
      'This kind of file can\'t be signed. Use a document, a PDF or an image.';

  @override
  String get signingOfficeUnavailable =>
      'This document can\'t be converted here. Save the file as a PDF first.';

  @override
  String get signingFlattened =>
      'This PDF had form fields. They were merged into the page, so people can\'t type into them. Use \"Autodetect fields\" in the editor to add boxes at the same places.';

  @override
  String get signingSearchHint => 'Search documents';

  @override
  String get signingFilterAll => 'All';

  @override
  String get signingStatusDraft => 'Draft';

  @override
  String get signingStatusSent => 'Waiting';

  @override
  String get signingStatusInProgress => 'In progress';

  @override
  String get signingStatusFinalizing => 'Finishing';

  @override
  String get signingStatusCompleted => 'Completed';

  @override
  String get signingStatusDeclined => 'Declined';

  @override
  String get signingStatusExpired => 'Expired';

  @override
  String get signingStatusCanceled => 'Canceled';

  @override
  String get signingEmptyTitle => 'Nothing to sign yet';

  @override
  String get signingEmptyBody =>
      'Pick a PDF or an image from your files, place signature and text fields on it and send each person their own link. They don\'t need an account.';

  @override
  String get signingChooseFile => 'Choose a file';

  @override
  String get signingPickerTitle => 'Choose a file to sign';

  @override
  String get signingPickerEmpty => 'No PDF or image in this folder.';

  @override
  String get signingQuickAction => 'Sign it yourself…';

  @override
  String get signingQuickTitle => 'Sign yourself';

  @override
  String get signingQuickPickerTitle => 'Choose a file to sign yourself';

  @override
  String get signingQuickUpload => 'Upload a file here';

  @override
  String get signingQuickUploadHint =>
      'Saved in this folder; the signed copy goes next to it.';

  @override
  String get signingQuickUploading => 'Uploading…';

  @override
  String get signingQuickHint =>
      'Choose what to add, then tap the page where it goes. Drag a box to move it.';

  @override
  String get signingQuickName => 'Name';

  @override
  String get signingQuickYourName => 'Your name';

  @override
  String get signingQuickNameHint =>
      'Goes into name boxes and the audit trail.';

  @override
  String get signingQuickYourSignature => 'Your signature';

  @override
  String get signingQuickYourInitials => 'Your initials';

  @override
  String get signingQuickAdd => 'Add';

  @override
  String get signingQuickChange => 'Change';

  @override
  String get signingQuickFromProfile => 'From your signing profile';

  @override
  String get signingQuickOnlyNow => 'Only for this document';

  @override
  String get signingQuickDrawNew => 'Make a new one';

  @override
  String get signingQuickKeepTitle => 'Keep it for next time?';

  @override
  String get signingQuickKeepBody =>
      'It is saved encrypted in your signing profile and offered whenever you sign. You can remove it in Settings › Signing profile.';

  @override
  String get signingQuickKeep => 'Keep it';

  @override
  String get signingQuickDontKeep => 'Only this time';

  @override
  String signingQuickSavedTo(String file) {
    return 'The signed copy is saved as “$file” next to the original, with a digital seal and an audit trail.';
  }

  @override
  String get signingQuickConsent =>
      'By choosing “Sign and save” you agree to sign this document electronically.';

  @override
  String get signingQuickSubmit => 'Sign and save';

  @override
  String get signingQuickNothingPlaced =>
      'Place at least one box on the page first.';

  @override
  String get signingQuickNeedName => 'Enter your name.';

  @override
  String signingQuickTooMany(String count) {
    return 'Signing yourself takes at most $count boxes.';
  }

  @override
  String get signingQuickDone =>
      'Signed. The signed copy is being saved next to the original.';

  @override
  String get signingQuickFailed => 'The document couldn\'t be signed.';

  @override
  String get signingOpen => 'Open';

  @override
  String get signingDuplicate => 'Duplicate';

  @override
  String get signingDiscard => 'Discard draft';

  @override
  String get signingDiscardTitle => 'Discard this draft?';

  @override
  String get signingDiscardBody =>
      'The draft, its parties and fields are deleted. The original file stays in your folder.';

  @override
  String get signingDeleteDoc => 'Delete';

  @override
  String get signingCancelDoc => 'Cancel signing';

  @override
  String get signingCancelTitle => 'Cancel this document?';

  @override
  String get signingCancelBody =>
      'All links stop working. People who already signed keep nothing; you can duplicate the document to start again.';

  @override
  String get signingDeleteTitle => 'Delete this document?';

  @override
  String get signingDeleteBody =>
      'The document and its history are removed. A signed file in your folder stays.';

  @override
  String get signingKeep => 'Keep it';

  @override
  String signingProgressCount(String done, String total) {
    return '$done of $total signed';
  }

  @override
  String signingUpdatedAt(String time) {
    return 'Updated $time';
  }

  @override
  String get signingLoadFailed => 'The documents couldn\'t be loaded.';

  @override
  String get signingRetry => 'Try again';

  @override
  String get signingSaved => 'Saved';

  @override
  String get signingSaving => 'Saving…';

  @override
  String get signingUnsaved => 'Unsaved changes';

  @override
  String get signingSaveFailed => 'Couldn\'t save. Trying again…';

  @override
  String get signingSend => 'Send';

  @override
  String get signingTitleHint => 'Document title';

  @override
  String get signingLeaveTitle => 'Leave with unsaved changes?';

  @override
  String get signingLeaveBody => 'Your latest changes haven\'t been saved yet.';

  @override
  String get signingLeave => 'Leave';

  @override
  String get signingStay => 'Stay';

  @override
  String get signingParties => 'Parties';

  @override
  String get signingAddParty => 'Add a party';

  @override
  String get signingRenameParty => 'Rename';

  @override
  String get signingDeleteParty => 'Remove';

  @override
  String signingDeletePartyTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get signingDeletePartyBody =>
      'The fields of this party are removed too.';

  @override
  String get signingPartyName => 'Name';

  @override
  String get signingPartyEmail => 'Email (optional)';

  @override
  String get signingFields => 'Fields';

  @override
  String get signingAutodetect => 'Autodetect fields';

  @override
  String get signingRotateLeft => 'Rotate page left';

  @override
  String get signingRotateRight => 'Rotate page right';

  @override
  String get signingRotateAll => 'Rotate all pages';

  @override
  String get signingRotateAllLeft => 'Rotate all pages left';

  @override
  String get signingRotateAllRight => 'Rotate all pages right';

  @override
  String get signingRotateAllHalf => 'Turn all pages upside down';

  @override
  String get signingRotateFailed => 'The pages couldn\'t be rotated.';

  @override
  String get signingEventPagesRotated => 'Pages rotated';

  @override
  String get signingPlaceHint =>
      'Drag a field onto the page, or tap one and then tap the page.';

  @override
  String signingPlaceArmed(String type) {
    return 'Tap the page to place: $type';
  }

  @override
  String get signingPages => 'Pages';

  @override
  String get signingZoomIn => 'Zoom in';

  @override
  String get signingZoomOut => 'Zoom out';

  @override
  String get signingZoomFit => 'Fit to width';

  @override
  String get signingUndo => 'Undo';

  @override
  String get signingRedo => 'Redo';

  @override
  String get signingDuplicateField => 'Duplicate field';

  @override
  String get signingDeleteField => 'Delete field';

  @override
  String get signingFieldSettings => 'Field settings';

  @override
  String get signingNoSelection => 'Select a field to change its settings.';

  @override
  String get signingFieldLabel => 'Label';

  @override
  String get signingRequired => 'Required';

  @override
  String get signingReadonly => 'Filled in by you, read-only';

  @override
  String get signingDefaultValue => 'Default value';

  @override
  String get signingFieldParty => 'Belongs to';

  @override
  String get signingAddChoice => 'Add a choice';

  @override
  String signingChoiceLabel(String number) {
    return 'Choice $number';
  }

  @override
  String get signingRemoveChoice => 'Remove choice';

  @override
  String get signingProblemOptions => 'Add at least one choice.';

  @override
  String get signingProblemOptionsUnique =>
      'Every choice must be different and not empty.';

  @override
  String get signingProblemRange => 'The smallest value is above the largest.';

  @override
  String get signingProblemLength =>
      'The shortest length is above the longest.';

  @override
  String get signingProblemSelect => 'The fewest choices are above the most.';

  @override
  String get signingProblemFontSize => 'Font size is from 6 to 72.';

  @override
  String get signingProblemCells => 'Use 1 to 50 boxes.';

  @override
  String get signingProblemDefault =>
      'The default value doesn\'t fit these settings.';

  @override
  String get signingProblemsBlock =>
      'Some fields need attention first. They are marked in the list.';

  @override
  String get signingLockedTitle => 'This document is locked';

  @override
  String get signingLockedBody =>
      'Someone already opened a link, so fields and parties can\'t change anymore. Duplicate it to make a new version.';

  @override
  String get signingDuplicateAsNew => 'Duplicate as new';

  @override
  String get signingConflict =>
      'This document can\'t be edited anymore. Reload it to see what changed.';

  @override
  String get signingReload => 'Reload';

  @override
  String get signingSendTitle => 'Recipients';

  @override
  String get signingSendIntro =>
      'Check who signs and how. Each person gets their own link.';

  @override
  String get signingOrderLabel => 'Signing order';

  @override
  String get signingOrderPreserved => 'One after another';

  @override
  String get signingOrderRandom => 'Any order';

  @override
  String get signingExpiry => 'Links valid until';

  @override
  String get signingNoExpiry => 'No expiry';

  @override
  String get signingLanguage => 'Language of the signing page';

  @override
  String get signingNameRequired => 'Please enter a name.';

  @override
  String get signingEmailInvalid => 'That email address doesn\'t look right.';

  @override
  String signingPartyNoFields(String name) {
    return '$name has nothing to fill in yet. Add a field for them first.';
  }

  @override
  String signingPartyNoRequired(String name) {
    return '$name has no required fields, so they could finish without doing anything.';
  }

  @override
  String get signingSendAnyway => 'Send anyway';

  @override
  String get signingSendFailed => 'The document couldn\'t be sent.';

  @override
  String get signingLinksTitle => 'Links are ready';

  @override
  String get signingLinksWarning =>
      'These links are shown only now. If you lose one, make a new link for that person; the old one stops working then.';

  @override
  String get signingCopyLink => 'Copy link';

  @override
  String get signingLinkCopied => 'Link copied';

  @override
  String get signingShowQr => 'QR code';

  @override
  String get signingDone => 'Done';

  @override
  String get signingTimeline => 'Activity';

  @override
  String get signingEventCreated => 'Document created';

  @override
  String get signingEventUpdated => 'Fields changed after sending';

  @override
  String get signingEventSent => 'Sent for signing';

  @override
  String signingEventLinkRegenerated(String party) {
    return 'New link for $party';
  }

  @override
  String signingEventRevoked(String party) {
    return 'Link of $party turned off';
  }

  @override
  String signingEventOpened(String party) {
    return '$party opened the document';
  }

  @override
  String signingEventConsented(String party) {
    return '$party agreed to sign electronically';
  }

  @override
  String signingEventPartyCompleted(String party) {
    return '$party signed';
  }

  @override
  String signingEventPartyDeclined(String party) {
    return '$party declined';
  }

  @override
  String get signingEventCompleted => 'Everyone signed';

  @override
  String get signingEventFinalized => 'Signed file created';

  @override
  String get signingEventCanceled => 'Document canceled';

  @override
  String get signingEventExpired => 'Document expired';

  @override
  String get signingEventFinalDownloaded => 'Signed file downloaded';

  @override
  String get signingEventOther => 'Something happened';

  @override
  String get signingPartyPending => 'Hasn\'t opened it yet';

  @override
  String get signingPartyWaiting => 'Waiting for their turn';

  @override
  String get signingPartyOpened => 'Opened';

  @override
  String get signingPartyCompleted => 'Signed';

  @override
  String get signingPartyDeclined => 'Declined';

  @override
  String signingDeclineReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get signingRegenerate => 'New link';

  @override
  String get signingRegenerateTitle => 'Make a new link?';

  @override
  String get signingRegenerateBody =>
      'The old link stops working right away. The new one is shown once.';

  @override
  String get signingRevoke => 'Turn link off';

  @override
  String get signingRevokeTitle => 'Turn this link off?';

  @override
  String get signingRevokeBody =>
      'The person can\'t open the document anymore until you make a new link.';

  @override
  String signingNewLinkTitle(String name) {
    return 'New link for $name';
  }

  @override
  String get signingNoLink => 'No active link';

  @override
  String signingLinkHint(String hint) {
    return 'Link ending in $hint';
  }

  @override
  String get signingAuditDownload => 'Download audit (JSON)';

  @override
  String get signingAuditSaved => 'Audit saved';

  @override
  String get signingVerify => 'Verify audit trail';

  @override
  String signingChainOk(String count) {
    return 'The audit trail is intact ($count entries).';
  }

  @override
  String signingChainBroken(String id) {
    return 'The audit trail doesn\'t check out (entry $id).';
  }

  @override
  String get signingOpenSigned => 'Open signed file';

  @override
  String get signingDownloadSigned => 'Download signed PDF';

  @override
  String get signingFinalizing => 'Creating the signed file…';

  @override
  String get signingFinalizeFailed =>
      'The signed file isn\'t ready yet. NeoCloud keeps trying.';

  @override
  String get signingRetryNow => 'Try now';

  @override
  String get signingPreview => 'Preview';

  @override
  String signingExpiresOn(String date) {
    return 'Expires $date';
  }

  @override
  String get signingSignedBadge => 'Signed';

  @override
  String get signingPrefMinLength => 'Shortest length';

  @override
  String get signingPrefMaxLength => 'Longest length';

  @override
  String get signingPrefTextFormat => 'Allowed text';

  @override
  String get signingPrefFormatAny => 'Any text';

  @override
  String get signingPrefFormatEmail => 'Email address';

  @override
  String get signingPrefNumberFormat => 'Number format';

  @override
  String get signingPrefFormatPlain => 'Plain';

  @override
  String get signingPrefFormatComma => '1,234.56';

  @override
  String get signingPrefFormatDot => '1.234,56';

  @override
  String get signingPrefFormatSpace => '1 234,56';

  @override
  String get signingPrefFormatUsd => 'US dollars';

  @override
  String get signingPrefFormatEur => 'Euros';

  @override
  String get signingPrefFormatGbp => 'Pounds';

  @override
  String get signingPrefCharset => 'Allowed characters';

  @override
  String get signingPrefCharsAny => 'Any';

  @override
  String get signingPrefCharsDigits => 'Digits';

  @override
  String get signingPrefCharsLetters => 'Letters';

  @override
  String get signingPrefMinSelect => 'Fewest choices';

  @override
  String get signingPrefMaxSelect => 'Most choices';

  @override
  String get signingFinish => 'Back to the list';

  @override
  String get signingSourceGone =>
      'The original file is gone, but the document still works.';

  @override
  String get signingSubtitle =>
      'Documents you send out for signature, and how far each one is.';

  @override
  String get signingLoadMore => 'Load more';

  @override
  String get signingNoResults => 'No documents match.';

  @override
  String get signingPublicLanguage => 'Language';

  @override
  String get signingPublicMore => 'More options';

  @override
  String get signingPublicDecline => 'Decline to sign';

  @override
  String get signingPublicDeclineTitle => 'Decline to sign?';

  @override
  String get signingPublicDeclineBody =>
      'The sender will be told that you didn\'t sign. Nobody can sign this document afterwards.';

  @override
  String get signingPublicDeclineReason => 'Reason (optional)';

  @override
  String get signingPublicDeclineConfirm => 'Decline';

  @override
  String get signingPublicInvalidTitle => 'This link isn\'t valid anymore';

  @override
  String get signingPublicInvalidBody =>
      'It may have been replaced or switched off. Ask the sender for a new link.';

  @override
  String get signingPublicRateTitle => 'Too many requests';

  @override
  String get signingPublicRateBody => 'Please wait a moment and try again.';

  @override
  String get signingPublicInProgressTitle => 'Someone else is signing';

  @override
  String get signingPublicInProgressBody =>
      'Someone else is currently signing this document. Please try again in a few minutes.';

  @override
  String get signingPublicAlreadySignedTitle => 'Already signed';

  @override
  String get signingPublicAlreadySignedBody =>
      'Someone else has already completed signing with this link.';

  @override
  String get signingPublicOfflineTitle => 'Can\'t reach the server';

  @override
  String get signingPublicOfflineBody => 'Check your connection and try again.';

  @override
  String get signingPublicServerTitle => 'Something went wrong';

  @override
  String get signingPublicServerBody =>
      'This page couldn\'t be loaded. Please try again in a moment.';

  @override
  String get signingPublicWaitingTitle => 'It\'s not your turn yet';

  @override
  String signingPublicWaitingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more people have to sign first',
      one: '1 more person has to sign first',
    );
    return '$_temp0. You can keep this page open, it updates by itself.';
  }

  @override
  String get signingPublicCheckNow => 'Check now';

  @override
  String get signingPublicToday => 'Today';

  @override
  String get signingSavedTitle => 'Saved on this device';

  @override
  String get signingSavedUse => 'Use this one';

  @override
  String get signingSavedRemove => 'Remove';

  @override
  String get signingSavedRemoveAll => 'Remove all';

  @override
  String get signingSaveOnDevice => 'Save on this device';

  @override
  String get signingSaveOnDeviceNote =>
      'It stays on this device only. Nobody else can see it.';

  @override
  String get signingDownloadWithCertificate => 'Download with signature pages';

  @override
  String get signingDownloadWithoutCertificate =>
      'Download without signature pages';

  @override
  String get signingDownloadMore => 'More download options';

  @override
  String get signingPublicPartDoneTitle => 'You\'ve signed this document';

  @override
  String signingPublicPartDoneBody(int done, int total) {
    return 'Thanks! $done of $total have signed. Once everyone has signed, you can download the signed copy here.';
  }

  @override
  String get signingPublicAllDoneTitle => 'Document completed';

  @override
  String get signingPublicAllDoneBody =>
      'Everyone has signed. Download your copy of the signed document.';

  @override
  String get signingPublicPreparing =>
      'Everyone has signed. The signed copy is being prepared, this usually takes a few seconds.';

  @override
  String get signingPublicDownload => 'Download signed document';

  @override
  String get signingPublicDownloadFailed =>
      'The download didn\'t work. Please try again.';

  @override
  String get signingPublicClosedNote => 'You can close this page now.';

  @override
  String get signingPublicDeclinedTitle => 'This document was declined';

  @override
  String get signingPublicDeclinedBody =>
      'Someone declined to sign, so it can no longer be signed. Ask the sender if you need a new one.';

  @override
  String get signingPublicExpiredTitle => 'This request has expired';

  @override
  String get signingPublicExpiredBody =>
      'The time to sign has run out. Ask the sender for a new link.';

  @override
  String get signingPublicCanceledTitle => 'The sender canceled this request';

  @override
  String get signingPublicCanceledBody =>
      'There\'s nothing to sign here anymore. Ask the sender if you think this is a mistake.';

  @override
  String get signingPublicLockedTitle =>
      'This document can\'t be signed right now';

  @override
  String get signingPublicLockedBody =>
      'Please try again later or ask the sender.';

  @override
  String signingPublicIntroTitle(String title) {
    return 'Sign “$title”';
  }

  @override
  String get signingPublicIntroLead =>
      'Read the document, fill in your fields and sign. It only takes a few minutes.';

  @override
  String signingPublicFieldCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fields to fill in',
      one: '1 field to fill in',
    );
    return '$_temp0';
  }

  @override
  String signingPublicExpires(String date) {
    return 'Open until $date';
  }

  @override
  String get signingPublicConsentTitle => 'Sign electronically';

  @override
  String get signingPublicConsentCheck =>
      'I agree to sign this document electronically.';

  @override
  String get signingPublicNameLabel => 'Your full name';

  @override
  String get signingPublicNameRequired => 'Please enter your full name.';

  @override
  String get signingPublicConsentRequired => 'Please agree to continue.';

  @override
  String signingPublicProgress(int current, int total) {
    return '$current of $total';
  }

  @override
  String signingPublicProgressLabel(int current, int total, String name) {
    return 'Field $current of $total: $name';
  }

  @override
  String get signingPublicNext => 'Next';

  @override
  String get signingPublicBack => 'Back';

  @override
  String get signingPublicSkip => 'Skip';

  @override
  String get signingPublicReviewAction => 'Review';

  @override
  String get signingPublicRequired => 'Required';

  @override
  String get signingPublicOptional => 'Optional';

  @override
  String get signingPublicAllFields => 'All fields';

  @override
  String get signingPublicStateDone => 'Done';

  @override
  String get signingPublicStateOpen => 'To do';

  @override
  String get signingPublicStateEmpty => 'Empty';

  @override
  String get signingPublicTypeHere => 'Type here';

  @override
  String get signingPublicPickDate => 'Pick a date';

  @override
  String signingPublicDateFormat(String format) {
    return 'Format: $format';
  }

  @override
  String signingPublicCellsHint(int count) {
    return '$count characters';
  }

  @override
  String get signingPublicChoose => 'Choose…';

  @override
  String get signingPublicAddSignature => 'Add your signature';

  @override
  String get signingPublicAddInitials => 'Add your initials';

  @override
  String get signingPublicChange => 'Change';

  @override
  String get signingPublicRemove => 'Remove';

  @override
  String get signingPublicChoosePicture => 'Choose a picture';

  @override
  String get signingPublicChooseFile => 'Choose a file';

  @override
  String get signingPublicReplaceFile => 'Choose another';

  @override
  String get signingPublicPickFailed =>
      'That couldn\'t be read. Please try another one.';

  @override
  String signingPublicTooLarge(String size) {
    return 'That file is too large. Please choose one up to $size.';
  }

  @override
  String get signingPublicUploaded => 'Added';

  @override
  String get signingPublicSaving => 'Saving…';

  @override
  String get signingPublicSavedAll => 'All entries saved';

  @override
  String get signingPublicOfflineBanner =>
      'No connection. Your entries are kept and will be saved as soon as you\'re back online.';

  @override
  String get signingPublicRetryNow => 'Try now';

  @override
  String get signingPublicReviewTitle => 'Review your entries';

  @override
  String get signingPublicReviewLead =>
      'Check everything before you finish. You can\'t change your entries afterwards.';

  @override
  String signingPublicMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count required fields are missing',
      one: '1 required field is missing',
    );
    return '$_temp0';
  }

  @override
  String get signingPublicFinish => 'Finish';

  @override
  String get signingPublicFinishing => 'Finishing…';

  @override
  String get signingPublicEdit => 'Edit';

  @override
  String get signingPublicFinishFailed => 'Couldn\'t finish. Please try again.';

  @override
  String get signingPublicFinishOffline =>
      'Couldn\'t save your entries because there is no connection. They are kept, try again when you\'re online.';

  @override
  String get signingPublicChanged =>
      'This document changed in the meantime. We reloaded it.';

  @override
  String get signingPublicLeaveTitle => 'Leave this page?';

  @override
  String get signingPublicLeaveBody =>
      'Some entries haven\'t been saved yet. If you leave now, they are lost.';

  @override
  String get signingPublicLeave => 'Leave';

  @override
  String get signingPublicStay => 'Stay';

  @override
  String signingPublicDocumentPage(int number) {
    return 'Page $number';
  }

  @override
  String get signingPublicNoFields =>
      'There is nothing to fill in for you. Review and finish.';

  @override
  String get signingPublicLoadingDocument => 'Loading the document…';

  @override
  String get signingPublicSignatureSaved => 'Signature added';

  @override
  String get signingProblemPrefRange =>
      'One of the settings is outside its allowed range.';

  @override
  String get signingPaletteHint =>
      'Drag onto the page, or tap and then tap the page';

  @override
  String get signingPartyEditTitle => 'Edit party';

  @override
  String get signingColorNone => 'Default';

  @override
  String get signingSave => 'Save';

  @override
  String get signingTabSettings => 'Settings';

  @override
  String get emailResetTitle => 'Reset password';

  @override
  String get emailResetBody =>
      'Enter your username or account email. NeoCloud will send a reset link if it can match the account.';

  @override
  String get emailSendLink => 'Send link';

  @override
  String get emailResetLinkSent =>
      'If that account has a confirmed email, NeoCloud will send a password reset link.';

  @override
  String emailCheckInbox(String email) {
    return 'We sent a confirmation link to $email. Confirm your address, then sign in.';
  }

  @override
  String get emailCheckInboxNoAddress =>
      'Check your email to confirm your NeoCloud account before signing in.';

  @override
  String get emailResendConfirmation => 'Resend confirmation email';

  @override
  String get emailConfirmationResent =>
      'If that account is waiting for confirmation, we sent a new link.';

  @override
  String get emailNotConfirmedError =>
      'Confirm your email address before signing in. We sent you a link when you registered.';

  @override
  String get emailSendFailedError =>
      'We couldn\'t send the confirmation email. Please try again later.';

  @override
  String get emailVerifiedLabel => 'Verified';

  @override
  String get emailUnverifiedLabel => 'Not confirmed';

  @override
  String emailCurrent(String email) {
    return 'Current email: $email';
  }

  @override
  String get emailNone => 'No email address yet.';

  @override
  String get emailSave => 'Save email';

  @override
  String get emailSaved => 'Email saved.';

  @override
  String emailPending(String email) {
    return 'We sent a confirmation link to $email. Your current address stays in use until you confirm.';
  }

  @override
  String get emailConfirmationSent => 'Confirmation email sent.';

  @override
  String get emailAdminTitle => 'Email';

  @override
  String get emailAdminDescription =>
      'The mail account NeoCloud sends sign-up confirmations, password resets and account alerts from.';

  @override
  String get emailReady => 'Ready';

  @override
  String get emailNotConfigured => 'Not configured';

  @override
  String get emailSendWith => 'Send with';

  @override
  String get emailSendWithSmtp => 'SMTP server (below)';

  @override
  String get emailSendWithMailboxHelper =>
      'Mail is sent from this NeoRouter mailbox, so no SMTP server is needed.';

  @override
  String get emailNeoRouterMailboxHint =>
      'To use a NeoRouter mailbox, allow this app to send from it in NeoRouter under API keys → Email access.';

  @override
  String get emailNeoRouterOff =>
      'Email is turned off in NeoRouter. Turn it on there under Extensions, or send with an SMTP server.';

  @override
  String get emailOffInNeoRouter => 'Off in NeoRouter';

  @override
  String get emailNeoRouterConnection => 'NeoRouter connection';

  @override
  String emailMissingNote(String fields) {
    return 'Account email is off until these are set: $fields.';
  }

  @override
  String get emailSenderAddress => 'Sender address';

  @override
  String get emailSenderHint => 'NeoCloud <no-reply@example.com>';

  @override
  String get emailSmtpHost => 'SMTP host';

  @override
  String get emailSmtpPort => 'SMTP port';

  @override
  String get emailSmtpUser => 'SMTP username';

  @override
  String get emailSmtpPassword => 'SMTP password';

  @override
  String get emailReplyTo => 'Reply-To address';

  @override
  String get emailBrandName => 'Brand name';

  @override
  String get emailPublicUrl => 'Public URL override';

  @override
  String get emailPublicUrlHelper =>
      'For links in emails. Blank uses the server public URL.';

  @override
  String get emailSupportUrl => 'Support URL';

  @override
  String get emailLinkLifetime => 'Link lifetime (hours)';

  @override
  String get emailLinkLifetimeHelper =>
      'How long confirmation links stay valid.';

  @override
  String get emailValueStored => 'A value is stored.';

  @override
  String get emailNothingStored => 'Nothing stored yet.';

  @override
  String get emailLeaveBlank => 'Leave blank to keep the stored value';

  @override
  String get emailImplicitTls => 'Implicit TLS';

  @override
  String get emailImplicitTlsHelper =>
      'Use TLS from the start of the connection, usually on port 465.';

  @override
  String get emailRequireStarttls => 'Require STARTTLS';

  @override
  String get emailRequireStarttlsHelper =>
      'Refuse to send unless the connection upgrades to TLS.';

  @override
  String get emailRejectInvalidTls => 'Reject invalid TLS certificates';

  @override
  String get emailRejectInvalidTlsHelper =>
      'Turn off only for a mail server with a self-signed certificate.';

  @override
  String get emailConfirmSignups => 'Confirm new sign-ups';

  @override
  String get emailConfirmSignupsHelper =>
      'New accounts confirm their email address before signing in.';

  @override
  String get emailConfirmChanges => 'Confirm email changes';

  @override
  String get emailConfirmChangesHelper =>
      'A changed email address is confirmed before it is used.';

  @override
  String get emailNotifyLogin => 'New sign-in alerts';

  @override
  String get emailNotifyLoginHelper =>
      'Email account owners about sign-ins from a new device.';

  @override
  String get emailNotifyChanges => 'Account change alerts';

  @override
  String get emailNotifyChangesHelper =>
      'Email account owners when their account details change.';

  @override
  String get emailSaveSettings => 'Save email settings';

  @override
  String get emailSettingsSaved => 'Email settings saved.';

  @override
  String get emailRemovePassword => 'Remove SMTP password';

  @override
  String get emailRemovePasswordTitle => 'Remove the SMTP password?';

  @override
  String get emailRemovePasswordBody =>
      'Mail servers that need a password will refuse to send until a new one is saved. Other changes in this form are saved too.';

  @override
  String get emailRemove => 'Remove';

  @override
  String get emailPasswordRemoved => 'SMTP password removed.';

  @override
  String get emailPortInvalid =>
      'SMTP port must be a whole number from 1 to 65535.';

  @override
  String get emailLifetimeInvalid =>
      'Link lifetime must be from 1 to 8760 hours.';

  @override
  String emailUrlInvalid(String field) {
    return '$field must be an http or https address.';
  }

  @override
  String get emailTestTitle => 'Send a test email';

  @override
  String get emailTestHelper =>
      'Uses the saved settings. Save your changes first.';

  @override
  String get emailTestTo => 'Send to';

  @override
  String get emailTestSend => 'Send test email';

  @override
  String emailTestSent(String to) {
    return 'Test email sent to $to.';
  }

  @override
  String get emailTestSentGeneric => 'Test email sent.';

  @override
  String get emailTestNeedsAddress => 'Enter an address to send the test to.';

  @override
  String get emailUnverified => 'Email unverified';

  @override
  String get emailMarkVerified => 'Mark email as verified';

  @override
  String emailMarkedVerified(String user) {
    return '$user\'s email is marked as verified.';
  }

  @override
  String get signingTabMine => 'My documents';

  @override
  String get signingTabTodo => 'To sign';

  @override
  String get signingTabDone => 'Signed by me';

  @override
  String get signingInboxEmptyTodoTitle => 'Nothing to sign right now';

  @override
  String get signingInboxEmptyTodoBody =>
      'When someone asks you to sign a document, it shows up here. This works for requests sent to your confirmed email address.';

  @override
  String get signingInboxEmptyDoneTitle => 'Nothing signed yet';

  @override
  String get signingInboxEmptyDoneBody =>
      'Documents you sign with this account appear here.';

  @override
  String signingInboxFrom(String name) {
    return 'From $name';
  }

  @override
  String get signingInboxReady => 'Ready to sign';

  @override
  String get signingInboxWaiting => 'Waiting for others';

  @override
  String get signingInboxOpen => 'Open';

  @override
  String signingInboxSignedOn(String date) {
    return 'Signed $date';
  }

  @override
  String get signingInboxOpenSaved => 'Open saved copy';

  @override
  String get signingInboxOpenFailed =>
      'Couldn\'t open this request. Please try again.';

  @override
  String get signingMailInvitationHint => 'The invitation goes to this address';

  @override
  String get signingMailSend => 'Send invitation emails';

  @override
  String get signingMailSendHint =>
      'Everyone with an email address gets their link by mail.';

  @override
  String get signingMailSendNoAddress =>
      'Add an email address above to send the invitation by mail.';

  @override
  String get signingMailMessage => 'Personal message (optional)';

  @override
  String get signingMailMessageHint => 'Shown in the invitation email';

  @override
  String get signingMailReminders => 'Remind automatically';

  @override
  String get signingMailRemindOff => 'Off';

  @override
  String signingMailRemindEvery(int days) {
    return 'Every $days days';
  }

  @override
  String get signingThisIsMe => 'This is me';

  @override
  String get signingThisIsMeOn => 'This is you';

  @override
  String get signingAddMe => 'Add me as a party';

  @override
  String get signingSignNow => 'Sign yourself now';

  @override
  String get signingSignNowFailed =>
      'Couldn\'t open your signing page. You can try again from the progress page.';

  @override
  String get signingMailSentTitle => 'Invitations are on their way';

  @override
  String signingMailSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invitation emails are on their way',
      one: '1 invitation email is on its way',
    );
    return '$_temp0';
  }

  @override
  String get signingMailSomeFailed =>
      'Some emails couldn\'t be sent. Copy their link below and share it yourself.';

  @override
  String get signingDeliverySent => 'Email sent';

  @override
  String get signingDeliveryQueued => 'Sending…';

  @override
  String get signingDeliveryFailed => 'Email failed';

  @override
  String get signingDeliveryNoEmail => 'No email address';

  @override
  String get signingDeliverySkipped => 'Not emailed';

  @override
  String get signingDeliveryFailedHelp =>
      'The invitation could not be sent. Copy the link instead.';

  @override
  String signingDeliveryLastSent(String date) {
    return 'Last sent $date';
  }

  @override
  String signingRemindersSent(int count) {
    return 'Reminders sent: $count';
  }

  @override
  String signingNextReminder(String date) {
    return 'Next automatic reminder $date';
  }

  @override
  String signingAutoRemind(int days) {
    return 'Automatic reminders every $days days';
  }

  @override
  String get signingRemindSend => 'Send reminder';

  @override
  String signingRemindSent(String name) {
    return 'Reminder sent to $name';
  }

  @override
  String signingRemindWait(String time) {
    return 'Next reminder in $time';
  }

  @override
  String signingRemindNotActive(String name) {
    return '$name can\'t sign right now, so there is nothing to remind.';
  }

  @override
  String signingRemindNoEmail(String name) {
    return 'There is no email address for $name.';
  }

  @override
  String get signingRemindNotConfigured =>
      'This server can\'t send email right now.';

  @override
  String get signingRemindFailed =>
      'The reminder couldn\'t be sent. Please try again later.';

  @override
  String get signingRemindOffline =>
      'No connection. The reminder wasn\'t sent.';

  @override
  String get signingRemindAll => 'Remind everyone who hasn\'t signed';

  @override
  String signingRemindAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reminders sent.',
      one: '1 reminder sent.',
      zero: 'No reminders sent.',
    );
    return '$_temp0';
  }

  @override
  String signingRemindAllSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people could not be reminded yet.',
      one: '1 person could not be reminded yet.',
    );
    return '$_temp0';
  }

  @override
  String signingMailFailedBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mail delivery failed for $count parties',
      one: 'Mail delivery failed for 1 party',
    );
    return '$_temp0';
  }

  @override
  String get signingMailResend => 'Send again';

  @override
  String get signingMailResent => 'The invitation was sent again.';

  @override
  String signingMailCopies(String emails) {
    return 'Completed. Copies were emailed to $emails.';
  }

  @override
  String signingClaimTitle(String name) {
    return 'You\'re signed in as $name';
  }

  @override
  String get signingClaimBody => 'Use your saved details to sign faster.';

  @override
  String get signingClaimUse => 'Use my details';

  @override
  String get signingClaimSkip => 'Not now';

  @override
  String get signingClaimFailed =>
      'Your saved details couldn\'t be loaded. You can fill in the form by hand.';

  @override
  String signingClaimFilled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count fields filled in from your profile. You can still change them.',
      one: '1 field filled in from your profile. You can still change it.',
    );
    return '$_temp0';
  }

  @override
  String get signingClaimNothing =>
      'There was nothing to fill in yet. Add details in Settings under Signing profile.';

  @override
  String get signingSignInHint =>
      'Have an account? Sign in to fill this in faster';

  @override
  String get signingFromProfile => 'From your profile';

  @override
  String get signingReviewFromProfile =>
      'Everything is filled in. Review and finish.';

  @override
  String get signingSavedCopy =>
      'A copy was saved to Signed documents in your cloud.';

  @override
  String get signingSavedCopyOpen => 'Open';

  @override
  String get signingOpenNeoCloud => 'Open NeoCloud';

  @override
  String get signingProfilePage => 'Signing profile';

  @override
  String get signingProfilePageDescription =>
      'Details and signatures NeoCloud fills in when you sign, and where signed copies go.';

  @override
  String get signingProfileDetails => 'Your details';

  @override
  String get signingProfileDetailsHint =>
      'Used to fill in name, email and phone fields.';

  @override
  String get signingProfilePhone => 'Phone';

  @override
  String get signingProfileSignatures => 'Signatures';

  @override
  String get signingProfileSignaturesHint =>
      'Kept encrypted on your server. The default one is used first.';

  @override
  String get signingProfileInitials => 'Initials';

  @override
  String get signingProfileInitialsHint =>
      'For fields that ask for your initials.';

  @override
  String get signingProfileAddSignature => 'Add a signature';

  @override
  String get signingProfileAddInitials => 'Add initials';

  @override
  String signingProfileLimit(int count) {
    return 'You can keep up to $count.';
  }

  @override
  String get signingProfileUnnamed => 'Unnamed';

  @override
  String get signingProfileDefault => 'Default';

  @override
  String get signingProfileMakeDefault => 'Make default';

  @override
  String get signingProfileRename => 'Rename';

  @override
  String get signingProfileDelete => 'Delete';

  @override
  String get signingProfileDeleteTitle => 'Delete this picture?';

  @override
  String get signingProfileDeleteBody =>
      'It is removed from your profile. Documents you already signed keep theirs.';

  @override
  String get signingProfileLabel => 'Name';

  @override
  String get signingProfileValue => 'Text';

  @override
  String get signingProfilePresets => 'Saved details';

  @override
  String get signingProfilePresetsHint =>
      'Text like your address or company, filled into matching fields.';

  @override
  String get signingProfileAddDetail => 'Add a detail';

  @override
  String get signingProfileAddress => 'Address';

  @override
  String get signingProfileCompany => 'Company';

  @override
  String get signingProfileTitle => 'Title';

  @override
  String get signingProfileBehavior => 'What happens when you sign';

  @override
  String get signingProfileAutoFill => 'Fill in my details automatically';

  @override
  String get signingProfileAutoFillHint =>
      'You can still change everything before you finish.';

  @override
  String get signingProfileAutoSave => 'Save signed documents to my cloud';

  @override
  String get signingProfileAutoSaveHint =>
      'A copy of each finished document is filed for you.';

  @override
  String get signingProfileFolder => 'Folder';

  @override
  String get signingProfileFolderDefault => 'Signed documents';

  @override
  String get signingProfileFolderChange => 'Choose folder';

  @override
  String get signingProfileFolderPick => 'Folder for signed documents';

  @override
  String get signingProfileFolderHere => 'Use this folder';

  @override
  String get signingProfileNotify => 'Email me when someone signs';

  @override
  String get signingProfileNotifyHint =>
      'One mail for every signature on your documents.';

  @override
  String get signingProfileUnsaved => 'You have unsaved changes.';

  @override
  String get signingProfileSaved => 'All changes are saved.';

  @override
  String signingRemindLimit(String name) {
    return '$name has already been reminded as often as possible.';
  }

  @override
  String get signingDeliveryWaitsTurn => 'Email follows when it is their turn';

  @override
  String get signingMailNotVerified =>
      'Confirm your email address in Settings before sending requests by email. You can still copy the links.';

  @override
  String get signingMailQuota =>
      'You\'ve reached today\'s limit for signing emails, or this address has received enough for today. Try again tomorrow, or copy the links and send them yourself.';

  @override
  String get signingDeliveryErrorUnreachable =>
      'The mail server could not be reached.';

  @override
  String get signingDeliveryErrorRejected =>
      'The mail server refused the message.';

  @override
  String get signingDeliveryErrorInvalidAddress =>
      'The address was not accepted.';

  @override
  String get signingDeliveryErrorRateLimited =>
      'Too many emails were sent just now.';

  @override
  String get signingDeliveryErrorUnknown => 'The email could not be sent.';

  @override
  String get emailSigningMails => 'Signing emails';

  @override
  String get emailSigningMailsHelper =>
      'Invitations, reminders and completion emails for signing requests. Switch off to stop all of them at once.';

  @override
  String get signingClaimWillFill => 'These saved details will be filled in:';

  @override
  String signingClaimFillLine(String field, String value) {
    return '$field: $value';
  }

  @override
  String signingClaimFillSignature(String field) {
    return '$field: your saved signature';
  }

  @override
  String signingClaimFillMore(int count) {
    return '+$count more';
  }

  @override
  String get deviceWipeAction => 'Erase…';

  @override
  String deviceWipeTitle(String name) {
    return 'Sign out “$name” and erase its data?';
  }

  @override
  String get deviceWipeMessage =>
      'This device is signed out right away. The next time it connects to NeoCloud, it removes the NeoCloud data stored on it.';

  @override
  String get deviceWipeSignOutOnly => 'Sign out only';

  @override
  String get deviceWipeEraseFiles =>
      'Sign out and erase NeoCloud files on that device';

  @override
  String get deviceWipeNeverConnects =>
      'A device that never connects again can’t erase anything. It stays signed out either way.';

  @override
  String get deviceWipeConfirm => 'Sign out and erase';

  @override
  String deviceWipeRequested(String name) {
    return '$name is signed out. It will erase its NeoCloud data the next time it connects.';
  }

  @override
  String get deviceWipePending =>
      'Signed out. Waiting to erase its data when it connects.';

  @override
  String get deviceWipeCancel => 'Call off';

  @override
  String deviceErasedOn(String date) {
    return 'Erased $date';
  }

  @override
  String deviceWipeDelivered(String name) {
    return '$name has erased its NeoCloud data.';
  }

  @override
  String get deviceWipedNotice =>
      'This device was signed out remotely and its NeoCloud data was erased.';

  @override
  String get requestFiles => 'Request files';

  @override
  String get requestFilesHere => 'Request files into this folder';

  @override
  String requestFilesCopied(String name) {
    return 'Link copied. Anyone with it can send files to “$name” without seeing what’s inside.';
  }

  @override
  String get requestFilesOptions => 'Options';

  @override
  String get shareUploadCapTitle => 'Total upload size';

  @override
  String get shareUploadCapHint =>
      'Visitors can send up to this much through the link in total.';

  @override
  String get officeEdit => 'Edit';

  @override
  String get officeViewOnly => 'View only';

  @override
  String get officeOpenInBrowser => 'Open in browser';

  @override
  String get officeOpenInBrowserHint => 'The document opens in your browser.';

  @override
  String get officeOpenedInBrowser =>
      'The document is open in your browser. You can come back here when you are done.';

  @override
  String get officeAdminTitle => 'Document editor';

  @override
  String get officeAdminDescription =>
      'Let people edit Word, Excel and PowerPoint files in the browser, together, with a Collabora Online you run yourself.';

  @override
  String get officeAdminUrl => 'Editor address';

  @override
  String get officeAdminUrlHelper =>
      'Where Collabora Online can be reached, for example https://office.example.com.';

  @override
  String get officeAdminHostUrl => 'Address of NeoCloud for the editor';

  @override
  String get officeAdminHostUrlHelper =>
      'Only if the editor reaches NeoCloud differently than people do, for example inside Docker. Leave empty otherwise.';

  @override
  String get officeAdminEnable => 'Edit documents in the browser';

  @override
  String get officeAdminEnableHelper =>
      'Saving checks that the editor answers before this turns on.';

  @override
  String officeAdminFormats(String formats) {
    return 'Opens: $formats';
  }

  @override
  String get officeAdminSave => 'Save';

  @override
  String get officeAdminCheck => 'Check again';

  @override
  String get officeAdminSaved => 'Saved.';

  @override
  String get officeAdminChecked => 'The editor answered.';

  @override
  String get officeAdminStateOk => 'Working';

  @override
  String get officeAdminStateError => 'Not reachable';

  @override
  String get officeAdminStateOff => 'Off';

  @override
  String get officeAdminStateUnconfigured => 'Not set up';

  @override
  String get activityNav => 'Activity';

  @override
  String get activityTitle => 'Activity';

  @override
  String get activitySubtitle =>
      'What happened to your files and to files shared with you.';

  @override
  String get activityScopeAll => 'Everything';

  @override
  String get activityScopeMine => 'My files';

  @override
  String get activityScopeShared => 'Shared with me';

  @override
  String get activityEmpty => 'No activity yet';

  @override
  String get activityEmptySubtitle =>
      'Uploads, changes and comments show up here.';

  @override
  String get activityLoadMore => 'Show more';

  @override
  String activityIn(String folder) {
    return 'in $folder';
  }

  @override
  String activityUploaded(String actor, String who, String name) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'You uploaded $name',
      'other': '$who uploaded $name',
    });
    return '$_temp0';
  }

  @override
  String activityUploadedMany(String actor, String who, int count) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'You uploaded $count files',
      'other': '$who uploaded $count files',
    });
    return '$_temp0';
  }

  @override
  String activityFolder(String actor, String who, String name) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'You created the folder $name',
      'other': '$who created the folder $name',
    });
    return '$_temp0';
  }

  @override
  String activityFolderMany(String actor, String who, int count) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'You created $count folders',
      'other': '$who created $count folders',
    });
    return '$_temp0';
  }

  @override
  String activityCopied(String actor, String who, String name) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'You copied $name',
      'other': '$who copied $name',
    });
    return '$_temp0';
  }

  @override
  String activityCopiedMany(String actor, String who, int count) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'You copied $count items',
      'other': '$who copied $count items',
    });
    return '$_temp0';
  }

  @override
  String activityVersion(String actor, String who, String name) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'You saved a new version of $name',
      'other': '$who saved a new version of $name',
    });
    return '$_temp0';
  }

  @override
  String activityRenamed(String actor, String who, String from, String name) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'You renamed $from to $name',
      'other': '$who renamed $from to $name',
    });
    return '$_temp0';
  }

  @override
  String activityMoved(String actor, String who, String name) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'You moved $name',
      'other': '$who moved $name',
    });
    return '$_temp0';
  }

  @override
  String activityMovedMany(String actor, String who, int count) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'You moved $count items',
      'other': '$who moved $count items',
    });
    return '$_temp0';
  }

  @override
  String activityDeleted(String actor, String who, String name) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'You deleted $name',
      'other': '$who deleted $name',
    });
    return '$_temp0';
  }

  @override
  String activityDeletedMany(String actor, String who, int count) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'You deleted $count items',
      'other': '$who deleted $count items',
    });
    return '$_temp0';
  }

  @override
  String activityRestored(String actor, String who, String name) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'You restored $name',
      'other': '$who restored $name',
    });
    return '$_temp0';
  }

  @override
  String activityRestoredMany(String actor, String who, int count) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'You restored $count items',
      'other': '$who restored $count items',
    });
    return '$_temp0';
  }

  @override
  String activitySharedWith(
    String actor,
    String who,
    String name,
    String member,
  ) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'You shared $name with $member',
      'other': '$who shared $name with $member',
    });
    return '$_temp0';
  }

  @override
  String activitySharedWithYou(String actor, String who, String name) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'You shared $name',
      'other': '$who shared $name with you',
    });
    return '$_temp0';
  }

  @override
  String activityCommented(String actor, String who, String name) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'You commented on $name',
      'other': '$who commented on $name',
    });
    return '$_temp0';
  }

  @override
  String get commentsTitle => 'Comments';

  @override
  String get commentsHint => 'Write a comment…';

  @override
  String get commentsPost => 'Post comment';

  @override
  String get commentsEmpty => 'No comments yet';

  @override
  String get commentsEmptySubtitle =>
      'Everyone who can open this item can read and write comments here.';

  @override
  String get commentsEdited => 'edited';

  @override
  String get commentsLoadMore => 'Show older comments';

  @override
  String get commentsDeleteTitle => 'Delete this comment?';

  @override
  String get commentsDeleteMessage => 'This can’t be undone.';

  @override
  String get nodeDetailsAction => 'Comments and activity';

  @override
  String get pageCloudStorage => 'Cloud storage';

  @override
  String get pageCloudStorageDescription =>
      'Connect your own cloud storage, like Amazon S3, a WebDAV server or another Nextcloud, and browse it next to your files.';

  @override
  String get cloudSectionTitle => 'Cloud storage';

  @override
  String get cloudConnect => 'Connect cloud storage';

  @override
  String get cloudConnectAction => 'Connect';

  @override
  String get cloudConnectedTitle => 'Connected storage';

  @override
  String get cloudConnectedDescription =>
      'Your files stay where they are. NeoCloud only shows them here: they are not searched, synced or backed up by NeoCloud.';

  @override
  String get cloudNone => 'Nothing connected yet.';

  @override
  String get cloudEdit => 'Edit connection';

  @override
  String get cloudDisconnect => 'Disconnect';

  @override
  String cloudDisconnectTitle(String name) {
    return 'Disconnect “$name”?';
  }

  @override
  String get cloudDisconnectMessage =>
      'NeoCloud forgets this connection and its saved password. Your files at the provider are not touched.';

  @override
  String get cloudProviderS3 => 'S3 (Amazon, Backblaze, Wasabi, MinIO …)';

  @override
  String get cloudProviderWebdav => 'WebDAV or Nextcloud';

  @override
  String get cloudProviderSftp => 'SFTP';

  @override
  String get cloudName => 'Name';

  @override
  String get cloudNameHint => 'Shown as the folder name';

  @override
  String get cloudEndpoint => 'Endpoint';

  @override
  String get cloudEndpointHint => 'Leave empty for Amazon S3';

  @override
  String get cloudRegion => 'Region';

  @override
  String get cloudBucket => 'Bucket';

  @override
  String get cloudPrefix => 'Folder in the bucket (optional)';

  @override
  String get cloudAccessKey => 'Access key ID';

  @override
  String get cloudSecretKey => 'Secret access key';

  @override
  String get cloudWebdavUrl => 'Address of the folder';

  @override
  String get cloudWebdavHelp =>
      'For Nextcloud, use the WebDAV address from the Files settings and an app password.';

  @override
  String get cloudPassword => 'Password or app password';

  @override
  String get cloudHost => 'Server';

  @override
  String get cloudPort => 'Port';

  @override
  String get cloudPrivateKey => 'Private key (instead of a password)';

  @override
  String get cloudSftpFolder => 'Folder on the server';

  @override
  String get cloudKeepSecret => 'Leave empty to keep the saved one';

  @override
  String get cloudReadOnly => 'Read-only';

  @override
  String get cloudReadOnlyHint =>
      'Nothing can be uploaded, changed or deleted through NeoCloud.';

  @override
  String get cloudTest => 'Test connection';

  @override
  String cloudTestOk(int count) {
    return 'Connected. $count items found.';
  }

  @override
  String get cloudTestFailed =>
      'The connection did not work. Check the details and try again.';

  @override
  String get cloudHostBlocked =>
      'NeoCloud is not allowed to connect to this address. Use an address that is reachable from the internet.';

  @override
  String get cloudReadOnlyError => 'This storage is read-only.';

  @override
  String get cloudLimitError => 'You can connect up to 10 cloud storages.';

  @override
  String get cloudNameExists => 'That name is already taken here.';

  @override
  String get cloudNotFound => 'This item no longer exists at the provider.';

  @override
  String get cloudFolderEmpty => 'This folder is empty.';

  @override
  String cloudTruncated(int count) {
    return 'Only the first $count items are shown.';
  }

  @override
  String get cloudUploaded => 'Uploaded.';

  @override
  String cloudUploadTooLarge(String size) {
    return 'Files over $size can’t be uploaded here yet.';
  }

  @override
  String cloudDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get cloudDeleteMessage =>
      'It is deleted at the provider and can’t be recovered here.';

  @override
  String get cloudCopyToNeoCloud => 'Copy to NeoCloud';

  @override
  String get cloudCopyHere => 'Copy here';

  @override
  String get cloudCopyFromNeoCloud => 'Copy a file from NeoCloud';

  @override
  String get cloudPickFileTitle => 'Choose a file to copy';

  @override
  String get cloudCopied => 'Copied.';

  @override
  String get deviceRename => 'Rename';

  @override
  String get deviceRenameTitle => 'Rename this device';

  @override
  String get handoffTitle => 'Send to device';

  @override
  String handoffSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0 · $size';
  }

  @override
  String get handoffChooseFiles => 'Choose files';

  @override
  String get handoffPickDevice => 'Send to…';

  @override
  String get handoffNoDevices =>
      'No other device is online right now. Open NeoCloud on your other device and sign in to this account.';

  @override
  String get handoffKindPhone => 'Phone';

  @override
  String get handoffKindDesktop => 'Computer';

  @override
  String get handoffKindBrowser => 'Browser';

  @override
  String get handoffKindApp => 'App';

  @override
  String handoffSending(String name) {
    return 'Sending to $name…';
  }

  @override
  String handoffWaiting(String name) {
    return 'Waiting for $name to accept';
  }

  @override
  String handoffDelivered(String name) {
    return '$name received your files.';
  }

  @override
  String handoffDeclined(String name) {
    return '$name declined the files.';
  }

  @override
  String get handoffCancelled => 'The send was cancelled.';

  @override
  String get handoffExpired => 'Nobody picked the files up in time.';

  @override
  String get handoffCancelSend => 'Cancel';

  @override
  String get handoffFailed =>
      'Couldn’t send. Check your connection and try again.';

  @override
  String get handoffTooLarge =>
      'That is more than can be sent at once (2 GB, 50 files).';

  @override
  String get handoffDeviceGone =>
      'That device went offline. Choose another one.';

  @override
  String get handoffSaveToCloud => 'Save to my NeoCloud';

  @override
  String handoffIncomingTitle(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name sent you $count files',
      one: '$name sent you a file',
    );
    return '$_temp0';
  }

  @override
  String get handoffAccept => 'Accept';

  @override
  String get handoffDecline => 'Decline';

  @override
  String get handoffSaved => 'Saved.';

  @override
  String get handoffSaveFailed =>
      'Couldn’t save the files. Ask to send them again.';

  @override
  String get handoffNotifySwitch => 'Notify me about incoming files';

  @override
  String get handoffNotifyHint =>
      'Shows a notification in this browser when another of your devices sends you something.';

  @override
  String get handoffNotifyBlocked =>
      'Notifications are blocked for this site in your browser settings.';

  @override
  String get handoffReceiveSwitch => 'Let my other devices send files here';

  @override
  String get handoffReceiveHint =>
      'Your other signed-in devices can then send files to this one, wherever they are.';

  @override
  String get handoffSectionTitle => 'Send to device';

  @override
  String get handoffChannelOffers => 'Incoming files';

  @override
  String get handoffChannelService => 'Ready to receive';

  @override
  String get handoffChannelTransfers => 'Receiving files';

  @override
  String get handoffServiceTitle => 'NeoCloud is ready to receive files';

  @override
  String handoffBackgroundOfferOne(String name) {
    return '$name wants to send you a file';
  }

  @override
  String handoffBackgroundOfferMany(String name, String count) {
    return '$name wants to send you $count files';
  }

  @override
  String handoffReceivingFrom(String name) {
    return 'Receiving from $name';
  }

  @override
  String get handoffReceivedOne => 'File received';

  @override
  String handoffReceivedMany(String count) {
    return '$count files received';
  }

  @override
  String get handoffSavedIn => 'Saved in Downloads/NeoCloud';

  @override
  String get handoffOpen => 'Open';

  @override
  String get handoffReceiveFailedTitle => 'Couldn’t receive the files';

  @override
  String handoffReceiveFailedBody(String name) {
    return 'Ask $name to send them again.';
  }

  @override
  String get handoffBackgroundSwitch => 'Receive files in the background';

  @override
  String get handoffBackgroundHint =>
      'Get a popup to accept files from your other devices, even when NeoCloud is closed. Shows a small notification while it listens.';

  @override
  String get handoffBackgroundNeedsReceive =>
      'Turn on “Let my other devices send files here” first.';

  @override
  String get handoffBackgroundHintTitle =>
      'Get files even when NeoCloud is closed?';

  @override
  String get handoffBackgroundHintBody =>
      'Turn on “Receive files in the background” and your other devices can send you files at any time: you get a popup to accept them, and they land in your Downloads folder.';

  @override
  String get backgroundTurnOn => 'Turn on';

  @override
  String get backgroundTitleReceive => 'Keep receiving files';

  @override
  String get backgroundTitleBoth => 'Keep NeoCloud running';

  @override
  String get backgroundIntroReceiveAndroid =>
      'NeoCloud can tell you when another of your devices sends you files, even while the app is closed. To save battery, Android and your phone’s maker stop apps in the background; these settings keep NeoCloud listening.';

  @override
  String get backgroundIntroBothAndroid =>
      'Camera upload and receiving files keep going while NeoCloud is closed. To save battery, Android and your phone’s maker stop apps in the background; these settings keep NeoCloud running.';

  @override
  String get backgroundReceiveTitle => 'Receive files in the background';

  @override
  String get backgroundReceiveDetail =>
      'Shows a small “ready to receive” notification so Android keeps NeoCloud listening. Files from your other devices then arrive with a popup.';

  @override
  String get backgroundBatteryDetailReceive =>
      'Lets Android keep NeoCloud listening while the screen is off, so files arrive within seconds instead of minutes.';

  @override
  String get backgroundBatteryDetailBoth =>
      'Lets Android run NeoCloud in the background: backups start soon after you take a photo and files from your other devices arrive within seconds.';

  @override
  String get backgroundNotificationsDetailReceive =>
      'Needed for the popup that asks you to accept files, and for the small “ready to receive” notification.';

  @override
  String get backgroundNotificationsDetailBoth =>
      'Shows the backup’s progress and the popup that asks you to accept files.';

  @override
  String get backgroundBannerTitleReceive =>
      'Files may not arrive in the background';

  @override
  String get notesNav => 'Notes';

  @override
  String get notesTitle => 'Notes';

  @override
  String get notesArchiveTitle => 'Archive';

  @override
  String get notesSearch => 'Search notes';

  @override
  String get notesArchive => 'Archive';

  @override
  String get notesUnarchive => 'Move out of archive';

  @override
  String get notesArchived => 'Note archived.';

  @override
  String get notesUnarchived => 'Note moved out of the archive.';

  @override
  String get notesBackToNotes => 'Back to notes';

  @override
  String get notesAll => 'All notes';

  @override
  String get notesNewNotebook => 'New notebook';

  @override
  String get notesNewNotebookChip => 'Notebook';

  @override
  String get notesNotebookName => 'Name of the notebook';

  @override
  String get notesNoNotebook => 'No notebook';

  @override
  String get notesMoveTo => 'Move to notebook';

  @override
  String get notesTakeNote => 'Take a note…';

  @override
  String get notesNewChecklist => 'New checklist';

  @override
  String get notesOpenEditor => 'Open in the editor';

  @override
  String get notesNew => 'New note';

  @override
  String get notesNewShort => 'New';

  @override
  String get notesPinned => 'Pinned';

  @override
  String get notesOthers => 'Others';

  @override
  String get notesPin => 'Pin';

  @override
  String get notesUnpin => 'Unpin';

  @override
  String get notesColor => 'Color';

  @override
  String get notesColorNone => 'No color';

  @override
  String get notesColorRed => 'Red';

  @override
  String get notesColorOrange => 'Orange';

  @override
  String get notesColorAmber => 'Amber';

  @override
  String get notesColorGreen => 'Green';

  @override
  String get notesColorTeal => 'Teal';

  @override
  String get notesColorBlue => 'Blue';

  @override
  String get notesColorPurple => 'Purple';

  @override
  String get notesColorGray => 'Gray';

  @override
  String get notesMoveToTrash => 'Move to trash';

  @override
  String get notesDeleteTitle => 'Move this note to the trash?';

  @override
  String get notesLoadFailed => 'Notes could not be loaded';

  @override
  String get notesEmptyTitle => 'No notes yet';

  @override
  String get notesEmptyBody =>
      'Write something in the bar above. Notes are saved as files in your Notes folder.';

  @override
  String get notesNoMatchTitle => 'Nothing found';

  @override
  String get notesNoMatchBody => 'No note matches this search or filter.';

  @override
  String get notesArchiveEmptyTitle => 'The archive is empty';

  @override
  String get notesArchiveEmptyBody =>
      'Archived notes wait here, out of the way.';

  @override
  String get notesEmptyNote => 'This note is empty.';

  @override
  String get notesTitleHint => 'Title';

  @override
  String get notesBodyHint => 'Write, or type / for blocks';

  @override
  String get notesAddTag => 'Add a tag';

  @override
  String get notesAddTagChip => 'Tag';

  @override
  String get notesTagName => 'Tag';

  @override
  String get notesBack => 'Back to notes';

  @override
  String get notesSaved => 'Saved';

  @override
  String get notesUnsaved => 'Not saved yet';

  @override
  String get notesSaving => 'Saving…';

  @override
  String get notesSaveFailed => 'Not saved – will try again when you type';

  @override
  String get notesConflict => 'Changed elsewhere';

  @override
  String get notesConflictMessage =>
      'This note was changed on another device. Your text is not saved yet.';

  @override
  String get notesKeepMine => 'Keep my text';

  @override
  String get notesTakeTheirs => 'Load the other version';

  @override
  String get notesEdit => 'Edit';

  @override
  String get notesRead => 'Read';

  @override
  String get notesAi => 'AI';

  @override
  String get notesAskAi => 'Ask AI';

  @override
  String get notesSuggestedTitle => 'Suggested title:';

  @override
  String get notesUseTitle => 'Use title';

  @override
  String get notesBlocks => 'Blocks';

  @override
  String get notesBlockChecklist => 'Checklist';

  @override
  String get notesBlockHeading1 => 'Heading';

  @override
  String get notesBlockHeading2 => 'Subheading';

  @override
  String get notesBlockBullets => 'Bulleted list';

  @override
  String get notesBlockNumbered => 'Numbered list';

  @override
  String get notesBlockQuote => 'Quote';

  @override
  String get notesBlockCode => 'Code';

  @override
  String get notesBlockDivider => 'Divider';

  @override
  String get notesBold => 'Bold';

  @override
  String get notesItalic => 'Italic';

  @override
  String get notesStrike => 'Strikethrough';

  @override
  String get notesCode => 'Code';

  @override
  String get notesLink => 'Link';

  @override
  String get notesAiTitle => 'AI help';

  @override
  String get notesAiOnSelection => 'On the selected text';

  @override
  String get notesAiOnNoteText => 'On the note';

  @override
  String get notesAiOnWholeNote => 'On the whole note';

  @override
  String get notesAiImprove => 'Improve writing';

  @override
  String get notesAiShorten => 'Make shorter';

  @override
  String get notesAiContinue => 'Continue writing';

  @override
  String get notesAiSummarize => 'Summarize';

  @override
  String get notesAiActionItems => 'Action items';

  @override
  String get notesAiSuggestTitle => 'Suggest a title';

  @override
  String get notesAiSuggestTags => 'Suggest tags';

  @override
  String get notesAiAsk => 'Ask';

  @override
  String get notesAiAskHint => 'Ask about this note…';

  @override
  String get notesAiWorking => 'Thinking…';

  @override
  String get notesAiTryAgain => 'Try again';

  @override
  String get notesAiInsert => 'Insert below';

  @override
  String get notesAiReplace => 'Replace selection';

  @override
  String get notesAiAddTags => 'Add tags';

  @override
  String get notesAiNoTags => 'No tags fit this note.';

  @override
  String get notesAiNothing => 'Nothing came back for this note.';

  @override
  String notesDeleteMessage(String title) {
    return '“$title” goes to the trash; you can restore it from there.';
  }

  @override
  String notesRemoveTag(String tag) {
    return 'Remove tag $tag';
  }

  @override
  String notesAiBy(String model) {
    return 'Written by $model';
  }

  @override
  String get vaultPassphraseRequired => 'Choose a passphrase.';

  @override
  String vaultShortPassphraseWarning(int count) {
    return 'Shorter than $count characters: highly discouraged. Nobody can reset a vault passphrase, and a short one is far easier to guess.';
  }

  @override
  String get notesDone => 'Done';

  @override
  String get notesNewEncryptedChip => 'Encrypted notebook';

  @override
  String get notesEncrypted => 'Encrypted';

  @override
  String get vaultSkipCheck => 'Skip the check and create the vault';

  @override
  String get notesEncryptAction => 'Move to encrypted notebook';

  @override
  String get notesEncryptTitle => 'Encrypt this note';

  @override
  String get notesEncryptBody =>
      'The note is encrypted on this device with the notebook’s passphrase; the server only stores ciphertext and AI can’t read it. The unencrypted copy goes to the trash – empty the trash to remove it for good.';

  @override
  String get notesEncryptedDone =>
      'Note encrypted. Its unencrypted copy is in the trash until you empty it.';

  @override
  String get updatesTitle => 'Updates';

  @override
  String get updatesHint =>
      'NeoCloud updates itself from GitHub. Your settings, accounts and files are kept.';

  @override
  String get updateVersionLabel => 'Version';

  @override
  String get updateChannel => 'Channel';

  @override
  String get updateChannelHint =>
      'Stable follows main. Beta gets new features first.';

  @override
  String get updateChannelStable => 'Stable';

  @override
  String get updateChannelBeta => 'Beta';

  @override
  String get updateCheckNow => 'Check now';

  @override
  String get updateNeverChecked => 'Not checked yet';

  @override
  String updateLastChecked(String time) {
    return 'Checked $time';
  }

  @override
  String get updateUpToDate => 'You have the latest version';

  @override
  String get updateCheckFailed =>
      'Couldn\'t reach GitHub. Showing the last result.';

  @override
  String get updateContainerTitle => 'Runs from a container image';

  @override
  String get updateContainerHint =>
      'Update the image instead of the code inside it. Data on the volume is kept.';

  @override
  String get updateDetails => 'Details of the last update';

  @override
  String updateReadyTitle(String version) {
    return 'Version $version is ready';
  }

  @override
  String updateReadySubtitle(String current, String channel) {
    return 'You have $current · $channel channel';
  }

  @override
  String get updateNow => 'Update now';

  @override
  String get updateWhatsNew => 'What\'s new';

  @override
  String updateConfirmTitle(String version) {
    return 'Update to $version?';
  }

  @override
  String get updateConfirmMessage =>
      'NeoCloud saves a backup, installs the new version and restarts. This takes a few minutes. If anything fails, it goes back to the current version.';

  @override
  String get updatingTitle => 'Updating NeoCloud';

  @override
  String updatingToTitle(String version) {
    return 'Updating to $version';
  }

  @override
  String get updateReconnecting => 'Restarting NeoCloud…';

  @override
  String get updateHandsOff =>
      'Nothing to do here. This page reconnects by itself when NeoCloud is back.';

  @override
  String updateDoneTitle(String version) {
    return 'Updated to $version';
  }

  @override
  String get updateDoneReloading =>
      'Reloading the app to load the new version…';

  @override
  String get updateReload => 'Reload';

  @override
  String get updateFailedTitle => 'The update did not finish';

  @override
  String get incomingTitle => 'What should happen with this?';

  @override
  String get incomingShareLink => 'Share a link';

  @override
  String get incomingSaveHint => 'Upload into a folder you choose.';

  @override
  String get incomingSignHint =>
      'Upload it, then add your signature, name or date.';

  @override
  String get incomingSendHint =>
      'Straight to your computer or another phone, signed in to NeoCloud.';

  @override
  String get incomingLinkHint => 'Upload it and get a link anyone can open.';

  @override
  String get incomingPickSaveFolder => 'Save to which folder?';

  @override
  String get incomingPickSignFolder =>
      'Where should the file and its signed copy go?';

  @override
  String get incomingPickLinkFolder => 'Save the shared file in which folder?';

  @override
  String get incomingNotUploaded =>
      'The file was not uploaded, so this can’t be done yet. See the uploads panel.';

  @override
  String incomingUploadingTo(String folder) {
    return 'Uploading to “$folder”';
  }

  @override
  String incomingUploadedTo(String folder) {
    return 'Uploaded to “$folder”';
  }

  @override
  String incomingFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String incomingSomeFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uploads failed',
      one: '1 upload failed',
    );
    return '$_temp0';
  }

  @override
  String get signingDetecting => 'Looking for fields…';

  @override
  String signingDetectFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fields found and placed',
      one: '1 field found and placed',
    );
    return '$_temp0';
  }

  @override
  String get signingDetectNone => 'No fields found. Place them yourself.';

  @override
  String get signingDetectRun => 'Search';

  @override
  String get signingDetectAgain => 'Search again';

  @override
  String get signingDetectRevert => 'Remove detected fields';

  @override
  String get signingQuickYou => 'Your details';

  @override
  String signingQuickEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count boxes are still empty',
      one: '1 box is still empty',
    );
    return '$_temp0';
  }

  @override
  String get signingQuickEmptyHint =>
      'Empty boxes stay blank in the signed copy.';

  @override
  String get signingQuickAllFilled => 'Everything is filled in.';

  @override
  String get signingQuickSubmitShort => 'Sign';

  @override
  String get signingQuickNext => 'Next';

  @override
  String get signingQuickTypeHere => 'Type here';

  @override
  String get signingQuickTicked => 'Ticked';

  @override
  String get signingQuickTapToSign => 'Tap to sign';

  @override
  String get signingQuickNameOrText => 'Name or text';

  @override
  String get convertAction => 'Convert…';

  @override
  String get convertTitle => 'Convert';

  @override
  String convertStart(String format) {
    return 'Convert to $format';
  }

  @override
  String get convertFamilyDocuments => 'Documents';

  @override
  String get convertFamilySpreadsheets => 'Spreadsheets';

  @override
  String get convertFamilyPresentations => 'Presentations';

  @override
  String get convertFamilyImages => 'Images';

  @override
  String get convertFamilyAudio => 'Audio';

  @override
  String get convertFamilyVideo => 'Video';

  @override
  String get convertHintExact =>
      'Content and look are kept. The new file is saved next to the original.';

  @override
  String get convertHintLayout =>
      'Content and structure are kept; the look may differ a little.';

  @override
  String get convertHintText =>
      'Only the text is kept: formatting, layout and pictures are lost.';

  @override
  String get convertHintArchive =>
      'Each page becomes its own picture. With several pages, they are saved together as one ZIP file.';

  @override
  String get convertBadgeText => 'Text only';

  @override
  String get convertBadgeArchive => 'Per page';

  @override
  String get convertNone => 'This file can\'t be converted to another format.';

  @override
  String get convertNoneCommon =>
      'These files have no format in common. Select files of one kind to convert them together.';

  @override
  String convertSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files can\'t be converted and are left out.',
      one: '1 file can\'t be converted and is left out.',
    );
    return '$_temp0';
  }

  @override
  String convertRunning(String name, String format) {
    return 'Converting $name to $format…';
  }

  @override
  String convertRunningMany(int count, String format) {
    return 'Converting $count files to $format…';
  }

  @override
  String convertDone(String name) {
    return 'Saved as $name';
  }

  @override
  String convertDoneMany(int count, String format) {
    return '$count files converted to $format';
  }

  @override
  String convertPartly(int done, int failed) {
    return '$done converted, $failed failed.';
  }

  @override
  String get convertFailed => 'The conversion failed.';

  @override
  String get convertCancelled => 'Conversion cancelled';

  @override
  String get convertShow => 'Show';

  @override
  String get assistTitle => 'Assistant';

  @override
  String get assistSubtitle => '/ neocloud';

  @override
  String get assistMorning => 'Good morning';

  @override
  String get assistAfternoon => 'Good afternoon';

  @override
  String get assistEvening => 'Good evening';

  @override
  String get assistIntro =>
      'Ask about NeoCloud or your files. I can also tidy up for you: every change waits for your OK.';

  @override
  String get assistPlaceholder => 'Ask or tell me what to do…';

  @override
  String get assistStatus => 'Your AI model · changes need your OK';

  @override
  String get assistSendHint => '↵ to send';

  @override
  String get assistOpen => 'Assistant';

  @override
  String get assistNewChat => 'New chat';

  @override
  String get assistThinking => 'Thinking…';

  @override
  String assistSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String get assistWaiting => 'Waiting for your OK:';

  @override
  String get assistAllow => 'Allow once';

  @override
  String get assistNotNow => 'Not now';

  @override
  String get assistCopied => 'Copied';

  @override
  String get assistFailed => 'Something went wrong. Please try again.';

  @override
  String get assistMessage => 'Message';

  @override
  String get assistSend => 'Send';

  @override
  String get assistShownOnce =>
      'Shown once and no longer visible here. Find your links again under Share.';

  @override
  String get assistStepDone => 'Done';

  @override
  String get assistStepRunning => 'Running';

  @override
  String get assistStepFailed => 'Failed';

  @override
  String get assistStepNeedsOk => 'Needs OK';

  @override
  String get assistApproved => 'Approved';

  @override
  String get assistDeclined => 'Declined';

  @override
  String get assistStopped => 'Stopped.';

  @override
  String get assistLimit =>
      'That took too many steps. Ask again in smaller parts.';

  @override
  String get assistStartSpace => 'What\'s taking up my space?';

  @override
  String get assistStartSpaceHint => 'By type, folder and largest files';

  @override
  String get assistStartFind => 'Find a document';

  @override
  String get assistStartFindHint => 'By name, tag or the words inside';

  @override
  String get assistStartShare => 'Share a folder with a link';

  @override
  String get assistStartShareHint => 'With an expiry date';

  @override
  String get assistStartTidy => 'Help me tidy up';

  @override
  String get assistStartTidyHint => 'Folders, names and what waits in Review';

  @override
  String get aiFeatureAssistant => 'Assistant';

  @override
  String get aiFeatureAssistantDescription =>
      'The chat in the corner that answers questions and makes changes after your OK. It counts toward your AI usage.';
}
