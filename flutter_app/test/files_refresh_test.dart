import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neocloud/main.dart';
import 'package:neocloud/src/api/backend_client.dart';
import 'package:neocloud/src/device/device_session_stub.dart';
import 'package:neocloud/src/mobile/camera_upload_stub.dart';
import 'package:neocloud/src/mobile/share_intake_stub.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_http.dart';

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('en');
  });

  testWidgets('pull down refreshes an empty folder shorter than the viewport', (tester) async {
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    const path = '/api/folders/refresh-test-folder/children';
    var loads = 0;
    final http = FakeHttp((call) {
      if (call.method != 'GET' || call.path != path) return const FakeReply(404);
      return FakeReply(200, <String, dynamic>{
        'folder': <String, dynamic>{
          'id': 'refresh-test-folder',
          'parentId': 'root-id',
          'type': 'folder',
          'name': 'Shared plans',
        },
        'path': <Map<String, dynamic>>[
          <String, dynamic>{'id': 'root-id', 'name': ''},
          <String, dynamic>{'id': 'refresh-test-folder', 'name': 'Shared plans'},
        ],
        'items': <Map<String, dynamic>>[
          if (++loads > 1)
            <String, dynamic>{
              'id': 'new-plan',
              'parentId': 'refresh-test-folder',
              'type': 'file',
              'name': 'Plan.txt',
            },
        ],
      });
    });
    final controller = NeoCloudController(
      client: BackendClient(baseUrl: 'http://localhost:1', http: http),
      preferences: await SharedPreferences.getInstance(),
      deviceSessions: createDeviceSessions(),
      cameraUploads: NoCameraUploads(),
      shareIntake: NoShareIntake(),
    )..openFolder('refresh-test-folder');
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: FilesPanel(controller: controller))));
    await tester.pumpAndSettle();

    final scroll = find.byType(CustomScrollView);
    expect(tester.widget<CustomScrollView>(scroll).controller!.position.maxScrollExtent, 0);
    expect(find.text('This folder is empty'), findsOneWidget);
    expect(loads, 1);

    await tester.drag(scroll, const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(loads, 2);
    expect(find.text('Plan.txt'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
