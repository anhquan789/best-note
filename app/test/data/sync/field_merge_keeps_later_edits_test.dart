import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/data/drift/drift_tasks_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/sync/field_conflict_resolver.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Sửa sự kiện, việc lúc mất mạng rồi sửa tiếp thành HAI thao tác (thao tác đã thử gửi không gộp thêm, Q370). Máy khác sửa trường khác thì lúc tự
/// gộp phải giữ cả hai lần sửa của tôi, không chỉ lần đầu.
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

  test('sự kiện: hai lần sửa lúc mất mạng đều còn sau khi gộp với sửa đổi của máy khác', () async {
    final one = device(), two = device();
    final id = (await one.events.createEvent(CalendarEvent.allDay(id: 'e', title: 'Họp', startDate: DateTime.utc(2026, 3, 1)))).id;
    await one.sync();
    await two.sync();
    await one.events.updateEvent((await one.db.events.byId(id))!.copyWith(title: 'Họp nhóm'));
    await one.sync(offline: true);
    await one.events.updateEvent((await one.db.events.byId(id))!.copyWith(location: 'Phòng 2'));
    await two.events.updateEvent((await two.db.events.byId(id))!.copyWith(colorIndex: 4));
    await two.sync();

    await one.sync();
    await one.sync();
    await two.sync();

    for (final db in [one.db, two.db]) {
      final e = (await db.events.byId(id))!;
      expect([e.title, e.location, e.colorIndex], ['Họp nhóm', 'Phòng 2', 4]);
    }
    expect((await one.db.outbox.counts()).total, 0);
  });

  // Lượt gửi hỏng giữa hai lần sửa nên mỗi lần là một thao tác; ý cuối của người dùng phải thắng ở từng trường.
  for (final (name, titles, want) in [
    ('sửa cùng một trường hai lần: lần sau thắng', ['Họp nhóm', 'Họp cả phòng'], 'Họp cả phòng'),
    ('đổi rồi đổi lại như cũ: coi như không đổi, lấy tên máy khác vừa đặt', ['Họp nhóm', 'Họp'], 'Tên của máy kia'),
    ('ba lần sửa', ['Một', 'Hai', 'Ba'], 'Ba'),
  ]) {
    test('sự kiện: $name', () async {
      final one = device(), two = device();
      await one.events.createEvent(CalendarEvent.allDay(id: 'e', title: 'Họp', startDate: DateTime.utc(2026, 3, 1)));
      final id = (await one.db.events.all()).single.id;
      await one.sync();
      await two.sync();
      for (final t in titles) {
        await one.events.updateEvent((await one.db.events.byId(id))!.copyWith(title: t));
        await one.sync(offline: true);
      }
      await one.events.updateEvent((await one.db.events.byId(id))!.copyWith(location: 'Phòng 2'));
      await two.events.updateEvent((await two.db.events.byId(id))!.copyWith(title: 'Tên của máy kia'));
      await two.sync();

      await one.sync();
      await one.sync();
      await two.sync();
      for (final db in [one.db, two.db]) {
        final e = (await db.events.byId(id))!;
        expect([e.title, e.location], [want, 'Phòng 2']);
      }
      expect((await one.db.outbox.counts()).total, 0);
    });
  }

  test('việc: đánh dấu xong rồi đổi tên lúc mất mạng, máy khác đổi ngày: còn cả ba', () async {
    final one = device(), two = device();
    await one.tasks.create(DayTask.dated(id: 'k', title: 'Việc', dueDate: DateTime.utc(2026, 3, 1)));
    await one.sync();
    await two.sync();
    await one.tasks.update((await one.db.tasks.byId('k'))!.copyWith(done: true));
    await one.sync(offline: true);
    await one.tasks.update((await one.db.tasks.byId('k'))!.copyWith(title: 'Việc mới'));
    final other = (await two.db.tasks.byId('k'))!;
    await two.tasks.update(DayTask.dated(id: 'k', title: other.title, dueDate: DateTime.utc(2026, 3, 9), revision: other.revision));
    await two.sync();

    await one.sync();
    await one.sync();
    await two.sync();

    for (final db in [one.db, two.db]) {
      final t = (await db.tasks.byId('k'))!;
      expect([t.done, t.title, t.dueDate], [true, 'Việc mới', DateTime.utc(2026, 3, 9)]);
    }
    expect((await one.db.outbox.counts()).total, 0);
  });
}
