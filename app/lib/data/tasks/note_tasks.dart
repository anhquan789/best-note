import '../../core/models/workspace_role.dart';
import '../models/day_task.dart';
import '../models/note_document.dart';

class NoteTaskException implements Exception {
  const NoteTaskException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Ai được giao việc/đặt hạn trong ghi chú: chủ sở hữu, quản trị viên, người chỉnh sửa.
bool canAssignTasks(WorkspaceRole role) => throw UnimplementedError();

/// Sinh việc có hạn từ khối việc [blockId] của [doc]: tiêu đề và trạng thái xong lấy từ khối, mang liên kết ghi chú/khối, người nhận (phải là thành viên) và hạn.
/// Đúng MỘT trong [dueDate] (chỉ có ngày) hoặc [dueUtc]+[tz] (có giờ). Lỗi → [NoteTaskException].
DayTask taskFromBlock(NoteDocument doc, String blockId, {required String id, String assigneeId = '', required Set<String> members, DateTime? dueDate, DateTime? dueUtc, String? tz}) => throw UnimplementedError();

/// Đẩy trạng thái xong và tiêu đề của [task] vào khối tương ứng của [doc]; không thuộc ghi chú này hoặc khối không còn thì trả đúng [doc] đầu vào.
NoteDocument applyTaskToDocument(NoteDocument doc, DayTask task) => throw UnimplementedError();

class TaskSync {
  const TaskSync(this.task, this.orphaned);
  final DayTask task;

  /// Việc gắn với một khối nhưng khối đã bị xóa hoặc không còn là khối việc.
  final bool orphaned;
}

/// Kéo trạng thái xong và tiêu đề từ khối trong [doc] về [task]; khối mất thì việc mồ côi (giữ nguyên nội dung).
TaskSync syncTaskFromDocument(DayTask task, NoteDocument doc) => throw UnimplementedError();

List<DayTask> tasksAssignedTo(List<DayTask> tasks, String memberId) => throw UnimplementedError();

List<DayTask> tasksOfNote(List<DayTask> tasks, String noteId) => throw UnimplementedError();
