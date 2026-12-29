import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/drift/drift_tasks_repository.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/rejected_resolver.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

class _BrokenRecorder extends OutboxRecorder {
  _BrokenRecorder(super.db) : super(now: () => t0, newOpId: () => 'x');
  @override
  Future<void> record({required String entity, required String entityId, required OutboxKind kind, required Map<String, Object?> payload, required int baseRevision, Map<String, Object?>? baseDoc}) async =>
      throw StateError('không xếp hàng được');
}

DocBlock b(String id, String text, {DocBlockKind kind = DocBlockKind.paragraph, bool done = false}) => DocBlock(id: id, kind: kind, text: text, done: done);

void main() {
  fallbackTests();
  final now = DateTime.utc(2026, 11, 20, 8);
  var seq = 0, ids = 0;
  late AppDatabase db;
  late OutboxRecorder rec;
  late FakeRemoteGateway g;
  late DriftNoteDocumentsRepository notes;
  late SyncEngine engine;
  late RejectedResolver resolver;

  setUp(() async {
    seq = 0;
    ids = 0;
    db = memoryDb();
    rec = OutboxRecorder(db, now: () => t0, newOpId: () => 'op-${seq++}');
    g = FakeRemoteGateway();
    notes = DriftNoteDocumentsRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'auto', outbox: rec);
    engine = SyncEngine(db: db, gateway: g, now: () => now, jitter: () => 1);
    resolver = RejectedResolver(db, recorder: rec, now: () => now, newId: () => 'new-${ids++}');
    await notes.create(NoteDocument(id: 'n1', title: 'Menu tiệc cuối năm', blocks: [b('a', 'Khoảng 24 người.'), b('c', 'Gọi món', kind: DocBlockKind.task, done: true)]));
    await engine.syncOnce();
  });

  /// Quyền bị thu hồi trên máy chủ; tôi sửa ghi chú khi ngoại tuyến → thao tác bị từ chối.
  Future<String> rejected({bool twoEdits = false}) async {
    g.revokeAccess('note', 'n1');
    final cur = await notes.load('n1');
    final v = await notes.save(cur.copyWith(blocks: [...cur.blocks, b('d', 'Thêm món chay cho 3 người')]));
    if (twoEdits) await notes.save(v.copyWith(title: 'Menu tiệc (sửa lần 2)'));
    await engine.syncOnce();
    return (await db.outbox.byStatus(OutboxStatus.rejected)).single.opId;
  }

  test('load: lý do, tiêu đề và nội dung đã nhập (khối, trạng thái xong) của thao tác bị từ chối', () async {
    final opId = await rejected();
    final r = (await resolver.load(opId))!;
    expect(r.reason, 'Bạn không còn quyền sửa bản ghi này');
    expect(r.title, 'Menu tiệc cuối năm');
    expect(r.canKeepAsNote, isTrue);
    expect(r.lines, ['Khoảng 24 người.', '☑ Gọi món', 'Thêm món chay cho 3 người']);
  });

  test('load dùng ghi chú cục bộ HIỆN TẠI (kể cả các lần sửa phía sau bị chặn)', () async {
    final opId = await rejected(twoEdits: true);
    final r = (await resolver.load(opId))!;
    expect(r.title, 'Menu tiệc (sửa lần 2)');
  });

  test('bình luận bị từ chối: đọc và chép lại được đúng lời đã viết', () async {
    await db.outbox.enqueue(OutboxOp(opId: 'bl', entity: 'comment', entityId: 'c1', kind: OutboxKind.create, payload: '{"noteId":"n1","set":{"body":"Dòng một\\nDòng hai","by":"u1"}}', baseRevision: -1, createdAt: t0));
    await db.outbox.markRejected('bl', reason: 'note_locked');
    final r = (await resolver.load('bl'))!;
    expect(r.lines, ['Dòng một', 'Dòng hai']);
    expect(r.canKeepAsNote, isFalse);
    expect(await resolver.copyText('bl'), 'Dòng một\nDòng hai');
  });

  test('load trả null khi không tồn tại hoặc không phải bị từ chối', () async {
    expect(await resolver.load('khong-co'), isNull);
    await db.outbox.enqueue(OutboxOp(opId: 'p', entity: 'note', entityId: 'n9', kind: OutboxKind.update, payload: '{}', baseRevision: 1, createdAt: t0));
    expect(await resolver.load('p'), isNull);
  });

  test('thao tác của loại khác ghi chú (việc): vẫn xem được tên và lý do, nhưng không thể giữ thành ghi chú mới', () async {
    final tasks = DriftTasksRepository(db, timeZone: () => 'Asia/Ho_Chi_Minh', outbox: rec);
    g.revokeAccess('task', 'k1');
    await tasks.create(DayTask.dated(id: 'k1', title: 'Gửi báo giá', dueDate: DateTime.utc(2026, 11, 20)));
    await engine.syncOnce();
    final opId = (await db.outbox.byStatus(OutboxStatus.rejected)).single.opId;
    final r = (await resolver.load(opId))!;
    expect((r.title, r.canKeepAsNote), ('Gửi báo giá', false));
    expect(r.lines, ['2026-11-20'], reason: 'ngày hạn là nội dung người dùng nhập (Q396)');
    expect(await resolver.keepAsNewNote(opId), isNull);
    expect((await db.outbox.byStatus(OutboxStatus.rejected)).length, 1, reason: 'không đổi gì');
  });

  test('copyText: tiêu đề rồi từng dòng, đúng chữ đã nhập', () async {
    final opId = await rejected();
    expect(await resolver.copyText(opId), 'Menu tiệc cuối năm\nKhoảng 24 người.\n☑ Gọi món\nThêm món chay cho 3 người');
    expect(await resolver.copyText('khong-co'), isNull);
  });

  test('giữ thành ghi chú mới: ghi chú mới có đủ chữ, hàng đợi cũ của ghi chú bị bỏ, chỉ còn lệnh tạo ghi chú mới; ghi chú cũ ở lại máy với nội dung trước lần sửa', () async {
    final opId = await rejected(twoEdits: true);
    final newId = await resolver.keepAsNewNote(opId);
    expect(newId, 'new-0');
    final n = await notes.load(newId!);
    expect(n.title, 'Menu tiệc (sửa lần 2)');
    expect(n.blocks.map((x) => x.text), ['Khoảng 24 người.', 'Gọi món', 'Thêm món chay cho 3 người']);
    expect(n.revision, 1);
    final q = await db.outbox.byStatus(OutboxStatus.pending);
    expect(q.map((o) => (o.entity, o.entityId, o.kind, o.baseRevision)), [('note', 'new-0', OutboxKind.create, 0)]);
    expect(await db.outbox.byStatus(OutboxStatus.rejected), isEmpty);
    expect((await db.notes.byId('n1'))!.doc.blocks.map((x) => x.text), ['Khoảng 24 người.', 'Gọi món']);
  });

  test('đầu-cuối: sau khi giữ thành ghi chú mới, đồng bộ gửi được ghi chú mới (ghi chú cũ vẫn bị cấm)', () async {
    final opId = await rejected();
    await resolver.keepAsNewNote(opId);
    final r = await engine.syncOnce();
    expect((r.pushed, r.rejected), (1, 0));
    expect(g.revisionOf('note', 'new-0'), 1);
  });

  test('bỏ: xóa mọi thao tác chờ của bản ghi, ghi chú về nội dung trước lần sửa; bản ghi khác không bị đụng', () async {
    final opId = await rejected(twoEdits: true);
    await notes.create(const NoteDocument(id: 'n2', title: 'Khác', blocks: []));
    await resolver.discard(opId);
    final back = (await db.notes.byId('n1'))!.doc;
    expect(back.title, 'Menu tiệc cuối năm');
    expect(back.blocks.map((x) => x.text), ['Khoảng 24 người.', 'Gọi món']);
    expect(await db.notes.byId('n2'), isNotNull);
    final left = await db.outbox.byStatus(OutboxStatus.pending);
    expect(left.map((o) => o.entityId), ['n2']);
    expect(await db.outbox.byStatus(OutboxStatus.rejected), isEmpty);
  });

  test('bỏ thao tác của loại khác (việc): chỉ gỡ thao tác khỏi hàng đợi', () async {
    final tasks = DriftTasksRepository(db, timeZone: () => 'Asia/Ho_Chi_Minh', outbox: rec);
    g.revokeAccess('task', 'k1');
    await tasks.create(DayTask.dated(id: 'k1', title: 'Gửi báo giá', dueDate: DateTime.utc(2026, 11, 20)));
    await engine.syncOnce();
    final opId = (await db.outbox.byStatus(OutboxStatus.rejected)).single.opId;
    await resolver.discard(opId);
    expect((await db.outbox.counts()).total, 0);
  });

  test('xử lý lỗi giữa chừng (xếp hàng lỗi): không mất gì — ghi chú, hàng đợi, danh sách bị từ chối nguyên vẹn', () async {
    final opId = await rejected();
    final bad = RejectedResolver(db, recorder: _BrokenRecorder(db), now: () => now, newId: () => 'new-x');
    await expectLater(bad.keepAsNewNote(opId), throwsStateError);
    expect(await db.notes.byId('n1'), isNotNull);
    expect(await db.notes.byId('new-x'), isNull);
    expect((await db.outbox.byStatus(OutboxStatus.rejected)).map((o) => o.opId), [opId]);
  });

  test('thao tác không còn bị từ chối: discard/keepAsNewNote ném lỗi rõ ràng cho discard, trả null cho keepAsNewNote', () async {
    await expectLater(resolver.discard('khong-co'), throwsA(isA<StateError>()));
    expect(await resolver.keepAsNewNote('khong-co'), isNull);
  });
}

// (thao tác bị từ chối mà ghi chú không còn trên máy / payload hỏng)
void fallbackTests() {
  test('ghi chú không còn trên máy: dùng nội dung trong thao tác; payload hỏng thì chỉ còn tên chung và không giữ được', () async {
    final db = memoryDb();
    final rec = OutboxRecorder(db, now: () => t0, newOpId: () => 'x');
    final resolver = RejectedResolver(db, recorder: rec, now: () => t0, newId: () => 'moi');
    OutboxOp op(String id, String entity, String payload) => OutboxOp(opId: id, entity: entity, entityId: 'e-$id', kind: OutboxKind.update, payload: payload, baseRevision: 2, createdAt: t0);
    await db.outbox.enqueue(op('a', 'note', '{"id":"e-a","title":"Chỉ còn trong hàng đợi","blocks":[{"id":"b","kind":"paragraph","text":"nội dung","done":false}]}'));
    await db.outbox.enqueue(op('b', 'note', 'không phải json'));
    await db.outbox.enqueue(op('c', 'folder', '{"name":"Họp"}'));
    for (final id in ['a', 'b', 'c']) {
      await db.outbox.markRejected(id, reason: 'x');
    }
    final a = (await resolver.load('a'))!;
    expect((a.title, a.canKeepAsNote), ('Chỉ còn trong hàng đợi', true));
    expect(a.lines, ['nội dung']);
    final b = (await resolver.load('b'))!;
    expect((b.title, b.canKeepAsNote), ('', false));
    expect((await resolver.load('c'))!.title, 'Họp');
    expect(await resolver.keepAsNewNote('a'), 'moi');
    expect((await db.notes.byId('moi'))!.doc.title, 'Chỉ còn trong hàng đợi');
  });
}
