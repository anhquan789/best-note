import 'dart:io';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

void main() {
  var now = DateTime.utc(2026, 11, 20, 8);
  setUp(() => now = DateTime.utc(2026, 11, 20, 8));

  OutboxOp op(String id, {String entity = 'note', String entityId = 'n1', int base = 0}) =>
      OutboxOp(opId: id, entity: entity, entityId: entityId, kind: OutboxKind.update, payload: '{"op":"$id"}', baseRevision: base, createdAt: t0);

  SyncEngine engine(AppDatabase db, FakeRemoteGateway g) => SyncEngine(db: db, gateway: g, now: () => now, jitter: () => 1);

  group('chính sách lùi thời gian (backoff)', () {
    // (số lần đã thử, jitter 0..1, kỳ vọng giây)
    for (final (n, j, want) in [(1, 1.0, 5000), (2, 1.0, 10000), (3, 1.0, 20000), (4, 1.0, 40000), (8, 1.0, 640000), (9, 1.0, 900000), (30, 1.0, 900000), (1, 0.0, 2500), (2, 0.0, 5000), (30, 0.0, 450000)]) {
      test('lần thử thứ $n, jitter $j → $want ms (gốc 5 giây, nhân đôi mỗi lần, tối đa 15 phút; jitter 0 cho nửa thời gian)', () {
        expect(backoffDelay(n, jitter: j), Duration(milliseconds: want));
      });
    }

    test('số lần thử không hợp lệ (<= 0) coi như lần đầu, không sập', () {
      expect(backoffDelay(0, jitter: 1), const Duration(seconds: 5));
      expect(backoffDelay(-3, jitter: 1), const Duration(seconds: 5));
    });
  });

  group('đồng bộ một lượt', () {
    test('gửi hết theo thứ tự, hàng đợi rỗng, báo cáo đúng', () async {
      final db = memoryDb();
      final g = FakeRemoteGateway();
      for (final o in [op('a', entityId: 'n1'), op('b', entityId: 'n2'), op('c', entityId: 'n3')]) {
        await db.outbox.enqueue(o);
      }
      final r = await engine(db, g).syncOnce();
      expect(g.applied.map((o) => o.opId), ['a', 'b', 'c']);
      expect((await db.outbox.counts()).total, 0);
      expect((r.pushed, r.conflicts, r.rejected, r.failed, r.stoppedOffline), (3, 0, 0, 0, false));
    });

    test('thao tác cùng bản ghi được gửi đúng thứ tự (thao tác sau chỉ gửi khi thao tác trước xong) và revision nối tiếp', () async {
      final db = memoryDb();
      final g = FakeRemoteGateway();
      await db.outbox.enqueue(op('a1', base: 0));
      await db.outbox.enqueue(op('a2', base: 1));
      await db.outbox.enqueue(op('a3', base: 2));
      await engine(db, g).syncOnce();
      expect(g.applied.map((o) => o.opId), ['a1', 'a2', 'a3']);
      expect(g.revisionOf('note', 'n1'), 3);
    });

    test('mất mạng: thao tác giữ lại, tăng số lần thử, hẹn giờ lùi thời gian, DỪNG lượt (không đập vào mạng chết)', () async {
      final db = memoryDb();
      final g = FakeRemoteGateway()..online = false;
      await db.outbox.enqueue(op('a', entityId: 'n1'));
      await db.outbox.enqueue(op('b', entityId: 'n2'));
      final r = await engine(db, g).syncOnce();
      expect(g.pushAttempts, 1, reason: 'thất bại mạng đầu tiên thì dừng lượt');
      expect((r.pushed, r.failed, r.stoppedOffline), (0, 1, true));
      final ready = await db.outbox.ready(now.add(const Duration(days: 1)));
      final a = ready.firstWhere((o) => o.opId == 'a');
      expect((a.attempts, a.nextAttemptAt), (1, now.add(const Duration(seconds: 5))));
      expect((await db.outbox.counts()).pending, 2);
    });

    test('chưa tới giờ hẹn thì không gửi; tới giờ thì gửi và xong', () async {
      final db = memoryDb();
      final g = FakeRemoteGateway()..failNext(1);
      await db.outbox.enqueue(op('a'));
      final e = engine(db, g);
      await e.syncOnce();
      final tries = g.pushAttempts;
      now = now.add(const Duration(seconds: 4));
      await e.syncOnce();
      expect(g.pushAttempts, tries, reason: 'còn 1 giây nữa mới tới giờ hẹn');
      now = now.add(const Duration(seconds: 1));
      final r = await e.syncOnce();
      expect(r.pushed, 1);
      expect((await db.outbox.counts()).total, 0);
    });

    test('thất bại liên tiếp: thời gian chờ tăng dần theo số lần thử', () async {
      final db = memoryDb();
      final g = FakeRemoteGateway()..online = false;
      await db.outbox.enqueue(op('a'));
      final e = engine(db, g);
      final waits = <int>[];
      for (var i = 0; i < 4; i++) {
        await e.syncOnce();
        final o = (await db.outbox.ready(DateTime.utc(2100))).single;
        waits.add(o.nextAttemptAt!.difference(now).inSeconds);
        now = o.nextAttemptAt!;
      }
      expect(waits, [5, 10, 20, 40]);
    });

    test('mất mạng giữa chừng: thao tác đã gửi xong được ghi nhận, thao tác bị ngắt còn lại, thao tác chưa thử không bị đụng', () async {
      final db = memoryDb();
      final g = FakeRemoteGateway();
      await db.outbox.enqueue(op('a', entityId: 'n1'));
      await db.outbox.enqueue(op('b', entityId: 'n2'));
      await db.outbox.enqueue(op('c', entityId: 'n3'));
      g.failAfterPushes(1);
      final r = await engine(db, g).syncOnce();
      expect((r.pushed, r.failed, r.stoppedOffline), (1, 1, true));
      expect(g.applied.map((o) => o.opId), ['a']);
      final left = await db.outbox.ready(DateTime.utc(2100));
      expect(left.map((o) => (o.opId, o.attempts)), [('b', 1), ('c', 0)]);
    });

    test('gửi trùng gói do mất phản hồi: máy chủ chỉ áp dụng một lần, hàng đợi rỗng sau khi thử lại', () async {
      final db = memoryDb();
      final g = FakeRemoteGateway()..dropResponseNext(1);
      await db.outbox.enqueue(op('a'));
      final e = engine(db, g);
      await e.syncOnce();
      expect(g.applied, hasLength(1));
      expect((await db.outbox.counts()).pending, 1, reason: 'máy khách chưa biết đã thành công');
      now = now.add(const Duration(minutes: 1));
      final r = await e.syncOnce();
      expect(r.pushed, 1);
      expect(g.applied, hasLength(1), reason: 'không áp dụng lần hai');
      expect((await db.outbox.counts()).total, 0);
    });

    test('xung đột revision: vào danh sách chờ kèm bản máy chủ, chặn thao tác sau của bản ghi, KHÔNG chặn bản ghi khác', () async {
      final db = memoryDb();
      final g = FakeRemoteGateway()..setServer('note', 'n1', revision: 5, payload: '{"title":"Máy chủ"}');
      await db.outbox.enqueue(op('a1', entityId: 'n1', base: 2));
      await db.outbox.enqueue(op('a2', entityId: 'n1', base: 3));
      await db.outbox.enqueue(op('b1', entityId: 'n2', base: 0));
      final r = await engine(db, g).syncOnce();
      expect((r.pushed, r.conflicts), (1, 1));
      expect(g.applied.map((o) => o.opId), ['b1']);
      final c = (await db.outbox.byStatus(OutboxStatus.conflict)).single;
      expect((c.opId, c.remote), ('a1', '{"title":"Máy chủ","revision":5}'));
      expect((await db.outbox.ready(now)).where((o) => o.opId == 'a2'), isEmpty);
    });

    test('xử lý xong xung đột (đưa lại với revision mới) thì lượt sau gửi được cả chuỗi', () async {
      final db = memoryDb();
      final g = FakeRemoteGateway()..setServer('note', 'n1', revision: 5, payload: '{}');
      await db.outbox.enqueue(op('a1', base: 2));
      await db.outbox.enqueue(op('a2', base: 3));
      final e = engine(db, g);
      await e.syncOnce();
      await db.outbox.requeue('a1', baseRevision: 5);
      await db.outbox.requeue('a1', baseRevision: 5); // gọi hai lần không hại
      final r = await e.syncOnce();
      expect((r.pushed, r.conflicts), (1, 1));
      expect(g.applied.map((o) => o.opId), ['a1']);
      expect((await db.outbox.byStatus(OutboxStatus.conflict)).map((o) => o.opId), ['a2'], reason: 'a2 vẫn mang revision cũ (3) nên xung đột ngay trong lượt này, không bị gửi đè');
      expect((await db.outbox.counts()).pending, 0);
    });

    test('mất quyền: bị từ chối kèm lý do, chặn thao tác sau của bản ghi, bản ghi khác vẫn đi', () async {
      final db = memoryDb();
      final g = FakeRemoteGateway()..revokeAccess('note', 'n1');
      await db.outbox.enqueue(op('a1', entityId: 'n1'));
      await db.outbox.enqueue(op('a2', entityId: 'n1'));
      await db.outbox.enqueue(op('b1', entityId: 'n2'));
      final r = await engine(db, g).syncOnce();
      expect((r.pushed, r.rejected), (1, 1));
      final rej = (await db.outbox.byStatus(OutboxStatus.rejected)).single;
      expect(rej.opId, 'a1');
      expect(rej.lastError, isNotEmpty);
      expect(g.applied.map((o) => o.opId), ['b1']);
    });

    test('lỗi bất ngờ (không phải lỗi mạng) không làm sập bộ đồng bộ: ghi lỗi, lùi thời gian, dừng lượt', () async {
      final db = memoryDb();
      final g = FakeRemoteGateway()..throwUnexpectedNext('boom');
      await db.outbox.enqueue(op('a'));
      final r = await engine(db, g).syncOnce();
      expect((r.pushed, r.failed), (0, 1));
      final o = (await db.outbox.ready(DateTime.utc(2100))).single;
      expect(o.lastError, contains('boom'));
      expect(o.attempts, 1);
    });

    test('hai lượt chạy đồng thời dùng chung một lần chạy: mỗi thao tác chỉ được gửi một lần', () async {
      final db = memoryDb();
      final g = FakeRemoteGateway();
      for (var i = 0; i < 4; i++) {
        await db.outbox.enqueue(op('o$i', entityId: 'n$i'));
      }
      final e = engine(db, g);
      final results = await Future.wait([e.syncOnce(), e.syncOnce(), e.syncOnce()]);
      expect(g.pushAttempts, 4);
      expect(results.map((r) => r.pushed), everyElement(4));
    });

    test('hàng đợi rỗng: không gọi mạng', () async {
      final db = memoryDb();
      final g = FakeRemoteGateway();
      final r = await engine(db, g).syncOnce();
      expect(g.pushAttempts, 0);
      expect((r.pushed, r.failed), (0, 0));
    });
  });

  test('khởi động lại app giữa chừng: bộ đồng bộ mới trên cùng DB gửi tiếp phần còn lại, không gửi lại phần đã xong', () async {
    final dir = Directory.systemTemp.createTempSync('sync_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/app.sqlite');
    final g = FakeRemoteGateway();
    var db = AppDatabase(NativeDatabase(file));
    await db.outbox.enqueue(op('a', entityId: 'n1'));
    await db.outbox.enqueue(op('b', entityId: 'n2'));
    g.failAfterPushes(1);
    await engine(db, g).syncOnce();
    expect(g.applied.map((o) => o.opId), ['a']);
    await db.close();
    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    now = now.add(const Duration(minutes: 5));
    final r = await engine(db, g).syncOnce();
    expect(r.pushed, 1);
    expect(g.applied.map((o) => o.opId), ['a', 'b']);
    expect((await db.outbox.counts()).total, 0);
  });
}
