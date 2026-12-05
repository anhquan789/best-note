// Bấm giờ chương trình họp (SCR-EVN-MEETING). Logic thuần: thời gian đến từ tham số `now`, không dùng Timer.
class AgendaItem {
  const AgendaItem({required this.id, required this.title, required this.planned});
  final String id, title;
  final Duration planned;
}

enum TimerStatus { idle, running, paused, finished }

class MeetingTimer {
  const MeetingTimer._(this.items, this.index, this.status, this.spent, this.runningSince);
  final List<AgendaItem> items;
  final int index;
  final TimerStatus status;
  final List<Duration> spent;
  final DateTime? runningSince;

  factory MeetingTimer.start(List<AgendaItem> items, DateTime now) => throw UnimplementedError();
  MeetingTimer pause(DateTime now) => throw UnimplementedError();
  MeetingTimer resume(DateTime now) => throw UnimplementedError();
  MeetingTimer next(DateTime now) => throw UnimplementedError();
  MeetingTimer finish(DateTime now) => throw UnimplementedError();
  Duration elapsedOf(int i, DateTime now) => throw UnimplementedError();
  Duration totalElapsed(DateTime now) => throw UnimplementedError();
  Duration overrun(int i, DateTime now) => throw UnimplementedError();
  Duration remaining(int i, DateTime now) => throw UnimplementedError();
}
