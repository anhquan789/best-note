import 'dart:convert';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_folders_repository.dart';
import 'package:best_note/data/drift/drift_tags_repository.dart';
import 'package:best_note/data/drift/drift_templates_repository.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

class _BrokenRecorder extends OutboxRecorder {
  _BrokenRecorder(super.db) : super(now: () => t0, newOpId: () => 'x');
  @override
  Future<void> record({required String entity, required String entityId, required OutboxKind kind, required Map<String, Object?> payload, required int baseRevision, Map<String, Object?>? baseDoc}) async =>
      throw StateError('không xếp hàng được');
}

void main() {
  var seq = 0, ids = 0;
  late AppDatabase db;
  late OutboxRecorder rec;
  setUp(() {
    seq = 0;
    ids = 0;
    db = memoryDb();
    rec = OutboxRecorder(db, now: () => t0, newOpId: () => 'op-${seq++}');
  });

  Future<List<OutboxOp>> pending() => db.outbox.byStatus(OutboxStatus.pending);
  Map<String, Object?> body(OutboxOp o) => jsonDecode(o.payload) as Map<String, Object?>;
  String id() => 'id-${ids++}';
  List<(String, String, OutboxKind)> shape(List<OutboxOp> l) => [for (final o in l) (o.entity, o.entityId, o.kind)];

  group('cổng: thực thể không có revision (base < 0) là ghi đè theo người ghi sau, không so sánh-và-đặt', () {
    OutboxOp op(String id, int base) => OutboxOp(opId: id, entity: 'folder', entityId: 'f1', kind: OutboxKind.update, payload: '{}', baseRevision: base, createdAt: t0);

    test('base âm luôn được áp dụng dù máy chủ đã có revision khác', () async {
      final g = FakeRemoteGateway()..setServer('folder', 'f1', revision: 7, payload: '{}');
      final r = await g.push(op('a', -1));
      expect((r as PushOk).revision, 8);
      expect(g.applied, hasLength(1));
    });

    test('base không âm vẫn so sánh-và-đặt (không đổi hành vi cũ)', () async {
      final g = FakeRemoteGateway()..setServer('folder', 'f1', revision: 7, payload: '{}');
      expect(await g.push(op('a', 3)), isA<PushConflict>());
    });

    test('base âm vẫn bị từ chối khi mất quyền và vẫn idempotent theo opId', () async {
      final g = FakeRemoteGateway();
      await g.push(op('a', -1));
      expect(g.applied, hasLength(1));
      await g.push(op('a', -1));
      expect(g.applied, hasLength(1));
      g.revokeAccess('folder', 'f1');
      expect(await g.push(op('b', -1)), isA<PushRejected>());
    });
  });

  group('Thư mục', () {
    DriftFoldersRepository repo() => DriftFoldersRepository(db, now: () => t0, actorId: () => 'u1', newId: id, outbox: rec);

    test('tạo, sửa, xóa xếp create/update/delete (base -1) với nội dung đúng', () async {
      final r = repo();
      final f = await r.create('Họp', 2);
      await r.update(f.id, name: 'Họp tuần', colorIndex: 5);
      await r.delete(f.id, notesToTrash: true);
      final l = await pending();
      // Q155: update gộp vào create chưa gửi (payload theo trường, bản sau thắng); delete đứng riêng.
      expect(shape(l), [('folder', 'id-0', OutboxKind.create), ('folder', 'id-0', OutboxKind.delete)]);
      expect(l.map((o) => o.baseRevision), [-1, -1]);
      expect(body(l[0]), {'id': 'id-0', 'name': 'Họp tuần', 'colorIndex': 5});
      expect(body(l[1]), {'notesToTrash': true});
    });

    test('sắp xếp lại xếp MỘT thao tác thứ tự cuối cùng (kể cả thư mục không được nêu ở cuối)', () async {
      final r = repo();
      final a = await r.create('A', 0);
      final b = await r.create('B', 0);
      final c = await r.create('C', 0);
      await r.reorder([c.id, 'la']);
      final o = (await pending()).last;
      expect((o.entity, o.entityId, o.kind), ('folders', 'order', OutboxKind.update));
      expect(body(o), {'ids': [c.id, a.id, b.id]});
    });

    test('thao tác trên thư mục không tồn tại không xếp gì', () async {
      final r = repo();
      await r.update('khong-co', name: 'x', colorIndex: 0);
      await r.delete('khong-co', notesToTrash: false);
      expect((await db.outbox.counts()).total, 0);
    });

    test('xếp hàng lỗi thì thay đổi cũng không được lưu', () async {
      final r = DriftFoldersRepository(db, now: () => t0, actorId: () => 'u1', newId: id, outbox: _BrokenRecorder(db));
      await expectLater(r.create('A', 0), throwsStateError);
      expect(await db.folders.all(), isEmpty);
    });
  });

  group('Thẻ', () {
    DriftTagsRepository repo() => DriftTagsRepository(db, newId: id, outbox: rec);

    test('tạo, sửa, xóa xếp thao tác đúng nội dung (base -1)', () async {
      final r = repo();
      final t = await r.create('kế-hoạch', 3);
      await r.update(t.id, name: 'retro', colorIndex: 1);
      await r.delete(t.id);
      final l = await pending();
      expect(shape(l), [('tag', 'id-0', OutboxKind.create), ('tag', 'id-0', OutboxKind.delete)], reason: 'update gộp vào create chưa gửi (Q155)');
      expect(body(l[0]), {'id': 'id-0', 'name': 'retro', 'colorIndex': 1});
      expect(l.map((o) => o.baseRevision), [-1, -1]);
    });

    test('gộp thẻ xếp thao tác xóa thẻ nguồn kèm thẻ đích; gộp thẻ không tồn tại không xếp gì', () async {
      final r = repo();
      final a = await r.create('a', 0);
      final b = await r.create('b', 0);
      await r.merge(a.id, b.id);
      await r.merge('khong-co', b.id);
      final o = (await pending()).last;
      expect((o.entity, o.entityId, o.kind), ('tag', a.id, OutboxKind.delete));
      expect(body(o), {'mergeInto': b.id});
      expect((await db.outbox.counts()).total, 3);
    });

    test('sửa/xóa thẻ không tồn tại không xếp gì', () async {
      final r = repo();
      await r.update('khong-co', name: 'x', colorIndex: 0);
      await r.delete('khong-co');
      expect((await db.outbox.counts()).total, 0);
    });

    test('xếp hàng lỗi thì thay đổi cũng không được lưu', () async {
      final r = DriftTagsRepository(db, newId: id, outbox: _BrokenRecorder(db));
      await expectLater(r.create('a', 0), throwsStateError);
      expect(await db.tags.all(), isEmpty);
    });
  });

  group('Mẫu của team', () {
    DriftTemplatesRepository repo() => DriftTemplatesRepository(db, actorName: () => 'Quân', newId: id, outbox: rec);
    const blocks = [TemplateBlock(TemplateBlockKind.heading, 'Mục tiêu'), TemplateBlock(TemplateBlockKind.task, 'Chốt')];

    test('tạo, đổi tên, xóa, khôi phục xếp thao tác đúng (base -1); khôi phục mang vị trí cũ', () async {
      final r = repo();
      final t = await r.create('Họp', blocks);
      await r.rename(t.id, 'Họp 1-1');
      await r.delete(t.id);
      await r.restore(t, index: 0);
      final l = await pending();
      // Q155: đổi tên (update) gộp vào create chưa gửi; delete và create khôi phục đứng riêng.
      expect(shape(l), [('template', 'id-0', OutboxKind.create), ('template', 'id-0', OutboxKind.delete), ('template', 'id-0', OutboxKind.create)]);
      expect(body(l[0])['createdBy'], 'Quân');
      expect(body(l[0])['name'], 'Họp 1-1');
      expect(((body(l[0])['blocks'] as List).first as Map)['text'], 'Mục tiêu');
      expect(body(l[2])['index'], 0);
      expect(l.map((o) => o.baseRevision), [-1, -1, -1]);
    });

    test('đổi tên/xóa mẫu không tồn tại không xếp gì', () async {
      final r = repo();
      await r.rename('khong-co', 'x');
      await r.delete('khong-co');
      expect((await db.outbox.counts()).total, 0);
    });

    test('xếp hàng lỗi thì thay đổi cũng không được lưu', () async {
      final r = DriftTemplatesRepository(db, newId: id, outbox: _BrokenRecorder(db));
      await expectLater(r.create('Họp', blocks), throwsStateError);
      expect(await db.templates.all(), isEmpty);
    });
  });

  test('đầu-cuối: thư mục, thẻ, mẫu ghi ngoại tuyến rồi đồng bộ: máy chủ nhận hết, không xung đột giả', () async {
    final folders = DriftFoldersRepository(db, now: () => t0, actorId: () => 'u1', newId: id, outbox: rec);
    final tags = DriftTagsRepository(db, newId: id, outbox: rec);
    final f = await folders.create('Họp', 0);
    await folders.update(f.id, name: 'Họp 2', colorIndex: 1);
    final t = await tags.create('a', 0);
    await tags.update(t.id, name: 'b', colorIndex: 2);
    await folders.delete(f.id, notesToTrash: false);
    final g = FakeRemoteGateway();
    final r = await SyncEngine(db: db, gateway: g, now: () => DateTime.utc(2026, 11, 20, 8), jitter: () => 1).syncOnce();
    expect((r.pushed, r.conflicts, r.rejected, r.failed), (3, 0, 0, 0), reason: 'create+update của thư mục và của thẻ mỗi cái gộp thành một; xóa thư mục đứng riêng (Q155)');
    expect((await db.outbox.counts()).total, 0);
  });
}
