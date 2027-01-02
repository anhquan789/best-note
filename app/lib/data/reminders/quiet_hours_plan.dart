// Lời nhắc và giờ yên lặng (Gói WP-11 lát 2). Logic thuần.
import '../../core/utils/zoned_time.dart';
import '../notifications/notification_prefs.dart';
import 'reminder.dart';

/// Đánh dấu im lặng các lời nhắc rơi vào giờ yên lặng (giờ tường của [viewerTz], đúng qua giờ mùa hè). Giờ nhắc giữ nguyên và
/// không lời nhắc nào bị bỏ: người dùng vẫn nhận được, chỉ không tiếng, không rung.
List<Reminder> applyQuietHours(List<Reminder> reminders, QuietHours quiet, {required String viewerTz}) =>
    [for (final r in reminders) !r.silent && quiet.contains(wallTime(r.fireAtUtc, viewerTz)) ? r.asSilent() : r];

/// Lọc theo lựa chọn thông báo: loại "lời nhắc" tắt thì không lời nhắc nào; còn lại áp giờ yên lặng.
List<Reminder> applyNotificationPrefs(List<Reminder> reminders, NotificationPrefs prefs, {required String viewerTz}) {
  if (!prefs.isOn(NotifyKind.reminder)) return <Reminder>[];
  return applyQuietHours(reminders, prefs.quiet, viewerTz: viewerTz);
}
