import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neocloud/main.dart';
import 'package:neocloud/src/api/backend_client.dart';
import 'package:neocloud/src/api/models.dart';
import 'package:neocloud/src/device/device_session_stub.dart';
import 'package:neocloud/src/mobile/camera_upload_stub.dart';
import 'package:neocloud/src/mobile/share_intake_stub.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_http.dart';

// Cloud storage: what the client sends and how the answers are read. The
// server never returns a secret, so the models have none to hold.

FakeReply _server(FakeCall call) {
  switch ('${call.method} ${call.path}') {
    case 'GET /api/external-storage':
      return const FakeReply(200, <String, dynamic>{
        'items': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'm1', 'name': 'Photos', 'provider': 's3', 'readOnly': true,
            'config': <String, dynamic>{'bucket': 'b', 'secretAccessKeySet': true},
          },
        ],
      });
    case 'GET /api/external-storage/m1/list':
      return const FakeReply(200, <String, dynamic>{
        'path': 'a',
        'truncated': false,
        'items': <Map<String, dynamic>>[
          <String, dynamic>{'name': 'sub', 'path': 'a/sub', 'type': 'folder', 'size': 0, 'mtime': null},
          <String, dynamic>{'name': 'x.txt', 'path': 'a/x.txt', 'type': 'file', 'size': 12, 'mtime': '2026-01-02T03:04:05.000Z', 'mime': 'text/plain'},
        ],
      });
    case 'POST /api/external-storage/test':
      return const FakeReply(200, <String, dynamic>{'ok': false, 'error': 'The server refused the user name or password.'});
    default:
      return const FakeReply(404, <String, dynamic>{'error': 'Not found'});
  }
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('en');
  });

  for (final width in <double>[390, 1200]) {
    testWidgets('the NeoCloud copy picker recovers a failed folder at $width px', (tester) async {
      SharedPreferences.setMockInitialValues(const <String, Object>{});
      var folderRequests = 0;
      final http = FakeHttp((call) {
        switch ('${call.method} ${call.path}') {
          case 'GET /api/external-storage/m1/list':
            return const FakeReply(200, <String, dynamic>{'path': '', 'items': <dynamic>[]});
          case 'GET /api/folders/root/children':
            return const FakeReply(200, <String, dynamic>{
              'folder': <String, dynamic>{'id': 'root', 'type': 'folder', 'name': 'My files'},
              'items': <Map<String, dynamic>>[<String, dynamic>{'id': 'folder', 'type': 'folder', 'name': 'Source folder'}],
            });
          case 'GET /api/folders/folder/children':
            if (++folderRequests == 1) return const FakeReply(503, <String, dynamic>{'error': 'Temporarily unavailable'});
            return const FakeReply(200, <String, dynamic>{
              'folder': <String, dynamic>{'id': 'folder', 'parentId': 'root', 'type': 'folder', 'name': 'Source folder'},
              'items': <Map<String, dynamic>>[<String, dynamic>{'id': 'note', 'type': 'file', 'name': 'note.txt'}],
            });
          case 'POST /api/external-storage/m1/copy-in':
            return const FakeReply(200);
          default:
            return const FakeReply(404);
        }
      });
      final controller = NeoCloudController(
        client: BackendClient(baseUrl: 'http://localhost:1', http: http),
        preferences: await SharedPreferences.getInstance(),
        deviceSessions: createDeviceSessions(),
        cameraUploads: NoCameraUploads(),
        shareIntake: NoShareIntake(),
      );
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const mount = ExternalMount(id: 'm1', name: 'Remote files', provider: ExternalProvider.webdav, readOnly: false, config: <String, dynamic>{});
      await tester.pumpWidget(MaterialApp(home: CloudStorageBrowser(controller: controller, mount: mount)));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.drive_file_move_outline));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Source folder'));
      await tester.pumpAndSettle();
      expect(find.text('Try again'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Try again'), findsNothing);
      expect(folderRequests, 2);
      await tester.tap(find.text('note.txt'));
      await tester.pumpAndSettle();
      expect(http.where('POST', '/api/external-storage/m1/copy-in').single.body, <String, dynamic>{'nodeId': 'note', 'folder': ''});
      expect(tester.takeException(), isNull);
    });
  }

  test('connections and listings are read, secrets only as flags', () async {
    final client = BackendClient(baseUrl: 'http://localhost:1', http: FakeHttp(_server));
    final mounts = await client.externalMounts();
    expect(mounts.single.provider, ExternalProvider.s3);
    expect(mounts.single.readOnly, isTrue);
    expect(mounts.single.config['secretAccessKeySet'], isTrue);
    expect(mounts.single.config.containsKey('secretAccessKey'), isFalse);

    final listing = await client.listExternal('m1', 'a');
    expect(listing.items.map((item) => item.name), <String>['sub', 'x.txt']);
    expect(listing.items.first.isFolder, isTrue);
    expect(listing.items.last.size, 12);
    expect(listing.items.last.modified, isNotNull);

    final test = await client.testExternalMount(<String, Object?>{'provider': 'webdav'});
    expect(test.ok, isFalse);
    expect(test.error, contains('refused'));
  });

  test('download addresses carry the path and the download flag', () {
    final client = BackendClient(baseUrl: 'http://localhost:1', http: FakeHttp(_server));
    final uri = client.externalFileUri('m1', 'a/x y.txt', download: true);
    expect(uri.path, '/api/external-storage/m1/file');
    expect(uri.queryParameters, <String, String>{'path': 'a/x y.txt', 'download': '1'});
  });
}
