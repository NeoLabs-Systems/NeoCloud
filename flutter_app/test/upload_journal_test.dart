import 'package:flutter_test/flutter_test.dart';
import 'package:neocloud/src/api/backend_client.dart';
import 'package:neocloud/src/files/upload_journal.dart';
import 'package:neocloud/src/files/upload_queue.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('dismissing a restored upload is persisted even before the queue changes', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'uploads.journal': '[{"name":"invoice.pdf","size":20,"parentId":"root"}]',
    });
    final preferences = await SharedPreferences.getInstance();
    final queue = UploadQueue(client: BackendClient(baseUrl: 'http://localhost:1'), onFileUploaded: (_) {});
    addTearDown(queue.dispose);
    final first = UploadJournal(preferences, queue);
    expect(first.interrupted.single.name, 'invoice.pdf');
    first.dismiss();
    first.dispose();

    await preferences.reload();
    final reopened = UploadJournal(preferences, queue);
    addTearDown(reopened.dispose);
    expect(reopened.interrupted, isEmpty);
  });
}
