// Nhắc việc có hạn trong checklist (SCR-NOTE-CHECKDUE, Gói WP-04). Logic thuần, dùng chung bộ lập lịch với nhắc sự kiện.
import 'dart:math';

import '../../core/utils/zoned_time.dart';
import '../models/day_task.dart';
import 'reminder.dart';

/// Các mức nhắc chọn được (phút trước hạn): đúng giờ, 15 phút, 1 giờ.
const taskRemindOptions = [0, 15, 60];

/// Mức nhắc hợp lệ hoặc null (không nhắc): giá trị ngoài [taskRemindOptions] bị bỏ.
int? normalizeTaskRemind(int? minutes) => minutes != null && taskRemindOptions.contains(minutes) ? minutes : null;

/// Trạng thái hạn của một việc để tô chip: [none] chưa có việc/hạn, [done] đã xong, [overdue] quá hạn, [today] hạn hôm nay, [upcoming] còn sau.
enum TaskDueState { none, done, overdue, today, upcoming }

/// Trạng thái hạn của [task] so với ngày [today] (năm/tháng/ngày của người xem [viewerTz]); việc có giờ đã qua giờ hạn hôm nay vẫn tính "hôm nay" cho đến hết ngày.
TaskDueState taskDueState(DayTask? task, {required DateTime today, required String viewerTz}) {
  if (task == null) return TaskDueState.none;
  if (task.done) return TaskDueState.done;
  final day = task.dayIn(viewerTz);
  final t = DateTime(today.year, today.month, today.day);
  if (day.isBefore(t)) return TaskDueState.overdue;
  return day == t ? TaskDueState.today : TaskDueState.upcoming;
}

/// Giờ nhắc của việc [t] hoặc null: cần có mức nhắc, chưa xong. Việc chỉ có ngày nhắc theo giờ cả ngày của sự kiện cộng mức nhắc.
Reminder? taskReminder(DayTask t, {required String viewerTz}) {
  final mins = normalizeTaskRemind(t.remindMinutes);
  if (mins == null || t.done) return null;
  final DateTime due;
  if (t.hasTime) {
    due = t.dueUtc!;
  } else {
    final d = t.dueDate!;
    due = utcFromWall(DateTime(d.year, d.month, d.day, allDayReminderHour), viewerTz);
  }
  return Reminder(eventId: 'task:${t.id}', title: t.title, occurrenceStartUtc: due, fireAtUtc: due.subtract(Duration(minutes: mins)), minutesBefore: mins);
}

/// Kế hoạch nhắc cho các việc: chỉ nhắc TƯƠNG LAI nghiêm ngặt và trong [horizonDays] ngày, sắp theo giờ nhắc (hòa thì theo id), giữ [limit] lần gần nhất.
List<Reminder> planTaskReminders(List<DayTask> tasks, {required DateTime now, required String viewerTz, int limit = 60, int horizonDays = 60}) {
  final horizon = now.add(Duration(days: horizonDays));
  final all = <Reminder>[];
  for (final t in tasks) {
    final r = taskReminder(t, viewerTz: viewerTz);
    if (r != null && r.fireAtUtc.isAfter(now) && !r.fireAtUtc.isAfter(horizon)) all.add(r);
  }
  all.sort((a, b) {
    final c = a.fireAtUtc.compareTo(b.fireAtUtc);
    return c != 0 ? c : a.id.compareTo(b.id);
  });
  return all.take(min(limit, all.length)).toList();
}
