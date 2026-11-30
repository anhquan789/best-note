import 'package:drift/drift.dart';

import '../../core/models/workspace_role.dart';
import '../models/calendar_event.dart';
import '../models/day_task.dart';
import '../models/folder.dart';
import '../models/member.dart';
import '../models/note_template.dart';
import '../models/tag.dart';
import 'calendar_window.dart';
import 'note_record.dart';

/// Khung khai báo để test biên dịch (bước ĐỎ). Cài đặt thật bằng Drift ở bước XANH.
class AppDatabase {
  AppDatabase(QueryExecutor executor);

  int get schemaVersion => throw UnimplementedError('schemaVersion');
  NotesDao get notes => throw UnimplementedError('notes');
  FoldersDao get folders => throw UnimplementedError('folders');
  TagsDao get tags => throw UnimplementedError('tags');
  TemplatesDao get templates => throw UnimplementedError('templates');
  EventsDao get events => throw UnimplementedError('events');
  TasksDao get tasks => throw UnimplementedError('tasks');
  MembersDao get members => throw UnimplementedError('members');

  /// Chạy truy vấn thô (dùng trong test để kiểm chỉ mục, bảng, ràng buộc).
  Future<List<Map<String, Object?>>> raw(String sql, [List<Object?> args = const []]) => throw UnimplementedError('raw');
  Future<void> close() => throw UnimplementedError('close');
}

class NotesDao {
  /// Thêm ghi chú mới cùng khối và thẻ, trong một giao dịch. Id đã có thì ném.
  Future<void> insert(NoteRecord note) => throw UnimplementedError();

  /// Ghi đè toàn bộ ghi chú (siêu dữ liệu, khối, thẻ) trong một giao dịch; chưa có thì thêm.
  Future<void> upsert(NoteRecord note) => throw UnimplementedError();
  Future<NoteRecord?> byId(String id) => throw UnimplementedError();

  /// Ghi chú còn hoạt động: ghim trước, rồi mới sửa gần nhất trước, rồi theo id.
  Future<List<NoteRecord>> listActive() => throw UnimplementedError();

  /// Thùng rác: xóa gần nhất trước.
  Future<List<NoteRecord>> listTrashed() => throw UnimplementedError();
  Future<void> setPinned(String id, bool pinned) => throw UnimplementedError();

  /// [folderId] rỗng hoặc null = bỏ khỏi thư mục.
  Future<void> moveToFolder(String id, String? folderId) => throw UnimplementedError();
  Future<void> setTags(String id, List<String> tagIds) => throw UnimplementedError();
  Future<void> softDelete(String id, {required String by, required DateTime at}) => throw UnimplementedError();
  Future<void> restore(String id) => throw UnimplementedError();

  /// Xóa hẳn (kèm khối và liên kết thẻ). Trả số ghi chú đã xóa (0 nếu không tồn tại).
  Future<int> purge(String id) => throw UnimplementedError();

  /// Xóa hẳn mọi ghi chú trong thùng rác có deletedAt trước [cutoff] (nghiêm ngặt). Trả số đã xóa.
  Future<int> purgeTrashedBefore(DateTime cutoff) => throw UnimplementedError();
}

class FoldersDao {
  Future<void> insert(Folder folder) => throw UnimplementedError();
  Future<List<Folder>> all() => throw UnimplementedError();
  Future<void> update(String id, {String? name, int? colorIndex}) => throw UnimplementedError();

  /// Xóa thư mục: ghi chú trong đó không bị xóa mà về "không thư mục". Trả số thư mục đã xóa.
  Future<int> delete(String id) => throw UnimplementedError();
}

class TagsDao {
  Future<void> insert(Tag tag) => throw UnimplementedError();
  Future<List<Tag>> all() => throw UnimplementedError();
  Future<void> update(String id, {String? name, int? colorIndex}) => throw UnimplementedError();

  /// Xóa thẻ và gỡ khỏi mọi ghi chú. Trả số thẻ đã xóa.
  Future<int> delete(String id) => throw UnimplementedError();
}

class TemplatesDao {
  Future<void> insert(NoteTemplate template) => throw UnimplementedError();
  Future<List<NoteTemplate>> all() => throw UnimplementedError();
  Future<void> rename(String id, String name) => throw UnimplementedError();
  Future<int> delete(String id) => throw UnimplementedError();
}

class EventsDao {
  /// Thêm hoặc ghi đè theo id (idempotent).
  Future<void> upsert(CalendarEvent event) => throw UnimplementedError();
  Future<CalendarEvent?> byId(String id) => throw UnimplementedError();
  Future<int> delete(String id) => throw UnimplementedError();

  /// Mọi sự kiện, theo thời điểm bắt đầu rồi id.
  Future<List<CalendarEvent>> all() => throw UnimplementedError();

  /// Sự kiện giao với [window], theo thời điểm bắt đầu rồi id.
  Future<List<CalendarEvent>> inWindow(CalendarWindow window) => throw UnimplementedError();
}

class TasksDao {
  Future<void> upsert(DayTask task) => throw UnimplementedError();
  Future<DayTask?> byId(String id) => throw UnimplementedError();
  Future<int> delete(String id) => throw UnimplementedError();
  Future<List<DayTask>> all() => throw UnimplementedError();

  /// Việc có hạn trong [window] (có giờ: [fromUtc, toUtc); chỉ-có-ngày: [fromDay, toDay]), theo hạn rồi id.
  Future<List<DayTask>> inWindow(CalendarWindow window) => throw UnimplementedError();
}

class MembersDao {
  Future<void> upsert(Member member) => throw UnimplementedError();
  Future<List<Member>> all() => throw UnimplementedError();
  Future<void> setRole(String id, WorkspaceRole role) => throw UnimplementedError();
  Future<int> delete(String id) => throw UnimplementedError();
}
