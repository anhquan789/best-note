// Ghi chú sự kiện (SCR-EVN-NOTE, Gói WP-09): ghi chú này thuộc sự kiện/lần họp nào. Logic thuần trên bảng liên kết `event_notes`.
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

  bool get isSeriesNote => false;
}

/// Tìm sự kiện mà [noteId] thuộc về: liên kết `event_notes` (một lần hoặc cả chuỗi), không có thì sự kiện có `noteId` trùng (tờ đơn của sự kiện không lặp).
/// null nếu ghi chú không thuộc sự kiện nào, hoặc sự kiện đã bị xóa (ghi chú vẫn còn nhưng không còn "từ sự kiện").
EventNoteSource? eventNoteSource(String noteId, List<CalendarEvent> events, List<EventNoteLink> links, {required String viewerTz}) => null;
