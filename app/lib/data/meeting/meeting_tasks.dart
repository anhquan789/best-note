// Việc phát sinh từ cuộc họp (SCR-MEET-TODO, Gói WP-10). Logic thuần: gom theo cuộc họp hoặc theo hạn, lọc người nhận, tiến độ.
import '../models/day_task.dart';

/// Cuộc họp mà một ghi chú thuộc về (để hiện nguồn của việc).
class MeetingSource {
  const MeetingSource({required this.eventId, required this.title, required this.day, required this.noteId});
  final String eventId, title, noteId;

  /// Ngày họp trên lịch của người xem (00:00).
  final DateTime day;
}

enum MeetingTaskGrouping { byMeeting, byDue }

/// Nhóm theo hạn: [overdue] chưa xong và quá hạn; [today]; [week] 1..6 ngày tới; [later] xa hơn; [done] mọi việc đã xong.
enum MeetingDueBucket { overdue, today, week, later, done }

class MeetingTask {
  const MeetingTask({required this.task, required this.source, required this.dueDays});
  final DayTask task;
  final MeetingSource source;

  /// Hạn so với hôm nay theo ngày (âm = quá hạn).
  final int dueDays;

  bool get done => task.done;
}

class MeetingTaskGroup {
  const MeetingTaskGroup({this.source, this.bucket, required this.tasks});

  /// Theo cuộc họp: [source] có giá trị; theo hạn: [bucket] có giá trị.
  final MeetingSource? source;
  final MeetingDueBucket? bucket;
  final List<MeetingTask> tasks;
}

class MeetingTaskProgress {
  const MeetingTaskProgress({required this.done, required this.total});
  final int done, total;
  double get fraction => total == 0 ? 0 : done / total;
}

/// Các việc gắn với ghi chú họp ([sourceByNote] theo mã ghi chú); việc tự do hoặc của ghi chú không phải họp bị bỏ.
/// [tz] là múi giờ người xem, [today] là ngày hiện tại (00:00).
List<MeetingTask> meetingTasks({required List<DayTask> tasks, required Map<String, MeetingSource> sourceByNote, required String tz, required DateTime today}) {
  final base = DateTime.utc(today.year, today.month, today.day);
  return [
    for (final t in tasks)
      if (t.noteId.isNotEmpty && sourceByNote.containsKey(t.noteId))
        MeetingTask(task: t, source: sourceByNote[t.noteId]!, dueDays: _day(t.dayIn(tz)).difference(base).inDays),
  ];
}

DateTime _day(DateTime d) => DateTime.utc(d.year, d.month, d.day);

/// [assigneeId] null = mọi người. Việc đã xong chỉ hiện khi [showDone].
List<MeetingTask> filterMeetingTasks(List<MeetingTask> all, {String? assigneeId, bool showDone = false}) => [
      for (final t in all)
        if ((showDone || !t.done) && (assigneeId == null || t.task.assigneeId == assigneeId)) t,
    ];

/// Tiến độ (đã xong/tổng) của các việc thuộc [assigneeId] (null = mọi người), KHÔNG phụ thuộc việc có đang hiện hay không.
MeetingTaskProgress meetingTaskProgress(List<MeetingTask> all, {String? assigneeId}) {
  final mine = [for (final t in all) if (assigneeId == null || t.task.assigneeId == assigneeId) t];
  return MeetingTaskProgress(done: mine.where((t) => t.done).length, total: mine.length);
}

/// Theo cuộc họp: họp mới nhất trước (cùng ngày thì theo mã); trong nhóm việc chưa xong trước (hạn gần nhất trước), việc đã xong cuối.
/// Theo hạn: [MeetingDueBucket] theo thứ tự quá hạn, hôm nay, trong tuần, sau đó, đã xong; nhóm rỗng bị bỏ.
List<MeetingTaskGroup> groupMeetingTasks(List<MeetingTask> visible, MeetingTaskGrouping grouping) {
  int byDue(MeetingTask a, MeetingTask b) {
    final c = a.dueDays.compareTo(b.dueDays);
    return c != 0 ? c : a.task.title.compareTo(b.task.title);
  }

  if (grouping == MeetingTaskGrouping.byMeeting) {
    final by = <String, List<MeetingTask>>{};
    for (final t in visible) {
      (by[t.source.eventId] ??= []).add(t);
    }
    final groups = [
      for (final l in by.values)
        MeetingTaskGroup(source: l.first.source, tasks: [...l.where((t) => !t.done).toList()..sort(byDue), ...l.where((t) => t.done).toList()..sort(byDue)]),
    ]..sort((a, b) {
        final c = b.source!.day.compareTo(a.source!.day);
        return c != 0 ? c : a.source!.eventId.compareTo(b.source!.eventId);
      });
    return groups;
  }
  MeetingDueBucket bucketOf(MeetingTask t) {
    if (t.done) return MeetingDueBucket.done;
    if (t.dueDays < 0) return MeetingDueBucket.overdue;
    if (t.dueDays == 0) return MeetingDueBucket.today;
    return t.dueDays <= 6 ? MeetingDueBucket.week : MeetingDueBucket.later;
  }

  return [
    for (final b in MeetingDueBucket.values)
      if (visible.any((t) => bucketOf(t) == b)) MeetingTaskGroup(bucket: b, tasks: [for (final t in visible) if (bucketOf(t) == b) t]..sort(byDue)),
  ];
}
