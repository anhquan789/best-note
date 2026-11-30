import '../models/calendar_event.dart';

/// Sự kiện của không gian hiện tại. M4: bản thật đọc `workspaces/{wid}/events` qua Drift (offline-first), mở rộng RRULE.
/// Quyền (tạo/sửa/xóa sự kiện: editor+) PHẢI do Security Rules thực thi.
abstract class CalendarRepository {
  /// Tải sự kiện quanh [around] (mặc định ±2 tháng đã có trên máy).
  Future<CalendarData> load(DateTime around);

  /// Lưu sự kiện; `draft.id` là mã thật do máy khách sinh (UUID) nên lệnh này IDEMPOTENT: gọi lại cùng id là upsert, không tạo trùng
  /// (người dùng bấm Lưu lại sau khi mất mạng, hàng đợi offline phát lại). Trả về sự kiện đã lưu. Lỗi: [CalendarException].
  Future<CalendarEvent> createEvent(CalendarEvent draft);

  /// Ghi đè sự kiện theo id (idempotent). Lỗi: [CalendarException].
  Future<CalendarEvent> updateEvent(CalendarEvent event);

  /// Xóa sự kiện theo id; xóa sự kiện không tồn tại không phải lỗi (idempotent). Lỗi: [CalendarException].
  Future<void> deleteEvent(String id);
}

class CalendarException implements Exception {
  const CalendarException(this.message, {this.noAccess = false});
  final String message;
  final bool noAccess;
  @override
  String toString() => message;
}
