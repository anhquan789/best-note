import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import 'dart:math';

import '../models/calendar_event.dart';
import 'reminder.dart';

/// Tối đa số phút nhắc trước (4 tuần) và số lời nhắc mỗi sự kiện.
const maxReminderMinutes = 40320;
const maxRemindersPerEvent = 5;

/// Chuẩn hóa danh sách "nhắc trước N phút": âm → 0, kẹp tối đa [maxReminderMinutes], bỏ trùng, sắp tăng dần, giữ [maxRemindersPerEvent] lần gần giờ bắt đầu nhất.
List<int> normalizeReminders(List<int> minutes) {
  final set = {for (final m in minutes) m.clamp(0, maxReminderMinutes)}.toList()..sort();
  return set.take(maxRemindersPerEvent).toList();
}

/// "Khi bắt đầu", "10 phút", "2 giờ", "1 ngày", "2 tuần"; số không tròn đơn vị lớn thì giữ phút ("90 phút").
/// Theo ngôn ngữ [l10n] (không truyền thì tiếng Việt).
String reminderLabel(int minutes, [AppLocalizations? l10n]) {
  final l = l10n ?? viLocalizations();
  if (minutes <= 0) return l.reminderLeadStart;
  if (minutes % 10080 == 0) return l.reminderLeadWeeks(minutes ~/ 10080);
  if (minutes % 1440 == 0) return l.reminderLeadDays(minutes ~/ 1440);
  if (minutes % 60 == 0) return l.reminderLeadHours(minutes ~/ 60);
  return l.reminderLeadMinutes(minutes);
}

/// Kế hoạch nhắc cho nhiều sự kiện theo danh sách lời nhắc RIÊNG của từng sự kiện (`CalendarEvent.reminders`): sắp theo giờ nhắc (hòa thì theo id), chỉ [limit] lần gần nhất.
List<Reminder> planEventReminders(List<CalendarEvent> events, {required DateTime now, required String viewerTz, int limit = 60, int horizonDays = 60}) {
  final all = [
    for (final e in events)
      for (final m in normalizeReminders(e.reminders)) ...computeReminders(e, minutesBefore: m, after: now, viewerTz: viewerTz, max: limit, horizonDays: horizonDays),
  ];
  all.sort((a, b) {
    final c = a.fireAtUtc.compareTo(b.fireAtUtc);
    return c != 0 ? c : a.id.compareTo(b.id);
  });
  return all.take(min(limit, all.length)).toList();
}
