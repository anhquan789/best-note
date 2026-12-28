import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/data/drift/drift_note_actions_repository.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/drift/drift_tasks_repository.dart';
import 'package:best_note/data/drift/drift_trash_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/conflict_resolver.dart';
import 'package:best_note/data/sync/field_conflict_resolver.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Q377: xóa ở máy này gặp sửa đổi vừa tới từ máy khác. Sự kiện và việc: lệnh xóa thắng. Ghi chú: chữ máy kia vừa viết được giữ trong thùng rác.
/// Không trường hợp nào được để hàng đợi kẹt ở xung đột mà người dùng không gỡ được.
void main() {
  late InMemoryDocStore store;
  var seq = 0;

  setUp(() async {
    store = InMemoryDocStore();
    await FirestoreRemoteGateway(store: store, uid: 'u1').ensurePersonalWorkspace('Nhà');
  });

  ({AppDatabase db, OutboxRecorder Function() rec, Future<void> Function() sync}) device() {
    final db = memoryDb();
    OutboxRecorder rec() => OutboxRecorder(db, now: () => t0, newOpId: () => 'op${seq++}');
    return (
      db: db,
      rec: rec,
      sync: () async {
        final notes = ConflictResolver(db, recorder: rec(), now: () => t0), fields = FieldConflictResolver(db, recorder: rec(), now: () => t0);
        await db.outbox.clearBackoff();
        await SyncEngine(db: db, gateway: FirestoreRemoteGateway(store: store, uid: 'u1'), now: () => t0, jitter: () => 0.5, autoMerge: (op) async => await notes.tryAutoMerge(op) || await fields.tryAutoMerge(op)).syncOnce();
        await PullEngine(db: db, store: store, uid: 'u1').pull();
      },
    );
  }

  Future<List<(OutboxKind, OutboxStatus)>> queued(AppDatabase db, String id) async => [
        for (final s in OutboxStatus.values)
          for (final o in await db.outbox.byStatus(s))
            if (o.entityId == id) (o.kind, s),
      ];

  Future<Object?> purged(String path) async => (await store.get('workspaces/p_u1/$path'))!['purged'];

  // Màn gỡ xung đột chỉ dành cho ghi chú: sự kiện, việc mà để chờ người dùng quyết thì kẹt mãi, không gửi được và không ai gỡ được.
  for (final editFirst in [false, true]) {
    test('sự kiện: ${editFirst ? 'sửa rồi ' : ''}xóa khi máy khác vừa sửa: xóa ở mọi máy, hàng đợi rỗng', () async {
      final one = device(), two = device();
      DriftCalendarRepository events(d) => DriftCalendarRepository(d.db, outbox: d.rec(), timeZone: () => 'UTC');
      final id = (await events(one).createEvent(CalendarEvent.allDay(id: 'e1', title: 'Họp', startDate: DateTime.utc(2026, 3, 1)))).id;
      await one.sync();
      await two.sync();
      await events(two).updateEvent((await two.db.events.byId(id))!.copyWith(location: 'Phòng 2'));
      await two.sync();

      if (editFirst) await events(one).updateEvent((await one.db.events.byId(id))!.copyWith(title: 'Họp nhóm'));
      await events(one).deleteEvent(id, revision: (await one.db.events.byId(id))!.revision);
      await one.sync();
      await two.sync();

      expect(await queued(one.db, id), isEmpty);
      expect(await purged('events/$id'), true);
      expect([await one.db.events.byId(id), await two.db.events.byId(id)], [null, null]);
    });

    test('việc: ${editFirst ? 'sửa rồi ' : ''}xóa khi máy khác vừa sửa: xóa ở mọi máy, hàng đợi rỗng', () async {
      final one = device(), two = device();
      DriftTasksRepository tasks(d) => DriftTasksRepository(d.db, outbox: d.rec(), timeZone: () => 'UTC');
      await tasks(one).create(DayTask.dated(id: 't1', title: 'Mua sữa', dueDate: DateTime.utc(2026, 3, 1)));
      await one.sync();
      await two.sync();
      await tasks(two).update((await two.db.tasks.byId('t1'))!.copyWith(done: true));
      await two.sync();

      if (editFirst) await tasks(one).update((await one.db.tasks.byId('t1'))!.copyWith(title: 'Mua sữa tươi'));
      await tasks(one).remove('t1');
      await one.sync();
      await two.sync();

      expect(await queued(one.db, 't1'), isEmpty);
      expect(await purged('tasks/t1'), true);
      expect([await one.db.tasks.byId('t1'), await two.db.tasks.byId('t1')], [null, null]);
    });
  }

  // Ghi chú thì chữ của máy kia (mà người xóa chưa từng thấy) được giữ: ghi chú về lại thùng rác, xóa hẳn lại được; không hỏi, không kẹt.
  test('ghi chú: vào thùng rác rồi xóa hẳn khi máy khác vừa sửa chữ: chữ mới còn trong thùng rác ở cả hai máy, không kẹt xung đột', () async {
    final one = device(), two = device();
    DriftNoteDocumentsRepository notes(d) => DriftNoteDocumentsRepository(d.db, now: () => t0, actorId: () => 'u1', newId: () => 'n${seq++}', outbox: d.rec());
    DriftTrashRepository trash(d) => DriftTrashRepository(d.db, now: () => t0, actorId: () => 'u1', outbox: d.rec());
    final id = (await notes(one).create(const NoteDocument(id: '', title: 'G', blocks: []))).id;
    await one.sync();
    await two.sync();
    final doc = await notes(two).load(id);
    await notes(two).save(doc.copyWith(title: 'Máy kia sửa'));
    await two.sync();

    await DriftNoteActionsRepository(one.db, newId: () => 'k${seq++}', now: () => t0, actorId: () => 'u1', outbox: one.rec()).trash(id);
    await trash(one).purge(id);
    await one.sync();
    await two.sync();

    expect(await queued(one.db, id), isEmpty);
    for (final d in [one, two]) {
      final n = (await d.db.notes.byId(id))!;
      expect([n.doc.title, n.isTrashed], ['Máy kia sửa', true]);
    }
    await trash(one).purge(id);
    await one.sync();
    expect(await purged('notes/$id'), true);
  });
}
