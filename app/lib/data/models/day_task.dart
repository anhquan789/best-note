import '../../core/utils/zoned_time.dart';

/// Việc có hạn trên lịch ngày, hai dạng (như `CalendarEvent`):
/// - Chỉ có ngày hạn ([DayTask.dated]): ngày thuần `DateTime.utc(y, m, d)` ([dueDate]), không giờ và không múi giờ; mọi người thấy cùng một ngày.
/// - Có giờ ([DayTask.timed]): thời điểm UTC [dueUtc] kèm múi giờ IANA [tz] nơi đặt giờ; hiển thị theo múi giờ của người xem
///   (nhóm Việt–Nhật: "15:00 Việt Nam" là 17:00 ở Nhật).
class DayTask {
  const DayTask._({required this.id, required this.title, required this.done, required this.revision, this.dueDate, this.dueUtc, this.tz, this.assigneeId = '', this.noteId = '', this.blockId = '', this.remindMinutes});

  factory DayTask.dated({required String id, required String title, required DateTime dueDate, bool done = false, int revision = 0, String assigneeId = '', String noteId = '', String blockId = '', int? remindMinutes}) =>
      DayTask._(id: id, title: title, done: done, revision: revision, dueDate: DateTime.utc(dueDate.year, dueDate.month, dueDate.day), assigneeId: assigneeId, noteId: noteId, blockId: blockId, remindMinutes: remindMinutes);

  factory DayTask.timed({required String id, required String title, required DateTime dueUtc, required String tz, bool done = false, int revision = 0, String assigneeId = '', String noteId = '', String blockId = '', int? remindMinutes}) =>
      DayTask._(id: id, title: title, done: done, revision: revision, dueUtc: dueUtc.toUtc(), tz: tz, assigneeId: assigneeId, noteId: noteId, blockId: blockId, remindMinutes: remindMinutes);

  final String id, title;
  final bool done;

  /// Người được giao (mã thành viên; rỗng = chưa giao) và liên kết tới khối việc trong ghi chú (rỗng = việc tự do).
  final String assigneeId, noteId, blockId;

  /// Số phiên bản do máy chủ/kho cục bộ cấp; ghi với revision cũ là xung đột (xem `TaskException.conflict`).
  final int revision;
  /// Nhắc trước hạn bao nhiêu phút (0 = đúng hạn); null = không nhắc.
  final int? remindMinutes;
  final DateTime? dueDate, dueUtc;
  final String? tz;

  bool get hasTime => dueUtc != null;

  /// Ngày hạn trên lịch của người xem [viewerTz] (năm/tháng/ngày cục bộ). Việc chỉ có ngày thì không phụ thuộc múi giờ.
  DateTime dayIn(String viewerTz) {
    if (!hasTime) return DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    final w = wallTime(dueUtc!, viewerTz);
    return DateTime(w.year, w.month, w.day);
  }

  /// Giờ hạn (phút từ 00:00) theo đồng hồ của người xem; null nếu việc chỉ có ngày.
  int? minutesIn(String viewerTz) {
    if (!hasTime) return null;
    final w = wallTime(dueUtc!, viewerTz);
    return w.hour * 60 + w.minute;
  }

  DayTask copyWith({String? title, bool? done, int? revision, String? assigneeId, String? noteId, String? blockId, int? remindMinutes, bool clearRemind = false}) => hasTime
      ? DayTask.timed(id: id, title: title ?? this.title, dueUtc: dueUtc!, tz: tz!, done: done ?? this.done, revision: revision ?? this.revision, assigneeId: assigneeId ?? this.assigneeId, noteId: noteId ?? this.noteId, blockId: blockId ?? this.blockId, remindMinutes: clearRemind ? null : (remindMinutes ?? this.remindMinutes))
      : DayTask.dated(id: id, title: title ?? this.title, dueDate: dueDate!, done: done ?? this.done, revision: revision ?? this.revision, assigneeId: assigneeId ?? this.assigneeId, noteId: noteId ?? this.noteId, blockId: blockId ?? this.blockId, remindMinutes: clearRemind ? null : (remindMinutes ?? this.remindMinutes));

  /// Đặt giờ [minutes] (đồng hồ của người xem [viewerTz]) trên ngày hạn hiện tại của người xem; việc thành dạng có giờ với tz = [viewerTz].
  DayTask withTime(int minutes, String viewerTz) {
    final d = dayIn(viewerTz);
    return DayTask.timed(id: id, title: title, dueUtc: utcFromWall(DateTime(d.year, d.month, d.day, minutes ~/ 60, minutes % 60), viewerTz), tz: viewerTz, done: done, revision: revision, assigneeId: assigneeId, noteId: noteId, blockId: blockId, remindMinutes: remindMinutes);
  }

  /// Bỏ giờ: giữ ngày hạn theo lịch của người xem, thành dạng chỉ có ngày.
  DayTask withoutTime(String viewerTz) => hasTime ? DayTask.dated(id: id, title: title, dueDate: dayIn(viewerTz), done: done, revision: revision, assigneeId: assigneeId, noteId: noteId, blockId: blockId, remindMinutes: remindMinutes) : this;
}

/// Việc đã tải về máy trong khoảng [from, to] (cùng khoảng với lịch, ±2 tháng quanh hôm nay) cộng việc vừa tạo trong phiên.
class TasksData {
  const TasksData({required this.tasks, required this.from, required this.to});
  final List<DayTask> tasks;
  final DateTime from, to;

  TasksData copyWith({List<DayTask>? tasks}) => TasksData(tasks: tasks ?? this.tasks, from: from, to: to);

  DayTask? byId(String id) {
    for (final t in tasks) {
      if (t.id == id) return t;
    }
    return null;
  }
}

/// Chỉ mục việc theo ngày của người xem (dựng một lần cho cả khoảng đã tải, như `EventIndex`): tra một ngày là O(1) thay vì lọc cả danh sách mỗi lần dựng.
class TaskIndex {
  TaskIndex._(this._byDay, this._open);

  final Map<int, List<DayTask>> _byDay;
  final List<(int, DayTask)> _open; // việc chưa xong, tăng dần theo ngày

  static int _key(DateTime d) => DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

  factory TaskIndex.build(TasksData data, String tz) {
    final by = <int, List<DayTask>>{};
    final open = <(int, DayTask)>[];
    for (final t in data.tasks) {
      final k = _key(t.dayIn(tz));
      (by[k] ??= []).add(t);
      if (!t.done) open.add((k, t));
    }
    open.sort((a, b) => a.$1.compareTo(b.$1));
    return TaskIndex._(by, open);
  }

  /// Việc đến hạn ngày [day] (theo lịch của người xem), thứ tự như trong dữ liệu.
  List<DayTask> on(DateTime day) => _byDay[_key(day)] ?? const [];

  /// Việc chưa xong có ngày hạn trước [day], cũ nhất trước, tối đa [limit] việc; [total] (nếu cần) nhận tổng số.
  List<DayTask> overdueBefore(DateTime day, {int limit = 20}) {
    final k = _key(day);
    final out = <DayTask>[];
    for (final (key, t) in _open) {
      if (key >= k || out.length >= limit) break;
      out.add(t);
    }
    return out;
  }

  /// Tổng số việc chưa xong có hạn trước [day].
  int overdueCount(DateTime day) {
    final k = _key(day);
    var n = 0;
    for (final (key, _) in _open) {
      if (key >= k) break;
      n++;
    }
    return n;
  }
}
