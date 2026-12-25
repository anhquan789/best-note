@Tags(['emulator'])
library;

import 'package:best_note/data/comments/cloud_comments_repository.dart';
import 'package:best_note/data/comments/comments.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:best_note/data/sync/workspace_hub.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';

/// Q202 với Rules THẬT: hai người thấy bình luận của nhau, người xem bị từ chối và giữ được chữ.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  const w = 'wq202';
  final t0 = DateTime.utc(2026, 5, 1, 9);
  const block = DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'Đoạn một');

  test('chủ và người bình luận thấy lời của nhau; người xem không ghi được', () async {
    final admin = EmulatorDocStore();
    await admin.commit([
      DocWrite.set('workspaces/$w', {'name': 'Nhóm', 'ownerUid': 'q202o', 'plan': 'free', 'kind': 'shared', 'memberCount': 3, 'createdAt': t0}, merge: false),
      for (final e in const {'q202o': 'owner', 'q202c': 'commenter', 'q202v': 'viewer'}.entries) ...[
        DocWrite.set('workspaces/$w/members/${e.key}', {'role': e.value, 'joinedAt': t0}, merge: false),
        DocWrite.set('users/${e.key}/memberships/$w', {'wid': w, 'role': e.value}, merge: false),
      ],
    ]);
    var seq = 0;
    final bases = <String, AppDatabase>{};
    AppDatabase base(String uid) => bases.putIfAbsent(uid, () {
          final d = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_$uid');
          addTearDown(d.close);
          return d;
        });
    CloudCommentsRepository repo(String uid) {
      final view = AppDatabase.view(base(uid), w);
      return CloudCommentsRepository(store: EmulatorDocStore(asUid: uid), wid: w, uid: uid, db: view, outbox: OutboxRecorder(view, now: () => t0, newOpId: () => 'op${++seq}'));
    }

    Future<void> sync(String uid) => WorkspaceSyncHub(base: base(uid), store: EmulatorDocStore(asUid: uid), uid: uid, now: () => t0, jitter: () => 0.5).syncAll();
    CommentThread thread(String uid, String id, String body) => newThread(noteId: 'n1', block: block, threadId: id, commentId: id, authorId: uid, body: body, now: t0)!;

    final o = repo('q202o'), c = repo('q202c'), v = repo('q202v');
    await o.load('n1');
    await o.save(thread('q202o', 'q202-a', 'Xem giúp đoạn này'));
    await sync('q202o');
    final seen = (await c.load('n1')).single;
    await c.save(addReply(seen, commentId: 'q202-b', authorId: 'q202c', body: 'Đã xem', now: t0)!);
    await sync('q202c');
    final back = (await o.load('n1')).single;
    expect(back.comments.map((x) => (x.authorId, x.body)), [('q202o', 'Xem giúp đoạn này'), ('q202c', 'Đã xem')]);
    await o.save(setResolved(back, true, by: 'q202o', now: t0));
    await sync('q202o');
    expect((await c.load('n1')).single.resolved, isTrue);

    await v.load('n1');
    await v.save(thread('q202v', 'q202-v', 'Người xem cố ghi'));
    await sync('q202v');
    final rejected = await AppDatabase.view(base('q202v'), w).outbox.byStatus(OutboxStatus.rejected);
    expect(rejected.single.payload, contains('Người xem cố ghi'));
    expect(await admin.get('workspaces/$w/notes/n1/comments/q202-v'), isNull);
  }, skip: emulatorSkipReason);

  test('gửi lại sau khi mất phản hồi: Rules từ chối lần hai nhưng không báo bị từ chối; chữ dài tối đa (emoji, tiếng Nhật) lên được', () async {
    const ws = 'wq202b', uid = 'q202x';
    final admin = EmulatorDocStore();
    await admin.commit([
      DocWrite.set('workspaces/$ws', {'name': 'Nhóm', 'ownerUid': uid, 'plan': 'free', 'kind': 'shared', 'memberCount': 1, 'createdAt': t0}, merge: false),
      DocWrite.set('workspaces/$ws/members/$uid', {'role': 'owner', 'joinedAt': t0}, merge: false),
    ]);
    final db = AppDatabase(NativeDatabase.memory(), workspaceId: ws);
    addTearDown(db.close);
    var seq = 0;
    final recorder = OutboxRecorder(db, now: () => t0, newOpId: () => 'x${++seq}');
    final repo = CloudCommentsRepository(store: EmulatorDocStore(asUid: uid), wid: ws, uid: uid, db: db, outbox: recorder);
    Future<SyncReport> push() => SyncEngine(db: db, gateway: FirestoreRemoteGateway(store: EmulatorDocStore(asUid: uid), uid: uid, workspaceIdOverride: ws), now: () => t0, jitter: () => 0.5).syncOnce();

    // Cắt theo KÝ TỰ (2000) nên tối đa 4000 đơn vị UTF-16, đúng trần của Rules; trích đoạn 80 ký tự + "…".
    var n = 0;
    for (final text in ['😀' * 3000, '漢' * 3000, 'a' * 3000]) {
      final id = 'big${n++}';
      final long = DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: text);
      final t = newThread(noteId: 'n1', block: long, threadId: id, commentId: id, authorId: uid, body: text, now: t0)!;
      await repo.load('n1');
      await repo.save(t);
    }
    final first = await push();
    expect((first.pushed, first.rejected), (3, 0));
    expect(((await admin.get('workspaces/$ws/notes/n1/comments/big0'))!['body']! as String).length, 4000);

    // Máy chủ đã nhận nhưng máy khách không nhận được trả lời: cùng thao tác "tạo" được gửi lại.
    final sent = (await admin.get('workspaces/$ws/notes/n1/comments/big1'))!;
    await recorder.record(entity: 'comment', entityId: 'big1', kind: OutboxKind.create, payload: {'noteId': 'n1', 'set': {for (final k in ['threadId', 'blockId', 'quote', 'by', 'body']) k: sent[k]}}, baseRevision: -1);
    final again = await push();
    expect((again.pushed, again.rejected), (1, 0));
    expect((await admin.get('workspaces/$ws/notes/n1/comments/big1'))!['at'], sent['at'], reason: 'bản đã lên giữ nguyên');
  }, skip: emulatorSkipReason);

  test('Q206: hai người, người đang mở màn thấy lời mới mà không tải lại; bị đuổi thì ngừng và xóa bản lưu', () async {
    const ws = 'wq206';
    final admin = EmulatorDocStore();
    await admin.commit([
      DocWrite.set('workspaces/$ws', {'name': 'Nhóm', 'ownerUid': 'q206o', 'plan': 'free', 'kind': 'shared', 'memberCount': 2, 'createdAt': t0}, merge: false),
      DocWrite.set('workspaces/$ws/members/q206o', {'role': 'owner', 'joinedAt': t0}, merge: false),
      DocWrite.set('workspaces/$ws/members/q206c', {'role': 'commenter', 'joinedAt': t0}, merge: false),
    ]);
    var seq = 0;
    CloudCommentsRepository repo(String uid) {
      final db = AppDatabase(NativeDatabase.memory(), workspaceId: ws);
      addTearDown(db.close);
      return CloudCommentsRepository(store: EmulatorDocStore(asUid: uid), wid: ws, uid: uid, db: db, outbox: OutboxRecorder(db, now: () => t0, newOpId: () => 'q206-${++seq}'));
    }

    final owner = repo('q206o'), other = repo('q206c');
    final seen = <List<String>>[];
    final errors = <Object>[];
    final sub = owner.watch('n1').listen((t) => seen.add([for (final x in t) ...x.comments.map((c) => c.body)]), onError: errors.add);
    addTearDown(sub.cancel);
    Future<void> until(bool Function() ok) async {
      for (var i = 0; i < 100 && !ok(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      expect(ok(), isTrue);
    }

    await other.load('n1');
    await other.save(newThread(noteId: 'n1', block: block, threadId: 'q206-a', commentId: 'q206-a', authorId: 'q206c', body: 'Mình vừa viết', now: t0)!);
    await SyncEngine(db: other.db, gateway: FirestoreRemoteGateway(store: EmulatorDocStore(asUid: 'q206c'), uid: 'q206c', workspaceIdOverride: ws), now: () => t0, jitter: () => 0.5).syncOnce();
    await until(() => seen.isNotEmpty && seen.last.contains('Mình vừa viết'));
    await admin.commit([const DocWrite.delete('workspaces/$ws/members/q206o')]);
    await until(() => errors.isNotEmpty);
    expect(await owner.db.comments.load('n1'), isEmpty);
  }, skip: emulatorSkipReason);
}
