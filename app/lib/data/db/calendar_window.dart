/// Cửa sổ thời gian để tải sự kiện/việc theo ngày của người xem.
/// Việc/sự kiện CÓ GIỜ so theo thời điểm UTC [fromUtc, toUtc) (nửa mở); CẢ NGÀY/chỉ-có-ngày so theo ngày thuần
/// [fromDay, toDay] (bao gồm, dạng `DateTime.utc(y, m, d)`), nên không bị lệch khi người xem ở múi giờ khác.
class CalendarWindow {
  const CalendarWindow({required this.fromUtc, required this.toUtc, required this.fromDay, required this.toDay});

  /// Các ngày [fromDay]..[toDay] (bao gồm, lịch của người xem) ở múi giờ IANA [tz] → cửa sổ tương ứng.
  factory CalendarWindow.days(DateTime fromDay, DateTime toDay, String tz) => throw UnimplementedError('CalendarWindow.days');

  final DateTime fromUtc, toUtc, fromDay, toDay;
}
