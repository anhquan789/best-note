import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/rejected_resolver.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

DocBlock b(String id, String text) => DocBlock(id: id, kind: DocBlockKind.paragraph, text: text);

/// SCR-EDIT-READONLY: tìm thay đổi bị từ chối của ĐÚNG ghi chú đang mở (để hiện thẻ "bị hạ quyền lúc ngoại tuyến").
void main() {
  var seq = 0;
  late AppDatabase db;
  late OutboxRecorder rec;
  late FakeRemoteGateway g;
  late DriftNoteDocumentsRepository notes;
  late SyncEngine engine;
  late ProviderContainer c;

  setUp(() async {
    seq = 0;
    db = memoryDb();
    rec = OutboxRecorder(db, now: () => t0, newOpId: () => 'op-${seq++}');
    g = FakeRemoteGateway();
    notes = DriftNoteDocumentsRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'auto', outbox: rec);
    engine = SyncEngine(db: db, gateway: g, now: () => DateTime.utc(2026, 11, 20, 8), jitter: () => 1);
    await notes.create(NoteDocument(id: 'n1', title: 'Menu', blocks: [b('a', 'Khoảng 24 người.')]));
    await notes.create(NoteDocument(id: 'n2', title: 'Ghi chú khác', blocks: [b('a', 'x')]));
    await engine.syncOnce();
    c = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWithValue(db),
      rejectedResolverProvider.overrideWithValue(RejectedResolver(db, recorder: rec, now: () => DateTime.utc(2026, 11, 20, 8), newId: () => 'new')),
      syncStatusProvider.overrideWith((ref) => Stream.value(const SyncStatus(mode: SyncMode.synced))),
    ]);
    addTearDown(c.dispose);
  });

  Future<void> reject(String id, String extra) async {
    g.revokeAccess('note', id);
    final cur = await notes.load(id);
    await notes.save(cur.copyWith(blocks: [...cur.blocks, b('z', extra)]));
    await engine.syncOnce();
  }

  test('ghi chú có thao tác bị từ chối: trả về thay đổi kèm nội dung đã nhập', () async {
    await reject('n1', 'Thêm món chay cho 3 người');
    final r = await c.read(noteRejectedProvider('n1').future);
    expect(r, isNotNull);
    expect(r!.lines, contains('Thêm món chay cho 3 người'));
    expect((await db.outbox.byStatus(OutboxStatus.rejected)).map((o) => o.opId), contains(r.opId));
  });

  test('thao tác bị từ chối của ghi chú KHÁC không lẫn sang', () async {
    await reject('n2', 'Chỉ của n2');
    expect(await c.read(noteRejectedProvider('n1').future), isNull);
    expect(await c.read(noteRejectedProvider('n2').future), isNotNull);
  });

  test('không có thao tác bị từ chối: null', () async {
    expect(await c.read(noteRejectedProvider('n1').future), isNull);
  });

  test('nhiều thao tác bị từ chối cùng ghi chú: lấy thao tác đầu (theo thứ tự xếp hàng)', () async {
    g.revokeAccess('note', 'n1');
    final cur = await notes.load('n1');
    final v = await notes.save(cur.copyWith(blocks: [...cur.blocks, b('y', 'Lần một')]));
    await notes.save(v.copyWith(title: 'Menu (sửa lần 2)'));
    await engine.syncOnce();
    final ops = await db.outbox.byStatus(OutboxStatus.rejected);
    final r = await c.read(noteRejectedProvider('n1').future);
    expect(r!.opId, ops.first.opId);
  });
}
