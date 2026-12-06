import '../../core/models/workspace_role.dart';
import '../models/day_task.dart';
import '../models/note_document.dart';
import '../reminders/task_reminders.dart' show normalizeTaskRemind;

class NoteTaskException implements Exception {
  const NoteTaskException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Ai được giao việc/đặt hạn trong ghi chú: chủ sở hữu, quản trị viên, người chỉnh sửa.
bool canAssignTasks(WorkspaceRole role) => role == WorkspaceRole.owner || role == WorkspaceRole.admin || role == WorkspaceRole.editor;

DocBlock? _block(NoteDocument doc, String blockId) {
  if (blockId.isEmpty) return null;
  for (final b in doc.blocks) {
    if (b.id == blockId) return b;
  }
  return null;
}

/// Sinh việc có hạn từ khối việc [blockId] của [doc]: tiêu đề và trạng thái xong lấy từ khối, mang liên kết ghi chú/khối, người nhận (phải là thành viên) và hạn.
/// Đúng MỘT trong [dueDate] (chỉ có ngày) hoặc [dueUtc]+[tz] (có giờ). Lỗi → [NoteTaskException].
DayTask taskFromBlock(NoteDocument doc, String blockId, {required String id, String assigneeId = '', required Set<String> members, DateTime? dueDate, DateTime? dueUtc, String? tz, int? remindMinutes}) {
  final b = _block(doc, blockId);
  if (b == null) throw const NoteTaskException('Không tìm thấy khối việc trong ghi chú.');
  if (b.kind != DocBlockKind.task) throw const NoteTaskException('Chỉ giao việc cho khối việc cần làm.');
  final title = b.text.trim();
  if (title.isEmpty) throw const NoteTaskException('Hãy nhập nội dung việc trước khi giao.');
  if (assigneeId.isNotEmpty && !members.contains(assigneeId)) throw const NoteTaskException('Người được giao không còn trong không gian làm việc.');
  if (dueUtc != null) {
    if (dueDate != null) throw const NoteTaskException('Chỉ chọn một kiểu hạn.');
    if (tz == null || tz.isEmpty) throw const NoteTaskException('Hạn có giờ cần múi giờ.');
    return DayTask.timed(id: id, title: title, dueUtc: dueUtc, tz: tz, done: b.done, assigneeId: assigneeId, noteId: doc.id, blockId: b.id, remindMinutes: normalizeTaskRemind(remindMinutes));
  }
  if (dueDate == null) throw const NoteTaskException('Hãy chọn hạn cho việc.');
  return DayTask.dated(id: id, title: title, dueDate: dueDate, done: b.done, assigneeId: assigneeId, noteId: doc.id, blockId: b.id, remindMinutes: normalizeTaskRemind(remindMinutes));
}

/// Đẩy trạng thái xong và tiêu đề của [task] vào khối tương ứng của [doc]; không thuộc ghi chú này hoặc khối không còn thì trả đúng [doc] đầu vào.
NoteDocument applyTaskToDocument(NoteDocument doc, DayTask task) {
  if (task.noteId != doc.id) return doc;
  final b = _block(doc, task.blockId);
  if (b == null || b.kind != DocBlockKind.task) return doc;
  return doc.copyWith(blocks: [for (final x in doc.blocks) x.id == b.id ? x.copyWith(done: task.done, text: task.title) : x]);
}

class TaskSync {
  const TaskSync(this.task, this.orphaned);
  final DayTask task;

  /// Việc gắn với một khối nhưng khối đã bị xóa hoặc không còn là khối việc.
  final bool orphaned;
}

/// Kéo trạng thái xong và tiêu đề từ khối trong [doc] về [task]; khối mất thì việc mồ côi (giữ nguyên nội dung).
TaskSync syncTaskFromDocument(DayTask task, NoteDocument doc) {
  if (task.noteId.isEmpty || task.blockId.isEmpty) return TaskSync(task, false);
  final b = task.noteId == doc.id ? _block(doc, task.blockId) : null;
  if (b == null || b.kind != DocBlockKind.task) return TaskSync(task, true);
  final title = b.text.trim();
  if (title == task.title && b.done == task.done) return TaskSync(task, false);
  return TaskSync(task.copyWith(title: title.isEmpty ? task.title : title, done: b.done), false);
}

List<DayTask> tasksAssignedTo(List<DayTask> tasks, String memberId) => memberId.isEmpty ? const [] : [for (final t in tasks) if (t.assigneeId == memberId) t];

List<DayTask> tasksOfNote(List<DayTask> tasks, String noteId) => noteId.isEmpty ? const [] : [for (final t in tasks) if (t.noteId == noteId) t];
