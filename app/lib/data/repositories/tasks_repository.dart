import '../errors/err_code.dart';
import '../models/day_task.dart';

/// Việc có hạn của không gian hiện tại. M4: bản thật đọc `workspaces/{wid}/tasks` qua Drift (offline-first).
/// Quyền (tạo/sửa việc: editor+) PHẢI do Security Rules thực thi.
abstract class TasksRepository {
  /// Tải việc có hạn trong khoảng ngày [from]..[to] (bao gồm; cùng khoảng với lịch) chứ không phải toàn bộ; [today] là ngày hôm nay của
  /// người xem (bản giả sinh dữ liệu quanh ngày này). Ngoài khoảng đó cần mạng.
  Future<TasksData> load({required DateTime today, required DateTime from, required DateTime to});

  /// Lưu việc mới; `task.id` là UUID máy khách nên lệnh IDEMPOTENT (gọi lại cùng id là upsert, không tạo trùng).
  Future<DayTask> create(DayTask task);

  /// Ghi việc; `task.revision` là revision người dùng đã thấy. Đã có bản mới hơn thì ném [TaskException.conflict] (không ghi đè).
  Future<DayTask> update(DayTask task);
}

/// Kho xóa được việc (dùng khi hoàn tác lượt nhập). Tách riêng: chưa màn nào khác xóa việc.
abstract class TaskRemover {
  Future<void> remove(String id);
}

class TaskException implements Exception {
  const TaskException(this.message) : remote = null;

  /// Việc đã được sửa ở nơi khác; [remote] là bản mới nhất.
  TaskException.conflict(DayTask this.remote) : message = ErrCode.taskEditedElsewhere.msg;
  final String message;
  final DayTask? remote;

  bool get isConflict => remote != null;

  @override
  String toString() => message;
}
