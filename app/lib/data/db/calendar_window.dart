import '../../core/utils/zoned_time.dart';

/// Cửa sổ thời gian để tải sự kiện/việc theo ngày của người xem.
/// Việc/sự kiện CÓ GIỜ so theo thời điểm UTC [fromUtc, toUtc) (nửa mở); CẢ NGÀY/chỉ-có-ngày so theo ngày thuần
/// [fromDay, toDay] (bao gồm, dạng `DateTime.utc(y, m, d)`), nên không bị lệch khi người xem ở múi giờ khác.
class CalendarWindow {
  const CalendarWindow({required this.fromUtc, required this.toUtc, required this.fromDay, required this.toDay});

  /// Các ngày [fromDay]..[toDay] (bao gồm, lịch của người xem) ở múi giờ IANA [tz] → cửa sổ tương ứng.
  /// Ngày chuyển giờ mùa hè dài 23 hoặc 25 giờ nên mốc UTC tính từ 00:00 tường của chính ngày đó, không cộng 24 giờ.
  factory CalendarWindow.days(DateTime fromDay, DateTime toDay, String tz) {
    final from = DateTime(fromDay.year, fromDay.month, fromDay.day);
    final last = DateTime(toDay.year, toDay.month, toDay.day);
    if (last.isBefore(from)) throw ArgumentError('toDay ($toDay) không được trước fromDay ($fromDay)');
    final next = DateTime(last.year, last.month, last.day + 1);
    return CalendarWindow(
      fromUtc: utcFromWall(from, tz),
      toUtc: utcFromWall(next, tz),
      fromDay: DateTime.utc(from.year, from.month, from.day),
      toDay: DateTime.utc(last.year, last.month, last.day),
    );
  }

  final DateTime fromUtc, toUtc, fromDay, toDay;
}
