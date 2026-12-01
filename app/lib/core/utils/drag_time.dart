import 'zoned_time.dart';

const _dayMinutes = 1440;
const _minDuration = 15;
const _tapThresholdPx = 8.0;

int _clamp(int v, int lo, int hi) => v < lo ? lo : (v > hi ? hi : v);

/// Làm tròn [m] phút về bội của [step] (mặc định 15; bước không hợp lệ dùng 15) và kẹp trong [0, 1440].
int snapMinutes(int m, {int step = 15}) {
  final s = step <= 0 ? 15 : step;
  return _clamp((m / s).round() * s, 0, _dayMinutes);
}

double _minutesPerPx(double hourHeight) => 60 / hourHeight;

/// Tọa độ dọc [dy] trên lưới (cao [hourHeight] điểm mỗi giờ) → phút trong ngày, làm tròn 15 phút, kẹp trong [0, 1440]. Chiều cao không hợp lệ trả 0.
int minutesFromDy(double dy, {required double hourHeight}) => hourHeight <= 0 ? 0 : snapMinutes((dy * _minutesPerPx(hourHeight)).round());

int _deltaMinutes(double dy, double hourHeight) => hourHeight <= 0 ? 0 : (dy * _minutesPerPx(hourHeight)).round();

/// Kéo cả sự kiện [start]..[end] (phút trong ngày) xuống [deltaDy] điểm: giữ nguyên độ dài (tối thiểu 15, tối đa một ngày), bám lưới 15 phút, không vượt đầu/cuối ngày.
(int, int) moveRange(int start, int end, {required double deltaDy, required double hourHeight}) {
  final dur = _clamp(end - start, _minDuration, _dayMinutes);
  final s = _clamp(snapMinutes(start + _deltaMinutes(deltaDy, hourHeight)), 0, _dayMinutes - dur);
  return (s, s + dur);
}

/// Kéo cạnh dưới: giữ đầu, cuối bám lưới, tối thiểu 15 phút, không quá 24:00.
(int, int) resizeEnd(int start, int end, {required double deltaDy, required double hourHeight}) {
  final e = _clamp(snapMinutes(end + _deltaMinutes(deltaDy, hourHeight)), start + _minDuration, _dayMinutes);
  return (start, e);
}

/// Kéo cạnh trên: giữ cuối, đầu bám lưới, còn tối thiểu 15 phút tới cạnh dưới, không trước 00:00.
(int, int) resizeStart(int start, int end, {required double deltaDy, required double hourHeight}) {
  final s = _clamp(snapMinutes(start + _deltaMinutes(deltaDy, hourHeight)), 0, end - _minDuration);
  return (s, end);
}

/// Kéo trên vùng trống để tạo sự kiện: đảo thứ tự nếu kéo ngược, bám lưới, tối thiểu 15 phút; chỉ chạm (kéo dưới 8 điểm) thì dài 60 phút
/// (kẹp ở cuối ngày thay vì tràn sang ngày sau).
(int, int) createRange({required double startDy, required double endDy, required double hourHeight}) {
  final a = minutesFromDy(startDy < endDy ? startDy : endDy, hourHeight: hourHeight);
  if ((endDy - startDy).abs() < _tapThresholdPx) return (a, _clamp(a + 60, a, _dayMinutes));
  var b = minutesFromDy(startDy < endDy ? endDy : startDy, hourHeight: hourHeight);
  if (b - a < _minDuration) b = a + _minDuration;
  return (a, _clamp(b, a, _dayMinutes));
}

DateTime _wall(DateTime day, int minutes) => DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60);

/// Giờ tường [wallMinutes] của ngày [day] có KHÔNG tồn tại ở múi giờ [tz] không (rơi vào khoảng nhảy khi sang giờ mùa hè).
bool isInGap(DateTime day, int wallMinutes, String tz) {
  final wall = _wall(day, wallMinutes);
  return !wallTime(utcFromWall(wall, tz), tz).isAtSameMomentAs(wall);
}

/// Đẩy giờ tường đang ở trong khoảng nhảy tới ngay sau khoảng nhảy (ví dụ New York 8/3/2026: 02:30 → 03:00); ngoài khoảng nhảy giữ nguyên.
int snapOutOfGap(DateTime day, int wallMinutes, String tz) {
  var m = wallMinutes;
  for (var i = 0; i < 16 && m < _dayMinutes && isInGap(day, m, tz); i++) {
    m += _minDuration;
  }
  return m;
}

/// Giờ tường (phút trong ngày) → thời điểm UTC ở múi giờ [tz]; giờ trong khoảng nhảy được đẩy qua, giờ mơ hồ khi lùi giờ trả về một thời điểm hợp lệ.
DateTime wallToUtc(DateTime day, int wallMinutes, String tz) => utcFromWall(_wall(day, wallMinutes), tz).toUtc();

/// Khoảng giờ tường → cặp thời điểm UTC (đầu và cuối đều được xử lý khoảng nhảy riêng).
(DateTime, DateTime) rangeToUtc(DateTime day, int startMinutes, int endMinutes, String tz) => (wallToUtc(day, startMinutes, tz), wallToUtc(day, endMinutes, tz));
