// Bản đầy đủ: máy còn trả mã cũ (Asia/Calcutta, Asia/Saigon...) mà bản rút gọn không có.
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

bool _ready = false;
void _ensure() {
  if (_ready) return;
  tzdata.initializeTimeZones();
  _ready = true;
}

tz.Location _loc(String zone) {
  _ensure();
  return zone == 'UTC' ? tz.UTC : tz.getLocation(zone);
}

/// Giờ trên đồng hồ tường (không mang múi giờ) tại múi giờ IANA [zone] của thời điểm [utc].
DateTime wallTime(DateTime utc, String zone) {
  _ensure();
  final z = tz.TZDateTime.from(utc, _loc(zone));
  return DateTime(z.year, z.month, z.day, z.hour, z.minute, z.second);
}

/// Thời điểm UTC ứng với giờ đồng hồ tường [wall] tại múi giờ IANA [zone]
/// (giờ rơi vào khoảng nhảy của giờ mùa hè được đẩy tới sau khoảng nhảy).
DateTime utcFromWall(DateTime wall, String zone) {
  _ensure();
  return tz.TZDateTime(_loc(zone), wall.year, wall.month, wall.day, wall.hour, wall.minute, wall.second).toUtc();
}

/// Độ lệch so với UTC (phút) của múi giờ IANA [zone] tại thời điểm [utc] (tính cả giờ mùa hè).
int zoneOffsetMinutes(String zone, DateTime utc) {
  _ensure();
  return tz.TZDateTime.from(utc, _loc(zone)).timeZoneOffset.inMinutes;
}

/// [zone] là mã IANA mà dữ liệu múi giờ biết.
bool isKnownZone(String zone) {
  _ensure();
  return zone == 'UTC' || tz.timeZoneDatabase.locations.containsKey(zone);
}
