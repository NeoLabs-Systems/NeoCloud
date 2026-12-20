import 'package:flutter_test/flutter_test.dart';
import 'package:neocloud/src/notes/note_models.dart';
import 'package:neocloud/src/notes/note_session.dart';
import 'package:neocloud/src/notes/note_store.dart';

class _FlakyNotes implements NoteStore {
  bool fail = true;
  Note persisted = Note.fromJson({'id': 'n1', 'revision': '1', 'body': 'before', 'title': 'test'});

  @override
  Future<Note> update(String id, NoteChange change, {String? revision}) async {
    if (fail) throw StateError('offline');
    return persisted = Note.fromJson({'id': id, 'revision': '2', 'body': change.body ?? persisted.body, 'title': 'test'});
  }
  @override
  Future<Note> load(String id) async => persisted;
  @override
  Future<void> trash(String id) async {}
  @override
  bool get aiAllowed => false;
}

void main() {
  test('navigation retains a failed edit until retry succeeds', () async {
    final store = _FlakyNotes();
    final editor = NoteSession(store, store.persisted);
    addTearDown(editor.dispose);
    editor.edit(body: 'my latest draft');
    expect(await editor.flushForNavigation(), isFalse);
    expect(editor.hasPending, isTrue);
    expect(store.persisted.body, 'before');
    store.fail = false;
    expect(await editor.flushForNavigation(), isTrue);
    expect(store.persisted.body, 'my latest draft');
  });
}
