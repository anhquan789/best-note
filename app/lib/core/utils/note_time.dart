import 'zoned_time.dart';

/// Loại nhãn thời gian ngắn của ghi chú.
enum NoteTimeKind { none, clock, yesterday, weekday, date }

/// Thời điểm sửa gần nhất của ghi chú ở dạng có kiểu, không mang chữ ngôn ngữ nào: nơi hiển thị đổi sang chữ theo ngôn ngữ đang chọn
/// (`AppLocalizations.noteTimeText`). [text] là "HH:mm" (clock) hoặc "dd/MM[/yyyy]" (date); [weekday] theo `DateTime.weekday` (1 = thứ Hai).
class NoteTime {
  const NoteTime(this.kind, {this.text = '', this.weekday = 0});
  static const none = NoteTime(NoteTimeKind.none);
  final NoteTimeKind kind;
  final String text;
  final int weekday;

  @override
  bool operator ==(Object other) => other is NoteTime && other.kind == kind && other.text == text && other.weekday == weekday;

  @override
  int get hashCode => Object.hash(kind, text, weekday);

  @override
  String toString() => 'NoteTime($kind, $text, $weekday)';
}

String _two(int n) => n.toString().padLeft(2, '0');

/// Nhãn thời gian ngắn của ghi chú trong danh sách, tính theo giờ tường của múi giờ người xem [tz]:
/// cùng ngày → giờ "HH:mm"; hôm qua; 2–6 ngày trước → thứ trong tuần; xa hơn → "dd/MM" (khác năm: "dd/MM/yyyy").
/// Thời điểm ở tương lai (đồng hồ lệch) không sập: cùng ngày hiện giờ, khác ngày hiện ngày/tháng.
NoteTime noteTimeOf(DateTime updatedAtUtc, DateTime nowUtc, String tz) {
  final at = wallTime(updatedAtUtc, tz), now = wallTime(nowUtc, tz);
  final days = DateTime.utc(now.year, now.month, now.day).difference(DateTime.utc(at.year, at.month, at.day)).inDays;
  if (days == 0) return NoteTime(NoteTimeKind.clock, text: '${_two(at.hour)}:${_two(at.minute)}');
  if (days == 1) return const NoteTime(NoteTimeKind.yesterday);
  if (days >= 2 && days <= 6) return NoteTime(NoteTimeKind.weekday, weekday: at.weekday);
  final date = '${_two(at.day)}/${_two(at.month)}';
  return NoteTime(NoteTimeKind.date, text: at.year == now.year ? date : '$date/${at.year}');
}
