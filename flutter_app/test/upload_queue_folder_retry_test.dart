import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:neocloud/src/api/backend_client.dart';
import 'package:neocloud/src/api/models.dart';
import 'package:neocloud/src/files/upload_queue.dart';

class _FolderServer extends BackendClient {
  _FolderServer(this.firstError) : super(baseUrl: 'http://localhost:1');

  final ApiException firstError;
  final requestedFolders = <(String, String)>[];
  final uploaded = <(String, String)>[];

  @override
  Future<FileNode> ensureFolderPath(String parentId, String path) async {
    requestedFolders.add((parentId, path));
    if (requestedFolders.length == 1) throw firstError;
    return FileNode.fromJson(const <String, dynamic>{'id': 'target', 'type': 'folder', 'name': 'Project'});
  }

  @override
  Future<FileNode> uploadSmall(
    String parentId,
    String name,
    Uint8List bytes, {
    required String conflict,
    String? ifMatch,
    String? sha256,
    DateTime? created,
    DateTime? modified,
  }) async {
    uploaded.add((parentId, name));
    return FileNode.fromJson(<String, dynamic>{'id': name, 'type': 'file', 'name': name, 'size': bytes.length});
  }
}

UploadSource _source(String name) => UploadSource(
  name: name,
  size: 1,
  folder: 'Project',
  openRead: () => Stream<List<int>>.value(<int>[1]),
);

void main() {
  testWidgets('a folder upload retries creation after reconnecting and both files share the result', (tester) async {
    final server = _FolderServer(const ApiException(503, 'Unavailable'));
    final queue = UploadQueue(client: server, onFileUploaded: (_) {});
    final sources = <UploadSource>[_source('one.txt'), _source('two.txt')];
    queue.enqueue('root', sources);
    await tester.pump();

    expect(queue.waitingForConnection, isTrue);
    expect(server.requestedFolders, <(String, String)>[('root', 'Project')]);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(server.requestedFolders, <(String, String)>[('root', 'Project'), ('root', 'Project')]);
    expect(queue.activeCount, 0);
    expect(queue.tasks.every((task) => task.status == UploadStatus.done), isTrue);
    expect(server.uploaded, unorderedEquals(<(String, String)>[('target', 'one.txt'), ('target', 'two.txt')]));
  });

  test('the manual Retry action also issues a fresh folder request', () async {
    final server = _FolderServer(const ApiException(403, 'Not allowed yet'));
    final queue = UploadQueue(client: server, onFileUploaded: (_) {});
    final source = _source('one.txt');
    queue.enqueue('root', <UploadSource>[source]);
    final task = (await queue.whenFinished(<UploadSource>[source])).single;
    expect(task.status, UploadStatus.failed);
    expect(server.requestedFolders, hasLength(1));

    queue.retry(task);
    await queue.whenFinished(<UploadSource>[source]);
    expect(task.status, UploadStatus.done);
    expect(server.requestedFolders, hasLength(2));
    expect(server.uploaded.single, ('target', 'one.txt'));
  });
}
