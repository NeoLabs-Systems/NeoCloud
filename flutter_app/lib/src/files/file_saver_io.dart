import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:file_saver/file_saver.dart';
import 'package:http/http.dart' as http;

import 'native_download.dart';

/// On phones a document picker returns a document URI, not a writable path.
/// Stage the response on disk and export it with the platform picker. On
/// desktop select the path first and stream directly into the selected file.
/// Returns false if the user cancels without saving.
Future<bool> startDownload(
  Uri uri, {
  String? fileName,
  Map<String, String> headers = const <String, String>{},
}) async {
  final name = downloadName(fileName);
  final client = http.Client();
  try {
    if (Platform.isAndroid || Platform.isIOS) {
      return await streamNativeDownload(
        uri,
        headers: headers,
        client: client,
        save: (stream) async {
          final saved = await FileSaver.instance.saveAsStream(
            name: name,
            includeExtension: false,
            stream: stream,
            mimeType: MimeType.other,
          );
          return saved != null;
        },
      );
    }
    final target = await FilePicker.platform.saveFile(fileName: name);
    if (target == null) return false;
    await streamNativeDownload(
      uri,
      headers: headers,
      client: client,
      save: (stream) => stream.pipe(File(target).openWrite()),
    );
    return true;
  } finally {
    client.close();
  }
}

/// Asks where to save bytes the app already holds (an account export); the
/// system's save dialog writes them.
Future<void> saveBytes(
  Uint8List bytes,
  String fileName, {
  String mime = 'application/octet-stream',
}) async {
  await FilePicker.platform.saveFile(fileName: fileName, bytes: bytes);
}
