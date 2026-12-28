@Tags(['emulator'])
library;

import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import '../db/db_helper.dart';
import 'pull_engine_test.dart' show Device;

/// Rules thật từ chối một lần ghi tăng revision quá 100: ghi chú gõ lâu khi mất mạng vẫn phải lên được.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('ghi chú tự lưu 250 lần khi mất mạng lên được máy chủ qua Rules thật', () async {
    final u = 'many${DateTime.now().microsecondsSinceEpoch}';
    final store = EmulatorDocStore(asUid: u);
    await FirestoreRemoteGateway(store: store, uid: u).ensurePersonalWorkspace('Nhà');
    final a = Device('A', store, uid: u);
    var seq = 0;
    final notes = DriftNoteDocumentsRepository(a.db, now: () => t0, actorId: () => u, newId: () => '$u-n', outbox: OutboxRecorder(a.db, now: () => t0, newOpId: () => '$u-${seq++}'));
    var d = await notes.create(NoteDocument(id: '$u-n', title: 'Mới', blocks: const []));
    for (var i = 1; i <= 250; i++) {
      d = await notes.save(d.copyWith(title: 'Lần $i'));
    }
    final r = await a.sync();
    expect((r.conflicts, r.rejected), (0, 0), reason: '${r.error}');
    expect((await a.db.outbox.counts()).total, 0, reason: '${r.error}');
    final doc = (await store.get('workspaces/p_$u/notes/$u-n'))!;
    expect([doc['title'], doc['revision']], ['Lần 250', d.revision]);
  }, skip: emulatorSkipReason);
}
