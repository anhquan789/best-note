import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/storage_providers.dart';
import 'package:best_note/data/storage/local_storage_usage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'db/db_helper.dart';

void main() {
  test('DB trống: mọi số đếm bằng 0 nhưng vẫn có kích thước (lược đồ đã tạo)', () async {
    final u = await readLocalStorageUsage(memoryDb());
    expect([u.notes, u.trashedNotes, u.events, u.tasks, u.pendingChanges], [0, 0, 0, 0, 0]);
    expect(u.dbBytes, greaterThan(0));
  });

  test('đếm đúng từng loại; ghi chú đã xóa mềm tính riêng là "trong thùng rác"', () async {
    final db = memoryDb();
    await db.notes.insert(note('n1'));
    await db.notes.insert(note('n2'));
    await db.notes.insert(note('n3'));
    await db.notes.softDelete('n3', by: 'u1', at: t0);
    await db.events.upsert(CalendarEvent.timed(id: 'e1', title: 'A', startUtc: t0, endUtc: t0.add(const Duration(hours: 1)), tz: 'Asia/Ho_Chi_Minh', colorIndex: 0));
    await db.events.upsert(CalendarEvent.allDay(id: 'e2', title: 'B', startDate: DateTime.utc(2026, 10, 22), colorIndex: 0));
    await db.tasks.upsert(DayTask.dated(id: 't1', title: 'Việc', dueDate: DateTime.utc(2026, 10, 22)));
    final u = await readLocalStorageUsage(db);
    expect(u.notes, 2);
    expect(u.trashedNotes, 1);
    expect(u.events, 2);
    expect(u.tasks, 1);
  });

  test('thay đổi chưa đồng bộ chỉ đếm thao tác đang chờ, không đếm xung đột/bị từ chối', () async {
    final db = memoryDb();
    OutboxOp op(String id) => OutboxOp(opId: id, entity: 'note', entityId: id, kind: OutboxKind.create, payload: '{}', baseRevision: 0, createdAt: t0);
    await db.outbox.enqueue(op('a'));
    await db.outbox.enqueue(op('b'));
    await db.outbox.enqueue(op('c'));
    await db.outbox.markConflict('b', remotePayload: '{}');
    await db.outbox.markRejected('c', reason: 'x');
    expect((await readLocalStorageUsage(db)).pendingChanges, 1);
  });

  test('ghi thêm dữ liệu thì kích thước không giảm', () async {
    final db = memoryDb();
    final before = (await readLocalStorageUsage(db)).dbBytes;
    for (var i = 0; i < 200; i++) {
      await db.notes.insert(note('n$i', title: 'Ghi chú số $i ' * 20));
    }
    expect((await readLocalStorageUsage(db)).dbBytes, greaterThanOrEqualTo(before));
  });

  test('provider thật đọc DB của app (trong bộ nhớ ở test) và thấy ghi chú vừa thêm', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final first = await c.read(localStorageUsageProvider.future);
    expect(first.notes, 0);
    await c.read(appDatabaseProvider).notes.insert(note('n1'));
    c.invalidate(localStorageUsageProvider);
    expect((await c.read(localStorageUsageProvider.future)).notes, 1);
  });
}
