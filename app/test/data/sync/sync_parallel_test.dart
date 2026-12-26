import 'dart:math';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';
import 'sync_coordinator_test.dart' show FakeScheduler;

/// Q298: gửi song song vài ghi chú KHÁC NHAU cho nhanh, không đổi thứ tự thư mục/thẻ trước ghi chú và không đổi cách xử lý đứt mạng.
class _Gateway implements RemoteGateway {
  final inner = FakeRemoteGateway();
  var active = 0, peak = 0;
  final log = <String>[];
  final unreachable = <String>{};

  @override
  Future<PushResult> push(OutboxOp op) async {
    active++;
    peak = max(peak, active);
    log.add('+${op.opId}');
    try {
      await Future<void>.delayed(const Duration(milliseconds: 5));
      if (unreachable.contains(op.opId)) throw const RemoteUnavailable();
      return await inner.push(op);
    } finally {
      active--;
      log.add('-${op.opId}');
    }
  }
}

void main() {
  final now = DateTime.utc(2026, 12, 27, 8);
  late AppDatabase db;
  late _Gateway g;

  setUp(() {
    db = memoryDb();
    g = _Gateway();
  });
  tearDown(() => db.close());

  SyncEngine engine() => SyncEngine(db: db, gateway: g, now: () => now, jitter: () => 1);
  Future<void> enqueue(String id, {String entity = 'note'}) => db.outbox.enqueue(OutboxOp(opId: id, entity: entity, entityId: 'e$id', kind: OutboxKind.update, payload: '{}', baseRevision: 0, createdAt: t0));

  test('nhiều ghi chú: gửi song song tối đa 6, ba cái đầu lần lượt để thăm dò mạng, không sót không trùng', () async {
    for (var i = 0; i < 40; i++) {
      await enqueue('n$i');
    }
    final r = await engine().syncOnce();
    expect((r.pushed, (await db.outbox.counts()).total), (40, 0));
    expect(g.peak, 6);
    expect(g.inner.applied.map((o) => o.opId).toSet(), hasLength(40));
    expect(g.log.take(6), ['+n0', '-n0', '+n1', '-n1', '+n2', '-n2']);
  });

  test('thư mục và thẻ là rào chắn: xong hết phần trước mới gửi, gửi xong mới tới ghi chú sau', () async {
    for (var i = 0; i < 10; i++) {
      await enqueue('a$i');
    }
    await enqueue('f', entity: 'folder');
    await enqueue('t', entity: 'tag');
    for (var i = 0; i < 10; i++) {
      await enqueue('b$i');
    }
    await engine().syncOnce();
    int at(String e) => g.log.indexOf(e);
    for (var i = 0; i < 10; i++) {
      expect(at('-a$i'), lessThan(at('+f')));
      expect(at('+b$i'), greaterThan(at('-t')));
    }
    expect(at('-f'), lessThan(at('+t')));
  });

  test('đứt mạng giữa một đợt song song: cái đã tới được ghi nhận, cái lỗi hẹn thử lại, phần sau chưa bị đụng', () async {
    for (var i = 0; i < 20; i++) {
      await enqueue('n$i');
    }
    g.unreachable.add('n5');
    final r = await engine().syncOnce();
    expect((r.stoppedOffline, r.failed), (true, 1));
    final left = {for (final o in await db.outbox.ready(DateTime.utc(2100))) o.opId: o.attempts};
    expect(left['n5'], 1);
    expect(left.keys, isNot(contains('n3')), reason: 'cùng đợt, đã tới máy chủ');
    expect(left.keys, isNot(contains('n8')), reason: 'cùng đợt, đã tới máy chủ');
    expect(left['n9'], 0, reason: 'đợt sau chưa gửi');
    expect(r.pushed, 8);
  });

  test('báo tiến độ trong lúc đẩy: số chờ giảm dần', () async {
    for (var i = 0; i < 20; i++) {
      await enqueue('n$i');
    }
    final seen = <int>[];
    final e = engine()..onProgress = () async => seen.add((await db.outbox.counts()).pending);
    await e.syncOnce();
    expect(seen, [19, 18, 17, 11, 5]);
  });

  test('bộ điều phối đưa số chờ giảm dần ra màn hình khi đang đồng bộ', () async {
    for (var i = 0; i < 20; i++) {
      await enqueue('n$i');
    }
    final coord = SyncCoordinator(engine: engine(), db: db, now: () => now, scheduler: FakeScheduler(), online: true);
    final seen = <int>[];
    coord.changes.listen((s) {
      if (s.mode == SyncMode.syncing) seen.add(s.pending);
    });
    await coord.syncNow();
    await Future<void>.delayed(Duration.zero);
    expect(seen, [20, 19, 18, 17, 11, 5]);
    expect(coord.status.pending, 0);
    coord.dispose();
  });
}
