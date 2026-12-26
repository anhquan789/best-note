import 'dart:ui' show Locale;

/// Nhãn ngày giờ hiển thị của lịch theo ngôn ngữ (vi/en/ja), tách khỏi phần tính toán ngày trong `calendar_dates.dart`.
/// TODO(chờ chủ dự án): thay bằng `intl` `DateFormat` + ARB; giữ chữ ký (nhận [Locale]) để chỉ đổi phần thân.
/// Tham số thứ (`weekday`) theo `DateTime.weekday`: 1 = Thứ Hai … 7 = Chủ Nhật.
class CalendarLabels {
  const CalendarLabels(this.locale, {this.use24h = true});
  final Locale locale;

  /// Giờ 24 giờ (mặc định) hay 12 giờ có SA/CH, AM/PM, 午前/午後.
  final bool use24h;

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

  /// Thứ kèm ngày đủ năm, ghi một lần: "Thứ Hai, 26/10/2026" / "Monday, 10/26/2026" / "2026年10月26日 月曜日".
  String dayFullLabel(DateTime d) => _code == 'ja' ? '${fullDate(d)} ${dowLong(d.weekday)}' : '${dowLong(d.weekday)}, ${fullDate(d)}';

  /// Ngày trong một danh sách trộn nhiều năm: cùng [thisYear] thì [dayLabel], khác năm thì [dayFullLabel].
  String dayInYear(DateTime d, int thisYear) => d.year == thisYear ? dayLabel(d) : dayFullLabel(d);

  /// "26/10 – 1/11/2026" / "Oct 26 – Nov 1, 2026" / "2026年10月26日〜11月1日" cho tuần từ [a] đến [b].
  String weekTitle(DateTime a, DateTime b) => switch (_code) {
        'en' => '${_enShort[a.month - 1]} ${a.day} – ${_enShort[b.month - 1]} ${b.day}, ${b.year}',
        'ja' => '${a.year}年${a.month}月${a.day}日〜${b.month}月${b.day}日',
        _ => '${a.day}/${a.month} – ${b.day}/${b.month}/${b.year}',
      };

  /// "26/10" / "10/26" / "10月26日".
  String dayMonth(DateTime d) => switch (_code) {
        'en' => '${d.month}/${d.day}',
        'ja' => '${d.month}月${d.day}日',
        _ => '${d.day}/${d.month}',
      };

  /// "26/10/2026" / "10/26/2026" / "2026年10月26日".
  String fullDate(DateTime d) => switch (_code) {
        'en' => '${d.month}/${d.day}/${d.year}',
        'ja' => '${d.year}年${d.month}月${d.day}日',
        _ => '${d.day}/${d.month}/${d.year}',
      };

  /// "Thứ Hai · 26/10" (đầu mỗi nhóm ngày trong danh sách).
  String agendaDay(DateTime d) => '${dowLong(d.weekday)} · ${dayMonth(d)}';

  /// Nhãn tương đối cho hôm qua/nay/mai ([diff] = số ngày so với hôm nay); ngày khác trả về rỗng.
  String relativeDay(int diff) => switch ((_code, diff)) {
        ('en', 0) => 'Today',
        ('en', 1) => 'Tomorrow',
        ('en', -1) => 'Yesterday',
        ('ja', 0) => '今日',
        ('ja', 1) => '明日',
        ('ja', -1) => '昨日',
        (_, 0) => 'Hôm nay',
        (_, 1) => 'Ngày mai',
        (_, -1) => 'Hôm qua',
        _ => '',
      };

  /// Giờ "09:05" (24 giờ) hoặc 12 giờ: "9:05 SA" (vi), "9:05 AM" (en), "午前9:05" (ja). 0 giờ = 12:xx sáng, 12 giờ = 12:xx chiều.
  String hm(DateTime d) {
    final mm = d.minute.toString().padLeft(2, '0');
    if (use24h) return '${d.hour.toString().padLeft(2, '0')}:$mm';
    final h12 = d.hour % 12 == 0 ? 12 : d.hour % 12, am = d.hour < 12;
    return switch (_code) {
      'ja' => '${am ? '午前' : '午後'}$h12:$mm',
      'en' => '$h12:$mm ${am ? 'AM' : 'PM'}',
      _ => '$h12:$mm ${am ? 'SA' : 'CH'}',
    };
  }

  /// "3 sự kiện" / "Không có sự kiện".
  String eventCount(int n) => switch (_code) {
        'en' => n == 0 ? 'No events' : '$n ${n == 1 ? 'event' : 'events'}',
        'ja' => n == 0 ? '予定なし' : '$n件',
        _ => n == 0 ? 'Không có sự kiện' : '$n sự kiện',
      };

  String withNotes(int n) => switch (_code) {
        'en' => '$n with notes',
        'ja' => 'ノートあり$n件',
        _ => '$n có ghi chú',
      };

  /// "20 phút" / "1 giờ" / "1 giờ 20 phút".
  String duration(int mins) {
    final h = mins ~/ 60, m = mins % 60;
    return switch (_code) {
      'en' => h == 0 ? '${m}m' : (m == 0 ? '${h}h' : '${h}h ${m}m'),
      'ja' => h == 0 ? '$m分' : (m == 0 ? '$h時間' : '$h時間$m分'),
      _ => h == 0 ? '$m phút' : (m == 0 ? '$h giờ' : '$h giờ $m phút'),
    };
  }

  /// "sau 20 phút" / "in 20m" / "20分後".
  String startsIn(int mins) => switch (_code) {
        'en' => 'in ${duration(mins)}',
        'ja' => '${duration(mins)}後',
        _ => 'sau ${duration(mins)}',
      };

  static const _enShort = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  static const _enMonths = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
}
