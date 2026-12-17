import 'package:flutter_test/flutter_test.dart';
import 'package:neocloud/src/notes/note_frontmatter.dart';

void main() {
  for (final raw in ['[', '[project']) {
    test('an unclosed inline tag list preserves its text: $raw', () {
      final parsed = parseNoteText(
        '---\ntags: $raw\ntitle: External\n---\nBody',
      );
      expect(parsed.properties.tags, [raw]);
      expect(parsed.body, 'Body');
      expect(parsed.extra, ['title: External']);
      final written = serializeNoteText(
        parsed.properties,
        parsed.extra,
        parsed.body,
      );
      expect(parseNoteText(written).properties.tags, [raw]);
    });
  }
}
