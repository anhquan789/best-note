import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';
import 'sync_coordinator_test.dart' show FakeScheduler;

/// Review Q189: ghi ở không gian chung phải được đẩy ở lượt kế tiếp (không chờ `pullEvery`), và trạng thái tính cả thao tác chờ của không gian khác.
void main() {
  late AppDatabase db;
  late FakeScheduler sched;
  late SyncCoordinator coord;
  var pulls = 0;
  var otherPending = 0;
  var now = DateTime.utc(2026, 12, 25, 8);

  SyncCoordinator make() => SyncCoordinator(
        engine: SyncEngine(db: db, gateway: FakeRemoteGateway(), now: () => now, jitter: () => 1),
        db: db,
        now: () => now,
        scheduler: sched,
        online: true,
        pull: () async => pulls++,
        otherPending: () async => otherPending,
      );

  setUp(() {
    db = memoryDb();
    sched = FakeScheduler();
    pulls = 0;
    otherPending = 0;
    now = DateTime.utc(2026, 12, 25, 8);
    coord = make();
  });
  tearDown(() => coord.dispose());

  test('ghi thường trong vòng pullEvery sau lượt kéo trước: không kéo lại (giữ giãn cách)', () async {
    await coord.syncNow();
    expect(pulls, 1);
    now = now.add(const Duration(seconds: 10));
    coord.onLocalWrite();
    await sched.fire();
    await Future<void>.delayed(Duration.zero);
    expect(pulls, 1);
  });

  test('ghi ở KHÔNG GIAN CHUNG trong vòng pullEvery: lượt kế tiếp vẫn chạy pull (hub đẩy không gian đó)', () async {
    await coord.syncNow();
    expect(pulls, 1);
    now = now.add(const Duration(seconds: 10));
    coord.onLocalWrite(shared: true);
    await sched.fire();
    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    expect(pulls, 2);
  });

  test('còn thao tác chờ ở không gian khác thì trạng thái là pending (không báo đã đồng bộ) và cộng vào số đếm', () async {
    otherPending = 3;
    await coord.syncNow();
    expect(coord.status.mode, SyncMode.pending);
    expect(coord.status.pending, 3);
    otherPending = 0;
    await coord.refresh();
    expect(coord.status.mode, SyncMode.synced);
  });

  test('refresh cũng tính thao tác chờ của không gian khác cộng với DB gốc', () async {
    await db.outbox.enqueue(OutboxOp(opId: 'o1', entity: 'note', entityId: 'n1', kind: OutboxKind.update, payload: '{}', baseRevision: 0, createdAt: now));
    otherPending = 2;
    await coord.refresh();
    expect(coord.status.pending, 3);
  });
}
