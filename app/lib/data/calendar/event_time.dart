import '../../core/utils/text_fold.dart';
import '../../core/utils/rrule.dart';
import '../../core/utils/zoned_time.dart';
import '../models/calendar_event.dart';

enum WallKind { normal, gap, ambiguous }

/// Kết quả đổi giờ đồng hồ tường sang thời điểm UTC (xem [resolveWall]).
class WallResolution {
  const WallResolution(this.utc, this.kind, this.wall);
  final DateTime utc;
  final WallKind kind;

  /// Giờ tường thật của [utc] (khác giờ nhập khi rơi vào khoảng nhảy).
  final DateTime wall;
}

bool _sameWall(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day && a.hour == b.hour && a.minute == b.minute && a.second == b.second;

/// Đổi giờ tường [wall] tại múi giờ IANA [tz] sang UTC, báo rõ trường hợp giờ mùa hè:
/// - [WallKind.gap]: giờ không tồn tại (đồng hồ nhảy tới) → đẩy tới sau khoảng nhảy; [WallResolution.wall] là giờ thật.
/// - [WallKind.ambiguous]: giờ xảy ra hai lần (đồng hồ lùi) → chọn lần ĐẦU (sớm hơn).
WallResolution resolveWall(DateTime wall, String tz) {
  final utc = utcFromWall(wall, tz);
  final back = wallTime(utc, tz);
  if (!_sameWall(back, wall)) return WallResolution(utc, WallKind.gap, back);
  final matches = <DateTime>[utc];
  for (final m in const [-60, -30, 30, 60]) {
    final u = utc.add(Duration(minutes: m));
    if (_sameWall(wallTime(u, tz), wall)) matches.add(u);
  }
  if (matches.length > 1) {
    matches.sort();
    return WallResolution(matches.first, WallKind.ambiguous, wall);
  }
  return WallResolution(utc, WallKind.normal, wall);
}

class TimeZoneChange {
  const TimeZoneChange(this.event, this.occurrencesMoved);
  final CalendarEvent event;

  /// Sự kiện lặp: các lần xảy ra sau khi đổi không còn trùng thời điểm với trước khi đổi (giờ mùa hè khác nhau, luật theo ngày tháng).
  final bool occurrencesMoved;
}

const _codes = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];

DateTime _plainDay(DateTime d) => DateTime.utc(d.year, d.month, d.day);

/// Dời các thứ trong BYDAY của luật hằng tuần đi [delta] ngày; giữ nguyên nếu không dời được (có thứ tự trong tháng) hoặc không có BYDAY.
String _shiftByDay(String rule, int delta) {
  final parts = rule.trim().split(';');
  final i = parts.indexWhere((p) => p.toUpperCase().startsWith('BYDAY='));
  if (i < 0) return rule;
  final tokens = parts[i].substring(6).split(',');
  final shifted = <int>[];
  for (final t in tokens) {
    final k = _codes.indexOf(t.toUpperCase());
    if (k < 0) return rule; // có ordinal hoặc lạ
    shifted.add((((k + delta) % 7) + 7) % 7);
  }
  shifted.sort();
  parts[i] = 'BYDAY=${shifted.map((k) => _codes[k]).join(',')}';
  return RRule.parse(parts.join(';')).toRfc();
}

List<DateTime>? _expand(CalendarEvent e) {
  try {
    return expandTimed(RRule.parse(e.rrule!), startUtc: e.startUtc!, tz: e.tz!, fromUtc: e.startUtc!, toUtc: e.startUtc!.add(const Duration(days: 400)), exdates: e.exdates);
  } on FormatException {
    return null;
  }
}

/// Đổi múi giờ của sự kiện sang [newTz] GIỮ NGUYÊN thời điểm (UTC). Sự kiện cả ngày không có múi giờ nên không đổi.
/// Sự kiện lặp lặp theo giờ tường của múi giờ: nếu ngày của lần đầu lệch đi khi sang múi giờ mới thì BYDAY của luật hằng tuần được dời theo;
/// [TimeZoneChange.occurrencesMoved] cho biết các lần sau vẫn bị dời (giờ mùa hè khác nhau, luật theo ngày tháng…) để giao diện cảnh báo.
TimeZoneChange changeEventTimeZone(CalendarEvent e, String newTz) {
  if (e.allDay || e.tz == newTz) return TimeZoneChange(e, false);
  var rule = e.rrule;
  if (e.isRecurring) {
    final delta = _plainDay(wallTime(e.startUtc!, newTz)).difference(_plainDay(wallTime(e.startUtc!, e.tz!))).inDays;
    if (delta != 0) {
      try {
        if (RRule.parse(rule!).freq == RFreq.weekly) rule = _shiftByDay(rule, delta);
      } on FormatException {
        // luật hỏng: giữ nguyên
      }
    }
  }
  final changed = CalendarEvent.timed(id: e.id, title: e.title, startUtc: e.startUtc!, endUtc: e.endUtc!, tz: newTz, colorIndex: e.colorIndex, noteId: e.noteId, revision: e.revision, rrule: rule, exdates: e.exdates, location: e.location, attendees: e.attendees, reminders: e.reminders);
  var moved = false;
  if (e.isRecurring) {
    final before = _expand(e), after = _expand(changed);
    if (before != null && after != null) {
      moved = before.length != after.length || [for (var i = 0; i < before.length; i++) !before[i].isAtSameMomentAs(after[i])].any((x) => x);
    }
  }
  return TimeZoneChange(changed, moved);
}

class TimeZoneInfo {
  const TimeZoneInfo(this.id, this.vi, this.en, this.ja, this.abbr);
  final String id, vi, en, ja, abbr;
}

/// Mười múi giờ của prototype (`CAL.zones`), mã IANA.
const List<TimeZoneInfo> kTimeZones = [
  TimeZoneInfo('Asia/Ho_Chi_Minh', 'Hà Nội', 'Hanoi', 'ハノイ', 'ICT'),
  TimeZoneInfo('Asia/Tokyo', 'Tokyo', 'Tokyo', '東京', 'JST'),
  TimeZoneInfo('Asia/Seoul', 'Seoul', 'Seoul', 'ソウル', 'KST'),
  TimeZoneInfo('Asia/Bangkok', 'Bangkok', 'Bangkok', 'バンコク', 'ICT'),
  TimeZoneInfo('Asia/Singapore', 'Singapore', 'Singapore', 'シンガポール', 'SGT'),
  TimeZoneInfo('Australia/Sydney', 'Sydney', 'Sydney', 'シドニー', 'AEDT'),
  TimeZoneInfo('Europe/Paris', 'Paris', 'Paris', 'パリ', 'CET'),
  TimeZoneInfo('Europe/London', 'London', 'London', 'ロンドン', 'GMT'),
  TimeZoneInfo('America/New_York', 'New York', 'New York', 'ニューヨーク', 'EDT'),
  TimeZoneInfo('America/Los_Angeles', 'Los Angeles', 'Los Angeles', 'ロサンゼルス', 'PDT'),
];

/// Tìm múi giờ theo tên (vi/en không dấu, hoa thường), tiếng Nhật hoặc viết tắt; rỗng = tất cả theo thứ tự gốc.
List<TimeZoneInfo> searchTimeZones(String query) {
  final q = query.trim();
  if (q.isEmpty) return kTimeZones;
  final nq = foldText(q).text;
  return [
    for (final z in kTimeZones)
      if (foldText('${z.vi} ${z.en} ${z.abbr}').text.contains(nq) || z.ja.contains(q)) z,
  ];
}

int offsetMinutes(String tz, DateTime atUtc) => zoneOffsetMinutes(tz, atUtc);

/// "UTC+7", "UTC−4", "UTC+5:30".
String utcOffsetLabel(String tz, DateTime atUtc) {
  final m = offsetMinutes(tz, atUtc), a = m.abs();
  final mm = a % 60;
  return 'UTC${m < 0 ? '−' : '+'}${a ~/ 60}${mm == 0 ? '' : ':${mm.toString().padLeft(2, '0')}'}';
}

/// Múi giờ có đổi giờ mùa hè trong năm [year] (độ lệch tháng 1 khác tháng 7).
bool observesDst(String tz, int year) => offsetMinutes(tz, DateTime.utc(year, 1, 1)) != offsetMinutes(tz, DateTime.utc(year, 7, 1));
