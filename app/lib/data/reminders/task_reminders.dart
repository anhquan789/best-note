// Nhắc việc có hạn trong checklist (SCR-NOTE-CHECKDUE, Gói WP-04). Logic thuần, dùng chung bộ lập lịch với nhắc sự kiện.
import '../models/day_task.dart';
import 'reminder.dart';

/// Các mức nhắc chọn được (phút trước hạn): đúng giờ, 15 phút, 1 giờ.
const taskRemindOptions = [0, 15, 60];

/// Mức nhắc hợp lệ hoặc null (không nhắc): giá trị ngoài [taskRemindOptions] bị bỏ.
int? normalizeTaskRemind(int? minutes) => -1;

/// Trạng thái hạn của một việc để tô chip: [none] chưa có việc/hạn, [done] đã xong, [overdue] quá hạn, [today] hạn hôm nay, [upcoming] còn sau.
enum TaskDueState { none, done, overdue, today, upcoming }

/// Trạng thái hạn của [task] so với ngày [today] (năm/tháng/ngày của người xem [viewerTz]); việc có giờ đã qua giờ hạn hôm nay vẫn tính "hôm nay" cho đến hết ngày.
TaskDueState taskDueState(DayTask? task, {required DateTime today, required String viewerTz}) => TaskDueState.none;

/// Giờ nhắc của việc [t] hoặc null: cần có mức nhắc, chưa xong. Việc chỉ có ngày nhắc theo giờ cả ngày của sự kiện cộng mức nhắc.
Reminder? taskReminder(DayTask t, {required String viewerTz}) => null;

/// Kế hoạch nhắc cho các việc: chỉ nhắc TƯƠNG LAI nghiêm ngặt và trong [horizonDays] ngày, sắp theo giờ nhắc (hòa thì theo id), giữ [limit] lần gần nhất.
List<Reminder> planTaskReminders(List<DayTask> tasks, {required DateTime now, required String viewerTz, int limit = 60, int horizonDays = 60}) => const [];
