import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/note_attachment.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/rejected_resolver.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Q400: bỏ (hay giữ riêng) một lần SỬA ghi chú bị từ chối không được làm mất thứ chỉ có trên máy (tệp đính kèm, dấu ghim), không được
/// làm ghi chú biến mất lúc mất mạng, và phần đã bỏ không được gửi lại khi người dùng sửa tiếp trước lượt kéo.
void main() {
  late InMemoryDocStore store;
  late AppDatabase db;
  late DriftNoteDocumentsRepository notes;
  late RejectedResolver resolver;
  late List<String> removed;
  var seq = 0;
  const id = 'n';
  NoteDocument doc(String title, String text) => NoteDocument(id: id, title: title, blocks: [DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: text)]);

  Future<void> push() => SyncEngine(db: db, gateway: FirestoreRemoteGateway(store: store, uid: 'u1'), now: () => t0, jitter: () => 0.5).syncOnce();
  Future<void> sync() async {
    await push();
    await PullEngine(db: db, store: store, uid: 'u1').pull();
  }

  Future<Map<String, Object?>?> server() => store.get('workspaces/p_u1/notes/$id');

  setUp(() async {
    store = InMemoryDocStore();
    await FirestoreRemoteGateway(store: store, uid: 'u1').ensurePersonalWorkspace('Nhà');
    db = memoryDb();
    removed = [];
    OutboxRecorder rec() => OutboxRecorder(db, now: () => t0, newOpId: () => 'op${seq++}');
    notes = DriftNoteDocumentsRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'x', outbox: rec());
    resolver = RejectedResolver(db, recorder: rec(), now: () => t0, newId: () => 'moi', removeFiles: (paths) async => removed.addAll(paths));
    await notes.create(doc('Gốc', 'chữ gốc'));
    await sync();
    await db.notes.setPinned(id, true);
    await db.attachments.insert(NoteAttachment(id: 'a1', noteId: id, name: 'a.pdf', sizeBytes: 10, addedBy: 'u1', addedAt: t0, localPath: '/data/a.pdf'));
  });

  /// Sửa ghi chú hai lần rồi máy chủ từ chối.
  Future<String> rejectedEdit({String reason = 'permission_denied'}) async {
    await notes.save((await notes.load(id)).copyWith(title: 'Sửa bị từ chối', blocks: [const DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'chữ bị từ chối')]));
    final first = (await db.outbox.byStatus(OutboxStatus.pending)).first.opId;
    await db.outbox.markRejected(first, reason: reason);
    await notes.save((await notes.load(id)).copyWith(title: 'Sửa lần hai'));
    return first;
  }

  Future<void> expectOriginalHere({required bool files}) async {
    final n = (await db.notes.byId(id))!;
    expect((n.doc.title, n.doc.blocks.single.text, n.pinned), ('Gốc', 'chữ gốc', true));
    if (files) expect((await db.attachments.forNote(id)).single.id, 'a1');
    expect(removed, isEmpty);
  }

  test('bỏ lúc mất mạng: ghi chú còn nguyên nội dung cũ, dấu ghim, tệp', () async {
    await resolver.discard(await rejectedEdit());

    await expectOriginalHere(files: true);
  });

  test('bỏ rồi sửa tiếp trước khi kéo: phần đã bỏ không được gửi lại', () async {
    await resolver.discard(await rejectedEdit());
    await notes.save((await notes.load(id)).copyWith(title: 'Sửa sau khi bỏ'));
    await sync();

    final d = (await server())!;
    expect(d['title'], 'Sửa sau khi bỏ');
    expect('${d['blocks']}', isNot(contains('bị từ chối')));
  });

  test('bỏ rồi đồng bộ: nội dung máy chủ (kể cả sửa đổi của máy khác) về, ghim và tệp còn', () async {
    final opId = await rejectedEdit();
    await store.seed([DocWrite.set('workspaces/p_u1/notes/$id', {'title': 'Máy khác sửa', 'revision': 2, 'updatedAt': t0})]);
    await resolver.discard(opId);
    await sync();

    final n = (await db.notes.byId(id))!;
    expect((n.doc.title, n.pinned), ('Máy khác sửa', true));
    expect((await db.attachments.forNote(id)).single.id, 'a1');
  });

  for (final reason in ['note_purged', 'note_not_found']) {
    test('bản máy chủ không còn ($reason): bỏ thì gỡ ghi chú cùng tệp như cũ', () async {
      await resolver.discard(await rejectedEdit(reason: reason));

      expect(await db.notes.byId(id), isNull);
      expect(removed, ['/data/a.pdf']);
    });
  }

  test('giữ bản của tôi: ghi chú mới có chữ của tôi, tệp và ghim; ghi chú cũ còn ở máy với nội dung cũ', () async {
    expect(await resolver.keepAsNewNote(await rejectedEdit()), 'moi');

    await expectOriginalHere(files: false);
    final kept = (await db.notes.byId('moi'))!;
    expect((kept.doc.title, kept.doc.blocks.single.text, kept.pinned), ('Sửa lần hai', 'chữ bị từ chối', true));
    expect((await db.attachments.forNote('moi')).single.id, 'a1');
  });

  test('lưu vào không gian cá nhân: ghi chú của nhóm còn ở máy với nội dung cũ, dấu ghim', () async {
    final personal = memoryDb();
    final keeper = RejectedResolver(db, recorder: OutboxRecorder(db, now: () => t0, newOpId: () => 'op${seq++}'), now: () => t0, newId: () => 'moi', personal: personal, personalRecorder: OutboxRecorder(personal, now: () => t0, newOpId: () => 'p${seq++}'));

    expect(await keeper.keepAsPersonalNote(await rejectedEdit()), 'moi');

    await expectOriginalHere(files: false);
    expect(((await personal.notes.byId('moi'))!.doc.title, (await personal.notes.byId('moi'))!.pinned), ('Sửa lần hai', true));
  });
}
