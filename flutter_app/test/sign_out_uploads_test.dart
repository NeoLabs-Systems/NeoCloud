import 'package:flutter_test/flutter_test.dart';
import 'package:neocloud/main.dart';
import 'package:neocloud/src/api/backend_client.dart';
import 'package:neocloud/src/device/device_session_stub.dart';
import 'package:neocloud/src/files/upload_queue.dart';
import 'package:neocloud/src/mobile/camera_upload_stub.dart';
import 'package:neocloud/src/mobile/share_intake_stub.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_http.dart';

// Uploads belong to the account that started them: whoever signs in next
// neither sees nor sends them.

const Map<String, int> _ids = <String, int>{'ada': 7, 'bob': 8};

FakeHttp _server() => FakeHttp((call) {
  if (call.path == '/api/auth/login') {
    final name = '${call.body['username']}';
    return FakeReply(200, <String, dynamic>{
      'user': <String, dynamic>{'id': _ids[name], 'username': name},
    });
  }
  if (call.path == '/api/auth/logout') return const FakeReply(200);
  return const FakeReply(404, <String, dynamic>{'error': 'Not found', 'code': 'NOT_FOUND'});
});

/// The app on this device; what it stored earlier stays, as after a reload.
Future<NeoCloudController> _open(FakeHttp http) async {
  final controller = NeoCloudController(
    client: BackendClient(baseUrl: 'http://localhost:1', http: http),
    preferences: await SharedPreferences.getInstance(),
    deviceSessions: createDeviceSessions(),
    cameraUploads: NoCameraUploads(),
    shareIntake: NoShareIntake(),
  );
  addTearDown(() {
    controller.liveUpdates.stop();
    controller.handoff.stop();
  });
  return controller;
}

/// Signs ada in and leaves one large upload paused before its first byte.
Future<UploadTask> _pausedUpload(NeoCloudController controller) async {
  await controller.login(username: 'ada', password: 'x');
  expect(controller.user?.id, 7);
  controller.uploads.enqueue('root', <UploadSource>[
    UploadSource(name: 'taxes.zip', size: singleRequestLimit + 1, openRead: () => const Stream<List<int>>.empty()),
  ]);
  final task = controller.uploads.tasks.single;
  controller.uploads.pause(task);
  await pumpEventQueue();
  expect(task.paused, isTrue);
  expect(task.finished, isFalse);
  return task;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(const <String, Object>{}));

  test('signing out cancels the uploads and forgets their names', () async {
    final http = _server();
    final controller = await _open(http);
    final task = await _pausedUpload(controller);
    await controller.logout();
    await pumpEventQueue();
    expect(controller.uploads.tasks, isEmpty);
    expect(task.status, UploadStatus.cancelled);

    await controller.login(username: 'bob', password: 'x');
    controller.uploads.resumeAll();
    await pumpEventQueue();
    expect(http.where('POST', '/api/uploads'), isEmpty);
    expect((await _open(http)).uploadJournal.interrupted, isEmpty);
  });

  test('uploads a reload interrupted are forgotten on sign-out too', () async {
    final http = _server();
    await _pausedUpload(await _open(http));
    final reloaded = await _open(http);
    expect(reloaded.uploadJournal.interrupted.single.name, 'taxes.zip');
    await reloaded.login(username: 'ada', password: 'x');
    expect(reloaded.uploadJournal.interrupted.single.name, 'taxes.zip');
    await reloaded.logout();
    expect(reloaded.uploadJournal.interrupted, isEmpty);
    expect((await _open(http)).uploadJournal.interrupted, isEmpty);
  });

  test('after an expired session the uploads wait for their own account', () async {
    final controller = await _open(_server());
    final task = await _pausedUpload(controller);
    controller.client.onSessionExpired!();
    expect(controller.isAuthenticated, isFalse);
    await controller.login(username: 'ada', password: 'x');
    expect(controller.uploads.tasks.single, same(task));

    controller.client.onSessionExpired!();
    await controller.login(username: 'bob', password: 'x');
    expect(controller.user?.id, 8);
    expect(controller.uploads.tasks, isEmpty);
    expect(controller.uploadJournal.interrupted, isEmpty);
  });
}
