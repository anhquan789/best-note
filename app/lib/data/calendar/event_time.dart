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

WallResolution resolveWall(DateTime wall, String tz) => throw UnimplementedError();

class TimeZoneChange {
  const TimeZoneChange(this.event, this.occurrencesMoved);
  final CalendarEvent event;

  /// Sự kiện lặp: các lần xảy ra sau khi đổi không còn trùng thời điểm với trước khi đổi (giờ mùa hè khác nhau, luật theo ngày tháng).
  final bool occurrencesMoved;
}

TimeZoneChange changeEventTimeZone(CalendarEvent e, String newTz) => throw UnimplementedError();

class TimeZoneInfo {
  const TimeZoneInfo(this.id, this.vi, this.en, this.ja, this.abbr);
  final String id, vi, en, ja, abbr;
}

const List<TimeZoneInfo> kTimeZones = [];

List<TimeZoneInfo> searchTimeZones(String query) => throw UnimplementedError();

int offsetMinutes(String tz, DateTime atUtc) => throw UnimplementedError();

String utcOffsetLabel(String tz, DateTime atUtc) => throw UnimplementedError();

bool observesDst(String tz, int year) => throw UnimplementedError();
