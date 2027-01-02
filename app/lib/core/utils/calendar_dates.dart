/// Tiện ích tính toán ngày cho lịch (không có chữ hiển thị — nhãn nằm ở `calendar_labels.dart`).
/// Ngày đầu tuần là tham số `firstDay` theo `DateTime.weekday` (mặc định Thứ Hai, NFR-012).
DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// Ngày đầu tháng của tháng cách [d] [n] tháng.
DateTime addMonths(DateTime d, int n) => DateTime(d.year, d.month + n, 1);

DateTime firstOfMonth(DateTime d) => DateTime(d.year, d.month, 1);

int daysInMonth(DateTime d) => DateTime(d.year, d.month + 1, 0).day;

/// Ngày đầu tuần ([firstDay], mặc định Thứ Hai) của tuần chứa [d].
DateTime weekStart(DateTime d, {int firstDay = DateTime.monday}) => addDays(dayOf(d), -((d.weekday - firstDay) % 7));

/// `DateTime.weekday` của cột [col] (0 = cột đầu) khi tuần bắt đầu từ [firstDay].
int weekdayOfColumn(int col, {int firstDay = DateTime.monday}) => (firstDay - 1 + col) % 7 + 1;

/// 42 ngày (6 tuần) hiển thị cho tháng của [month], bắt đầu từ [firstDay].
List<DateTime> monthGrid(DateTime month, {int firstDay = DateTime.monday}) {
  final start = weekStart(firstOfMonth(month), firstDay: firstDay);
  return [for (var i = 0; i < 42; i++) addDays(start, i)];
}

/// "2026-10-28" — dùng làm tham số đường dẫn.
String dateKey(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Đọc "yyyy-MM-dd"; sai định dạng hoặc ngày không tồn tại (31/2) thì trả `null`.
DateTime? parseDateKey(String? s) {
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(s ?? '');
  if (m == null) return null;
  final y = int.parse(m[1]!), mo = int.parse(m[2]!), d = int.parse(m[3]!);
  final r = DateTime(y, mo, d);
  return r.year == y && r.month == mo && r.day == d ? r : null;
}

/// Số tuần ISO 8601 (1–53) của [d]: tuần tính theo ngày Thứ Năm của tuần Thứ Hai–Chủ Nhật chứa [d],
/// nên 29/12 có thể thuộc tuần 1 của năm sau và 1/1 có thể thuộc tuần 52/53 của năm trước.
int isoWeekNumber(DateTime d) {
  final thursday = addDays(dayOf(d), DateTime.thursday - d.weekday);
  // Dùng UTC để hiệu hai ngày không bị lệch giờ mùa hè.
  final days = DateTime.utc(thursday.year, thursday.month, thursday.day).difference(DateTime.utc(thursday.year, 1, 1)).inDays;
  return days ~/ 7 + 1;
}

/// Khoảng ngày của mọi bộ chọn ngày. Rộng hơn khoảng nhập được từ tệp (1970 đến 2200), nếu không mở bộ chọn với mục cũ sẽ lỗi.
final pickerFirstDate = DateTime(1969), pickerLastDate = DateTime(2201);

/// Số ngày lịch từ [a] tới [b] (âm nếu [b] trước [a]); không lệch vì đổi giờ mùa hè.
int daysBetween(DateTime a, DateTime b) => DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
