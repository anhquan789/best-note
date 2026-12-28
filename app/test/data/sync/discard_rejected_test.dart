import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/drift/drift_tags_repository.dart';
import 'package:best_note/data/drift/drift_tasks_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/rejected_resolver.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Q396: "Bỏ" bỏ THAY ĐỔI của tôi, không bỏ bản ghi của máy chủ: bản máy chủ còn thì phải về lại máy; bản chỉ có ở máy (tạo mới bị từ chối)
/// thì biến mất. "Giữ bản của tôi" cũng không được làm ghi chú của máy chủ biến mất.
void main() {
  late InMemoryDocStore store;
  var seq = 0;

  setUp(() async {
    store = InMemoryDocStore();
    await FirestoreRemoteGateway(store: store, uid: 'u1').ensurePersonalWorkspace('Nhà');
  });

  ({AppDatabase db, DriftNoteDocumentsRepository notes, DriftCalendarRepository events, DriftTasksRepository tasks, DriftTagsRepository tags, RejectedResolver rejected, Future<void> Function() sync}) device() {
    final db = memoryDb();
    OutboxRecorder rec() => OutboxRecorder(db, now: () => t0, newOpId: () => 'op${seq++}');
    return (
      db: db,
      notes: DriftNoteDocumentsRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'x', outbox: rec()),
      events: DriftCalendarRepository(db, outbox: rec(), timeZone: () => 'UTC'),
      tasks: DriftTasksRepository(db, outbox: rec(), timeZone: () => 'UTC'),
      tags: DriftTagsRepository(db, newId: () => 'x', outbox: rec()),
      rejected: RejectedResolver(db, recorder: rec(), now: () => t0, newId: () => 'moi'),
      sync: () async {
        await SyncEngine(db: db, gateway: FirestoreRemoteGateway(store: store, uid: 'u1'), now: () => t0, jitter: () => 0.5).syncOnce();
        await PullEngine(db: db, store: store, uid: 'u1').pull();
      },
    );
  }

  /// Máy chủ từ chối mọi thao tác đang chờ (mất quyền lúc ngoại tuyến).
  Future<String> reject(AppDatabase db) async {
    final ops = await db.outbox.byStatus(OutboxStatus.pending);
    for (final op in ops) {
      await db.outbox.markRejected(op.opId, reason: 'permission_denied');
    }
    return ops.first.opId;
  }

  final day = DateTime.utc(2026, 3, 1);

  test('ghi chú: bỏ lần sửa thì ghi chú của máy chủ về lại, không biến mất', () async {
    final d = device();
    final note = await d.notes.create(const NoteDocument(id: '', title: 'Gốc', blocks: []));
    await d.sync();
    await d.notes.save((await d.notes.load(note.id)).copyWith(title: 'Sửa bị từ chối'));

    await d.rejected.discard(await reject(d.db));
    await d.sync();

    expect((await d.db.notes.byId(note.id))?.doc.title, 'Gốc');
    expect((await d.db.outbox.counts()).total, 0);
  });

  test('ghi chú: giữ bản của tôi thành ghi chú mới, ghi chú của máy chủ vẫn còn', () async {
    final d = device();
    final note = await d.notes.create(const NoteDocument(id: '', title: 'Gốc', blocks: []));
    await d.sync();
    await d.notes.save((await d.notes.load(note.id)).copyWith(title: 'Của tôi'));

    expect(await d.rejected.keepAsNewNote(await reject(d.db)), 'moi');
    await d.sync();

    expect((await d.db.notes.byId(note.id))?.doc.title, 'Gốc');
    expect((await d.db.notes.byId('moi'))?.doc.title, 'Của tôi');
  });

  test('sự kiện, việc, thẻ: bỏ lần sửa thì về đúng bản máy chủ', () async {
    final d = device();
    await d.events.createEvent(CalendarEvent.allDay(id: 'e', title: 'Họp', startDate: day));
    await d.tasks.create(DayTask.dated(id: 'k', title: 'Việc', dueDate: day));
    final tag = await d.tags.create('thẻ', 1);
    await d.sync();

    await d.events.updateEvent((await d.db.events.byId('e'))!.copyWith(title: 'Họp (sửa)'));
    await d.rejected.discard(await reject(d.db));
    await d.tasks.update((await d.db.tasks.byId('k'))!.copyWith(title: 'Việc (sửa)'));
    await d.rejected.discard(await reject(d.db));
    await d.tags.update(tag.id, name: 'thẻ (sửa)', colorIndex: 2);
    await d.rejected.discard(await reject(d.db));
    await d.sync();

    expect((await d.db.events.byId('e'))?.title, 'Họp');
    expect((await d.db.tasks.byId('k'))?.title, 'Việc');
    expect((await d.db.tags.all()).single.name, 'thẻ');
  });

  test('sự kiện, việc, thẻ tạo mới bị từ chối: bỏ thì không còn trên máy', () async {
    final d = device();
    await d.events.createEvent(CalendarEvent.allDay(id: 'e', title: 'Họp', startDate: day));
    await d.rejected.discard(await reject(d.db));
    await d.tasks.create(DayTask.dated(id: 'k', title: 'Việc', dueDate: day));
    await d.rejected.discard(await reject(d.db));
    await d.tags.create('thẻ', 1);
    await d.rejected.discard(await reject(d.db));
    await d.sync();

    expect(await d.db.events.byId('e'), isNull);
    expect(await d.db.tasks.byId('k'), isNull);
    expect(await d.db.tags.all(), isEmpty);
  });
}
