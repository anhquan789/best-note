@Tags(['emulator'])
library;

import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import 'pull_engine_test.dart' show Device;

/// Q370, Rules thật: máy chủ đã nhận nhưng phản hồi không về, người dùng sửa tiếp. Phần sửa phải lên tới máy chủ.
class _Store extends EmulatorDocStore {
  _Store({super.asUid});
  var loseNext = 0;

  @override
  Future<T> runTransaction<T>(Future<T> Function(DocTxn txn) body) async {
    final out = await super.runTransaction(body);
    if (loseNext > 0) {
      loseNext--;
      throw const DocUnavailable();
    }
    return out;
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('mất phản hồi hai lần (lượt tạo rồi lượt sửa), sửa xen giữa: máy chủ và máy thứ hai có đủ chữ, không xung đột', () async {
    final u = 'lost${DateTime.now().microsecondsSinceEpoch}';
    final store = _Store(asUid: u);
    await FirestoreRemoteGateway(store: store, uid: u).ensurePersonalWorkspace('Nhà');
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);

    Future<void> send() async {
      await a.db.outbox.clearBackoff();
      final r = await a.sync();
      expect((r.conflicts, r.rejected), (0, 0), reason: '${r.error}');
    }

    Future<void> edit(String id, String text) async {
      final d = await a.notes.load(id);
      await a.notes.save(d.copyWith(blocks: [d.blocks.single.copyWith(text: text)]));
    }

    final n = await a.notes.create(const NoteDocument(id: '', title: 'G', blocks: [DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'một')]));
    store.loseNext = 1;
    await send();
    await edit(n.id, 'một hai');
    store.loseNext = 1;
    await send();
    await send();
    await edit(n.id, 'một hai ba');
    store.loseNext = 1;
    await send();
    await edit(n.id, 'một hai ba bốn');
    await send();
    await send();

    expect((await a.db.outbox.counts()).pending, 0);
    await b.pull.pull();
    expect((await b.db.notes.byId(n.id))!.doc.blocks.single.text, 'một hai ba bốn');
    expect((await a.db.notes.byId(n.id))!.doc.blocks.single.text, 'một hai ba bốn');
  }, skip: emulatorSkipReason);
}
