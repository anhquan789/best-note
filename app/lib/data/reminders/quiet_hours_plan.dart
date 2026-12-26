// Lời nhắc và giờ yên lặng (Gói WP-11 lát 2). Logic thuần.
import '../../core/utils/zoned_time.dart';
import '../notifications/notification_prefs.dart';
import 'reminder.dart';

/// Dời hoặc bỏ các lời nhắc rơi vào giờ yên lặng (giờ tường của [viewerTz], đúng qua giờ mùa hè): không lời nhắc nào còn nằm trong giờ yên lặng.
/// Lời nhắc rơi vào giờ yên lặng được dời tới lúc hết giờ yên lặng nếu vẫn kịp (không sau giờ sự kiện bắt đầu); không kịp thì bỏ
/// (người dùng đang ngủ, sự kiện cũng bắt đầu trong giờ đó). Kết quả sắp theo giờ nhắc (hòa thì theo id).
List<Reminder> applyQuietHours(List<Reminder> reminders, QuietHours quiet, {required String viewerTz}) {
  if (!quiet.enabled || quiet.start == quiet.end) return List.of(reminders);
  final endH = quiet.end.floor(), endM = ((quiet.end - endH) * 60).round();
  final out = <Reminder>[];
  for (final r in reminders) {
    final local = wallTime(r.fireAtUtc, viewerTz);
    if (!quiet.contains(local)) {
      out.add(r);
      continue;
    }
    // Nửa đêm nằm trong khoảng yên lặng và đang ở phần buổi tối (>= bắt đầu) thì hết giờ yên lặng là sáng hôm sau.
    final tod = local.hour + local.minute / 60;
    final nextDay = quiet.start > quiet.end && tod >= quiet.start;
    final endWall = DateTime(local.year, local.month, local.day + (nextDay ? 1 : 0), endH, endM);
    final deferred = utcFromWall(endWall, viewerTz);
    if (deferred.isAfter(r.occurrenceStartUtc)) continue;
    out.add(Reminder(eventId: r.eventId, title: r.title, occurrenceStartUtc: r.occurrenceStartUtc, fireAtUtc: deferred, minutesBefore: r.minutesBefore, idOverride: r.idOverride, workspaceId: r.workspaceId));
  }
  out.sort((a, b) {
    final c = a.fireAtUtc.compareTo(b.fireAtUtc);
    return c != 0 ? c : a.id.compareTo(b.id);
  });
  return out;
}

/// Lọc theo lựa chọn thông báo: loại "lời nhắc" tắt thì không lời nhắc nào; còn lại áp giờ yên lặng.
List<Reminder> applyNotificationPrefs(List<Reminder> reminders, NotificationPrefs prefs, {required String viewerTz}) {
  if (!prefs.isOn(NotifyKind.reminder)) return <Reminder>[];
  return applyQuietHours(reminders, prefs.quiet, viewerTz: viewerTz);
}
