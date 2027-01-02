import 'dart:convert';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/drift/drift_tasks_repository.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/data/repositories/tasks_repository.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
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
  var seq = 0;
  late AppDatabase db;
  late OutboxRecorder rec;
  final now = DateTime.utc(2026, 11, 20, 8);
  final far = DateTime.utc(2100);
  setUp(() {
    seq = 0;
    db = memoryDb();
    rec = OutboxRecorder(db, now: () => t0, newOpId: () => 'op-${seq++}');
  });

  Future<List<OutboxOp>> ops() => db.outbox.ready(far, limit: 100);
  Map<String, Object?> body(OutboxOp o) => jsonDecode(o.payload) as Map<String, Object?>;

  group('Tasks', () {
    DriftTasksRepository repo() => DriftTasksRepository(db, timeZone: () => 'Asia/Ho_Chi_Minh', outbox: rec);
    DayTask task(String id, {String title = 'Việc'}) => DayTask.dated(id: id, title: title, dueDate: DateTime.utc(2026, 11, 20));

    test('tạo xếp hàng đúng một thao tác create (entity task, base 0) mang nội dung việc', () async {
      await repo().create(task('k1', title: 'Gửi báo giá'));
      final o = (await ops()).single;
      expect((o.opId, o.entity, o.entityId, o.kind, o.baseRevision, o.createdAt), ('op-0', 'task', 'k1', OutboxKind.create, 0, t0));
      expect(body(o)['title'], 'Gửi báo giá');
      expect(body(o)['dueDate'], '2026-11-20');
    });

    test('gửi lại create cùng id không xếp hàng thêm', () async {
      final r = repo();
      await r.create(task('k1'));
      await r.create(task('k1', title: 'Khác'));
      expect(await ops(), hasLength(1));
    });

    test('sửa xếp hàng update với revision người dùng đã thấy làm cơ sở', () async {
      final r = repo();
      final v1 = await r.create(task('k1'));
      await r.update(v1.copyWith(title: 'Mới', done: true));
      final list = await ops();
      expect(list, hasLength(1), reason: 'create chưa gửi nên đầu hàng vẫn là create; update xếp sau nhưng chờ');
      final all = [...await db.outbox.byStatus(OutboxStatus.pending)];
      // Q155: create chưa gửi + update liền sau gộp thành MỘT create (base 0), gánh 2 lần tăng revision.
      expect(all.map((o) => (o.kind, o.baseRevision, o.bumps)), [(OutboxKind.create, 0, 2)]);
      expect(body(all.last)['title'], 'Mới');
      expect(body(all.last)['done'], true);
    });

    test('sửa bị xung đột revision không xếp hàng gì và không đổi dữ liệu', () async {
      final r = repo();
      final v1 = await r.create(task('k1'));
      await r.update(v1.copyWith(title: 'V2'));
      await expectLater(r.update(v1.copyWith(title: 'Cũ')), throwsA(isA<TaskException>()));
      expect((await db.outbox.counts()).total, 1, reason: 'create + update gộp thành một; lần sửa xung đột không xếp thêm');
    });

    test('xếp hàng lỗi thì việc cũng không được lưu (cùng một giao dịch)', () async {
      final r = DriftTasksRepository(db, timeZone: () => 'Asia/Ho_Chi_Minh', outbox: _BrokenRecorder(db));
      await expectLater(r.create(task('k1')), throwsStateError);
      expect(await db.tasks.byId('k1'), isNull);
    });

    test('không có recorder (test/debug) thì hoạt động như cũ, không xếp hàng', () async {
      await DriftTasksRepository(db, timeZone: () => 'Asia/Ho_Chi_Minh').create(task('k1'));
      expect((await db.outbox.counts()).total, 0);
    });
  });

  group('Calendar', () {
    DriftCalendarRepository repo() => DriftCalendarRepository(db, timeZone: () => 'Asia/Ho_Chi_Minh', outbox: rec);
    CalendarEvent ev(String id, {String title = 'Họp'}) => CalendarEvent.timed(id: id, title: title, startUtc: DateTime.utc(2026, 11, 20, 2), endUtc: DateTime.utc(2026, 11, 20, 3), tz: 'Asia/Tokyo', rrule: 'FREQ=WEEKLY');

    test('tạo/sửa/xóa xếp hàng create/update/delete theo đúng thứ tự với revision cơ sở', () async {
      final r = repo();
      final v1 = await r.createEvent(ev('e1'));
      final v2 = await r.updateEvent(v1.copyWith(title: 'Mới'));
      await r.deleteEvent('e1', revision: v2.revision);
      final all = await db.outbox.byStatus(OutboxStatus.pending);
      expect(all.map((o) => (o.entity, o.kind, o.baseRevision)), [('event', OutboxKind.create, 0), ('event', OutboxKind.delete, 2)], reason: 'update gộp vào create chưa gửi (Q155); delete không bao giờ gộp');
      expect(body(all.first)['rrule'], 'FREQ=WEEKLY');
      expect(body(all.first)['tz'], 'Asia/Tokyo');
      expect(body(all.first)['startUtc'], '2026-11-20T02:00:00.000Z');
    });

    test('xóa sự kiện không tồn tại hoặc bị xung đột không xếp hàng gì', () async {
      final r = repo();
      await r.deleteEvent('khong-co', revision: 1);
      final v1 = await r.createEvent(ev('e1'));
      await r.updateEvent(v1.copyWith(title: 'V2'));
      await expectLater(r.deleteEvent('e1', revision: v1.revision), throwsA(isA<CalendarException>()));
      expect((await db.outbox.counts()).total, 1, reason: 'create + update gộp thành một; lần xóa xung đột không xếp thêm');
    });

    test('gửi lại createEvent cùng id không xếp hàng thêm', () async {
      final r = repo();
      await r.createEvent(ev('e1'));
      await r.createEvent(ev('e1', title: 'Khác'));
      expect((await db.outbox.counts()).total, 1);
    });
  });

  group('NoteDocuments', () {
    DriftNoteDocumentsRepository repo() => DriftNoteDocumentsRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'auto', outbox: rec);
    const draft = NoteDocument(id: 'n1', title: 'Họp', blocks: [DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'Nội dung')]);

    test('tạo và lưu xếp hàng create rồi update (revision cơ sở 0 rồi 1), payload có khối và thư mục', () async {
      final r = repo();
      final v1 = await r.create(draft);
      await r.save(v1.copyWith(title: 'Họp 2'));
      final all = await db.outbox.byStatus(OutboxStatus.pending);
      expect(all.map((o) => (o.entity, o.entityId, o.kind, o.baseRevision)), [('note', 'n1', OutboxKind.create, 0)], reason: 'update gộp vào create chưa gửi (Q155)');
      expect(((body(all.first)['blocks'] as List).single as Map)['text'], 'Nội dung');
      expect(body(all.first)['title'], 'Họp 2');
      expect(all.first.bumps, 2);
    });

    test('bỏ ghi chú khi thao tác tạo CHƯA gửi: hủy hết thao tác chờ của ghi chú, không gửi gì lên máy chủ', () async {
      final r = repo();
      final v1 = await r.create(draft);
      await r.save(v1.copyWith(title: 'x'));
      await r.discard('n1');
      expect((await db.outbox.counts()).total, 0);
      expect(await db.notes.byId('n1'), isNull);
    });

    test('bỏ ghi chú đã gửi lên máy chủ (không còn thao tác chờ): xếp hàng delete với revision hiện có', () async {
      final r = repo();
      final v1 = await r.create(draft);
      await db.outbox.markDone('op-0'); // create đã được gửi
      await r.discard('n1');
      final o = (await db.outbox.byStatus(OutboxStatus.pending)).single;
      expect((o.kind, o.entity, o.entityId, o.baseRevision), (OutboxKind.delete, 'note', 'n1', v1.revision));
    });

    test('bỏ ghi chú không tồn tại không xếp hàng gì', () async {
      await repo().discard('khong-co');
      expect((await db.outbox.counts()).total, 0);
    });

    test('lưu bị xung đột không xếp hàng thêm', () async {
      final r = repo();
      final v1 = await r.create(draft);
      await r.save(v1.copyWith(title: 'V2'));
      await expectLater(r.save(v1.copyWith(title: 'Cũ')), throwsA(isA<Object>()));
      expect((await db.outbox.counts()).total, 1, reason: 'create + save gộp thành một; lần lưu xung đột không xếp thêm');
    });
  });

  test('đầu-cuối: ghi ngoại tuyến rồi đồng bộ, máy chủ nhận đủ thao tác theo thứ tự và revision khớp cục bộ', () async {
    final tasks = DriftTasksRepository(db, timeZone: () => 'Asia/Ho_Chi_Minh', outbox: rec);
    final notes = DriftNoteDocumentsRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'auto', outbox: rec);
    final t1 = await tasks.create(DayTask.dated(id: 'k1', title: 'A', dueDate: DateTime.utc(2026, 11, 20)));
    final t2 = await tasks.update(t1.copyWith(title: 'B'));
    final n1 = await notes.create(const NoteDocument(id: 'n1', title: 'Họp', blocks: []));
    final n2 = await notes.save(n1.copyWith(title: 'Họp 2'));
    final g = FakeRemoteGateway();
    final r = await SyncEngine(db: db, gateway: g, now: () => now, jitter: () => 1).syncOnce();
    expect((r.pushed, r.conflicts, r.rejected, r.failed), (2, 0, 0, 0)); // mỗi bản ghi: create + update gộp thành MỘT thao tác (Q155)
    // Chỉ thứ tự trên MỘT bản ghi được đảm bảo (các bản ghi khác nhau có thể xen kẽ giữa các đợt).
    List<String> of(String entity) => [for (final o in g.applied.where((o) => o.entity == entity)) o.kind.name];
    expect(of('task'), ['create']);
    expect(of('note'), ['create']);
    expect(g.applied, hasLength(2));
    expect(g.revisionOf('task', 'k1'), t2.revision);
    expect(g.revisionOf('note', 'n1'), n2.revision);
    expect((await db.outbox.counts()).total, 0);
  });
}
