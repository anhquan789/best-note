import '../../core/utils/calendar_dates.dart';
import '../../core/utils/zoned_time.dart';
import '../models/calendar_event.dart';

/// Ngày của một lần xảy ra theo múi giờ người xem [tz] (cả ngày: ngày thuần).
DateTime occurrenceDay(CalendarEvent o, String tz) => o.allDay ? dayOf(o.startDate!) : dayOf(wallTime(o.startUtc!, tz));

/// Lần xảy ra gần [today] nhất; chuỗi đã hết từ lâu thì là lần cuối, sự kiện không lặp hoặc chưa tới thì là chính nó.
CalendarEvent nearestOccurrence(CalendarEvent e, DateTime today, String tz) {
  if (!e.isRecurring) return e;
  int away(CalendarEvent o) => daysBetween(today, occurrenceDay(o, tz)).abs();
  // Đa số chuỗi có lần trong một tháng quanh hôm nay: tìm hẹp trước, không có mới trải cả năm.
  for (final reach in const [31, 366]) {
    final near = e.occurrencesBetween(addDays(today, -reach), addDays(today, reach), viewerTz: tz);
    if (near.isNotEmpty) return near.reduce((a, b) => away(a) <= away(b) ? a : b);
  }
  final first = occurrenceDay(e, tz);
  if (!first.isBefore(today)) return e;
  final past = e.occurrencesBetween(first, today, viewerTz: tz, limit: 5000);
  return past.isEmpty ? e : past.last;
}
