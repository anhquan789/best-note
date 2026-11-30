import '../../data/models/calendar_event.dart';

/// Một sự kiện có giờ đã xếp vào lưới giờ của một ngày.
class DaySlot {
  const DaySlot({required this.event, required this.startMin, required this.endMin, required this.column, required this.columns});
  final CalendarEvent event;

  /// Phút tính từ 00:00 của ngày đang xem; đã cắt trong [0, 1440] (sự kiện qua nửa đêm chỉ lấy phần thuộc ngày này).
  final int startMin, endMin;

  /// Cột (0-based) và số cột của nhóm sự kiện chồng nhau chứa nó.
  final int column, columns;
}

int _minutesSince(DateTime wall, DateTime day) => DateTime.utc(wall.year, wall.month, wall.day, wall.hour, wall.minute).difference(DateTime.utc(day.year, day.month, day.day)).inMinutes;

/// Xếp các sự kiện có giờ của [day] (theo múi giờ người xem [tz]) vào cột: sự kiện chồng nhau chia đều chiều rộng.
/// [minMinutes] là độ dài tối thiểu dùng để xét chồng và để vẽ, giúp sự kiện rất ngắn vẫn chạm được.
List<DaySlot> layoutDay(List<CalendarEvent> events, DateTime day, {required String tz, int minMinutes = 30}) {
  final items = <({CalendarEvent e, int s, int en})>[];
  for (final e in events) {
    if (e.allDay) continue;
    final s = _minutesSince(e.startIn(tz), day).clamp(0, 1440);
    var en = _minutesSince(e.endIn(tz), day).clamp(0, 1440);
    if (en < s + minMinutes) en = (s + minMinutes).clamp(0, 1440);
    final start = en - s < minMinutes ? (en - minMinutes).clamp(0, 1440) : s;
    items.add((e: e, s: start, en: en));
  }
  items.sort((a, b) => a.s != b.s ? a.s.compareTo(b.s) : b.en.compareTo(a.en));

  final out = <DaySlot>[];
  var i = 0;
  while (i < items.length) {
    // Nhóm: chuỗi sự kiện nối tiếp nhau bằng chồng lấn.
    var groupEnd = items[i].en;
    var j = i + 1;
    while (j < items.length && items[j].s < groupEnd) {
      if (items[j].en > groupEnd) groupEnd = items[j].en;
      j++;
    }
    final colEnds = <int>[];
    final cols = <int>[];
    for (var k = i; k < j; k++) {
      var c = colEnds.indexWhere((end) => end <= items[k].s);
      if (c == -1) {
        colEnds.add(items[k].en);
        c = colEnds.length - 1;
      } else {
        colEnds[c] = items[k].en;
      }
      cols.add(c);
    }
    for (var k = i; k < j; k++) {
      out.add(DaySlot(event: items[k].e, startMin: items[k].s, endMin: items[k].en, column: cols[k - i], columns: colEnds.length));
    }
    i = j;
  }
  return out;
}
