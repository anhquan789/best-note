import '../../core/utils/zoned_time.dart';
import '../db/note_record.dart';
import '../models/calendar_event.dart';
import '../models/note_document.dart';

/// Liên kết một ghi chú với sự kiện: [occurrenceStartUtc] là thời điểm bắt đầu của MỘT lần xảy ra; null = tờ của cả chuỗi.
class EventNoteLink {
  const EventNoteLink({required this.eventId, required this.occurrenceStartUtc, required this.noteId});
  final String eventId, noteId;
  final DateTime? occurrenceStartUtc;
}

/// Đề mục chứa các việc chưa xong mang từ buổi trước sang.
const carryHeading = 'Từ buổi trước';

String _two(int n) => n.toString().padLeft(2, '0');

String _dmy(DateTime d) => '${_two(d.day)}/${_two(d.month)}/${d.year}';

/// Dựng tờ họp từ sự kiện: tên `<tên> · dd/MM/yyyy` (ngày theo múi giờ CỦA SỰ KIỆN; cả ngày dùng ngày của lần xảy ra), hoặc `<tên> (cả chuỗi)` khi chọn tờ của cả chuỗi
/// (không có [occurrenceStartUtc] mà sự kiện lặp). Khung: Chương trình, Ghi chú, Việc cần làm. Có [previous] (tờ của buổi trước) thì mang sang các việc CHƯA xong
/// (có chữ) dưới đề mục "Từ buổi trước" với id mới; không sửa [previous].
NoteRecord buildMeetingNote(CalendarEvent e, {DateTime? occurrenceStartUtc, NoteDocument? previous, required String Function() newId, required DateTime now, required String actorId}) {
  final name = e.title.trim().isEmpty ? 'Cuộc họp' : e.title.trim();
  final String title;
  if (occurrenceStartUtc == null && e.isRecurring) {
    title = '$name (cả chuỗi)';
  } else if (e.allDay) {
    title = '$name · ${_dmy(occurrenceStartUtc ?? e.startDate!)}';
  } else {
    title = '$name · ${_dmy(wallTime(occurrenceStartUtc ?? e.startUtc!, e.tz!))}';
  }
  final id = newId();
  DocBlock blk(DocBlockKind k, [String text = '']) => DocBlock(id: newId(), kind: k, text: text);
  final carried = [for (final b in previous?.blocks ?? const <DocBlock>[]) if (b.kind == DocBlockKind.task && !b.done && b.text.trim().isNotEmpty) b.text];
  final blocks = [
    if (carried.isNotEmpty) ...[blk(DocBlockKind.heading, carryHeading), for (final t in carried) blk(DocBlockKind.task, t)],
    blk(DocBlockKind.heading, 'Chương trình'),
    blk(DocBlockKind.paragraph),
    blk(DocBlockKind.heading, 'Ghi chú'),
    blk(DocBlockKind.paragraph),
    blk(DocBlockKind.heading, 'Việc cần làm'),
    blk(DocBlockKind.task),
  ];
  return NoteRecord(doc: NoteDocument(id: id, title: title, revision: 1, blocks: blocks), updatedAt: now.toUtc(), authorId: actorId);
}

bool _same(DateTime? a, DateTime? b) => a == null ? b == null : (b != null && a.isAtSameMomentAs(b));

String? noteForOccurrence(List<EventNoteLink> l, String eventId, DateTime occurrenceStartUtc) =>
    l.where((x) => x.eventId == eventId && x.occurrenceStartUtc != null && _same(x.occurrenceStartUtc, occurrenceStartUtc)).firstOrNull?.noteId;

String? seriesNoteFor(List<EventNoteLink> l, String eventId) => l.where((x) => x.eventId == eventId && x.occurrenceStartUtc == null).firstOrNull?.noteId;

/// Tờ của lần gần nhất SỚM HƠN [occurrenceStartUtc] có tờ (bỏ qua các lần không có tờ), bất kể thứ tự danh sách; null nếu chưa có.
String? previousOccurrenceNote(List<EventNoteLink> l, String eventId, DateTime occurrenceStartUtc) {
  EventNoteLink? best;
  for (final x in l) {
    final o = x.occurrenceStartUtc;
    if (x.eventId != eventId || o == null || !o.isBefore(occurrenceStartUtc)) continue;
    if (best == null || o.isAfter(best.occurrenceStartUtc!)) best = x;
  }
  return best?.noteId;
}

/// Gắn tờ: thay liên kết cũ của CÙNG (sự kiện, lần xảy ra) thay vì nhân đôi; không sửa danh sách gốc.
List<EventNoteLink> addLink(List<EventNoteLink> l, EventNoteLink link) => [
      for (final x in l)
        if (!(x.eventId == link.eventId && _same(x.occurrenceStartUtc, link.occurrenceStartUtc))) x,
      link,
    ];

/// Xóa sự kiện: gỡ mọi liên kết của nó nhưng GIỮ các ghi chú (hàm này chỉ trả danh sách liên kết, không có thao tác xóa ghi chú).
List<EventNoteLink> removeLinksForEvent(List<EventNoteLink> l, String eventId) => [for (final x in l) if (x.eventId != eventId) x];

/// Xóa ghi chú: gỡ mọi liên kết trỏ tới ghi chú đó; sự kiện vẫn còn.
List<EventNoteLink> removeLinksForNote(List<EventNoteLink> l, String noteId) => [for (final x in l) if (x.noteId != noteId) x];
