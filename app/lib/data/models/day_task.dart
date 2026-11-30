import '../../core/utils/zoned_time.dart';

/// Việc có hạn trên lịch ngày, hai dạng (như `CalendarEvent`):
/// - Chỉ có ngày hạn ([DayTask.dated]): ngày thuần `DateTime.utc(y, m, d)` ([dueDate]), không giờ và không múi giờ; mọi người thấy cùng một ngày.
/// - Có giờ ([DayTask.timed]): thời điểm UTC [dueUtc] kèm múi giờ IANA [tz] nơi đặt giờ; hiển thị theo múi giờ của người xem
///   (nhóm Việt–Nhật: "15:00 Việt Nam" là 17:00 ở Nhật).
class DayTask {
  const DayTask._({required this.id, required this.title, required this.done, required this.revision, this.dueDate, this.dueUtc, this.tz});

  factory DayTask.dated({required String id, required String title, required DateTime dueDate, bool done = false, int revision = 0}) =>
      DayTask._(id: id, title: title, done: done, revision: revision, dueDate: DateTime.utc(dueDate.year, dueDate.month, dueDate.day));

  factory DayTask.timed({required String id, required String title, required DateTime dueUtc, required String tz, bool done = false, int revision = 0}) =>
      DayTask._(id: id, title: title, done: done, revision: revision, dueUtc: dueUtc.toUtc(), tz: tz);

  final String id, title;
  final bool done;

  /// Số phiên bản do máy chủ/kho cục bộ cấp; ghi với revision cũ là xung đột (xem `TaskException.conflict`).
  final int revision;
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

  DayTask copyWith({String? title, bool? done, int? revision}) => hasTime
      ? DayTask.timed(id: id, title: title ?? this.title, dueUtc: dueUtc!, tz: tz!, done: done ?? this.done, revision: revision ?? this.revision)
      : DayTask.dated(id: id, title: title ?? this.title, dueDate: dueDate!, done: done ?? this.done, revision: revision ?? this.revision);

  /// Đặt giờ [minutes] (đồng hồ của người xem [viewerTz]) trên ngày hạn hiện tại của người xem; việc thành dạng có giờ với tz = [viewerTz].
  DayTask withTime(int minutes, String viewerTz) {
    final d = dayIn(viewerTz);
    return DayTask.timed(id: id, title: title, dueUtc: utcFromWall(DateTime(d.year, d.month, d.day, minutes ~/ 60, minutes % 60), viewerTz), tz: viewerTz, done: done, revision: revision);
  }

  /// Bỏ giờ: giữ ngày hạn theo lịch của người xem, thành dạng chỉ có ngày.
  DayTask withoutTime(String viewerTz) => hasTime ? DayTask.dated(id: id, title: title, dueDate: dayIn(viewerTz), done: done, revision: revision) : this;
}
