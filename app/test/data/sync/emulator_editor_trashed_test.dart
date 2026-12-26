@Tags(['emulator'])
library;

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import 'pull_engine_test.dart' show Device;

/// Q287 trên Emulator với Rules thật: máy B đưa ghi chú vào thùng rác khi máy A đang soạn; A biết, không mất chữ, khôi phục rồi đồng bộ về B.
class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('hai máy: bị đưa vào thùng rác lúc đang gõ, khôi phục rồi soạn tiếp', () async {
    final u = 'trash${DateTime.now().microsecondsSinceEpoch}';
    final store = EmulatorDocStore(asUid: u);
    await FirestoreRemoteGateway(store: store, uid: u).ensurePersonalWorkspace('Nhà');
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);
    final note = await a.notes.create(const NoteDocument(id: '', title: 'Chung', folderId: '', blocks: [DocBlock(id: 'p', kind: DocBlockKind.paragraph, text: 'cũ')]));
    await a.sync();
    await b.pull.pull();

    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentRoleProvider.overrideWith(_Owner.new),
      currentUserIdProvider.overrideWithValue(u),
      appDatabaseProvider.overrideWithValue(a.db),
      outboxRecorderProvider.overrideWithValue(a.rec),
    ]);
    addTearDown(c.dispose);
    final args = EditorArgs(noteId: note.id);
    c.listen(editorProvider(args), (_, _) {}, fireImmediately: true);
    await c.read(editorProvider(args).future);
    final editor = c.read(editorProvider(args).notifier);
    EditorState state() => c.read(editorProvider(args)).requireValue;

    editor.setText('p', 'A đang gõ');
    await b.actions.trash(note.id);
    await b.sync();
    await a.pull.pull();
    c.read(localWriteTickProvider.notifier).bump();
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(state().fate, NoteFate.trashed);
    await editor.flush();
    expect((await a.db.outbox.counts()).pending, 0, reason: 'không xếp chữ vào ghi chú ở thùng rác');

    await editor.restore();
    await editor.flush();
    expect(state().save, isNot(SaveStatus.conflict));
    final r = await a.sync();
    expect((r.rejected, r.conflicts), (0, 0), reason: '${r.error}');
    await b.pull.pull();
    final onB = (await b.db.notes.byId(note.id))!;
    expect((onB.isTrashed, onB.doc.blocks.single.text), (false, 'A đang gõ'));
  }, skip: emulatorSkipReason);

  test('hai máy: chữ đã xếp hàng nhưng chưa gửi mà ghi chú bị đưa vào thùng rác: không mất chữ', () async {
    final u = 'trashq${DateTime.now().microsecondsSinceEpoch}';
    final store = EmulatorDocStore(asUid: u);
    await FirestoreRemoteGateway(store: store, uid: u).ensurePersonalWorkspace('Nhà');
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);
    final note = await a.notes.create(const NoteDocument(id: '', title: 'Chung', folderId: '', blocks: [DocBlock(id: 'p', kind: DocBlockKind.paragraph, text: 'cũ')]));
    await a.sync();
    await b.pull.pull();
    final doc = (await a.db.notes.byId(note.id))!.doc;
    await a.notes.save(doc.copyWith(blocks: const [DocBlock(id: 'p', kind: DocBlockKind.paragraph, text: 'xếp hàng')]));
    await b.actions.trash(note.id);
    await b.sync();
    final r = await a.sync();
    await a.pull.pull();
    final onA = (await a.db.notes.byId(note.id))!;
    final counts = await a.db.outbox.counts();
    // Hoặc còn nằm chờ người dùng quyết (xung đột), hoặc đã vào ghi chú ở thùng rác và trình soạn báo được: cả hai đều không mất chữ.
    printOnFailure('rejected=${r.rejected} conflicts=${r.conflicts} trashed=${onA.isTrashed} text=${onA.doc.blocks.single.text} counts=$counts');
    expect(onA.doc.blocks.single.text, 'xếp hàng');
    expect(onA.isTrashed || counts.conflict + counts.rejected > 0, isTrue);
  }, skip: emulatorSkipReason);
}
