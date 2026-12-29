import 'dart:convert';

import '../db/app_database.dart';
import '../errors/err_code.dart';
import '../db/outbox_op.dart';
import '../sync/outbox_recorder.dart';
import '../sync/payloads.dart';
import '../db/calendar_window.dart';
import '../models/day_task.dart';
import '../repositories/tasks_repository.dart';

/// Việc lưu trong Drift. Khoảng ngày tính theo múi giờ người xem [timeZone] (cùng quy ước với lịch).
class DriftTasksRepository implements TasksRepository, TaskRemover, TaskRangeSource, BulkTaskImport, TaskLookup {
  DriftTasksRepository(this.db, {required this.timeZone, this.outbox});
  final AppDatabase db;
  final String Function() timeZone;
  final OutboxRecorder? outbox;

  @override
  Future<TasksData> load({required DateTime today, required DateTime from, required DateTime to}) async {
    final tasks = await db.tasks.inWindow(CalendarWindow.days(from, to, timeZone()));
    return TasksData(tasks: tasks, from: from, to: to);
  }

  @override
  Future<DayTask?> find(String id) => db.tasks.byId(id);

  @override
  Future<List<DayTask>> range(DateTime from, DateTime to) => db.tasks.inWindow(CalendarWindow.days(from, to, timeZone()));

  @override
  Future<List<DayTask>> openBefore(DateTime day) async {
    final tz = timeZone();
    // SQL lọc rộng hơn một chút (đổi giờ mùa hè có thể làm "nửa đêm" lệch vài giờ); điều kiện đúng vẫn là ngày theo người xem.
    final w = CalendarWindow.days(day, day, tz);
    final candidates = await db.tasks.openDueBefore(instantUtc: w.fromUtc.add(const Duration(hours: 3)), dayUtc: w.fromDay);
    return [for (final t in candidates) if (t.dayIn(tz).isBefore(day)) t];
  }

  /// Idempotent thật sự: id đã có thì KHÔNG ghi đè, trả về bản đang lưu (lệnh tạo phát lại không làm mất thay đổi về sau).
  @override
  Future<void> createImportedTasks(List<DayTask> tasks) => db.transaction(() async {
        final saved = [for (final t in tasks) t.copyWith(revision: t.revision + 1)];
        await db.tasks.insertAll(saved);
        await outbox?.recordCreates('task', [for (final t in saved) (id: t.id, payload: taskSyncPayload(t), baseRevision: t.revision - 1)]);
      });

  @override
  Future<DayTask> create(DayTask task) => db.transaction(() async {
        final cur = await db.tasks.byId(task.id);
        if (cur != null) return cur;
        final saved = task.copyWith(revision: task.revision + 1);
        await db.tasks.upsert(saved);
        await outbox?.record(entity: 'task', entityId: saved.id, kind: OutboxKind.create, payload: taskSyncPayload(saved), baseRevision: task.revision);
        return saved;
      });

  /// So sánh-và-đặt trên revision, nguyên tử trong một giao dịch.
  @override
  Future<DayTask> update(DayTask task) => db.transaction(() async {
        final cur = await db.tasks.byId(task.id);
        if (cur == null) throw TaskException(ErrCode.taskNotFoundElsewhere.msg);
        if (cur.revision != task.revision) throw TaskException.conflict(cur);
        final saved = task.copyWith(revision: cur.revision + 1);
        await db.tasks.upsert(saved);
        await outbox?.record(entity: 'task', entityId: saved.id, kind: OutboxKind.update, payload: changedFields(taskSyncPayload(saved), taskSyncPayload(cur)), baseRevision: task.revision, baseDoc: await _baseDoc(saved.id, taskSyncPayload(cur)));
        return saved;
      });

  @override
  Future<void> remove(String id) => db.transaction(() async {
        final cur = await db.tasks.byId(id);
        if (cur == null) return;
        await db.tasks.delete(id);
        await outbox?.record(entity: 'task', entityId: id, kind: OutboxKind.delete, payload: const {}, baseRevision: cur.revision);
      });

  /// Bản gốc để gộp theo trường khi xung đột (xem `DriftCalendarRepository`).
  Future<Map<String, Object?>?> _baseDoc(String id, Map<String, Object?> before) async {
    if (outbox == null) return null;
    final prior = await db.outbox.pendingBaseDoc('task', id);
    return prior == null ? before : jsonDecode(prior) as Map<String, Object?>;
  }
}
