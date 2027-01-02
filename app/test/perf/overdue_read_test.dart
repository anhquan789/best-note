import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/drift/drift_tasks_repository.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q301: tìm việc quá hạn chạy lại sau mỗi lần ghi vào DB, nên chỉ được đọc ra những hàng có thể quá hạn. Đếm số hàng, không đo giờ.
class _Rows extends QueryInterceptor {
  var taskRows = 0;
  @override
  Future<List<Map<String, Object?>>> runSelect(QueryExecutor executor, String statement, List<Object?> args) async {
    final out = await executor.runSelect(statement, args);
    if (statement.contains('FROM "tasks"')) taskRows += out.length;
    return out;
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final today = DateTime(2026, 12, 27);

  Future<(AppDatabase, _Rows)> open(List<DayTask> tasks) async {
    final rows = _Rows();
    final db = AppDatabase(NativeDatabase.memory().interceptWith(rows), workspaceId: 'p_u');
    addTearDown(db.close);
    for (final t in tasks) {
      await db.tasks.upsert(t);
    }
    rows.taskRows = 0;
    return (db, rows);
  }

  test('200 việc cũ đã xong và việc tương lai không bị đọc ra', () async {
    final (db, rows) = await open([
      for (var i = 0; i < 100; i++) DayTask.dated(id: 'xong$i', title: 'x', dueDate: DateTime.utc(2026, 1, 1), done: true),
      for (var i = 0; i < 100; i++) DayTask.timed(id: 'gio$i', title: 'x', dueUtc: DateTime.utc(2026, 2, 1), tz: 'Asia/Tokyo', done: true),
      for (var i = 0; i < 50; i++) DayTask.dated(id: 'sau$i', title: 'x', dueDate: DateTime.utc(2027, 1, 1)),
      DayTask.dated(id: 'tre-ngay', title: 'x', dueDate: DateTime.utc(2026, 12, 20)),
      DayTask.timed(id: 'tre-gio', title: 'x', dueUtc: DateTime.utc(2026, 12, 20), tz: 'Asia/Tokyo'),
    ]);
    final got = await DriftTasksRepository(db, timeZone: () => 'Asia/Tokyo').openBefore(today);
    expect(got.map((t) => t.id).toSet(), {'tre-ngay', 'tre-gio'});
    expect(rows.taskRows, 2);
  });

  test('quanh nửa đêm và ở nhiều múi giờ: đúng như định nghĩa "ngày hạn theo người xem trước hôm nay"', () async {
    final tasks = [
      for (var h = -40; h <= 40; h++) DayTask.timed(id: 'h$h', title: 'x', dueUtc: DateTime.utc(2026, 12, 27).add(Duration(minutes: h * 30)), tz: 'Asia/Tokyo'),
      for (var d = -2; d <= 2; d++) DayTask.dated(id: 'd$d', title: 'x', dueDate: DateTime.utc(2026, 12, 27 + d)),
    ];
    final (db, _) = await open(tasks);
    for (final tz in ['UTC', 'Asia/Tokyo', 'Asia/Ho_Chi_Minh', 'America/Los_Angeles', 'Pacific/Kiritimati', 'Pacific/Pago_Pago']) {
      final got = await DriftTasksRepository(db, timeZone: () => tz).openBefore(today);
      expect(got.map((t) => t.id).toSet(), {for (final t in tasks) if (t.dayIn(tz).isBefore(today)) t.id}, reason: tz);
    }
  });
}
