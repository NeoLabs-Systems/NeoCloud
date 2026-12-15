import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neocloud/main.dart';
import 'package:neocloud/src/signing/fake_signing_account_api.dart';
import 'package:neocloud/src/signing/fake_signing_api.dart';
import 'package:neocloud/src/signing/signing.dart';

import 'support/signing_harness.dart';

Finder _key(String value) => find.byKey(ValueKey<String>(value));

Future<(FakeSigningApi, FakeSigningAccountApi, NeoCloudController, SigningDetail)> _open(WidgetTester tester, {bool savedSignature = true, Size size = const Size(1440, 900)}) async {
  useScreen(tester, size);
  final api = FakeSigningApi();
  final account = FakeSigningAccountApi(profile: const SigningProfile(displayName: 'Ada Lovelace'));
  if (savedSignature) await account.addImage(kFakePng, kind: SavedKind.signature, method: SignatureMethod.drawn, label: 'Mine');
  final controller = await signingController(api, account: account);
  final detail = await api.createDocument(nodeId: 'n1', title: 'Lease');
  await tester.pumpWidget(app(QuickSignPage(controller: controller, detail: detail, pagesBuilder: fakePages)));
  await tester.pump();
  await tester.pump();
  return (api, account, controller, detail);
}

Future<void> _place(WidgetTester tester, String type, Offset offset) async {
  if (_key('palette-$type').evaluate().isEmpty) {
    // Phones: the palette is in the details sheet, which closes on picking.
    await tester.tap(_key('quick-details'));
    await tester.pumpAndSettle();
  }
  await tester.tap(_key('palette-$type'));
  await tester.pump();
  await tester.tapAt(tester.getTopLeft(_key('signing-page-0')) + offset);
  await tester.pump();
}

void main() {
  setUpAll(initSigningTests);

  testWidgets('places the saved signature, date and name and signs in one request', (tester) async {
    final (api, _, controller, detail) = await _open(tester);
    expect(find.text('From your signing profile'), findsOneWidget);
    expect(find.textContaining('“Lease (signed).pdf”'), findsOneWidget);

    await _place(tester, 'signature', const Offset(200, 500));
    await _place(tester, 'date', const Offset(200, 600));
    await _place(tester, 'text', const Offset(400, 600));
    expect(find.text('Ada Lovelace'), findsWidgets);

    await tester.tap(_key('quick-submit'));
    await tester.pump(const Duration(seconds: 1));

    final request = api.lastQuickSign!;
    expect(request.signerName, 'Ada Lovelace');
    expect(request.fields.map((field) => field.type), <FieldType>[FieldType.signature, FieldType.date, FieldType.text]);
    final json = request.toJson()['fields']! as List<Object?>;
    expect((json[0]! as Map)['imageId'], isNotNull);
    expect((json[0]! as Map).containsKey('image'), isFalse);
    expect((json[1]! as Map)['value'], toSigningIsoDate(DateTime.now()));
    expect((json[2]! as Map)['value'], 'Ada Lovelace');
    expect(controller.openSigningId, detail.document.id);
    expect((await api.get(detail.document.id)).document.status, SigningStatus.finalizing);
  });

  testWidgets('without a saved signature it asks for one on signing, not on placing', (tester) async {
    final (api, account, _, _) = await _open(tester, savedSignature: false);
    expect(find.text('Your signature'), findsOneWidget);
    await _place(tester, 'signature', const Offset(200, 500));
    await tester.pumpAndSettle();
    expect(find.byType(SignaturePad), findsNothing);
    expect(find.text('Tap to sign'), findsOneWidget);
    await tester.tap(_key('quick-submit'));
    await tester.pumpAndSettle();
    expect(find.byType(SignaturePad), findsOneWidget);

    final gesture = await tester.startGesture(tester.getCenter(find.byType(SignaturePad)));
    await gesture.moveBy(const Offset(60, 20));
    await gesture.moveBy(const Offset(40, -30));
    await gesture.up();
    await tester.pump();
    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(FilledButton, 'Apply'));
      await Future<void>.delayed(const Duration(milliseconds: 400));
    });
    await tester.pumpAndSettle();
    // Offered for the profile; this time it stays with the document only.
    await tester.tap(_key('quick-keep-no'));
    await tester.pump(const Duration(seconds: 1));
    expect(account.current.signatures, isEmpty);
    // Signing went on by itself once the signature was there.
    final field = (api.lastQuickSign!.toJson()['fields']! as List<Object?>).single! as Map;
    expect(field['image'], isA<String>());
    expect(field['method'], 'draw');
    expect(field.containsKey('imageId'), isFalse);
  });

  testWidgets('says what is missing instead of signing', (tester) async {
    final (api, _, _, _) = await _open(tester);
    await tester.tap(_key('quick-submit'));
    await tester.pump();
    expect(find.text('Place at least one box on the page first.'), findsOneWidget);

    await _place(tester, 'date', const Offset(200, 600));
    await tester.enterText(_key('quick-name'), ' ');
    await tester.tap(_key('quick-submit'));
    await tester.pump();
    expect(find.text('Enter your name.'), findsOneWidget);
    expect(api.lastQuickSign, isNull);
  });

  testWidgets('fits a phone', (tester) async {
    await _open(tester, size: const Size(390, 844));
    expect(_key('quick-panel'), findsNothing, reason: 'the details live in a sheet');
    await _place(tester, 'signature', const Offset(150, 200));
    expect(tester.takeException(), isNull);
    expect(_key('quick-submit'), findsOneWidget);
    expect(find.text('Everything is filled in.'), findsOneWidget);
  });

  testWidgets('text boxes are typed into from the bar above the pages, empty ones stay out', (tester) async {
    final (api, _, _, _) = await _open(tester);
    await _place(tester, 'text', const Offset(200, 500));
    await _place(tester, 'text', const Offset(200, 600));
    // A placed text box starts with the name; clear one, so it is empty.
    await tester.enterText(_key('quick-box-text'), '');
    await tester.pump();
    expect(find.text('1 box is still empty'), findsOneWidget);
    await tester.tap(_key('quick-next'));
    await tester.pump();
    await tester.enterText(_key('quick-box-text'), 'Vienna');
    await tester.pump();
    expect(find.text('Everything is filled in.'), findsOneWidget);

    await tester.tap(_key('quick-submit'));
    await tester.pump(const Duration(seconds: 1));
    final values = <Object?>[for (final field in api.lastQuickSign!.fields) field.value];
    expect(values, unorderedEquals(<Object?>['Ada Lovelace', 'Vienna']));
  });

  testWidgets('leaving without signing deletes the draft made for it', (tester) async {
    final (api, _, _, detail) = await _open(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
    await expectLater(api.get(detail.document.id), throwsA(isA<SigningException>()));
  });
}
