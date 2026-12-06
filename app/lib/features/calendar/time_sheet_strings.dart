/// Chuỗi của bảng chọn giờ (SCR-CAL-TIME). TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class TimeSheetStrings {
  static const title = 'Chọn giờ';
  static const step = 'Bước 15 phút';
  static const hourGroup = 'Giờ và phút';
  static const hour = 'Giờ';
  static const minute = 'Phút';
  static const endsAfter = 'Kết thúc sau';
  static const durations = [15, 30, 45, 60, 90, 120];

  static String duration(int minutes) {
    final h = minutes ~/ 60, m = minutes % 60;
    if (h == 0) return '$m phút';
    return m == 0 ? '$h giờ' : '$h giờ $m phút';
  }

  static String summary(String from, String to, int minutes) => 'Từ $from đến $to · ${duration(minutes)}';
  static String dstGap(String picked, String actual) => 'Giờ $picked không có vào ngày này (đồng hồ nhảy giờ), sẽ lưu thành $actual.';
}
