import '../models/calendar_event.dart';

/// Sự kiện của không gian hiện tại. M4: bản thật đọc `workspaces/{wid}/events` qua Drift (offline-first), mở rộng RRULE.
/// Quyền (tạo/sửa/xóa sự kiện: editor+) PHẢI do Security Rules thực thi.
abstract class CalendarRepository {
  /// Tải sự kiện quanh [around] (mặc định ±2 tháng đã có trên máy).
  Future<CalendarData> load(DateTime around);

  /// Lưu sự kiện mới; [draft] chưa có id thật. Trả về sự kiện đã lưu (có id). Lỗi: [CalendarException].
  Future<CalendarEvent> createEvent(CalendarEvent draft);
}

class CalendarException implements Exception {
  const CalendarException(this.message, {this.noAccess = false});
  final String message;
  final bool noAccess;
  @override
  String toString() => message;
}
