import 'dart:async';

import '../errors/err_code.dart';
import '../../core/utils/zoned_time.dart';
import '../models/day_task.dart';
import '../repositories/tasks_repository.dart';

/// Dữ liệu mẫu theo prototype (sinh tương đối quanh "hôm nay"), chỉ dùng cho debug và test.
class FakeTasksRepository implements TasksRepository, TaskRemover, TaskLookup {
  FakeTasksRepository({this.failSave = false, this.empty = false});

  /// Không sinh dữ liệu mẫu (lịch/ngày trống).
  final bool empty;

  /// Giả lập lỗi khi lưu (để thử hoàn lại).
  bool failSave;
  final _items = <String, DayTask>{};
  bool _seeded = false;

  @override
  Future<DayTask?> find(String id) async => _items[id];

  @override
  Future<TasksData> load({required DateTime today, required DateTime from, required DateTime to}) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (!_seeded && !empty) {
      _seeded = true;
      DateTime d(int off) => DateTime(today.year, today.month, today.day + off);
      for (final t in [
        DayTask.dated(id: 't1', title: 'Chốt phạm vi quý 4', dueDate: d(0), done: true, revision: 1),
        DayTask.dated(id: 't2', title: 'Gửi báo giá cho Kuma', dueDate: d(0), revision: 1),
        DayTask.timed(id: 't3', title: '議事録を共有する', dueUtc: utcFromWall(DateTime(today.year, today.month, today.day, 16), 'Asia/Ho_Chi_Minh'), tz: 'Asia/Ho_Chi_Minh', revision: 1),
        DayTask.dated(id: 't4', title: 'Chuẩn bị demo khách Nhật', dueDate: d(1), revision: 1),
        DayTask.dated(id: 't5', title: 'Nộp báo cáo tuần trước', dueDate: d(-2), revision: 1),
      ]) {
        _items[t.id] = t;
      }
    }
    // Chỉ trả việc trong khoảng đã yêu cầu (việc giờ lấy ngày UTC ± 1 ngày để không sót vì chênh múi giờ).
    bool inRange(DayTask t) {
      final d = t.dayIn('UTC');
      return !d.isBefore(from.subtract(const Duration(days: 1))) && !d.isAfter(to.add(const Duration(days: 1)));
    }

    return TasksData(tasks: _items.values.where(inRange).toList(), from: from, to: to);
  }

  @override
  Future<DayTask> create(DayTask task) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (failSave) throw TaskException(ErrCode.taskSaveFailed.msg);
    final cur = _items[task.id];
    if (cur != null) return cur; // idempotent: gửi lại không ghi đè
    final saved = task.copyWith(revision: task.revision + 1);
    _items[task.id] = saved;
    return saved;
  }

  @override
  Future<DayTask> update(DayTask task) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (failSave) throw TaskException(ErrCode.taskSaveFailed.msg);
    final cur = _items[task.id];
    if (cur == null) throw TaskException(ErrCode.taskNotFoundElsewhere.msg);
    if (cur.revision != task.revision) throw TaskException.conflict(cur);
    final saved = task.copyWith(revision: cur.revision + 1);
    _items[task.id] = saved;
    return saved;
  }

  @override
  Future<void> remove(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (failSave) throw TaskException(ErrCode.taskSaveFailed.msg);
    _items.remove(id);
  }

  /// Mô phỏng người khác vừa đổi trạng thái hoàn thành của việc [id] (tăng revision).
  void simulateRemoteToggle(String id) {
    final cur = _items[id];
    if (cur != null) _items[id] = cur.copyWith(done: !cur.done, revision: cur.revision + 1);
  }
}
