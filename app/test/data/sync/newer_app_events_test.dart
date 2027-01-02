import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/calendar/offline_queue.dart';
import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/data/drift/drift_tasks_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/rejected_resolver.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Q388: sự kiện, việc do bản app MỚI HƠN ghi. Sửa một trường rồi đẩy lên chỉ được ghi trường đó: không xóa giá trị lạ, không thêm mặc định.
void main() {
  late InMemoryDocStore store;
  late AppDatabase db;
  var seq = 0;

  setUp(() async {
    store = InMemoryDocStore(checked: false); // tài liệu của app MỚI hơn có trường mà Rules hiện tại chưa liệt kê (Rules đi cùng bản mới sẽ cho)
    db = memoryDb();
    await FirestoreRemoteGateway(store: store, uid: 'u1').ensurePersonalWorkspace('Nhà');
  });

  OutboxRecorder rec() => OutboxRecorder(db, now: () => t0, newOpId: () => 'op${seq++}');
  Future<void> put(String path, Map<String, Object?> data) => store.commit([DocWrite.set('workspaces/p_u1/$path', {...data, 'updatedAt': serverTimestamp}, merge: false)]);
  Future<Map<String, Object?>> server(String path) async => {...(await store.get('workspaces/p_u1/$path'))!}..removeWhere((k, _) => k == 'updatedAt' || k == 'updatedBy' || k == 'opIds' || k == 'lastBumps');
  Future<void> pull() async => PullEngine(db: db, store: store, uid: 'u1').pull();
  Future<void> push() async {
    final r = await SyncEngine(db: db, gateway: FirestoreRemoteGateway(store: store, uid: 'u1'), now: () => t0, jitter: () => 0.5).syncOnce();
    expect((r.rejected, r.conflicts), (0, 0), reason: '${r.error}');
    expect((await db.outbox.counts()).total, 0, reason: '${r.error}');
  }

  /// Giá trị bản này không hiểu, nằm trong trường nó biết.
  final odd = <String, Object?>{
    'reminders': [10, {'kind': 'email', 'minutes': 60}],
    'attendees': ['An', {'email': 'x@y.example'}],
    'rrule': 'FREQ=HOURLY;INTERVAL=2',
  };

  Map<String, Object?> event() => {'title': 'Họp', 'allDay': true, 'startDate': '2026-03-02', 'endDate': '2026-03-02', 'revision': 1, 'purged': false, 'priority': 'urgent', ...odd};
  Map<String, Object?> task() => {'title': 'Việc', 'done': false, 'dueDate': '2026-03-02', 'revision': 1, 'purged': false, 'priority': 'urgent', 'repeat': {'every': 'week'}};

  test('sửa tên sự kiện: trường lạ và giá trị lạ của bản mới còn nguyên', () async {
    await put('events/e', event());
    await pull();
    final repo = DriftCalendarRepository(db, outbox: rec(), timeZone: () => 'UTC');
    await repo.updateEvent((await db.events.byId('e'))!.copyWith(title: 'Họp nhóm'));
    await push();
    expect(await server('events/e'), {...event(), 'title': 'Họp nhóm', 'revision': 2});
  });

  test('đánh dấu xong việc: trường lạ còn nguyên, không thêm mặc định', () async {
    await put('tasks/k', task());
    await pull();
    final repo = DriftTasksRepository(db, outbox: rec(), timeZone: () => 'UTC');
    await repo.update((await db.tasks.byId('k'))!.copyWith(done: true));
    await push();
    expect(await server('tasks/k'), {...task(), 'done': true, 'revision': 2});
  });

  test('thao tác sửa không mang tên, màu vẫn hiện đúng ở hàng đợi', () async {
    await put('events/e', {...event(), 'colorIndex': 3});
    await put('tasks/k', task());
    await pull();
    await DriftCalendarRepository(db, outbox: rec(), timeZone: () => 'UTC').updateEvent((await db.events.byId('e'))!.copyWith(location: 'Phòng 2'));
    final tasks = DriftTasksRepository(db, outbox: rec(), timeZone: () => 'UTC');
    await tasks.update((await db.tasks.byId('k'))!.copyWith(done: true));
    final ops = await db.outbox.unsentAll(limit: 10);
    expect([for (final o in ops) o.label], ['Họp', 'Việc']);
    final items = offlineItems(ops, titleOf: (_) => 'Họp', colorOf: (_) => 3);
    expect([items.single.title, items.single.colorIndex], ['Họp', 3]);
  });

  test('bị từ chối: màn xem và chữ sao chép vẫn có tên, dù chỉ đổi địa điểm hay đánh dấu xong', () async {
    await put('events/e', event());
    await put('tasks/k', task());
    await pull();
    await DriftCalendarRepository(db, outbox: rec(), timeZone: () => 'UTC').updateEvent((await db.events.byId('e'))!.copyWith(location: 'Phòng 2'));
    await DriftTasksRepository(db, outbox: rec(), timeZone: () => 'UTC').update((await db.tasks.byId('k'))!.copyWith(done: true));
    for (final op in await db.outbox.byStatus(OutboxStatus.pending)) {
      await db.outbox.markRejected(op.opId, reason: 'permission');
    }
    final listed = await db.outbox.byStatus(OutboxStatus.rejected);
    final resolver = RejectedResolver(db, recorder: rec(), now: () => t0, newId: () => 'n');
    expect([for (final r in listed) (await resolver.load(r.opId))!.title], ['Họp', 'Việc']);
    expect(await resolver.copyText(listed.first.opId), 'Họp\nPhòng 2');
  });
}
