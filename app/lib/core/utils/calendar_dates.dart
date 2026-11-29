/// Tiện ích ngày cho lịch. Tuần bắt đầu từ Thứ Hai (mặc định tiếng Việt, NFR-012).
/// TODO(i18n/prefs): tuần bắt đầu theo ngôn ngữ và cài đặt vùng (`region.firstDay`).
DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// Ngày đầu tháng của tháng cách [d] [n] tháng.
DateTime addMonths(DateTime d, int n) => DateTime(d.year, d.month + n, 1);

DateTime firstOfMonth(DateTime d) => DateTime(d.year, d.month, 1);

int daysInMonth(DateTime d) => DateTime(d.year, d.month + 1, 0).day;

/// Thứ Hai của tuần chứa [d].
DateTime weekStart(DateTime d) => addDays(dayOf(d), -((d.weekday - DateTime.monday) % 7));

/// 42 ngày (6 tuần) hiển thị cho tháng của [month], bắt đầu từ Thứ Hai.
List<DateTime> monthGrid(DateTime month) {
  final start = weekStart(firstOfMonth(month));
  return [for (var i = 0; i < 42; i++) addDays(start, i)];
}

const _dow = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
const _dowLong = ['Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy', 'Chủ Nhật'];

/// Tên thứ rút gọn theo cột (0 = Thứ Hai).
String dowShort(int col) => _dow[col % 7];

String dowLong(DateTime d) => _dowLong[d.weekday - 1];

/// "Tháng 10, 2026".
String monthTitle(DateTime d) => 'Tháng ${d.month}, ${d.year}';

/// "Thứ Hai, 26/10".
String dayLabel(DateTime d) => '${dowLong(d)}, ${d.day}/${d.month}';

String hm(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
