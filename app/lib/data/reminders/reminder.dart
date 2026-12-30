import 'dart:math';

import '../../core/utils/zoned_time.dart';
import '../models/calendar_event.dart';

/// Một lần nhắc hẹn đã tính sẵn: nhắc [minutesBefore] phút trước LẦN XẢY RA bắt đầu lúc [occurrenceStartUtc].
class Reminder {
  const Reminder({required this.eventId, required this.title, required this.occurrenceStartUtc, required this.fireAtUtc, required this.minutesBefore, this.idOverride, this.workspaceId, this.silent = false});
  final String eventId, title;
  final DateTime occurrenceStartUtc, fireAtUtc;
  final int minutesBefore;

  /// Không gian chứa sự kiện/việc (để chạm thông báo chuyển đúng không gian). Không nằm trong [id]: đổi nó không lập lại lịch hàng loạt.
  final String? workspaceId;

  /// Đến trong giờ yên lặng: hiện đúng giờ nhưng không tiếng, không rung.
  final bool silent;

  Reminder withWorkspace(String? wid) => Reminder(eventId: eventId, title: title, occurrenceStartUtc: occurrenceStartUtc, fireAtUtc: fireAtUtc, minutesBefore: minutesBefore, idOverride: idOverride, workspaceId: wid, silent: silent);

  /// Id kiểu cũ của nhắc đã bị dời vì giờ yên lặng (trước Q407); còn lại trên máy người dùng cho tới lần đồng bộ sau.
  Reminder keyedByFireTime() => Reminder(eventId: eventId, title: title, occurrenceStartUtc: occurrenceStartUtc, fireAtUtc: fireAtUtc, minutesBefore: minutesBefore, idOverride: '$id@q${fireAtUtc.millisecondsSinceEpoch}', workspaceId: workspaceId);

  /// Bản im lặng. Id đổi theo để bộ lập lịch (chỉ so id) đặt lại khi người dùng bật, tắt hay đổi giờ yên lặng.
  Reminder asSilent() => Reminder(eventId: eventId, title: title, occurrenceStartUtc: occurrenceStartUtc, fireAtUtc: fireAtUtc, minutesBefore: minutesBefore, idOverride: '$id@s', workspaceId: workspaceId, silent: true);

  /// Bản đổi giờ nhắc (giữ id đã tính sẵn, không đổi theo giờ mới) — chỉ để test.
  Reminder withFire(DateTime fireUtc) => Reminder(eventId: eventId, title: title, occurrenceStartUtc: occurrenceStartUtc, fireAtUtc: fireUtc, minutesBefore: minutesBefore, idOverride: id, workspaceId: workspaceId);

  /// Chỉ để test; bình thường id suy ra từ sự kiện, lần xảy ra và số phút.
  final String? idOverride;

  /// Ổn định theo (sự kiện, lần xảy ra, số phút, NỘI DUNG hiển thị): đổi giờ, số phút hoặc tiêu đề thì id đổi nên bộ lập lịch hủy bản cũ và lập bản mới
  /// (đổi tên mà giữ giờ không còn để lại thông báo mang tên cũ).
  String get id => idOverride ?? '$eventId@${occurrenceStartUtc.millisecondsSinceEpoch}@$minutesBefore@${contentFingerprint(title)}';
}

/// Giờ nhắc của sự kiện cả ngày (giờ tường của người xem).
const allDayReminderHour = 9;

/// Các lần nhắc sắp tới của [e], theo thứ tự giờ nhắc, tối đa [max]. Chỉ nhắc TƯƠNG LAI nghiêm ngặt (giờ nhắc > [after]) và trong [horizonDays] ngày kể từ [after].
/// Sự kiện lặp được trải theo giờ tường của múi giờ sự kiện (đúng qua giờ mùa hè), bỏ lần bị loại; sự kiện cả ngày nhắc lúc 09:00 giờ người xem của ngày đầu mỗi lần.
/// [minutesBefore] âm coi như 0.
List<Reminder> computeReminders(CalendarEvent e, {required int minutesBefore, required DateTime after, required String viewerTz, int max = 64, int horizonDays = 60}) {
  final mins = minutesBefore < 0 ? 0 : minutesBefore;
  final horizon = after.add(Duration(days: horizonDays));
  DateTime day(DateTime utc, int offset) {
    final w = wallTime(utc, viewerTz);
    return DateTime(w.year, w.month, w.day + offset);
  }

  final occurrences = e.occurrencesBetween(day(after, -1), day(horizon, 1), viewerTz: viewerTz);
  final out = <Reminder>[];
  for (final o in occurrences) {
    final start = o.allDay ? utcFromWall(DateTime(o.startDate!.year, o.startDate!.month, o.startDate!.day, allDayReminderHour), viewerTz) : o.startUtc!;
    final fire = start.subtract(Duration(minutes: mins));
    if (!fire.isAfter(after) || fire.isAfter(horizon)) continue;
    out.add(Reminder(eventId: e.id, title: e.title, occurrenceStartUtc: start, fireAtUtc: fire, minutesBefore: mins));
  }
  out.sort((a, b) => a.fireAtUtc.compareTo(b.fireAtUtc));
  return out.take(max).toList();
}


/// Kế hoạch nhắc cho nhiều sự kiện: sắp theo giờ nhắc (hòa thì theo id), chỉ giữ [limit] lần gần nhất
/// (hệ điều hành giới hạn số thông báo đang chờ, ví dụ iOS 64).
List<Reminder> planReminders(List<CalendarEvent> events, {required int minutesBefore, required DateTime now, required String viewerTz, int limit = 60, int horizonDays = 60}) {
  final all = [for (final e in events) ...computeReminders(e, minutesBefore: minutesBefore, after: now, viewerTz: viewerTz, max: limit, horizonDays: horizonDays)];
  all.sort((a, b) {
    final c = a.fireAtUtc.compareTo(b.fireAtUtc);
    return c != 0 ? c : a.id.compareTo(b.id);
  });
  return all.take(min(limit, all.length)).toList();
}

/// Dấu vân tay ổn định (FNV-1a 32 bit trên đơn vị UTF-16, hex) của nội dung hiển thị trong thông báo. Không dùng `String.hashCode` vì không ổn định giữa các lần chạy.
String contentFingerprint(String text) {
  var h = 0x811c9dc5;
  for (final u in text.codeUnits) {
    h = ((h ^ u) * 0x01000193) & 0xffffffff;
  }
  return h.toRadixString(16).padLeft(8, '0');
}
