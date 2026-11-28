part of 'backend_client.dart';

/// The shared account routes (export, deletion, email change, sessions; see
/// docs/api.md) over this client. A wrong password or code is a 401 about the
/// entry, not about the session, so it never signs the app out.
class BackendAccountTransport implements NeoAccountTransport {
  const BackendAccountTransport(this._client);

  final BackendClient _client;

  @override
  Future<Map<String, dynamic>> json(String method, String path, {Map<String, dynamic>? body}) async {
    final answer = await _client._request(method, path, json: body ?? (method == 'GET' ? null : const <String, Object?>{}), expireOn401: false);
    return answer is Map ? answer.cast<String, dynamic>() : <String, dynamic>{};
  }

  @override
  Future<NeoDownload> download(String method, String path, {Map<String, dynamic>? body}) async {
    final HttpResponseData response;
    try {
      response = await _client._http.send(
        method,
        _client.uri(path),
        headers: <String, String>{..._client._authHeaders, 'Content-Type': 'application/json'},
        body: jsonEncode(body ?? const <String, Object?>{}),
      );
    } catch (_) {
      throw const ApiException(0, '', code: 'NETWORK');
    }
    if (response.statusCode != 200) {
      Map<dynamic, dynamic> error = const <String, dynamic>{};
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map) error = decoded;
      } catch (_) {
        // Not JSON.
      }
      throw BackendClient._apiError(response, error);
    }
    return NeoDownload(
      bytes: response.bodyBytes,
      filename: NeoDownload.filenameFrom(response.headers['content-disposition'], 'neocloud-account.json'),
      mimeType: response.headers['content-type']?.split(';').first ?? 'application/json',
    );
  }
}
