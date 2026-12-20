import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:neocloud/src/files/native_download.dart';

class _Client extends http.BaseClient {
  _Client(this.response);
  final http.StreamedResponse response;
  late http.BaseRequest request;
  @override
  Future<http.StreamedResponse> send(http.BaseRequest value) async {
    request = value;
    return response;
  }
}

void main() {
  test(
    'authenticated mobile downloads hand the saver a live byte stream',
    () async {
      final chunks = StreamController<List<int>>();
      final client = _Client(http.StreamedResponse(chunks.stream, 200));
      final ready = Completer<void>();
      final saved = <int>[];
      final result = streamNativeDownload(
        Uri.parse('https://cloud.example.test/archive'),
        headers: {'Authorization': 'test-device'},
        client: client,
        save: (stream) async {
          ready.complete();
          await stream.forEach(saved.addAll);
        },
      );
      // The destination is entered before the body is complete.
      await ready.future;
      chunks.add([1, 2]);
      chunks.add([3]);
      await chunks.close();
      await result;
      expect(client.request.headers['Authorization'], 'test-device');
      expect(saved, [1, 2, 3]);
    },
  );

  test('cancelling the save is returned to the caller', () async {
    final client = _Client(http.StreamedResponse(Stream.value([1]), 200));
    final saved = await streamNativeDownload(
      Uri.parse('https://cloud.example.test/file'),
      headers: {},
      client: client,
      save: (stream) async {
        await stream.drain<void>();
        return false;
      },
    );
    expect(saved, isFalse);
  });

  test('an HTTP failure never saves an error page', () async {
    final client = _Client(http.StreamedResponse(Stream.value([1]), 404));
    var opened = false;
    await expectLater(
      streamNativeDownload(
        Uri.parse('https://cloud.example.test/file'),
        headers: {},
        client: client,
        save: (_) async {
          opened = true;
        },
      ),
      throwsA(isA<HttpException>()),
    );
    expect(opened, isFalse);
  });

  test(
    'the native dialog receives only a filename including its extension',
    () {
      expect(downloadName(r'folder\report.pdf'), 'report.pdf');
      expect(downloadName('other/report.pdf'), 'report.pdf');
      expect(downloadName('..'), 'NeoCloud.zip');
      expect(downloadName(null), 'NeoCloud.zip');
    },
  );
}
