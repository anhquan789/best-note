import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:best_note/data/sync/sync_policy.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';
import 'sync_coordinator_test.dart' show FakeScheduler;

/// Q308: kéo về lỗi khi mạng vẫn báo có thì tự thử lại (giãn dần), không để máy mới cài trống cho tới khi người dùng bấm.
void main() {
  final now = DateTime.utc(2026, 12, 27, 8);
  late AppDatabase db;
  late FakeRemoteGateway gateway;
  late FakeScheduler sched;
  late SyncCoordinator coord;
  Object? pullError;
  var pulls = 0;
  var eligible = true;
  var gate = SyncGate.allow;

  setUp(() {
    db = memoryDb();
    gateway = FakeRemoteGateway();
    sched = FakeScheduler();
    pullError = StateError('máy chủ lỗi tạm');
    pulls = 0;
    eligible = true;
    gate = SyncGate.allow;
    coord = SyncCoordinator(
      engine: SyncEngine(db: db, gateway: gateway, now: () => now, jitter: () => 1),
      db: db,
      now: () => now,
      scheduler: sched,
      online: true,
      eligible: () => eligible,
      gate: () => gate,
      pull: () async {
        pulls++;
        if (pullError != null) throw pullError!;
      },
    );
  });
  tearDown(() async {
    coord.dispose();
    await db.close();
  });

  Future<void> settle() async {
    for (var i = 0; i < 12; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  Future<void> fire() async {
    await sched.fire();
    await settle();
  }

  test('lỗi tạm: tự thử lại 5, 10, 20 giây; tối đa 15 phút; thành công thì về lại từ đầu', () async {
    await coord.syncNow();
    expect(sched.active, [const Duration(seconds: 5)]);
    await fire();
    expect((pulls, sched.active.single), (2, const Duration(seconds: 10)));
    await fire();
    expect(sched.active, [const Duration(seconds: 20)]);
    for (var i = 0; i < 10; i++) {
      await fire();
    }
    expect(sched.active, [const Duration(minutes: 15)]);
    pullError = null;
    await fire();
    expect(sched.active, isEmpty);
    expect(coord.status.mode, SyncMode.synced);
    pullError = StateError('lại lỗi');
    await coord.syncNow();
    expect(sched.active, [const Duration(seconds: 5)]);
  });

  test('lượt kế tiếp chắc chắn kéo dù lần kéo trước vừa mới thành công', () async {
    pullError = null;
    await coord.syncNow(); // thành công: bình thường một phút sau mới kéo lại
    pullError = StateError('x');
    coord.onAppResumed();
    await settle();
    expect(pulls, 2);
    pullError = null;
    await fire();
    expect(pulls, 3);
  });

  test('lỗi quyền: không tự thử lại', () async {
    pullError = const DocPermissionDenied();
    await coord.syncNow();
    expect(coord.status.mode, SyncMode.error);
    expect(sched.active, isEmpty);
  });

  test('ngoại tuyến, đăng xuất, chỉ Wi-Fi hay bị hủy thì bỏ hẹn', () async {
    Future<void> failing() async {
      eligible = true;
      gate = SyncGate.allow;
      coord.onConnectivity(true);
      await settle();
      expect(sched.active, hasLength(1));
    }

    await failing();
    coord.onConnectivity(false);
    await settle();
    expect(sched.active, isEmpty);
    await failing();
    eligible = false;
    coord.onPolicyChanged();
    await settle();
    expect(sched.active, isEmpty);
    await failing();
    gate = SyncGate.waitWifi;
    coord.onPolicyChanged();
    await settle();
    expect(sched.active, isEmpty);
    await coord.syncNow(); // người dùng bấm khi đang bị chính sách chặn: chạy một lần, không hẹn
    expect(sched.active, isEmpty);
    await failing();
    coord.dispose();
    expect(sched.active, isEmpty);
  });

  test('thao tác đẩy cũng đang chờ thử lại: chỉ một hẹn giờ, lấy cái sớm hơn', () async {
    gateway.failNext(1);
    await db.outbox.enqueue(OutboxOp(opId: 'a', entity: 'note', entityId: 'n1', kind: OutboxKind.update, payload: '{}', baseRevision: 0, createdAt: t0));
    pullError = null;
    await coord.syncNow();
    await settle();
    expect(sched.active, [const Duration(seconds: 5)]);
  });
}
