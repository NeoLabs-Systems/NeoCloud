import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neocloud/main.dart';
import 'package:neocloud/src/api/backend_client.dart';
import 'package:neocloud/src/api/models.dart';
import 'package:neocloud/src/device/device_session_stub.dart';
import 'package:neocloud/src/mobile/camera_upload_stub.dart';
import 'package:neocloud/src/mobile/share_intake_stub.dart';
import 'package:neocloud/src/navigation/app_route.dart';
import 'package:neocloud/src/network/app_http_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_http.dart';

FileNode _file(String id, String name, {String mime = 'application/pdf'}) => FileNode(
  id: id,
  parentId: 'root',
  type: 'file',
  name: name,
  size: 120000,
  mime: mime,
  etag: 'e-$id',
  version: 1,
  modifiedAt: DateTime(2026, 11, 10),
);

class _NoAi extends Fake implements AiApi {
  @override
  Future<AiStatus> status() async => const AiStatus(available: false, enabled: false, optedIn: false);
}

class _SearchHttp extends FakeHttp {
  _SearchHttp()
    : super((call) {
        if (call.path == '/api/search') {
          return const FakeReply(200, <String, dynamic>{
            'items': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 'f2',
                'parentId': 'root',
                'type': 'file',
                'name': 'Photo.jpg',
                'size': 120000,
                'mime': 'image/jpeg',
                'etag': 'e-f2',
                'version': 1,
                'modifiedAt': '2026-11-10T00:00:00Z',
                'match': 'name',
              },
            ],
          });
        }
        return const FakeReply(200, <String, dynamic>{});
      });

  final List<String?> seenTypes = <String?>[];

  @override
  Future<HttpResponseData> send(String method, Uri uri, {Map<String, String>? headers, Object? body}) {
    if (uri.path == '/api/search') {
      seenTypes.add(uri.queryParameters['type']);
    }
    return super.send(method, uri, headers: headers, body: body);
  }
}

class _SearchClient extends BackendClient {
  _SearchClient(this.http) : super(baseUrl: 'http://localhost:1', http: http);

  final _SearchHttp http;

  @override
  Future<FolderListing> listFolder(String folderId, {String sort = 'name', String order = 'asc', int? limit, String? cursor}) async => FolderListing(
    folder: FileNode(id: 'root', parentId: null, type: 'folder', name: 'Home', size: 0, mime: null, etag: 'e-root', version: 1, modifiedAt: DateTime(2026, 11, 10)),
    path: const <PathSegment>[],
    items: <FileNode>[_file('f1', 'Contract.pdf'), _file('f2', 'Photo.jpg', mime: 'image/jpeg')],
  );

  @override
  Future<List<FileNode>> recent({String? by}) async => const <FileNode>[];
}

Future<(_SearchHttp, NeoCloudController)> _pumpFiles(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues(const <String, Object>{});
  final http = _SearchHttp();
  final controller = NeoCloudController(
    client: _SearchClient(http),
    preferences: await SharedPreferences.getInstance(),
    deviceSessions: createDeviceSessions(),
    cameraUploads: NoCameraUploads(),
    shareIntake: NoShareIntake(),
    ai: _NoAi(),
  );
  controller
    ..isBooting = false
    ..fullTextSearch = true
    ..user = AccountUser(
      id: 7,
      username: 'ada',
      displayName: null,
      email: null,
      isAdmin: false,
      storage: const StorageUsage(usedBytes: 0, quotaBytes: -1, trashBytes: 0, versionBytes: 0),
    );
  tester.view.physicalSize = const Size(1440, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  controller.openRoute(const AppRoute('files'));
  await tester.pumpWidget(NeoCloudApp(controller: controller));
  await tester.pumpAndSettle();
  return (http, controller);
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('pressing a search filter chip keeps the chips open and applies the chosen filter', (tester) async {
    final (http, _) = await _pumpFiles(tester);

    expect(find.widgetWithText(FilterChip, 'Type'), findsNothing);

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilterChip, 'Type'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, 'File contents'), findsOneWidget);

    // Toggling File contents must not collapse the chips or unfocus search.
    await tester.tap(find.widgetWithText(FilterChip, 'File contents'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilterChip, 'Type'), findsOneWidget);

    // Pressing Type opens its menu instead of unfocusing search and hiding the chips.
    await tester.tap(find.widgetWithText(FilterChip, 'Type'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(MenuItemButton, 'Images'), findsOneWidget);

    // Picking an option applies the filter and keeps the search bar usable.
    await tester.tap(find.widgetWithText(MenuItemButton, 'Images'));
    await tester.pumpAndSettle();
    expect(http.seenTypes, contains('image'));
    expect(find.widgetWithText(FilterChip, 'Images'), findsOneWidget);

    // Clearing the filter keeps the bar open while search stays focused, and
    // tapping outside hides the chips again.
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilterChip, 'Type'), findsOneWidget);

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilterChip, 'Type'), findsNothing);
  });
}
