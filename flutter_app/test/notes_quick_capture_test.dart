import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neocloud/main.dart';
import 'package:neocloud/src/api/backend_client.dart';
import 'package:neocloud/src/device/device_session_stub.dart';
import 'package:neocloud/src/mobile/camera_upload_stub.dart';
import 'package:neocloud/src/mobile/share_intake_stub.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_http.dart';

Finder _field(String hint) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.hintText == hint,
);

Future<FakeHttp> _pumpNotes(WidgetTester tester) async {
  tester.view.physicalSize = const Size(600, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(const <String, Object>{});
  Map<String, dynamic>? note;
  var attempts = 0;
  final http = FakeHttp((call) {
    if (call.path == '/api/notes' && call.method == 'GET') {
      return FakeReply(200, <String, Object?>{
        'notes': <Object?>[if (note != null) note],
      });
    }
    if (call.path == '/api/notes' && call.method == 'POST') {
      if (++attempts == 1) {
        return const FakeReply(503, <String, String>{
          'code': 'SERVICE_UNAVAILABLE',
          'error': 'Try again later',
        });
      }
      final created = <String, dynamic>{
        'id': 'n1',
        'title': call.body['title'],
        'body': call.body['body'],
        'revision': 'v1',
      };
      note = created;
      return FakeReply(201, created);
    }
    return const FakeReply(404);
  });
  final controller = NeoCloudController(
    client: BackendClient(baseUrl: 'http://localhost:1', http: http),
    preferences: await SharedPreferences.getInstance(),
    deviceSessions: createDeviceSessions(),
    cameraUploads: NoCameraUploads(),
    shareIntake: NoShareIntake(),
  );
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: NotesPage(controller: controller)),
    ),
  );
  await tester.pumpAndSettle();
  return http;
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  for (final openEditor in <bool>[false, true]) {
    testWidgets(
      'failed quick capture retains title and body before retry (openEditor: $openEditor)',
      (tester) async {
        final http = await _pumpNotes(tester);
        final capture = _field('Take a note…');
        await tester.tap(capture);
        await tester.pumpAndSettle();
        await tester.enterText(capture, 'Day one: pack cables');
        final title = _field('Title');
        await tester.enterText(title, 'Trip');
        final submit = openEditor
            ? find.byTooltip('Open in the editor')
            : find.text('Done');

        await tester.tap(submit);
        await tester.pumpAndSettle();
        expect(tester.widget<TextField>(title).controller!.text, 'Trip');
        expect(
          tester.widget<TextField>(capture).controller!.text,
          'Day one: pack cables',
        );
        expect(http.where('POST', '/api/notes'), hasLength(1));

        await tester.tap(submit);
        await tester.pumpAndSettle();
        final writes = http.where('POST', '/api/notes').toList();
        expect(writes, hasLength(2));
        expect(writes[1].body, writes[0].body);
        expect(writes[1].body['title'], 'Trip');
        expect(writes[1].body['body'], 'Day one: pack cables');

        if (openEditor) {
          expect(capture, findsNothing);
          expect(
            tester
                .widget<TextField>(_field('Write, or type / for blocks'))
                .controller!
                .text,
            'Day one: pack cables',
          );
        } else {
          expect(tester.widget<TextField>(capture).controller!.text, isEmpty);
          expect(title, findsNothing);
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  }
}
