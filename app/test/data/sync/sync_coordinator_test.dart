
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Bộ hẹn giờ giả: không dùng thời gian thật, test tự tua.
class FakeScheduler implements SyncScheduler {
  final timers = <_T>[];

  @override
  SyncTimer schedule(Duration delay, void Function() callback) {
    final t = _T(delay, callback);
    timers.add(t);
    return t;
  }

  List<Duration> get active => [for (final t in timers) if (!t.cancelled && !t.fired) t.delay];

  /// Chạy hết bộ hẹn đang chờ có thời gian <= [upTo] (theo thứ tự thời gian).
  Future<void> fire({Duration upTo = const Duration(days: 1)}) async {
    final due = timers.where((t) => !t.cancelled && !t.fired && t.delay <= upTo).toList()..sort((a, b) => a.delay.compareTo(b.delay));
    for (final t in due) {
      t.fired = true;
      t.callback();
    }
    await Future<void>.delayed(Duration.zero);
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
  var now = DateTime.utc(2026, 11, 20, 8);
  late AppDatabase db;
  late FakeRemoteGateway gateway;
  late FakeScheduler sched;
  late SyncCoordinator coord;
  late List<SyncStatus> seen;

  OutboxOp op(String id, {String entityId = 'n1', int base = 0}) => OutboxOp(opId: id, entity: 'note', entityId: entityId, kind: OutboxKind.update, payload: '{}', baseRevision: base, createdAt: t0);

  Future<void> settle() async {
    for (var i = 0; i < 6; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  Future<void> start({bool online = true}) async {
    coord = SyncCoordinator(engine: SyncEngine(db: db, gateway: gateway, now: () => now, jitter: () => 1), db: db, now: () => now, scheduler: sched, online: online);
    seen = [];
    coord.changes.listen(seen.add);
    await coord.refresh();
  }

  setUp(() {
    now = DateTime.utc(2026, 11, 20, 8);
    db = memoryDb();
    gateway = FakeRemoteGateway();
    sched = FakeScheduler();
  });

  tearDown(() => coord.dispose());

  group('trạng thái ban đầu', () {
    test('hàng đợi rỗng và có mạng: đã đồng bộ', () async {
      await start();
      expect(coord.status.mode, SyncMode.synced);
      expect((coord.status.pending, coord.status.conflicts, coord.status.rejected), (0, 0, 0));
    });

    test('còn thao tác chờ: chờ gửi, đếm đúng theo loại', () async {
      await db.outbox.enqueue(op('a'));
      await db.outbox.enqueue(op('b', entityId: 'n2'));
      await db.outbox.enqueue(op('c', entityId: 'n3'));
      await db.outbox.markConflict('b', remotePayload: '{}');
      await db.outbox.markRejected('c', reason: 'x');
      await start();
      expect((coord.status.mode, coord.status.pending, coord.status.conflicts, coord.status.rejected), (SyncMode.pending, 1, 1, 1));
    });

    test('không có mạng: ngoại tuyến, kèm số thao tác đang chờ', () async {
      await db.outbox.enqueue(op('a'));
      await start(online: false);
      expect((coord.status.mode, coord.status.pending), (SyncMode.offline, 1));
    });

    test('chỉ còn xung đột/bị từ chối (không còn gì chờ gửi) vẫn là "chờ xử lý", không phải "đã đồng bộ"', () async {
      await db.outbox.enqueue(op('a'));
      await db.outbox.markConflict('a', remotePayload: '{}');
      await start();
      expect(coord.status.mode, SyncMode.pending);
    });
  });

  group('kích hoạt', () {
    test('ghi cục bộ: gom trong cửa sổ chờ (debounce) — nhiều lần ghi chỉ một lượt đồng bộ', () async {
      await start();
      await db.outbox.enqueue(op('a'));
      coord.onLocalWrite();
      coord.onLocalWrite();
      coord.onLocalWrite();
      expect(sched.active, [const Duration(seconds: 2)], reason: 'chỉ còn một hẹn giờ (các hẹn trước bị hủy)');
      expect(gateway.pushAttempts, 0, reason: 'chưa tới giờ');
      await sched.fire();
      await settle();
      expect(gateway.applied.map((o) => o.opId), ['a']);
      expect(coord.status.mode, SyncMode.synced);
      expect(coord.status.lastSyncedAt, now);
    });

    test('có mạng trở lại: đồng bộ NGAY, không đợi cửa sổ chờ', () async {
      await db.outbox.enqueue(op('a'));
      await start(online: false);
      expect(gateway.pushAttempts, 0);
      coord.onConnectivity(true);
      await settle();
      expect(gateway.applied.map((o) => o.opId), ['a']);
      expect(coord.status.mode, SyncMode.synced);
    });

    test('mất mạng: hủy hẹn giờ, không gọi máy chủ, chuyển sang ngoại tuyến', () async {
      await start();
      await db.outbox.enqueue(op('a'));
      coord.onLocalWrite();
      coord.onConnectivity(false);
      expect(sched.active, isEmpty);
      expect(coord.status.mode, SyncMode.offline);
      await sched.fire();
      await settle();
      expect(gateway.pushAttempts, 0);
    });

    test('ghi cục bộ khi đang ngoại tuyến: không hẹn giờ, không gọi máy chủ', () async {
      await start(online: false);
      await db.outbox.enqueue(op('a'));
      coord.onLocalWrite();
      expect(sched.active, isEmpty);
      expect(gateway.pushAttempts, 0);
    });

    test('mở lại app: đồng bộ khi có mạng, không làm gì khi ngoại tuyến', () async {
      await db.outbox.enqueue(op('a'));
      await start(online: false);
      coord.onAppResumed();
      await settle();
      expect(gateway.pushAttempts, 0);
      coord.onConnectivity(true);
      await settle();
      await db.outbox.enqueue(op('b', entityId: 'n2'));
      coord.onAppResumed();
      await settle();
      expect(gateway.applied.map((o) => o.opId), ['a', 'b']);
    });

    test('bấm "Gửi ngay": chạy ngay khi có mạng và trả báo cáo; ngoại tuyến thì không gọi máy chủ', () async {
      await db.outbox.enqueue(op('a'));
      await start();
      final r = await coord.syncNow();
      expect(r?.pushed, 1);
      coord.onConnectivity(false);
      await db.outbox.enqueue(op('b', entityId: 'n2'));
      expect(await coord.syncNow(), isNull);
      expect(gateway.pushAttempts, 1);
    });
  });

  group('trong lúc đồng bộ', () {
    test('có thao tác mới được ghi LÚC đang chạy thì chạy thêm một lượt sau đó (không bỏ sót)', () async {
      await db.outbox.enqueue(op('a'));
      await start();
      final first = coord.syncNow();
      await db.outbox.enqueue(op('b', entityId: 'n2'));
      coord.onConnectivity(true); // kích hoạt chồng lên lượt đang chạy
      await first;
      await settle();
      expect(gateway.applied.map((o) => o.opId), ['a', 'b']);
      expect(coord.status.mode, SyncMode.synced);
    });

    test('trạng thái đi qua "đang đồng bộ" rồi "đã đồng bộ"', () async {
      await db.outbox.enqueue(op('a'));
      await start();
      await coord.syncNow();
      await settle();
      expect(seen.map((s) => s.mode), containsAllInOrder([SyncMode.syncing, SyncMode.synced]));
    });
  });

  group('lỗi và thử lại', () {
    test('lỗi mạng giữa chừng: trạng thái lỗi, thao tác còn nguyên và hẹn giờ thử lại đúng giờ lùi thời gian', () async {
      await db.outbox.enqueue(op('a'));
      gateway.online = false;
      await start();
      await coord.syncNow();
      await settle();
      expect((coord.status.mode, coord.status.pending), (SyncMode.error, 1));
      expect(sched.active, [const Duration(seconds: 5)], reason: 'backoff lần 1 = 5 giây');
    });

    test('tới giờ hẹn thì tự thử lại và thành công', () async {
      await db.outbox.enqueue(op('a'));
      gateway.failNext(1);
      await start();
      await coord.syncNow();
      await settle();
      expect(coord.status.mode, SyncMode.error);
      now = now.add(const Duration(seconds: 5));
      await sched.fire();
      await settle();
      expect(coord.status.mode, SyncMode.synced);
      expect(gateway.applied.map((o) => o.opId), ['a']);
    });

    test('"Thử lại"/"Gửi ngay" của người dùng bỏ qua thời gian chờ lùi: thử NGAY dù chưa tới giờ hẹn', () async {
      await db.outbox.enqueue(op('a'));
      gateway.online = false;
      await start();
      await coord.syncNow();
      await settle();
      expect(coord.status.mode, SyncMode.error);
      gateway.online = true; // chưa tua giờ: còn 5 giây mới tới giờ hẹn
      final r = await coord.syncNow();
      expect(r?.pushed, 1);
      expect(coord.status.mode, SyncMode.synced);
    });

    test('xung đột: không phải lỗi; trạng thái "chờ xử lý" với số xung đột, không hẹn thử lại', () async {
      gateway.setServer('note', 'n1', revision: 5, payload: '{}');
      await db.outbox.enqueue(op('a', base: 1));
      await start();
      await coord.syncNow();
      await settle();
      expect((coord.status.mode, coord.status.conflicts, coord.status.pending), (SyncMode.pending, 1, 0));
      expect(sched.active, isEmpty);
    });

    test('bị từ chối: trạng thái "chờ xử lý" với số bị từ chối', () async {
      gateway.revokeAccess('note', 'n1');
      await db.outbox.enqueue(op('a'));
      await start();
      await coord.syncNow();
      await settle();
      expect((coord.status.mode, coord.status.rejected), (SyncMode.pending, 1));
    });
  });

  test('dispose: hủy hẹn giờ, đóng luồng, các kích hoạt sau đó không làm gì và không ném lỗi', () async {
    await start();
    await db.outbox.enqueue(op('a'));
    coord.onLocalWrite();
    coord.dispose();
    expect(sched.active, isEmpty);
    coord.onLocalWrite();
    coord.onConnectivity(true);
    coord.onAppResumed();
    expect(await coord.syncNow(), isNull);
    expect(gateway.pushAttempts, 0);
  });
}
