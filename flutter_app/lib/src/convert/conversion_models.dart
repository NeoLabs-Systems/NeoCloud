/// File conversion as the server offers it (`/api/convert`, docs/api.md).
library;

/// The kinds of file a format belongs to, in the order the picker shows them.
enum FormatFamily {
  document,
  spreadsheet,
  presentation,
  image,
  audio,
  video;

  static FormatFamily parse(Object? raw) => FormatFamily.values.firstWhere((family) => family.name == raw, orElse: () => FormatFamily.document);
}

/// How much of a file survives a conversion.
enum ConversionFidelity {
  /// Content and look, as far as the target can hold them.
  exact,

  /// Content and structure; the look may change.
  layout,

  /// The text only (e.g. a PDF read for its words).
  text;

  static ConversionFidelity parse(Object? raw) => ConversionFidelity.values.firstWhere((fidelity) => fidelity.name == raw, orElse: () => ConversionFidelity.exact);
}

class ConvertFormat {
  const ConvertFormat({required this.id, required this.label, required this.ext, required this.family});

  factory ConvertFormat.fromJson(Map<String, dynamic> json) =>
      ConvertFormat(id: '${json['id'] ?? ''}', label: '${json['label'] ?? ''}', ext: '${json['ext'] ?? ''}', family: FormatFamily.parse(json['family']));

  final String id;
  final String label;

  /// With its dot, e.g. ".docx".
  final String ext;
  final FormatFamily family;

  /// "DOCX": the short name people know a format by.
  String get shortName => ext.replaceFirst('.', '').toUpperCase();

  @override
  bool operator ==(Object other) => other is ConvertFormat && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// A format a file can become.
class ConvertTarget {
  const ConvertTarget({required this.format, this.fidelity = ConversionFidelity.exact, this.archive = false});

  factory ConvertTarget.fromJson(Map<String, dynamic> json) =>
      ConvertTarget(format: ConvertFormat.fromJson(json), fidelity: ConversionFidelity.parse(json['fidelity']), archive: json['archive'] == true);

  final ConvertFormat format;
  final ConversionFidelity fidelity;

  /// The result is a ZIP of several files, e.g. one picture per page.
  final bool archive;

  /// The target as it holds for all of several files: the worst fidelity,
  /// and a ZIP if any of them gives one.
  ConvertTarget merge(ConvertTarget other) => ConvertTarget(format: format, fidelity: other.fidelity.index > fidelity.index ? other.fidelity : fidelity, archive: archive || other.archive);
}

/// What one file can become.
class FileConversions {
  const FileConversions({this.from, this.targets = const <ConvertTarget>[], this.tooLarge = false});

  factory FileConversions.fromJson(Map<String, dynamic> json) => FileConversions(
    from: json['from'] is Map ? ConvertFormat.fromJson((json['from'] as Map).cast<String, dynamic>()) : null,
    targets: <ConvertTarget>[
      if (json['targets'] is List)
        for (final row in (json['targets'] as List).whereType<Map>()) ConvertTarget.fromJson(row.cast<String, dynamic>()),
    ],
    tooLarge: json['tooLarge'] == true,
  );

  /// Null when the server does not know the file's format.
  final ConvertFormat? from;
  final List<ConvertTarget> targets;
  final bool tooLarge;

  bool get usable => from != null && targets.isNotEmpty && !tooLarge;

  /// Whether this file needs converting to reach [formatId] (it may
  /// already be in that format).
  bool needsConverting(String formatId) => from?.id != formatId;

  /// The targets every one of [files] can reach, first file's order first.
  /// A file already in a format counts as reaching it (it is skipped), as
  /// long as at least one file needs converting.
  static List<ConvertTarget> common(List<FileConversions> files) {
    if (files.isEmpty) return const <ConvertTarget>[];
    final candidates = <String, ConvertTarget>{};
    for (final file in files) {
      for (final target in file.targets) {
        candidates.putIfAbsent(target.format.id, () => target);
      }
    }
    final out = <ConvertTarget>[];
    for (final candidate in candidates.values) {
      ConvertTarget? merged;
      var reachable = true;
      for (final file in files) {
        if (!file.needsConverting(candidate.format.id)) continue;
        final own = file.targets.where((target) => target.format.id == candidate.format.id).firstOrNull;
        if (own == null) {
          reachable = false;
          break;
        }
        merged = merged == null ? own : merged.merge(own);
      }
      if (reachable && merged != null) out.add(merged);
    }
    return out;
  }
}

enum ConversionState {
  queued,
  running,
  done,
  failed,
  cancelled;

  static ConversionState parse(Object? raw) => ConversionState.values.firstWhere((state) => state.name == raw, orElse: () => ConversionState.failed);

  bool get finished => this == done || this == failed || this == cancelled;
}

/// A file being converted on the server.
class ConversionJob {
  const ConversionJob({
    required this.id,
    required this.state,
    required this.sourceId,
    required this.sourceName,
    required this.target,
    this.resultId,
    this.resultName,
    this.resultParentId,
    this.error,
    this.code,
  });

  factory ConversionJob.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> inner(String key) => json[key] is Map ? (json[key] as Map).cast<String, dynamic>() : const <String, dynamic>{};
    final source = inner('source');
    final result = inner('result');
    return ConversionJob(
      id: '${json['id'] ?? ''}',
      state: ConversionState.parse(json['state']),
      sourceId: '${source['id'] ?? ''}',
      sourceName: '${source['name'] ?? ''}',
      target: ConvertFormat.fromJson(inner('target')),
      resultId: result['id'] as String?,
      resultName: result['name'] as String?,
      resultParentId: result['parentId'] as String?,
      error: json['error'] as String?,
      code: json['code'] as String?,
    );
  }

  final String id;
  final ConversionState state;
  final String sourceId;
  final String sourceName;
  final ConvertFormat target;
  final String? resultId;
  final String? resultName;
  final String? resultParentId;

  /// Worded for people by the server.
  final String? error;
  final String? code;
}

/// File extensions the server can convert from, so the menu offers
/// "Convert" only where it can lead somewhere.
const Set<String> convertibleExtensions = <String>{
  'pdf', 'docx', 'doc', 'odt', 'rtf', 'txt', 'text', 'md', 'markdown', 'html', 'htm', 'xhtml', 'epub', //
  'xlsx', 'xls', 'ods', 'csv', 'tsv', 'pptx', 'ppt', 'odp', //
  'jpg', 'jpeg', 'png', 'webp', 'gif', 'bmp', 'tif', 'tiff', 'heic', 'heif', 'avif', 'svg', //
  'mp3', 'm4a', 'aac', 'wav', 'flac', 'ogg', 'oga', 'opus', 'mp4', 'm4v', 'webm', 'mkv', 'mov', 'avi',
};

bool isConvertibleName(String name) {
  final dot = name.lastIndexOf('.');
  return dot >= 0 && convertibleExtensions.contains(name.substring(dot + 1).toLowerCase());
}
