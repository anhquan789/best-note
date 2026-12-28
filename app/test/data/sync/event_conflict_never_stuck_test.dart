import 'dart:convert';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/data/drift/drift_tasks_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/sync/field_conflict_resolver.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Q394: sự kiện và việc không có màn gỡ xung đột, nên không đường nào được để thao tác kẹt ở trạng thái xung đột. Không có bản gốc thì trường
/// người dùng gửi thắng, trường không gửi theo máy chủ.
class _Offline implements RemoteGateway {
  @override
  dynamic noSuchMethod(Invocation i) => throw const RemoteUnavailable();
}

void main() {
  late InMemoryDocStore store;
  var seq = 0;

  setUp(() async {
    store = InMemoryDocStore();
    await FirestoreRemoteGateway(store: store, uid: 'u1').ensurePersonalWorkspace('Nhà');
  });

  ({AppDatabase db, DriftCalendarRepository events, DriftTasksRepository tasks, Future<void> Function({bool offline}) sync}) device() {
    final db = memoryDb();
    OutboxRecorder rec() => OutboxRecorder(db, now: () => t0, newOpId: () => 'op${seq++}');
    return (
      db: db,
      events: DriftCalendarRepository(db, outbox: rec(), timeZone: () => 'UTC'),
      tasks: DriftTasksRepository(db, outbox: rec(), timeZone: () => 'UTC'),
      sync: ({bool offline = false}) async {
        await db.outbox.clearBackoff();
        final fields = FieldConflictResolver(db, recorder: rec(), now: () => t0);
        final gateway = offline ? _Offline() : FirestoreRemoteGateway(store: store, uid: 'u1');
        await SyncEngine(db: db, gateway: gateway, now: () => t0, jitter: () => 0.5, autoMerge: fields.tryAutoMerge).syncOnce();
        if (!offline) await PullEngine(db: db, store: store, uid: 'u1').pull();
      },
    );
  }

  Future<Map<String, Object?>?> server(String collection) => store.get('workspaces/p_u1/$collection/x');

  final day = DateTime.utc(2026, 3, 1);
  CalendarEvent event(String title, {String location = ''}) => CalendarEvent.allDay(id: 'x', title: title, startDate: day, location: location);
  DayTask task(String title, {bool done = false}) => DayTask.dated(id: 'x', title: title, dueDate: day, done: done);

  Future<OutboxOp> only(AppDatabase db, OutboxStatus status) async => (await db.outbox.byStatus(status)).single;

  test('sửa không có bản gốc (thao tác của bản cũ): trường tôi gửi thắng, trường tôi không gửi theo máy chủ', () async {
    final one = device(), two = device();
    await one.events.createEvent(event('Họp'));
    await one.sync();
    await two.sync();
    await one.events.updateEvent((await one.db.events.byId('x'))!.copyWith(title: 'Họp nhóm'));
    await one.db.customStatement('UPDATE outbox SET base_doc = NULL');
    await two.events.updateEvent((await two.db.events.byId('x'))!.copyWith(colorIndex: 4));
    await two.sync();

    await one.sync();

    expect((await one.db.outbox.counts()).total, 0);
    final doc = (await server('events'))!;
    expect([doc['title'], doc['colorIndex']], ['Họp nhóm', 4]);
    expect((await one.db.events.byId('x'))!.colorIndex, 4);
  });

  test('sự kiện: tạo trùng mã với bản đã có trên máy chủ thì nội dung của tôi được ghi đè lên, không kẹt', () async {
    final one = device(), two = device();
    await one.events.createEvent(event('Của máy một'));
    await one.sync();
    await two.events.createEvent(event('Của máy hai', location: 'Phòng 2'));

    await two.sync();

    expect((await two.db.outbox.counts()).total, 0);
    final doc = (await server('events'))!;
    expect([doc['title'], doc['location']], ['Của máy hai', 'Phòng 2']);
  });

  test('việc: tạo trùng mã cũng không kẹt', () async {
    final one = device(), two = device();
    await one.tasks.create(task('Của máy một', done: true));
    await one.sync();
    await two.tasks.create(task('Của máy hai'));

    await two.sync();

    expect((await two.db.outbox.counts()).total, 0);
    expect((await server('tasks'))!['title'], 'Của máy hai');
  });

  test('xóa rồi hoàn tác kiểu bản cũ (lệnh tạo không có dấu), lệnh xóa bị xung đột: bỏ lệnh xóa, không kẹt', () async {
    final one = device(), two = device();
    await one.events.createEvent(event('Họp'));
    await one.sync();
    await two.sync();
    final before = (await one.db.events.byId('x'))!;
    await one.events.deleteEvent('x', revision: before.revision);
    await one.sync(offline: true);
    await one.db.events.upsert(before);
    await one.db.outbox.enqueue(OutboxOp(opId: 'cu', entity: 'event', entityId: 'x', kind: OutboxKind.create, payload: jsonEncode(eventPayload(before)), baseRevision: before.revision, createdAt: t0));
    await two.events.updateEvent((await two.db.events.byId('x'))!.copyWith(location: 'Phòng 3'));
    await two.sync();

    await one.sync();
    await one.sync();

    expect((await one.db.outbox.counts()).total, 0);
    expect((await server('events'))!['purged'], isNot(true));
    expect((await one.db.events.byId('x'))!.title, 'Họp');
    expect((await server('events'))!['location'], 'Phòng 3', reason: 'hoàn tác không đè sửa đổi của máy khác (Q391)');
  });

  test('xóa rồi nhập lại từ bản sao lưu (lệnh tạo từ revision 0), lệnh xóa bị xung đột: bản nhập thắng, trường máy khác không bị kẹt lại', () async {
    final one = device(), two = device();
    await one.events.createEvent(event('Họp'));
    await one.sync();
    await two.sync();
    final before = (await one.db.events.byId('x'))!;
    await one.events.deleteEvent('x', revision: before.revision);
    await one.sync(offline: true);
    final imported = event('Từ bản sao lưu');
    await one.db.events.upsert(imported);
    await one.db.outbox.enqueue(OutboxOp(opId: 'nhap', entity: 'event', entityId: 'x', kind: OutboxKind.create, payload: jsonEncode(eventPayload(imported)), baseRevision: 0, createdAt: t0));
    await two.events.updateEvent((await two.db.events.byId('x'))!.copyWith(title: 'Máy khác đổi'));
    await two.sync();

    await one.sync();
    await one.sync();

    expect((await one.db.outbox.counts()).total, 0);
    final doc = (await server('events'))!;
    expect([doc['purged'], doc['title']], [false, 'Từ bản sao lưu']);
    expect((await one.db.events.byId('x'))!.title, 'Từ bản sao lưu');
    expect((await one.db.events.byId('x'))!.revision, doc['revision']);
  });

  for (final (name, sql) in [
    ('còn bản máy chủ đã lưu', 'UPDATE outbox SET status = ${1}, remote = \'{"revision":1}\''),
    ('thiếu bản máy chủ', 'UPDATE outbox SET status = ${1}, remote = NULL'),
  ]) {
    test('thao tác đã kẹt từ bản trước ($name) được gỡ ở lượt đồng bộ đầu', () async {
      expect(OutboxStatus.conflict.index, 1);
      final one = device(), two = device();
      await one.tasks.create(task('Việc'));
      await one.sync();
      await two.sync();
      await one.tasks.update((await one.db.tasks.byId('x'))!.copyWith(done: true));
      await two.tasks.update((await two.db.tasks.byId('x'))!.copyWith(done: true));
      await two.sync();
      await one.db.customStatement(sql);

      await one.sync();

      expect((await one.db.outbox.counts()).total, 0);
      expect((await server('tasks'))!['done'], true);
    });
  }

  test('tạo trùng mã với bản đã xóa hẳn: không kẹt, không lặng lẽ mất: thành mục bị từ chối còn đủ nội dung', () async {
    final one = device(), two = device();
    await one.events.createEvent(event('Họp'));
    await one.sync();
    await one.events.deleteEvent('x', revision: (await one.db.events.byId('x'))!.revision);
    await one.sync();
    await two.events.createEvent(event('Của máy hai'));

    await two.sync();
    await two.sync();

    expect(await two.db.outbox.byStatus(OutboxStatus.conflict), isEmpty);
    final rejected = await only(two.db, OutboxStatus.rejected);
    expect(rejected.payload, contains('Của máy hai'));
  });
}
