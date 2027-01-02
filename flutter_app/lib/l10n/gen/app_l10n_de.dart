// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppL10nDe extends AppL10n {
  AppL10nDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'NeoCloud';

  @override
  String get appEyebrow => 'PRIVATE CLOUD';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get save => 'Speichern';

  @override
  String get saving => 'Speichert…';

  @override
  String get saved => 'Gespeichert';

  @override
  String get close => 'Schließen';

  @override
  String get dismiss => 'Ausblenden';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get create => 'Erstellen';

  @override
  String get delete => 'Löschen';

  @override
  String get clear => 'Leeren';

  @override
  String get copy => 'Kopieren';

  @override
  String get copied => 'Kopiert';

  @override
  String get continueLabel => 'Weiter';

  @override
  String get genericError =>
      'Etwas ist schiefgelaufen. Bitte versuche es erneut.';

  @override
  String get connectionError =>
      'NeoCloud ist nicht erreichbar. Prüfe deine Verbindung und versuch es noch einmal.';

  @override
  String get signIn => 'Anmelden';

  @override
  String get authSignInTitle => 'Willkommen zurück';

  @override
  String get authSignInSubtitle => 'Melde dich an, um fortzufahren.';

  @override
  String get authCreateAccount => 'Konto erstellen';

  @override
  String get createTheFirstAccount => 'Erstes Konto anlegen';

  @override
  String get firstAccountSubtitle =>
      'Du bist als Erstes hier. Mit diesem Konto richtest du NeoCloud ein und lädst andere ein.';

  @override
  String get createAnotherAccount => 'Lege ein weiteres NeoCloud-Konto an.';

  @override
  String get usernameOrEmail => 'Benutzername oder E-Mail';

  @override
  String get username => 'Benutzername';

  @override
  String get email => 'E-Mail';

  @override
  String get password => 'Passwort';

  @override
  String get confirmPassword => 'Passwort bestätigen';

  @override
  String get forgotPasswordAskAdmin =>
      'NeoCloud verschickt noch keine E-Mails. Bitte die Person, die deine NeoCloud betreibt, dein Passwort zurückzusetzen.';

  @override
  String get alreadyHaveAnAccount => 'Schon ein Konto? Anmelden';

  @override
  String get needANewAccount => 'Noch kein Konto? Registrieren';

  @override
  String get enter2faCode => '2FA-Code eingeben';

  @override
  String get openYourAuthenticator =>
      'Öffne deine Authenticator-App und gib den 6-stelligen Code ein – oder einen Wiederherstellungscode.';

  @override
  String get twoFactorOrRecoveryCode => '2FA- oder Wiederherstellungscode';

  @override
  String get verify => 'Bestätigen';

  @override
  String get backToSignIn => 'Zurück zur Anmeldung';

  @override
  String get enterAUsername => 'Gib einen Benutzernamen ein.';

  @override
  String get usernameTooShort => 'Mindestens 3 Zeichen.';

  @override
  String get enterAValidEmail => 'Gib eine gültige E-Mail-Adresse ein.';

  @override
  String get enterAPassword => 'Gib ein Passwort ein.';

  @override
  String get passwordsDoNotMatch => 'Die Passwörter stimmen nicht überein.';

  @override
  String get enterYourUsernameOrEmail =>
      'Gib deinen Benutzernamen oder deine E-Mail ein.';

  @override
  String get enterYour2faCode =>
      'Gib deinen 2FA- oder Wiederherstellungscode ein.';

  @override
  String get showPassword => 'Passwort anzeigen';

  @override
  String get hidePassword => 'Passwort verbergen';

  @override
  String passwordStrength(String label) {
    return 'Passwortstärke: $label';
  }

  @override
  String get strengthEmpty => 'leer';

  @override
  String get strengthRejected => 'zu schwach, wird abgelehnt';

  @override
  String get strengthGood => 'gut';

  @override
  String get strengthStrong => 'stark';

  @override
  String get passwordHintEmpty =>
      'Verwende mindestens 8 Zeichen. Längere Passphrasen eignen sich gut.';

  @override
  String get passwordHintLength => 'Verwende mindestens 8 Zeichen.';

  @override
  String get passwordHintUserInfo =>
      'Verwende nicht deinen Benutzernamen oder deine E-Mail.';

  @override
  String get passwordHintPattern =>
      'Vermeide wiederholte Zeichen und offensichtliche Folgen.';

  @override
  String get passwordHintMore =>
      'Füge mehr Länge oder einen weiteren Zeichentyp hinzu.';

  @override
  String get passwordHintStrong => 'Starkes Passwort.';

  @override
  String get passwordHintGood =>
      'Gutes Passwort. Etwas mehr Länge macht es stärker.';

  @override
  String get navFiles => 'Dateien';

  @override
  String get navAllFiles => 'Alle Dateien';

  @override
  String get navRecent => 'Zuletzt';

  @override
  String get navTrash => 'Papierkorb';

  @override
  String get navAdmin => 'Admin';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String storageUsedOf(String used, String total) {
    return '$used von $total';
  }

  @override
  String storageUsedUnlimited(String used) {
    return '$used belegt';
  }

  @override
  String get storageLabel => 'Speicher';

  @override
  String get unlimited => 'Unbegrenzt';

  @override
  String get filesTitle => 'Dateien';

  @override
  String get filesSubtitle => 'Alles hier liegt verschlüsselt.';

  @override
  String get upload => 'Hochladen';

  @override
  String get newFolder => 'Neuer Ordner';

  @override
  String get folderName => 'Ordnername';

  @override
  String get rename => 'Umbenennen';

  @override
  String get newName => 'Neuer Name';

  @override
  String get moveTo => 'Verschieben nach…';

  @override
  String get moveHere => 'Hierher verschieben';

  @override
  String get makeCopy => 'Kopie erstellen';

  @override
  String get download => 'Herunterladen';

  @override
  String get downloadZip => 'Als ZIP herunterladen';

  @override
  String get versions => 'Versionen';

  @override
  String get open => 'Öffnen';

  @override
  String get moveToTrash => 'In den Papierkorb';

  @override
  String get home => 'Start';

  @override
  String get columnName => 'Name';

  @override
  String get columnSize => 'Größe';

  @override
  String get columnModified => 'Geändert';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '1 Eintrag',
      zero: 'Keine Einträge',
    );
    return '$_temp0';
  }

  @override
  String selectedCount(int count) {
    return '$count ausgewählt';
  }

  @override
  String get emptyFolderTitle => 'Dieser Ordner ist leer';

  @override
  String get emptyFolderSubtitle =>
      'Zieh Dateien auf diese Seite oder nutze „Hochladen“.';

  @override
  String dropToUpload(String folder) {
    return 'Loslassen, um nach „$folder“ hochzuladen';
  }

  @override
  String get searchFiles => 'Dateien und Ordner durchsuchen';

  @override
  String noSearchResults(String query) {
    return 'Nichts passt zu „$query“.';
  }

  @override
  String get trashConfirmTitle => 'In den Papierkorb verschieben?';

  @override
  String trashConfirmMessage(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Einträge wandern in den Papierkorb. Dort kannst du sie wiederherstellen.',
      one:
          '„$name“ wandert in den Papierkorb. Dort kannst du es wiederherstellen.',
    );
    return '$_temp0';
  }

  @override
  String nameExistsTitle(String name) {
    return '„$name“ gibt es schon';
  }

  @override
  String get nameExistsMessage =>
      'In diesem Ordner gibt es schon eine Datei mit diesem Namen.';

  @override
  String get replace => 'Ersetzen';

  @override
  String get keepBoth => 'Beide behalten';

  @override
  String get skip => 'Überspringen';

  @override
  String get applyToAll => 'Für alle weiteren Dateien übernehmen';

  @override
  String get uploadsTitle => 'Uploads';

  @override
  String uploadsActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien werden hochgeladen',
      one: '1 Datei wird hochgeladen',
    );
    return '$_temp0';
  }

  @override
  String get uploadsDone => 'Uploads abgeschlossen';

  @override
  String get uploadWaiting => 'Wartet';

  @override
  String get uploadDone => 'Fertig';

  @override
  String get uploadSkipped => 'Übersprungen';

  @override
  String get uploadFailed => 'Fehlgeschlagen';

  @override
  String get uploadCancel => 'Upload abbrechen';

  @override
  String get uploadClearFinished => 'Erledigte entfernen';

  @override
  String get recentTitle => 'Zuletzt';

  @override
  String get recentSubtitle => 'Zuletzt geänderte oder hinzugefügte Dateien.';

  @override
  String get recentEmpty => 'Noch keine Dateien';

  @override
  String get recentEmptySubtitle => 'Lade etwas hoch, dann erscheint es hier.';

  @override
  String get trashTitle => 'Papierkorb';

  @override
  String get trashSubtitle =>
      'Gelöschte Einträge warten hier, bevor sie endgültig entfernt werden.';

  @override
  String trashRetention(int days) {
    return 'Einträge werden nach $days Tagen automatisch entfernt.';
  }

  @override
  String get restore => 'Wiederherstellen';

  @override
  String get deleteForever => 'Endgültig löschen';

  @override
  String get emptyTrash => 'Papierkorb leeren';

  @override
  String get emptyTrashConfirm =>
      'Alles im Papierkorb wird endgültig gelöscht. Das lässt sich nicht rückgängig machen.';

  @override
  String deleteForeverConfirm(String name) {
    return '„$name“ wird endgültig gelöscht. Das lässt sich nicht rückgängig machen.';
  }

  @override
  String get trashIsEmpty => 'Der Papierkorb ist leer';

  @override
  String get trashIsEmptySubtitle =>
      'Gelöschte Dateien und Ordner erscheinen hier.';

  @override
  String deletedOn(String date, String path) {
    return 'Gelöscht $date · aus $path';
  }

  @override
  String versionsTitle(String name) {
    return 'Versionen von „$name“';
  }

  @override
  String get versionCurrent => 'Aktuelle Version';

  @override
  String versionNumber(int number) {
    return 'Version $number';
  }

  @override
  String get noVersions =>
      'Noch keine älteren Versionen. Beim Ersetzen bleibt die alte hier erhalten.';

  @override
  String get noPreview => 'Für diesen Dateityp gibt es noch keine Vorschau.';

  @override
  String get previewTooLarge => 'Diese Datei ist zu groß für die Vorschau.';

  @override
  String get details => 'Details';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsScopeAccount => 'Du';

  @override
  String get settingsScopeApp => 'Diese App';

  @override
  String get settingsAccountHint => 'Wird in deinem Konto gespeichert';

  @override
  String get settingsDeviceHint => 'Gilt für dieses Gerät';

  @override
  String get settingsSearchHint => 'Einstellungen suchen';

  @override
  String get settingsTwoFactorOn => '2FA an';

  @override
  String get settingsTwoFactorOff => '2FA aus';

  @override
  String get settingsSaveHint => 'Änderungen werden automatisch gespeichert';

  @override
  String get settingsSaveFailed =>
      'Die letzte Änderung wurde nicht gespeichert';

  @override
  String get pageProfile => 'Profil';

  @override
  String get pageProfileDescription => 'Dein Name und deine Anmeldedaten.';

  @override
  String get pageSecurity => 'Anmeldung & Sicherheit';

  @override
  String get pageSecurityDescription =>
      'Passwort, Zwei-Faktor-Authentifizierung und aktive Sitzungen.';

  @override
  String get pageDevices => 'Geräte';

  @override
  String get pageDevicesDescription =>
      'Desktop- und Mobil-Apps, die mit deinem Konto verbunden sind.';

  @override
  String get pageStorage => 'Speicher';

  @override
  String get pageStorageDescription => 'Wie viel Platz du belegst und wofür.';

  @override
  String get pageGeneral => 'Allgemein';

  @override
  String get pageGeneralDescription => 'Darstellung, Sprache und Dateiansicht.';

  @override
  String get displayName => 'Anzeigename';

  @override
  String get displayNameHint => 'Wird statt deines Benutzernamens angezeigt.';

  @override
  String get accountUsername => 'Benutzername';

  @override
  String get accountEmail => 'E-Mail';

  @override
  String get accountRole => 'Rolle';

  @override
  String get roleAdmin => 'Administrator';

  @override
  String get roleUser => 'Benutzer';

  @override
  String get signOut => 'Abmelden';

  @override
  String get signOutDescription => 'Diese Sitzung auf diesem Gerät beenden.';

  @override
  String get disconnectDescription =>
      'Dieses Handy von NeoCloud abmelden; es verliert seinen Zugang und der Kamera-Upload wird ausgeschaltet.';

  @override
  String get changePassword => 'Passwort ändern';

  @override
  String get currentPassword => 'Aktuelles Passwort';

  @override
  String get newPassword => 'Neues Passwort';

  @override
  String get passwordChanged => 'Passwort geändert.';

  @override
  String get twoFactorTitle => 'Zwei-Faktor-Authentifizierung';

  @override
  String twoFactorOn(int count) {
    return 'An · noch $count Wiederherstellungscodes';
  }

  @override
  String get twoFactorOff =>
      'Aus. Verlange bei jeder Anmeldung einen Code aus einer Authenticator-App.';

  @override
  String get twoFactorEnable => 'Einrichten';

  @override
  String get twoFactorDisable => 'Ausschalten';

  @override
  String get twoFactorSetupStep =>
      'Scanne diesen QR-Code mit deiner Authenticator-App oder gib den Schlüssel manuell ein. Gib anschließend den angezeigten Code ein.';

  @override
  String get twoFactorCode => '6-stelliger Code';

  @override
  String get recoveryCodesTitle => 'Wiederherstellungscodes sichern';

  @override
  String get recoveryCodesMessage =>
      'Jeder Code meldet dich einmal an, falls du dein Handy verlierst. Sie werden nicht noch einmal angezeigt.';

  @override
  String get sessionsTitle => 'Aktive Sitzungen';

  @override
  String get sessionCurrent => 'Diese Sitzung';

  @override
  String get deviceCurrent => 'Dieses Gerät';

  @override
  String sessionLastSeen(String date) {
    return 'Zuletzt aktiv $date';
  }

  @override
  String get sessionRevoke => 'Abmelden';

  @override
  String get sessionsSignOutEverywhere => 'Überall sonst abmelden';

  @override
  String get sessionsSignOutEverywhereMessage =>
      'Jeder andere Browser, jedes Gerät, jedes WebDAV-App-Passwort und jede verbundene App wird abgemeldet. Hier bleibst du angemeldet.';

  @override
  String get sessionsEmpty => 'Keine Browser-Sitzungen.';

  @override
  String get devicesEmpty => 'Noch keine Geräte verbunden.';

  @override
  String get deviceConnect => 'Gerät verbinden';

  @override
  String get deviceName => 'Gerätename';

  @override
  String get deviceTokenTitle => 'Geräte-Token';

  @override
  String get deviceTokenMessage =>
      'Füge diesen Token in die NeoCloud-App auf dem Gerät ein. Er wird nur einmal angezeigt.';

  @override
  String get deviceRevoke => 'Trennen';

  @override
  String deviceLastSeen(String date) {
    return 'Zuletzt gesehen $date';
  }

  @override
  String get deviceNeverSeen => 'Noch nicht verwendet';

  @override
  String get storageUsed => 'Belegt';

  @override
  String get storageQuota => 'Kontingent';

  @override
  String get storageCurrentFiles => 'Aktuelle Dateien';

  @override
  String get storageVersions => 'Ältere Versionen';

  @override
  String get storageTrash => 'Papierkorb';

  @override
  String get theme => 'Design';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get festiveThemes => 'Festliche Themen';

  @override
  String get festiveThemesDescription =>
      'Zeigt dezente saisonale Effekte an Feiertagen und im Winter.';

  @override
  String get language => 'Sprache';

  @override
  String get fileView => 'Dateiansicht';

  @override
  String get fileViewList => 'Liste';

  @override
  String get fileViewGrid => 'Raster';

  @override
  String get uploadConflict => 'Wenn eine Datei schon existiert';

  @override
  String get uploadConflictAsk => 'Fragen';

  @override
  String get adminTitle => 'Admin';

  @override
  String get adminSubtitle => 'Konten, Speichergrenzen und Serverbetrieb.';

  @override
  String get adminTabUsers => 'Benutzer';

  @override
  String get adminTabStorage => 'Speicher';

  @override
  String get adminTabAccess => 'Zugang';

  @override
  String get adminTabServer => 'Server';

  @override
  String get adminUsersTitle => 'Konten';

  @override
  String adminUsersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Konten',
      one: '1 Konto',
    );
    return '$_temp0';
  }

  @override
  String adminUserYou(String name) {
    return '$name (du)';
  }

  @override
  String get adminSearchHint => 'Admin-Einstellungen durchsuchen';

  @override
  String get adminSearchUsers => 'Nach Name oder E-Mail suchen';

  @override
  String adminQuotaDefault(String size) {
    return 'Standard ($size)';
  }

  @override
  String get adminSetQuota => 'Speichergrenze';

  @override
  String get adminQuotaModeDefault => 'Serverstandard';

  @override
  String get adminQuotaModeCustom => 'Eigener Wert';

  @override
  String get adminQuotaModeUnlimited => 'Unbegrenzt';

  @override
  String get adminQuotaCustomHint => 'z. B. 50GB oder 500MB';

  @override
  String get adminMakeAdmin => 'Zum Admin machen';

  @override
  String get adminRemoveAdmin => 'Admin entfernen';

  @override
  String get adminResetPassword => 'Passwort zurücksetzen';

  @override
  String adminResetPasswordMessage(String name) {
    return 'Setzt ein neues Passwort für $name und meldet das Konto überall ab.';
  }

  @override
  String get adminDeleteUser => 'Konto löschen';

  @override
  String adminDeleteUserMessage(String name) {
    return '$name und alle Dateien werden endgültig gelöscht.';
  }

  @override
  String get adminUserDisabled => 'Deaktiviert';

  @override
  String get adminDisableUser => 'Deaktivieren';

  @override
  String get adminEnableUser => 'Aktivieren';

  @override
  String get adminSignOutEverywhere => 'Überall abmelden';

  @override
  String adminSignOutEverywhereTitle(String name) {
    return '$name überall abmelden?';
  }

  @override
  String get adminSignOutEverywhereMessage =>
      'Jede aktive Sitzung für dieses Konto wird beendet, seine Geräte und WebDAV-App-Passwörter funktionieren nicht mehr. Die Anmeldung ist sofort wieder möglich.';

  @override
  String adminSignedOutEverywhere(String name) {
    return '$name wurde aus allen Sitzungen abgemeldet.';
  }

  @override
  String get accountDataTitle => 'Deine Daten';

  @override
  String get accountExportTitle => 'Kontodaten exportieren';

  @override
  String get accountExportHint =>
      'Profil, Sitzungen, Geräte, Links, Freigaben und die Liste deiner Dateien und Ordner als eine Datei. Dateiinhalte sind nicht enthalten: Lade deine Dateien oder einen Ordner als ZIP herunter, um sie zu behalten. Passwörter und Schlüssel sind nicht enthalten.';

  @override
  String get accountExport => 'Exportieren';

  @override
  String get accountExported => 'Heruntergeladen.';

  @override
  String get accountDeleteTitle => 'Konto löschen';

  @override
  String get accountDeleteHint =>
      'Löscht dein Konto mit allen Dateien, Versionen, Links, Freigaben und Geräten. Wer Zugriff auf deine Freigaben hatte, verliert ihn. Das lässt sich nicht rückgängig machen.';

  @override
  String get accountDelete => 'Konto löschen';

  @override
  String get accountDeleteConfirm =>
      'Alles in diesem Konto wird endgültig gelöscht. Exportiere vorher deine Daten, wenn du sie behalten willst.';

  @override
  String accountDeleteTypeUsername(String name) {
    return 'Gib zur Bestätigung deinen Benutzernamen $name ein.';
  }

  @override
  String get accountDeleted => 'Dein Konto wurde gelöscht.';

  @override
  String get accountWrongPassword => 'Das Passwort stimmt nicht.';

  @override
  String get accountWrongCode => 'Der Code ist ungültig.';

  @override
  String get accountLastAdmin =>
      'Du bist der einzige Admin, daher lässt sich dein Konto noch nicht löschen. Mach zuerst jemand anderen zum Admin.';

  @override
  String get accountConfirmMismatch => 'Der Benutzername stimmt nicht.';

  @override
  String adminFilesCount(int count) {
    return '$count Dateien';
  }

  @override
  String get adminStorageTitle => 'Speicherrichtlinie';

  @override
  String get adminDefaultQuota => 'Standardkontingent pro Konto';

  @override
  String get adminDefaultQuotaDescription =>
      'Eine Größe wie 10GB oder „unlimited“.';

  @override
  String get adminMaxUpload => 'Größte einzelne Datei';

  @override
  String get adminMaxUploadDescription =>
      '0 heißt: keine Grenze außer dem Kontingent.';

  @override
  String get adminTrashDays => 'Tage im Papierkorb';

  @override
  String get adminTrashDaysDescription =>
      '0 behält Einträge, bis der Papierkorb geleert wird.';

  @override
  String get adminVersions => 'Versionen pro Datei';

  @override
  String get adminRecalculate => 'Belegung neu berechnen';

  @override
  String get adminAccessTitle => 'Registrierung';

  @override
  String get adminAllowSignup => 'Offene Registrierung';

  @override
  String get adminAllowSignupDescription =>
      'Aus: Niemand kann sich registrieren. Das erste Konto auf einem neuen Server geht immer.';

  @override
  String get adminServerTitle => 'Server';

  @override
  String get adminVersion => 'Version';

  @override
  String get adminUptime => 'Laufzeit';

  @override
  String get adminDatabase => 'Datenbank';

  @override
  String get adminAccounts => 'Konten';

  @override
  String get adminFiles => 'Dateien';

  @override
  String get adminStored => 'Gespeichert';

  @override
  String get adminDiskFree => 'Frei auf dem Speicherlaufwerk';

  @override
  String get adminLogs => 'Letzte Logs';

  @override
  String get adminMasterKey => 'Master-Key';

  @override
  String get adminMasterKeyDescription =>
      'Jede Datei ist unter diesem Schlüssel verschlüsselt. Bewahre eine Kopie offline auf – ohne ihn lassen sich Dateien und Backups nicht entschlüsseln.';

  @override
  String get adminShowMasterKey => 'Master-Key anzeigen';

  @override
  String get officePreviewUnavailable =>
      'Für diese Datei gibt es keine Vorschau. Lade sie herunter, um sie zu öffnen.';

  @override
  String get play => 'Abspielen';

  @override
  String get pause => 'Pause';

  @override
  String get mediaUnavailable => 'Diese Datei lässt sich hier nicht abspielen.';

  @override
  String get adminTabBackups => 'Backups';

  @override
  String get backupTargets => 'Backup-Ziele';

  @override
  String get backupTargetsDescription =>
      'Kopien aller Dateien und der Datenbank, verschlüsselt, auf einem anderen Laufwerk oder Server. Hochgeladen werden jeweils nur neue Dateien.';

  @override
  String get backupAddTarget => 'Ziel hinzufügen';

  @override
  String get backupEditTarget => 'Ziel bearbeiten';

  @override
  String get backupNoTargets => 'Noch keine Backup-Ziele.';

  @override
  String get backupName => 'Name';

  @override
  String get backupType => 'Typ';

  @override
  String get backupTypeLocal => 'Ordner / NAS';

  @override
  String get backupTypeSftp => 'SFTP';

  @override
  String get backupTypeS3 => 'S3-kompatibel';

  @override
  String get backupTypeWebdav => 'WebDAV';

  @override
  String get backupPath => 'Ordnerpfad';

  @override
  String get backupPathHint => 'z. B. /mnt/nas/neocloud';

  @override
  String get backupHost => 'Host';

  @override
  String get backupPort => 'Port';

  @override
  String get backupUsername => 'Benutzername';

  @override
  String get backupPassword => 'Passwort';

  @override
  String get backupPrivateKey => 'Privater Schlüssel (optional)';

  @override
  String get backupSecretKept =>
      'Leer lassen, um den gespeicherten zu behalten';

  @override
  String get backupEndpoint => 'Endpoint (leer für AWS)';

  @override
  String get backupRegion => 'Region';

  @override
  String get backupBucket => 'Bucket';

  @override
  String get backupAccessKey => 'Access Key';

  @override
  String get backupSecretKey => 'Secret Key';

  @override
  String get backupPrefix => 'Präfix (optional)';

  @override
  String get backupPathStyle => 'Path-Style-URLs (MinIO)';

  @override
  String get backupStorageClass => 'Speicherklasse (AWS)';

  @override
  String get backupClassStandard => 'Standard: sofort lesbar';

  @override
  String get backupClassStandardIa =>
      'Standard-IA: günstiger, sofort lesbar, mindestens 30 Tage';

  @override
  String get backupClassGlacierIr =>
      'Glacier Instant Retrieval: günstig, sofort lesbar, mindestens 90 Tage';

  @override
  String get backupClassGlacier =>
      'Glacier Flexible Retrieval: am günstigsten für selten gebrauchte Backups; Wiederherstellen dauert Stunden';

  @override
  String get backupClassDeepArchive =>
      'Glacier Deep Archive: niedrigster Preis; Wiederherstellen dauert bis zu zwei Tage';

  @override
  String backupMoveExisting(String storageClass) {
    return 'Vorhandene Backups nach $storageClass verschieben';
  }

  @override
  String backupMoveConfirm(String storageClass) {
    return 'Jedes Backup, das schon auf diesem Ziel liegt, wird einmal nach $storageClass kopiert. AWS berechnet dafür eine Gebühr pro Objekt und den Übergang, und Glacier Flexible Retrieval berechnet jedes Objekt für mindestens 90 Tage, auch wenn du es früher löschst. Backups, die schon in Glacier oder Deep Archive liegen, bleiben, wo sie sind. Gelöscht wird nichts.';
  }

  @override
  String get backupMoveAction => 'Backups verschieben';

  @override
  String get backupMoveStarted =>
      'Die vorhandenen Backups werden im Hintergrund verschoben.';

  @override
  String backupMoving(int done, int total) {
    return 'Verschiebe Backups… $done von $total Objekten';
  }

  @override
  String backupMoveDone(int done, int archived) {
    return 'Vorhandene Backups verschoben: $done Objekte, $archived schon archiviert und unverändert';
  }

  @override
  String backupMoveFailed(String error) {
    return 'Das Verschieben wurde unterbrochen: $error. Starte es erneut, um weiterzumachen.';
  }

  @override
  String get backupUrl => 'WebDAV-Ordner-URL';

  @override
  String get backupSchedule => 'Zeitplan';

  @override
  String get backupScheduleManual => 'Manuell';

  @override
  String get backupScheduleDaily => 'Täglich';

  @override
  String get backupScheduleWeekly => 'Wöchentlich';

  @override
  String get backupHour => 'Um Stunde (Serverzeit)';

  @override
  String get backupWeekday => 'Wochentag';

  @override
  String get backupRetention => 'Aufzubewahrende Stände';

  @override
  String get backupRunNow => 'Jetzt sichern';

  @override
  String get backupTest => 'Verbindung testen';

  @override
  String get backupTestOk => 'Verbindung funktioniert.';

  @override
  String get backupStarted => 'Backup gestartet.';

  @override
  String get backupNeverRun => 'Noch nie gesichert';

  @override
  String backupLastOk(String date, int count) {
    return 'Letztes Backup $date · $count neue Dateien';
  }

  @override
  String backupLastFailed(String error) {
    return 'Letztes Backup fehlgeschlagen: $error';
  }

  @override
  String get backupRunning => 'Sichert…';

  @override
  String backupRunningProgress(int percent, String done, String total) {
    return 'Sichert… $percent % · $done von $total';
  }

  @override
  String get backupDeleteMessage =>
      'Das Ziel wird aus NeoCloud entfernt. Vorhandene Backups bleiben dort erhalten.';

  @override
  String get backupHistory => 'Letzte Durchläufe';

  @override
  String get adminBackupRunOk => 'Fertig';

  @override
  String get adminBackupRunFailed => 'Fehlgeschlagen';

  @override
  String get backupRestoreHint =>
      'Wiederherstellen per CLI bei gestoppter NeoCloud: neocloud backup restore <id> <stand>. Dafür brauchst du den Master-Key.';

  @override
  String get adminPreviews => 'Vorschauen';

  @override
  String adminPreviewsValue(String office) {
    return 'Bilder: ja · Office: $office';
  }

  @override
  String get yes => 'ja';

  @override
  String get noLibreOffice => 'nein (LibreOffice installieren)';

  @override
  String get forgotPassword => 'Passwort vergessen?';

  @override
  String get forgotPasswordTitle => 'Passwort zurücksetzen';

  @override
  String get newMenu => 'Neu';

  @override
  String get uploadFiles => 'Dateien hochladen';

  @override
  String get sortBy => 'Sortieren';

  @override
  String get sortName => 'Name';

  @override
  String get sortSize => 'Größe';

  @override
  String get sortModified => 'Zuletzt geändert';

  @override
  String get sortType => 'Typ';

  @override
  String get sortRelevance => 'Relevanz';

  @override
  String get sortAscending => 'Aufsteigend';

  @override
  String get sortDescending => 'Absteigend';

  @override
  String movedTo(String folder) {
    return 'Nach „$folder“ verschoben.';
  }

  @override
  String dragItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente',
      one: '1 Element',
    );
    return '$_temp0';
  }

  @override
  String get selectAll => 'Alle auswählen';

  @override
  String get openFolder => 'Ordner öffnen';

  @override
  String get showInFolder => 'Im Ordner zeigen';

  @override
  String get copied2 => 'Kopie erstellt.';

  @override
  String get deviceApprovalTitle => 'Gerät verbinden';

  @override
  String get deviceApprovalSubtitle =>
      'Ein Gerät möchte auf deine Dateien zugreifen.';

  @override
  String get deviceApprovalEnterCode =>
      'Gib den Code ein, den das Gerät anzeigt.';

  @override
  String get deviceCodeLabel => 'Gerätecode';

  @override
  String get deviceCodeUnknown =>
      'Dieser Code ist unbekannt oder abgelaufen. Starte die Anmeldung auf dem Gerät erneut.';

  @override
  String deviceApproveHint(String account) {
    return 'Bestätige nur, wenn du die Anmeldung selbst gestartet hast. Das Gerät erhält Zugriff auf die Dateien von $account.';
  }

  @override
  String get deviceApprove => 'Zulassen';

  @override
  String get deviceDeny => 'Ablehnen';

  @override
  String deviceApproved(String name) {
    return '$name ist verbunden. Du kannst zum Gerät zurückkehren.';
  }

  @override
  String deviceDenied(String name) {
    return '$name wurde der Zugriff verweigert.';
  }

  @override
  String get openNeoCloud => 'NeoCloud öffnen';

  @override
  String get connectTitle => 'Mit NeoCloud verbinden';

  @override
  String get connectSubtitle =>
      'Gib die Adresse deines NeoCloud-Servers ein und melde dich dann an.';

  @override
  String get connectServerLabel => 'Serveradresse';

  @override
  String get connectButton => 'Verbinden';

  @override
  String get connectInvalidServer =>
      'Gib eine Serveradresse wie https://cloud.example.com ein.';

  @override
  String get connectApproveTitle => 'Im Browser bestätigen';

  @override
  String get connectApproveSubtitle =>
      'Melde dich im geöffneten Browserfenster bei NeoCloud an und prüfe, dass dort dieser Code steht.';

  @override
  String get connectWaiting => 'Warte auf Bestätigung …';

  @override
  String get connectOpenBrowser => 'Browser erneut öffnen';

  @override
  String get connectDenied => 'Die Anmeldung wurde im Browser abgelehnt.';

  @override
  String get connectExpired =>
      'Der Code ist abgelaufen, bevor er bestätigt wurde. Verbinde dich erneut.';

  @override
  String get deviceRevokedNotice =>
      'Dieses Gerät wurde abgemeldet. Verbinde es erneut, um fortzufahren.';

  @override
  String get vaultBoundaryError =>
      'Elemente können nicht in einen Tresor oder aus ihm heraus verschoben werden. Lade sie stattdessen herunter und wieder hoch.';

  @override
  String get uploadHere => 'Hierher hochladen';

  @override
  String shareRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count geteilte Elemente konnten nicht übernommen werden.',
      one: '1 geteiltes Element konnte nicht übernommen werden.',
    );
    return '$_temp0';
  }

  @override
  String get shareTooLarge =>
      'Was du geteilt hast, ist größer als 2 GB und wurde nicht übernommen. Große Dateien lädst du unter „Dateien“ hoch.';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get editorDone => 'Fertig';

  @override
  String get editorSaved => 'Als neue Version gespeichert';

  @override
  String get editorUnsaved => 'Ungespeicherte Änderungen';

  @override
  String get editorDiscardTitle => 'Änderungen verwerfen?';

  @override
  String get editorDiscardMessage =>
      'Was du seit dem letzten Speichern geändert hast, geht verloren.';

  @override
  String get editorKeepEditing => 'Weiter bearbeiten';

  @override
  String get editorDiscard => 'Verwerfen';

  @override
  String get editorConflictTitle => 'Anderswo geändert';

  @override
  String editorConflictMessage(String name) {
    return '$name wurde geändert, seit du die Datei geöffnet hast. Trotzdem speichern? Die andere Fassung bleibt im Versionsverlauf.';
  }

  @override
  String get editorOverwrite => 'Trotzdem speichern';

  @override
  String get vaultNoMediaPreview =>
      'Videos und Audio aus einem Tresor lassen sich nicht direkt abspielen. Lade die Datei herunter, um sie abzuspielen.';

  @override
  String get shareLink => 'Teilen';

  @override
  String get newVault => 'Neuer Tresor';

  @override
  String get vaultLock => 'Sperren';

  @override
  String get vaultSubtitle =>
      'Ende-zu-Ende-verschlüsselt. Namen und Inhalte werden auf diesem Gerät verschlüsselt; NeoCloud kann sie nicht lesen.';

  @override
  String get vaultIntro =>
      'Ein Tresor ist ein Ordner, dessen Namen und Inhalte auf deinem Gerät mit einer Passphrase verschlüsselt werden, die nur du kennst.';

  @override
  String get vaultPassphrase => 'Passphrase';

  @override
  String get vaultPassphraseRepeat => 'Passphrase wiederholen';

  @override
  String get vaultNoRecovery =>
      'Die Passphrase lässt sich nicht wiederherstellen oder zurücksetzen, auch nicht durch NeoCloud. Vergisst du sie, sind die Dateien in diesem Tresor verloren.';

  @override
  String get vaultCreate => 'Tresor erstellen';

  @override
  String get vaultNameRequired => 'Gib dem Tresor einen Namen.';

  @override
  String vaultPassphraseTooShort(int count) {
    return 'Verwende mindestens $count Zeichen.';
  }

  @override
  String get vaultWrongPassphrase =>
      'Mit dieser Passphrase lässt sich der Tresor nicht öffnen.';

  @override
  String vaultLockedTitle(String name) {
    return '$name ist gesperrt';
  }

  @override
  String get vaultLockedSubtitle =>
      'Gib die Passphrase ein, um Dateien zu sehen und hinzuzufügen. Der Tresor bleibt entsperrt, bis du ihn sperrst oder NeoCloud schließt.';

  @override
  String get vaultUnlock => 'Entsperren';

  @override
  String shareLinkTitle(String name) {
    return '„$name“ teilen';
  }

  @override
  String get shareExpiry => 'Link läuft ab';

  @override
  String get shareExpiryNever => 'Nie';

  @override
  String get shareExpiryDay => '1 Tag';

  @override
  String get shareExpiryWeek => '7 Tage';

  @override
  String get shareExpiryMonth => '30 Tage';

  @override
  String get sharePasswordToggle => 'Mit Passwort schützen';

  @override
  String get sharePasswordHint =>
      'Besucher brauchen es, um den Link zu öffnen.';

  @override
  String get sharePassword => 'Link-Passwort';

  @override
  String get sharePasswordRequired =>
      'Gib ein Passwort ein oder schalte den Schutz aus.';

  @override
  String get shareAllowUpload => 'Hochladen erlauben';

  @override
  String get shareAllowUploadHint =>
      'Jeder mit dem Link kann Dateien in diesen Ordner legen.';

  @override
  String get shareCreate => 'Link erstellen';

  @override
  String get shareExpired => 'Abgelaufen';

  @override
  String get shareNeverExpires => 'Läuft nie ab';

  @override
  String shareExpiresOn(String date) {
    return 'Läuft ab am $date';
  }

  @override
  String get sharePasswordTag => 'Passwort';

  @override
  String get shareUploadTag => 'Hochladen erlaubt';

  @override
  String get shareFolderTag => 'Ordner';

  @override
  String get shareRevoke => 'Widerrufen';

  @override
  String shareRevokeConfirm(String name) {
    return 'Der Link zu $name funktioniert sofort für niemanden mehr.';
  }

  @override
  String get shareRevoked => 'Link widerrufen.';

  @override
  String get shareCopied => 'Link kopiert.';

  @override
  String get pageSharedLinks => 'Geteilte Links';

  @override
  String get pageSharedLinksDescription =>
      'Öffentliche Links zu deinen Dateien und Ordnern.';

  @override
  String get sharedLinksHint =>
      'Links erstellst du über die Aktionen einer Datei. Ein Widerruf gilt sofort.';

  @override
  String get sharedLinksEmpty => 'Noch keine geteilten Links.';

  @override
  String get pageCameraUpload => 'Kamera-Upload';

  @override
  String get pageCameraUploadDescription =>
      'Neue Fotos und Videos von diesem Telefon automatisch hochladen.';

  @override
  String get disconnect => 'Trennen';

  @override
  String get disconnectTitle => 'Dieses Gerät trennen?';

  @override
  String disconnectMessage(String server) {
    return 'Dieses Gerät verliert den Zugang zu $server und der Kamera-Upload wird ausgeschaltet. Zum erneuten Verbinden meldest du dich noch einmal an.';
  }

  @override
  String get syncChooseThisFolder => 'Diesen Ordner wählen';

  @override
  String get syncChoose => 'Wählen';

  @override
  String get syncNothingChosen => 'Noch nicht gewählt';

  @override
  String get cameraAccessTitle => 'Zugriff auf deine Fotos erlauben';

  @override
  String get cameraAccessMessage =>
      'NeoCloud liest neue Fotos und Videos aus deiner Mediathek, um sie in deine NeoCloud hochzuladen. Sonst verlässt nichts das Telefon. Im nächsten Schritt kannst du „Alle Fotos“ oder eine Auswahl erlauben.';

  @override
  String get cameraAccessDenied =>
      'NeoCloud hat keinen Zugriff auf deine Fotos. Erlaube ihn in den Systemeinstellungen, um den Kamera-Upload zu nutzen.';

  @override
  String get cameraUploadOn =>
      'Kamera-Upload ist aktiv. Neue Fotos werden ab jetzt hochgeladen.';

  @override
  String get cameraReconfirmTitle => 'Kamera-Upload wieder einschalten?';

  @override
  String cameraReconfirmMessage(String server) {
    return 'Der Kamera-Upload wurde ausgeschaltet, weil sich dieses Gerät abgemeldet oder mit einem anderen Server oder Konto verbunden hat. Fotos gehen erst an $server, wenn du ihn neu einrichtest.';
  }

  @override
  String get cameraReconfirmLater => 'Jetzt nicht';

  @override
  String get cameraReconfirmSetUp => 'Einrichten';

  @override
  String get cameraUploadFolder => 'Hochladen nach';

  @override
  String get cameraUploadEnable => 'Neue Fotos hochladen';

  @override
  String get cameraUploadEnableDescription =>
      'Fotos, die nach dem Einschalten aufgenommen werden; ältere bleiben nur auf dem Telefon.';

  @override
  String get cameraUploadWifiOnly => 'Nur über WLAN';

  @override
  String get cameraUploadVideos => 'Videos einbeziehen';

  @override
  String get cameraUploadStatus => 'Status';

  @override
  String get cameraUploadBackgroundHint =>
      'Im Hintergrund entscheidet das System, wann NeoCloud laufen darf: unter Android höchstens etwa stündlich, unter iOS einige Male am Tag. Beim Öffnen der App wird sofort hochgeladen.';

  @override
  String get cameraUploadOffState => 'Aus';

  @override
  String get cameraUploadFailedState => 'Letzter Lauf fehlgeschlagen';

  @override
  String get cameraUploadFailedHint =>
      'Prüfe das Netzwerk und ob NeoCloud deine Fotos noch lesen darf.';

  @override
  String cameraUploadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien hochgeladen',
      one: '1 Datei hochgeladen',
      zero: 'Noch nichts hochgeladen',
    );
    return '$_temp0';
  }

  @override
  String cameraUploadSince(String date) {
    return 'seit $date';
  }

  @override
  String cameraUploadLastRun(String date) {
    return 'zuletzt $date';
  }

  @override
  String get cameraUploadRunNow => 'Jetzt hochladen';

  @override
  String get cameraAccessSettings => 'Fotozugriff';

  @override
  String get cameraOpenSettings => 'Einstellungen öffnen';

  @override
  String get shareSummaryView =>
      'Alle mit diesem Link können ansehen und herunterladen';

  @override
  String get shareSummaryViewUpload =>
      'Alle mit diesem Link können ansehen, herunterladen und Dateien hinzufügen';

  @override
  String get shareSummaryUploadOnly =>
      'Alle mit diesem Link können Dateien hinzufügen, sehen aber nicht, was im Ordner liegt';

  @override
  String get shareSummaryPassword => 'Passwort nötig';

  @override
  String shareSummaryExpires(String date) {
    return 'läuft am $date ab';
  }

  @override
  String get shareSummaryNoExpiry => 'läuft nicht ab';

  @override
  String get shareSummaryExpired => 'abgelaufen';

  @override
  String get shareSummaryOneTime => 'Einmal-Link';

  @override
  String shareSummaryDownloadsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'noch $count Downloads',
      one: 'noch 1 Download',
    );
    return '$_temp0';
  }

  @override
  String get shareSummaryUsedUp => 'Download-Limit erreicht';

  @override
  String shareDownloadedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count× heruntergeladen',
      zero: 'Noch nicht heruntergeladen',
    );
    return '$_temp0';
  }

  @override
  String shareExpiresInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'läuft in $count Tagen ab',
      one: 'läuft morgen ab',
    );
    return '$_temp0';
  }

  @override
  String shareExpiresInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'läuft in $count Stunden ab',
      one: 'läuft in 1 Stunde ab',
      zero: 'läuft in der nächsten Stunde ab',
    );
    return '$_temp0';
  }

  @override
  String shareExpiredOn(String date) {
    return 'abgelaufen am $date';
  }

  @override
  String get shareModeTitle => 'Besucher können';

  @override
  String get shareModeView => 'Ansehen';

  @override
  String get shareModeViewUpload => 'Ansehen + hochladen';

  @override
  String get shareModeUploadOnly => 'Dateien anfordern';

  @override
  String get shareModeViewHint =>
      'Sehen, ansehen und herunterladen, was du teilst.';

  @override
  String get shareModeViewUploadHint =>
      'Zusätzlich Dateien in diesen Ordner legen. Nichts wird überschrieben.';

  @override
  String get shareModeUploadOnlyHint =>
      'Alle mit dem Link können Dateien in diesen Ordner hochladen, sehen aber nicht, was darin liegt.';

  @override
  String get shareExpiryCustom => 'Datum…';

  @override
  String get shareExpiryPick => 'Läuft ab am';

  @override
  String get sharePasswordGenerate => 'Erzeugen';

  @override
  String get sharePasswordCopy => 'Passwort kopieren';

  @override
  String get sharePasswordCopied => 'Passwort kopiert.';

  @override
  String get sharePasswordSendSeparately =>
      'Schicke das Passwort auf einem anderen Weg als den Link, z. B. telefonisch oder per anderem Messenger.';

  @override
  String sharePasswordTooShort(int count) {
    return 'Mindestens $count Zeichen.';
  }

  @override
  String get sharePasswordKeep =>
      'Leer lassen, um das bisherige Passwort zu behalten.';

  @override
  String get shareLimitTitle => 'Download-Limit';

  @override
  String get shareLimitNone => 'Kein Limit';

  @override
  String get shareLimitOnce => 'Einmalig';

  @override
  String get shareLimitCustom => 'Eigenes';

  @override
  String get shareLimitCount => 'Erlaubte Downloads';

  @override
  String get shareLimitHint =>
      'Jeder Datei- oder ZIP-Download zählt. Danach funktioniert der Link nicht mehr.';

  @override
  String get shareLimitInvalid => 'Gib eine Zahl von 1 bis 1.000.000 ein.';

  @override
  String get shareNote => 'Hinweis für Besucher (optional)';

  @override
  String get shareNoteHint => 'Wird auf der Freigabeseite angezeigt.';

  @override
  String get shareSave => 'Änderungen speichern';

  @override
  String get shareSaved => 'Link aktualisiert.';

  @override
  String get shareEdit => 'Link bearbeiten';

  @override
  String get shareNewLink => 'Neuer Link';

  @override
  String shareMoreLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count weitere aktive Links dafür unter Einstellungen › Geteilte Links.',
      one:
          '1 weiterer aktiver Link dafür unter Einstellungen › Geteilte Links.',
    );
    return '$_temp0';
  }

  @override
  String get shareGroupActive => 'Aktiv';

  @override
  String get shareGroupInactive => 'Abgelaufen oder aufgebraucht';

  @override
  String get shareNoteTag => 'Hinweis';

  @override
  String get shareModeFileRequestTag => 'Dateianfrage';

  @override
  String get shareExpiryInPast => 'Wähle ein Ablaufdatum in der Zukunft.';

  @override
  String get vaultShowPassphrase => 'Anzeigen oder verbergen';

  @override
  String get vaultGeneratePassphrase => 'Passphrase erzeugen';

  @override
  String get vaultGeneratedHint =>
      'Sechs zufällige Wörter. Schreib sie auf – der Tresor öffnet sich nur damit oder mit dem Wiederherstellungsschlüssel.';

  @override
  String get vaultCopyPassphrase => 'Passphrase kopieren';

  @override
  String get vaultStrengthTooWeak => 'Zu schwach';

  @override
  String get vaultStrengthWeak => 'Schwach';

  @override
  String get vaultStrengthGood => 'Gut';

  @override
  String get vaultStrengthStrong => 'Stark';

  @override
  String vaultStrengthLabel(String label) {
    return 'Stärke: $label';
  }

  @override
  String get vaultHintTooWeak =>
      'Leicht zu erraten. Füge Wörter oder Zeichen hinzu, vermeide Namen, Jahreszahlen und gängige Passwörter.';

  @override
  String get vaultHintGood =>
      'Gut. Länger ist stärker: vier oder mehr zusammenhanglose Wörter funktionieren gut.';

  @override
  String get vaultHintStrong => 'Starke Passphrase.';

  @override
  String get vaultWarningCallout =>
      'Nur du hast den Schlüssel. Wenn du Passphrase und Wiederherstellungsschlüssel verlierst, kann niemand – auch nicht NeoCloud – diesen Tresor wieder öffnen.';

  @override
  String get vaultNext => 'Weiter';

  @override
  String get vaultBack => 'Zurück';

  @override
  String get vaultStepDetails => 'Schritt 1 von 3 · Name und Passphrase';

  @override
  String get vaultStepRecovery =>
      'Schritt 2 von 3 · Wiederherstellungsschlüssel';

  @override
  String get vaultStepConfirm =>
      'Schritt 3 von 3 · Wiederherstellungsschlüssel prüfen';

  @override
  String get vaultRecoveryTitle => 'Wiederherstellungsschlüssel';

  @override
  String get vaultRecoveryIntro =>
      'Diese 24 Wörter öffnen den Tresor, falls du die Passphrase vergisst. Schreib sie auf oder drucke das Blatt aus und bewahre es sicher und offline auf.';

  @override
  String get vaultRecoveryDontStore =>
      'Speichere den Wiederherstellungsschlüssel nicht in NeoCloud. Wer ihn hat, kann den Tresor öffnen.';

  @override
  String get vaultRecoveryCopy => 'Wörter kopieren';

  @override
  String get vaultRecoveryDownload => 'Wiederherstellungsblatt herunterladen';

  @override
  String get vaultRecoverySaved =>
      'Ich habe den Wiederherstellungsschlüssel sicher aufbewahrt';

  @override
  String get vaultRecoveryCheckIntro =>
      'Gib diese Wörter aus deinem Wiederherstellungsschlüssel ein, um sicherzugehen, dass du ihn hast.';

  @override
  String vaultRecoveryWordNumber(String number) {
    return 'Wort $number';
  }

  @override
  String get vaultRecoveryCheckWrong =>
      'Das passt nicht zum Wiederherstellungsschlüssel. Prüfe, was du aufbewahrt hast.';

  @override
  String get vaultSheetTitle => 'NeoCloud-Tresor – Wiederherstellungsschlüssel';

  @override
  String vaultSheetVault(String name) {
    return 'Tresor: $name';
  }

  @override
  String vaultSheetServer(String server) {
    return 'Server: $server';
  }

  @override
  String vaultSheetCreated(String date) {
    return 'Erstellt: $date';
  }

  @override
  String get vaultSheetUse =>
      'Falls du die Passphrase vergisst: Öffne den Tresor in NeoCloud, wähle „Passphrase vergessen?“ und gib diese 24 Wörter in der Reihenfolge ein.';

  @override
  String get vaultSheetKeep =>
      'Bewahre dieses Blatt offline auf, z. B. ausgedruckt bei deinen wichtigen Unterlagen. Speichere es nicht in NeoCloud. Wer diese Wörter hat, kann den Tresor öffnen.';

  @override
  String get vaultRecoveryCopied =>
      'Wiederherstellungswörter kopiert. Füge sie offline ein und leere die Zwischenablage.';

  @override
  String get vaultForgot => 'Passphrase vergessen?';

  @override
  String get vaultRecoverTitle => 'Passphrase zurücksetzen';

  @override
  String get vaultRecoverIntro =>
      'Gib die 24 Wörter des Wiederherstellungsschlüssels ein, den du beim Erstellen des Tresors gesichert hast, und wähle eine neue Passphrase.';

  @override
  String get vaultRecoverWords => 'Wiederherstellungsschlüssel (24 Wörter)';

  @override
  String vaultRecoverWordCount(int count) {
    return '$count von 24 Wörtern';
  }

  @override
  String vaultRecoverUnknownWord(String number) {
    return 'Wort $number ist kein Wiederherstellungswort. Prüfe die Schreibweise.';
  }

  @override
  String get vaultRecoverChecksum =>
      'Diese Wörter ergeben keinen gültigen Wiederherstellungsschlüssel. Prüfe Reihenfolge und Schreibweise.';

  @override
  String get vaultRecoverWordsOk =>
      'Wiederherstellungsschlüssel sieht richtig aus.';

  @override
  String get vaultRecoverMismatch =>
      'Dieser Wiederherstellungsschlüssel gehört zu einem anderen Tresor.';

  @override
  String get vaultNewPassphrase => 'Neue Passphrase';

  @override
  String get vaultRecoverSubmit => 'Zurücksetzen und entsperren';

  @override
  String get vaultRecovered =>
      'Neue Passphrase gesetzt. Der Tresor ist entsperrt; dein Wiederherstellungsschlüssel bleibt gleich.';

  @override
  String get vaultShowRecovery => 'Wiederherstellungsschlüssel anzeigen';

  @override
  String get vaultShowRecoveryIntro =>
      'Gib die Passphrase des Tresors ein, um den Wiederherstellungsschlüssel zu sehen.';

  @override
  String get vaultBanner =>
      'Keine Vorschau, Suche oder Freigaben in Tresoren – mit Absicht. Namen und Inhalte werden vor dem Hochladen auf diesem Gerät verschlüsselt.';

  @override
  String get vaultUnlocking => 'Wird entsperrt…';

  @override
  String get vaultConvertAction => 'In Tresor umwandeln…';

  @override
  String get vaultConvertResumeAction => 'Umwandlung in Tresor fortsetzen…';

  @override
  String vaultConvertTitle(String name) {
    return '„$name“ in einen Tresor umwandeln';
  }

  @override
  String get vaultConvertIntro =>
      'Alles in diesem Ordner wird auf diesem Gerät verschlüsselt und in einen neuen Tresor kopiert, den nur du öffnen kannst.';

  @override
  String get vaultConvertStepCopy =>
      'Jede Datei wird heruntergeladen, hier verschlüsselt und wieder hochgeladen. Große Ordner brauchen eine Weile; du kannst anhalten und später weitermachen.';

  @override
  String get vaultConvertStepPassphrase =>
      'Du wählst eine Passphrase und bekommst einen Wiederherstellungsschlüssel. Ohne einen von beiden kann niemand diese Dateien je wieder öffnen, auch NeoCloud nicht.';

  @override
  String get vaultConvertStepTrash =>
      'Erst wenn jede Datei sicher im Tresor ist, kommt der ursprüngliche Ordner in den Papierkorb. Lösche ihn dort für vollen Schutz.';

  @override
  String vaultConvertSummary(int files, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: '$files Dateien',
      one: '1 Datei',
      zero: 'Keine Dateien',
    );
    return '$_temp0 · $size';
  }

  @override
  String get vaultConvertTrashSpace =>
      'Bis du den Papierkorb leerst, zählen die Originale weiter zu deinem Speicher.';

  @override
  String vaultConvertNoSpace(String needed, String free) {
    return 'Für die verschlüsselte Kopie ist nicht genug Platz: Sie braucht $needed, frei sind $free. Schaffe Platz oder bitte um mehr Speicher.';
  }

  @override
  String get vaultConvertStart => 'Passphrase wählen';

  @override
  String get vaultConvertRefusedTitle =>
      'Dieser Ordner kann kein Tresor werden';

  @override
  String get vaultConvertProblemShared =>
      'Er ist mit anderen geteilt, die den Zugriff verlieren würden. Beende zuerst die Freigabe.';

  @override
  String get vaultConvertProblemLink =>
      'Er oder etwas darin hat einen öffentlichen Link. Entferne zuerst den Link.';

  @override
  String get vaultConvertProblemContainsVault =>
      'Er enthält schon einen Tresor, und Tresore können nicht in anderen Tresoren liegen.';

  @override
  String get vaultConvertProblemInVault => 'Er liegt schon in einem Tresor.';

  @override
  String get vaultConvertProblemOther =>
      'Er kann gerade nicht umgewandelt werden.';

  @override
  String vaultConvertProgressTitle(String name) {
    return '„$name“ wird umgewandelt';
  }

  @override
  String vaultConvertProgressFiles(int done, int total) {
    return '$done von $total Dateien';
  }

  @override
  String vaultConvertProgressBytes(String done, String total) {
    return '$done von $total';
  }

  @override
  String get vaultConvertFinishing => 'Wird geprüft und abgeschlossen…';

  @override
  String get vaultConvertKeepOpen =>
      'Lass das hier offen, bis es fertig ist. Schließt sich die App, wähle beim Ordner wieder „In Tresor umwandeln…“, um weiterzumachen.';

  @override
  String get vaultConvertStop => 'Anhalten';

  @override
  String vaultConvertDoneTitle(String name) {
    return '„$name“ ist jetzt ein Tresor';
  }

  @override
  String get vaultConvertDoneBody =>
      'Die ursprünglichen Dateien liegen im Papierkorb. Bis du sie dort löschst, lassen sie sich ohne Passphrase öffnen.';

  @override
  String vaultConvertDoneSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien, die nicht kopiert werden konnten, liegen',
      one: '1 Datei, die nicht kopiert werden konnte, liegt',
    );
    return '$_temp0 mit den Originalen im Papierkorb.';
  }

  @override
  String get vaultConvertOpenVault => 'Tresor öffnen';

  @override
  String get vaultConvertStoppedTitle => 'Umwandlung angehalten';

  @override
  String get vaultConvertStoppedBody =>
      'Dein ursprünglicher Ordner ist unverändert. Der teilweise gefüllte Tresor bleibt daneben; wähle beim Ordner „In Tresor umwandeln…“, um weiterzumachen, oder lösche den Tresor.';

  @override
  String get vaultConvertOffline =>
      'Die Verbindung ist weg. Dein ursprünglicher Ordner ist unverändert; mach weiter, sobald du wieder online bist.';

  @override
  String get vaultConvertQuota =>
      'Dein Speicher ist voll. Dein ursprünglicher Ordner ist unverändert; schaffe Platz und mach dann weiter.';

  @override
  String get vaultConvertChanging =>
      'Dateien im Ordner ändern sich laufend. Warte, bis sie fertig sind, und mach dann weiter.';

  @override
  String get vaultConvertVerifyFailed =>
      'Eine Datei ließ sich aus dem Tresor nicht korrekt zurücklesen, deshalb bleiben die Originale, wo sie sind. Versuch es noch einmal; passiert es wieder, lösche den Tresor.';

  @override
  String vaultConvertError(String error) {
    return 'Etwas ist schiefgegangen: $error. Dein ursprünglicher Ordner ist unverändert.';
  }

  @override
  String get vaultConvertFailedTitle =>
      'Einige Dateien konnten nicht kopiert werden';

  @override
  String vaultConvertFailedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien konnten nicht kopiert werden',
      one: '1 Datei konnte nicht kopiert werden',
    );
    return '$_temp0; alles andere ist im Tresor. Versuch es noch einmal oder schließe ohne sie ab: Sie kommen mit den anderen Originalen in den Papierkorb.';
  }

  @override
  String get vaultConvertRetry => 'Noch einmal versuchen';

  @override
  String get vaultConvertFinishAnyway => 'Ohne sie abschließen';

  @override
  String get vaultConvertContinue => 'Weiter';

  @override
  String get vaultConvertLater => 'Später';

  @override
  String get vaultConvertResumeIntro =>
      'Die Umwandlung dieses Ordners wurde schon begonnen. Gib die Passphrase des Tresors ein, um weiterzumachen.';

  @override
  String get vaultConvertForget => 'Neu beginnen';

  @override
  String get vaultConvertForgetNote =>
      'Beim Neubeginn bleibt der teilweise gefüllte Tresor bestehen; lösche ihn selbst, wenn du ihn nicht brauchst.';

  @override
  String get securityChecklistTitle => 'Server wiederherstellbar machen';

  @override
  String get securityChecklistSubtitle =>
      'Drei Dinge, die entscheiden, ob deine Dateien eine verlorene Platte oder einen verlorenen Server überstehen.';

  @override
  String get securityMasterKeyItem => 'Master-Key exportiert';

  @override
  String get securityMasterKeyItemHint =>
      'Alle Dateien und Backups sind damit verschlüsselt. Bewahre eine Kopie offline auf, außerhalb dieses Servers.';

  @override
  String get securityBackupTargetItem => 'Backup-Ziel eingerichtet';

  @override
  String get securityBackupTargetItemHint =>
      'Ein zweiter Ort – andere Platte, SFTP, S3 oder WebDAV –, der eine verschlüsselte Kopie bekommt.';

  @override
  String get securityBackupVerifiedItem => 'Backup geprüft';

  @override
  String get securityBackupVerifiedItemHint =>
      'Eine Probe-Wiederherstellung des letzten Snapshots hat geklappt.';

  @override
  String get securityBackupRanItem => 'Ein Backup ist erfolgreich gelaufen';

  @override
  String get securityExportKey => 'Master-Key exportieren';

  @override
  String get securitySetUpBackup => 'Backups einrichten';

  @override
  String get securityVerifyNow => 'Jetzt prüfen';

  @override
  String get securityVerifyOk => 'Backup geprüft.';

  @override
  String securityVerifyFailed(String error) {
    return 'Prüfung fehlgeschlagen: $error';
  }

  @override
  String get securityDone => 'Erledigt';

  @override
  String get securityOpen => 'Offen';

  @override
  String get securityBanner =>
      'Exportiere den Master-Key und bewahre ihn offline auf. Ohne ihn lassen sich Dateien und Backups nicht entschlüsseln, wenn dieser Server verloren geht.';

  @override
  String get securityKeyStored =>
      'Ich habe den Master-Key sicher außerhalb dieses Servers aufbewahrt';

  @override
  String get securityKeyDownload => 'Als Datei herunterladen';

  @override
  String get securityDatabaseOk => 'OK';

  @override
  String get securityDatabasePending => 'Wird geprüft…';

  @override
  String get securityDatabaseDamaged => 'Beschädigt';

  @override
  String securityDatabaseCheckedAt(String date) {
    return 'geprüft $date';
  }

  @override
  String securityDamagedBlobs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count beschädigte Dateien bei der Hintergrundprüfung gefunden',
      one: '1 beschädigte Datei bei der Hintergrundprüfung gefunden',
    );
    return '$_temp0';
  }

  @override
  String get securityDiskFull =>
      'NeoCloud hat gerade keinen Platz mehr, daher wurde nichts gespeichert. Versuch es später noch einmal oder wende dich an die Person, die sie betreibt.';

  @override
  String get securityServerStopping =>
      'NeoCloud startet neu. Versuch es gleich noch einmal.';

  @override
  String get filesFavoritesEmpty => 'Noch keine Favoriten';

  @override
  String get filesFavoritesEmptySubtitle =>
      'Markiere oft genutzte Dateien und Ordner mit einem Stern – sie erscheinen dann hier.';

  @override
  String get filesFavoritesSubtitle =>
      'Dateien und Ordner, die du mit einem Stern markiert hast.';

  @override
  String get filesNavFavorites => 'Favoriten';

  @override
  String filesTrashExpiresIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'wird in $days Tagen endgültig gelöscht',
      one: 'wird in 1 Tag endgültig gelöscht',
      zero: 'wird heute endgültig gelöscht',
    );
    return '$_temp0';
  }

  @override
  String filesAndMore(String names, int count) {
    return '$names und $count weitere';
  }

  @override
  String filesCut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Elemente ausgeschnitten · in einem anderen Ordner einfügen',
      one: '1 Element ausgeschnitten · in einem anderen Ordner einfügen',
    );
    return '$_temp0';
  }

  @override
  String get filesCutAction => 'Ausschneiden';

  @override
  String get filesFavorite => 'Favorit';

  @override
  String filesFavoriteFailed(String names) {
    return 'Stern für $names konnte nicht geändert werden.';
  }

  @override
  String get filesKindFolder => 'Ordner';

  @override
  String filesModifiedOn(String date) {
    return 'geändert am $date';
  }

  @override
  String get filesModifiedToday => 'heute geändert';

  @override
  String get filesModifiedYesterday => 'gestern geändert';

  @override
  String filesMoveFailed(String names, String folder) {
    return '$names konnte nicht nach „$folder“ verschoben werden.';
  }

  @override
  String filesPasteHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente hier einfügen',
      one: '1 Element hier einfügen',
    );
    return '$_temp0';
  }

  @override
  String filesRenameFailed(String name) {
    return '„$name“ konnte nicht umbenannt werden.';
  }

  @override
  String filesRestoreFailed(String names) {
    return '$names konnte nicht wiederhergestellt werden.';
  }

  @override
  String get filesShortcutsHint =>
      '? zeigt die Tastenkürzel · Strg/⌘+K öffnet die Befehle · Elemente auf einen Ordner ziehen, um sie zu verschieben';

  @override
  String get filesStar => 'Zu Favoriten';

  @override
  String filesStarred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente zu Favoriten hinzugefügt',
      one: 'Zu Favoriten hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String filesTrashFailed(String names) {
    return '$names konnte nicht in den Papierkorb verschoben werden.';
  }

  @override
  String filesUndoFailed(String names) {
    return 'Rückgängig machen für $names fehlgeschlagen.';
  }

  @override
  String get filesUnstar => 'Aus Favoriten entfernen';

  @override
  String filesUnstarred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente aus Favoriten entfernt',
      one: 'Aus Favoriten entfernt',
    );
    return '$_temp0';
  }

  @override
  String get filesWelcomeTitle => 'Willkommen in deiner Cloud';

  @override
  String get filesWelcomeUploadBody =>
      'Lade Dateien hoch oder zieh sie irgendwo auf diese Seite.';

  @override
  String get filesWelcomeUploadBodyPhone =>
      'Lade Dateien mit der Plus-Schaltfläche hoch oder schalte den Kamera-Upload ein.';

  @override
  String get filesWelcomeDesktopBody =>
      'Halte einen Ordner auf deinem Computer synchron.';

  @override
  String get filesWelcomeDesktopAction => 'App holen';

  @override
  String get filesWelcomeKeyBody =>
      'Ohne ihn kann ein wiederhergestellter Server keine Datei lesen. Bewahre ihn sicher auf.';

  @override
  String get filesWelcomeKeyAction => 'Verwaltung öffnen';

  @override
  String get paletteActions => 'Aktionen';

  @override
  String get paletteFolders => 'Gehe zu Ordner';

  @override
  String get paletteHint => 'Befehl, Ordner oder Seite eingeben';

  @override
  String get paletteNothing => 'Keine Treffer.';

  @override
  String get palettePlaces => 'Orte';

  @override
  String get paletteRecent => 'Zuletzt geöffnet';

  @override
  String get paletteSearchFiles => 'Dateien durchsuchen';

  @override
  String get paletteShortcuts => 'Tastenkürzel';

  @override
  String get paletteTitle => 'Befehlspalette';

  @override
  String get paletteShortcutClear => 'Auswahl oder Suche leeren';

  @override
  String get paletteShortcutCutPaste =>
      'Ausschneiden und in anderen Ordner einfügen';

  @override
  String get paletteShortcutExtend => 'Auswahl erweitern';

  @override
  String get paletteShortcutHomeEnd => 'Erstes oder letztes Element';

  @override
  String get paletteShortcutMove => 'Zwischen Elementen wechseln';

  @override
  String get paletteShortcutSelectAll => 'Alles auswählen';

  @override
  String get paletteShortcutToggle => 'Auswählen oder abwählen';

  @override
  String get paletteShortcutTypeAhead =>
      'Zu einem Namen springen, indem man ihn tippt';

  @override
  String get searchAny => 'Alle';

  @override
  String get searchClearFilters => 'Filter zurücksetzen';

  @override
  String get searchEmptyHint =>
      'Versuche weniger Wörter, andere Filter oder alle Ordner.';

  @override
  String get searchEverywhere => 'Alle Ordner durchsuchen';

  @override
  String get searchLookInTrash => 'Im Papierkorb nachsehen';

  @override
  String get searchModified => 'Geändert';

  @override
  String get searchModifiedDay => 'Letzte 24 Stunden';

  @override
  String get searchModifiedWeek => 'Letzte 7 Tage';

  @override
  String get searchModifiedMonth => 'Letzte 30 Tage';

  @override
  String get searchModifiedYear => 'Letztes Jahr';

  @override
  String get searchNothingFiltered => 'Nichts passt zu diesen Filtern.';

  @override
  String get searchOpenFolder => 'Enthaltenden Ordner öffnen';

  @override
  String searchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Treffer',
      one: '1 Treffer',
      zero: 'Keine Treffer',
    );
    return '$_temp0';
  }

  @override
  String get searchSize => 'Größe';

  @override
  String get searchSize10m => 'Über 10 MB';

  @override
  String get searchSize100m => 'Über 100 MB';

  @override
  String get searchSize1g => 'Über 1 GB';

  @override
  String get searchThisFolder => 'Dieser Ordner';

  @override
  String get searchType => 'Typ';

  @override
  String get searchTypeArchives => 'Archive';

  @override
  String get searchTypeAudio => 'Audio';

  @override
  String get searchTypeDocuments => 'Dokumente';

  @override
  String get searchTypeFolders => 'Ordner';

  @override
  String get searchTypeImages => 'Bilder';

  @override
  String get searchTypePdf => 'PDFs';

  @override
  String get searchTypeVideos => 'Videos';

  @override
  String get storageAlmostFull => 'Fast voll';

  @override
  String get storageByType => 'Nach Typ';

  @override
  String get storageDetailsUnavailable =>
      'Eine genaue Aufschlüsselung ist gerade nicht verfügbar.';

  @override
  String storageDuplicateGroup(int count, String size) {
    return '$count identische Kopien · je $size';
  }

  @override
  String get storageDuplicates => 'Duplikate';

  @override
  String get storageKeepNewest => 'Neueste behalten';

  @override
  String get storageLargest => 'Größte Dateien';

  @override
  String get storageNewest => 'Neueste';

  @override
  String get storageNoDuplicates => 'Keine identischen Dateien gefunden.';

  @override
  String storageReclaimable(String size) {
    return '$size freigebbar';
  }

  @override
  String get storageTypeOther => 'Sonstiges';

  @override
  String get storageTypeVaults => 'Tresore';

  @override
  String get undoAction => 'Rückgängig';

  @override
  String undoMoved(int count, String folder) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente nach „$folder“ verschoben',
      one: '1 Element nach „$folder“ verschoben',
    );
    return '$_temp0';
  }

  @override
  String undoRenamed(String name) {
    return 'Umbenannt in „$name“';
  }

  @override
  String undoRestored(String name) {
    return '„$name“ wiederhergestellt';
  }

  @override
  String undoTrashed(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente in den Papierkorb verschoben',
      one: '„$name“ in den Papierkorb verschoben',
    );
    return '$_temp0';
  }

  @override
  String uploadAnnounceFailed(String name) {
    return 'Upload fehlgeschlagen: $name';
  }

  @override
  String uploadAnnounceFinishedWithFailures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uploads fertig, $count fehlgeschlagen',
      one: 'Uploads fertig, 1 fehlgeschlagen',
    );
    return '$_temp0';
  }

  @override
  String uploadConflictApplyToAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Für alle $count verbleibenden Uploads übernehmen',
      one: 'Für den 1 verbleibenden Upload übernehmen',
    );
    return '$_temp0';
  }

  @override
  String get uploadConflictExisting => 'SCHON VORHANDEN';

  @override
  String get uploadConflictIncoming => 'NEUER UPLOAD';

  @override
  String uploadConflictKeepBothAs(String name) {
    return 'Beide behalten speichert die neue Datei als „$name“.';
  }

  @override
  String get uploadDismiss => 'Verwerfen';

  @override
  String uploadEtaHours(int count) {
    return 'etwa $count h';
  }

  @override
  String uploadEtaMinutes(int count) {
    return 'etwa $count Min.';
  }

  @override
  String get uploadEtaUnderMinute => 'unter einer Minute';

  @override
  String get uploadFinalizing => 'Wird abgeschlossen…';

  @override
  String uploadInterrupted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Uploads wurden unterbrochen',
      one: '1 Upload wurde unterbrochen',
    );
    return '$_temp0';
  }

  @override
  String get uploadInterruptedHint =>
      'Wähle dieselben Dateien erneut, um dort weiterzumachen, wo sie aufgehört haben.';

  @override
  String get uploadPause => 'Pausieren';

  @override
  String get uploadPauseAll => 'Alle pausieren';

  @override
  String get uploadPaused => 'Pausiert';

  @override
  String uploadProgressCount(int done, int total) {
    return '$done von $total';
  }

  @override
  String get uploadResume => 'Fortsetzen';

  @override
  String get uploadResumeAll => 'Alle fortsetzen';

  @override
  String get uploadResumeReselect => 'Fortsetzen (Dateien neu wählen)';

  @override
  String get uploadWaitingForConnection => 'Warte auf Verbindung';

  @override
  String get cameraStatusOff => 'Aus';

  @override
  String get cameraStatusUpToDate => 'Aktuell';

  @override
  String cameraStatusUploading(int current, int total) {
    return 'Lädt $current von $total hoch';
  }

  @override
  String cameraStatusPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien warten',
      one: '1 Datei wartet',
    );
    return '$_temp0';
  }

  @override
  String get cameraStatusWaitingWifi => 'Wartet auf WLAN';

  @override
  String get cameraStatusWaitingCharger => 'Wartet aufs Laden';

  @override
  String get cameraStatusLimited => 'Eingeschränkter Fotozugriff';

  @override
  String get cameraStatusNoAccess => 'Kein Fotozugriff';

  @override
  String get cameraStatusNoFolder => 'Kein Ordner gewählt';

  @override
  String get cameraStatusUnreachable => 'NeoCloud nicht erreichbar';

  @override
  String get cameraStatusSignedOut => 'Abgemeldet';

  @override
  String get cameraStatusServerFull => 'NeoCloud ist voll';

  @override
  String cameraStatusFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fehlgeschlagen',
      one: '1 fehlgeschlagen',
    );
    return '$_temp0';
  }

  @override
  String get cameraCountOnPhone => 'Auf dem Telefon';

  @override
  String get cameraCountBackedUp => 'Gesichert';

  @override
  String get cameraCountPending => 'Ausstehend';

  @override
  String get cameraCountFailed => 'Fehlgeschlagen';

  @override
  String cameraWaitingCloud(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warten auf iCloud',
      one: '1 wartet auf iCloud',
    );
    return '$_temp0';
  }

  @override
  String get cameraBackupTitle => 'Fotosicherung';

  @override
  String get cameraBackupEnableDescription =>
      'Sichert die Fotos auf diesem Telefon in NeoCloud. Auf dem Telefon wird nie etwas gelöscht.';

  @override
  String get cameraScopeTitle => 'Was soll gesichert werden?';

  @override
  String get cameraScopeNew => 'Nur neue Fotos';

  @override
  String get cameraScopeNewHint => 'Fotos und Videos ab jetzt.';

  @override
  String cameraScopeEverything(int count, String size) {
    return 'Alles ($count Elemente, etwa $size)';
  }

  @override
  String cameraScopeEverythingCount(int count) {
    return 'Alles ($count Elemente)';
  }

  @override
  String get cameraScopeEverythingHint =>
      'Deine ganze Mediathek, neueste zuerst. Der erste Durchlauf dauert eine Weile.';

  @override
  String get cameraScopeCounting => 'Mediathek wird gezählt…';

  @override
  String get cameraScopeSetting => 'Sichern';

  @override
  String get cameraScopeNewShort => 'Nur neue';

  @override
  String get cameraScopeEverythingShort => 'Alles';

  @override
  String get cameraChargingOnly => 'Nur beim Laden';

  @override
  String get cameraChargingHint =>
      'Im Hintergrund wartet Android aufs Ladekabel. iOS verrät das Apps nicht; dort wird gesichert, wenn du NeoCloud öffnest oder „Jetzt sichern“ tippst.';

  @override
  String get cameraVideosWifiOnly => 'Videos nur im WLAN';

  @override
  String get cameraVideosWifiOnlyHint =>
      'Fotos dürfen mobile Daten nutzen, Videos warten aufs WLAN.';

  @override
  String get cameraSkipSimilar =>
      'Fotos überspringen, die fast gleich sind wie welche, die du schon in NeoCloud hast';

  @override
  String get cameraLimitedMessage =>
      'NeoCloud sieht nur die ausgewählten Fotos. Die anderen werden nicht gesichert.';

  @override
  String get cameraAllowFullAccess => 'Vollen Zugriff erlauben';

  @override
  String get cameraIosBackgroundTip =>
      'iOS führt Hintergrundaufgaben selten aus. Öffne NeoCloud ab und zu, am besten im WLAN und beim Laden.';

  @override
  String get backgroundNotificationChannel => 'Fortschritt der Sicherung';

  @override
  String backgroundNotificationProgress(int current, int total) {
    return 'Sichere $current von $total';
  }

  @override
  String get backgroundNotificationPause => 'Pausieren';

  @override
  String get backgroundNotificationChecking => 'Suche nach neuen Fotos';

  @override
  String get backgroundCameraPaused => 'Pausiert';

  @override
  String get backgroundTitle => 'Sicherung am Laufen halten';

  @override
  String get backgroundIntroAndroid =>
      'Der Kamera-Upload läuft weiter, während NeoCloud geschlossen ist. Um Akku zu sparen, stoppen Android und der Hersteller deines Telefons Apps im Hintergrund; diese Einstellungen halten NeoCloud am Laufen.';

  @override
  String get backgroundIntroIos =>
      'iOS entscheidet, wann NeoCloud im Hintergrund laufen darf: ein paar Mal am Tag, meist nachts am Ladegerät. Diese Einstellungen geben ihm jede Gelegenheit dazu.';

  @override
  String get backgroundStatusGranted => 'Erteilt';

  @override
  String get backgroundStatusNeeded => 'Erforderlich';

  @override
  String get backgroundStatusRecommended => 'Empfohlen';

  @override
  String get backgroundStatusOff => 'Aus';

  @override
  String get backgroundPhotosTitle => 'Fotos und Videos';

  @override
  String get backgroundPhotosDetail =>
      'Zugriff auf die ganze Mediathek, nicht nur auf ausgewählte Fotos, damit jedes neue Foto gesichert wird.';

  @override
  String get backgroundBatteryTitle => 'Uneingeschränkter Akku';

  @override
  String get backgroundBatteryDetail =>
      'Lässt Android NeoCloud im Hintergrund laufen und eine Sicherung kurz nach jedem Foto starten.';

  @override
  String backgroundManufacturerTitle(String maker) {
    return 'Einstellungen von $maker';
  }

  @override
  String backgroundManufacturerDetail(String maker) {
    return '$maker stoppt Apps im Hintergrund zusätzlich zu Android. Ändere diese Einstellungen, damit NeoCloud weiterläuft:';
  }

  @override
  String get backgroundManufacturerGuide =>
      'Anleitung für dein Telefon auf dontkillmyapp.com';

  @override
  String get backgroundNotificationsTitle => 'Mitteilungen';

  @override
  String get backgroundNotificationsDetailAndroid =>
      'Zeigt den Fortschritt der Sicherung, mit einer Pause-Taste.';

  @override
  String get backgroundNotificationsDetailIos =>
      'Damit NeoCloud dir Bescheid geben kann, wenn die Sicherung dich braucht.';

  @override
  String get backgroundDataTitle => 'Hintergrunddaten';

  @override
  String get backgroundDataDetail =>
      'Der Datensparmodus blockiert Uploads, solange NeoCloud geschlossen ist, außer NeoCloud darf Daten uneingeschränkt nutzen.';

  @override
  String get backgroundRefreshTitle => 'Hintergrundaktualisierung';

  @override
  String get backgroundRefreshDetail =>
      'Ohne sie führt iOS NeoCloud nie im Hintergrund aus.';

  @override
  String get backgroundRefreshRestricted =>
      'Durch Bildschirmzeit oder ein Geräteprofil ausgeschaltet; nur dort lässt sie sich wieder einschalten.';

  @override
  String get backgroundLowPowerTitle => 'Stromsparmodus';

  @override
  String get backgroundLowPowerDetail =>
      'Solange er an ist, pausiert iOS Hintergrundaufgaben. Schalte ihn unter Einstellungen › Batterie aus, damit eine Sicherung laufen kann.';

  @override
  String get backgroundSwipeHint =>
      'Wische NeoCloud nicht im App-Umschalter weg: iOS stoppt dann seine Hintergrundaufgaben, bis du die App wieder öffnest.';

  @override
  String get backgroundAllow => 'Erlauben';

  @override
  String get backgroundAllowAll => 'Alle erlauben';

  @override
  String get backgroundOpenSettings => 'Einstellungen öffnen';

  @override
  String get backgroundNotNow => 'Jetzt nicht';

  @override
  String get backgroundBannerTitle =>
      'Sicherung läuft im Hintergrund womöglich nicht';

  @override
  String get backgroundBannerMissing =>
      'Etwas, das NeoCloud für den Hintergrund braucht, ist ausgeschaltet.';

  @override
  String backgroundBannerStale(String date) {
    return 'Keine vollständige Sicherung seit $date. Das System stoppt NeoCloud im Hintergrund vermutlich.';
  }

  @override
  String get backgroundBannerFix => 'Einstellungen prüfen';

  @override
  String get backgroundReliabilityTitle => 'Zuverlässigkeit im Hintergrund';

  @override
  String get backgroundReliabilityAllSet =>
      'Alles, was NeoCloud braucht, ist eingestellt.';

  @override
  String backgroundReliabilityOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einstellungen zu prüfen',
      one: '1 Einstellung zu prüfen',
    );
    return '$_temp0';
  }

  @override
  String get backgroundReliabilityCheck => 'Prüfen';

  @override
  String get backgroundStepSamsungUnrestricted =>
      'Einstellungen › Apps › NeoCloud › Akku › Nicht eingeschränkt';

  @override
  String get backgroundStepSamsungNeverSleeping =>
      'Einstellungen › Akku › Einschränkungen der Hintergrundnutzung › Nie in Standby versetzte Apps › NeoCloud hinzufügen';

  @override
  String get backgroundStepXiaomiAutostart =>
      'Einstellungen › Apps › Apps verwalten › NeoCloud › Autostart einschalten';

  @override
  String get backgroundStepXiaomiNoRestrictions =>
      'Einstellungen › Apps › Apps verwalten › NeoCloud › Energiesparmodus › Keine Einschränkungen';

  @override
  String get backgroundStepHuaweiAppLaunch =>
      'Einstellungen › Akku › App-Start › NeoCloud › Manuell verwalten, mit Automatischem Start, Sekundärem Start und Im Hintergrund ausführen an';

  @override
  String get backgroundStepOppoBatteryUsage =>
      'Einstellungen › Apps › NeoCloud › Akkunutzung › Hintergrundaktivität und automatischen Start erlauben';

  @override
  String get backgroundStepOppoDontOptimise =>
      'Einstellungen › Akku › Akkuoptimierung › NeoCloud › Nicht optimieren';

  @override
  String get backgroundStepVivoBackgroundPower =>
      'Einstellungen › Akku › Verwaltung des Hintergrundverbrauchs › NeoCloud › Erlauben';

  @override
  String get backgroundStepVivoAutostart =>
      'i Manager › App-Manager › Autostart-Manager › NeoCloud einschalten';

  @override
  String get backgroundStepAsusAutostart =>
      'Mobile Manager › PowerMaster › Autostart-Manager › NeoCloud › Erlauben';

  @override
  String get backgroundStepLockInRecents =>
      'Öffne die zuletzt verwendeten Apps und sperre NeoCloud dort, damit es beim Aufräumen weiterläuft';

  @override
  String get cameraBackUpNow => 'Jetzt sichern';

  @override
  String get cameraRetryFailed => 'Fehlgeschlagene wiederholen';

  @override
  String get cameraExportLog => 'Upload-Protokoll exportieren';

  @override
  String get cameraLogTitle => 'Upload-Protokoll';

  @override
  String get cameraLogEmpty => 'Noch nichts protokolliert.';

  @override
  String get cameraListEmpty => 'Nichts vorhanden.';

  @override
  String get cameraReasonWifi => 'wartet auf WLAN';

  @override
  String get cameraReasonIcloud => 'wartet auf iCloud';

  @override
  String get cameraReasonNotAvailable =>
      'das System konnte die Datei nicht liefern';

  @override
  String get cameraReasonSimilar =>
      'ähnlich wie ein Foto, das schon in NeoCloud ist';

  @override
  String cameraAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Versuche',
      one: '1 Versuch',
    );
    return '$_temp0';
  }

  @override
  String get cameraNeverRun => 'Noch nicht gelaufen';

  @override
  String get cameraUnnamed => 'Noch nicht gelesen';

  @override
  String get cameraOptions => 'Optionen';

  @override
  String mobilePermissionsSet(int granted, int total) {
    return '$granted von $total erledigt';
  }

  @override
  String mobilePermissionStep(int step, int total) {
    return 'Schritt $step von $total';
  }

  @override
  String mobileQrLoginExpiresAt(String time) {
    return 'Läuft ab $time';
  }

  @override
  String get mobileRecentServers => 'Zuletzt verwendet';

  @override
  String get mobileForgetServer => 'Vergessen';

  @override
  String get filesQuickAccess => 'Schnellzugriff';

  @override
  String get filesMoreActions => 'Weitere Aktionen';

  @override
  String get filesMenuShare => 'Teilen und senden';

  @override
  String get filesMenuOrganize => 'Organisieren';

  @override
  String get filesMenuSign => 'Signieren';

  @override
  String filesMemberRemoveConfirm(String name, String item) {
    return '$name kann „$item“ danach nicht mehr öffnen.';
  }

  @override
  String get done => 'Fertig';

  @override
  String deviceRevokeTitle(String name) {
    return '$name trennen?';
  }

  @override
  String get deviceRevokeMessage =>
      'Die App auf diesem Gerät wird abgemeldet und muss neu verbunden werden.';

  @override
  String get qrPairing => 'QR-Pairing';

  @override
  String get pairPhoneDescription =>
      'Zeigt einen QR-Code an, mit dem sich die NeoCloud-App auf einem Telefon bei diesem Konto anmeldet, ohne Adresse oder Passwort einzugeben.';

  @override
  String get showQrCode => 'QR-Code anzeigen';

  @override
  String get pairPhone => 'Smartphone koppeln';

  @override
  String get pairTitle => 'Smartphone koppeln';

  @override
  String get pairInstructions =>
      'Öffne die NeoCloud-App auf deinem Smartphone, tippe auf „QR-Code scannen“ und richte die Kamera auf diesen Code.';

  @override
  String get pairQrSemantics => 'QR-Code zum Koppeln eines Smartphones';

  @override
  String get pairWaiting => 'Warte auf das Smartphone';

  @override
  String pairExpiresIn(String time) {
    return 'Läuft ab in $time';
  }

  @override
  String get pairExpired => 'Code abgelaufen';

  @override
  String get pairNewCode => 'Neuer Code';

  @override
  String pairPairedWith(String device) {
    return 'Gekoppelt mit $device ✓';
  }

  @override
  String get pairUnknownDevice => 'deinem Smartphone';

  @override
  String get pairCantScan =>
      'Scannen klappt nicht? Öffne diesen Link auf dem Smartphone:';

  @override
  String get pairLandingTitle => 'Mit der NeoCloud-App koppeln';

  @override
  String get pairLandingPhoneBody =>
      'Dieser Link meldet die NeoCloud-App auf diesem Smartphone an. Installiere die App, falls noch nicht geschehen, und öffne den Link darin. Der Code gilt fünf Minuten.';

  @override
  String get pairLandingOpenApp => 'In der NeoCloud-App öffnen';

  @override
  String get pairLandingAppStore => 'Im App Store laden';

  @override
  String get pairLandingPlayStore => 'Bei Google Play laden';

  @override
  String get pairLandingComputerBody =>
      'Dieser Link ist für dein Smartphone gedacht. Öffne ihn dort oder scanne den QR-Code unter Einstellungen › Anmeldung & Sicherheit mit der NeoCloud-App.';

  @override
  String get pairLandingInvalid =>
      'Dieser Kopplungslink ist unvollständig. Lass dir unter Einstellungen › Anmeldung & Sicherheit einen neuen Code anzeigen.';

  @override
  String get connectOr => 'oder';

  @override
  String get connectScanQr => 'QR-Code scannen';

  @override
  String get connectScanQrHint =>
      'Öffne in der Web-App Einstellungen › Anmeldung & Sicherheit › Smartphone koppeln.';

  @override
  String get scanTitle => 'QR-Code scannen';

  @override
  String get scanPrimeTitle => 'Mit der Kamera scannen';

  @override
  String get scanPrimeBody =>
      'NeoCloud braucht die Kamera nur, um NeoCloud-QR-Codes zu lesen. Es wird nichts aufgenommen oder hochgeladen.';

  @override
  String get scanPrimeAllow => 'Kamera erlauben';

  @override
  String get scanHint =>
      'Richte die Kamera auf den QR-Code unter Einstellungen › Anmeldung & Sicherheit';

  @override
  String get scanWrongCode => 'Das ist kein NeoCloud-QR-Code';

  @override
  String get scanTorchOn => 'Licht einschalten';

  @override
  String get scanTorchOff => 'Licht ausschalten';

  @override
  String get scanDeniedTitle => 'Kamerazugriff ist aus';

  @override
  String get scanDeniedBodyIos =>
      'Erlaube NeoCloud in den Einstellungen den Zugriff auf die Kamera oder verbinde dich stattdessen mit der Serveradresse.';

  @override
  String get scanDeniedBodyAndroid =>
      'Erlaube die Kamera bei der Nachfrage oder schalte sie unter Einstellungen › Apps › NeoCloud › Berechtigungen ein. Du kannst dich auch mit der Serveradresse verbinden.';

  @override
  String get scanOpenSettings => 'Einstellungen öffnen';

  @override
  String get scanFailedTitle => 'Die Kamera ist nicht gestartet';

  @override
  String get scanFailedBody =>
      'Schließe andere Apps, die die Kamera nutzen, und versuche es erneut.';

  @override
  String get webDavTitle => 'Apps verbinden (WebDAV)';

  @override
  String get webDavDescription =>
      'Finder, Windows Explorer, rclone und viele andere Apps öffnen NeoCloud als Netzlaufwerk. Sie melden sich mit einem App-Passwort an, nicht mit deinem Kontopasswort.';

  @override
  String get webDavAddress => 'WebDAV-Adresse';

  @override
  String get webDavPassword => 'App-Passwort';

  @override
  String get webDavPasswordHint =>
      'Eines pro App, damit du jede einzeln trennen kannst. App-Passwörter stehen oben mit dem Etikett WebDAV.';

  @override
  String get webDavCreatePassword => 'App-Passwort erstellen';

  @override
  String get webDavPasswordName => 'Für welche App?';

  @override
  String get webDavPasswordDefaultName => 'WebDAV';

  @override
  String get webDavPasswordTitle => 'Dein App-Passwort';

  @override
  String get webDavPasswordMessage =>
      'Gib es zusammen mit deinem Benutzernamen in der App ein. Es wird nur einmal angezeigt.';

  @override
  String get webDavRevokeMessage =>
      'Apps mit diesem App-Passwort erreichen deine Dateien nicht mehr.';

  @override
  String get webDavTag => 'WebDAV';

  @override
  String get webDavHowTo => 'So verbindest du gängige Apps';

  @override
  String get webDavHintFinderTitle => 'Finder (macOS)';

  @override
  String get webDavHintFinder =>
      'Gehe zu › Mit Server verbinden (⌘K), füge die Adresse ein und melde dich mit Benutzername und App-Passwort an.';

  @override
  String get webDavHintWindowsTitle => 'Windows';

  @override
  String get webDavHintWindows =>
      'Im Explorer: Rechtsklick auf Dieser PC › Netzlaufwerk verbinden, Adresse einfügen und „Verbindung mit anderen Anmeldeinformationen herstellen“ wählen. Erfordert HTTPS.';

  @override
  String get webDavHintRcloneTitle => 'rclone';

  @override
  String get webDavHintRclone =>
      'rclone config › New remote › WebDAV, Anbieter „owncloud“, dann Adresse, Benutzername und App-Passwort.';

  @override
  String get webDavHintObsidianTitle => 'Obsidian';

  @override
  String get webDavHintObsidian =>
      'Installiere das Plugin Remotely Save, wähle WebDAV und gib Adresse, Benutzername und App-Passwort ein.';

  @override
  String get webDavHintKeepassTitle => 'KeePassXC und KeePass-Apps';

  @override
  String get webDavHintKeepass =>
      'Öffne die Datenbank in KeePassXC vom verbundenen Laufwerk; auf Smartphones öffnen KeePassDX und Strongbox WebDAV-Adressen direkt.';

  @override
  String get pageImport => 'Import';

  @override
  String get pageImportDescription =>
      'Hol deine Dateien von Nextcloud oder einem anderen WebDAV-Server herüber.';

  @override
  String get importNextcloudTitle => 'Von Nextcloud umziehen';

  @override
  String get importNextcloudDescription =>
      'NeoCloud kopiert deine Dateien samt Ordnern und Datumsangaben. Auf dem anderen Server wird nichts verändert.';

  @override
  String get importServerUrl => 'Serveradresse';

  @override
  String get importAppPassword => 'App-Passwort';

  @override
  String get importAppPasswordHelpLink => 'Wie erstelle ich ein App-Passwort?';

  @override
  String get importAppPasswordHelpTitle => 'App-Passwort in Nextcloud';

  @override
  String get importAppPasswordHelp =>
      'Öffne in Nextcloud dein Profilbild › Persönliche Einstellungen › Sicherheit. Gib unter „Geräte & Sitzungen“ einen Namen wie NeoCloud ein und klicke auf „Neues App-Passwort erstellen“. Kopiere das angezeigte Passwort und füge es hier ein. NeoCloud speichert es verschlüsselt und löscht es, wenn der Import endet.';

  @override
  String get importAppPasswordDocs => 'Nextcloud-Hilfe';

  @override
  String get importSource => 'Quellordner';

  @override
  String get importSourceHint =>
      'Der Ordner auf dem anderen Server; / übernimmt alles.';

  @override
  String get importTarget => 'Importieren nach';

  @override
  String get importChooseFolder => 'Ordner wählen';

  @override
  String get importTest => 'Verbindung testen';

  @override
  String importTestFound(String files, String size) {
    return 'Verbunden. $files Einträge in diesem Ordner, insgesamt $size.';
  }

  @override
  String get importTestFailed =>
      'Der Server konnte nicht gelesen werden. Prüfe Adresse, Benutzername und App-Passwort.';

  @override
  String importQuotaWarning(String size) {
    return 'Das passt nicht: Es fehlen $size Speicherplatz. Der Import hält an, sobald der Speicher voll ist.';
  }

  @override
  String get importStart => 'Import starten';

  @override
  String get importStarted =>
      'Import gestartet. Du kannst die Seite verlassen; er läuft weiter.';

  @override
  String get importJobsTitle => 'Importe';

  @override
  String get importJobsEmpty => 'Noch keine Importe.';

  @override
  String importInto(String folder) {
    return 'Nach $folder';
  }

  @override
  String importFilesOf(String done, String total) {
    return '$done von $total Dateien';
  }

  @override
  String importFilesDone(String done) {
    return '$done Dateien';
  }

  @override
  String importBytesOf(String done, String total) {
    return '$done von $total';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count übersprungen (schon vorhanden)',
      one: '1 übersprungen (schon vorhanden)',
    );
    return '$_temp0';
  }

  @override
  String importFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fehlgeschlagen',
      one: '1 fehlgeschlagen',
    );
    return '$_temp0';
  }

  @override
  String importShowErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fehler anzeigen',
      one: '1 Fehler anzeigen',
    );
    return '$_temp0';
  }

  @override
  String get importHideErrors => 'Fehler ausblenden';

  @override
  String get importPause => 'Pausieren';

  @override
  String get importResume => 'Fortsetzen';

  @override
  String get importCancel => 'Import abbrechen';

  @override
  String get importCancelTitle => 'Diesen Import abbrechen?';

  @override
  String get importCancelMessage =>
      'Bereits kopierte Dateien bleiben in NeoCloud. Du kannst später fortsetzen; vorhandene Dateien werden übersprungen.';

  @override
  String get importOpenFolder => 'Ordner öffnen';

  @override
  String get importRemove => 'Aus der Liste entfernen';

  @override
  String get importStatusQueued => 'In Warteschlange';

  @override
  String get importStatusScanning => 'Wird durchsucht';

  @override
  String get importStatusRunning => 'Wird importiert';

  @override
  String get importStatusPaused => 'Pausiert';

  @override
  String get importStatusDone => 'Fertig';

  @override
  String get importStatusFailed => 'Fehlgeschlagen';

  @override
  String get importStatusCancelled => 'Abgebrochen';

  @override
  String get filesWelcomeImportBody =>
      'Importiere deine Dateien samt Ordnern und Datumsangaben.';

  @override
  String get filesWelcomeImportAction => 'Dateien importieren';

  @override
  String get searchFileContents => 'Dateiinhalte';

  @override
  String get searchFileContentsHint =>
      'Dateien auch nach den Wörtern darin finden';

  @override
  String get searchMatchName => 'Name';

  @override
  String get searchMatchContent => 'Inhalt';

  @override
  String get searchMatchBoth => 'Name + Inhalt';

  @override
  String get searchSettingsTitle => 'Suche';

  @override
  String get searchSettingsContents => 'In meinen Dateien suchen';

  @override
  String get searchSettingsContentsHint =>
      'NeoCloud indexiert den Text in deinen Dokumenten, damit die Suche Wörter darin findet. Schalte das aus, um deine Dateien aus dem Index herauszuhalten.';

  @override
  String get searchSettingsContentsOff =>
      'Die Suche in Dokumenten ist in deiner NeoCloud noch nicht eingeschaltet. Sobald sie es ist, entscheidet diese Option, ob deine Dateien dabei sind.';

  @override
  String get adminSearchTitle => 'Volltextsuche';

  @override
  String get adminSearchDescription =>
      'Damit finden Nutzer Dateien über die Wörter darin: Text-, PDF- und Office-Dokumente. Dateien in Tresoren werden nie indexiert.';

  @override
  String get adminSearchToggle => 'Volltextsuche';

  @override
  String get adminSearchPrivacy =>
      'Abwägung: Der Index speichert, welche Wörter in jeder Datei vorkommen. Der Text selbst ist verschlüsselt, aber wer die Datenbank hat, kann erkennen, ob eine Datei ein bestimmtes Wort enthält. Jede Person kann sich in ihren Einstellungen abmelden.';

  @override
  String get adminSearchState => 'Index';

  @override
  String get adminSearchOff => 'Aus';

  @override
  String get adminSearchIndexing => 'Wird indexiert';

  @override
  String get adminSearchUpToDate => 'Aktuell';

  @override
  String get adminSearchIndexed => 'Indexierte Dateien';

  @override
  String get adminSearchPending => 'Wartend';

  @override
  String get adminSearchFailed => 'Fehlgeschlagen';

  @override
  String get adminSearchFailedHint =>
      'Beschädigte oder passwortgeschützte Dateien können nicht gelesen werden.';

  @override
  String get adminSearchSize => 'Indexgröße';

  @override
  String get adminSearchPdf => 'PDF-Text';

  @override
  String get adminSearchPdfFallback =>
      'Installiere poppler-utils für besseren PDF-Text; bis dahin wird der eingebaute Leser verwendet.';

  @override
  String get adminSearchOffice => 'Office-Dokumente';

  @override
  String get adminSearchToolPdftotext => 'pdftotext';

  @override
  String get adminSearchToolAvailable => 'Verfügbar';

  @override
  String get adminSearchToolMissing => 'Nicht installiert';

  @override
  String get adminSearchRebuild => 'Index neu aufbauen';

  @override
  String get adminSearchRebuildHint =>
      'Liest alle Dateien im Hintergrund neu ein.';

  @override
  String get adminSearchRebuildStarted =>
      'Der Index wird im Hintergrund neu aufgebaut.';

  @override
  String get importTargetHint =>
      'Ohne Auswahl landen die Dateien in einem neuen Ordner „Nextcloud“ unter Start.';

  @override
  String get importHostBlocked =>
      'NeoCloud kann nicht von einer Adresse in deinem lokalen Netzwerk importieren.';

  @override
  String get filesWelcomeDontShowAgain => 'Nicht mehr anzeigen';

  @override
  String get filesQuickAccessShow => 'Schnellzugriff anzeigen';

  @override
  String get filesQuickAccessHide => 'Schnellzugriff ausblenden';

  @override
  String get adminSafetyAllDone => 'Alles erledigt';

  @override
  String adminSafetyProgress(int done, int total) {
    return '$done von $total erledigt';
  }

  @override
  String get adminSafetyExpand => 'Checkliste anzeigen';

  @override
  String get adminSafetyCollapse => 'Checkliste ausblenden';

  @override
  String get authSignInWithSecurityKey => 'Mit Sicherheitsschlüssel anmelden';

  @override
  String get authOrContinueWith => 'oder fortfahren mit';

  @override
  String get passkeyWebOnly =>
      'Sicherheitsschlüssel sind nur in der NeoCloud-Web-App verfügbar.';

  @override
  String get passkeyNoneProvided =>
      'Es wurde kein Sicherheitsschlüssel angegeben.';

  @override
  String get passkeyPromptDismissed =>
      'Die Aufforderung zum Sicherheitsschlüssel wurde abgebrochen.';

  @override
  String get passkeyAlreadyRegistered =>
      'Dieser Sicherheitsschlüssel ist bereits für dieses Konto registriert.';

  @override
  String get passkeyCouldNotBeUsed =>
      'Der Sicherheitsschlüssel konnte nicht verwendet werden.';

  @override
  String get passkeySignInFailed =>
      'Anmeldung mit Sicherheitsschlüssel konnte nicht gestartet werden.';

  @override
  String get passkeyRegistrationFailed =>
      'Die Sicherheitsschlüssel-Registrierung konnte nicht gestartet werden.';

  @override
  String get passkeysTitle => 'Sicherheitsschlüssel';

  @override
  String get passkeysDescription =>
      'Melde dich mit einem Hardware-Schlüssel oder Passkey statt mit deinem Passwort an. Ein Schlüssel, der eine PIN oder einen Fingerabdruck verlangt, ersetzt auch deinen Zwei-Faktor-Code.';

  @override
  String get passkeysNone => 'Keine';

  @override
  String passkeysRegistered(int count) {
    return '$count registriert';
  }

  @override
  String get passkeyAdd => 'Sicherheitsschlüssel hinzufügen';

  @override
  String get passkeyNameOptional => 'Name (optional)';

  @override
  String get passkeyNameHint => 'YubiKey, MacBook Touch ID, …';

  @override
  String passkeyDefaultName(int number) {
    return 'Sicherheitsschlüssel $number';
  }

  @override
  String get passkeyRenameTitle => 'Sicherheitsschlüssel umbenennen';

  @override
  String get passkeyName => 'Name';

  @override
  String get passkeyRemove => 'Entfernen';

  @override
  String settingsPasskeyRemoveTitle(String name) {
    return '„$name“ entfernen?';
  }

  @override
  String get settingsPasskeyRemoveMessage =>
      'Mit diesem Schlüssel kannst du dich nicht mehr anmelden. Behalte mindestens einen anderen Weg ins Konto.';

  @override
  String passkeyAddedLastUsed(String added, String lastUsed) {
    return 'Hinzugefügt $added · Zuletzt verwendet $lastUsed';
  }

  @override
  String get passkeyNotRecorded => 'Nicht erfasst';

  @override
  String get passkeyNeverUsed => 'Noch nie verwendet';

  @override
  String get passkeyUnsupported =>
      'Dieses Gerät kann keine Sicherheitsschlüssel registrieren. Öffne NeoCloud in einem Browser über HTTPS, um einen hinzuzufügen.';

  @override
  String get passkeyAddInBrowser =>
      'Sicherheitsschlüssel und Passkeys fügst du in der NeoCloud-Web-App im Browser hinzu. Dort hinzugefügte Schlüssel stehen hier, und du kannst sie umbenennen oder entfernen.';

  @override
  String get navSharedWithMe => 'Für mich freigegeben';

  @override
  String get sharedWithMeSubtitle =>
      'Dateien und Ordner, die andere auf NeoCloud für dich freigegeben haben.';

  @override
  String get sharedWithMeEmpty => 'Noch nichts für dich freigegeben';

  @override
  String get sharedWithMeEmptySubtitle =>
      'Wenn jemand eine Datei oder einen Ordner für dich freigibt, erscheint sie hier.';

  @override
  String sharedBy(String owner) {
    return 'Freigegeben von $owner';
  }

  @override
  String sharedByCanEdit(String owner) {
    return 'Freigegeben von $owner · du kannst bearbeiten';
  }

  @override
  String sharedByReadOnly(String owner) {
    return 'Freigegeben von $owner · nur ansehen';
  }

  @override
  String get sharedWithPeople => 'Mit Personen geteilt';

  @override
  String get sharedLeave => 'Freigabe verlassen';

  @override
  String sharedLeaveConfirm(String name, String owner) {
    return 'Du siehst „$name“ dann nicht mehr. Nur $owner kann es wieder für dich freigeben.';
  }

  @override
  String get sharedSaveToMyFiles => 'In meine Dateien kopieren';

  @override
  String sharedSavedToMyFiles(String name) {
    return '„$name“ in deine Dateien kopiert.';
  }

  @override
  String get sharedReadOnlyError =>
      'Dieser Ordner ist für dich nur zum Ansehen freigegeben.';

  @override
  String get sharedBoundaryError =>
      'Elemente können nicht in einen freigegebenen Ordner hinein oder aus ihm heraus verschoben werden. Kopiere sie stattdessen.';

  @override
  String get sharedRootError =>
      'Der freigegebene Ordner selbst gehört seinem Besitzer.';

  @override
  String get sharedZipMixedError =>
      'Lade eigene und freigegebene Dateien getrennt herunter.';

  @override
  String get sharePeopleTitle => 'Mit Personen teilen';

  @override
  String get sharePeopleHelp =>
      'Gib die genaue E-Mail-Adresse oder den Benutzernamen einer Person ein, die diese NeoCloud nutzt.';

  @override
  String get sharePublicLinkTitle => 'Öffentlicher Link';

  @override
  String get memberRecipientHint => 'E-Mail-Adresse oder Benutzername';

  @override
  String get memberAdd => 'Hinzufügen';

  @override
  String get memberCanView => 'Kann ansehen';

  @override
  String get memberCanEdit => 'Kann bearbeiten';

  @override
  String get memberChange => 'Zugriff ändern';

  @override
  String get memberRemove => 'Zugriff entfernen';

  @override
  String get memberExpired => 'Abgelaufen';

  @override
  String get membersEmpty => 'Noch mit niemandem geteilt.';

  @override
  String get memberNotFound =>
      'Kein Konto gefunden, mit dem das geteilt werden kann. Prüfe die genaue E-Mail-Adresse oder den Benutzernamen.';

  @override
  String get memberAlreadyAdded => 'Bereits mit dieser Person geteilt.';

  @override
  String get authOrUsePassword => 'oder mit Passwort';

  @override
  String get qrLoginScanTitle => 'Mit NeoCloud auf dem Smartphone scannen';

  @override
  String get qrLoginScanBody =>
      'Öffne die NeoCloud-App auf einem angemeldeten Smartphone und tippe auf QR-Code scannen.';

  @override
  String qrLoginRefreshesIn(int seconds) {
    return 'Neuer Code in $seconds s';
  }

  @override
  String get qrLoginPreparing => 'Code wird vorbereitet …';

  @override
  String get qrLoginNewCode => 'Neuer Code';

  @override
  String get qrLoginShowCode => 'Mit dem Smartphone anmelden';

  @override
  String get qrLoginWaitingTitle => 'Schau auf dein Smartphone';

  @override
  String get qrLoginWaitingBody =>
      'Bestätige die Anmeldung auf deinem Smartphone, um hier weiterzumachen.';

  @override
  String get qrLoginSigningInOn => 'Anmeldung auf';

  @override
  String get qrLoginFrom => 'Von';

  @override
  String get qrLoginWaitingForApproval => 'Warte auf Bestätigung';

  @override
  String get qrLoginCancelAndUsePassword => 'Abbrechen und Passwort verwenden';

  @override
  String get qrLoginCouldNotStart =>
      'Der QR-Code konnte nicht vorbereitet werden.';

  @override
  String get qrLoginRateLimited =>
      'Zu viele QR-Codes in kurzer Zeit. Warte einen Moment und versuche es dann erneut.';

  @override
  String get qrLoginDeclinedOnPhone =>
      'Die Anmeldung wurde auf dem Smartphone abgelehnt.';

  @override
  String get qrLoginExpired => 'Der Code ist abgelaufen. Scanne den neuen.';

  @override
  String get scanQrSubtitle =>
      'Einen Browser anmelden oder ein Gerät bestätigen';

  @override
  String get scanAnyHint =>
      'Richte die Kamera auf den QR-Code auf dem anderen Gerät';

  @override
  String get qrLoginApproveTitle => 'Anmeldung bestätigen?';

  @override
  String qrLoginApproveHint(String account) {
    return 'Bestätige nur, wenn du diese Anmeldung selbst gestartet hast. Sie wird als $account angemeldet.';
  }

  @override
  String get qrLoginApprove => 'Bestätigen';

  @override
  String get qrLoginDecline => 'Ablehnen';

  @override
  String qrLoginRequestedAt(String time) {
    return 'Angefragt $time';
  }

  @override
  String get qrLoginPreviewExpired =>
      'Diese Anfrage ist abgelaufen. Zeige auf dem anderen Gerät einen neuen Code an.';

  @override
  String get qrLoginPreviewUsed => 'Diese Anfrage wurde bereits verwendet.';

  @override
  String qrLoginApproved(String device) {
    return '$device ist angemeldet.';
  }

  @override
  String get qrLoginDeclined => 'Anmeldung abgelehnt.';

  @override
  String get qrLoginCouldNotApprove =>
      'Die Anmeldung konnte nicht bestätigt werden.';

  @override
  String scanOtherServer(String server) {
    return 'Dieser Code gehört zu einem anderen Server ($server).';
  }

  @override
  String get cameraOfferTitle => 'Fotos sichern?';

  @override
  String get cameraOfferBody =>
      'NeoCloud kann neue Fotos und Videos von diesem Smartphone automatisch hochladen, verschlüsselt wie jede andere Datei.';

  @override
  String get cameraOfferSetUp => 'Einrichten';

  @override
  String get notNow => 'Nicht jetzt';

  @override
  String get connectWithBrowser => 'Im Browser anmelden';

  @override
  String get connectChangeServer => 'Server wechseln';

  @override
  String get signInInvalidCredentials =>
      'Benutzername, E-Mail oder Passwort ist falsch.';

  @override
  String get signInInvalidCode =>
      'Der Code stimmt nicht. Prüfe deine Authenticator-App und versuche es erneut.';

  @override
  String signInLockedMinutes(int minutes) {
    return 'Zu viele fehlgeschlagene Anmeldeversuche für dieses Konto. Versuche es in $minutes Min. erneut.';
  }

  @override
  String signInLockedSeconds(int seconds) {
    return 'Zu viele fehlgeschlagene Anmeldeversuche für dieses Konto. Versuche es in $seconds s erneut.';
  }

  @override
  String get signInRateLimited =>
      'Zu viele Versuche. Warte ein paar Minuten und versuche es dann erneut.';

  @override
  String confirmLockedMinutes(int minutes) {
    return 'Zu viele falsche Passwörter oder Codes für dieses Konto. Versuche es in $minutes Min. erneut.';
  }

  @override
  String confirmLockedSeconds(int seconds) {
    return 'Zu viele falsche Passwörter oder Codes für dieses Konto. Versuche es in $seconds s erneut.';
  }

  @override
  String get passkeyConfirmMessage =>
      'Ein Sicherheitsschlüssel meldet dich allein an und bleibt auch nach einer Passwortänderung bestehen. Bestätige deshalb zuerst, dass du es bist.';

  @override
  String get approvalNeedsServerUpdate =>
      'Anmeldungen in der App zu bestätigen ist noch nicht verfügbar. Bestätige stattdessen im Browser, in dem du angemeldet bist.';

  @override
  String get serverUpdateNeeded => 'Diese Funktion ist noch nicht verfügbar.';

  @override
  String get approvalNeedsPhone =>
      'Bestätige Anmeldungen in der NeoCloud-App auf dem Handy oder in einem Browser, in dem du angemeldet bist.';

  @override
  String get connectReadyToSignIn => 'Bereit zur Anmeldung';

  @override
  String get connectEnterAddress => 'Adresse manuell eingeben';

  @override
  String get connectEnterAddressHint =>
      'Die Adresse deines Servers, z. B. cloud.example.com';

  @override
  String get connectServerAddress => 'NeoCloud-Serveradresse';

  @override
  String get connectConnecting => 'Verbindung wird hergestellt…';

  @override
  String get connectToThisServer => 'Mit diesem Server verbinden';

  @override
  String get connectForgetServerBody =>
      'Diesen Server aus der Liste entfernen? Du kannst seine Adresse weiterhin eingeben.';

  @override
  String authSigningInTo(String host) {
    return 'Anmeldung bei $host';
  }

  @override
  String get authShowPassword => 'Passwort anzeigen';

  @override
  String get authHidePassword => 'Passwort verbergen';

  @override
  String get authForgotPasswordAskAdmin =>
      'Passwort vergessen? Bitte die Person, die deine NeoCloud betreibt, es zurückzusetzen.';

  @override
  String get authPhoneSignInTitle => 'Bei NeoCloud anmelden';

  @override
  String get authPhoneSignInSubtitle =>
      'Scanne den Code auf einem angemeldeten Computer oder nutze dein Passwort.';

  @override
  String get aiPage => 'KI';

  @override
  String get aiPageDescription =>
      'Lass dir von KI Namen, Ordner und Schlagwörter für deine Dateien vorschlagen.';

  @override
  String get aiOptInTitle => 'KI-Funktionen';

  @override
  String get aiOptIn => 'KI-Funktionen nutzen';

  @override
  String get aiPrivacyNote =>
      'Wenn die KI eine Datei ansieht, gehen Name, Text und Vorschau an den KI-Dienst. Dateien im Tresor nie, und nichts ändert sich, bevor du einen Vorschlag annimmst.';

  @override
  String get aiModelsTitle => 'Modelle';

  @override
  String get aiModelsDescription =>
      'Welches KI-Modell welche Aufgabe übernimmt. Auto wählt das beste verfügbare.';

  @override
  String get aiRoleText => 'Alltägliche Aufgaben';

  @override
  String get aiRoleTextDescription => 'Namen, Schlagwörter und Sortieren.';

  @override
  String get aiRoleSmart => 'Zusammenfassungen';

  @override
  String get aiRoleSmartDescription =>
      'Zusammenfassungen und Fragen zu einer Datei.';

  @override
  String get aiRoleVision => 'Bilder';

  @override
  String get aiRoleVisionDescription =>
      'Liest Fotos, Screenshots und Scans. Nur Modelle, die Bilder sehen können.';

  @override
  String get aiRoleEmbedding => 'Ähnliche Dateien';

  @override
  String get aiRoleEmbeddingDescription =>
      'Findet ähnliche Dateien und Ordner fürs Sortieren.';

  @override
  String get aiRoleNotReady => 'Dafür ist noch kein Modell verfügbar.';

  @override
  String get aiAuto => 'Auto';

  @override
  String get aiAutoSubtitle => 'Das beste verfügbare Modell';

  @override
  String aiSelectModel(String name) {
    return '$name auswählen';
  }

  @override
  String get aiSearchModels => 'Suchen…';

  @override
  String aiNoResults(String query) {
    return 'Keine Ergebnisse für \"$query\"';
  }

  @override
  String get aiNoModelsForRole => 'Noch kann kein Modell das.';

  @override
  String get aiAll => 'Alle';

  @override
  String get aiOther => 'Andere';

  @override
  String get aiProviderCustom => 'Eigene OpenAI-kompatible';

  @override
  String get aiGranted => 'Freigegeben';

  @override
  String get aiGrantedHint =>
      'Dieses Modell wurde nur für dich freigeschaltet. Für alle anderen ist es ausgeschaltet.';

  @override
  String get aiByokTag => 'Dein Schlüssel';

  @override
  String get aiPriceFree => 'Kostenlos';

  @override
  String get aiPriceUnknown => 'Preis unbekannt';

  @override
  String aiPricePerMillion(String price) {
    return '\$$price / 1M Eingabe';
  }

  @override
  String get aiNoModelTitle => 'KI ist noch nicht eingerichtet';

  @override
  String get aiNoModelBody =>
      'Frag die Person, die deine NeoCloud betreibt, oder nutze unter Erweitert dein eigenes NeoRouter-Konto oder einen eigenen API-Schlüssel.';

  @override
  String get aiNoModelAdminHint =>
      'Richte KI im Admin-Bereich für alle ein oder nutze unter Erweitert dein eigenes NeoRouter-Konto oder einen eigenen API-Schlüssel.';

  @override
  String get aiOpenAdmin => 'Admin öffnen';

  @override
  String get aiDisabledTitle => 'KI ist ausgeschaltet';

  @override
  String get aiDisabledBody =>
      'KI-Funktionen sind nicht eingeschaltet. Frag die Person, die deine NeoCloud betreibt, wenn du sie nutzen möchtest.';

  @override
  String get aiDisabledAdminHint =>
      'KI-Funktionen sind nicht eingeschaltet. Du kannst sie im Admin-Bereich für alle einschalten.';

  @override
  String get aiNotAvailableTitle => 'KI ist noch nicht verfügbar';

  @override
  String get aiNotAvailableBody => 'Diese Funktion ist noch nicht verfügbar.';

  @override
  String get aiAdminNotAvailableTitle =>
      'KI ist auf diesem Server nicht verfügbar';

  @override
  String get aiAdminNotAvailableBody =>
      'Aktualisiere NeoCloud auf dem Server, um KI-Funktionen zu nutzen.';

  @override
  String get aiFeaturesTitle => 'Vorschläge';

  @override
  String get aiFeaturesDescription =>
      'Was die KI vorschlagen darf. Du prüfst jeden Vorschlag, bevor sich etwas ändert.';

  @override
  String get aiFeatureNames => 'Namen vorschlagen';

  @override
  String get aiFeatureNamesDescription =>
      'Für Dateien mit nichtssagenden Namen wie IMG_1234 oder scan.pdf.';

  @override
  String get aiFeatureFolders => 'Ordner vorschlagen';

  @override
  String get aiFeatureFoldersDescription =>
      'Wohin eine Datei unter deinen bestehenden Ordnern gehört.';

  @override
  String get aiFeatureSummaries => 'Zusammenfassungen';

  @override
  String get aiFeatureSummariesDescription =>
      'Eine kurze Zusammenfassung in den Details einer Datei.';

  @override
  String get aiFeatureOnUpload => 'Beim Hochladen';

  @override
  String get aiFeatureOnUploadDescription =>
      'Für neue Dateien Vorschläge machen, sobald sie ankommen.';

  @override
  String get aiNamingTemplate => 'Namensvorlage';

  @override
  String get aiNamingTemplateDescription =>
      'Wie vorgeschlagene Namen aus Datum, Absender und Betreff gebaut werden, die die KI findet.';

  @override
  String get aiUsageTitle => 'KI-Nutzung diesen Monat';

  @override
  String aiUsageOf(String used, String limit) {
    return '$used von $limit Tokens';
  }

  @override
  String aiUsageUnlimited(String used) {
    return '$used Tokens · kein Limit';
  }

  @override
  String aiUsagePercent(int percent) {
    return '$percent % genutzt · beginnt am 1. neu';
  }

  @override
  String get aiUsageNoLimit => 'Kein monatliches Limit';

  @override
  String get aiAdvanced => 'Erweitert';

  @override
  String get aiAdvancedDescription =>
      'Modelle, dein eigenes NeoRouter-Konto und eigene API-Schlüssel.';

  @override
  String get aiByokTitle => 'Eigener KI-Dienst';

  @override
  String get aiByokDescription =>
      'Nutze dein eigenes NeoRouter-Konto oder eigene API-Schlüssel für deine KI-Funktionen. Schlüssel werden verschlüsselt gespeichert und nie wieder angezeigt.';

  @override
  String get aiByokNoProviders => 'Hier lässt sich noch nichts verbinden.';

  @override
  String get aiByokUsingYourKey => 'Dein Schlüssel';

  @override
  String get aiNotSetUp => 'Nicht eingerichtet';

  @override
  String get aiUpdate => 'Ändern';

  @override
  String get aiConnectEndpoint => 'Endpunkt verbinden';

  @override
  String get aiAddKey => 'Schlüssel hinzufügen';

  @override
  String get aiRemove => 'Entfernen';

  @override
  String aiRemoveKeyTitle(String provider) {
    return '$provider-Schlüssel entfernen?';
  }

  @override
  String aiRemoveKeyBody(String provider) {
    return 'NeoCloud verwendet deinen $provider-Schlüssel dann nicht mehr. Das lässt sich nicht rückgängig machen.';
  }

  @override
  String aiKeyRemoved(String provider) {
    return '$provider-Schlüssel entfernt.';
  }

  @override
  String get aiEnterKeyFirst => 'Gib zuerst einen API-Schlüssel ein.';

  @override
  String get aiConnectionGood => 'Verbindung sieht gut aus.';

  @override
  String get aiCouldNotConnect => 'Verbindung fehlgeschlagen.';

  @override
  String get aiKeyRequired => 'Ein API-Schlüssel ist erforderlich.';

  @override
  String get aiBaseUrlRequired =>
      'Für diesen Endpunkt ist eine Basis-URL erforderlich.';

  @override
  String get aiCustomEndpointTitle => 'Eigenen Endpunkt verbinden';

  @override
  String get aiCustomEndpointBody =>
      'Richte NeoCloud auf eine beliebige OpenAI-kompatible Chat-Completions-API, etwa ein selbst gehostetes Modell oder einen anderen gehosteten Dienst.';

  @override
  String aiYourKeyTitle(String provider) {
    return 'Dein $provider-Schlüssel';
  }

  @override
  String aiYourKeyBody(String provider) {
    return 'Füge deinen $provider-API-Schlüssel unten ein. Er wird verschlüsselt gespeichert und nur für deine eigenen KI-Funktionen verwendet.';
  }

  @override
  String get aiNameOptional => 'Name (optional)';

  @override
  String get aiNameHint => 'z. B. Mein eigenes Modell';

  @override
  String get aiBaseUrl => 'Basis-URL';

  @override
  String get aiBaseUrlOptional => 'Basis-URL (optional)';

  @override
  String get aiBaseUrlHelper =>
      'Muss über das öffentliche Internet erreichbar sein. Lokale und private Netzwerkadressen sind nicht erlaubt.';

  @override
  String get aiApiKey => 'API-Schlüssel';

  @override
  String get aiTestConnection => 'Verbindung testen';

  @override
  String get aiByokLimitsNote =>
      'Das monatliche KI-Limit gilt nicht für Modelle mit deinem eigenen Schlüssel.';

  @override
  String get aiShow => 'Anzeigen';

  @override
  String get aiHide => 'Verbergen';

  @override
  String get aiNeoRouterConnected => 'NeoRouter ist verbunden.';

  @override
  String get aiNeoRouterDisconnectTitle => 'NeoRouter trennen?';

  @override
  String get aiNeoRouterDisconnectBody =>
      'NeoCloud nutzt diesen NeoRouter nicht mehr. Um auch den Key zu entziehen, widerrufe ihn in NeoRouter unter API-Keys.';

  @override
  String aiNeoRouterWaiting(String code) {
    return 'Bestätige NeoCloud in NeoRouter. Dort steht der Code $code.';
  }

  @override
  String get aiNeoRouterOpenAgain => 'Erneut öffnen';

  @override
  String get aiNeoRouterServerInUse =>
      'NeoCloud nutzt bereits einen NeoRouter für alle. Verbinde dein eigenes NeoRouter-Konto für eigene Modelle und ein eigenes Limit.';

  @override
  String get aiNeoRouterUserDescription =>
      'Nutze dein eigenes NeoRouter-Konto für die Aufgaben, die du unter Verwalten auswählst.';

  @override
  String get aiNeoRouterServerDescription =>
      'Verbinde deinen NeoRouter einmal, und jedes Konto hier nutzt ihn für die unter Verwalten eingeschalteten Aufgaben.';

  @override
  String get aiNeoRouterUnreachable => 'NeoRouter ist gerade nicht erreichbar.';

  @override
  String get aiNeoRouterConnect => 'NeoRouter verbinden';

  @override
  String get aiNeoRouterAddress => 'NeoRouter-Adresse';

  @override
  String get aiNeoRouterRoleChat => 'Text und Bilderkennung';

  @override
  String get aiNeoRouterRoleEmbeddings => 'Ähnlichkeitssuche';

  @override
  String get aiNeoRouterRoleTranscription => 'Sprache zu Text';

  @override
  String get aiNeoRouterRoleImages => 'Bilderzeugung';

  @override
  String aiNeoRouterModelCount(int count) {
    return '$count in deinem NeoRouter verfügbar';
  }

  @override
  String aiNeoRouterNotAllowed(int count) {
    return '$count in deinem NeoRouter, aber der Key von NeoCloud darf sie noch nicht nutzen (z. B. Bezahl-Modelle). Erlaube sie für NeoCloud in NeoRouter unter API-Keys.';
  }

  @override
  String get aiNeoRouterNoModels =>
      'In deinem NeoRouter ist noch nichts verfügbar.';

  @override
  String get aiNeoRouterCancelled => 'Die Anmeldung wurde abgebrochen.';

  @override
  String get aiNeoRouterExpired =>
      'Diese Anmeldung ist abgelaufen. Starte sie neu.';

  @override
  String get aiNeoRouterFailed =>
      'NeoRouter hat die Anmeldung nicht bestätigt.';

  @override
  String get aiNeoRouterCouldNotOpen =>
      'NeoRouter ließ sich nicht öffnen. Nutze „Erneut öffnen“.';

  @override
  String get aiConnect => 'Verbinden';

  @override
  String get aiConnected => 'Verbunden';

  @override
  String get aiManage => 'Verwalten';

  @override
  String get aiAdminTitle => 'KI-Funktionen';

  @override
  String get aiAdminDescription =>
      'Vorschläge für Namen und Ordner, für Konten, die sie einschalten. Tresordateien werden nie verarbeitet.';

  @override
  String get aiAdminEnable => 'KI-Funktionen einschalten';

  @override
  String get aiAdminEnableDescription =>
      'Jedes Konto schaltet sie trotzdem selbst unter Einstellungen → KI ein.';

  @override
  String get aiAdminBudget => 'Monatliches Token-Budget';

  @override
  String get aiAdminBudgetDescription =>
      'Pro Konto, außer ein Konto hat unter Benutzer ein eigenes. Leer heißt kein Limit.';

  @override
  String get aiBudgetInvalid => 'Gib eine ganze Zahl von Tokens ein.';

  @override
  String get aiNoLimit => 'Kein Limit';

  @override
  String get aiProvidersTitle => 'Server-Anbieter-Zugangsdaten';

  @override
  String get aiProvidersDescription =>
      'API-Schlüssel und Endpunkte für KI-Anbieter. Sie werden von jedem Konto auf diesem Server genutzt; Konten können weiterhin eigene Schlüssel unter Einstellungen → KI hinzufügen.';

  @override
  String aiProvidersSetCount(int count, int total) {
    return '$count von $total festgelegt';
  }

  @override
  String get aiProvidersEmpty =>
      'Dieser Server meldet keine Anbietereinstellungen.';

  @override
  String get aiSet => 'Festgelegt';

  @override
  String get aiNotSet => 'Nicht festgelegt';

  @override
  String get aiReplace => 'Ersetzen';

  @override
  String get aiChange => 'Ändern';

  @override
  String get aiSetUrl => 'URL festlegen';

  @override
  String get aiEndpointUrl => 'Endpunkt-URL';

  @override
  String get aiUrl => 'URL';

  @override
  String aiClearTitle(String name) {
    return '$name löschen?';
  }

  @override
  String get aiClearUrlBody =>
      'Dadurch wird die Adresse für jedes Konto auf diesem Server entfernt.';

  @override
  String get aiClearKeyBody =>
      'Jedes Konto auf diesem Server verliert diesen gemeinsamen Schlüssel. Konten, die einen eigenen Schlüssel hinzugefügt haben, behalten ihn.';

  @override
  String aiCleared(String name) {
    return '$name gelöscht.';
  }

  @override
  String aiSavedName(String name) {
    return '$name gespeichert.';
  }

  @override
  String get aiPasteAKey => 'Füge einen Schlüssel ein.';

  @override
  String get aiEnterAddress => 'Gib eine Adresse ein.';

  @override
  String get aiUrlInvalid =>
      'Die Adresse muss eine http://- oder https://-Adresse sein.';

  @override
  String aiPasteNewKey(String hint) {
    return 'Neuen Schlüssel einfügen, um $hint zu ersetzen';
  }

  @override
  String get aiPasteTheKey => 'Schlüssel einfügen';

  @override
  String aiProviderUrlBody(String name) {
    return 'Jedes Konto auf diesem Server verwendet diese Adresse für $name.';
  }

  @override
  String get aiProviderKeyBody =>
      'Wird von jedem Konto auf diesem Server genutzt, das keinen eigenen Schlüssel hat. Nach dem Speichern wird er nicht mehr angezeigt.';

  @override
  String get aiModelAvailability => 'Modellverfügbarkeit';

  @override
  String get aiModelAvailabilityDescription =>
      'Wähle, welche Modelle jedes Konto auf diesem Server auswählen und nutzen darf. Solange ein Modell ausgeschaltet ist, starten später hinzugefügte Modelle ebenfalls ausgeschaltet.';

  @override
  String get aiAutoEnable => 'Neue Modelle automatisch aktivieren';

  @override
  String get aiAutoEnableHint =>
      'Wenn aus, bleiben Modelle, die ein Anbieter später hinzufügt, deaktiviert, bis du sie aktivierst.';

  @override
  String get aiSearchModelsOrProviders => 'Modelle oder Anbieter suchen';

  @override
  String get aiFilterEnabled => 'Aktiviert';

  @override
  String get aiFilterDisabled => 'Deaktiviert';

  @override
  String aiShownCount(int count) {
    return '$count angezeigt';
  }

  @override
  String get aiEnableAll => 'Alle aktivieren';

  @override
  String get aiEnableShown => 'Angezeigte aktivieren';

  @override
  String get aiDisableAll => 'Alle deaktivieren';

  @override
  String get aiDisableShown => 'Angezeigte deaktivieren';

  @override
  String get aiCollapseAll => 'Alle einklappen';

  @override
  String get aiExpandAll => 'Alle ausklappen';

  @override
  String get aiNoModelsYet =>
      'Füge zuerst Zugangsdaten eines Anbieters hinzu. Seine Modelle erscheinen hier, sobald der Anbieter antwortet.';

  @override
  String aiNoModelMatches(String query) {
    return 'Kein Modell passt zu \"$query\".';
  }

  @override
  String aiUnsavedChanges(int count) {
    return '$count ungespeicherte Änderungen';
  }

  @override
  String get aiDiscard => 'Verwerfen';

  @override
  String get aiSaveChanges => 'Änderungen speichern';

  @override
  String get aiModelsSaved => 'Modellverfügbarkeit gespeichert.';

  @override
  String aiEnabledCount(int count, int total) {
    return '$count von $total aktiviert';
  }

  @override
  String get aiKindVision => 'Bilder';

  @override
  String get aiKindEmbedding => 'Embedding';

  @override
  String get aiKindTranscription => 'Sprache';

  @override
  String get aiAdminUsageDescription =>
      'Nur Metadaten: wer welches Modell mit wie vielen Tokens genutzt hat, nie die Inhalte.';

  @override
  String get aiUsageRequests => 'Anfragen';

  @override
  String get aiUsageTokens => 'Tokens';

  @override
  String get aiUsageErrors => 'Fehler';

  @override
  String get aiUsageAccounts => 'Aktivste Konten';

  @override
  String get aiUsageModels => 'Meistgenutzte Modelle';

  @override
  String get aiUsageNone => 'Diesen Monat noch keine KI-Nutzung.';

  @override
  String aiTokenCount(String count) {
    return '$count Tokens';
  }

  @override
  String get aiAdminUserMenu => 'KI-Modelle und Budget';

  @override
  String aiAdminUserTitle(String name) {
    return 'KI · $name';
  }

  @override
  String aiAdminUserSaved(String name) {
    return 'KI-Einstellungen für $name gespeichert';
  }

  @override
  String get aiUserBudgetDefault => 'Serverstandard';

  @override
  String get aiUserBudgetCustom => 'Eigener Wert';

  @override
  String aiUserBudgetDefaultValue(String value) {
    return 'Serverstandard: $value';
  }

  @override
  String get aiTokensPerMonth => 'Tokens pro Monat';

  @override
  String get aiExtraModels => 'Zusätzliche Modelle';

  @override
  String aiExtraModelsIntro(String name) {
    return 'Diese Modelle sind für alle ausgeschaltet. Hake die an, die $name trotzdem nutzen darf. Ihre Nutzung zählt weiter zum Budget dieses Kontos.';
  }

  @override
  String get aiExtraModelsEmpty =>
      'Kein Modell ist für alle ausgeschaltet, es gibt also nichts zusätzlich freizugeben.';

  @override
  String get aiAdminTabProviders => 'Anbieter';

  @override
  String get aiAdminTabModels => 'Modelle';

  @override
  String get aiRoleRequestedUnavailable =>
      'Deine Wahl ist gerade nicht verfügbar, daher wird ein anderes Modell genutzt.';

  @override
  String get aiFeatureTags => 'Schlagwörter vorschlagen';

  @override
  String get aiFeatureTagsDescription =>
      'Schlagwörter aus dem Inhalt einer Datei, etwa Rechnung oder Vertrag.';

  @override
  String get aiFeatureAutoApply => 'Sichere Vorschläge automatisch anwenden';

  @override
  String get aiFeatureAutoApplyDescription =>
      'Sonst wartet jeder Vorschlag auf dich. Legt nie Ordner an. Jede Änderung lässt sich rückgängig machen.';

  @override
  String get aiUsageFeatures => 'Nach Funktion';

  @override
  String get aiErrorDisabled => 'KI-Funktionen sind nicht eingeschaltet.';

  @override
  String get aiErrorNotOptedIn =>
      'Schalte zuerst die KI-Funktionen unter Einstellungen → KI ein.';

  @override
  String get aiErrorBudget =>
      'Das KI-Budget dieses Monats ist aufgebraucht. Es beginnt am 1. neu.';

  @override
  String get aiErrorNoModel => 'Gerade ist kein KI-Modell verfügbar.';

  @override
  String get aiErrorProvider =>
      'Der KI-Dienst hat nicht richtig geantwortet. Versuche es später noch einmal.';

  @override
  String get aiErrorVault => 'Dateien in einem Tresor gehen nie an die KI.';

  @override
  String get aiErrorExcluded => 'Dieser Ordner ist von KI ausgeschlossen.';

  @override
  String get aiErrorUrlNotAllowed =>
      'Diese Adresse ist nicht erlaubt. Nutze eine im öffentlichen Internet.';

  @override
  String get aiFolderExclude => 'Von KI ausschließen';

  @override
  String get aiFolderInclude => 'Für KI freigeben';

  @override
  String aiFolderExcluded(String name) {
    return '$name ist von KI ausgeschlossen.';
  }

  @override
  String aiFolderIncluded(String name) {
    return '$name ist wieder für KI freigegeben.';
  }

  @override
  String get aiFolderExcludedTag => 'von KI ausgeschlossen';

  @override
  String get aiReviewNav => 'Prüfen';

  @override
  String get aiReviewTitle => 'Prüfen';

  @override
  String get aiReviewSubtitle =>
      'KI-Vorschläge warten hier auf deine Entscheidung. Nichts ändert sich, bevor du annimmst, und alles Angenommene lässt sich rückgängig machen.';

  @override
  String get aiReviewTabNames => 'Namen';

  @override
  String get aiReviewTabFolders => 'Ordner';

  @override
  String get aiReviewTabTags => 'Tags';

  @override
  String aiAcceptHigh(int count) {
    return 'Alle sicheren annehmen ($count)';
  }

  @override
  String aiAcceptHighTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sichere Vorschläge annehmen?',
      one: '1 sicheren Vorschlag annehmen?',
    );
    return '$_temp0';
  }

  @override
  String get aiAcceptHighBody =>
      'Die sicheren Vorschläge in diesem Reiter werden auf einmal übernommen. Verschieben in neue Ordner wartet immer auf dich. Du kannst sie gleich danach rückgängig machen.';

  @override
  String aiAcceptHighFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Vorschläge ließen sich nicht übernehmen und bleiben in der Liste.',
      one: '1 Vorschlag ließ sich nicht übernehmen und bleibt in der Liste.',
    );
    return '$_temp0';
  }

  @override
  String aiAcceptedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Vorschläge angenommen',
      one: '1 Vorschlag angenommen',
    );
    return '$_temp0';
  }

  @override
  String aiAcceptedRename(String name) {
    return 'Umbenannt in „$name“';
  }

  @override
  String aiAcceptedMove(String folder) {
    return 'Verschoben nach $folder';
  }

  @override
  String aiAcceptedTags(String name) {
    return 'Tags zu „$name“ hinzugefügt';
  }

  @override
  String get aiAccept => 'Annehmen';

  @override
  String get aiReject => 'Ablehnen';

  @override
  String get aiEditName => 'Anderen Namen verwenden';

  @override
  String get aiEditFolder => 'Woandershin verschieben';

  @override
  String get aiEditTags => 'Tags bearbeiten';

  @override
  String get aiTagsLabel => 'Tags, durch Kommas getrennt';

  @override
  String get aiTierHigh => 'Sicher';

  @override
  String get aiTierMedium => 'Mittel';

  @override
  String get aiTierLow => 'Unsicher';

  @override
  String aiConfidence(int percent) {
    return 'Zu $percent % sicher';
  }

  @override
  String get aiSourceAi => 'KI';

  @override
  String get aiSourceRule => 'Regel';

  @override
  String aiSourceModel(String model) {
    return 'Vorgeschlagen von $model';
  }

  @override
  String get aiSourceRuleHint =>
      'Eine deiner Sortierregeln hat gepasst; kein Modell wurde gefragt.';

  @override
  String get aiNewFolder => 'neuer Ordner';

  @override
  String aiCleanupBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count leere Ordner, von der KI angelegt',
      one: '1 leerer Ordner, von der KI angelegt',
    );
    return '$_temp0';
  }

  @override
  String aiCleanupRecentBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count leere Ordner aus den letzten 7 Tagen',
      one: '1 leerer Ordner aus den letzten 7 Tagen',
    );
    return '$_temp0';
  }

  @override
  String get aiCleanupRemove => 'Entfernen';

  @override
  String get aiCleanupRecentAction => 'Leere Ordner entfernen';

  @override
  String get aiCleanupTitle => 'Leere Ordner entfernen?';

  @override
  String get aiCleanupBodyAi =>
      'Die KI hat diese Ordner angelegt, und sie sind jetzt leer. Sie wandern in den Papierkorb.';

  @override
  String get aiCleanupBodyRecent =>
      'Diese leeren Ordner auf oberster Ebene sind in den letzten 7 Tagen entstanden. Wähle die aus, die weg sollen; sie wandern in den Papierkorb.';

  @override
  String aiCleanupDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Ordner in den Papierkorb verschoben',
      one: '1 Ordner in den Papierkorb verschoben',
    );
    return '$_temp0';
  }

  @override
  String get aiFileTypesTitle => 'Dateitypen';

  @override
  String get aiFileTypesDescription =>
      'Dateien der Typen, die du ausschaltest, lässt die KI in Ruhe: keine Namen, Tags, Ordner oder Zusammenfassungen.';

  @override
  String get aiFileTypesChoose => 'Formate wählen';

  @override
  String aiFileTypesSome(int on, int total) {
    return '$on von $total Formaten';
  }

  @override
  String get aiFileTypeImages => 'Bilder';

  @override
  String get aiFileTypeVideos => 'Videos';

  @override
  String get aiFileTypeDocuments => 'Dokumente';

  @override
  String get aiFileTypeSpreadsheets => 'Tabellen';

  @override
  String get aiFileTypePresentations => 'Präsentationen';

  @override
  String get aiFileTypeArchives => 'Archive';

  @override
  String get aiFileTypeAudio => 'Audio';

  @override
  String get aiFileTypeCode => 'Code';

  @override
  String get aiFileTypeOther => 'Sonstige';

  @override
  String get aiFileTypeOtherDescription =>
      'Alle Formate, die oben nicht stehen';

  @override
  String aiShowLow(int count) {
    return 'Unsichere zeigen ($count)';
  }

  @override
  String get aiHideLow => 'Unsichere ausblenden';

  @override
  String get aiLoadMore => 'Mehr laden';

  @override
  String get aiReviewEmptyTitle => 'Nichts zu prüfen';

  @override
  String get aiReviewEmptyBody =>
      'Neue Vorschläge erscheinen hier. Frag im ⋯-Menü einer Datei danach oder mit „Diesen Ordner ordnen“.';

  @override
  String get aiReviewOffTitle => 'KI ist für dich aus';

  @override
  String get aiReviewOffBody =>
      'Schalte KI-Funktionen unter Einstellungen › KI ein, um Vorschläge für Namen, Ordner und Tags zu bekommen.';

  @override
  String get aiOpenSettings => 'Einstellungen öffnen';

  @override
  String get aiOpenReview => 'Prüfen öffnen';

  @override
  String get aiSuggestionStale =>
      'Die Datei hat sich seit dem Vorschlag geändert, darum wurde er entfernt.';

  @override
  String get aiSuggestionDecided =>
      'Über diesen Vorschlag wurde schon anderswo entschieden.';

  @override
  String aiUndoConflict(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Änderungen lassen sich nicht rückgängig machen: Die Dateien haben sich seitdem geändert.',
      one: 'Rückgängig nicht möglich: Die Datei hat sich seitdem geändert.',
    );
    return '$_temp0';
  }

  @override
  String aiRuleProposalTitle(String type, String issuer, String folder) {
    return '$type von $issuer immer nach $folder verschieben?';
  }

  @override
  String aiRuleProposalBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Du hast $count solche Verschiebungen angenommen. Eine Regel erledigt das, ohne die KI zu fragen.',
      one: 'Du hast 1 solche Verschiebung angenommen.',
    );
    return '$_temp0';
  }

  @override
  String get aiCreateRule => 'Regel anlegen';

  @override
  String get aiDismiss => 'Verwerfen';

  @override
  String get aiRuleCreated =>
      'Regel angelegt. Du findest sie unter Einstellungen › KI.';

  @override
  String get aiSuggestionChip => 'KI-Vorschlag';

  @override
  String get aiSuggestionChipHint => 'KI-Vorschlag zeigen';

  @override
  String get aiSuggestionTitle => 'KI-Vorschlag';

  @override
  String get aiMenu => 'KI';

  @override
  String get aiSuggestName => 'Namen vorschlagen';

  @override
  String get aiSuggestFolder => 'Ordner vorschlagen';

  @override
  String get aiSuggestNames => 'Namen vorschlagen';

  @override
  String get aiSuggestFolders => 'Ordner vorschlagen';

  @override
  String get aiSuggestTags => 'Tags vorschlagen';

  @override
  String get aiSummarize => 'Zusammenfassen';

  @override
  String aiRequested(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'KI zu $count Dateien gefragt. Vorschläge erscheinen unter Prüfen.',
      one: 'KI um einen Vorschlag gebeten. Er erscheint unter Prüfen.',
    );
    return '$_temp0';
  }

  @override
  String aiNothingSuggested(String name) {
    return 'Die KI hat keinen Vorschlag für „$name“.';
  }

  @override
  String get aiOrganizeFolder => 'Diesen Ordner ordnen …';

  @override
  String aiOrganizeTitle(String name) {
    return '„$name“ ordnen';
  }

  @override
  String get aiOrganizeIntro =>
      'Die KI sieht sich jede Datei in diesem Ordner und seinen Unterordnern an und schlägt vor, was du auswählst. Über jeden Vorschlag entscheidest du unter Prüfen.';

  @override
  String get aiOrganizeNames => 'Namen für Dateien mit nichtssagenden Namen';

  @override
  String get aiOrganizeFolders => 'Einen passenderen Ordner für jede Datei';

  @override
  String get aiOrganizeTags => 'Tags';

  @override
  String get aiOrganizeKindOff => 'Aus unter Einstellungen › KI';

  @override
  String get aiOrganizeNote =>
      'Tresore und von KI ausgeschlossene Ordner werden übersprungen. Bis zu 5.000 Dateien.';

  @override
  String get aiOrganizeStart => 'Starten';

  @override
  String get aiOrganizeRunning => 'Die KI sieht sich die Dateien an …';

  @override
  String get aiOrganizeDone => 'Fertig';

  @override
  String get aiOrganizeQueued => 'Wartet auf den Start …';

  @override
  String aiOrganizeProgress(int done, int total) {
    return '$done von $total Dateien';
  }

  @override
  String aiOrganizeSkipped(int skipped, int failed) {
    return '$skipped übersprungen, $failed fehlgeschlagen';
  }

  @override
  String get aiOrganizePaused => 'Die Arbeit ist vorerst angehalten.';

  @override
  String aiOrganizeWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Vorschläge warten unter Prüfen.',
      one: '1 Vorschlag wartet unter Prüfen.',
    );
    return '$_temp0';
  }

  @override
  String get aiOrganizeNothing =>
      'Nichts vorzuschlagen: Diese Dateien sehen gut aus.';

  @override
  String get aiOrganizeBackground =>
      'Du kannst das schließen; die Arbeit läuft weiter und Vorschläge kommen unter Prüfen an.';

  @override
  String get aiSummaryTitle => 'Zusammenfassung';

  @override
  String get aiSummaryWorking => 'Wird zusammengefasst …';

  @override
  String get aiSummaryRefresh => 'Neu zusammenfassen';

  @override
  String aiSummaryBy(String model) {
    return 'Geschrieben von $model';
  }

  @override
  String get aiSummaryByAi => 'Von KI geschrieben';

  @override
  String get aiDetailsTitle => 'KI-Details';

  @override
  String get aiTagsTitle => 'Tags';

  @override
  String get aiFieldsTitle => 'Aus der Datei gelesen';

  @override
  String aiFieldsBy(String model) {
    return 'Gelesen von $model';
  }

  @override
  String get aiFieldType => 'Art';

  @override
  String get aiFieldIssuer => 'Von';

  @override
  String get aiFieldDate => 'Datum';

  @override
  String get aiFieldSubject => 'Betreff';

  @override
  String get aiFieldAmount => 'Betrag';

  @override
  String get aiFieldCaption => 'Beschreibung';

  @override
  String get aiDocTypeInvoice => 'Rechnung';

  @override
  String get aiDocTypeReceipt => 'Beleg';

  @override
  String get aiDocTypeContract => 'Vertrag';

  @override
  String get aiDocTypePayslip => 'Gehaltsabrechnung';

  @override
  String get aiDocTypeLetter => 'Brief';

  @override
  String get aiDocTypeStatement => 'Kontoauszug';

  @override
  String get aiDocTypeCertificate => 'Bescheinigung';

  @override
  String get aiDocTypeManual => 'Anleitung';

  @override
  String get aiDocTypeReport => 'Bericht';

  @override
  String get aiDocTypeNotes => 'Notizen';

  @override
  String get aiDocTypePresentation => 'Präsentation';

  @override
  String get aiDocTypeSpreadsheet => 'Tabelle';

  @override
  String get aiDocTypeScreenshot => 'Bildschirmfoto';

  @override
  String get aiDocTypePhoto => 'Foto';

  @override
  String get aiDocTypeScan => 'Scan';

  @override
  String get aiDocTypeOther => 'Sonstiges';

  @override
  String get aiFeatureNewTags => 'Neue Tags vorschlagen';

  @override
  String get aiFeatureNewTagsDescription =>
      'Sonst verwendet die KI nur Tags, die du schon hast.';

  @override
  String get aiFeatureNewFolders => 'Neue Ordner vorschlagen';

  @override
  String get aiFeatureNewFoldersDescription =>
      'Erlaubt der KI, einen Ordner vorzuschlagen, den es noch nicht gibt, wenn mindestens drei Dateien hineingehören. Er wird erst angelegt, wenn du annimmst.';

  @override
  String get aiReviewSettingsLabel => 'Vorschläge zum Prüfen';

  @override
  String aiReviewSettingsDescription(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Vorschläge warten.',
      one: '1 Vorschlag wartet.',
      zero: 'Gerade wartet nichts.',
    );
    return '$_temp0';
  }

  @override
  String get aiRulesTitle => 'Sortierregeln';

  @override
  String get aiRulesDescription =>
      'Werden vor jedem Modell geprüft: Eine Datei, die alle Bedingungen einer Regel erfüllt, wird für deren Ordner vorgeschlagen.';

  @override
  String get aiRulesEmpty =>
      'Noch keine Regeln. Prüfen bietet eine an, wenn du ein paar ähnliche Verschiebungen angenommen hast.';

  @override
  String get aiRuleAdd => 'Regel hinzufügen';

  @override
  String get aiRuleEdit => 'Regel bearbeiten';

  @override
  String get aiRuleName => 'Name';

  @override
  String get aiRuleWhen => 'Wenn eine Datei';

  @override
  String get aiRuleAnyType => 'Jede Art';

  @override
  String get aiRuleExtension => 'Endung';

  @override
  String get aiRulePattern => 'Namensmuster (* und ?)';

  @override
  String get aiRuleTarget => 'Verschieben nach';

  @override
  String get aiRuleChooseFolder => 'Ordner wählen';

  @override
  String aiRuleSummary(String conditions, String folder) {
    return '$conditions → $folder';
  }

  @override
  String get aiRuleNeedsName => 'Gib der Regel einen Namen.';

  @override
  String get aiRuleNeedsCondition => 'Lege mindestens eine Bedingung fest.';

  @override
  String get aiRuleNeedsFolder => 'Wähle den Ordner, in den Dateien kommen.';

  @override
  String get aiRuleDeleteTitle => 'Regel löschen?';

  @override
  String aiRuleDeleteBody(String name) {
    return '„$name“ sortiert keine Dateien mehr. Vorschläge, die sie schon gemacht hat, bleiben.';
  }

  @override
  String get aiErrorFeatureOff =>
      'Diese KI-Funktion ist unter Einstellungen › KI ausgeschaltet.';

  @override
  String get aiErrorNoContent =>
      'In dieser Datei gibt es keinen Text, mit dem die KI arbeiten kann.';

  @override
  String get aiErrorTooManyFiles =>
      'Dieser Ordner hat zu viele Dateien auf einmal. Wähle einen kleineren Ordner.';

  @override
  String get aiErrorTargetNotAllowed =>
      'Dorthin kann die KI keine Dateien legen: Es ist ein Tresor oder von KI ausgeschlossen.';

  @override
  String get aiErrorShareBoundary =>
      'Diese Verschiebung würde ändern, wer die Datei sehen kann, darum macht die KI sie nicht.';

  @override
  String get aiErrorNotUndoable =>
      'Diese Änderung lässt sich nicht rückgängig machen.';

  @override
  String get photosNav => 'Fotos';

  @override
  String get photosEmptyTitle => 'Noch keine Fotos';

  @override
  String get photosEmptyBody =>
      'Fotos und Videos, die du in NeoCloud aufbewahrst, erscheinen hier, die neuesten zuerst.';

  @override
  String get photosEmptyBackup => 'Dieses Handy sichern';

  @override
  String get photosEmptyOpenFiles => 'Zu den Dateien';

  @override
  String get photosLoadFailed => 'Deine Fotos konnten nicht geladen werden.';

  @override
  String photosSorting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Fotos werden nach Datum einsortiert…',
      one: '1 neues Foto wird nach Datum einsortiert…',
    );
    return '$_temp0';
  }

  @override
  String get photosBackupOff => 'Sicherung ist aus';

  @override
  String get photosBackupTurnOn => 'Einschalten';

  @override
  String get photosToday => 'Heute';

  @override
  String get photosSortingSection => 'Neue Fotos werden einsortiert…';

  @override
  String get photosUnknownDate => 'Datum unbekannt';

  @override
  String get photosYesterday => 'Gestern';

  @override
  String get photosZoomIn => 'Größere Fotos';

  @override
  String get photosZoomOut => 'Mehr Fotos auf einmal';

  @override
  String get photosSelectGroup => 'Alle hier auswählen';

  @override
  String get photosBlurOn => 'Fotos verschwommen zeigen';

  @override
  String get photosBlurOff => 'Fotos scharf zeigen';

  @override
  String get photosShareOne =>
      'Wähle ein Foto aus, um einen Link dazu zu teilen.';

  @override
  String get photosPhotoUnavailable =>
      'Dieses Foto kann nicht angezeigt werden.';

  @override
  String get photosLocalOnPhone => 'Auf diesem Handy';

  @override
  String get photosLocalBackUp => 'In NeoCloud sichern';

  @override
  String get photosLocalBackedUp => 'Gesichert';

  @override
  String get photosLocalChecking => 'Wird geprüft…';

  @override
  String get photosLocalBackingUp => 'Wird gesichert…';

  @override
  String get photosLocalSignIn =>
      'Verbinde dich mit NeoCloud, um das zu sichern.';

  @override
  String get photosLocalBackupFailed =>
      'Das konnte nicht gesichert werden. Versuch es noch einmal.';

  @override
  String get aiMoreActions => 'Weitere Aktionen';

  @override
  String get aiAcceptAllTab => 'Alle in diesem Reiter annehmen';

  @override
  String get aiRejectAllTab => 'Alle in diesem Reiter ablehnen';

  @override
  String aiAcceptAllTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Vorschläge annehmen?',
      one: '1 Vorschlag annehmen?',
    );
    return '$_temp0';
  }

  @override
  String get aiAcceptAllBody =>
      'Alle Vorschläge in diesem Reiter werden auf einmal übernommen. Du kannst sie gleich danach rückgängig machen.';

  @override
  String aiRejectAllTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Vorschläge ablehnen?',
      one: '1 Vorschlag ablehnen?',
    );
    return '$_temp0';
  }

  @override
  String get aiRejectAllBody =>
      'Alle Vorschläge in diesem Reiter werden verworfen. Deine Dateien bleiben, wie sie sind.';

  @override
  String aiRejectedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Vorschläge abgelehnt',
      one: '1 Vorschlag abgelehnt',
    );
    return '$_temp0';
  }

  @override
  String get duplicatesTab => 'Duplikate';

  @override
  String get duplicatesSubtitle =>
      'Kopien derselben Datei und Fotos, die sich gleichen. Entferne die überzähligen, um Platz zu schaffen.';

  @override
  String get duplicatesExactTitle => 'Identische Kopien';

  @override
  String duplicatesSimilarTitle(int percent) {
    return 'Ähnliche Fotos · $percent % gleich';
  }

  @override
  String duplicatesGroupSummary(int count, String size) {
    return '$count Dateien · $size können frei werden';
  }

  @override
  String get duplicatesKeep => 'Behalten';

  @override
  String get duplicatesRemove => 'Entfernen';

  @override
  String get duplicatesToggleHint =>
      'Tippe, um zwischen Behalten und Entfernen zu wechseln';

  @override
  String duplicatesTrashGroup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count in den Papierkorb',
      one: '1 in den Papierkorb',
    );
    return '$_temp0';
  }

  @override
  String get duplicatesNotDuplicates => 'Keine Duplikate';

  @override
  String duplicatesCleanUpAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle aufräumen ($count Dateien)',
      one: 'Alle aufräumen (1 Datei)',
    );
    return '$_temp0';
  }

  @override
  String duplicatesCleanUpTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien in den Papierkorb verschieben?',
      one: '1 Datei in den Papierkorb verschieben?',
    );
    return '$_temp0';
  }

  @override
  String get duplicatesCleanUpBody =>
      'In jeder Gruppe bleibt die mit „Behalten“ markierte Datei, die anderen kommen in den Papierkorb. Du kannst das gleich danach rückgängig machen oder sie später aus dem Papierkorb wiederherstellen.';

  @override
  String get duplicatesEmptyTitle => 'Keine Duplikate gefunden';

  @override
  String get duplicatesEmptyBody =>
      'Kopien derselben Datei und Fotos, die sich gleichen, erscheinen hier.';

  @override
  String duplicatesChecking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deine Fotos werden geprüft … noch $count',
      one: 'Deine Fotos werden geprüft … noch 1',
    );
    return '$_temp0';
  }

  @override
  String duplicatesTrashFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Dateien konnten nicht in den Papierkorb verschoben werden.',
      one: '1 Datei konnte nicht in den Papierkorb verschoben werden.',
    );
    return '$_temp0';
  }

  @override
  String get signingFieldText => 'Text';

  @override
  String get signingFieldSignature => 'Unterschrift';

  @override
  String get signingFieldInitials => 'Initialen';

  @override
  String get signingFieldDate => 'Datum';

  @override
  String get signingFieldNumber => 'Zahl';

  @override
  String get signingFieldImage => 'Bild';

  @override
  String get signingFieldCheckbox => 'Kontrollkästchen';

  @override
  String get signingFieldMultiple => 'Mehrfachauswahl';

  @override
  String get signingFieldRadio => 'Einzelauswahl';

  @override
  String get signingFieldSelect => 'Auswahlliste';

  @override
  String get signingFieldCells => 'Zeichenfelder';

  @override
  String get signingFieldStamp => 'Stempel';

  @override
  String get signingFieldPhone => 'Telefonnummer';

  @override
  String get signingFieldFile => 'Datei';

  @override
  String get signingFieldHeading => 'Überschrift';

  @override
  String get signingPrefFontSize => 'Schriftgröße';

  @override
  String get signingPrefAlign => 'Ausrichtung';

  @override
  String get signingPrefAlignLeft => 'Links';

  @override
  String get signingPrefAlignCenter => 'Zentriert';

  @override
  String get signingPrefAlignRight => 'Rechts';

  @override
  String get signingPrefPlaceholder => 'Hinweistext';

  @override
  String get signingPrefOptions => 'Auswahlmöglichkeiten';

  @override
  String get signingPrefMultiline => 'Mehrere Zeilen erlauben';

  @override
  String get signingPrefDateFormat => 'Datumsformat';

  @override
  String get signingPrefDefaultToday => 'Standardmäßig das heutige Datum';

  @override
  String get signingPrefMin => 'Kleinster Wert';

  @override
  String get signingPrefMax => 'Größter Wert';

  @override
  String get signingPrefDecimals => 'Nachkommastellen';

  @override
  String get signingPrefCells => 'Anzahl der Felder';

  @override
  String get signingIssueRequired => 'Das ist erforderlich.';

  @override
  String signingIssueTooLong(String limit) {
    return 'Bitte höchstens $limit Zeichen verwenden.';
  }

  @override
  String get signingIssueInvalidNumber => 'Bitte gib eine Zahl ein.';

  @override
  String signingIssueBelowMin(String limit) {
    return 'Bitte gib mindestens $limit ein.';
  }

  @override
  String signingIssueAboveMax(String limit) {
    return 'Bitte gib höchstens $limit ein.';
  }

  @override
  String signingIssueDecimals(String limit) {
    return 'Bitte höchstens $limit Nachkommastellen verwenden.';
  }

  @override
  String get signingIssueInvalidDate => 'Bitte gib ein gültiges Datum ein.';

  @override
  String get signingIssueInvalidPhone =>
      'Bitte gib eine gültige Telefonnummer ein.';

  @override
  String signingIssueCells(String limit) {
    return 'Bitte fülle alle $limit Felder aus.';
  }

  @override
  String get signingIssueNotAnOption => 'Bitte wähle eine der Möglichkeiten.';

  @override
  String signingOptionDefault(String number) {
    return 'Option $number';
  }

  @override
  String signingPartyDefaultName(String number) {
    return 'Partei $number';
  }

  @override
  String get signingSignatureTitle => 'Unterschrift hinzufügen';

  @override
  String get signingInitialsTitle => 'Initialen hinzufügen';

  @override
  String get signingTabDraw => 'Zeichnen';

  @override
  String get signingTabType => 'Tippen';

  @override
  String get signingTabUpload => 'Hochladen';

  @override
  String get signingPadHint => 'Hier unterschreiben';

  @override
  String get signingPadUndo => 'Rückgängig';

  @override
  String get signingPadClear => 'Löschen';

  @override
  String get signingTypeHint => 'Gib deinen Namen ein';

  @override
  String get signingTypePreview => 'Dein Name';

  @override
  String get signingUploadHint =>
      'Wähle ein Bild deiner Unterschrift, am besten dunkle Tinte auf hellem Hintergrund.';

  @override
  String get signingUploadChoose => 'Bild auswählen';

  @override
  String get signingUploadChange => 'Anderes Bild auswählen';

  @override
  String get signingUploadFailed =>
      'Dieses Bild konnte nicht gelesen werden. Versuche ein anderes.';

  @override
  String get signingApply => 'Übernehmen';

  @override
  String get signingUseForInitials => 'Auch für meine Initialen verwenden';

  @override
  String get signingPdfLoadFailed =>
      'Das Dokument konnte nicht angezeigt werden.';

  @override
  String get signingPrefFontType => 'Schriftstil';

  @override
  String get signingPrefFontRegular => 'Normal';

  @override
  String get signingPrefFontBold => 'Fett';

  @override
  String get signingPrefColor => 'Textfarbe';

  @override
  String get signingPrefBackground => 'Hintergrundfarbe';

  @override
  String get signingPrefValign => 'Vertikale Ausrichtung';

  @override
  String get signingPrefValignTop => 'Oben';

  @override
  String get signingPrefValignMiddle => 'Mitte';

  @override
  String get signingPrefValignBottom => 'Unten';

  @override
  String get signingNav => 'Signaturen';

  @override
  String get signingPrepare => 'Zum Signieren vorbereiten…';

  @override
  String get signingPreparing => 'Dokument wird vorbereitet…';

  @override
  String get signingPrepareFailed =>
      'Das Dokument konnte nicht vorbereitet werden.';

  @override
  String get signingUnsupportedFile =>
      'Diese Dateiart kann nicht signiert werden. Nimm ein Dokument, ein PDF oder ein Bild.';

  @override
  String get signingOfficeUnavailable =>
      'Dieses Dokument kann hier nicht umgewandelt werden. Speichere die Datei zuerst als PDF.';

  @override
  String get signingFlattened =>
      'Dieses PDF hatte Formularfelder. Sie sind jetzt Teil der Seite, man kann also nicht hineinschreiben. Mit \"Felder erkennen\" im Editor setzt du Felder an dieselben Stellen.';

  @override
  String get signingSearchHint => 'Dokumente suchen';

  @override
  String get signingFilterAll => 'Alle';

  @override
  String get signingStatusDraft => 'Entwurf';

  @override
  String get signingStatusSent => 'Wartet';

  @override
  String get signingStatusInProgress => 'In Arbeit';

  @override
  String get signingStatusFinalizing => 'Wird abgeschlossen';

  @override
  String get signingStatusCompleted => 'Abgeschlossen';

  @override
  String get signingStatusDeclined => 'Abgelehnt';

  @override
  String get signingStatusExpired => 'Abgelaufen';

  @override
  String get signingStatusCanceled => 'Abgebrochen';

  @override
  String get signingEmptyTitle => 'Noch nichts zu signieren';

  @override
  String get signingEmptyBody =>
      'Wähle ein PDF oder Bild aus deinen Dateien, setze Signatur- und Textfelder darauf und schicke jeder Person einen eigenen Link. Ein Konto brauchen sie nicht.';

  @override
  String get signingChooseFile => 'Datei wählen';

  @override
  String get signingPickerTitle => 'Datei zum Signieren wählen';

  @override
  String get signingPickerEmpty => 'Kein PDF oder Bild in diesem Ordner.';

  @override
  String get signingQuickAction => 'Selbst unterschreiben…';

  @override
  String get signingQuickTitle => 'Selbst unterschreiben';

  @override
  String get signingQuickPickerTitle =>
      'Datei zum Selbst-Unterschreiben wählen';

  @override
  String get signingQuickUpload => 'Datei hierher hochladen';

  @override
  String get signingQuickUploadHint =>
      'Wird in diesem Ordner gespeichert, die unterschriebene Kopie daneben.';

  @override
  String get signingQuickUploading => 'Wird hochgeladen…';

  @override
  String get signingQuickHint =>
      'Wähle aus, was du hinzufügen willst, und tippe dann auf die Stelle im Dokument. Ziehe ein Feld, um es zu verschieben.';

  @override
  String get signingQuickName => 'Name';

  @override
  String get signingQuickYourName => 'Dein Name';

  @override
  String get signingQuickNameHint => 'Kommt in Namensfelder und ins Protokoll.';

  @override
  String get signingQuickYourSignature => 'Deine Unterschrift';

  @override
  String get signingQuickYourInitials => 'Deine Initialen';

  @override
  String get signingQuickAdd => 'Hinzufügen';

  @override
  String get signingQuickChange => 'Ändern';

  @override
  String get signingQuickFromProfile => 'Aus deinem Signaturprofil';

  @override
  String get signingQuickOnlyNow => 'Nur für dieses Dokument';

  @override
  String get signingQuickDrawNew => 'Neu erstellen';

  @override
  String get signingQuickKeepTitle => 'Für das nächste Mal behalten?';

  @override
  String get signingQuickKeepBody =>
      'Sie wird verschlüsselt in deinem Signaturprofil gespeichert und beim Unterschreiben angeboten. Du kannst sie unter Einstellungen › Signaturprofil entfernen.';

  @override
  String get signingQuickKeep => 'Behalten';

  @override
  String get signingQuickDontKeep => 'Nur dieses Mal';

  @override
  String signingQuickSavedTo(String file) {
    return 'Die unterschriebene Kopie wird als „$file“ neben dem Original gespeichert, mit digitalem Siegel und Protokoll.';
  }

  @override
  String get signingQuickConsent =>
      'Mit „Unterschreiben und speichern“ bist du einverstanden, dieses Dokument elektronisch zu unterschreiben.';

  @override
  String get signingQuickSubmit => 'Unterschreiben und speichern';

  @override
  String get signingQuickNothingPlaced =>
      'Platziere zuerst mindestens ein Feld im Dokument.';

  @override
  String get signingQuickNeedName => 'Gib deinen Namen ein.';

  @override
  String signingQuickTooMany(String count) {
    return 'Beim Selbst-Unterschreiben gehen höchstens $count Felder.';
  }

  @override
  String get signingQuickDone =>
      'Unterschrieben. Die unterschriebene Kopie wird neben dem Original gespeichert.';

  @override
  String get signingQuickFailed =>
      'Das Dokument konnte nicht unterschrieben werden.';

  @override
  String get signingOpen => 'Öffnen';

  @override
  String get signingDuplicate => 'Duplizieren';

  @override
  String get signingDiscard => 'Entwurf verwerfen';

  @override
  String get signingDiscardTitle => 'Diesen Entwurf verwerfen?';

  @override
  String get signingDiscardBody =>
      'Der Entwurf mit seinen Parteien und Feldern wird gelöscht. Die Originaldatei bleibt in deinem Ordner.';

  @override
  String get signingDeleteDoc => 'Löschen';

  @override
  String get signingCancelDoc => 'Signieren abbrechen';

  @override
  String get signingCancelTitle => 'Dokument abbrechen?';

  @override
  String get signingCancelBody =>
      'Alle Links funktionieren dann nicht mehr. Du kannst das Dokument duplizieren und neu starten.';

  @override
  String get signingDeleteTitle => 'Dokument löschen?';

  @override
  String get signingDeleteBody =>
      'Das Dokument und sein Verlauf werden entfernt. Eine signierte Datei in deinem Ordner bleibt erhalten.';

  @override
  String get signingKeep => 'Behalten';

  @override
  String signingProgressCount(String done, String total) {
    return '$done von $total signiert';
  }

  @override
  String signingUpdatedAt(String time) {
    return 'Aktualisiert $time';
  }

  @override
  String get signingLoadFailed => 'Die Dokumente konnten nicht geladen werden.';

  @override
  String get signingRetry => 'Nochmal versuchen';

  @override
  String get signingSaved => 'Gespeichert';

  @override
  String get signingSaving => 'Speichert…';

  @override
  String get signingUnsaved => 'Nicht gespeicherte Änderungen';

  @override
  String get signingSaveFailed => 'Speichern fehlgeschlagen. Neuer Versuch…';

  @override
  String get signingSend => 'Senden';

  @override
  String get signingTitleHint => 'Titel des Dokuments';

  @override
  String get signingLeaveTitle => 'Mit ungespeicherten Änderungen verlassen?';

  @override
  String get signingLeaveBody =>
      'Deine letzten Änderungen sind noch nicht gespeichert.';

  @override
  String get signingLeave => 'Verlassen';

  @override
  String get signingStay => 'Bleiben';

  @override
  String get signingParties => 'Parteien';

  @override
  String get signingAddParty => 'Partei hinzufügen';

  @override
  String get signingRenameParty => 'Umbenennen';

  @override
  String get signingDeleteParty => 'Entfernen';

  @override
  String signingDeletePartyTitle(String name) {
    return '$name entfernen?';
  }

  @override
  String get signingDeletePartyBody =>
      'Die Felder dieser Partei werden mit entfernt.';

  @override
  String get signingPartyName => 'Name';

  @override
  String get signingPartyEmail => 'E-Mail (optional)';

  @override
  String get signingFields => 'Felder';

  @override
  String get signingAutodetect => 'Felder erkennen';

  @override
  String get signingRotateLeft => 'Seite nach links drehen';

  @override
  String get signingRotateRight => 'Seite nach rechts drehen';

  @override
  String get signingRotateAll => 'Alle Seiten drehen';

  @override
  String get signingRotateAllLeft => 'Alle Seiten nach links drehen';

  @override
  String get signingRotateAllRight => 'Alle Seiten nach rechts drehen';

  @override
  String get signingRotateAllHalf => 'Alle Seiten auf den Kopf stellen';

  @override
  String get signingRotateFailed => 'Die Seiten konnten nicht gedreht werden.';

  @override
  String get signingEventPagesRotated => 'Seiten gedreht';

  @override
  String get signingPlaceHint =>
      'Zieh ein Feld auf die Seite oder tippe es an und tippe dann auf die Seite.';

  @override
  String signingPlaceArmed(String type) {
    return 'Tippe auf die Seite, um zu platzieren: $type';
  }

  @override
  String get signingPages => 'Seiten';

  @override
  String get signingZoomIn => 'Vergrößern';

  @override
  String get signingZoomOut => 'Verkleinern';

  @override
  String get signingZoomFit => 'An Breite anpassen';

  @override
  String get signingUndo => 'Rückgängig';

  @override
  String get signingRedo => 'Wiederholen';

  @override
  String get signingDuplicateField => 'Feld duplizieren';

  @override
  String get signingDeleteField => 'Feld löschen';

  @override
  String get signingFieldSettings => 'Feldeinstellungen';

  @override
  String get signingNoSelection =>
      'Wähle ein Feld, um seine Einstellungen zu ändern.';

  @override
  String get signingFieldLabel => 'Beschriftung';

  @override
  String get signingRequired => 'Pflichtfeld';

  @override
  String get signingReadonly => 'Von dir ausgefüllt, nur lesbar';

  @override
  String get signingDefaultValue => 'Vorgabewert';

  @override
  String get signingFieldParty => 'Gehört zu';

  @override
  String get signingAddChoice => 'Auswahl hinzufügen';

  @override
  String signingChoiceLabel(String number) {
    return 'Auswahl $number';
  }

  @override
  String get signingRemoveChoice => 'Auswahl entfernen';

  @override
  String get signingProblemOptions => 'Füge mindestens eine Auswahl hinzu.';

  @override
  String get signingProblemOptionsUnique =>
      'Jede Auswahl muss anders und darf nicht leer sein.';

  @override
  String get signingProblemRange => 'Der kleinste Wert liegt über dem größten.';

  @override
  String get signingProblemLength =>
      'Die Mindestlänge liegt über der Höchstlänge.';

  @override
  String get signingProblemSelect =>
      'Die Mindestzahl an Auswahlen liegt über der Höchstzahl.';

  @override
  String get signingProblemFontSize =>
      'Die Schriftgröße liegt zwischen 6 und 72.';

  @override
  String get signingProblemCells => 'Nimm 1 bis 50 Kästchen.';

  @override
  String get signingProblemDefault =>
      'Der Vorgabewert passt nicht zu diesen Einstellungen.';

  @override
  String get signingProblemsBlock =>
      'Einige Felder brauchen erst Aufmerksamkeit. Sie sind in der Liste markiert.';

  @override
  String get signingLockedTitle => 'Dieses Dokument ist gesperrt';

  @override
  String get signingLockedBody =>
      'Jemand hat schon einen Link geöffnet, daher lassen sich Felder und Parteien nicht mehr ändern. Dupliziere es für eine neue Version.';

  @override
  String get signingDuplicateAsNew => 'Als neu duplizieren';

  @override
  String get signingConflict =>
      'Dieses Dokument lässt sich nicht mehr bearbeiten. Lade es neu, um zu sehen, was sich geändert hat.';

  @override
  String get signingReload => 'Neu laden';

  @override
  String get signingSendTitle => 'Empfänger';

  @override
  String get signingSendIntro =>
      'Prüfe, wer unterschreibt und wie. Jede Person bekommt einen eigenen Link.';

  @override
  String get signingOrderLabel => 'Reihenfolge';

  @override
  String get signingOrderPreserved => 'Nacheinander';

  @override
  String get signingOrderRandom => 'Beliebig';

  @override
  String get signingExpiry => 'Links gültig bis';

  @override
  String get signingNoExpiry => 'Kein Ablauf';

  @override
  String get signingLanguage => 'Sprache der Signierseite';

  @override
  String get signingNameRequired => 'Bitte gib einen Namen ein.';

  @override
  String get signingEmailInvalid =>
      'Diese E-Mail-Adresse sieht nicht richtig aus.';

  @override
  String signingPartyNoFields(String name) {
    return '$name hat noch nichts auszufüllen. Füge zuerst ein Feld hinzu.';
  }

  @override
  String signingPartyNoRequired(String name) {
    return '$name hat keine Pflichtfelder und könnte ohne etwas zu tun abschließen.';
  }

  @override
  String get signingSendAnyway => 'Trotzdem senden';

  @override
  String get signingSendFailed => 'Das Dokument konnte nicht gesendet werden.';

  @override
  String get signingLinksTitle => 'Die Links sind bereit';

  @override
  String get signingLinksWarning =>
      'Diese Links siehst du nur jetzt. Wenn du einen verlierst, erstelle der Person einen neuen Link; der alte funktioniert dann nicht mehr.';

  @override
  String get signingCopyLink => 'Link kopieren';

  @override
  String get signingLinkCopied => 'Link kopiert';

  @override
  String get signingShowQr => 'QR-Code';

  @override
  String get signingDone => 'Fertig';

  @override
  String get signingTimeline => 'Verlauf';

  @override
  String get signingEventCreated => 'Dokument erstellt';

  @override
  String get signingEventUpdated => 'Felder nach dem Senden geändert';

  @override
  String get signingEventSent => 'Zum Signieren gesendet';

  @override
  String signingEventLinkRegenerated(String party) {
    return 'Neuer Link für $party';
  }

  @override
  String signingEventRevoked(String party) {
    return 'Link von $party deaktiviert';
  }

  @override
  String signingEventOpened(String party) {
    return '$party hat das Dokument geöffnet';
  }

  @override
  String signingEventConsented(String party) {
    return '$party hat der elektronischen Signatur zugestimmt';
  }

  @override
  String signingEventPartyCompleted(String party) {
    return '$party hat signiert';
  }

  @override
  String signingEventPartyDeclined(String party) {
    return '$party hat abgelehnt';
  }

  @override
  String get signingEventCompleted => 'Alle haben signiert';

  @override
  String get signingEventFinalized => 'Signierte Datei erstellt';

  @override
  String get signingEventCanceled => 'Dokument abgebrochen';

  @override
  String get signingEventExpired => 'Dokument abgelaufen';

  @override
  String get signingEventFinalDownloaded => 'Signierte Datei heruntergeladen';

  @override
  String get signingEventOther => 'Es ist etwas passiert';

  @override
  String get signingPartyPending => 'Noch nicht geöffnet';

  @override
  String get signingPartyWaiting => 'Wartet auf die Reihe';

  @override
  String get signingPartyOpened => 'Geöffnet';

  @override
  String get signingPartyCompleted => 'Signiert';

  @override
  String get signingPartyDeclined => 'Abgelehnt';

  @override
  String signingDeclineReason(String reason) {
    return 'Grund: $reason';
  }

  @override
  String get signingRegenerate => 'Neuer Link';

  @override
  String get signingRegenerateTitle => 'Neuen Link erstellen?';

  @override
  String get signingRegenerateBody =>
      'Der alte Link funktioniert sofort nicht mehr. Der neue wird nur einmal angezeigt.';

  @override
  String get signingRevoke => 'Link deaktivieren';

  @override
  String get signingRevokeTitle => 'Diesen Link deaktivieren?';

  @override
  String get signingRevokeBody =>
      'Die Person kann das Dokument nicht mehr öffnen, bis du einen neuen Link erstellst.';

  @override
  String signingNewLinkTitle(String name) {
    return 'Neuer Link für $name';
  }

  @override
  String get signingNoLink => 'Kein aktiver Link';

  @override
  String signingLinkHint(String hint) {
    return 'Link endet auf $hint';
  }

  @override
  String get signingAuditDownload => 'Protokoll herunterladen (JSON)';

  @override
  String get signingAuditSaved => 'Protokoll gespeichert';

  @override
  String get signingVerify => 'Protokoll prüfen';

  @override
  String signingChainOk(String count) {
    return 'Das Protokoll ist unverändert ($count Einträge).';
  }

  @override
  String signingChainBroken(String id) {
    return 'Das Protokoll stimmt nicht überein (Eintrag $id).';
  }

  @override
  String get signingOpenSigned => 'Signierte Datei öffnen';

  @override
  String get signingDownloadSigned => 'Signiertes PDF herunterladen';

  @override
  String get signingFinalizing => 'Die signierte Datei wird erstellt…';

  @override
  String get signingFinalizeFailed =>
      'Die signierte Datei ist noch nicht fertig. NeoCloud versucht es weiter.';

  @override
  String get signingRetryNow => 'Jetzt versuchen';

  @override
  String get signingPreview => 'Vorschau';

  @override
  String signingExpiresOn(String date) {
    return 'Läuft ab am $date';
  }

  @override
  String get signingSignedBadge => 'Signiert';

  @override
  String get signingPrefMinLength => 'Kürzeste Länge';

  @override
  String get signingPrefMaxLength => 'Längste Länge';

  @override
  String get signingPrefTextFormat => 'Erlaubter Text';

  @override
  String get signingPrefFormatAny => 'Beliebiger Text';

  @override
  String get signingPrefFormatEmail => 'E-Mail-Adresse';

  @override
  String get signingPrefNumberFormat => 'Zahlenformat';

  @override
  String get signingPrefFormatPlain => 'Einfach';

  @override
  String get signingPrefFormatComma => '1,234.56';

  @override
  String get signingPrefFormatDot => '1.234,56';

  @override
  String get signingPrefFormatSpace => '1 234,56';

  @override
  String get signingPrefFormatUsd => 'US-Dollar';

  @override
  String get signingPrefFormatEur => 'Euro';

  @override
  String get signingPrefFormatGbp => 'Pfund';

  @override
  String get signingPrefCharset => 'Erlaubte Zeichen';

  @override
  String get signingPrefCharsAny => 'Beliebig';

  @override
  String get signingPrefCharsDigits => 'Ziffern';

  @override
  String get signingPrefCharsLetters => 'Buchstaben';

  @override
  String get signingPrefMinSelect => 'Mindestens wählen';

  @override
  String get signingPrefMaxSelect => 'Höchstens wählen';

  @override
  String get signingFinish => 'Zurück zur Liste';

  @override
  String get signingSourceGone =>
      'Die Originaldatei ist weg, das Dokument funktioniert aber weiter.';

  @override
  String get signingSubtitle =>
      'Dokumente, die du zum Signieren verschickst, und wie weit sie sind.';

  @override
  String get signingLoadMore => 'Mehr laden';

  @override
  String get signingNoResults => 'Keine passenden Dokumente.';

  @override
  String get signingPublicLanguage => 'Sprache';

  @override
  String get signingPublicMore => 'Weitere Optionen';

  @override
  String get signingPublicDecline => 'Nicht unterschreiben';

  @override
  String get signingPublicDeclineTitle => 'Unterschrift ablehnen?';

  @override
  String get signingPublicDeclineBody =>
      'Der Absender erfährt, dass du nicht unterschrieben hast. Danach kann niemand das Dokument mehr unterschreiben.';

  @override
  String get signingPublicDeclineReason => 'Grund (optional)';

  @override
  String get signingPublicDeclineConfirm => 'Ablehnen';

  @override
  String get signingPublicInvalidTitle => 'Dieser Link ist nicht mehr gültig';

  @override
  String get signingPublicInvalidBody =>
      'Er wurde vielleicht ersetzt oder abgeschaltet. Bitte den Absender um einen neuen Link.';

  @override
  String get signingPublicRateTitle => 'Zu viele Anfragen';

  @override
  String get signingPublicRateBody =>
      'Bitte warte einen Moment und versuche es dann erneut.';

  @override
  String get signingPublicInProgressTitle =>
      'Jemand anderes unterschreibt gerade';

  @override
  String get signingPublicInProgressBody =>
      'Jemand anderes unterschreibt dieses Dokument gerade. Bitte versuche es in ein paar Minuten erneut.';

  @override
  String get signingPublicAlreadySignedTitle => 'Bereits unterschrieben';

  @override
  String get signingPublicAlreadySignedBody =>
      'Jemand anderes hat das Unterschreiben über diesen Link bereits abgeschlossen.';

  @override
  String get signingPublicOfflineTitle => 'Server nicht erreichbar';

  @override
  String get signingPublicOfflineBody =>
      'Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get signingPublicServerTitle => 'Etwas ist schiefgelaufen';

  @override
  String get signingPublicServerBody =>
      'Die Seite konnte nicht geladen werden. Bitte versuche es gleich noch einmal.';

  @override
  String get signingPublicWaitingTitle => 'Du bist noch nicht an der Reihe';

  @override
  String signingPublicWaitingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zuerst müssen noch $count weitere Personen unterschreiben',
      one: 'Zuerst muss noch 1 weitere Person unterschreiben',
    );
    return '$_temp0. Du kannst diese Seite offen lassen, sie aktualisiert sich von selbst.';
  }

  @override
  String get signingPublicCheckNow => 'Jetzt prüfen';

  @override
  String get signingPublicToday => 'Heute';

  @override
  String get signingSavedTitle => 'Auf diesem Gerät gespeichert';

  @override
  String get signingSavedUse => 'Diese verwenden';

  @override
  String get signingSavedRemove => 'Entfernen';

  @override
  String get signingSavedRemoveAll => 'Alle entfernen';

  @override
  String get signingSaveOnDevice => 'Auf diesem Gerät speichern';

  @override
  String get signingSaveOnDeviceNote =>
      'Bleibt nur auf diesem Gerät. Niemand sonst kann es sehen.';

  @override
  String get signingDownloadWithCertificate =>
      'Mit Signaturseiten herunterladen';

  @override
  String get signingDownloadWithoutCertificate =>
      'Ohne Signaturseiten herunterladen';

  @override
  String get signingDownloadMore => 'Weitere Download-Optionen';

  @override
  String get signingPublicPartDoneTitle =>
      'Du hast das Dokument unterschrieben';

  @override
  String signingPublicPartDoneBody(int done, int total) {
    return 'Danke! $done von $total haben unterschrieben. Sobald alle unterschrieben haben, kannst du die signierte Kopie hier herunterladen.';
  }

  @override
  String get signingPublicAllDoneTitle => 'Dokument abgeschlossen';

  @override
  String get signingPublicAllDoneBody =>
      'Alle haben unterschrieben. Lade deine Kopie des signierten Dokuments herunter.';

  @override
  String get signingPublicPreparing =>
      'Alle haben unterschrieben. Die signierte Kopie wird vorbereitet, das dauert meist nur wenige Sekunden.';

  @override
  String get signingPublicDownload => 'Signiertes Dokument herunterladen';

  @override
  String get signingPublicDownloadFailed =>
      'Der Download hat nicht geklappt. Bitte versuche es erneut.';

  @override
  String get signingPublicClosedNote =>
      'Du kannst diese Seite jetzt schließen.';

  @override
  String get signingPublicDeclinedTitle => 'Dieses Dokument wurde abgelehnt';

  @override
  String get signingPublicDeclinedBody =>
      'Jemand hat die Unterschrift abgelehnt, deshalb kann es nicht mehr unterschrieben werden. Frag beim Absender nach, falls du ein neues brauchst.';

  @override
  String get signingPublicExpiredTitle => 'Diese Anfrage ist abgelaufen';

  @override
  String get signingPublicExpiredBody =>
      'Die Zeit zum Unterschreiben ist abgelaufen. Bitte den Absender um einen neuen Link.';

  @override
  String get signingPublicCanceledTitle =>
      'Der Absender hat diese Anfrage zurückgezogen';

  @override
  String get signingPublicCanceledBody =>
      'Hier ist nichts mehr zu unterschreiben. Frag beim Absender nach, falls du das für einen Fehler hältst.';

  @override
  String get signingPublicLockedTitle =>
      'Dieses Dokument kann gerade nicht unterschrieben werden';

  @override
  String get signingPublicLockedBody =>
      'Bitte versuche es später noch einmal oder frag den Absender.';

  @override
  String signingPublicIntroTitle(String title) {
    return '„$title“ unterschreiben';
  }

  @override
  String get signingPublicIntroLead =>
      'Lies das Dokument, fülle deine Felder aus und unterschreibe. Das dauert nur wenige Minuten.';

  @override
  String signingPublicFieldCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Felder auszufüllen',
      one: '1 Feld auszufüllen',
    );
    return '$_temp0';
  }

  @override
  String signingPublicExpires(String date) {
    return 'Offen bis $date';
  }

  @override
  String get signingPublicConsentTitle => 'Elektronisch unterschreiben';

  @override
  String get signingPublicConsentCheck =>
      'Ich bin einverstanden, dieses Dokument elektronisch zu unterschreiben.';

  @override
  String get signingPublicNameLabel => 'Dein vollständiger Name';

  @override
  String get signingPublicNameRequired =>
      'Bitte gib deinen vollständigen Namen ein.';

  @override
  String get signingPublicConsentRequired =>
      'Bitte stimme zu, um fortzufahren.';

  @override
  String signingPublicProgress(int current, int total) {
    return '$current von $total';
  }

  @override
  String signingPublicProgressLabel(int current, int total, String name) {
    return 'Feld $current von $total: $name';
  }

  @override
  String get signingPublicNext => 'Weiter';

  @override
  String get signingPublicBack => 'Zurück';

  @override
  String get signingPublicSkip => 'Überspringen';

  @override
  String get signingPublicReviewAction => 'Prüfen';

  @override
  String get signingPublicRequired => 'Pflichtfeld';

  @override
  String get signingPublicOptional => 'Optional';

  @override
  String get signingPublicAllFields => 'Alle Felder';

  @override
  String get signingPublicStateDone => 'Fertig';

  @override
  String get signingPublicStateOpen => 'Offen';

  @override
  String get signingPublicStateEmpty => 'Leer';

  @override
  String get signingPublicTypeHere => 'Hier eingeben';

  @override
  String get signingPublicPickDate => 'Datum wählen';

  @override
  String signingPublicDateFormat(String format) {
    return 'Format: $format';
  }

  @override
  String signingPublicCellsHint(int count) {
    return '$count Zeichen';
  }

  @override
  String get signingPublicChoose => 'Auswählen …';

  @override
  String get signingPublicAddSignature => 'Unterschrift hinzufügen';

  @override
  String get signingPublicAddInitials => 'Kürzel hinzufügen';

  @override
  String get signingPublicChange => 'Ändern';

  @override
  String get signingPublicRemove => 'Entfernen';

  @override
  String get signingPublicChoosePicture => 'Bild auswählen';

  @override
  String get signingPublicChooseFile => 'Datei auswählen';

  @override
  String get signingPublicReplaceFile => 'Andere wählen';

  @override
  String get signingPublicPickFailed =>
      'Das konnte nicht gelesen werden. Versuche eine andere Datei.';

  @override
  String signingPublicTooLarge(String size) {
    return 'Die Datei ist zu groß. Wähle eine bis $size.';
  }

  @override
  String get signingPublicUploaded => 'Hinzugefügt';

  @override
  String get signingPublicSaving => 'Wird gespeichert …';

  @override
  String get signingPublicSavedAll => 'Alle Eingaben gespeichert';

  @override
  String get signingPublicOfflineBanner =>
      'Keine Verbindung. Deine Eingaben bleiben erhalten und werden gespeichert, sobald du wieder online bist.';

  @override
  String get signingPublicRetryNow => 'Jetzt versuchen';

  @override
  String get signingPublicReviewTitle => 'Prüfe deine Eingaben';

  @override
  String get signingPublicReviewLead =>
      'Prüfe alles, bevor du abschließt. Danach kannst du deine Eingaben nicht mehr ändern.';

  @override
  String signingPublicMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pflichtfelder fehlen',
      one: '1 Pflichtfeld fehlt',
    );
    return '$_temp0';
  }

  @override
  String get signingPublicFinish => 'Abschließen';

  @override
  String get signingPublicFinishing => 'Wird abgeschlossen …';

  @override
  String get signingPublicEdit => 'Bearbeiten';

  @override
  String get signingPublicFinishFailed =>
      'Abschließen hat nicht geklappt. Bitte versuche es erneut.';

  @override
  String get signingPublicFinishOffline =>
      'Deine Eingaben konnten ohne Verbindung nicht gespeichert werden. Sie bleiben erhalten, versuche es erneut, sobald du online bist.';

  @override
  String get signingPublicChanged =>
      'Das Dokument hat sich inzwischen geändert. Wir haben es neu geladen.';

  @override
  String get signingPublicLeaveTitle => 'Seite verlassen?';

  @override
  String get signingPublicLeaveBody =>
      'Einige Eingaben sind noch nicht gespeichert. Wenn du jetzt gehst, gehen sie verloren.';

  @override
  String get signingPublicLeave => 'Verlassen';

  @override
  String get signingPublicStay => 'Bleiben';

  @override
  String signingPublicDocumentPage(int number) {
    return 'Seite $number';
  }

  @override
  String get signingPublicNoFields =>
      'Für dich gibt es nichts auszufüllen. Prüfe und schließe ab.';

  @override
  String get signingPublicLoadingDocument => 'Dokument wird geladen …';

  @override
  String get signingPublicSignatureSaved => 'Unterschrift hinzugefügt';

  @override
  String get signingProblemPrefRange =>
      'Eine Einstellung liegt außerhalb des erlaubten Bereichs.';

  @override
  String get signingPaletteHint =>
      'Auf die Seite ziehen, oder antippen und dann auf die Seite tippen';

  @override
  String get signingPartyEditTitle => 'Partei bearbeiten';

  @override
  String get signingColorNone => 'Standard';

  @override
  String get signingSave => 'Speichern';

  @override
  String get signingTabSettings => 'Einstellungen';

  @override
  String get emailResetTitle => 'Passwort zurücksetzen';

  @override
  String get emailResetBody =>
      'Gib deinen Benutzernamen oder die E-Mail-Adresse deines Kontos ein. NeoCloud schickt dir einen Link zum Zurücksetzen, wenn es das Konto findet.';

  @override
  String get emailSendLink => 'Link senden';

  @override
  String get emailResetLinkSent =>
      'Wenn das Konto eine bestätigte E-Mail-Adresse hat, schickt NeoCloud einen Link zum Zurücksetzen des Passworts.';

  @override
  String emailCheckInbox(String email) {
    return 'Wir haben einen Bestätigungslink an $email geschickt. Bestätige deine Adresse und melde dich dann an.';
  }

  @override
  String get emailCheckInboxNoAddress =>
      'Bestätige dein NeoCloud-Konto über den Link in deiner E-Mail, bevor du dich anmeldest.';

  @override
  String get emailResendConfirmation => 'Bestätigungs-E-Mail erneut senden';

  @override
  String get emailConfirmationResent =>
      'Wenn dieses Konto noch auf die Bestätigung wartet, haben wir einen neuen Link geschickt.';

  @override
  String get emailNotConfirmedError =>
      'Bestätige zuerst deine E-Mail-Adresse, bevor du dich anmeldest. Den Link haben wir dir bei der Registrierung geschickt.';

  @override
  String get emailSendFailedError =>
      'Die Bestätigungs-E-Mail konnte nicht gesendet werden. Bitte versuche es später noch einmal.';

  @override
  String get emailVerifiedLabel => 'Bestätigt';

  @override
  String get emailUnverifiedLabel => 'Nicht bestätigt';

  @override
  String emailCurrent(String email) {
    return 'Aktuelle E-Mail-Adresse: $email';
  }

  @override
  String get emailNone => 'Noch keine E-Mail-Adresse.';

  @override
  String get emailSave => 'E-Mail speichern';

  @override
  String get emailSaved => 'E-Mail-Adresse gespeichert.';

  @override
  String emailPending(String email) {
    return 'Wir haben einen Bestätigungslink an $email geschickt. Bis du bestätigst, gilt weiter deine bisherige Adresse.';
  }

  @override
  String get emailConfirmationSent => 'Bestätigungs-E-Mail gesendet.';

  @override
  String get emailAdminTitle => 'E-Mail';

  @override
  String get emailAdminDescription =>
      'Das Postfach, von dem NeoCloud Bestätigungen, Passwort-Links und Konto-Hinweise verschickt.';

  @override
  String get emailReady => 'Bereit';

  @override
  String get emailNotConfigured => 'Nicht eingerichtet';

  @override
  String get emailSendWith => 'Senden mit';

  @override
  String get emailSendWithSmtp => 'SMTP-Server (unten)';

  @override
  String get emailSendWithMailboxHelper =>
      'E-Mails gehen über dieses NeoRouter-Postfach, ein SMTP-Server ist nicht nötig.';

  @override
  String get emailNeoRouterMailboxHint =>
      'Um ein NeoRouter-Postfach zu nutzen, erlaube dieser App in NeoRouter unter API-Schlüssel → E-Mail-Zugriff, daraus zu senden.';

  @override
  String get emailNeoRouterOff =>
      'E-Mail ist in NeoRouter ausgeschaltet. Schalte sie dort unter Erweiterungen ein oder sende über einen SMTP-Server.';

  @override
  String get emailOffInNeoRouter => 'In NeoRouter aus';

  @override
  String get emailNeoRouterConnection => 'NeoRouter-Verbindung';

  @override
  String emailMissingNote(String fields) {
    return 'Konto-E-Mails sind aus, bis diese Angaben gesetzt sind: $fields.';
  }

  @override
  String get emailSenderAddress => 'Absenderadresse';

  @override
  String get emailSenderHint => 'NeoCloud <no-reply@example.com>';

  @override
  String get emailSmtpHost => 'SMTP-Server';

  @override
  String get emailSmtpPort => 'SMTP-Port';

  @override
  String get emailSmtpUser => 'SMTP-Benutzername';

  @override
  String get emailSmtpPassword => 'SMTP-Passwort';

  @override
  String get emailReplyTo => 'Antwortadresse';

  @override
  String get emailBrandName => 'Markenname';

  @override
  String get emailPublicUrl => 'Öffentliche URL (Überschreibung)';

  @override
  String get emailPublicUrlHelper =>
      'Für Links in E-Mails. Leer verwendet die öffentliche URL des Servers.';

  @override
  String get emailSupportUrl => 'Support-URL';

  @override
  String get emailLinkLifetime => 'Gültigkeit der Links (Stunden)';

  @override
  String get emailLinkLifetimeHelper =>
      'Wie lange Bestätigungslinks gültig bleiben.';

  @override
  String get emailValueStored => 'Ein Wert ist gespeichert.';

  @override
  String get emailNothingStored => 'Noch nichts gespeichert.';

  @override
  String get emailLeaveBlank =>
      'Leer lassen, um den gespeicherten Wert zu behalten';

  @override
  String get emailImplicitTls => 'Implizites TLS';

  @override
  String get emailImplicitTlsHelper =>
      'TLS von Beginn der Verbindung an, meist auf Port 465.';

  @override
  String get emailRequireStarttls => 'STARTTLS verlangen';

  @override
  String get emailRequireStarttlsHelper =>
      'Nur senden, wenn die Verbindung auf TLS wechselt.';

  @override
  String get emailRejectInvalidTls => 'Ungültige TLS-Zertifikate ablehnen';

  @override
  String get emailRejectInvalidTlsHelper =>
      'Nur für einen Mailserver mit selbstsigniertem Zertifikat ausschalten.';

  @override
  String get emailConfirmSignups => 'Neue Registrierungen bestätigen';

  @override
  String get emailConfirmSignupsHelper =>
      'Neue Konten bestätigen ihre E-Mail-Adresse, bevor sie sich anmelden.';

  @override
  String get emailConfirmChanges => 'E-Mail-Änderungen bestätigen';

  @override
  String get emailConfirmChangesHelper =>
      'Eine geänderte E-Mail-Adresse wird bestätigt, bevor sie gilt.';

  @override
  String get emailNotifyLogin => 'Hinweise bei neuer Anmeldung';

  @override
  String get emailNotifyLoginHelper =>
      'Kontoinhaber per E-Mail über Anmeldungen von einem neuen Gerät informieren.';

  @override
  String get emailNotifyChanges => 'Hinweise bei Kontoänderungen';

  @override
  String get emailNotifyChangesHelper =>
      'Kontoinhaber per E-Mail informieren, wenn sich ihre Kontodaten ändern.';

  @override
  String get emailSaveSettings => 'E-Mail-Einstellungen speichern';

  @override
  String get emailSettingsSaved => 'E-Mail-Einstellungen gespeichert.';

  @override
  String get emailRemovePassword => 'SMTP-Passwort entfernen';

  @override
  String get emailRemovePasswordTitle => 'SMTP-Passwort entfernen?';

  @override
  String get emailRemovePasswordBody =>
      'Mailserver, die ein Passwort verlangen, senden nicht mehr, bis ein neues gespeichert ist. Andere Änderungen in diesem Formular werden mitgespeichert.';

  @override
  String get emailRemove => 'Entfernen';

  @override
  String get emailPasswordRemoved => 'SMTP-Passwort entfernt.';

  @override
  String get emailPortInvalid =>
      'Der SMTP-Port muss eine ganze Zahl von 1 bis 65535 sein.';

  @override
  String get emailLifetimeInvalid =>
      'Die Gültigkeit der Links muss zwischen 1 und 8760 Stunden liegen.';

  @override
  String emailUrlInvalid(String field) {
    return '$field muss eine http- oder https-Adresse sein.';
  }

  @override
  String get emailTestTitle => 'Test-E-Mail senden';

  @override
  String get emailTestHelper =>
      'Verwendet die gespeicherten Einstellungen. Speichere vorher deine Änderungen.';

  @override
  String get emailTestTo => 'Senden an';

  @override
  String get emailTestSend => 'Test-E-Mail senden';

  @override
  String emailTestSent(String to) {
    return 'Test-E-Mail an $to gesendet.';
  }

  @override
  String get emailTestSentGeneric => 'Test-E-Mail gesendet.';

  @override
  String get emailTestNeedsAddress =>
      'Gib eine Adresse für die Test-E-Mail ein.';

  @override
  String get emailUnverified => 'E-Mail nicht bestätigt';

  @override
  String get emailMarkVerified => 'E-Mail als bestätigt markieren';

  @override
  String emailMarkedVerified(String user) {
    return 'Die E-Mail-Adresse von $user ist als bestätigt markiert.';
  }

  @override
  String get signingTabMine => 'Meine Dokumente';

  @override
  String get signingTabTodo => 'Zu unterschreiben';

  @override
  String get signingTabDone => 'Von mir signiert';

  @override
  String get signingInboxEmptyTodoTitle => 'Gerade nichts zu unterschreiben';

  @override
  String get signingInboxEmptyTodoBody =>
      'Wenn dich jemand bittet, ein Dokument zu unterschreiben, erscheint es hier. Das klappt für Anfragen an deine bestätigte E-Mail-Adresse.';

  @override
  String get signingInboxEmptyDoneTitle => 'Noch nichts signiert';

  @override
  String get signingInboxEmptyDoneBody =>
      'Dokumente, die du mit diesem Konto unterschreibst, erscheinen hier.';

  @override
  String signingInboxFrom(String name) {
    return 'Von $name';
  }

  @override
  String get signingInboxReady => 'Bereit zum Unterschreiben';

  @override
  String get signingInboxWaiting => 'Wartet auf andere';

  @override
  String get signingInboxOpen => 'Öffnen';

  @override
  String signingInboxSignedOn(String date) {
    return 'Signiert am $date';
  }

  @override
  String get signingInboxOpenSaved => 'Gespeicherte Kopie öffnen';

  @override
  String get signingInboxOpenFailed =>
      'Die Anfrage ließ sich nicht öffnen. Bitte versuche es noch einmal.';

  @override
  String get signingMailInvitationHint => 'Die Einladung geht an diese Adresse';

  @override
  String get signingMailSend => 'Einladungen per E-Mail senden';

  @override
  String get signingMailSendHint =>
      'Alle mit E-Mail-Adresse bekommen ihren Link per Mail.';

  @override
  String get signingMailSendNoAddress =>
      'Trage oben eine E-Mail-Adresse ein, um die Einladung per Mail zu senden.';

  @override
  String get signingMailMessage => 'Persönliche Nachricht (optional)';

  @override
  String get signingMailMessageHint => 'Wird in der Einladungs-Mail angezeigt';

  @override
  String get signingMailReminders => 'Automatisch erinnern';

  @override
  String get signingMailRemindOff => 'Aus';

  @override
  String signingMailRemindEvery(int days) {
    return 'Alle $days Tage';
  }

  @override
  String get signingThisIsMe => 'Das bin ich';

  @override
  String get signingThisIsMeOn => 'Das bist du';

  @override
  String get signingAddMe => 'Mich als Beteiligten hinzufügen';

  @override
  String get signingSignNow => 'Jetzt selbst unterschreiben';

  @override
  String get signingSignNowFailed =>
      'Deine Unterschriftsseite ließ sich nicht öffnen. Du kannst es auf der Fortschrittsseite noch einmal versuchen.';

  @override
  String get signingMailSentTitle => 'Einladungen sind unterwegs';

  @override
  String signingMailSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einladungen per E-Mail sind unterwegs',
      one: '1 Einladung per E-Mail ist unterwegs',
    );
    return '$_temp0';
  }

  @override
  String get signingMailSomeFailed =>
      'Einige E-Mails ließen sich nicht senden. Kopiere unten ihren Link und gib ihn selbst weiter.';

  @override
  String get signingDeliverySent => 'E-Mail gesendet';

  @override
  String get signingDeliveryQueued => 'Wird gesendet …';

  @override
  String get signingDeliveryFailed => 'E-Mail fehlgeschlagen';

  @override
  String get signingDeliveryNoEmail => 'Keine E-Mail-Adresse';

  @override
  String get signingDeliverySkipped => 'Nicht per Mail';

  @override
  String get signingDeliveryFailedHelp =>
      'Die Einladung ließ sich nicht senden. Kopiere stattdessen den Link.';

  @override
  String signingDeliveryLastSent(String date) {
    return 'Zuletzt gesendet $date';
  }

  @override
  String signingRemindersSent(int count) {
    return 'Erinnerungen gesendet: $count';
  }

  @override
  String signingNextReminder(String date) {
    return 'Nächste automatische Erinnerung $date';
  }

  @override
  String signingAutoRemind(int days) {
    return 'Automatische Erinnerung alle $days Tage';
  }

  @override
  String get signingRemindSend => 'Erinnerung senden';

  @override
  String signingRemindSent(String name) {
    return 'Erinnerung an $name gesendet';
  }

  @override
  String signingRemindWait(String time) {
    return 'Nächste Erinnerung in $time';
  }

  @override
  String signingRemindNotActive(String name) {
    return '$name kann gerade nicht unterschreiben, deshalb gibt es nichts zu erinnern.';
  }

  @override
  String signingRemindNoEmail(String name) {
    return 'Für $name gibt es keine E-Mail-Adresse.';
  }

  @override
  String get signingRemindNotConfigured =>
      'Dieser Server kann gerade keine E-Mails senden.';

  @override
  String get signingRemindFailed =>
      'Die Erinnerung ließ sich nicht senden. Bitte versuche es später noch einmal.';

  @override
  String get signingRemindOffline =>
      'Keine Verbindung. Die Erinnerung wurde nicht gesendet.';

  @override
  String get signingRemindAll =>
      'Alle erinnern, die noch nicht unterschrieben haben';

  @override
  String signingRemindAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Erinnerungen gesendet.',
      one: '1 Erinnerung gesendet.',
      zero: 'Keine Erinnerung gesendet.',
    );
    return '$_temp0';
  }

  @override
  String signingRemindAllSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen konnten noch nicht erinnert werden.',
      one: '1 Person konnte noch nicht erinnert werden.',
    );
    return '$_temp0';
  }

  @override
  String signingMailFailedBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die E-Mails an $count Personen sind fehlgeschlagen',
      one: 'Die E-Mail an 1 Person ist fehlgeschlagen',
    );
    return '$_temp0';
  }

  @override
  String get signingMailResend => 'Noch einmal senden';

  @override
  String get signingMailResent => 'Die Einladung wurde noch einmal gesendet.';

  @override
  String signingMailCopies(String emails) {
    return 'Abgeschlossen. Kopien wurden per E-Mail an $emails gesendet.';
  }

  @override
  String signingClaimTitle(String name) {
    return 'Du bist als $name angemeldet';
  }

  @override
  String get signingClaimBody =>
      'Nutze deine gespeicherten Angaben, um schneller zu unterschreiben.';

  @override
  String get signingClaimUse => 'Meine Angaben nutzen';

  @override
  String get signingClaimSkip => 'Jetzt nicht';

  @override
  String get signingClaimFailed =>
      'Deine gespeicherten Angaben ließen sich nicht laden. Du kannst das Formular von Hand ausfüllen.';

  @override
  String signingClaimFilled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Felder aus deinem Profil ausgefüllt. Du kannst sie noch ändern.',
      one: '1 Feld aus deinem Profil ausgefüllt. Du kannst es noch ändern.',
    );
    return '$_temp0';
  }

  @override
  String get signingClaimNothing =>
      'Es gab noch nichts auszufüllen. Ergänze Angaben in den Einstellungen unter Unterschriftsprofil.';

  @override
  String get signingSignInHint =>
      'Du hast ein Konto? Melde dich an, um schneller auszufüllen';

  @override
  String get signingFromProfile => 'Aus deinem Profil';

  @override
  String get signingReviewFromProfile =>
      'Alles ist ausgefüllt. Prüfe es und schließe ab.';

  @override
  String get signingSavedCopy =>
      'Eine Kopie wurde in „Signierte Dokumente“ in deiner Cloud gespeichert.';

  @override
  String get signingSavedCopyOpen => 'Öffnen';

  @override
  String get signingOpenNeoCloud => 'NeoCloud öffnen';

  @override
  String get signingProfilePage => 'Unterschriftsprofil';

  @override
  String get signingProfilePageDescription =>
      'Angaben und Unterschriften, die NeoCloud beim Unterschreiben für dich einträgt, und wohin signierte Kopien kommen.';

  @override
  String get signingProfileDetails => 'Deine Angaben';

  @override
  String get signingProfileDetailsHint =>
      'Damit werden Name, E-Mail und Telefon in Feldern ausgefüllt.';

  @override
  String get signingProfilePhone => 'Telefon';

  @override
  String get signingProfileSignatures => 'Unterschriften';

  @override
  String get signingProfileSignaturesHint =>
      'Verschlüsselt auf deinem Server gespeichert. Die Standard-Unterschrift wird zuerst verwendet.';

  @override
  String get signingProfileInitials => 'Paraphen';

  @override
  String get signingProfileInitialsHint =>
      'Für Felder, die deine Paraphe verlangen.';

  @override
  String get signingProfileAddSignature => 'Unterschrift hinzufügen';

  @override
  String get signingProfileAddInitials => 'Paraphe hinzufügen';

  @override
  String signingProfileLimit(int count) {
    return 'Du kannst bis zu $count behalten.';
  }

  @override
  String get signingProfileUnnamed => 'Ohne Namen';

  @override
  String get signingProfileDefault => 'Standard';

  @override
  String get signingProfileMakeDefault => 'Zum Standard machen';

  @override
  String get signingProfileRename => 'Umbenennen';

  @override
  String get signingProfileDelete => 'Löschen';

  @override
  String get signingProfileDeleteTitle => 'Dieses Bild löschen?';

  @override
  String get signingProfileDeleteBody =>
      'Es wird aus deinem Profil entfernt. Bereits unterschriebene Dokumente behalten ihres.';

  @override
  String get signingProfileLabel => 'Name';

  @override
  String get signingProfileValue => 'Text';

  @override
  String get signingProfilePresets => 'Gespeicherte Angaben';

  @override
  String get signingProfilePresetsHint =>
      'Texte wie deine Adresse oder Firma, die in passende Felder eingetragen werden.';

  @override
  String get signingProfileAddDetail => 'Angabe hinzufügen';

  @override
  String get signingProfileAddress => 'Adresse';

  @override
  String get signingProfileCompany => 'Firma';

  @override
  String get signingProfileTitle => 'Titel';

  @override
  String get signingProfileBehavior => 'Was beim Unterschreiben passiert';

  @override
  String get signingProfileAutoFill => 'Meine Angaben automatisch eintragen';

  @override
  String get signingProfileAutoFillHint =>
      'Du kannst vor dem Abschluss noch alles ändern.';

  @override
  String get signingProfileAutoSave =>
      'Signierte Dokumente in meiner Cloud speichern';

  @override
  String get signingProfileAutoSaveHint =>
      'Von jedem fertigen Dokument wird eine Kopie für dich abgelegt.';

  @override
  String get signingProfileFolder => 'Ordner';

  @override
  String get signingProfileFolderDefault => 'Signierte Dokumente';

  @override
  String get signingProfileFolderChange => 'Ordner wählen';

  @override
  String get signingProfileFolderPick => 'Ordner für signierte Dokumente';

  @override
  String get signingProfileFolderHere => 'Diesen Ordner verwenden';

  @override
  String get signingProfileNotify =>
      'Mich per E-Mail informieren, wenn jemand unterschreibt';

  @override
  String get signingProfileNotifyHint =>
      'Eine Mail für jede Unterschrift unter deinen Dokumenten.';

  @override
  String get signingProfileUnsaved => 'Du hast ungespeicherte Änderungen.';

  @override
  String get signingProfileSaved => 'Alle Änderungen sind gespeichert.';

  @override
  String signingRemindLimit(String name) {
    return '$name wurde schon so oft wie möglich erinnert.';
  }

  @override
  String get signingDeliveryWaitsTurn =>
      'E-Mail folgt, wenn sie an der Reihe sind';

  @override
  String get signingMailNotVerified =>
      'Bestätige zuerst deine E-Mail-Adresse in den Einstellungen, bevor du Anfragen per E-Mail sendest. Die Links kannst du trotzdem kopieren.';

  @override
  String get signingMailQuota =>
      'Das Tageslimit für Signatur-E-Mails ist erreicht, oder diese Adresse hat heute genug bekommen. Versuche es morgen noch einmal oder kopiere die Links und sende sie selbst.';

  @override
  String get signingDeliveryErrorUnreachable =>
      'Der Mailserver ist nicht erreichbar.';

  @override
  String get signingDeliveryErrorRejected =>
      'Der Mailserver hat die Nachricht abgelehnt.';

  @override
  String get signingDeliveryErrorInvalidAddress =>
      'Die Adresse wurde nicht akzeptiert.';

  @override
  String get signingDeliveryErrorRateLimited =>
      'Es wurden gerade zu viele E-Mails gesendet.';

  @override
  String get signingDeliveryErrorUnknown =>
      'Die E-Mail konnte nicht gesendet werden.';

  @override
  String get emailSigningMails => 'E-Mails für Signaturanfragen';

  @override
  String get emailSigningMailsHelper =>
      'Einladungen, Erinnerungen und Abschluss-Mails für Signaturanfragen. Ausschalten stoppt sie sofort alle.';

  @override
  String get signingClaimWillFill =>
      'Diese gespeicherten Angaben werden eingetragen:';

  @override
  String signingClaimFillLine(String field, String value) {
    return '$field: $value';
  }

  @override
  String signingClaimFillSignature(String field) {
    return '$field: deine gespeicherte Unterschrift';
  }

  @override
  String signingClaimFillMore(int count) {
    return '+$count weitere';
  }

  @override
  String get deviceWipeAction => 'Löschen…';

  @override
  String deviceWipeTitle(String name) {
    return '„$name“ abmelden und Daten löschen?';
  }

  @override
  String get deviceWipeMessage =>
      'Das Gerät wird sofort abgemeldet. Sobald es sich das nächste Mal mit NeoCloud verbindet, entfernt es die darauf gespeicherten NeoCloud-Daten.';

  @override
  String get deviceWipeSignOutOnly => 'Nur abmelden';

  @override
  String get deviceWipeEraseFiles =>
      'Abmelden und NeoCloud-Dateien auf diesem Gerät löschen';

  @override
  String get deviceWipeNeverConnects =>
      'Ein Gerät, das sich nie wieder verbindet, kann nichts löschen. Es bleibt in beiden Fällen abgemeldet.';

  @override
  String get deviceWipeConfirm => 'Abmelden und löschen';

  @override
  String deviceWipeRequested(String name) {
    return '$name ist abgemeldet. Beim nächsten Verbinden löscht es seine NeoCloud-Daten.';
  }

  @override
  String get deviceWipePending =>
      'Abgemeldet. Löscht seine Daten, sobald es sich verbindet.';

  @override
  String get deviceWipeCancel => 'Zurücknehmen';

  @override
  String deviceErasedOn(String date) {
    return 'Gelöscht am $date';
  }

  @override
  String deviceWipeDelivered(String name) {
    return '$name hat seine NeoCloud-Daten gelöscht.';
  }

  @override
  String get deviceWipedNotice =>
      'Dieses Gerät wurde aus der Ferne abgemeldet und seine NeoCloud-Daten wurden gelöscht.';

  @override
  String get requestFiles => 'Dateien anfordern';

  @override
  String get requestFilesHere => 'Dateien in diesen Ordner anfordern';

  @override
  String requestFilesCopied(String name) {
    return 'Link kopiert. Alle damit können dir Dateien in „$name“ schicken, ohne zu sehen, was darin liegt.';
  }

  @override
  String get requestFilesOptions => 'Optionen';

  @override
  String get shareUploadCapTitle => 'Gesamtgröße der Uploads';

  @override
  String get shareUploadCapHint =>
      'Besucher können über den Link insgesamt höchstens so viel senden.';

  @override
  String get officeEdit => 'Bearbeiten';

  @override
  String get officeViewOnly => 'Nur ansehen';

  @override
  String get officeOpenInBrowser => 'Im Browser öffnen';

  @override
  String get officeOpenInBrowserHint =>
      'Das Dokument öffnet sich in deinem Browser.';

  @override
  String get officeOpenedInBrowser =>
      'Das Dokument ist in deinem Browser geöffnet. Komm danach einfach hierher zurück.';

  @override
  String get officeAdminTitle => 'Dokumenteneditor';

  @override
  String get officeAdminDescription =>
      'Lass Word-, Excel- und PowerPoint-Dateien im Browser bearbeiten, auch gemeinsam – mit einem Collabora Online, das du selbst betreibst.';

  @override
  String get officeAdminUrl => 'Adresse des Editors';

  @override
  String get officeAdminUrlHelper =>
      'Unter dieser Adresse ist Collabora Online erreichbar, zum Beispiel https://office.example.com.';

  @override
  String get officeAdminHostUrl => 'Adresse von NeoCloud für den Editor';

  @override
  String get officeAdminHostUrlHelper =>
      'Nur nötig, wenn der Editor NeoCloud anders erreicht als du, zum Beispiel innerhalb von Docker. Sonst leer lassen.';

  @override
  String get officeAdminEnable => 'Dokumente im Browser bearbeiten';

  @override
  String get officeAdminEnableHelper =>
      'Beim Speichern wird geprüft, ob der Editor antwortet, bevor es sich einschaltet.';

  @override
  String officeAdminFormats(String formats) {
    return 'Öffnet: $formats';
  }

  @override
  String get officeAdminSave => 'Speichern';

  @override
  String get officeAdminCheck => 'Erneut prüfen';

  @override
  String get officeAdminSaved => 'Gespeichert.';

  @override
  String get officeAdminChecked => 'Der Editor hat geantwortet.';

  @override
  String get officeAdminStateOk => 'Funktioniert';

  @override
  String get officeAdminStateError => 'Nicht erreichbar';

  @override
  String get officeAdminStateOff => 'Aus';

  @override
  String get officeAdminStateUnconfigured => 'Nicht eingerichtet';

  @override
  String get activityNav => 'Aktivität';

  @override
  String get activityTitle => 'Aktivität';

  @override
  String get activitySubtitle =>
      'Was mit deinen Dateien und mit den für dich freigegebenen Dateien passiert ist.';

  @override
  String get activityScopeAll => 'Alles';

  @override
  String get activityScopeMine => 'Meine Dateien';

  @override
  String get activityScopeShared => 'Mit mir geteilt';

  @override
  String get activityEmpty => 'Noch keine Aktivität';

  @override
  String get activityEmptySubtitle =>
      'Uploads, Änderungen und Kommentare erscheinen hier.';

  @override
  String get activityLoadMore => 'Mehr anzeigen';

  @override
  String activityIn(String folder) {
    return 'in $folder';
  }

  @override
  String activityUploaded(String actor, String who, String name) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'Du hast $name hochgeladen',
      'other': '$who hat $name hochgeladen',
    });
    return '$_temp0';
  }

  @override
  String activityUploadedMany(String actor, String who, int count) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'Du hast $count Dateien hochgeladen',
      'other': '$who hat $count Dateien hochgeladen',
    });
    return '$_temp0';
  }

  @override
  String activityFolder(String actor, String who, String name) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'Du hast den Ordner $name erstellt',
      'other': '$who hat den Ordner $name erstellt',
    });
    return '$_temp0';
  }

  @override
  String activityFolderMany(String actor, String who, int count) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'Du hast $count Ordner erstellt',
      'other': '$who hat $count Ordner erstellt',
    });
    return '$_temp0';
  }

  @override
  String activityCopied(String actor, String who, String name) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'Du hast $name kopiert',
      'other': '$who hat $name kopiert',
    });
    return '$_temp0';
  }

  @override
  String activityCopiedMany(String actor, String who, int count) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'Du hast $count Elemente kopiert',
      'other': '$who hat $count Elemente kopiert',
    });
    return '$_temp0';
  }

  @override
  String activityVersion(String actor, String who, String name) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'Du hast eine neue Version von $name gespeichert',
      'other': '$who hat eine neue Version von $name gespeichert',
    });
    return '$_temp0';
  }

  @override
  String activityRenamed(String actor, String who, String from, String name) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'Du hast $from in $name umbenannt',
      'other': '$who hat $from in $name umbenannt',
    });
    return '$_temp0';
  }

  @override
  String activityMoved(String actor, String who, String name) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'Du hast $name verschoben',
      'other': '$who hat $name verschoben',
    });
    return '$_temp0';
  }

  @override
  String activityMovedMany(String actor, String who, int count) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'Du hast $count Elemente verschoben',
      'other': '$who hat $count Elemente verschoben',
    });
    return '$_temp0';
  }

  @override
  String activityDeleted(String actor, String who, String name) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'Du hast $name gelöscht',
      'other': '$who hat $name gelöscht',
    });
    return '$_temp0';
  }

  @override
  String activityDeletedMany(String actor, String who, int count) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'Du hast $count Elemente gelöscht',
      'other': '$who hat $count Elemente gelöscht',
    });
    return '$_temp0';
  }

  @override
  String activityRestored(String actor, String who, String name) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'Du hast $name wiederhergestellt',
      'other': '$who hat $name wiederhergestellt',
    });
    return '$_temp0';
  }

  @override
  String activityRestoredMany(String actor, String who, int count) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'Du hast $count Elemente wiederhergestellt',
      'other': '$who hat $count Elemente wiederhergestellt',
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
      'self': 'Du hast $name mit $member geteilt',
      'other': '$who hat $name mit $member geteilt',
    });
    return '$_temp0';
  }

  @override
  String activitySharedWithYou(String actor, String who, String name) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'Du hast $name geteilt',
      'other': '$who hat $name mit dir geteilt',
    });
    return '$_temp0';
  }

  @override
  String activityCommented(String actor, String who, String name) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'self': 'Du hast $name kommentiert',
      'other': '$who hat $name kommentiert',
    });
    return '$_temp0';
  }

  @override
  String get commentsTitle => 'Kommentare';

  @override
  String get commentsHint => 'Kommentar schreiben…';

  @override
  String get commentsPost => 'Kommentar senden';

  @override
  String get commentsEmpty => 'Noch keine Kommentare';

  @override
  String get commentsEmptySubtitle =>
      'Alle, die dieses Element öffnen können, können hier Kommentare lesen und schreiben.';

  @override
  String get commentsEdited => 'bearbeitet';

  @override
  String get commentsLoadMore => 'Ältere Kommentare anzeigen';

  @override
  String get commentsDeleteTitle => 'Diesen Kommentar löschen?';

  @override
  String get commentsDeleteMessage => 'Das lässt sich nicht rückgängig machen.';

  @override
  String get nodeDetailsAction => 'Kommentare und Aktivität';

  @override
  String get pageCloudStorage => 'Cloud-Speicher';

  @override
  String get pageCloudStorageDescription =>
      'Verbinde deinen eigenen Cloud-Speicher, etwa Amazon S3, einen WebDAV-Server oder eine andere Nextcloud, und durchsuche ihn neben deinen Dateien.';

  @override
  String get cloudSectionTitle => 'Cloud-Speicher';

  @override
  String get cloudConnect => 'Cloud-Speicher verbinden';

  @override
  String get cloudConnectAction => 'Verbinden';

  @override
  String get cloudConnectedTitle => 'Verbundene Speicher';

  @override
  String get cloudConnectedDescription =>
      'Deine Dateien bleiben, wo sie sind. NeoCloud zeigt sie nur hier an: Sie werden von NeoCloud weder durchsucht noch synchronisiert oder gesichert.';

  @override
  String get cloudNone => 'Noch nichts verbunden.';

  @override
  String get cloudEdit => 'Verbindung bearbeiten';

  @override
  String get cloudDisconnect => 'Trennen';

  @override
  String cloudDisconnectTitle(String name) {
    return '„$name“ trennen?';
  }

  @override
  String get cloudDisconnectMessage =>
      'NeoCloud vergisst diese Verbindung und das gespeicherte Passwort. Deine Dateien beim Anbieter bleiben unberührt.';

  @override
  String get cloudProviderS3 => 'S3 (Amazon, Backblaze, Wasabi, MinIO …)';

  @override
  String get cloudProviderWebdav => 'WebDAV oder Nextcloud';

  @override
  String get cloudProviderSftp => 'SFTP';

  @override
  String get cloudName => 'Name';

  @override
  String get cloudNameHint => 'Wird als Ordnername angezeigt';

  @override
  String get cloudEndpoint => 'Endpunkt';

  @override
  String get cloudEndpointHint => 'Für Amazon S3 leer lassen';

  @override
  String get cloudRegion => 'Region';

  @override
  String get cloudBucket => 'Bucket';

  @override
  String get cloudPrefix => 'Ordner im Bucket (optional)';

  @override
  String get cloudAccessKey => 'Zugriffsschlüssel-ID';

  @override
  String get cloudSecretKey => 'Geheimer Zugriffsschlüssel';

  @override
  String get cloudWebdavUrl => 'Adresse des Ordners';

  @override
  String get cloudWebdavHelp =>
      'Bei Nextcloud nimmst du die WebDAV-Adresse aus den Dateien-Einstellungen und ein App-Passwort.';

  @override
  String get cloudPassword => 'Passwort oder App-Passwort';

  @override
  String get cloudHost => 'Server';

  @override
  String get cloudPort => 'Port';

  @override
  String get cloudPrivateKey => 'Privater Schlüssel (statt eines Passworts)';

  @override
  String get cloudSftpFolder => 'Ordner auf dem Server';

  @override
  String get cloudKeepSecret => 'Leer lassen, um den gespeicherten zu behalten';

  @override
  String get cloudReadOnly => 'Nur lesen';

  @override
  String get cloudReadOnlyHint =>
      'Über NeoCloud kann nichts hochgeladen, geändert oder gelöscht werden.';

  @override
  String get cloudTest => 'Verbindung testen';

  @override
  String cloudTestOk(int count) {
    return 'Verbunden. $count Einträge gefunden.';
  }

  @override
  String get cloudTestFailed =>
      'Die Verbindung hat nicht geklappt. Prüfe die Angaben und versuche es erneut.';

  @override
  String get cloudHostBlocked =>
      'NeoCloud darf sich mit dieser Adresse nicht verbinden. Verwende eine Adresse, die aus dem Internet erreichbar ist.';

  @override
  String get cloudReadOnlyError => 'Dieser Speicher ist schreibgeschützt.';

  @override
  String get cloudLimitError => 'Du kannst bis zu 10 Cloud-Speicher verbinden.';

  @override
  String get cloudNameExists => 'Dieser Name ist hier schon vergeben.';

  @override
  String get cloudNotFound =>
      'Dieser Eintrag existiert beim Anbieter nicht mehr.';

  @override
  String get cloudFolderEmpty => 'Dieser Ordner ist leer.';

  @override
  String cloudTruncated(int count) {
    return 'Es werden nur die ersten $count Einträge angezeigt.';
  }

  @override
  String get cloudUploaded => 'Hochgeladen.';

  @override
  String cloudUploadTooLarge(String size) {
    return 'Dateien über $size lassen sich hier noch nicht hochladen.';
  }

  @override
  String cloudDeleteTitle(String name) {
    return '„$name“ löschen?';
  }

  @override
  String get cloudDeleteMessage =>
      'Es wird beim Anbieter gelöscht und lässt sich hier nicht wiederherstellen.';

  @override
  String get cloudCopyToNeoCloud => 'In NeoCloud kopieren';

  @override
  String get cloudCopyHere => 'Hierher kopieren';

  @override
  String get cloudCopyFromNeoCloud => 'Datei aus NeoCloud kopieren';

  @override
  String get cloudPickFileTitle => 'Datei zum Kopieren wählen';

  @override
  String get cloudCopied => 'Kopiert.';

  @override
  String get deviceRename => 'Umbenennen';

  @override
  String get deviceRenameTitle => 'Gerät umbenennen';

  @override
  String get handoffTitle => 'An Gerät senden';

  @override
  String handoffSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien',
      one: '1 Datei',
    );
    return '$_temp0 · $size';
  }

  @override
  String get handoffChooseFiles => 'Dateien wählen';

  @override
  String get handoffPickDevice => 'Senden an …';

  @override
  String get handoffNoDevices =>
      'Gerade ist kein anderes Gerät online. Öffne NeoCloud auf deinem anderen Gerät und melde dich mit diesem Konto an.';

  @override
  String get handoffKindPhone => 'Handy';

  @override
  String get handoffKindDesktop => 'Computer';

  @override
  String get handoffKindBrowser => 'Browser';

  @override
  String get handoffKindApp => 'App';

  @override
  String handoffSending(String name) {
    return 'Sende an $name …';
  }

  @override
  String handoffWaiting(String name) {
    return 'Warte, bis $name annimmt';
  }

  @override
  String handoffDelivered(String name) {
    return '$name hat deine Dateien erhalten.';
  }

  @override
  String handoffDeclined(String name) {
    return '$name hat die Dateien abgelehnt.';
  }

  @override
  String get handoffCancelled => 'Das Senden wurde abgebrochen.';

  @override
  String get handoffExpired => 'Niemand hat die Dateien rechtzeitig abgeholt.';

  @override
  String get handoffCancelSend => 'Abbrechen';

  @override
  String get handoffFailed =>
      'Senden nicht möglich. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get handoffTooLarge =>
      'Das ist mehr, als auf einmal gesendet werden kann (2 GB, 50 Dateien).';

  @override
  String get handoffDeviceGone =>
      'Dieses Gerät ist offline gegangen. Wähle ein anderes.';

  @override
  String get handoffSaveToCloud => 'In meiner NeoCloud speichern';

  @override
  String handoffIncomingTitle(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name hat dir $count Dateien geschickt',
      one: '$name hat dir eine Datei geschickt',
    );
    return '$_temp0';
  }

  @override
  String get handoffAccept => 'Annehmen';

  @override
  String get handoffDecline => 'Ablehnen';

  @override
  String get handoffSaved => 'Gespeichert.';

  @override
  String get handoffSaveFailed =>
      'Die Dateien konnten nicht gespeichert werden. Bitte sie erneut zu senden.';

  @override
  String get handoffNotifySwitch => 'Über eingehende Dateien benachrichtigen';

  @override
  String get handoffNotifyHint =>
      'Zeigt eine Benachrichtigung in diesem Browser, wenn dir eines deiner anderen Geräte etwas schickt.';

  @override
  String get handoffNotifyBlocked =>
      'Benachrichtigungen sind für diese Seite in den Browser-Einstellungen blockiert.';

  @override
  String get handoffReceiveSwitch =>
      'Meine anderen Geräte dürfen Dateien hierher senden';

  @override
  String get handoffReceiveHint =>
      'Deine anderen angemeldeten Geräte können dann Dateien an dieses senden, egal wo sie sind.';

  @override
  String get handoffSectionTitle => 'An Gerät senden';

  @override
  String get handoffChannelOffers => 'Eingehende Dateien';

  @override
  String get handoffChannelService => 'Empfangsbereit';

  @override
  String get handoffChannelTransfers => 'Dateien empfangen';

  @override
  String get handoffServiceTitle => 'NeoCloud ist bereit, Dateien zu empfangen';

  @override
  String handoffBackgroundOfferOne(String name) {
    return '$name möchte dir eine Datei schicken';
  }

  @override
  String handoffBackgroundOfferMany(String name, String count) {
    return '$name möchte dir $count Dateien schicken';
  }

  @override
  String handoffReceivingFrom(String name) {
    return 'Empfange von $name';
  }

  @override
  String get handoffReceivedOne => 'Datei empfangen';

  @override
  String handoffReceivedMany(String count) {
    return '$count Dateien empfangen';
  }

  @override
  String get handoffSavedIn => 'Gespeichert in Downloads/NeoCloud';

  @override
  String get handoffOpen => 'Öffnen';

  @override
  String get handoffReceiveFailedTitle =>
      'Die Dateien konnten nicht empfangen werden';

  @override
  String handoffReceiveFailedBody(String name) {
    return 'Bitte $name, sie noch einmal zu senden.';
  }

  @override
  String get handoffBackgroundSwitch => 'Dateien im Hintergrund empfangen';

  @override
  String get handoffBackgroundHint =>
      'Du bekommst ein Popup, um Dateien von deinen anderen Geräten anzunehmen, auch wenn NeoCloud geschlossen ist. Solange es zuhört, zeigt es eine kleine Benachrichtigung.';

  @override
  String get handoffBackgroundNeedsReceive =>
      'Schalte zuerst „Meine anderen Geräte dürfen Dateien hierher senden“ ein.';

  @override
  String get handoffBackgroundHintTitle =>
      'Dateien auch bei geschlossener App erhalten?';

  @override
  String get handoffBackgroundHintBody =>
      'Schalte „Dateien im Hintergrund empfangen“ ein, dann können deine anderen Geräte dir jederzeit Dateien schicken: Du bekommst ein Popup zum Annehmen, und sie landen in deinem Download-Ordner.';

  @override
  String get backgroundTurnOn => 'Einschalten';

  @override
  String get backgroundTitleReceive => 'Empfang am Laufen halten';

  @override
  String get backgroundTitleBoth => 'NeoCloud am Laufen halten';

  @override
  String get backgroundIntroReceiveAndroid =>
      'NeoCloud kann dir Bescheid geben, wenn eines deiner anderen Geräte dir Dateien schickt, auch bei geschlossener App. Um Akku zu sparen, beenden Android und der Handyhersteller Apps im Hintergrund; mit diesen Einstellungen bleibt NeoCloud empfangsbereit.';

  @override
  String get backgroundIntroBothAndroid =>
      'Kamera-Upload und der Empfang von Dateien laufen weiter, während NeoCloud geschlossen ist. Um Akku zu sparen, beenden Android und der Handyhersteller Apps im Hintergrund; mit diesen Einstellungen bleibt NeoCloud am Laufen.';

  @override
  String get backgroundReceiveTitle => 'Dateien im Hintergrund empfangen';

  @override
  String get backgroundReceiveDetail =>
      'Zeigt eine kleine Benachrichtigung „Empfangsbereit“, damit Android NeoCloud zuhören lässt. Dateien von deinen anderen Geräten kommen dann mit einem Popup an.';

  @override
  String get backgroundBatteryDetailReceive =>
      'Lässt Android NeoCloud auch bei ausgeschaltetem Bildschirm zuhören, damit Dateien in Sekunden statt Minuten ankommen.';

  @override
  String get backgroundBatteryDetailBoth =>
      'Lässt Android NeoCloud im Hintergrund laufen: Sicherungen starten kurz nach einem Foto, und Dateien von deinen anderen Geräten kommen in Sekunden an.';

  @override
  String get backgroundNotificationsDetailReceive =>
      'Nötig für das Popup, das dich um Annahme der Dateien bittet, und für die kleine Benachrichtigung „Empfangsbereit“.';

  @override
  String get backgroundNotificationsDetailBoth =>
      'Zeigt den Fortschritt der Sicherung und das Popup, das dich um Annahme der Dateien bittet.';

  @override
  String get backgroundBannerTitleReceive =>
      'Dateien kommen im Hintergrund womöglich nicht an';

  @override
  String get notesNav => 'Notizen';

  @override
  String get notesTitle => 'Notizen';

  @override
  String get notesArchiveTitle => 'Archiv';

  @override
  String get notesSearch => 'Notizen durchsuchen';

  @override
  String get notesArchive => 'Archivieren';

  @override
  String get notesUnarchive => 'Aus dem Archiv holen';

  @override
  String get notesArchived => 'Notiz archiviert.';

  @override
  String get notesUnarchived => 'Notiz aus dem Archiv geholt.';

  @override
  String get notesBackToNotes => 'Zurück zu den Notizen';

  @override
  String get notesAll => 'Alle Notizen';

  @override
  String get notesNewNotebook => 'Neues Notizbuch';

  @override
  String get notesNewNotebookChip => 'Notizbuch';

  @override
  String get notesNotebookName => 'Name des Notizbuchs';

  @override
  String get notesNoNotebook => 'Kein Notizbuch';

  @override
  String get notesMoveTo => 'In Notizbuch verschieben';

  @override
  String get notesTakeNote => 'Notiz schreiben…';

  @override
  String get notesNewChecklist => 'Neue Checkliste';

  @override
  String get notesOpenEditor => 'Im Editor öffnen';

  @override
  String get notesNew => 'Neue Notiz';

  @override
  String get notesNewShort => 'Neu';

  @override
  String get notesPinned => 'Angeheftet';

  @override
  String get notesOthers => 'Weitere';

  @override
  String get notesPin => 'Anheften';

  @override
  String get notesUnpin => 'Lösen';

  @override
  String get notesColor => 'Farbe';

  @override
  String get notesColorNone => 'Keine Farbe';

  @override
  String get notesColorRed => 'Rot';

  @override
  String get notesColorOrange => 'Orange';

  @override
  String get notesColorAmber => 'Gelb';

  @override
  String get notesColorGreen => 'Grün';

  @override
  String get notesColorTeal => 'Türkis';

  @override
  String get notesColorBlue => 'Blau';

  @override
  String get notesColorPurple => 'Lila';

  @override
  String get notesColorGray => 'Grau';

  @override
  String get notesMoveToTrash => 'In den Papierkorb';

  @override
  String get notesDeleteTitle => 'Notiz in den Papierkorb legen?';

  @override
  String get notesLoadFailed => 'Notizen konnten nicht geladen werden';

  @override
  String get notesEmptyTitle => 'Noch keine Notizen';

  @override
  String get notesEmptyBody =>
      'Schreib oben etwas hinein. Notizen werden als Dateien in deinem Ordner „Notes“ gespeichert.';

  @override
  String get notesNoMatchTitle => 'Nichts gefunden';

  @override
  String get notesNoMatchBody =>
      'Keine Notiz passt zu dieser Suche oder diesem Filter.';

  @override
  String get notesArchiveEmptyTitle => 'Das Archiv ist leer';

  @override
  String get notesArchiveEmptyBody =>
      'Archivierte Notizen warten hier, aus dem Weg.';

  @override
  String get notesEmptyNote => 'Diese Notiz ist leer.';

  @override
  String get notesTitleHint => 'Titel';

  @override
  String get notesBodyHint => 'Schreib los oder tippe / für Blöcke';

  @override
  String get notesAddTag => 'Tag hinzufügen';

  @override
  String get notesAddTagChip => 'Tag';

  @override
  String get notesTagName => 'Tag';

  @override
  String get notesBack => 'Zurück zu den Notizen';

  @override
  String get notesSaved => 'Gespeichert';

  @override
  String get notesUnsaved => 'Noch nicht gespeichert';

  @override
  String get notesSaving => 'Speichert…';

  @override
  String get notesSaveFailed => 'Nicht gespeichert – neuer Versuch beim Tippen';

  @override
  String get notesConflict => 'Woanders geändert';

  @override
  String get notesConflictMessage =>
      'Diese Notiz wurde auf einem anderen Gerät geändert. Dein Text ist noch nicht gespeichert.';

  @override
  String get notesKeepMine => 'Meinen Text behalten';

  @override
  String get notesTakeTheirs => 'Andere Version laden';

  @override
  String get notesEdit => 'Bearbeiten';

  @override
  String get notesRead => 'Lesen';

  @override
  String get notesAi => 'KI';

  @override
  String get notesAskAi => 'KI fragen';

  @override
  String get notesSuggestedTitle => 'Vorgeschlagener Titel:';

  @override
  String get notesUseTitle => 'Titel übernehmen';

  @override
  String get notesBlocks => 'Blöcke';

  @override
  String get notesBlockChecklist => 'Checkliste';

  @override
  String get notesBlockHeading1 => 'Überschrift';

  @override
  String get notesBlockHeading2 => 'Zwischenüberschrift';

  @override
  String get notesBlockBullets => 'Aufzählung';

  @override
  String get notesBlockNumbered => 'Nummerierte Liste';

  @override
  String get notesBlockQuote => 'Zitat';

  @override
  String get notesBlockCode => 'Code';

  @override
  String get notesBlockDivider => 'Trennlinie';

  @override
  String get notesBold => 'Fett';

  @override
  String get notesItalic => 'Kursiv';

  @override
  String get notesStrike => 'Durchgestrichen';

  @override
  String get notesCode => 'Code';

  @override
  String get notesLink => 'Link';

  @override
  String get notesAiTitle => 'KI-Hilfe';

  @override
  String get notesAiOnSelection => 'Für den markierten Text';

  @override
  String get notesAiOnNoteText => 'Für die Notiz';

  @override
  String get notesAiOnWholeNote => 'Für die ganze Notiz';

  @override
  String get notesAiImprove => 'Text verbessern';

  @override
  String get notesAiShorten => 'Kürzen';

  @override
  String get notesAiContinue => 'Weiterschreiben';

  @override
  String get notesAiSummarize => 'Zusammenfassen';

  @override
  String get notesAiActionItems => 'Aufgaben herausziehen';

  @override
  String get notesAiSuggestTitle => 'Titel vorschlagen';

  @override
  String get notesAiSuggestTags => 'Tags vorschlagen';

  @override
  String get notesAiAsk => 'Fragen';

  @override
  String get notesAiAskHint => 'Frag etwas zu dieser Notiz…';

  @override
  String get notesAiWorking => 'Denkt nach…';

  @override
  String get notesAiTryAgain => 'Noch mal';

  @override
  String get notesAiInsert => 'Darunter einfügen';

  @override
  String get notesAiReplace => 'Auswahl ersetzen';

  @override
  String get notesAiAddTags => 'Tags hinzufügen';

  @override
  String get notesAiNoTags => 'Keine Tags passen zu dieser Notiz.';

  @override
  String get notesAiNothing => 'Für diese Notiz kam nichts zurück.';

  @override
  String notesDeleteMessage(String title) {
    return '„$title“ kommt in den Papierkorb; dort kannst du sie wiederherstellen.';
  }

  @override
  String notesRemoveTag(String tag) {
    return 'Tag $tag entfernen';
  }

  @override
  String notesAiBy(String model) {
    return 'Geschrieben von $model';
  }

  @override
  String get vaultPassphraseRequired => 'Wähle eine Passphrase.';

  @override
  String vaultShortPassphraseWarning(int count) {
    return 'Kürzer als $count Zeichen: dringend abgeraten. Niemand kann eine Tresor-Passphrase zurücksetzen, und eine kurze ist viel leichter zu erraten.';
  }

  @override
  String get notesDone => 'Fertig';

  @override
  String get notesNewEncryptedChip => 'Verschlüsseltes Notizbuch';

  @override
  String get notesEncrypted => 'Verschlüsselt';

  @override
  String get vaultSkipCheck => 'Prüfung überspringen und Tresor erstellen';

  @override
  String get notesEncryptAction => 'In verschlüsseltes Notizbuch verschieben';

  @override
  String get notesEncryptTitle => 'Diese Notiz verschlüsseln';

  @override
  String get notesEncryptBody =>
      'Die Notiz wird auf diesem Gerät mit der Passphrase des Notizbuchs verschlüsselt; der Server speichert nur Chiffretext und die KI kann sie nicht lesen. Die unverschlüsselte Kopie kommt in den Papierkorb – leere ihn, um sie endgültig zu entfernen.';

  @override
  String get notesEncryptedDone =>
      'Notiz verschlüsselt. Die unverschlüsselte Kopie liegt im Papierkorb, bis du ihn leerst.';

  @override
  String get updatesTitle => 'Updates';

  @override
  String get updatesHint =>
      'NeoCloud aktualisiert sich selbst von GitHub. Einstellungen, Konten und Dateien bleiben erhalten.';

  @override
  String get updateVersionLabel => 'Version';

  @override
  String get updateChannel => 'Kanal';

  @override
  String get updateChannelHint =>
      'Stabil folgt main. Beta bekommt neue Funktionen zuerst.';

  @override
  String get updateChannelStable => 'Stabil';

  @override
  String get updateChannelBeta => 'Beta';

  @override
  String get updateCheckNow => 'Jetzt prüfen';

  @override
  String get updateNeverChecked => 'Noch nicht geprüft';

  @override
  String updateLastChecked(String time) {
    return 'Geprüft: $time';
  }

  @override
  String get updateUpToDate => 'Du hast die neueste Version';

  @override
  String get updateCheckFailed =>
      'GitHub ist nicht erreichbar. Das letzte Ergebnis wird angezeigt.';

  @override
  String get updateContainerTitle => 'Läuft als Container-Image';

  @override
  String get updateContainerHint =>
      'Aktualisiere das Image statt des Codes darin. Daten auf dem Volume bleiben erhalten.';

  @override
  String get updateDetails => 'Details des letzten Updates';

  @override
  String updateReadyTitle(String version) {
    return 'Version $version ist bereit';
  }

  @override
  String updateReadySubtitle(String current, String channel) {
    return 'Du hast $current · Kanal $channel';
  }

  @override
  String get updateNow => 'Jetzt aktualisieren';

  @override
  String get updateWhatsNew => 'Neuigkeiten';

  @override
  String updateConfirmTitle(String version) {
    return 'Auf $version aktualisieren?';
  }

  @override
  String get updateConfirmMessage =>
      'NeoCloud sichert deine Daten, installiert die neue Version und startet neu. Das dauert ein paar Minuten. Schlägt etwas fehl, kehrt es zur aktuellen Version zurück.';

  @override
  String get updatingTitle => 'NeoCloud wird aktualisiert';

  @override
  String updatingToTitle(String version) {
    return 'Aktualisierung auf $version';
  }

  @override
  String get updateReconnecting => 'NeoCloud startet neu …';

  @override
  String get updateHandsOff =>
      'Du musst nichts tun. Diese Seite verbindet sich von selbst wieder, sobald NeoCloud zurück ist.';

  @override
  String updateDoneTitle(String version) {
    return 'Auf $version aktualisiert';
  }

  @override
  String get updateDoneReloading =>
      'Die App wird neu geladen, um die neue Version zu laden …';

  @override
  String get updateReload => 'Neu laden';

  @override
  String get updateFailedTitle => 'Das Update wurde nicht abgeschlossen';

  @override
  String get incomingTitle => 'Was soll damit passieren?';

  @override
  String get incomingShareLink => 'Link teilen';

  @override
  String get incomingSaveHint => 'In einen Ordner deiner Wahl hochladen.';

  @override
  String get incomingSignHint =>
      'Hochladen, dann Unterschrift, Name oder Datum einfügen.';

  @override
  String get incomingSendHint =>
      'Direkt an deinen Computer oder ein anderes Handy, das in NeoCloud angemeldet ist.';

  @override
  String get incomingLinkHint =>
      'Hochladen und einen Link bekommen, den jeder öffnen kann.';

  @override
  String get incomingPickSaveFolder => 'In welchem Ordner speichern?';

  @override
  String get incomingPickSignFolder =>
      'Wohin sollen die Datei und ihre unterschriebene Kopie?';

  @override
  String get incomingPickLinkFolder =>
      'In welchem Ordner soll die geteilte Datei liegen?';

  @override
  String get incomingNotUploaded =>
      'Die Datei wurde nicht hochgeladen, darum geht das noch nicht. Sieh in die Upload-Liste.';

  @override
  String incomingUploadingTo(String folder) {
    return 'Wird nach „$folder“ hochgeladen';
  }

  @override
  String incomingUploadedTo(String folder) {
    return 'Nach „$folder“ hochgeladen';
  }

  @override
  String incomingFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien',
      one: '1 Datei',
    );
    return '$_temp0';
  }

  @override
  String incomingSomeFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Uploads fehlgeschlagen',
      one: '1 Upload fehlgeschlagen',
    );
    return '$_temp0';
  }

  @override
  String get signingDetecting => 'Suche nach Feldern…';

  @override
  String signingDetectFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Felder gefunden und platziert',
      one: '1 Feld gefunden und platziert',
    );
    return '$_temp0';
  }

  @override
  String get signingDetectNone =>
      'Keine Felder gefunden. Platziere sie selbst.';

  @override
  String get signingDetectRun => 'Suchen';

  @override
  String get signingDetectAgain => 'Erneut suchen';

  @override
  String get signingDetectRevert => 'Erkannte Felder entfernen';

  @override
  String get signingQuickYou => 'Deine Angaben';

  @override
  String signingQuickEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Felder sind noch leer',
      one: '1 Feld ist noch leer',
    );
    return '$_temp0';
  }

  @override
  String get signingQuickEmptyHint =>
      'Leere Felder bleiben in der signierten Kopie frei.';

  @override
  String get signingQuickAllFilled => 'Alles ausgefüllt.';

  @override
  String get signingQuickSubmitShort => 'Unterschreiben';

  @override
  String get signingQuickNext => 'Weiter';

  @override
  String get signingQuickTypeHere => 'Hier eingeben';

  @override
  String get signingQuickTicked => 'Angekreuzt';

  @override
  String get signingQuickTapToSign => 'Tippen zum Unterschreiben';

  @override
  String get signingQuickNameOrText => 'Name oder Text';

  @override
  String get convertAction => 'Umwandeln…';

  @override
  String get convertTitle => 'Umwandeln';

  @override
  String convertStart(String format) {
    return 'In $format umwandeln';
  }

  @override
  String get convertFamilyDocuments => 'Dokumente';

  @override
  String get convertFamilySpreadsheets => 'Tabellen';

  @override
  String get convertFamilyPresentations => 'Präsentationen';

  @override
  String get convertFamilyImages => 'Bilder';

  @override
  String get convertFamilyAudio => 'Audio';

  @override
  String get convertFamilyVideo => 'Video';

  @override
  String get convertHintExact =>
      'Inhalt und Aussehen bleiben erhalten. Die neue Datei wird neben dem Original gespeichert.';

  @override
  String get convertHintLayout =>
      'Inhalt und Aufbau bleiben erhalten; das Aussehen kann etwas abweichen.';

  @override
  String get convertHintText =>
      'Nur der Text bleibt erhalten: Formatierung, Layout und Bilder gehen verloren.';

  @override
  String get convertHintArchive =>
      'Jede Seite wird ein eigenes Bild. Bei mehreren Seiten werden sie zusammen als eine ZIP-Datei gespeichert.';

  @override
  String get convertBadgeText => 'Nur Text';

  @override
  String get convertBadgeArchive => 'Pro Seite';

  @override
  String get convertNone =>
      'Diese Datei kann nicht in ein anderes Format umgewandelt werden.';

  @override
  String get convertNoneCommon =>
      'Diese Dateien haben kein gemeinsames Zielformat. Wähle Dateien einer Art, um sie zusammen umzuwandeln.';

  @override
  String convertSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Dateien können nicht umgewandelt werden und werden ausgelassen.',
      one: '1 Datei kann nicht umgewandelt werden und wird ausgelassen.',
    );
    return '$_temp0';
  }

  @override
  String convertRunning(String name, String format) {
    return '$name wird in $format umgewandelt…';
  }

  @override
  String convertRunningMany(int count, String format) {
    return '$count Dateien werden in $format umgewandelt…';
  }

  @override
  String convertDone(String name) {
    return 'Gespeichert als $name';
  }

  @override
  String convertDoneMany(int count, String format) {
    return '$count Dateien in $format umgewandelt';
  }

  @override
  String convertPartly(int done, int failed) {
    return '$done umgewandelt, $failed fehlgeschlagen.';
  }

  @override
  String get convertFailed => 'Das Umwandeln ist fehlgeschlagen.';

  @override
  String get convertCancelled => 'Umwandeln abgebrochen';

  @override
  String get convertShow => 'Anzeigen';

  @override
  String get assistTitle => 'Assistent';

  @override
  String get assistSubtitle => '/ neocloud';

  @override
  String get assistMorning => 'Guten Morgen';

  @override
  String get assistAfternoon => 'Guten Tag';

  @override
  String get assistEvening => 'Guten Abend';

  @override
  String get assistIntro =>
      'Frag zu NeoCloud oder deinen Dateien. Ich kann auch für dich aufräumen: Jede Änderung wartet auf dein OK.';

  @override
  String get assistPlaceholder => 'Frag oder sag mir, was ich tun soll …';

  @override
  String get assistStatus => 'Dein KI-Modell · Änderungen brauchen dein OK';

  @override
  String get assistSendHint => '↵ zum Senden';

  @override
  String get assistOpen => 'Assistent';

  @override
  String get assistNewChat => 'Neuer Chat';

  @override
  String get assistThinking => 'Denkt nach …';

  @override
  String assistSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Schritte',
      one: '1 Schritt',
    );
    return '$_temp0';
  }

  @override
  String get assistWaiting => 'Wartet auf dein OK:';

  @override
  String get assistAllow => 'Einmal erlauben';

  @override
  String get assistNotNow => 'Jetzt nicht';

  @override
  String get assistCopied => 'Kopiert';

  @override
  String get assistFailed =>
      'Etwas ist schiefgelaufen. Bitte versuch es noch einmal.';

  @override
  String get assistMessage => 'Nachricht';

  @override
  String get assistSend => 'Senden';

  @override
  String get assistShownOnce =>
      'Nur einmal angezeigt und hier nicht mehr sichtbar. Deine Links findest du wieder unter Teilen.';

  @override
  String get assistStepDone => 'Fertig';

  @override
  String get assistStepRunning => 'Läuft';

  @override
  String get assistStepFailed => 'Fehlgeschlagen';

  @override
  String get assistStepNeedsOk => 'Braucht OK';

  @override
  String get assistApproved => 'Erlaubt';

  @override
  String get assistDeclined => 'Abgelehnt';

  @override
  String get assistStopped => 'Angehalten.';

  @override
  String get assistLimit =>
      'Das waren zu viele Schritte. Frag in kleineren Teilen noch einmal.';

  @override
  String get assistStartSpace => 'Was belegt meinen Speicher?';

  @override
  String get assistStartSpaceHint => 'Nach Art, Ordner und größten Dateien';

  @override
  String get assistStartFind => 'Ein Dokument finden';

  @override
  String get assistStartFindHint => 'Nach Name, Tag oder den Worten darin';

  @override
  String get assistStartShare => 'Einen Ordner per Link teilen';

  @override
  String get assistStartShareHint => 'Mit Ablaufdatum';

  @override
  String get assistStartTidy => 'Hilf mir aufzuräumen';

  @override
  String get assistStartTidyHint => 'Ordner, Namen und was in Prüfen wartet';

  @override
  String get aiFeatureAssistant => 'Assistent';

  @override
  String get aiFeatureAssistantDescription =>
      'Der Chat in der Ecke, der Fragen beantwortet und nach deinem OK Änderungen macht. Er zählt zu deiner KI-Nutzung.';
}
