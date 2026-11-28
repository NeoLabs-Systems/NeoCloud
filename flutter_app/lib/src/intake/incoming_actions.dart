import '../files/upload_queue.dart';
import '../signing/signable.dart';

/// Where files coming into NeoCloud came from: dropped onto a folder (they
/// upload there at once) or shared from another app (nothing happens until
/// the person picks what to do).
enum IncomingOrigin { drop, share }

/// What can be done with incoming files, in the order the menus show it.
enum IncomingAction {
  /// Save into a folder (for a drop this already happens by itself).
  save,

  /// Upload, then sign it yourself (one signable file).
  signYourself,

  /// Send to another of the account's devices.
  sendToDevice,

  /// Upload, then share it by link (one file).
  shareLink,
}

/// The actions that make sense for [files]: signing needs exactly one file
/// of a kind that can be signed, a link exactly one file; neither works
/// inside a vault (the server can't read what it would sign or serve).
List<IncomingAction> incomingActions(List<UploadSource> files, {required IncomingOrigin origin, bool inVault = false}) {
  if (files.isEmpty) return const <IncomingAction>[];
  final single = files.length == 1 && files.single.folder.isEmpty;
  return <IncomingAction>[
    if (origin == IncomingOrigin.share) IncomingAction.save,
    if (single && !inVault && signableKindOf(files.single.name, null).isSignable) IncomingAction.signYourself,
    IncomingAction.sendToDevice,
    if (single && !inVault) IncomingAction.shareLink,
  ];
}

/// "3 files" / the one file's name, and their total size in bytes.
(int count, int bytes) incomingSummary(List<UploadSource> files) => (files.length, files.fold<int>(0, (sum, file) => sum + file.size));
