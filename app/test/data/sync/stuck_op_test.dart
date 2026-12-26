import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:best_note/features/sync/reject_reason.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';
import 'sync_coordinator_test.dart' show FakeScheduler;

/// Máy chủ giả: đẩy bản ghi trong [broken] luôn ném lỗi bất ngờ (không phải lỗi mạng).
class _Poison extends FakeRemoteGateway {
  final broken = <String>{'bad'};

  @override
  Future<PushResult> push(OutboxOp op) {
    if (broken.contains(op.entityId)) throw StateError('boom');
    return super.push(op);
  }
}

/// Q274: một thay đổi lỗi không được giữ cả hàng đợi.
void main() {
  var now = DateTime.utc(2026, 12, 26, 8);
  late AppDatabase db;
  late _Poison g;
  setUp(() {
    now = DateTime.utc(2026, 12, 26, 8);
    db = memoryDb();
    g = _Poison();
  });

  OutboxOp op(String id, String entityId, {String payload = '{}'}) =>
      OutboxOp(opId: id, entity: 'note', entityId: entityId, kind: OutboxKind.update, payload: payload, baseRevision: 0, createdAt: t0);
  SyncEngine engine() => SyncEngine(db: db, gateway: g, now: () => now, jitter: () => 1);
  Future<void> nextPass() async {
    now = now.add(const Duration(hours: 1));
    await engine().syncOnce();
  }

  test('lỗi bất ngờ chỉ hoãn bản ghi đó (giữ thứ tự); bản ghi khác vẫn gửi', () async {
    for (final o in [op('a1', 'bad'), op('a2', 'bad'), op('b1', 'ok1'), op('c1', 'ok2')]) {
      await db.outbox.enqueue(o);
    }
    final r = await engine().syncOnce();
    expect(g.applied.map((o) => o.opId), ['b1', 'c1']);
    expect((r.pushed, r.failed, r.stoppedOffline), (2, 1, false));
    expect(r.error.toString(), contains('boom'));
    final left = await db.outbox.byStatus(OutboxStatus.pending);
    expect([for (final o in left) (o.opId, o.attempts)], [('a1', 1), ('a2', 0)]);
    expect(left.first.nextAttemptAt!.isAfter(now), isTrue);
  });

  test('lỗi mạng giữ cách cũ: hẹn lại và dừng lượt; dù lặp lại nhiều lần cũng không thành bị từ chối', () async {
    g.online = false;
    g.broken.clear();
    await db.outbox.enqueue(op('a', 'n1'));
    await db.outbox.enqueue(op('b', 'n2'));
    final r = await engine().syncOnce();
    expect((r.failed, r.stoppedOffline, g.pushAttempts), (1, true, 1));
    for (var i = 0; i < 20; i++) {
      await nextPass();
    }
    expect(await db.outbox.byStatus(OutboxStatus.rejected), isEmpty);
    expect(await db.outbox.byStatus(OutboxStatus.pending), hasLength(2));
  });

  test('quá số lần thử thì vào mục bị từ chối, còn nguyên nội dung; thao tác sau của bản ghi vẫn đợi', () async {
    await db.outbox.enqueue(op('a1', 'bad', payload: '{"title":"giữ tôi"}'));
    await db.outbox.enqueue(op('a2', 'bad'));
    for (var i = 1; i < maxUnexpectedAttempts; i++) {
      await nextPass();
    }
    expect(await db.outbox.byStatus(OutboxStatus.rejected), isEmpty, reason: 'chưa tới giới hạn');
    await nextPass();
    final rej = (await db.outbox.byStatus(OutboxStatus.rejected)).single;
    expect((rej.opId, rej.lastError, rej.payload), ('a1', 'unexpected_error', '{"title":"giữ tôi"}'));
    expect((await db.outbox.byStatus(OutboxStatus.pending)).single.opId, 'a2');
  });

  test('bình luận đợi ghi chú của nó lên máy chủ trước (hoãn hay rớt mạng), bình luận của ghi chú khác vẫn gửi', () async {
    OutboxOp comment(String id, String noteId) => OutboxOp(opId: id, entity: 'comment', entityId: 'c-$id', kind: OutboxKind.create, payload: '{"noteId":"$noteId","set":{}}', baseRevision: -1, createdAt: t0);
    await db.outbox.enqueue(OutboxOp(opId: 'n', entity: 'note', entityId: 'bad', kind: OutboxKind.create, payload: '{}', baseRevision: 0, createdAt: t0));
    await db.outbox.enqueue(comment('x', 'bad'));
    await db.outbox.enqueue(comment('y', 'khac'));
    await db.outbox.enqueue(OutboxOp(opId: 'z', entity: 'comment', entityId: 'c-z', kind: OutboxKind.create, payload: '{hỏng', baseRevision: -1, createdAt: t0)); // không được làm sập hàng đợi
    await engine().syncOnce();
    expect(g.applied.map((o) => o.opId), ['y', 'z']);
    g.broken.clear();
    await engine().syncOnce();
    expect(g.applied.map((o) => o.opId), ['y', 'z'], reason: 'ghi chú chưa tới giờ hẹn thì bình luận vẫn đợi');
    await nextPass();
    expect(g.applied.map((o) => o.opId), ['y', 'z', 'n', 'x']);
  });

  test('còn thao tác lỗi vẫn tải về, và Trung tâm đồng bộ vẫn nêu lỗi', () async {
    await db.outbox.enqueue(op('a', 'bad'));
    var pulls = 0;
    final errors = <Object>[];
    final coord = SyncCoordinator(engine: engine(), db: db, now: () => now, scheduler: FakeScheduler(), online: true, pull: () async => pulls++, onError: (e, _) => errors.add(e));
    addTearDown(coord.dispose);
    await coord.syncNow();
    expect(pulls, 1);
    expect(coord.status.mode, SyncMode.error);
    expect(coord.status.errorDetail, contains('boom'));
    expect(errors, hasLength(1));
  });

  test('thao tác bị máy chủ từ chối vì dữ liệu (Q273) không chặn thao tác khác', () async {
    final real = FirestoreRemoteGateway(store: InMemoryDocStore(), uid: 'u1');
    OutboxOp create(String id, String entityId, String payload) =>
        OutboxOp(opId: id, entity: 'note', entityId: entityId, kind: OutboxKind.create, payload: payload, baseRevision: 0, createdAt: t0);
    await db.outbox.enqueue(create('x', 'n1', '{"title":"x","folderId":"","blocks":[{"id":"b","la":[[1]]}]}'));
    await db.outbox.enqueue(create('y', 'n2', '{"title":"y","folderId":"","blocks":[]}'));
    final r = await SyncEngine(db: db, gateway: real, now: () => now, jitter: () => 1).syncOnce();
    expect((r.pushed, r.rejected), (1, 1));
  });

  test('mã mới có câu riêng ở cả ba ngôn ngữ', () {
    for (final c in ['vi', 'en', 'ja']) {
      final l = lookupAppLocalizations(Locale(c));
      expect(rejectReasonText(l, 'unexpected_error'), isNot(l.syncRejReasonUnknown), reason: c);
    }
  });
}
