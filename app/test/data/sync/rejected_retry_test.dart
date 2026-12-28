import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/rejected_resolver.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Q401: mục bị từ chối gửi lại được khi nguyên nhân có thể đã hết, đúng thứ tự cùng các lần sửa sau.
void main() {
  late InMemoryDocStore store;
  late AppDatabase db;
  late DriftCalendarRepository events;
  late RejectedResolver resolver;
  var seq = 0;

  Future<void> push() => SyncEngine(db: db, gateway: FirestoreRemoteGateway(store: store, uid: 'u1'), now: () => t0, jitter: () => 0.5).syncOnce();
  Future<CalendarEvent> event() async => (await db.events.byId('e'))!;
  Future<Object?> serverTitle() async => (await store.get('workspaces/p_u1/events/e'))?['title'];

  setUp(() async {
    store = InMemoryDocStore();
    await FirestoreRemoteGateway(store: store, uid: 'u1').ensurePersonalWorkspace('Nhà');
    db = memoryDb();
    OutboxRecorder rec() => OutboxRecorder(db, now: () => t0, newOpId: () => 'op${seq++}');
    events = DriftCalendarRepository(db, outbox: rec(), timeZone: () => 'UTC');
    resolver = RejectedResolver(db, recorder: rec(), now: () => t0, newId: () => 'n');
    await events.createEvent(CalendarEvent.allDay(id: 'e', title: 'Họp', startDate: DateTime.utc(2026, 3, 1)));
    await push();
  });

  Future<String> rejected(String reason) async {
    await events.updateEvent((await event()).copyWith(title: 'Lần một'));
    final op = (await db.outbox.byStatus(OutboxStatus.pending)).single.opId;
    await db.outbox.markRejected(op, reason: reason);
    return op;
  }

  test('gửi lại cùng các lần sửa sau, đúng thứ tự; bấm hai lần không gửi đôi', () async {
    final op = await rejected('permission_denied');
    await events.updateEvent((await event()).copyWith(location: 'Phòng 2'));
    await push();
    expect(await serverTitle(), 'Họp', reason: 'mục bị từ chối chặn lần sửa sau');

    await resolver.retry(op);
    await resolver.retry(op);
    await push();

    final doc = (await store.get('workspaces/p_u1/events/e'))!;
    expect((doc['title'], doc['location'], doc['revision']), ('Lần một', 'Phòng 2', 3));
    expect((await db.outbox.counts()).total, 0);
  });

  test('gửi lại mà vẫn bị từ chối: mục còn nguyên với lý do mới', () async {
    final op = await rejected('unexpected_error');
    await store.seed([DocWrite.set('workspaces/p_u1/events/e', {'purged': true, 'updatedAt': t0})]);

    await resolver.retry(op);
    await push();

    final left = (await db.outbox.byStatus(OutboxStatus.rejected)).single;
    expect((left.opId, left.lastError), (op, 'event_purged'));
    expect((await resolver.load(op))!.canRetry, isFalse);
  });

  test('lần sửa sau khi bấm gửi lại không gộp vào thao tác đã từng gửi', () async {
    final op = await rejected('unexpected_error');

    await resolver.retry(op);
    await events.updateEvent((await event()).copyWith(title: 'Lần hai'));

    expect(await db.outbox.byStatus(OutboxStatus.pending), hasLength(2));
    await push();
    expect(await serverTitle(), 'Lần hai');
  });

  test('nút chỉ có khi gửi lại có thể thành công', () async {
    final op = await rejected('permission_denied');
    for (final (reason, can) in [('permission_denied', true), ('invalid_data', true), ('unexpected_error', true), ('bad_payload:x', true), ('lý do lạ', true), ('event_purged', false), ('event_not_found', false), ('event_too_large', false), ('note_locked', false)]) {
      await db.outbox.markRejected(op, reason: reason);
      expect((await resolver.load(op))!.canRetry, can, reason: reason);
    }
  });
}
