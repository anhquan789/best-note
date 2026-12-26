import 'package:best_note/core/services/connectivity_service.dart';
import 'package:best_note/core/services/fake_connectivity_service.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:best_note/data/sync/sync_policy.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

class _Sched implements SyncScheduler {
  final timers = <_T>[];
  @override
  SyncTimer schedule(Duration delay, void Function() callback) {
    final t = _T(delay, callback);
    timers.add(t);
    return t;
  }

  Future<void> fire() async {
    for (final t in timers.where((t) => !t.cancelled && !t.fired).toList()) {
      t.fired = true;
      t.callback();
    }
    await Future<void>.delayed(Duration.zero);
  }
}

class _T implements SyncTimer {
  _T(this.delay, this.callback);
  final Duration delay;
  final void Function() callback;
  bool cancelled = false, fired = false;
  @override
  void cancel() => cancelled = true;
}

void main() {
  final now = DateTime.utc(2026, 11, 20, 8);
  late AppDatabase db;
  late FakeRemoteGateway gateway;
  late _Sched sched;
  late SyncCoordinator coord;
  var gate = SyncGate.allow;

  OutboxOp op(String id) => OutboxOp(opId: id, entity: 'note', entityId: 'n1', kind: OutboxKind.update, payload: '{}', baseRevision: 0, createdAt: t0);

  Future<void> settle() async {
    for (var i = 0; i < 6; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  Future<void> start({bool online = true}) async {
    coord = SyncCoordinator(engine: SyncEngine(db: db, gateway: gateway, now: () => now, jitter: () => 1), db: db, now: () => now, scheduler: sched, online: online, gate: () => gate);
    await coord.refresh();
  }

  setUp(() {
    db = memoryDb();
    gateway = FakeRemoteGateway();
    sched = _Sched();
    gate = SyncGate.allow;
  });

  tearDown(() => coord.dispose());

  test('cổng chờ Wi-Fi: ghi cục bộ không gọi máy chủ, thay đổi vẫn giữ lại (chờ gửi)', () async {
    gate = SyncGate.waitWifi;
    await start();
    await db.outbox.enqueue(op('a'));
    coord.onLocalWrite();
    await sched.fire();
    await settle();
    expect(gateway.pushAttempts, 0);
    expect(coord.status.mode, SyncMode.pending);
    expect(coord.status.pending, 1);
  });

  test('cổng tạm dừng: có mạng trở lại và mở lại app cũng không gửi', () async {
    gate = SyncGate.paused;
    await db.outbox.enqueue(op('a'));
    await start(online: false);
    coord.onConnectivity(true);
    coord.onAppResumed();
    await settle();
    expect(gateway.pushAttempts, 0);
    expect(coord.status.mode, SyncMode.pending);
  });

  test('đổi chính sách sang cho phép (onPolicyChanged): gửi ngay những thay đổi đã giữ lại', () async {
    gate = SyncGate.waitWifi;
    await start();
    await db.outbox.enqueue(op('a'));
    coord.onLocalWrite();
    await sched.fire();
    await settle();
    expect(gateway.pushAttempts, 0);
    gate = SyncGate.allow;
    coord.onPolicyChanged();
    await settle();
    expect(gateway.applied.map((o) => o.opId), ['a']);
    expect(coord.status.mode, SyncMode.synced);
  });

  test('đổi chính sách sang vẫn chặn: không gửi, trạng thái chờ gửi, hủy hẹn giờ đang chờ', () async {
    await start();
    await db.outbox.enqueue(op('a'));
    coord.onLocalWrite();
    gate = SyncGate.paused;
    coord.onPolicyChanged();
    await sched.fire();
    await settle();
    expect(gateway.pushAttempts, 0);
    expect(coord.status.mode, SyncMode.pending);
  });

  test('"Gửi ngay" do người dùng bấm bỏ qua cổng (hành động chủ động)', () async {
    gate = SyncGate.waitWifi;
    await db.outbox.enqueue(op('a'));
    await start();
    final report = await coord.syncNow();
    expect(report, isNotNull);
    expect(gateway.applied.map((o) => o.opId), ['a']);
  });

  test('không có mạng thì vẫn là ngoại tuyến dù cổng nói gì', () async {
    gate = SyncGate.waitOnline;
    await db.outbox.enqueue(op('a'));
    await start(online: false);
    expect(coord.status.mode, SyncMode.offline);
  });

  group('loại mạng (NetworkKind)', () {
    test('kindFrom: Wi-Fi/Ethernet = wifi; chỉ di động = cellular; không có = none; kết nối "khác" tính là di động (thận trọng với dữ liệu)', () {
      expect(networkKindFrom([ConnectivityResult.wifi]), NetworkKind.wifi);
      expect(networkKindFrom([ConnectivityResult.ethernet]), NetworkKind.wifi);
      expect(networkKindFrom([ConnectivityResult.mobile, ConnectivityResult.wifi]), NetworkKind.wifi);
      expect(networkKindFrom([ConnectivityResult.mobile]), NetworkKind.cellular);
      expect(networkKindFrom([ConnectivityResult.other]), NetworkKind.cellular);
      expect(networkKindFrom([ConnectivityResult.vpn]), NetworkKind.cellular);
      expect(networkKindFrom([ConnectivityResult.none]), NetworkKind.none);
      expect(networkKindFrom(const []), NetworkKind.none);
    });

    test('FakeConnectivityService.setKind: kind() và onKindChanged đúng; kind khác none = có mạng', () async {
      final s = FakeConnectivityService(online: true);
      expect(await s.kind(), NetworkKind.wifi);
      final seen = <NetworkKind>[];
      final sub = s.onKindChanged.listen(seen.add);
      s.setKind(NetworkKind.cellular);
      s.setKind(NetworkKind.cellular);
      s.setKind(NetworkKind.none);
      await Future<void>.delayed(Duration.zero);
      expect(seen, [NetworkKind.cellular, NetworkKind.none]);
      expect(await s.isOnline(), isFalse);
      s.setOnline(true);
      expect(await s.kind(), NetworkKind.wifi);
      await sub.cancel();
    });
  });
}
