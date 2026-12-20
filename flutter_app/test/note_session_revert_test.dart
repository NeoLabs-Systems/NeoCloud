import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:neocloud/src/notes/note_models.dart';
import 'package:neocloud/src/notes/note_session.dart';
import 'package:neocloud/src/notes/note_store.dart';

class _Store implements NoteStore {
  Note note = Note.fromJson({'id': 'note', 'title': 'Original', 'body': 'A', 'revision': '0'});
  final writes = <NoteChange>[];
  final firstWrite = Completer<void>();
  Completer<void>? gate;

  @override
  Future<Note> update(String id, NoteChange change, {String? revision}) async {
    expect(revision, note.revision);
    writes.add(change);
    if (!firstWrite.isCompleted) firstWrite.complete();
    if (gate != null) await gate!.future;
    note = Note.fromJson({
      'id': id, 'title': change.title ?? note.title, 'body': change.body ?? note.body,
      'revision': writes.length.toString(),
    });
    return note;
  }

  @override
  Future<Note> load(String id) async => note;
  @override
  Future<void> trash(String id) async {}
  @override
  bool get aiAllowed => false;
}

void main() {
  test('undo before autosave writes neither stale body nor stale title', () async {
    final store = _Store();
    final session = NoteSession(store, store.note);
    addTearDown(session.dispose);
    session.edit(body: 'AB', title: 'Temporary');
    session.edit(body: 'A', title: 'Original');
    await session.flush();
    expect(store.writes, isEmpty);
    expect(session.state, NoteSaveState.saved);
    expect(session.hasPending, isFalse);
  });

  test('undo while saving is applied to the newly persisted revision', () async {
    final store = _Store()..gate = Completer<void>();
    final session = NoteSession(store, store.note);
    addTearDown(session.dispose);
    session.edit(body: 'AB', title: 'Temporary');
    final saving = session.flush();
    await store.firstWrite.future;
    session.edit(body: 'A', title: 'Original');
    store.gate!.complete();
    await saving;
    await session.flush();
    expect(store.writes.length, 2);
    expect(store.note.body, 'A');
    expect(store.note.title, 'Original');
    expect(session.state, NoteSaveState.saved);
  });
}
