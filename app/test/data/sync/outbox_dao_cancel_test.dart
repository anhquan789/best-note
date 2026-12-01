import 'package:best_note/data/db/outbox_op.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

OutboxOp _op(String id, {String entity = 'note', String entityId = 'n1'}) => OutboxOp(opId: id, entity: entity, entityId: entityId, kind: OutboxKind.update, payload: '{}', baseRevision: 1, createdAt: t0);

void main() {
  test('removeForEntity hủy mọi thao tác (kể cả xung đột/từ chối) của đúng một bản ghi, trả về số lượng, không đụng bản ghi khác', () async {
    final db = memoryDb();
    await db.outbox.enqueue(_op('a1'));
    await db.outbox.enqueue(_op('a2'));
    await db.outbox.enqueue(_op('a3'));
    await db.outbox.enqueue(_op('b1', entityId: 'n2'));
    await db.outbox.enqueue(_op('c1', entity: 'task'));
    await db.outbox.markConflict('a2', remotePayload: '{}');
    await db.outbox.markRejected('a3', reason: 'x');
    expect(await db.outbox.removeForEntity('note', 'n1'), 3);
    final left = await db.outbox.ready(DateTime.utc(2100));
    expect(left.map((o) => o.opId), ['b1', 'c1']);
  });

  test('removeForEntity trên bản ghi không có thao tác trả về 0', () async {
    final db = memoryDb();
    expect(await db.outbox.removeForEntity('note', 'x'), 0);
  });

  test('hasPendingCreate: true chỉ khi còn thao tác create CHƯA gửi của bản ghi', () async {
    final db = memoryDb();
    expect(await db.outbox.hasUnsentCreate('note', 'n1'), isFalse);
    await db.outbox.enqueue(OutboxOp(opId: 'u', entity: 'note', entityId: 'n1', kind: OutboxKind.update, payload: '{}', baseRevision: 1, createdAt: t0));
    expect(await db.outbox.hasUnsentCreate('note', 'n1'), isFalse);
    await db.outbox.enqueue(OutboxOp(opId: 'c', entity: 'note', entityId: 'n1', kind: OutboxKind.create, payload: '{}', baseRevision: 0, createdAt: t0));
    expect(await db.outbox.hasUnsentCreate('note', 'n1'), isTrue);
    expect(await db.outbox.hasUnsentCreate('note', 'n2'), isFalse);
    await db.outbox.markDone('c');
    expect(await db.outbox.hasUnsentCreate('note', 'n1'), isFalse);
  });
}
