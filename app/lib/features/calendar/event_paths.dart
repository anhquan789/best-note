import '../../data/models/calendar_event.dart';
export '../../core/utils/event_route.dart';
import '../../core/utils/event_route.dart';

/// Đường dẫn mở [e]: nếu là một lần xảy ra của sự kiện lặp thì kèm lần đó.
String eventPathOf(CalendarEvent e, {bool edit = false}) => eventPath(e.id, at: e.isOccurrence ? (e.allDay ? e.startDate : e.startUtc) : null, edit: edit);

/// Đọc `at` từ địa chỉ; thiếu hoặc hỏng → null.
DateTime? occurrenceFromQuery(Uri uri) {
  final ms = int.tryParse(uri.queryParameters['at'] ?? '');
  return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
}
