import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_tags_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/rejected_resolver.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:best_note/core/widgets/sync_text.dart';
import 'package:best_note/l10n/app_localizations_vi.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Q376: thẻ trùng tên mang đuôi chỉ trên máy đang giữ cả hai (#774). Đuôi không được lên máy chủ khi người dùng không đổi tên.
void main() {
  late InMemoryDocStore store;
  late ({AppDatabase db, DriftTagsRepository tags, Future<void> Function() sync}) mine, theirs;

  ({AppDatabase db, DriftTagsRepository tags, Future<void> Function() sync}) device(String tagId) {
    final db = memoryDb();
    var op = 0;
    final rec = OutboxRecorder(db, now: () => t0, newOpId: () => '$tagId-${op++}');
    return (
      db: db,
      tags: DriftTagsRepository(db, newId: () => tagId, outbox: rec),
      sync: () async {
        await SyncEngine(db: db, gateway: FirestoreRemoteGateway(store: store, uid: 'u1'), now: () => t0, jitter: () => 0.5).syncOnce();
        await PullEngine(db: db, store: store, uid: 'u1').pull();
      },
    );
  }

  Future<String> shown(AppDatabase db, String id) async => (await db.tags.all()).firstWhere((t) => t.id == id).name;
  Future<Map<String, Object?>> server(String id) async => (await store.get('workspaces/p_u1/tags/$id'))!;

  // "mine" giữ thẻ mã lớn: trên máy này nó hiện kèm đuôi, trên máy chủ vẫn là "việc".
  setUp(() async {
    store = InMemoryDocStore();
    await FirestoreRemoteGateway(store: store, uid: 'u1').ensurePersonalWorkspace('Nhà');
    mine = device('tag-9999');
    theirs = device('tag-1111');
    await theirs.tags.create('việc', 1);
    await theirs.sync();
    await mine.tags.create('việc', 2);
    await mine.sync();
    expect(await shown(mine.db, 'tag-9999'), 'việc (9999)');
    expect((await server('tag-9999'))['name'], 'việc');
  });

  test('chỉ đổi màu: máy chủ giữ tên gốc, nhận màu mới', () async {
    await mine.tags.update('tag-9999', name: 'việc (9999)', colorIndex: 5);
    await mine.sync();
    final doc = await server('tag-9999');
    expect([doc['name'], doc['colorIndex']], ['việc', 5]);
    expect(await shown(mine.db, 'tag-9999'), 'việc (9999)');
  });

  test('tự gõ tên mới: tên đó lên máy chủ', () async {
    await mine.tags.update('tag-9999', name: 'gấp', colorIndex: 2);
    await mine.sync();
    expect((await server('tag-9999'))['name'], 'gấp');
  });

  test('lưu mà không đổi gì: không gửi gì', () async {
    await mine.tags.update('tag-9999', name: 'việc (9999)', colorIndex: 2);
    expect((await mine.db.outbox.counts()).pending, 0);
  });

  test('chỉ đổi màu thì không đè tên máy khác vừa đổi', () async {
    await theirs.sync();
    await theirs.tags.update('tag-9999', name: 'họp', colorIndex: 2);
    await theirs.sync();
    await mine.tags.update('tag-9999', name: 'việc (9999)', colorIndex: 5);
    await mine.sync();
    final doc = await server('tag-9999');
    expect([doc['name'], doc['colorIndex']], ['họp', 5]);
  });

  // Thao tác chỉ đổi màu không mang tên: các màn liệt kê vẫn phải nói được đó là thẻ nào.
  test('danh sách chờ gửi, bảng đăng xuất và màn bị từ chối vẫn hiện tên thẻ khi chỉ đổi màu', () async {
    await mine.tags.update('tag-9999', name: 'việc (9999)', colorIndex: 5);
    final outbox = mine.db.outbox, l = AppLocalizationsVi();
    expect([for (final o in await outbox.pendingShown(10)) describeOp(l, o).title], ['#việc (9999)']);
    expect([for (final o in await outbox.unsentAll(limit: 10)) describeOp(l, o).title], ['#việc (9999)']);
    final op = (await outbox.byStatus(OutboxStatus.pending)).single;
    await outbox.markRejected(op.opId, reason: 'permission_denied');
    final resolver = RejectedResolver(mine.db, recorder: OutboxRecorder(mine.db, now: () => t0, newOpId: () => 'x'), now: () => t0, newId: () => 'n');
    expect((await resolver.load(op.opId))!.title, 'việc (9999)');
  });

  test('xóa thẻ thì không còn tên để hiện, danh sách vẫn đọc được', () async {
    await mine.tags.delete('tag-9999');
    expect(describeOp(AppLocalizationsVi(), (await mine.db.outbox.pendingShown(10)).single).title, 'Thẻ');
  });
}
