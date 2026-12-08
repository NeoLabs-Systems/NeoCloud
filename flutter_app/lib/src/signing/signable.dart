/// What kind of file can become a signing document.
enum SignableKind {
  /// Used as it is.
  pdf,

  /// Becomes an A4 page.
  image,

  /// A text document, spreadsheet or presentation the server converts to
  /// PDF first (see `SigningCapabilities.office`).
  document,

  none;

  bool get isSignable => this != none;
}

const Set<String> _imageExtensions = <String>{'png', 'jpg', 'jpeg', 'webp', 'gif', 'bmp', 'tif', 'tiff', 'avif', 'heic', 'heif'};

/// Documents the server can turn into PDF: office files and plain formats.
/// Sound and video are not documents.
const Set<String> _documentExtensions = <String>{
  'doc', 'docx', 'odt', 'rtf', 'txt', 'text', 'md', 'markdown', 'html', 'htm', 'xhtml', 'epub', //
  'xls', 'xlsx', 'ods', 'csv', 'tsv', //
  'ppt', 'pptx', 'odp',
};

const List<String> _documentTypes = <String>[
  'officedocument', 'msword', 'ms-excel', 'ms-powerpoint', 'opendocument', 'rtf', //
  'text/plain', 'text/markdown', 'text/html', 'application/xhtml', 'text/csv', 'text/tab-separated-values', 'application/epub',
];

SignableKind signableKindOf(String name, String? mime) {
  final type = (mime ?? '').toLowerCase();
  final dot = name.lastIndexOf('.');
  final extension = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  if (type == 'application/pdf' || extension == 'pdf') return SignableKind.pdf;
  if (type.startsWith('image/') && !type.contains('svg') || _imageExtensions.contains(extension)) return SignableKind.image;
  if (_documentExtensions.contains(extension) || _documentTypes.any(type.contains)) return SignableKind.document;
  return SignableKind.none;
}
