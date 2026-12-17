import 'dart:io';

import 'package:http/http.dart' as http;

/// A picker receives a display name, never a path or directory component.
String downloadName(String? name) {
  final leaf = name?.split(RegExp(r'[/\\]')).last.trim();
  return leaf == null || leaf.isEmpty || leaf == '.' || leaf == '..'
      ? 'NeoCloud.zip'
      : leaf;
}

/// Pass the authenticated response through as a stream. The caller owns the
/// client and supplies either a desktop file sink or the mobile export picker.
Future<void> streamNativeDownload(
  Uri uri, {
  required Map<String, String> headers,
  required http.Client client,
  required Future<void> Function(Stream<List<int>>) save,
}) async {
  final request = http.Request('GET', uri)..headers.addAll(headers);
  final response = await client.send(request);
  if (response.statusCode != 200) {
    await response.stream.drain<void>();
    throw HttpException('HTTP ${response.statusCode}', uri: uri);
  }
  await save(response.stream);
}
