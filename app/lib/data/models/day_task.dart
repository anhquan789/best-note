/// Việc có hạn hiện trên lịch ngày (SCR-DAY-CANVAS/DUE). [due] là NGÀY thuần theo lịch của người xem; [timeMinutes] là giờ trong ngày
/// (phút từ 00:00) nếu việc được đặt giờ, null nếu chỉ có ngày hạn.
class DayTask {
  const DayTask({required this.id, required this.title, required this.due, this.done = false, this.timeMinutes, this.revision = 0});

  final String id, title;
  final DateTime due;
  final bool done;
  final int? timeMinutes;

  /// Số phiên bản do máy chủ/kho cục bộ cấp; ghi với revision cũ là xung đột (xem `TaskException.conflict`).
  final int revision;

  /// Bản sao; [clearTime] đặt lại giờ về null (không thể diễn đạt bằng tham số null thường).
  DayTask copyWith({String? title, DateTime? due, bool? done, int? timeMinutes, bool clearTime = false, int? revision}) => DayTask(
        id: id,
        title: title ?? this.title,
        due: due ?? this.due,
        done: done ?? this.done,
        timeMinutes: clearTime ? null : (timeMinutes ?? this.timeMinutes),
        revision: revision ?? this.revision,
      );
}
