part of 'main.dart';

// Files coming into NeoCloud, one set of quick actions for both ways in
// (src/intake/incoming_actions.dart): files shared from another app get a
// sheet to pick from (save, sign yourself, send to device, share a link);
// files dropped onto a folder upload there at once and get the same actions
// in a small bar that doesn't stand in the way (main_incoming_drop.dart).

extension _IncomingActionInfo on IncomingAction {
  IconData get icon => switch (this) {
    IncomingAction.save => Icons.cloud_upload_outlined,
    IncomingAction.signYourself => Icons.draw_outlined,
    IncomingAction.sendToDevice => Icons.send_to_mobile_rounded,
    IncomingAction.shareLink => Icons.link_rounded,
  };

  String get label => switch (this) {
    IncomingAction.save => appStrings.handoffSaveToCloud,
    IncomingAction.signYourself => appStrings.signingQuickTitle,
    IncomingAction.sendToDevice => appStrings.handoffTitle,
    IncomingAction.shareLink => appStrings.incomingShareLink,
  };

  String get hint => switch (this) {
    IncomingAction.save => appStrings.incomingSaveHint,
    IncomingAction.signYourself => appStrings.incomingSignHint,
    IncomingAction.sendToDevice => appStrings.incomingSendHint,
    IncomingAction.shareLink => appStrings.incomingLinkHint,
  };

  String get pickerTitle => switch (this) {
    IncomingAction.signYourself => appStrings.incomingPickSignFolder,
    IncomingAction.shareLink => appStrings.incomingPickLinkFolder,
    _ => appStrings.incomingPickSaveFolder,
  };
}

/// Runs [action] on [files]. With [folderId] the files are already uploading
/// there (a drop); without it the person picks a folder first and the files
/// are enqueued here. Resolves to true when the files were enqueued by this
/// call (so the caller can let go of its copies once they are uploaded).
Future<bool> _runIncomingAction(
  BuildContext context,
  NeoCloudController controller,
  IncomingAction action,
  List<UploadSource> files, {
  String? folderId,
}) async {
  if (action == IncomingAction.sendToDevice) {
    await showSendToDevice(context, controller, files: files);
    return false;
  }
  var target = folderId;
  var enqueued = false;
  if (target == null) {
    final picked = await showFolderPicker(context, controller, title: action.pickerTitle, confirmLabel: appStrings.uploadHere, hideVaults: true);
    if (picked == null || !context.mounted) return false;
    target = picked.$1;
    controller.uploads.enqueue(target, files);
    enqueued = true;
  }
  if (action == IncomingAction.save) return enqueued;
  // Signing and links need the file on the server first.
  final messenger = ScaffoldMessenger.maybeOf(context);
  final tasks = await controller.uploads.whenFinished(files);
  final node = tasks.firstOrNull?.node;
  if (!context.mounted) return enqueued;
  if (node == null) {
    messenger?.showSnackBar(SnackBar(content: Text(appStrings.incomingNotUploaded)));
    return enqueued;
  }
  if (action == IncomingAction.signYourself) {
    await startQuickSign(context, controller, node);
  } else {
    await showShareLinkDialog(context, controller, node);
  }
  return enqueued;
}

/// The files of one share from another app and what to do with them; the
/// chosen action, or null when dismissed.
Future<IncomingAction?> showIncomingShareSheet(BuildContext context, List<UploadSource> files) {
  return showAdaptiveSheet<IncomingAction>(
    context: context,
    builder: (dialogContext) => _AdaptiveDialog(
      title: Text(appStrings.incomingTitle),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _IncomingFilesSummary(files: files),
            const SizedBox(height: AppSpacing.md),
            for (final action in incomingActions(files, origin: IncomingOrigin.share))
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: _IncomingActionTile(action: action, primary: action == IncomingAction.save, onTap: () => Navigator.of(dialogContext).pop(action)),
              ),
          ],
        ),
      ),
      actions: <Widget>[TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(appStrings.cancel))],
    ),
  );
}

/// The files at a glance: the one file's name, or how many and their size.
class _IncomingFilesSummary extends StatelessWidget {
  const _IncomingFilesSummary({required this.files});

  final List<UploadSource> files;

  @override
  Widget build(BuildContext context) {
    final (count, bytes) = incomingSummary(files);
    final title = count == 1 ? files.single.name : appStrings.incomingFileCount(count);
    final subtitle = count == 1 ? formatBytes(bytes) : '${formatBytes(bytes)} · ${files.take(3).map((file) => file.name).join(', ')}${count > 3 ? '…' : ''}';
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: _bgTertiary, borderRadius: BorderRadius.circular(AppRadius.card), border: Border.all(color: _border)),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: _bgCard, borderRadius: BorderRadius.circular(AppRadius.control), border: Border.all(color: _border)),
            child: Icon(count == 1 ? Icons.insert_drive_file_outlined : Icons.file_copy_outlined, size: 20, color: _textSecondary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: _textPrimary, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: _textMuted, fontSize: 12.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One action as a full-width row with a line saying what it does.
class _IncomingActionTile extends StatelessWidget {
  const _IncomingActionTile({required this.action, required this.onTap, this.primary = false});

  final IncomingAction action;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.card);
    return Material(
      color: primary ? _accentMuted : Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: radius, side: BorderSide(color: primary ? _accent.withValues(alpha: 0.4) : _borderLight)),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
          child: Row(
            children: <Widget>[
              Icon(action.icon, size: 22, color: primary ? _accent : _textSecondary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(action.label, style: TextStyle(color: _textPrimary, fontWeight: FontWeight.w600, fontSize: 14.5)),
                    const SizedBox(height: 2),
                    Text(action.hint, style: TextStyle(color: _textMuted, fontSize: 12.5, height: 1.35)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: _textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
