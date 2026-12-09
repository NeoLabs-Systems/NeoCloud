import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:neocloud/src/api/backend_client.dart';
import 'package:neocloud/src/api/models.dart';
import 'package:neocloud/src/files/upload_queue.dart';
import 'package:neocloud/src/intake/incoming_actions.dart';

UploadSource _file(String name, {String folder = '', int size = 10}) =>
    UploadSource(name: name, size: size, folder: folder, openRead: () => Stream<List<int>>.value(List<int>.filled(size, 1)));

/// Stores each upload and answers with the file it made.
class _Server extends BackendClient {
  _Server() : super(baseUrl: 'http://localhost:1');

  @override
  Future<FileNode> uploadSmall(String parentId, String name, Uint8List bytes, {required String conflict, String? ifMatch, String? sha256, DateTime? created, DateTime? modified}) async =>
      FileNode(id: 'node-$name', parentId: parentId, type: 'file', name: name, size: bytes.length, mime: null, etag: 'e', version: 1, modifiedAt: null);
}

void main() {
  test('a shared PDF can be saved, signed, sent or shared by link', () {
    expect(incomingActions(<UploadSource>[_file('Lease.pdf')], origin: IncomingOrigin.share), <IncomingAction>[
      IncomingAction.save,
      IncomingAction.signYourself,
      IncomingAction.sendToDevice,
      IncomingAction.shareLink,
    ]);
  });

  test('a drop uploads by itself, so saving is not offered again', () {
    expect(incomingActions(<UploadSource>[_file('photo.jpg')], origin: IncomingOrigin.drop), <IncomingAction>[
      IncomingAction.signYourself,
      IncomingAction.sendToDevice,
      IncomingAction.shareLink,
    ]);
  });

  test('several files, a folder, a file that cannot be signed, or a vault narrow the choice', () {
    expect(incomingActions(<UploadSource>[_file('a.pdf'), _file('b.pdf')], origin: IncomingOrigin.share), <IncomingAction>[IncomingAction.save, IncomingAction.sendToDevice]);
    expect(incomingActions(<UploadSource>[_file('a.pdf', folder: 'Scans')], origin: IncomingOrigin.drop), <IncomingAction>[IncomingAction.sendToDevice]);
    expect(incomingActions(<UploadSource>[_file('backup.zip')], origin: IncomingOrigin.drop), <IncomingAction>[IncomingAction.sendToDevice, IncomingAction.shareLink]);
    expect(incomingActions(<UploadSource>[_file('a.pdf')], origin: IncomingOrigin.drop, inVault: true), <IncomingAction>[IncomingAction.sendToDevice]);
    expect(incomingActions(const <UploadSource>[], origin: IncomingOrigin.share), isEmpty);
  });

  test('summary counts the files and their bytes', () {
    expect(incomingSummary(<UploadSource>[_file('a', size: 3), _file('b', size: 4)]), (2, 7));
  });

  test('the queue says which file each upload made once all of them finished', () async {
    final queue = UploadQueue(client: _Server(), onFileUploaded: (_) {});
    final files = <UploadSource>[_file('a.pdf'), _file('b.pdf')];
    queue.enqueue('folder-1', files);
    final tasks = await queue.whenFinished(files);
    expect(tasks.map((task) => task.node?.id), <String>['node-a.pdf', 'node-b.pdf']);
    expect((await queue.whenFinished(files)).length, 2, reason: 'already finished resolves at once');
  });
}
