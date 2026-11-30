import '../models/day_task.dart';

/// Việc có hạn của không gian hiện tại. M4: bản thật đọc `workspaces/{wid}/tasks` qua Drift (offline-first).
/// Quyền (tạo/sửa việc: editor+) PHẢI do Security Rules thực thi.
abstract class TasksRepository {
  /// Tải toàn bộ việc; [today] là ngày hôm nay của người xem (bản giả sinh dữ liệu quanh ngày này).
  Future<List<DayTask>> load(DateTime today);

  /// Lưu việc mới; `task.id` là UUID máy khách nên lệnh IDEMPOTENT (gọi lại cùng id là upsert, không tạo trùng).
  Future<DayTask> create(DayTask task);

  /// Ghi việc; `task.revision` là revision người dùng đã thấy. Đã có bản mới hơn thì ném [TaskException.conflict] (không ghi đè).
  Future<DayTask> update(DayTask task);
}

class TaskException implements Exception {
  const TaskException(this.message) : remote = null;

  /// Việc đã được sửa ở nơi khác; [remote] là bản mới nhất.
  const TaskException.conflict(DayTask this.remote) : message = 'Việc đã được sửa ở nơi khác';
  final String message;
  final DayTask? remote;

  bool get isConflict => remote != null;

  @override
  String toString() => message;
}
