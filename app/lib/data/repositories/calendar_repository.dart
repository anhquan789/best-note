import '../models/calendar_event.dart';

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
}

class CalendarException implements Exception {
  const CalendarException(this.message, {this.noAccess = false}) : remote = null;

  /// Sự kiện đã được sửa ở nơi khác; [remote] là bản mới nhất.
  const CalendarException.conflict(CalendarEvent this.remote) : message = 'Sự kiện đã được sửa ở nơi khác', noAccess = false;
  final String message;
  final bool noAccess;
  final CalendarEvent? remote;

  bool get isConflict => remote != null;
  @override
  String toString() => message;
}
