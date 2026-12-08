part of 'backend_client.dart';

/// File conversion (docs/api.md, "File conversion").
extension BackendConvertCalls on BackendClient {
  /// What the file [nodeId] can become.
  Future<FileConversions> conversionsFor(String nodeId) async =>
      FileConversions.fromJson(_map(await _request('GET', '/api/convert/files/${Uri.encodeComponent(nodeId)}')));

  /// Starts converting [nodeIds] to [targetId]; the results are saved next
  /// to the files (shared files: in the account's own top folder).
  Future<List<ConversionJob>> startConversions(List<String> nodeIds, String targetId) async {
    final body = _map(await _request('POST', '/api/convert/jobs', json: <String, Object?>{'nodeIds': nodeIds, 'target': targetId}));
    return <ConversionJob>[
      if (body['jobs'] is List)
        for (final row in (body['jobs'] as List).whereType<Map>()) ConversionJob.fromJson(row.cast<String, dynamic>()),
    ];
  }

  Future<ConversionJob> conversionJob(String id) async =>
      ConversionJob.fromJson(_map(await _request('GET', '/api/convert/jobs/${Uri.encodeComponent(id)}')));

  Future<void> cancelConversion(String id) => _request('DELETE', '/api/convert/jobs/${Uri.encodeComponent(id)}');
}
