import '../gcal/gcal.dart';

/// Lý do kết nối/tải Lịch Google thất bại.
enum GcalFailure { cancelled, blockedByAdmin, offline, tokenExpired, revoked, server }

class GcalException implements Exception {
  const GcalException(this.failure);
  final GcalFailure failure;
  @override
  String toString() => 'GcalException($failure)';
}

class GcalConnectResult {
  const GcalConnectResult({required this.account, required this.calendars});
  final GcalAccount account;
  final List<GcalCalendar> calendars;
}

/// Cổng Lịch Google (chỉ đọc). M4: bản thật dùng Google Sign-In/OAuth với quyền `calendar.readonly` (nhiều khả năng cần máy chủ lưu refresh token);
/// token không bao giờ nằm trong dữ liệu chia sẻ cho đồng đội.
abstract class GcalGateway {
  /// Mở màn đồng ý của Google (hoặc hủy/bị chặn bởi quản trị viên Google của tổ chức).
  Future<GcalConnectResult> connect();

  /// Đọc sự kiện của các lịch [calendarIds] trong [fromUtc, toUtc). Chỉ đọc.
  Future<List<ExternalEvent>> fetchEvents(List<String> calendarIds, {required DateTime fromUtc, required DateTime toUtc});

  /// Thu hồi quyền đã cấp ở Google.
  Future<void> revoke();
}
