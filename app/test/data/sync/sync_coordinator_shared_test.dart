import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:drift/drift.dart' show ApplyInterceptor, QueryExecutor, QueryInterceptor;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';
import 'sync_coordinator_test.dart' show FakeScheduler;

/// Review Q189: ghi ở không gian chung phải được đẩy ở lượt kế tiếp (không chờ `pullEvery`), và trạng thái tính cả thao tác chờ của không gian khác.
void main() {
  late AppDatabase db;
  late FakeScheduler sched;
  late SyncCoordinator coord;
  var pulls = 0;
  var now = DateTime.utc(2026, 12, 25, 8);

  SyncCoordinator make() => SyncCoordinator(
        engine: SyncEngine(db: db, gateway: FakeRemoteGateway(), now: () => now, jitter: () => 1),
        db: db,
        now: () => now,
        scheduler: sched,
        online: true,
        pull: () async => pulls++,
        includeOtherWorkspaces: true,
      );

  Future<void> seedElsewhere(int n) async {
    final w1 = AppDatabase.view(db, 'w1');
    for (var i = 0; i < n; i++) {
      await w1.outbox.enqueue(OutboxOp(opId: 'x$i', entity: 'note', entityId: 'x$i', kind: OutboxKind.update, payload: '{}', baseRevision: 0, createdAt: now));
    }
  }

  setUp(() {
    db = memoryDb();
    sched = FakeScheduler();
    pulls = 0;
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
    await seedElsewhere(3);
    await coord.syncNow();
    expect(coord.status.mode, SyncMode.pending);
    expect(coord.status.pending, 3);
    for (var i = 0; i < 3; i++) {
      await AppDatabase.view(db, 'w1').outbox.removeForEntity('note', 'x$i');
    }
    await coord.refresh();
    expect(coord.status.mode, SyncMode.synced);
  });

  test('refresh cũng tính thao tác chờ của không gian khác cộng với DB gốc', () async {
    await db.outbox.enqueue(OutboxOp(opId: 'o1', entity: 'note', entityId: 'n1', kind: OutboxKind.update, payload: '{}', baseRevision: 0, createdAt: now));
    await seedElsewhere(2);
    await coord.refresh();
    expect(coord.status.pending, 3);
  });

  test('countsWithElsewhere: một truy vấn trả số đếm của chính không gian và số chờ ở không gian khác', () async {
    await db.outbox.enqueue(OutboxOp(opId: 'o1', entity: 'note', entityId: 'n1', kind: OutboxKind.update, payload: '{}', baseRevision: 0, createdAt: now));
    await seedElsewhere(2);
    final w1 = AppDatabase.view(db, 'w1');
    await w1.outbox.markRejected('x0', reason: 'r');
    final c = await db.outbox.countsWithElsewhere();
    expect((c.own.pending, c.own.rejected, c.pendingElsewhere), (1, 0, 1), reason: 'x0 bị từ chối nên không tính là chờ');
    final v = await w1.outbox.countsWithElsewhere();
    expect((v.own.pending, v.own.rejected, v.pendingElsewhere), (1, 1, 1));
  });

  test('còn thao tác chờ ở không gian chung sau lượt chạy (đẩy lỗi tạm thời): tự hẹn thử lại, lùi gấp đôi, và lượt thử lại ép pull để hub đẩy', () async {
    await seedElsewhere(1);
    await coord.syncNow();
    expect(sched.active, contains(const Duration(seconds: 30)));
    final before = pulls;
    await sched.fire(upTo: const Duration(seconds: 30));
    for (var i = 0; i < 6; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    expect(pulls, before + 1, reason: 'lượt thử lại ép pull (hub đẩy không gian chung)');
    expect(sched.active, contains(const Duration(seconds: 60)), reason: 'còn chờ nên hẹn tiếp, lùi gấp đôi');
  });

  test('hết thao tác chờ ở không gian chung thì không hẹn thử lại; ngoại tuyến cũng không hẹn', () async {
    await coord.syncNow();
    expect(sched.active, isEmpty);
    await seedElsewhere(1);
    coord.onConnectivity(false);
    await coord.refresh();
    await coord.syncNow();
    expect(sched.active.where((d) => d >= const Duration(seconds: 30)), isEmpty);
  });

  test('refresh khi DB lỗi lúc đọc: bộ điều phối còn sống thì báo lỗi thật, đã hủy thì bỏ qua lặng lẽ', () async {
    final boom = _Boom();
    final d2 = AppDatabase(NativeDatabase.memory().interceptWith(boom));
    addTearDown(d2.close);
    final c2 = SyncCoordinator(engine: SyncEngine(db: d2, gateway: FakeRemoteGateway(), now: () => now, jitter: () => 1), db: d2, now: () => now, scheduler: FakeScheduler(), online: true);
    await c2.refresh();
    boom.on = true;
    await expectLater(c2.refresh(), throwsA(isA<StateError>()));
    c2.dispose();
    await c2.refresh();
  });
}

class _Boom extends QueryInterceptor {
  bool on = false;
  @override
  Future<List<Map<String, Object?>>> runSelect(QueryExecutor e, String statement, List<Object?> args) {
    if (on) throw StateError('DB đóng');
    return e.runSelect(statement, args);
  }
}
