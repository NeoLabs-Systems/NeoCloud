part of 'main.dart';

/// Whether the account has 2FA on, so a confirmation asks for a code too.
Future<bool> _twoFactorEnabled(NeoCloudController controller) async =>
    ((await controller.client.account())['twoFactor'] as Map?)?['enabled'] == true;

/// A refused confirmation in the app's language.
String _identityError(NeoCloudController controller, Object error) {
  if (error is ApiException) {
    switch (error.code) {
      case 'WRONG_PASSWORD':
        return appStrings.accountWrongPassword;
      case 'INVALID_CODE':
      case 'TWO_FACTOR_REQUIRED':
        return appStrings.accountWrongCode;
      case 'LAST_ADMIN':
        return appStrings.accountLastAdmin;
      case 'CONFIRMATION_MISMATCH':
        return appStrings.accountConfirmMismatch;
      case 'LOGIN_LOCKED':
        final wait = error.retryAfter;
        if (wait == null) return appStrings.signInRateLimited;
        return wait.inSeconds >= 90
            ? appStrings.confirmLockedMinutes((wait.inSeconds / 60).ceil())
            : appStrings.confirmLockedSeconds(math.max(1, wait.inSeconds));
    }
  }
  return controller.friendlyError(error);
}

/// Asks for the password again (and a code when 2FA is on), then runs
/// [action]; a wrong entry is shown in the dialog so it can be corrected.
/// Null when cancelled. Used by changing the email, adding a security key and
/// the master key export.
Future<T?> _reauthenticate<T>(
  BuildContext context,
  NeoCloudController controller, {
  required String title,
  required String submitLabel,
  String? message,
  required Future<T> Function(NeoIdentity identity) action,
}) async {
  final twoFactor = await _twoFactorEnabled(controller);
  if (!context.mounted) return null;
  T? result;
  final done = await NeoConfirmIdentityDialog.show(
    context,
    NeoConfirmIdentityDialog(
      title: title,
      message: message,
      cancelLabel: appStrings.cancel,
      submitLabel: submitLabel,
      passwordLabel: appStrings.currentPassword,
      askCode: twoFactor,
      codeLabel: appStrings.twoFactorOrRecoveryCode,
      onSubmit: (identity) async {
        try {
          result = await action(identity);
          return null;
        } catch (error) {
          return _identityError(controller, error);
        }
      },
    ),
  );
  return done ? result : null;
}

/// Settings › Profile › Your data: download the account's data, delete the
/// account. Each asks for the password again, and for a code when 2FA is on;
/// deleting also asks for the username.
class _AccountDataSection extends StatefulWidget {
  const _AccountDataSection({required this.controller});

  final NeoCloudController controller;

  @override
  State<_AccountDataSection> createState() => _AccountDataSectionState();
}

class _AccountDataSectionState extends State<_AccountDataSection> {
  late final Future<bool> _twoFactor = _twoFactorEnabled(widget.controller).catchError((Object _) => false);

  void _snack(String message) => ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return FutureBuilder<bool>(
      future: _twoFactor,
      builder: (context, twoFactor) => NeoAccountDataGroup(
        palette: _palette,
        api: controller.accountApi,
        username: controller.user?.username ?? '',
        twoFactor: twoFactor.data ?? false,
        texts: NeoAccountDataTexts(
          title: appStrings.accountDataTitle,
          exportLabel: appStrings.accountExportTitle,
          exportDescription: appStrings.accountExportHint,
          exportButton: appStrings.accountExport,
          exportTitle: appStrings.accountExportTitle,
          deleteLabel: appStrings.accountDeleteTitle,
          deleteDescription: appStrings.accountDeleteHint,
          deleteButton: appStrings.accountDelete,
          deleteTitle: appStrings.accountDeleteTitle,
          deleteMessage: appStrings.accountDeleteConfirm,
          passwordLabel: appStrings.currentPassword,
          codeLabel: appStrings.twoFactorOrRecoveryCode,
          confirmLabel: appStrings.accountDeleteTypeUsername,
          cancel: appStrings.cancel,
        ),
        save: (file) => saveBytes(file.bytes, file.filename, mime: file.mimeType),
        onExported: (_) => _snack(appStrings.accountExported),
        onDeleted: () async {
          _snack(appStrings.accountDeleted);
          await controller.logout();
        },
        describeError: (error) => _identityError(controller, error),
      ),
    );
  }
}
