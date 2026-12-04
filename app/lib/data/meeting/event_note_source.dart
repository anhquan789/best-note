// Ghi chú sự kiện (SCR-EVN-NOTE, Gói WP-09): ghi chú này thuộc sự kiện/lần họp nào. Logic thuần trên bảng liên kết `event_notes`.
import '../../core/utils/zoned_time.dart';
import '../models/calendar_event.dart';
import 'meeting_notes.dart';

class EventNoteSource {
  const EventNoteSource({required this.event, this.occurrenceStartUtc, this.ordinal});

  /// Sự kiện gốc (không phải một lần xảy ra).
  final CalendarEvent event;

  /// Bắt đầu của lần họp mà tờ này thuộc về (có giờ: UTC; cả ngày: ngày thuần UTC); null = tờ của cả chuỗi hoặc sự kiện không lặp.
  final DateTime? occurrenceStartUtc;

  /// "Lần N của chuỗi" (1 là lần đầu, chỉ đếm các lần thật sự xảy ra, bỏ lần bị loại); null khi không phải tờ của một lần trong chuỗi lặp.
  final int? ordinal;

  /// Tờ của cả chuỗi (hoặc tờ đơn của sự kiện không lặp): không gắn với một lần họp cụ thể.
  bool get isSeriesNote => occurrenceStartUtc == null;
}

/// Tìm sự kiện mà [noteId] thuộc về: liên kết `event_notes` (một lần hoặc cả chuỗi), không có thì sự kiện có `noteId` trùng (tờ đơn của sự kiện không lặp).
/// null nếu ghi chú không thuộc sự kiện nào, hoặc sự kiện đã bị xóa (ghi chú vẫn còn nhưng không còn "từ sự kiện").
EventNoteSource? eventNoteSource(String noteId, List<CalendarEvent> events, List<EventNoteLink> links, {required String viewerTz}) {
  final link = links.where((l) => l.noteId == noteId).firstOrNull;
  if (link != null) {
    final e = events.where((x) => x.id == link.eventId).firstOrNull;
    if (e == null) return null;
    final occ = link.occurrenceStartUtc;
    if (occ == null) return EventNoteSource(event: e);
    return EventNoteSource(event: e, occurrenceStartUtc: occ, ordinal: e.isRecurring ? _ordinal(e, occ, viewerTz) : null);
  }
  final e = events.where((x) => x.noteId == noteId).firstOrNull;
  return e == null ? null : EventNoteSource(event: e);
}

DateTime _start(CalendarEvent o) => o.allDay ? o.startDate! : o.startUtc!;

/// Số thứ tự (từ 1) của lần [occ] trong chuỗi, chỉ đếm các lần thật sự diễn ra (đã bỏ lần bị loại); null nếu [occ] không phải một lần theo luật lặp.
int? _ordinal(CalendarEvent e, DateTime occ, String viewerTz) {
  final first = e.allDay ? e.startDate! : wallTime(e.startUtc!, e.tz ?? viewerTz);
  final last = e.allDay ? occ : wallTime(occ, viewerTz);
  final from = DateTime(first.year, first.month, first.day - 1), to = DateTime(last.year, last.month, last.day + 1);
  final starts = [for (final o in e.occurrencesBetween(from, to, viewerTz: viewerTz, limit: 5000)) _start(o)]..sort();
  final i = starts.indexWhere((s) => s.isAtSameMomentAs(occ));
  return i < 0 ? null : i + 1;
}
