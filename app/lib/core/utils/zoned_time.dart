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
  // Múi giờ máy này chưa có (bản app / dữ liệu mới hơn ghi) thì tính theo UTC thay vì ném: một sự kiện lạ không được làm đổ cả lịch
  // (Q328). Tên múi giờ trong bản ghi giữ nguyên; chỗ cần biết có hiểu được không thì hỏi [isKnownZone].
  return zone != 'UTC' && tz.timeZoneDatabase.locations.containsKey(zone) ? tz.getLocation(zone) : tz.UTC;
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

/// Phút lệch so với UTC của tên dạng "GMT+09:00", "UTC+9", "-0330"; null nếu [name] không phải dạng này.
int? parseOffsetZone(String name) {
  final m = RegExp(r'^(?:GMT|UTC)?([+-])(\d{1,2})(?::?(\d{2}))?$').firstMatch(name.trim());
  if (m == null) return null;
  final h = int.parse(m[2]!), min = int.parse(m[3] ?? '0');
  if (h > 14 || min > 59) return null;
  return (m[1] == '-' ? -1 : 1) * (h * 60 + min);
}

/// Múi giờ có thật cho các độ lệch lẻ giờ (phút → mã IANA); thử theo thứ tự, lấy mã đang lệch đúng như vậy.
const _partHourZones = {
  -570: ['Pacific/Marquesas'],
  -210: ['America/St_Johns'],
  -150: ['America/St_Johns'],
  210: ['Asia/Tehran'],
  270: ['Asia/Kabul'],
  330: ['Asia/Kolkata'],
  345: ['Asia/Kathmandu'],
  390: ['Asia/Yangon'],
  525: ['Australia/Eucla'],
  570: ['Australia/Darwin'],
  630: ['Australia/Adelaide', 'Australia/Lord_Howe'],
  765: ['Pacific/Chatham'],
  825: ['Pacific/Chatham'],
};

/// Mã IANA đang lệch đúng [offset] tại [utc], dùng khi máy không cho biết tên múi giờ; null nếu không có. Giờ chẵn dùng `Etc/GMT∓h` (dấu trong
/// mã ngược với độ lệch), không mượn tên một thành phố.
String? zoneForOffset(Duration offset, DateTime utc) {
  final m = offset.inMinutes;
  if (m == 0) return 'UTC';
  final candidates = m % 60 == 0 ? ['Etc/GMT${m > 0 ? '-' : '+'}${m.abs() ~/ 60}'] : _partHourZones[m] ?? const <String>[];
  return candidates.where((z) => isKnownZone(z) && zoneOffsetMinutes(z, utc) == m).firstOrNull;
}

/// Tên cho người đọc của mã `Etc/GMT∓h` ("UTC+9"); mã khác → null.
String? offsetZoneLabel(String id) {
  final m = RegExp(r'^Etc/GMT([+-])(\d{1,2})$').firstMatch(id);
  return m == null ? null : 'UTC${m[1] == '-' ? '+' : '−'}${m[2]}';
}
