import '../models/calendar_event.dart';
import 'reminder.dart';

/// Tối đa số phút nhắc trước (4 tuần) và số lời nhắc mỗi sự kiện.
const maxReminderMinutes = 40320;
const maxRemindersPerEvent = 5;

/// Chuẩn hóa danh sách "nhắc trước N phút": âm → 0, kẹp tối đa [maxReminderMinutes], bỏ trùng, sắp tăng dần, giữ [maxRemindersPerEvent] lần gần giờ bắt đầu nhất.
List<int> normalizeReminders(List<int> minutes) => throw UnimplementedError();

/// "Khi bắt đầu", "10 phút", "2 giờ", "1 ngày", "2 tuần"; số không tròn đơn vị lớn thì giữ phút ("90 phút").
String reminderLabel(int minutes) => throw UnimplementedError();

/// Kế hoạch nhắc cho nhiều sự kiện theo danh sách lời nhắc RIÊNG của từng sự kiện (`CalendarEvent.reminders`): sắp theo giờ nhắc (hòa thì theo id), chỉ [limit] lần gần nhất.
List<Reminder> planEventReminders(List<CalendarEvent> events, {required DateTime now, required String viewerTz, int limit = 60, int horizonDays = 60}) => throw UnimplementedError();
