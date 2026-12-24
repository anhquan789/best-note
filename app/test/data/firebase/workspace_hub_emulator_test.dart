@Tags(['emulator'])
library;

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:best_note/data/sync/workspace_hub.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';

/// Q181: hub nhiều không gian chạy với Rules THẬT (mỗi người dùng một thẻ đăng nhập): người đọc/ghi đúng quyền, bị đuổi thì xóa dữ liệu máy.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final skip = emulatorSkipReason;
  final t0 = DateTime.utc(2026, 5, 1, 9);
  const w = 'wq181';

  test('hành trình: chủ ghi → biên tập kéo và ghi → người xem kéo, ghi bị từ chối → bị đuổi thì dữ liệu máy biến mất', () async {
    final admin = EmulatorDocStore();
    Future<void> seed(Map<String, String> roles) async {
      await admin.commit([
        DocWrite.set('workspaces/$w', {'name': 'Nhóm', 'ownerUid': 'o1', 'plan': 'free', 'kind': 'shared', 'memberCount': roles.length, 'createdAt': t0}, merge: false),
        for (final e in roles.entries) ...[
          DocWrite.set('workspaces/$w/members/${e.key}', {'role': e.value, 'joinedAt': t0}, merge: false),
          DocWrite.set('users/${e.key}/memberships/$w', {'wid': w, 'role': e.value}, merge: false),
        ],
      ]);
    }

    await seed({'o1': 'owner', 'e1': 'editor', 'v1': 'viewer'});
    var seq = 0;
    final dbs = <String, AppDatabase>{};
    AppDatabase dbOf(String uid) => dbs.putIfAbsent(uid, () {
          final d = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_$uid');
          addTearDown(d.close);
          return d;
        });
    WorkspaceSyncHub hub(String uid) => WorkspaceSyncHub(base: dbOf(uid), store: EmulatorDocStore(asUid: uid), uid: uid, now: () => t0, jitter: () => 0.5);
    Future<void> write(String uid, String id, String title) async {
      final view = AppDatabase.view(dbOf(uid), w);
      final doc = NoteDocument(id: id, title: title, folderId: '', revision: 1, blocks: const []);
      await view.notes.insert(NoteRecord(doc: doc, updatedAt: t0, pinned: false, colorIndex: 0, icon: '', authorId: uid, tagIds: const []));
      await OutboxRecorder(view, now: () => t0, newOpId: () => 'op${++seq}').record(entity: 'note', entityId: id, kind: OutboxKind.create, payload: documentPayload(doc), baseRevision: 0);
    }

    Future<List<String>> titles(String uid) async => [for (final n in await AppDatabase.view(dbOf(uid), w).notes.listActive()) n.doc.title]..sort();

    await write('o1', 'n-o', 'Của chủ');
    expect((await hub('o1').syncAll()).synced, [w]);

    expect((await hub('e1').syncAll()).synced, [w]);
    expect(await titles('e1'), ['Của chủ']);
    await write('e1', 'n-e', 'Của biên tập');
    await hub('e1').syncAll();

    await write('v1', 'n-v', 'Người xem cố ghi');
    final rv = await hub('v1').syncAll();
    expect(rv.synced, [w]);
    expect(await titles('v1'), containsAll(['Của chủ', 'Của biên tập']));
    final rejected = await AppDatabase.view(dbOf('v1'), w).outbox.byStatus(OutboxStatus.rejected);
    expect(rejected.map((o) => o.entityId), ['n-v'], reason: 'Rules từ chối ghi của người xem');
    expect(await admin.get('workspaces/$w/notes/n-v'), isNull);

    await admin.commit([DocWrite.delete('workspaces/$w/members/e1'), DocWrite.delete('users/e1/memberships/$w')]);
    final re = await hub('e1').syncAll();
    expect(re.purged, [w]);
    expect(await titles('e1'), isEmpty);
    expect(await titles('o1'), containsAll(['Của chủ']), reason: 'máy người khác không bị ảnh hưởng');
  }, skip: skip);
}
