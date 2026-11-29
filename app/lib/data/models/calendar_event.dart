/// Sự kiện lịch. [end] là thời điểm kết thúc (loại trừ với sự kiện cả ngày nhiều ngày thì tính theo ngày).
class CalendarEvent {
  const CalendarEvent({required this.id, required this.title, required this.start, required this.end, this.allDay = false, this.colorIndex = 0, this.noteId = ''});
  final String id, title, noteId;
  final DateTime start, end;
  final bool allDay;
  final int colorIndex;

  /// Sự kiện có rơi vào ngày [day] không (kể cả sự kiện kéo dài nhiều ngày).
  bool occursOn(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    final s = DateTime(start.year, start.month, start.day);
    // Kết thúc đúng 00:00 là mốc loại trừ (sự kiện cả ngày dùng end = 00:00 ngày kế): chỉ tính tới ngày hôm trước.
    final endsAtMidnight = end.isAfter(start) && end.hour == 0 && end.minute == 0 && end.second == 0;
    final last = endsAtMidnight ? DateTime(end.year, end.month, end.day - 1) : DateTime(end.year, end.month, end.day);
    return !d.isBefore(s) && !d.isAfter(last.isBefore(s) ? s : last);
  }
}

/// Dữ liệu đã tải về máy: sự kiện trong khoảng [from, to] (ngoài khoảng đó cần mạng, giống prototype ±2 tháng).
class CalendarData {
  const CalendarData({required this.events, required this.from, required this.to});
  final List<CalendarEvent> events;
  final DateTime from, to;

  bool loaded(DateTime day) => !DateTime(day.year, day.month, day.day).isBefore(from) && !DateTime(day.year, day.month, day.day).isAfter(to);

  List<CalendarEvent> on(DateTime day) {
    final list = events.where((e) => e.occursOn(day)).toList()
      ..sort((a, b) {
        if (a.allDay != b.allDay) return a.allDay ? -1 : 1;
        return a.start.compareTo(b.start);
      });
    return list;
  }
}
