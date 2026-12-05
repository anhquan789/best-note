// Chữ thành sự kiện (SCR-NOTE-TOEVENT): nhận ra ngày giờ tiếng Việt/Nhật trong chữ. Chỉ chạy trên máy, logic thuần.
class DateHit {
  const DateHit({required this.start, required this.end, required this.text, required this.day, this.minuteOfDay, this.askMinutes = const []});
  final int start, end;
  final String text;

  /// Ngày (00:00, giờ địa phương của người xem).
  final DateTime day;

  /// Phút trong ngày; null = chưa có giờ.
  final int? minuteOfDay;

  /// Khi mơ hồ (ví dụ "5h" sáng hay chiều): các lựa chọn để hỏi lại; rỗng = rõ.
  final List<int> askMinutes;
  bool get ambiguous => askMinutes.isNotEmpty;
}

/// [now] là giờ địa phương hiện tại của người xem.
List<DateHit> parseDateHits(String text, DateTime now) => throw UnimplementedError();

/// Đổi ngày + [minute] (mặc định giờ trong hit) sang UTC theo múi giờ [tz].
DateTime hitStartUtc(DateHit hit, String tz, {int? minute}) => throw UnimplementedError();
