import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/data/drift/drift_note_actions_repository.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/drift/drift_trash_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/conflict_resolver.dart';
import 'package:best_note/data/sync/field_conflict_resolver.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Q377: tự gộp một xung đột không được lặng lẽ bỏ lệnh XÓA người dùng đã xếp sau đó (bản ghi sống lại mà không ai hỏi).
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

  test('ghi chú: vào thùng rác rồi xóa hẳn khi máy khác vừa sửa: lệnh xóa không biến mất, chờ người dùng quyết', () async {
    final one = device(), two = device();
    DriftNoteDocumentsRepository notes(d) => DriftNoteDocumentsRepository(d.db, now: () => t0, actorId: () => 'u1', newId: () => 'n${seq++}', outbox: d.rec());
    final id = (await notes(one).create(const NoteDocument(id: '', title: 'G', blocks: []))).id;
    await one.sync();
    await two.sync();
    final doc = await notes(two).load(id);
    await notes(two).save(doc.copyWith(title: 'Máy kia sửa'));
    await two.sync();

    await DriftNoteActionsRepository(one.db, newId: () => 'k${seq++}', now: () => t0, actorId: () => 'u1', outbox: one.rec()).trash(id);
    await DriftTrashRepository(one.db, now: () => t0, actorId: () => 'u1', outbox: one.rec()).purge(id);
    await one.sync();

    expect(await queued(one.db, id), [(OutboxKind.delete, OutboxStatus.pending), (OutboxKind.update, OutboxStatus.conflict)]);
    expect(await one.db.notes.byId(id), isNull);
  });

  test('sự kiện: sửa rồi xóa khi máy khác sửa trường khác: lệnh xóa không biến mất, sự kiện không sống lại', () async {
    final one = device(), two = device();
    DriftCalendarRepository events(d) => DriftCalendarRepository(d.db, outbox: d.rec(), timeZone: () => 'UTC');
    final id = (await events(one).createEvent(CalendarEvent.allDay(id: 'e1', title: 'Họp', startDate: DateTime.utc(2026, 3, 1)))).id;
    await one.sync();
    await two.sync();
    await events(two).updateEvent((await two.db.events.byId(id))!.copyWith(location: 'Phòng 2'));
    await two.sync();

    await events(one).updateEvent((await one.db.events.byId(id))!.copyWith(title: 'Họp nhóm'));
    await events(one).deleteEvent(id, revision: (await one.db.events.byId(id))!.revision);
    await one.sync();

    expect(await queued(one.db, id), [(OutboxKind.delete, OutboxStatus.pending), (OutboxKind.update, OutboxStatus.conflict)]);
    expect(await one.db.events.byId(id), isNull);
  });
}
