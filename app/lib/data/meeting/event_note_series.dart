// Chuỗi họp: các lần họp, mang việc sang buổi sau, ghi chú của sự kiện đã xóa (Gói WP-09 lát 2). Logic thuần.
import '../../core/utils/zoned_time.dart';
import '../models/calendar_event.dart';
import '../models/note_document.dart';
import 'meeting_notes.dart';

enum SessionState { held, upcoming }

class SeriesSession {
  const SeriesSession({required this.startUtc, required this.ordinal, required this.state, this.noteId});
  final DateTime startUtc;
  final int ordinal;
  final SessionState state;
  final String? noteId;
}

/// Các lần họp của chuỗi theo thứ tự thời gian, kèm ghi chú của từng lần: tối đa [past] lần đã họp gần nhất và [future] lần sắp tới (kể cả lần đang diễn ra).
/// Số thứ tự tính từ lần đầu của chuỗi, không đếm lần bị loại. Giờ theo luật lặp của sự kiện (qua giờ mùa hè vẫn đúng giờ địa phương).
List<SeriesSession> seriesSessions(CalendarEvent e, List<EventNoteLink> links, {required String viewerTz, required DateTime nowUtc, int past = 12, int future = 4}) {
  final first = e.allDay ? e.startDate! : wallTime(e.startUtc!, e.tz ?? viewerTz);
  final horizon = wallTime(nowUtc, viewerTz).add(const Duration(days: 400));
  final from = DateTime(first.year, first.month, first.day - 1);
  final all = [for (final o in e.occurrencesBetween(from, horizon, viewerTz: viewerTz, limit: 5000)) o]..sort((a, b) => _at(a).compareTo(_at(b)));
  DateTime end(CalendarEvent o) => o.allDay ? o.endDate!.add(const Duration(days: 1)) : o.endUtc!;
  final out = <SeriesSession>[];
  for (var i = 0; i < all.length; i++) {
    final o = all[i], start = _at(o);
    out.add(SeriesSession(
      startUtc: start,
      ordinal: i + 1,
      state: end(o).isAfter(nowUtc) ? SessionState.upcoming : SessionState.held,
      noteId: e.isRecurring ? noteForOccurrence(links, e.id, start) : (e.noteId.isEmpty ? null : e.noteId),
    ));
  }
  final held = out.where((x) => x.state == SessionState.held).toList(), upcoming = out.where((x) => x.state == SessionState.upcoming).toList();
  return [...held.skip(held.length > past ? held.length - past : 0), ...upcoming.take(future)];
}

/// Giờ bắt đầu dạng UTC thuần (loại bỏ kiểu múi giờ của thư viện để so sánh/lưu liên kết nhất quán).
DateTime _at(CalendarEvent o) {
  final d = o.allDay ? o.startDate! : o.startUtc!;
  return DateTime.fromMillisecondsSinceEpoch(d.millisecondsSinceEpoch, isUtc: true);
}

String _key(String t) => t.trim().toLowerCase();

/// Việc chưa xong (có chữ) của buổi trước mà buổi này chưa có (so không phân biệt hoa thường, bỏ khoảng trắng hai đầu).
List<String> carryOverCandidates(NoteDocument previous, NoteDocument current) {
  final have = {for (final b in current.blocks) if (b.kind == DocBlockKind.task) _key(b.text)};
  final out = <String>[];
  for (final b in previous.blocks) {
    if (b.kind != DocBlockKind.task || b.done || b.text.trim().isEmpty) continue;
    if (have.add(_key(b.text))) out.add(b.text);
  }
  return out;
}

/// Thêm [texts] thành các việc (id mới) dưới đề mục "Từ buổi trước" (tạo ở đầu nếu chưa có). Không sửa [current]; rỗng thì trả chính [current].
NoteDocument applyCarryOver(NoteDocument current, List<String> texts, String Function() newId) {
  if (texts.isEmpty) return current;
  final tasks = [for (final t in texts) DocBlock(id: newId(), kind: DocBlockKind.task, text: t)];
  final blocks = [...current.blocks];
  final h = blocks.indexWhere((b) => b.kind == DocBlockKind.heading && _key(b.text) == _key(carryHeading));
  if (h >= 0) {
    blocks.insertAll(h + 1, tasks);
  } else {
    blocks.insertAll(0, [DocBlock(id: newId(), kind: DocBlockKind.heading, text: carryHeading), ...tasks]);
  }
  return current.copyWith(blocks: blocks);
}

enum EventNoteLinkState { none, linked, deleted }

/// Ghi chú [noteId] gắn với sự kiện còn ([linked]), với sự kiện đã mất nhưng liên kết còn ([deleted]: ghi chú vẫn còn), hay không gắn gì ([none]).
EventNoteLinkState eventNoteLinkState(String noteId, List<CalendarEvent> events, List<EventNoteLink> links) {
  final link = links.where((l) => l.noteId == noteId).firstOrNull;
  if (link != null) return events.any((e) => e.id == link.eventId) ? EventNoteLinkState.linked : EventNoteLinkState.deleted;
  return events.any((e) => e.noteId == noteId) ? EventNoteLinkState.linked : EventNoteLinkState.none;
}
