import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_attachments_repository.dart';
import 'package:best_note/data/drift/drift_members_repository.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Q193: tên hồ sơ (`member`) và tệp đính kèm (`attachment`) chưa có đường lên máy chủ: không xếp hàng, dọn thao tác cũ còn kẹt.
void main() {
  late AppDatabase db;
  late FirestoreRemoteGateway gateway;
  var seq = 0;

  setUp(() async {
    db = memoryDb();
    gateway = FirestoreRemoteGateway(store: InMemoryDocStore(), uid: 'u1');
    await gateway.ensurePersonalWorkspace('Nhà');
    await db.notes.insert(note('n1'));
  });

  OutboxRecorder recorder({void Function()? onRecorded}) => OutboxRecorder(db, now: () => t0, newOpId: () => 'op${seq++}', onRecorded: onRecorded);
  Future<SyncReport> sync() => SyncEngine(db: db, gateway: gateway, now: () => t0, jitter: () => 0.5).syncOnce();

  Future<void> expectAllSynced() async {
    final report = await sync();
    expect((report.rejected, report.failed), (0, 0));
    final c = await db.outbox.counts();
    expect((c.pending, c.rejected, c.conflict), (0, 0, 0));
  }

  test('đổi tên và thêm/xóa tệp: không xếp hàng, đã đồng bộ, dữ liệu trên máy còn nguyên', () async {
    var notified = 0;
    final rec = recorder(onRecorded: () => notified++);
    final members = DriftMembersRepository(db, outbox: rec, ensureMe: const Member(id: 'u1', name: '', initial: '?', colorIndex: 0, role: WorkspaceRole.owner));
    await members.load();
    await members.setDisplayName('u1', 'Lan Anh');
    var n = 0;
    final files = DriftAttachmentsRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'att-${++n}', outbox: rec);
    final kept = await files.add('n1', name: 'bao-gia.pdf', sizeBytes: 100);
    final removed = await files.add('n1', name: 'tam.png', sizeBytes: 10);
    await files.remove(removed.id);

    expect(await db.outbox.byStatus(OutboxStatus.pending), isEmpty);
    expect(notified, greaterThan(0), reason: 'giao diện vẫn được báo có ghi cục bộ');
    await expectAllSynced();
    expect((await members.load()).single.name, 'Lan Anh');
    expect([for (final a in await files.list('n1')) a.id], [kept.id]);
  });

  test('thao tác cũ còn kẹt được dọn, loại khác giữ nguyên và vẫn gửi', () async {
    var i = 0;
    Future<void> add(String entity, String id, {bool rejected = false}) async {
      final opId = 'cu${i++}';
      await db.outbox.enqueue(OutboxOp(opId: opId, entity: entity, entityId: id, kind: OutboxKind.create, payload: '{"name":"x","colorIndex":0}', baseRevision: -1, createdAt: t0));
      if (rejected) await db.outbox.markRejected(opId, reason: 'unsupported_entity:$entity');
    }

    await add('member', 'u1', rejected: true);
    await add('attachment', 'a1', rejected: true);
    await add('attachment', 'a2');
    await add('folder', 'f1');
    await add('lạ', 'z', rejected: true);

    final report = await sync();
    expect(report.pushed, 1, reason: 'thư mục vẫn được gửi');
    expect([for (final o in await db.outbox.byStatus(OutboxStatus.rejected)) o.entity], ['lạ']);
    expect(await db.outbox.byStatus(OutboxStatus.pending), isEmpty);
  });
}
