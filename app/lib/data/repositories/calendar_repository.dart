import '../calendar/recurrence_edit.dart';
import '../errors/err_code.dart';
import '../models/calendar_event.dart';

/// Kho ghi được cả lô sự kiện mới (mã mới) trong một lượt (Q354).
abstract class BulkEventImport {
  Future<void> createImportedEvents(List<CalendarEvent> events);
}

/// Sự kiện của không gian hiện tại. M4: bản thật đọc `workspaces/{wid}/events` qua Drift (offline-first), mở rộng RRULE.
/// Quyền (tạo/sửa/xóa sự kiện: editor+) PHẢI do Security Rules thực thi.
abstract class CalendarRepository {
  /// Tải sự kiện quanh [around] (mặc định ±2 tháng đã có trên máy).
  Future<CalendarData> load(DateTime around);

  /// Lưu sự kiện; `draft.id` là mã thật do máy khách sinh (UUID) nên lệnh này IDEMPOTENT: gọi lại cùng id là upsert, không tạo trùng
  /// (người dùng bấm Lưu lại sau khi mất mạng, hàng đợi offline phát lại). Trả về sự kiện đã lưu. Lỗi: [CalendarException].
  Future<CalendarEvent> createEvent(CalendarEvent draft);

  /// Ghi sự kiện theo id; `event.revision` là revision người dùng đã thấy. Đã có bản mới hơn thì ném [CalendarException.conflict]
  /// (không ghi đè). Trả về sự kiện đã lưu với revision mới. Lỗi: [CalendarException].
  Future<CalendarEvent> updateEvent(CalendarEvent event);

  /// Xóa sự kiện theo id khi [revision] khớp bản hiện có, nếu đã bị sửa ở nơi khác thì ném [CalendarException.conflict] (không xóa
  /// nhầm bản đã đổi). Xóa sự kiện không tồn tại không phải lỗi (idempotent). Lỗi: [CalendarException].
  Future<void> deleteEvent(String id, {required int revision});

  /// Áp dụng MỘT thao tác sửa/xóa theo phạm vi lên sự kiện lặp ([ScopedChange] từ `applyScopedEdit`/`applyScopedDelete`), nguyên tử:
  /// hoặc ghi hết hoặc không ghi gì. Chuỗi gốc ([ScopedChange.seriesId]) so-sánh-và-đặt với `seriesBaseRevision`: khác thì ném
  /// [CalendarException.conflict] TRƯỚC khi ghi bất cứ thứ gì (nên phát lại cùng lệnh sau khi đã thành công là xung đột, không tạo trùng).
  /// Bản ghi mới (id chưa có) được tạo; chuỗi gốc được cập nhật (revision +1); các id trong `deletes` bị xóa (id không còn: bỏ qua).
  /// Sửa chuỗi không còn tồn tại là lỗi thường. Trả về các sự kiện đã lưu theo thứ tự `upserts`.
  Future<List<CalendarEvent>> applyScoped(ScopedChange change);
}

/// Kho có toàn bộ dữ liệu trong máy nên đọc thêm được ngoài khoảng nền (Q299). Kho giả không cài.
abstract class CalendarRangeSource {
  Future<List<CalendarEvent>> range(DateTime from, DateTime to);
  Future<List<CalendarEvent>> byIds(Set<String> ids);
  Future<List<CalendarEvent>> allEvents();

  /// Sự kiện có tờ ghi chú riêng [noteId]; null nếu không có.
  Future<CalendarEvent?> ofNote(String noteId);
}

class CalendarException implements Exception {
  const CalendarException(this.message, {this.noAccess = false}) : remote = null;

  /// Sự kiện đã được sửa ở nơi khác; [remote] là bản mới nhất.
  CalendarException.conflict(CalendarEvent this.remote) : message = ErrCode.eventEditedElsewhere.msg, noAccess = false;
  final String message;
  final bool noAccess;
  final CalendarEvent? remote;

  bool get isConflict => remote != null;

  /// Sự kiện đang sửa không còn (đã bị xóa ở nơi khác).
  bool get isGone => message == ErrCode.eventNotFoundElsewhere.msg || message == ErrCode.eventNotFoundDeleted.msg;
  @override
  String toString() => message;
}
