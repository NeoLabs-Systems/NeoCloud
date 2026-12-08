import 'package:flutter_test/flutter_test.dart';
import 'package:neocloud/src/convert/conversion_models.dart';

ConvertTarget target(String id, FormatFamily family, {ConversionFidelity fidelity = ConversionFidelity.exact, bool archive = false}) =>
    ConvertTarget(format: ConvertFormat(id: id, label: id, ext: '.$id', family: family), fidelity: fidelity, archive: archive);

void main() {
  test('reads what a file can become', () {
    final found = FileConversions.fromJson(<String, dynamic>{
      'from': <String, dynamic>{'id': 'docx', 'label': 'Word document', 'ext': '.docx', 'family': 'document'},
      'targets': <Object?>[
        <String, dynamic>{'id': 'pdf', 'label': 'PDF', 'ext': '.pdf', 'family': 'document', 'fidelity': 'layout'},
        <String, dynamic>{'id': 'png', 'label': 'PNG', 'ext': '.png', 'family': 'image', 'fidelity': 'layout', 'archive': true},
      ],
      'tooLarge': false,
    });
    expect(found.usable, isTrue);
    expect(found.from!.shortName, 'DOCX');
    expect(found.targets.last.archive, isTrue);
    expect(found.targets.first.fidelity, ConversionFidelity.layout);
    expect(FileConversions.fromJson(const <String, dynamic>{'from': null, 'targets': <Object?>[]}).usable, isFalse);
  });

  test('several files share only the targets all of them reach, at the worst fidelity', () {
    final a = FileConversions(targets: <ConvertTarget>[target('pdf', FormatFamily.document), target('txt', FormatFamily.document)]);
    final b = FileConversions(targets: <ConvertTarget>[
      target('pdf', FormatFamily.document, fidelity: ConversionFidelity.layout),
      target('png', FormatFamily.image),
    ]);
    final common = FileConversions.common(<FileConversions>[a, b]);
    expect(common.map((t) => t.format.id), <String>['pdf']);
    expect(common.single.fidelity, ConversionFidelity.layout);
  });

  test('a file already in the target format is skipped, not a reason to hide it', () {
    const pdf = ConvertFormat(id: 'pdf', label: 'PDF', ext: '.pdf', family: FormatFamily.document);
    const md = ConvertFormat(id: 'md', label: 'Markdown', ext: '.md', family: FormatFamily.document);
    final fromPdf = FileConversions(from: pdf, targets: <ConvertTarget>[target('txt', FormatFamily.document, fidelity: ConversionFidelity.text)]);
    final fromMd = FileConversions(from: md, targets: <ConvertTarget>[target('pdf', FormatFamily.document), target('txt', FormatFamily.document)]);
    final common = FileConversions.common(<FileConversions>[fromPdf, fromMd]);
    expect(common.map((t) => t.format.id), containsAll(<String>['pdf', 'txt']));
    expect(common.firstWhere((t) => t.format.id == 'txt').fidelity, ConversionFidelity.text);
    expect(fromPdf.needsConverting('pdf'), isFalse);
    // Every file already a PDF: nothing to offer.
    expect(FileConversions.common(<FileConversions>[fromPdf]).map((t) => t.format.id), <String>['txt']);
  });

  test('reads jobs', () {
    final job = ConversionJob.fromJson(<String, dynamic>{
      'id': 'j1',
      'state': 'done',
      'source': <String, dynamic>{'id': 'n1', 'name': 'Notes.md'},
      'target': <String, dynamic>{'id': 'pdf', 'label': 'PDF document', 'ext': '.pdf', 'family': 'document'},
      'result': <String, dynamic>{'id': 'n2', 'name': 'Notes.pdf', 'size': 1200, 'parentId': 'root'},
    });
    expect(job.state.finished, isTrue);
    expect(job.resultName, 'Notes.pdf');
    expect(ConversionState.parse('running').finished, isFalse);
  });

  test('offers converting only for known formats', () {
    expect(isConvertibleName('Report.DOCX'), isTrue);
    expect(isConvertibleName('clip.mov'), isTrue);
    expect(isConvertibleName('archive.zip'), isFalse);
    expect(isConvertibleName('Makefile'), isFalse);
  });
}
