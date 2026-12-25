@Tags(['emulator'])
library;

import 'package:best_note/data/comments/cloud_comments_repository.dart';
import 'package:best_note/data/comments/comments.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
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
}
