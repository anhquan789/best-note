import 'zoned_time.dart';

const _weekdays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

/// Nhãn của "hôm qua" do [formatNoteTime] trả về (nơi hiển thị đổi sang ngôn ngữ đang chọn).
const noteTimeYesterday = 'Hôm qua';

String _two(int n) => n.toString().padLeft(2, '0');

/// Nhãn thời gian ngắn của ghi chú trong danh sách, tính theo giờ tường của múi giờ người xem [tz]:
/// cùng ngày → "HH:mm"; hôm qua → "Hôm qua"; 2–6 ngày trước → thứ ("T2".."T7","CN"); xa hơn → "dd/MM" (khác năm: "dd/MM/yyyy").
/// Thời điểm ở tương lai (đồng hồ lệch) không sập: cùng ngày hiện giờ, khác ngày hiện ngày/tháng.
String formatNoteTime(DateTime updatedAtUtc, DateTime nowUtc, String tz) {
  final at = wallTime(updatedAtUtc, tz), now = wallTime(nowUtc, tz);
  final days = DateTime.utc(now.year, now.month, now.day).difference(DateTime.utc(at.year, at.month, at.day)).inDays;
  if (days == 0) return '${_two(at.hour)}:${_two(at.minute)}';
  if (days == 1) return noteTimeYesterday;
  if (days >= 2 && days <= 6) return _weekdays[at.weekday - 1];
  final date = '${_two(at.day)}/${_two(at.month)}';
  return at.year == now.year ? date : '$date/${at.year}';
}
