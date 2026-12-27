import 'dart:async';
import 'dart:convert';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// SYNC-DESIGN §3.3 (lát 7): gộp các `update` liên tiếp, cùng thực thể, còn chờ và chưa gửi, để một phiên gõ dài không sinh hàng nghìn lần ghi.
void main() {
  late AppDatabase db;
  late OutboxRecorder rec;
  var n = 0, notified = 0;
  setUp(() {
    db = memoryDb();
    n = 0;
    notified = 0;
    rec = OutboxRecorder(db, now: () => t0, newOpId: () => 'op${++n}', onRecorded: () => notified++);
  });

  Future<void> upd(String id, Map<String, Object?> p, {int base = 3, Map<String, Object?>? baseDoc, String entity = 'note'}) =>
      rec.record(entity: entity, entityId: id, kind: OutboxKind.update, payload: p, baseRevision: base, baseDoc: baseDoc);
  Future<void> create(String id, Map<String, Object?> p, {String entity = 'note'}) => rec.record(entity: entity, entityId: id, kind: OutboxKind.create, payload: p, baseRevision: 0);
  Future<void> del(String id, {String entity = 'note'}) => rec.record(entity: entity, entityId: id, kind: OutboxKind.delete, payload: {}, baseRevision: 5);
  /// Mọi thao tác đang chờ theo `seq` (khác `ready`, vốn chỉ trả thao tác đầu hàng của mỗi bản ghi).
  Future<List<OutboxOp>> all() => db.outbox.byStatus(OutboxStatus.pending);
  Map<String, Object?> pl(OutboxOp o) => jsonDecode(o.payload) as Map<String, Object?>;

  test('gõ 50 lần chỉ còn 1 thao tác; giữ baseRevision và baseDoc của lần đầu, payload là bản mới nhất', () async {
    await upd('n1', {'title': 'v0'}, base: 3, baseDoc: {'title': 'gốc'});
    for (var i = 1; i < 50; i++) {
      await upd('n1', {'title': 'v$i'}, base: 3 + i, baseDoc: {'title': 'bản trung gian $i'});
    }
    final ops = await all();
    expect(ops, hasLength(1));
    expect(pl(ops.single), {'title': 'v49'});
    expect(ops.single.baseRevision, 3);
    expect(jsonDecode(ops.single.baseDoc!), {'title': 'gốc'});
    expect(ops.single.opId, 'op1', reason: 'giữ mã thao tác của lần đầu (idempotent theo opId)');
    expect(notified, 50, reason: 'vẫn báo bộ điều phối ở mỗi lần ghi');
  });

  test('thao tác gộp ghi nhớ số lần sửa (bumps), payload không lộ khóa nội bộ', () async {
    for (var i = 0; i < 5; i++) {
      await upd('n1', {'title': 'v$i'});
    }
    final op = (await all()).single;
    expect(op.bumps, 5);
    expect(pl(op).containsKey('_bumps'), false);
    await create('n2', {'title': 'a'});
    await upd('n2', {'title': 'b'}, base: 0);
    expect((await all()).last.bumps, 2, reason: 'create gánh thêm một lần sửa');
    await upd('n3', {'title': 'x'});
    expect((await all()).last.bumps, 1, reason: 'thao tác lẻ gánh một lần');
  });

  test('cổng giả đặt revision = base + bumps nên lần gửi sau (base = revision cục bộ) không xung đột', () async {
    final gw = FakeRemoteGateway();
    final engine = SyncEngine(db: db, gateway: gw, now: () => DateTime.utc(2026, 12, 1), jitter: () => 0.5);
    for (var i = 0; i < 4; i++) {
      await upd('n1', {'title': 'v$i'}, base: 0); // 4 lần lưu cục bộ: revision 0 → 4
    }
    await engine.syncOnce();
    expect(gw.revisionOf('note', 'n1'), 4);
    await upd('n1', {'title': 'sau'}, base: 4);
    final r = await engine.syncOnce();
    expect((r.pushed, r.conflicts), (1, 0));
    expect(gw.revisionOf('note', 'n1'), 5);
  });

  test('payload gộp theo trường: trường mới ghi đè, trường cũ không bị mất', () async {
    await upd('n1', {'title': 'A', 'pinned': true});
    await upd('n1', {'title': 'B'});
    await upd('n1', {'colorIndex': 2});
    expect(pl((await all()).single), {'title': 'B', 'pinned': true, 'colorIndex': 2});
  });

  test('trường null tường minh vẫn ghi đè (khôi phục khỏi thùng rác: deletedAt → null)', () async {
    await upd('n1', {'deletedAt': '2026-12-01T00:00:00Z'});
    await upd('n1', {'deletedAt': null});
    final p = pl((await all()).single);
    expect(p.containsKey('deletedAt'), true);
    expect(p['deletedAt'], isNull);
  });

  test('create rồi update: vẫn là create, payload mới nhất, base của create', () async {
    await create('n1', {'title': 'Mới', 'folderId': ''});
    await upd('n1', {'title': 'Sửa'}, base: 0);
    await upd('n1', {'folderId': 'f1'}, base: 0);
    final ops = await all();
    expect(ops, hasLength(1));
    expect(ops.single.kind, OutboxKind.create);
    expect(pl(ops.single), {'title': 'Sửa', 'folderId': 'f1'});
    expect(ops.single.baseRevision, 0);
  });

  test('không gộp qua thao tác của thực thể khác xen giữa', () async {
    await upd('n1', {'title': 'A'});
    await upd('n2', {'title': 'X'});
    await upd('n1', {'title': 'B'});
    final ops = await all();
    expect(ops.map((o) => (o.entityId, pl(o)['title'])), [('n1', 'A'), ('n2', 'X'), ('n1', 'B')]);
    expect(ops.map((o) => o.seq).toList(), [...ops.map((o) => o.seq)]..sort(), reason: 'thứ tự seq giữ nguyên');
  });

  test('không gộp khác loại thực thể cùng id, hay khác id', () async {
    await upd('x', {'name': 'A'}, entity: 'folder');
    await upd('x', {'title': 'B'}, entity: 'note');
    expect(await all(), hasLength(2));
  });

  test('không gộp vào delete, không gộp delete vào update, không gộp create với delete', () async {
    await upd('n1', {'title': 'A'});
    await del('n1');
    await upd('n1', {'title': 'B'});
    expect((await all()).map((o) => o.kind), [OutboxKind.update, OutboxKind.delete, OutboxKind.update]);
    await create('n2', {'title': 'A'});
    await del('n2');
    expect((await all()).where((o) => o.entityId == 'n2').map((o) => o.kind), [OutboxKind.create, OutboxKind.delete]);
  });

  test('create mới không bao giờ gộp vào update trước đó', () async {
    await upd('n1', {'title': 'A'});
    await create('n1', {'title': 'B'});
    expect((await all()).map((o) => o.kind), [OutboxKind.update, OutboxKind.create]);
  });

  test('không đụng thao tác đang xung đột hay bị từ chối', () async {
    await upd('n1', {'title': 'A'});
    await db.outbox.markConflict('op1', remotePayload: '{}');
    await upd('n1', {'title': 'B'});
    expect((await db.outbox.byStatus(OutboxStatus.conflict)).single.payload, '{"title":"A"}');
    expect(await all(), hasLength(1), reason: 'thao tác mới đứng riêng sau thao tác xung đột');
    await db.outbox.requeue('op1', baseRevision: 3);
    await db.outbox.markRejected('op2', reason: 'x');
    await upd('n1', {'title': 'C'});
    expect((await db.outbox.byStatus(OutboxStatus.rejected)).single.payload, '{"title":"B"}');
  });

  test('thao tác đang được gửi không bị gộp: thao tác mới đứng riêng', () async {
    await upd('n1', {'title': 'A'});
    db.outbox.beginPush(['op1']);
    await upd('n1', {'title': 'B'});
    expect(await all(), hasLength(2));
    db.outbox.endPush(['op1']);
    await upd('n1', {'title': 'C'});
    final ops = await all();
    expect(ops, hasLength(2));
    expect(pl(ops.last), {'title': 'C'}, reason: 'sau khi gửi xong, thao tác sau gộp vào thao tác chờ cuối');
  });

  test('payload không phải JSON đối tượng: không gộp (an toàn)', () async {
    await rec.record(entity: 'x', entityId: '1', kind: OutboxKind.update, payload: {'a': 1}, baseRevision: -1);
    await db.outbox.enqueue(OutboxOp(opId: 'raw', entity: 'x', entityId: '1', kind: OutboxKind.update, payload: '[1,2]', baseRevision: -1, createdAt: t0));
    await rec.record(entity: 'x', entityId: '1', kind: OutboxKind.update, payload: {'a': 2}, baseRevision: -1);
    expect(await all(), hasLength(3));
  });

  test('thứ tự thư mục (entityId=order) cũng gộp, giữ danh sách mới nhất', () async {
    await upd('order', {'ids': ['a', 'b']}, base: -1, entity: 'folders');
    await upd('order', {'ids': ['b', 'a']}, base: -1, entity: 'folders');
    expect(pl((await all()).single), {'ids': ['b', 'a']});
  });

  group('cùng engine đồng bộ', () {
    test('gõ nhiều lần rồi đồng bộ: máy chủ nhận đúng 1 thao tác với bản mới nhất', () async {
      final gw = FakeRemoteGateway();
      final engine = SyncEngine(db: db, gateway: gw, now: () => DateTime.utc(2026, 12, 1), jitter: () => 0.5);
      for (var i = 0; i < 20; i++) {
        await upd('n1', {'title': 'v$i'}, base: 0);
      }
      final r = await engine.syncOnce();
      expect(r.pushed, 1);
      expect(gw.applied, hasLength(1));
      expect(pl(gw.applied.single), {'title': 'v19'});
      expect(await db.outbox.counts().then((c) => c.total), 0);
    });

    test('gõ trong lúc đang gửi: bản đang gửi không bị đổi giữa chừng, bản gõ thêm vẫn tới nơi', () async {
      final gw = _SlowGateway();
      final engine = SyncEngine(db: db, gateway: gw, now: () => DateTime.utc(2026, 12, 1), jitter: () => 0.5);
      await upd('n1', {'title': 'A'}, base: -1);
      final running = engine.syncOnce();
      await gw.started.future;
      await upd('n1', {'title': 'B'}, base: -1); // gõ tiếp khi A đang bay
      gw.release.complete();
      await running;
      await engine.syncOnce();
      expect(gw.sent.map((o) => pl(o)['title']), ['A', 'B']);
      expect(await db.outbox.counts().then((c) => c.total), 0);
    });

    test('không gian chung: màn hình và bộ đồng bộ dùng hai khung nhìn khác nhau thì bản gõ thêm lúc đang gửi vẫn tới nơi', () async {
      final screen = AppDatabase.view(db, 'w1'), hub = AppDatabase.view(db, 'w1'); // như appDatabaseProvider và WorkspaceHub
      final typing = OutboxRecorder(screen, now: () => t0, newOpId: () => 's${++n}');
      Future<void> type(String title) => typing.record(entity: 'note', entityId: 'n1', kind: OutboxKind.update, payload: {'title': title}, baseRevision: -1);
      final gw = _SlowGateway();
      final engine = SyncEngine(db: hub, gateway: gw, now: () => DateTime.utc(2026, 12, 1), jitter: () => 0.5);
      await type('A');
      final running = engine.syncOnce();
      await gw.started.future;
      await type('B');
      gw.release.complete();
      await running;
      await engine.syncOnce();
      expect(gw.sent.map((o) => pl(o)['title']), ['A', 'B'], reason: 'B không được gộp vào bản đang bay rồi bị xóa theo nó');
    });
  });
}

class _SlowGateway extends FakeRemoteGateway {
  final started = _Once(), release = _Once();
  final sent = <OutboxOp>[];
  @override
  Future<PushResult> push(OutboxOp op) async {
    sent.add(op);
    if (!started.isCompleted) started.complete();
    if (sent.length == 1) await release.future;
    return super.push(op);
  }
}

class _Once {
  final _c = Completer<void>();
  Future<void> get future => _c.future;
  bool get isCompleted => _c.isCompleted;
  void complete() => _c.complete();
}
