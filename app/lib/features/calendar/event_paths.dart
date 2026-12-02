import '../../data/models/calendar_event.dart';

/// Đường dẫn tới sự kiện, kèm lần xảy ra (`at` = mili giây UTC của giờ bắt đầu) khi mở từ một lần của sự kiện lặp.
/// Sự kiện cả ngày dùng ngày thuần UTC (nửa đêm UTC).
String eventPath(String id, {DateTime? at, bool edit = false}) {
  final base = '/calendar/event/$id${edit ? '/edit' : ''}';
  return at == null ? base : '$base?at=${at.toUtc().millisecondsSinceEpoch}';
}

/// Đường dẫn mở [e]: nếu là một lần xảy ra của sự kiện lặp thì kèm lần đó.
String eventPathOf(CalendarEvent e, {bool edit = false}) => eventPath(e.id, at: e.isOccurrence ? (e.allDay ? e.startDate : e.startUtc) : null, edit: edit);

/// Đọc `at` từ địa chỉ; thiếu hoặc hỏng → null.
DateTime? occurrenceFromQuery(Uri uri) {
  final ms = int.tryParse(uri.queryParameters['at'] ?? '');
  return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
}
