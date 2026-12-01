import 'dart:io';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'db_helper.dart';

OutboxOp op(String opId, {String entity = 'note', String entityId = 'n1', OutboxKind kind = OutboxKind.update, String payload = '{}', int baseRevision = 1}) =>
    OutboxOp(opId: opId, entity: entity, entityId: entityId, kind: kind, payload: payload, baseRevision: baseRevision, createdAt: t0);

void main() {
  final now = DateTime.utc(2026, 11, 20, 8);

  group('xếp hàng', () {
    test('mỗi thao tác nhận số thứ tự tăng dần và được đọc lại đúng nội dung', () async {
      final db = memoryDb();
      final a = await db.outbox.enqueue(op('a', payload: '{"title":"Họp 🎯"}', baseRevision: 3));
      final b = await db.outbox.enqueue(op('b', entityId: 'n2'));
      expect(b, greaterThan(a));
      final ready = await db.outbox.ready(now);
      expect(ready.map((o) => o.opId), ['a', 'b']);
      expect((ready.first.entity, ready.first.entityId, ready.first.kind, ready.first.payload, ready.first.baseRevision, ready.first.createdAt, ready.first.status, ready.first.attempts), ('note', 'n1', OutboxKind.update, '{"title":"Họp 🎯"}', 3, t0, OutboxStatus.pending, 0));
    });

    test('xếp hàng cùng opId hai lần là idempotent: không thêm dòng, trả về cùng số thứ tự', () async {
      final db = memoryDb();
      final a = await db.outbox.enqueue(op('a'));
      final again = await db.outbox.enqueue(op('a', payload: '{"khac":1}'));
      expect(again, a);
      final all = await db.outbox.ready(now);
      expect(all, hasLength(1));
      expect(all.single.payload, '{}', reason: 'không ghi đè thao tác đã xếp hàng');
    });

    test('ghi bản ghi và xếp hàng trong MỘT giao dịch: lỗi giữa chừng thì không còn gì', () async {
      final db = memoryDb();
      await expectLater(
        db.transaction(() async {
          await db.notes.insert(note('n1'));
          await db.outbox.enqueue(op('a'));
          throw StateError('lỗi giữa chừng');
        }),
        throwsStateError,
      );
      expect(await db.notes.byId('n1'), isNull);
      expect(await db.outbox.ready(now), isEmpty);
    });

    test('giao dịch thành công giữ cả bản ghi lẫn thao tác', () async {
      final db = memoryDb();
      await db.transaction(() async {
        await db.notes.insert(note('n1'));
        await db.outbox.enqueue(op('a'));
      });
      expect(await db.notes.byId('n1'), isNotNull);
      expect(await db.outbox.ready(now), hasLength(1));
    });
  });

  group('thứ tự gửi', () {
    test('không đổi thứ tự thao tác của CÙNG một bản ghi: chỉ thao tác đầu hàng của bản ghi được gửi', () async {
      final db = memoryDb();
      await db.outbox.enqueue(op('a1', entityId: 'n1'));
      await db.outbox.enqueue(op('a2', entityId: 'n1'));
      await db.outbox.enqueue(op('b1', entityId: 'n2'));
      expect((await db.outbox.ready(now)).map((o) => o.opId), ['a1', 'b1']);
      await db.outbox.markDone('a1');
      expect((await db.outbox.ready(now)).map((o) => o.opId), ['a2', 'b1']);
    });

    test('bản ghi cùng id nhưng khác loại thực thể không chặn nhau', () async {
      final db = memoryDb();
      await db.outbox.enqueue(op('a', entity: 'note', entityId: 'x'));
      await db.outbox.enqueue(op('b', entity: 'task', entityId: 'x'));
      expect((await db.outbox.ready(now)).map((o) => o.opId), ['a', 'b']);
    });

    test('thao tác đang chờ thử lại (lùi thời gian) chặn các thao tác sau của cùng bản ghi nhưng không chặn bản ghi khác', () async {
      final db = memoryDb();
      await db.outbox.enqueue(op('a1', entityId: 'n1'));
      await db.outbox.enqueue(op('a2', entityId: 'n1'));
      await db.outbox.enqueue(op('b1', entityId: 'n2'));
      await db.outbox.markFailed('a1', error: 'mất mạng', retryAt: now.add(const Duration(minutes: 1)));
      expect((await db.outbox.ready(now)).map((o) => o.opId), ['b1']);
      expect((await db.outbox.ready(now.add(const Duration(minutes: 1)))).map((o) => o.opId), ['a1', 'b1'], reason: 'đúng giờ hẹn thì được gửi lại');
    });

    test('giới hạn số lượng lấy ra nhưng vẫn theo thứ tự', () async {
      final db = memoryDb();
      for (var i = 0; i < 5; i++) {
        await db.outbox.enqueue(op('o$i', entityId: 'n$i'));
      }
      expect((await db.outbox.ready(now, limit: 3)).map((o) => o.opId), ['o0', 'o1', 'o2']);
    });
  });

  group('kết quả gửi', () {
    test('gửi xong thì xóa khỏi hàng đợi; xóa thao tác không tồn tại không lỗi', () async {
      final db = memoryDb();
      await db.outbox.enqueue(op('a'));
      await db.outbox.markDone('a');
      await db.outbox.markDone('khong-co');
      expect(await db.outbox.ready(now), isEmpty);
      expect((await db.outbox.counts()).total, 0);
    });

    test('thất bại tăng số lần thử, ghi lỗi và giờ hẹn, vẫn ở trạng thái chờ', () async {
      final db = memoryDb();
      await db.outbox.enqueue(op('a'));
      await db.outbox.markFailed('a', error: 'mất mạng', retryAt: now.add(const Duration(seconds: 30)));
      await db.outbox.markFailed('a', error: 'timeout', retryAt: now.add(const Duration(seconds: 60)));
      final o = (await db.outbox.ready(now.add(const Duration(hours: 1)))).single;
      expect((o.attempts, o.lastError, o.status, o.nextAttemptAt), (2, 'timeout', OutboxStatus.pending, now.add(const Duration(seconds: 60))));
    });

    test('xung đột revision đưa vào danh sách chờ xử lý (kèm bản máy chủ), không còn được gửi tự động và chặn thao tác sau của bản ghi', () async {
      final db = memoryDb();
      await db.outbox.enqueue(op('a1', entityId: 'n1'));
      await db.outbox.enqueue(op('a2', entityId: 'n1'));
      await db.outbox.markConflict('a1', remotePayload: '{"title":"Bản máy chủ"}');
      expect(await db.outbox.ready(now), isEmpty);
      final c = (await db.outbox.byStatus(OutboxStatus.conflict)).single;
      expect((c.opId, c.remote), ('a1', '{"title":"Bản máy chủ"}'));
      expect((await db.outbox.counts()).conflict, 1);
    });

    test('bị từ chối do mất quyền: vào danh sách bị từ chối kèm lý do, chặn thao tác sau của bản ghi', () async {
      final db = memoryDb();
      await db.outbox.enqueue(op('a1'));
      await db.outbox.enqueue(op('a2'));
      await db.outbox.markRejected('a1', reason: 'Bạn không còn quyền sửa ghi chú này');
      expect(await db.outbox.ready(now), isEmpty);
      final r = (await db.outbox.byStatus(OutboxStatus.rejected)).single;
      expect((r.opId, r.lastError), ('a1', 'Bạn không còn quyền sửa ghi chú này'));
    });

    test('xử lý xong xung đột: đưa lại vào hàng đợi với revision mới và số lần thử về 0', () async {
      final db = memoryDb();
      await db.outbox.enqueue(op('a1', baseRevision: 1));
      await db.outbox.markFailed('a1', error: 'x', retryAt: now);
      await db.outbox.markConflict('a1', remotePayload: '{}');
      await db.outbox.requeue('a1', baseRevision: 5);
      final o = (await db.outbox.ready(now)).single;
      expect((o.status, o.baseRevision, o.attempts, o.remote), (OutboxStatus.pending, 5, 0, null));
    });

    test('bỏ thao tác (người dùng chọn bỏ thay đổi) mở khóa thao tác sau của bản ghi', () async {
      final db = memoryDb();
      await db.outbox.enqueue(op('a1'));
      await db.outbox.enqueue(op('a2'));
      await db.outbox.markRejected('a1', reason: 'x');
      await db.outbox.markDone('a1');
      expect((await db.outbox.ready(now)).map((o) => o.opId), ['a2']);
    });

    test('đếm theo trạng thái (cho màn trạng thái đồng bộ)', () async {
      final db = memoryDb();
      for (final id in ['p1', 'p2', 'c1', 'r1']) {
        await db.outbox.enqueue(op(id, entityId: id));
      }
      await db.outbox.markConflict('c1', remotePayload: '{}');
      await db.outbox.markRejected('r1', reason: 'x');
      final c = await db.outbox.counts();
      expect((c.pending, c.conflict, c.rejected, c.total), (2, 1, 1, 4));
    });
  });

  test('khởi động lại app giữa chừng: DB trên đĩa vẫn còn thao tác chưa gửi, đúng thứ tự và trạng thái', () async {
    final dir = Directory.systemTemp.createTempSync('outbox_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/app.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    await db.outbox.enqueue(op('a1'));
    await db.outbox.enqueue(op('a2'));
    await db.outbox.markFailed('a1', error: 'mất mạng', retryAt: now.add(const Duration(minutes: 5)));
    await db.close();
    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect(await db.outbox.ready(now), isEmpty, reason: 'giờ hẹn thử lại được giữ qua lần khởi động');
    final later = await db.outbox.ready(now.add(const Duration(minutes: 5)));
    expect(later.map((o) => (o.opId, o.attempts, o.lastError)), [('a1', 1, 'mất mạng')]);
  });
}
