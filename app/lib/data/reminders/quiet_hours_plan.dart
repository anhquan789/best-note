// Lời nhắc và giờ yên lặng (Gói WP-11 lát 2). Logic thuần, chưa cài đặt.
import '../notifications/notification_prefs.dart';
import 'reminder.dart';

/// Dời hoặc bỏ các lời nhắc rơi vào giờ yên lặng (giờ tường của [viewerTz]); không lời nhắc nào còn nằm trong giờ yên lặng.
List<Reminder> applyQuietHours(List<Reminder> reminders, QuietHours quiet, {required String viewerTz}) => throw UnimplementedError();

/// Lọc theo lựa chọn thông báo: loại "lời nhắc" tắt thì không lời nhắc nào; còn lại áp giờ yên lặng.
List<Reminder> applyNotificationPrefs(List<Reminder> reminders, NotificationPrefs prefs, {required String viewerTz}) => throw UnimplementedError();
