import '../errors/err_code.dart';
// Bấm giờ chương trình họp (SCR-EVN-MEETING). Logic thuần: thời gian đến từ tham số `now`, không dùng Timer.
class AgendaItem {
  const AgendaItem({required this.id, required this.title, required this.planned});
  final String id, title;
  final Duration planned;
}

enum TimerStatus { idle, running, paused, finished }

Duration _since(DateTime? from, DateTime now) {
  if (from == null) return Duration.zero;
  final d = now.difference(from);
  return d.isNegative ? Duration.zero : d; // đồng hồ máy chỉnh lùi: không ra thời gian âm
}

class MeetingTimer {
  const MeetingTimer._(this.items, this.index, this.status, this.spent, this.runningSince);
  final List<AgendaItem> items;
  final int index;
  final TimerStatus status;

  /// Thời gian đã chốt của từng mục (không gồm đoạn đang chạy).
  final List<Duration> spent;
  final DateTime? runningSince;

  factory MeetingTimer.start(List<AgendaItem> items, DateTime now) {
    if (items.isEmpty) throw ArgumentError(ErrCode.agendaNeedsItem.msg);
    return MeetingTimer._(List.unmodifiable(items), 0, TimerStatus.running, List.filled(items.length, Duration.zero), now);
  }

  List<Duration> _folded(DateTime now) => [for (var i = 0; i < spent.length; i++) i == index && status == TimerStatus.running ? spent[i] + _since(runningSince, now) : spent[i]];

  MeetingTimer pause(DateTime now) => status == TimerStatus.running ? MeetingTimer._(items, index, TimerStatus.paused, _folded(now), null) : this;

  MeetingTimer resume(DateTime now) => status == TimerStatus.paused ? MeetingTimer._(items, index, TimerStatus.running, spent, now) : this;

  MeetingTimer next(DateTime now) {
    if (status == TimerStatus.finished) return this;
    final s = _folded(now);
    if (index >= items.length - 1) return MeetingTimer._(items, index, TimerStatus.finished, s, null);
    final running = status == TimerStatus.running;
    return MeetingTimer._(items, index + 1, status, s, running ? now : null);
  }

  MeetingTimer finish(DateTime now) => status == TimerStatus.finished ? this : MeetingTimer._(items, index, TimerStatus.finished, _folded(now), null);

  Duration elapsedOf(int i, DateTime now) => spent[i] + (i == index && status == TimerStatus.running ? _since(runningSince, now) : Duration.zero);

  Duration totalElapsed(DateTime now) => [for (var i = 0; i < items.length; i++) elapsedOf(i, now)].fold(Duration.zero, (a, b) => a + b);

  Duration overrun(int i, DateTime now) {
    final d = elapsedOf(i, now) - items[i].planned;
    return d.isNegative ? Duration.zero : d;
  }

  Duration remaining(int i, DateTime now) {
    final d = items[i].planned - elapsedOf(i, now);
    return d.isNegative ? Duration.zero : d;
  }
}
