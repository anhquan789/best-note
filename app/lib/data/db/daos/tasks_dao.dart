import 'package:drift/drift.dart';

import '../../models/day_task.dart';
import '../app_database.dart';
import '../calendar_window.dart';

class TasksDao {
  TasksDao(this._db);
  final AppDatabase _db;

  Expression<bool> _ws($TaskRowsTable t) => t.workspaceId.equals(_db.workspaceId);

  /// Thêm hoặc ghi đè theo id; đặt rõ cột của dạng còn lại là NULL khi đổi giữa "có giờ" và "chỉ có ngày".
  Future<void> upsert(DayTask t) async {
    final foreign = await (_db.select(_db.taskRows)..where((r) => r.id.equals(t.id) & r.workspaceId.equals(_db.workspaceId).not())).getSingleOrNull();
    if (foreign != null) throw WorkspaceIdCollision('task', t.id);
    await _db.into(_db.taskRows).insertOnConflictUpdate(_row(t));
  }

  /// Thêm cả lô việc mới (mã chưa có) trong một lượt ghi.
  Future<void> insertAll(List<DayTask> tasks) => _db.batch((b) => b.insertAll(_db.taskRows, [for (final t in tasks) _row(t)]));

  TaskRowsCompanion _row(DayTask t) => TaskRowsCompanion(
        workspaceId: Value(_db.workspaceId),
        id: Value(t.id),
        title: Value(t.title),
        done: Value(t.done),
        revision: Value(t.revision),
        dueDate: Value(t.dueDate),
        dueUtc: Value(t.dueUtc),
        tz: Value(t.tz),
        assigneeId: Value(t.assigneeId),
        noteId: Value(t.noteId),
        blockId: Value(t.blockId),
        remindMinutes: Value(t.remindMinutes),
      );

  Future<DayTask?> byId(String id) async {
    final r = await (_db.select(_db.taskRows)..where((t) => t.id.equals(id) & _ws(t))).getSingleOrNull();
    return r == null ? null : _toModel(r);
  }

  Future<int> delete(String id) => (_db.delete(_db.taskRows)..where((t) => t.id.equals(id) & _ws(t))).go();

  Future<List<DayTask>> all() async => _models(await (_db.select(_db.taskRows)..where(_ws)..orderBy(_order)).get());

  /// Có giờ: hạn trong [fromUtc, toUtc); chỉ-có-ngày: ngày hạn trong [fromDay, toDay].
  Future<List<DayTask>> inWindow(CalendarWindow w) async {
    final q = _db.select(_db.taskRows)
      ..where((t) => _ws(t) & ((t.dueUtc.isBiggerOrEqualValue(w.fromUtc) & t.dueUtc.isSmallerThanValue(w.toUtc)) | (t.dueDate.isBiggerOrEqualValue(w.fromDay) & t.dueDate.isSmallerOrEqualValue(w.toDay))))
      ..orderBy(_order);
    return _unhidden(_models(await q.get()));
  }

  /// Ứng viên quá hạn (đang được hiện): chưa xong, và hạn trước [dayUtc] (chỉ-có-ngày) hoặc trước [instantUtc] (có giờ).
  /// Lọc ngay trong SQL vì hàm này chạy lại sau mỗi lần ghi vào DB (Q301).
  Future<List<DayTask>> openDueBefore({required DateTime instantUtc, required DateTime dayUtc}) async {
    final q = _db.select(_db.taskRows)
      ..where((t) => _ws(t) & t.done.equals(false) & (t.dueUtc.isSmallerThanValue(instantUtc) | t.dueDate.isSmallerThanValue(dayUtc)))
      ..orderBy(_order);
    return _unhidden(_models(await q.get()));
  }

  /// Mọi việc đang được hiện và nhắc: bỏ việc của ghi chú đang ở thùng rác (Q296; dữ liệu vẫn giữ, khôi phục thì hiện lại).
  /// Ghi chú không có trong máy (đã xóa hẳn hay chưa kéo về, ví dụ ghi chú khóa) thì việc vẫn hiện.
  Future<List<DayTask>> visible() async => _unhidden(await all());

  Future<List<DayTask>> _unhidden(List<DayTask> tasks) async {
    if (tasks.every((t) => t.noteId.isEmpty)) return tasks;
    // Chỉ đọc mã: nội dung ghi chú trong thùng rác có thể rất lớn mà hàm này chạy mỗi lần lịch đọc lại.
    final id = _db.noteRows.id;
    final rows = await (_db.selectOnly(_db.noteRows)
          ..addColumns([id])
          ..where(_db.noteRows.deletedAt.isNotNull() & _db.noteRows.workspaceId.equals(_db.workspaceId)))
        .get();
    final trashed = {for (final r in rows) r.read(id)!};
    return [for (final t in tasks) if (!trashed.contains(t.noteId)) t];
  }

  List<OrderClauseGenerator<$TaskRowsTable>> get _order => [(t) => OrderingTerm.asc(coalesce([t.dueUtc, t.dueDate])), (t) => OrderingTerm.asc(t.id)];

  List<DayTask> _models(List<TaskRow> rows) => [for (final r in rows) ?_toModel(r)];

  /// Null khi dòng không có hạn nào (dữ liệu hỏng): bỏ qua, không làm đổ cả danh sách (Q328).
  DayTask? _toModel(TaskRow r) => r.dueUtc == null && r.dueDate == null
      ? null
      : r.dueUtc != null
      ? DayTask.timed(id: r.id, title: r.title, dueUtc: r.dueUtc!.toUtc(), tz: r.tz ?? 'UTC', done: r.done, revision: r.revision, assigneeId: r.assigneeId, noteId: r.noteId, blockId: r.blockId, remindMinutes: r.remindMinutes)
      : DayTask.dated(id: r.id, title: r.title, dueDate: r.dueDate!.toUtc(), done: r.done, revision: r.revision, assigneeId: r.assigneeId, noteId: r.noteId, blockId: r.blockId, remindMinutes: r.remindMinutes);
}
