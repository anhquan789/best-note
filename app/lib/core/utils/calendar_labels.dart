import 'dart:ui' show Locale;

/// Nhãn ngày giờ hiển thị của lịch theo ngôn ngữ (vi/en/ja), tách khỏi phần tính toán ngày trong `calendar_dates.dart`.
/// TODO(i18n): thay bằng `intl` `DateFormat` + ARB khi làm bước i18n; giữ chữ ký (nhận [Locale]) để chỉ đổi phần thân.
/// Tham số thứ (`weekday`) theo `DateTime.weekday`: 1 = Thứ Hai … 7 = Chủ Nhật.
class CalendarLabels {
  const CalendarLabels(this.locale);
  final Locale locale;

  static const _short = {
    'vi': ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'],
    'en': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    'ja': ['月', '火', '水', '木', '金', '土', '日'],
  };
  static const _long = {
    'vi': ['Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy', 'Chủ Nhật'],
    'en': ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'],
    'ja': ['月曜日', '火曜日', '水曜日', '木曜日', '金曜日', '土曜日', '日曜日'],
  };

  String get _code => _short.containsKey(locale.languageCode) ? locale.languageCode : 'vi';

  /// "T2" / "Mon" / "月".
  String dowShort(int weekday) => _short[_code]![(weekday - 1) % 7];

  String dowLong(int weekday) => _long[_code]![(weekday - 1) % 7];

  /// "Tháng 10, 2026" / "October 2026" / "2026年10月".
  String monthTitle(DateTime d) => switch (_code) {
        'en' => '${_enMonths[d.month - 1]} ${d.year}',
        'ja' => '${d.year}年${d.month}月',
        _ => 'Tháng ${d.month}, ${d.year}',
      };

  /// "Thứ Hai, 26/10" / "Monday, 10/26" / "10月26日 月曜日".
  String dayLabel(DateTime d) => switch (_code) {
        'en' => '${dowLong(d.weekday)}, ${d.month}/${d.day}',
        'ja' => '${d.month}月${d.day}日 ${dowLong(d.weekday)}',
        _ => '${dowLong(d.weekday)}, ${d.day}/${d.month}',
      };

  /// Giờ 24 giờ "09:05".
  String hm(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  static const _enMonths = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
}
