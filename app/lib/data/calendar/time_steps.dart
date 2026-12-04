import 'event_time.dart';

/// Logic thuần của bảng chọn giờ bước 15 phút (SCR-CAL-TIME, Gói WP-08).
const timeStepMinutes = 15;

/// Một khoảng giờ trong ngày, tính bằng phút từ 00:00 (0..1440).
class DayRange {
  const DayRange(this.start, this.end);
  final int start, end;
  bool get valid => end > start;
  int get duration => end - start;
  @override
  bool operator ==(Object other) => other is DayRange && other.start == start && other.end == end;
  @override
  int get hashCode => Object.hash(start, end);
  @override
  String toString() => 'DayRange($start, $end)';
}

/// Làm tròn về bội gần nhất của [timeStepMinutes], kẹp trong 0..1425 (23:45).
int snapToStep(int minutes) => ((minutes / timeStepMinutes).round() * timeStepMinutes).clamp(0, 1440 - timeStepMinutes);

/// Đổi giờ bắt đầu: giữ nguyên độ dài (tối thiểu 15 phút), giờ kết thúc không quá 24:00.
DayRange retimeStart(DayRange r, int start) {
  final s = snapToStep(start);
  final len = r.duration < timeStepMinutes ? timeStepMinutes : r.duration;
  final e = s + len;
  return DayRange(s, e > 1440 ? 1440 : e);
}

/// Đổi giờ kết thúc: tối thiểu 00:15. Có thể không sau giờ bắt đầu (trạng thái không hợp lệ để giao diện báo).
DayRange retimeEnd(DayRange r, int end) {
  final e = snapToStep(end);
  return DayRange(r.start, e < timeStepMinutes ? timeStepMinutes : e);
}

/// Giờ (phút từ 00:00) thực sự dùng được của [minutes] trong [day] tại múi giờ [zone]:
/// khác [minutes] khi giờ đó rơi vào khoảng nhảy của giờ mùa hè (đồng hồ nhảy tới).
int effectiveWallMinutes(DateTime day, int minutes, String zone) {
  final wall = resolveWall(DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60), zone).wall;
  return wall.hour * 60 + wall.minute;
}
