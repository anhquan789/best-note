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
List<MeetingTask> meetingTasks({required List<DayTask> tasks, required Map<String, MeetingSource> sourceByNote, required String tz, required DateTime today}) => const [];

/// [assigneeId] null = mọi người. Việc đã xong chỉ hiện khi [showDone].
List<MeetingTask> filterMeetingTasks(List<MeetingTask> all, {String? assigneeId, bool showDone = false}) => const [];

/// Tiến độ (đã xong/tổng) của các việc thuộc [assigneeId] (null = mọi người), KHÔNG phụ thuộc việc có đang hiện hay không.
MeetingTaskProgress meetingTaskProgress(List<MeetingTask> all, {String? assigneeId}) => const MeetingTaskProgress(done: 0, total: 0);

List<MeetingTaskGroup> groupMeetingTasks(List<MeetingTask> visible, MeetingTaskGrouping grouping) => const [];
