import 'package:best_note/data/db/outbox_op.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

OutboxOp _op(String id, String entityId) => OutboxOp(opId: id, entity: 'note', entityId: entityId, kind: OutboxKind.update, payload: '{}', baseRevision: 1, createdAt: t0);

void main() {
  final now = DateTime.utc(2026, 11, 20, 8);

  test('nextRetryAt: null khi không có thao tác nào đang hẹn giờ', () async {
    final db = memoryDb();
    expect(await db.outbox.nextRetryAt(), isNull);
    await db.outbox.enqueue(_op('a', 'n1'));
    expect(await db.outbox.nextRetryAt(), isNull);
  });

  test('nextRetryAt: giờ hẹn sớm nhất trong các thao tác đang chờ; bỏ qua xung đột/từ chối', () async {
    final db = memoryDb();
    for (final id in ['a', 'b', 'c', 'd']) {
      await db.outbox.enqueue(_op(id, id));
    }
    await db.outbox.markFailed('a', error: 'x', retryAt: now.add(const Duration(minutes: 5)));
    await db.outbox.markFailed('b', error: 'x', retryAt: now.add(const Duration(minutes: 1)));
    await db.outbox.markFailed('c', error: 'x', retryAt: now.add(const Duration(seconds: 10)));
    await db.outbox.markConflict('c', remotePayload: '{}');
    expect(await db.outbox.nextRetryAt(), now.add(const Duration(minutes: 1)));
    await db.outbox.markDone('b');
    expect(await db.outbox.nextRetryAt(), now.add(const Duration(minutes: 5)));
  });

  test('clearBackoff: bỏ giờ hẹn của mọi thao tác đang chờ (giữ số lần thử và lỗi), không đụng xung đột/từ chối', () async {
    final db = memoryDb();
    for (final id in ['a', 'b', 'c']) {
      await db.outbox.enqueue(_op(id, id));
    }
    await db.outbox.markFailed('a', error: 'lỗi a', retryAt: now.add(const Duration(minutes: 5)));
    await db.outbox.markFailed('c', error: 'lỗi c', retryAt: now.add(const Duration(minutes: 5)));
    await db.outbox.markConflict('c', remotePayload: '{}');
    await db.outbox.clearBackoff();
    expect(await db.outbox.nextRetryAt(), isNull);
    final a = (await db.outbox.ready(now)).firstWhere((o) => o.opId == 'a');
    expect((a.attempts, a.lastError), (1, 'lỗi a'));
    final c = (await db.outbox.byStatus(OutboxStatus.conflict)).single;
    expect(c.nextAttemptAt, now.add(const Duration(minutes: 5)));
  });
}
