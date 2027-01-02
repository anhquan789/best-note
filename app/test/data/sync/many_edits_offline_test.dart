import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Gõ ghi chú lâu khi mất mạng: mỗi lần tự lưu tăng revision một, và các lần lưu gộp vào một thao tác gửi. Rules chỉ nhận tối đa 100 lần tăng trong một
/// lần ghi (`casMeta`), nên không được gộp quá số đó, nếu không cả ghi chú bị máy chủ từ chối.
void main() {
  late AppDatabase db;
  late OutboxRecorder rec;
  var seq = 0;

  setUp(() {
    db = memoryDb();
    rec = OutboxRecorder(db, now: () => t0, newOpId: () => 'op${seq++}');
  });

  DriftNoteDocumentsRepository notes() => DriftNoteDocumentsRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'n', outbox: rec);
  Future<NoteDocument> type(NoteDocument d, int times) async {
    for (var i = 1; i <= times; i++) {
      d = await notes().save(d.copyWith(title: 'Lần $i'));
    }
    return d;
  }

  Future<List<OutboxOp>> pending() => db.outbox.byStatus(OutboxStatus.pending);

  test('250 lần tự lưu: chia thành nhiều thao tác, mỗi thao tác không quá 100 lần tăng, nối nhau đúng revision', () async {
    final d = await type(await notes().create(const NoteDocument(id: 'n', title: 'Mới', blocks: [])), 250);
    final ops = await pending();
    expect([for (final o in ops) (o.kind, o.bumps)], [(OutboxKind.create, 100), (OutboxKind.update, 100), (OutboxKind.update, 51)]);
    var rev = 0;
    for (final o in ops) {
      expect(o.baseRevision, rev);
      rev += o.bumps;
    }
    expect(rev, d.revision);

    final store = InMemoryDocStore();
    final gateway = FirestoreRemoteGateway(store: store, uid: 'u1');
    await gateway.ensurePersonalWorkspace('Nhà');
    await SyncEngine(db: db, gateway: gateway, now: () => t0, jitter: () => 0.5).syncOnce();
    expect((await db.outbox.counts()).total, 0);
    final doc = (await store.get('workspaces/p_u1/notes/n'))!;
    expect([doc['title'], doc['revision']], ['Lần 250', d.revision]);
  });

  test('đúng 100 lần vẫn nằm trong một thao tác', () async {
    await type(await notes().create(const NoteDocument(id: 'n', title: 'Mới', blocks: [])), 99);
    expect((await pending()).single.bumps, 100);
  });

  test('bị từ chối vì quá lớn rồi sửa tiếp hơn 100 lần: gửi lại được, tổng số lần tăng còn đúng', () async {
    var d = await notes().create(const NoteDocument(id: 'n', title: 'Mới', blocks: []));
    await db.outbox.markRejected((await pending()).single.opId, reason: 'note_too_large');
    for (var i = 1; i <= 230; i++) {
      d = await type(d, 1);
      // Vẫn quá lớn cho tới lần cuối.
      if (i < 230) await db.outbox.markRejected((await pending()).first.opId, reason: 'note_too_large');
    }
    final ops = await pending();
    expect(ops.every((o) => o.bumps <= 100), isTrue, reason: '${[for (final o in ops) o.bumps]}');
    expect(ops.map((o) => o.opId).toSet(), hasLength(ops.length));
    var rev = 0;
    for (final o in ops) {
      expect(o.baseRevision < 0 ? 0 : o.baseRevision, rev);
      rev += o.bumps;
    }
    expect(rev, d.revision);
    expect(ops.first.payload, contains('Lần 1'));
  });
}
