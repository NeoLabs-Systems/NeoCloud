import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:neocloud/main.dart';
import 'package:neocloud/src/api/backend_client.dart';
import 'package:neocloud/src/api/models.dart';
import 'package:neocloud/src/device/device_session_stub.dart';
import 'package:neocloud/src/mobile/camera_upload_stub.dart';
import 'package:neocloud/src/mobile/share_intake_stub.dart';
import 'package:neocloud/src/network/app_http_client.dart';
import 'package:neolabs_flutter/neolabs_flutter.dart' show NeoAccountApi, NeoConfirmIdentityDialog, NeoIdentity;
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_http.dart';

// The shared account routes (docs/api.md): export as a download, deletion,
// sessions. A wrong password is about the entry and never signs the app out.

/// FakeHttp with the response headers a download carries.
class _DownloadHttp extends FakeHttp {
  _DownloadHttp(super.handler);

  @override
  Future<HttpResponseData> send(String method, Uri uri, {Map<String, String>? headers, Object? body}) async {
    final reply = await super.send(method, uri, headers: headers, body: body);
    if (reply.statusCode != 200 || uri.path != '/api/account/export') return reply;
    final bytes = Uint8List.fromList(utf8.encode('{"kind":"neocloud-account"}'));
    return HttpResponseData(
      statusCode: 200,
      body: utf8.decode(bytes),
      bodyBytes: bytes,
      headers: const <String, String>{
        'content-type': 'application/json; charset=utf-8',
        'content-disposition': 'attachment; filename="neocloud-account-ada-2026-11-28.json"',
      },
    );
  }
}

AccountUser _ada() => AccountUser(
  id: 7,
  username: 'ada',
  displayName: null,
  email: 'ada@example.com',
  isAdmin: false,
  storage: const StorageUsage(usedBytes: 0, quotaBytes: -1, trashBytes: 0, versionBytes: 0),
);

Future<NeoCloudController> _controller(FakeHttp http) async {
  SharedPreferences.setMockInitialValues(const <String, Object>{});
  final controller = NeoCloudController(
    client: BackendClient(baseUrl: 'http://localhost:1', http: http),
    preferences: await SharedPreferences.getInstance(),
    deviceSessions: createDeviceSessions(),
    cameraUploads: NoCameraUploads(),
    shareIntake: NoShareIntake(),
  );
  controller
    ..isBooting = false
    ..hasUser = true
    ..user = _ada();
  return controller;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<void> _pump(WidgetTester tester, NeoCloudController controller) async {
  tester.view.physicalSize = const Size(1440, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: AnimatedBuilder(animation: controller, builder: (context, _) => SettingsPanel(controller: controller)))));
  await _settle(tester);
}

Finder _dialogField(String label) => find.descendant(of: find.byType(NeoConfirmIdentityDialog), matching: find.widgetWithText(TextField, label));

const Map<String, dynamic> _sessions = <String, dynamic>{
  'sessions': <Object>[
    <String, dynamic>{'id': 1, 'current': true, 'userAgent': 'Mozilla/5.0 (Macintosh; Mac OS X) Firefox/140', 'ipAddress': '10.0.0.1', 'lastSeenAt': '2026-11-28T10:00:00Z'},
    <String, dynamic>{'id': 2, 'current': false, 'userAgent': null, 'ipAddress': '10.0.0.2', 'lastSeenAt': '2026-11-27T10:00:00Z'},
  ],
};

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('en');
  });

  group('account transport', () {
    test('the export is a POST with the identity and comes back as a named file', () async {
      final http = _DownloadHttp((_) => const FakeReply(200));
      final api = NeoAccountApi(BackendAccountTransport(BackendClient(baseUrl: 'http://localhost:1', http: http)));
      final file = await api.exportData(const NeoIdentity(password: 'hunter2', code: ' 123456 '));
      expect(http.where('POST', '/api/account/export').single.body, <String, dynamic>{'currentPassword': 'hunter2', 'code': '123456'});
      expect(file.filename, 'neocloud-account-ada-2026-11-28.json');
      expect(file.mimeType, 'application/json');
      expect(utf8.decode(file.bytes), '{"kind":"neocloud-account"}');
    });

    test('a wrong password is an error about the entry, not a signed-out session', () async {
      final http = FakeHttp((_) => const FakeReply(401, <String, dynamic>{'error': 'Current password is incorrect.', 'code': 'WRONG_PASSWORD'}));
      var expired = false;
      final client = BackendClient(baseUrl: 'http://localhost:1', http: http)..onSessionExpired = () => expired = true;
      final api = NeoAccountApi(BackendAccountTransport(client));
      await expectLater(api.exportData(const NeoIdentity(password: 'x')), throwsA(isA<ApiException>().having((e) => e.code, 'code', 'WRONG_PASSWORD')));
      await expectLater(api.deleteAccount(const NeoIdentity(password: 'x')), throwsA(isA<ApiException>().having((e) => e.code, 'code', 'WRONG_PASSWORD')));
      expect(expired, isFalse);
    });

    test('sessions, ending one and signing out everywhere use the shared routes', () async {
      final http = FakeHttp((_) => const FakeReply(200, _sessions));
      final api = NeoAccountApi(BackendAccountTransport(BackendClient(baseUrl: 'http://localhost:1', http: http)));
      final listed = await api.sessions();
      expect(listed.map((s) => s.id), <String>['1', '2']);
      expect(listed.first.current, isTrue);
      await api.revokeSession('2');
      await api.signOutEverywhere();
      expect(http.where('DELETE', '/api/account/sessions/2'), hasLength(1));
      expect(http.where('POST', '/api/account/sessions/revoke-all'), hasLength(1));
    });
  });

  testWidgets('deleting the account asks for the password and the typed username, then signs out', (tester) async {
    final http = FakeHttp((call) {
      if (call.method == 'GET' && call.path == '/api/account') return const FakeReply(200, <String, dynamic>{'twoFactor': <String, dynamic>{'enabled': false}});
      if (call.path == '/api/account/delete') return const FakeReply(200, <String, dynamic>{'success': true});
      return const FakeReply(200, <String, dynamic>{});
    });
    final controller = await _controller(http);
    controller.setSettingsPage(SettingsPage.profile);
    await _pump(tester, controller);
    final delete = find.widgetWithText(OutlinedButton, 'Delete account');
    await tester.ensureVisible(delete);
    await tester.tap(delete);
    await _settle(tester);
    expect(find.byType(NeoConfirmIdentityDialog), findsOneWidget);
    await tester.enterText(_dialogField('Current password'), 'hunter2-long');
    await tester.enterText(_dialogField('Type your username ada to confirm.'), 'ADA ');
    await tester.pump();
    await tester.tap(find.descendant(of: find.byType(NeoConfirmIdentityDialog), matching: find.widgetWithText(FilledButton, 'Delete account')));
    await _settle(tester);
    expect(http.where('POST', '/api/account/delete').single.body, <String, dynamic>{'currentPassword': 'hunter2-long', 'confirmUsername': 'ADA'});
    expect(http.where('POST', '/api/auth/logout'), hasLength(1), reason: 'the deleted account is signed out');
  });

  testWidgets('the security page lists sessions and ends another one', (tester) async {
    final http = FakeHttp((call) {
      if (call.method == 'GET' && call.path == '/api/account') return const FakeReply(200, <String, dynamic>{'twoFactor': <String, dynamic>{'enabled': false}});
      if (call.path.startsWith('/api/account/sessions')) return const FakeReply(200, _sessions);
      return const FakeReply(200, <String, dynamic>{});
    });
    final controller = await _controller(http);
    controller.setSettingsPage(SettingsPage.security);
    await _pump(tester, controller);
    expect(find.text('Active sessions'), findsOneWidget);
    expect(find.text('THIS SESSION'), findsOneWidget);
    expect(find.text('Firefox · macOS'), findsOneWidget);
    expect(find.text('10.0.0.2'), findsOneWidget);
    final end = find.widgetWithText(TextButton, 'Sign out');
    await tester.ensureVisible(end);
    await tester.tap(end);
    await _settle(tester);
    expect(http.where('DELETE', '/api/account/sessions/2'), hasLength(1));
  });
}
