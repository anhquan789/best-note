import '../../core/utils/rrule.dart';
import '../../core/utils/zoned_time.dart';
import '../meeting/meeting_notes.dart' show EventNoteLink;
import '../models/calendar_event.dart';

/// Phạm vi áp dụng khi sửa/xóa một lần của sự kiện lặp.
enum EditScope { thisOnly, thisAndFollowing, all }

/// Kết quả của một thao tác theo phạm vi: các bản ghi cần ghi ([upserts]) và cần xóa ([deletes]).
/// [seriesId]/[seriesBaseRevision]: chuỗi gốc bị sửa và revision người dùng đã thấy (để lưu kiểu so sánh-và-đặt);
/// bản ghi mới (id mới) luôn bắt đầu từ revision 0. Null khi không đụng tới chuỗi.
class ScopedChange {
  const ScopedChange({required this.upserts, required this.deletes, this.seriesId, this.seriesBaseRevision, this.linkOps = const [], this.restoreLinks = const []});
  final List<CalendarEvent> upserts;
  final List<String> deletes;

  /// Việc cần làm với liên kết sự kiện ⇄ ghi chú, áp dụng THEO THỨ TỰ cùng giao dịch với [upserts]/[deletes].
  /// Sự kiện nằm trong [deletes] luôn bị gỡ HẾT liên kết (lớp dữ liệu tự làm), nên không cần LinkOp riêng.
  final List<LinkOp> linkOps;

  /// Liên kết đã bị gỡ khi xóa, đặt lại SAU [linkOps] cùng giao dịch (hoàn tác xóa). Liên kết trỏ tới ghi chú không còn thì bỏ qua.
  final List<EventNoteLink> restoreLinks;
  final String? seriesId;
  final int? seriesBaseRevision;
}

/// Việc với liên kết sự kiện ⇄ ghi chú khi sửa/xóa theo phạm vi. `occurrence == null` = tờ của cả chuỗi.
sealed class LinkOp {
  const LinkOp();
}

/// Xóa đúng liên kết (sự kiện, lần xảy ra).
class DropLink extends LinkOp {
  const DropLink(this.eventId, this.occurrence);
  final String eventId;
  final DateTime? occurrence;
}

/// Xóa mọi liên kết THEO LẦN của sự kiện có lần xảy ra từ [cut] trở đi (giữ tờ cả chuỗi).
class DropLinksFrom extends LinkOp {
  const DropLinksFrom(this.eventId, this.cut);
  final String eventId;
  final DateTime cut;
}

/// Xóa mọi liên kết THEO LẦN của sự kiện (giữ tờ cả chuỗi).
class DropOccurrenceLinks extends LinkOp {
  const DropOccurrenceLinks(this.eventId);
  final String eventId;
}

/// Chuyển một liên kết sang (sự kiện, lần) khác.
class MoveLink extends LinkOp {
  const MoveLink(this.fromEvent, this.fromOccurrence, this.toEvent, this.toOccurrence);
  final String fromEvent, toEvent;
  final DateTime? fromOccurrence, toOccurrence;
}

/// Chuyển mọi liên kết THEO LẦN từ [cut] trở đi sang sự kiện [toEvent] (giữ nguyên lần) và sao chép tờ cả chuỗi sang đó.
class MoveLinksFrom extends LinkOp {
  const MoveLinksFrom(this.fromEvent, this.cut, this.toEvent);
  final String fromEvent, toEvent;
  final DateTime cut;
}

/// Dời thời điểm của mọi liên kết THEO LẦN của sự kiện bằng [shift] (khi đổi giờ cả chuỗi).
class ShiftLinks extends LinkOp {
  const ShiftLinks(this.eventId, this.shift);
  final String eventId;
  final DateTime Function(DateTime occurrence) shift;
}

DateTime _plain(DateTime d) => DateTime.utc(d.year, d.month, d.day);

CalendarEvent _rebuild(
  CalendarEvent e, {
  String? id,
  String? title,
  int? colorIndex,
  String? noteId,
  int? revision,
  DateTime? start,
  DateTime? end,
  String? rrule,
  bool clearRule = false,
  List<DateTime>? exdates,
  String? location,
  List<String>? attendees,
  List<int>? reminders,
}) {
  final rule = clearRule ? null : (rrule ?? e.rrule);
  final ex = exdates ?? e.exdates;
  if (e.allDay) {
    return CalendarEvent.allDay(id: id ?? e.id, title: title ?? e.title, startDate: start ?? e.startDate!, endDate: end ?? e.endDate, colorIndex: colorIndex ?? e.colorIndex, noteId: noteId ?? e.noteId, revision: revision ?? e.revision, rrule: rule, exdates: ex, location: location ?? e.location, attendees: attendees ?? e.attendees, reminders: reminders ?? e.reminders);
  }
  return CalendarEvent.timed(id: id ?? e.id, title: title ?? e.title, startUtc: start ?? e.startUtc!, endUtc: end ?? e.endUtc!, tz: e.tz!, colorIndex: colorIndex ?? e.colorIndex, noteId: noteId ?? e.noteId, revision: revision ?? e.revision, rrule: rule, exdates: ex, location: location ?? e.location, attendees: attendees ?? e.attendees, reminders: reminders ?? e.reminders);
}

/// Luật lặp đọc được không. Luật lạ thì không cắt được chuỗi: "lần này và về sau" áp cho cả chuỗi (lịch cũng chỉ hiện nó một lần).
bool _understood(String rrule) {
  try {
    RRule.parse(rrule);
    return true;
  } on FormatException {
    return false;
  }
}

DateTime _start(CalendarEvent e) => e.allDay ? e.startDate! : e.startUtc!;

/// Lần xảy ra [occ] có phải lần đầu (hoặc trước lần đầu) của chuỗi không.
bool _isFirst(CalendarEvent s, DateTime occ) => !(s.allDay ? _plain(occ) : occ).isAfter(_start(s));

DateTime _key(CalendarEvent s, DateTime occ) => s.allDay ? _plain(occ) : occ.toUtc();

String _two(int n) => n.toString().padLeft(2, '0');

/// Viết lại luật: bỏ COUNT/UNTIL cũ rồi thêm [count] hoặc [until] (RFC) nếu có.
String _withEnd(String rrule, {int? count, String? until}) {
  var s = rrule.trim();
  if (s.toUpperCase().startsWith('RRULE:')) s = s.substring(6);
  final parts = [for (final p in s.split(';')) if (!p.toUpperCase().startsWith('COUNT=') && !p.toUpperCase().startsWith('UNTIL=')) p];
  if (count != null) parts.add('COUNT=$count');
  if (until != null) parts.add('UNTIL=$until');
  return parts.join(';');
}

/// Số lần xảy ra của [s] trước lần [cut] (tính cả lần bị loại, như COUNT của RFC 5545).
int _countBefore(CalendarEvent s, DateTime cut) {
  final rule = RRule.parse(s.rrule!);
  if (s.allDay) {
    final c = _plain(cut);
    return expandDates(rule, startDate: s.startDate!, fromDay: s.startDate!, toDay: DateTime.utc(c.year, c.month, c.day - 1), limit: 100000).length;
  }
  return expandTimed(rule, startUtc: s.startUtc!, tz: s.tz!, fromUtc: s.startUtc!, toUtc: cut.toUtc(), limit: 100000).length;
}

/// Cắt chuỗi: bản cũ chỉ còn các lần trước [cut]. Trả về bản cũ và số lần còn giữ.
(CalendarEvent, int) _truncate(CalendarEvent s, DateTime cut) {
  final rule = RRule.parse(s.rrule!);
  final k = _countBefore(s, cut);
  final String until;
  if (s.allDay) {
    final d = DateTime.utc(cut.year, cut.month, cut.day - 1);
    until = '${d.year.toString().padLeft(4, '0')}${_two(d.month)}${_two(d.day)}';
  } else {
    final u = cut.toUtc().subtract(const Duration(seconds: 1));
    until = '${u.year.toString().padLeft(4, '0')}${_two(u.month)}${_two(u.day)}T${_two(u.hour)}${_two(u.minute)}${_two(u.second)}Z';
  }
  final text = rule.count != null ? _withEnd(s.rrule!, count: k) : _withEnd(s.rrule!, until: until);
  final key = _key(s, cut);
  return (_rebuild(s, rrule: text, exdates: [for (final d in s.exdates) if (_key(s, d).isBefore(key)) d]), k);
}

ScopedChange _addExdate(CalendarEvent series, DateTime occ) {
  final ex = [...series.exdates, _key(series, occ)];
  return ScopedChange(upserts: [_rebuild(series, exdates: ex)], deletes: const [], seriesId: series.id, seriesBaseRevision: series.revision);
}

/// Sửa một lần ([occurrenceStartUtc]: thời điểm UTC bắt đầu của lần đó; cả ngày: ngày thuần) của [series] thành [edited]
/// theo [scope]. [series] là bản gốc đã lưu, [edited] mang nội dung mới (tên, màu, giờ của lần đó, luật lặp).
/// Không sửa đối tượng đầu vào. [newId] cấp id cho bản ghi mới.
ScopedChange applyScopedEdit(CalendarEvent series, DateTime occurrenceStartUtc, CalendarEvent edited, EditScope scope, {required String Function() newId}) {
  if (!series.isRecurring) {
    return ScopedChange(upserts: [_rebuild(edited, id: series.id, revision: series.revision)], deletes: const [], seriesId: series.id, seriesBaseRevision: series.revision);
  }
  var effective = scope;
  if (scope == EditScope.thisAndFollowing && (_isFirst(series, occurrenceStartUtc) || !_understood(series.rrule!))) effective = EditScope.all;

  switch (effective) {
    case EditScope.thisOnly:
      final marked = _addExdate(series, occurrenceStartUtc);
      final one = _rebuild(edited, id: newId(), revision: 0, clearRule: true, exdates: const []);
      // Tờ riêng của lần được sửa đi theo sự kiện đơn mới (thành tờ của nó).
      return ScopedChange(upserts: [marked.upserts.single, one], deletes: const [], seriesId: series.id, seriesBaseRevision: series.revision, linkOps: [MoveLink(series.id, _key(series, occurrenceStartUtc), one.id, null)]);

    case EditScope.all:
      final rule = edited.rrule; // null = người dùng đặt "không lặp": bỏ luật và các lần bị loại
      final cleared = rule == null;
      if (series.allDay) {
        final span = edited.endDate!.difference(edited.startDate!);
        final s = series.startDate!;
        final r = _rebuild(series, title: edited.title, colorIndex: edited.colorIndex, noteId: edited.noteId, location: edited.location, attendees: edited.attendees, reminders: edited.reminders, rrule: rule, clearRule: cleared, exdates: cleared ? const [] : null, end: DateTime.utc(s.year, s.month, s.day + span.inDays));
        return ScopedChange(upserts: [r], deletes: const [], seriesId: series.id, seriesBaseRevision: series.revision, linkOps: cleared ? [DropOccurrenceLinks(series.id)] : const []);
      }
      final tz = series.tz!;
      final tod = wallTime(edited.startUtc!, tz);
      DateTime atNewTime(DateTime utc) {
        final w = wallTime(utc, tz);
        return utcFromWall(DateTime(w.year, w.month, w.day, tod.hour, tod.minute, tod.second), tz);
      }

      final start = atNewTime(series.startUtc!);
      final r = _rebuild(series, title: edited.title, colorIndex: edited.colorIndex, noteId: edited.noteId, location: edited.location, attendees: edited.attendees, reminders: edited.reminders, rrule: rule, clearRule: cleared, start: start, end: start.add(edited.endUtc!.difference(edited.startUtc!)), exdates: cleared ? const [] : [for (final d in series.exdates) atNewTime(d)]);
      // Bỏ lặp: các lần không còn nên gỡ tờ theo lần. Đổi giờ: dời thời điểm của tờ theo lần để vẫn khớp lần xảy ra mới.
      final ops = cleared ? <LinkOp>[DropOccurrenceLinks(series.id)] : (!start.isAtSameMomentAs(series.startUtc!) ? <LinkOp>[ShiftLinks(series.id, atNewTime)] : const <LinkOp>[]);
      return ScopedChange(upserts: [r], deletes: const [], seriesId: series.id, seriesBaseRevision: series.revision, linkOps: ops);

    case EditScope.thisAndFollowing:
      final (old, k) = _truncate(series, occurrenceStartUtc);
      final base = RRule.parse(series.rrule!);
      final String? rule;
      if (edited.rrule == null) {
        rule = null; // từ điểm cắt không lặp nữa: chỉ còn một sự kiện đơn
      } else if (edited.rrule != series.rrule) {
        rule = edited.rrule;
      } else if (base.count != null) {
        rule = _withEnd(series.rrule!, count: base.count! - k);
      } else {
        rule = series.rrule;
      }
      final key = _key(series, occurrenceStartUtc);
      final fresh = _rebuild(edited, id: newId(), revision: 0, rrule: rule, clearRule: rule == null, exdates: rule == null ? const [] : [for (final d in series.exdates) if (!_key(series, d).isBefore(key)) d]);
      // Các lần từ điểm cắt thuộc về chuỗi mới; nếu không lặp nữa thì chỉ lần này còn (thành tờ của sự kiện đơn), các lần sau mất.
      final ops = rule == null ? <LinkOp>[MoveLink(series.id, key, fresh.id, null), DropLinksFrom(series.id, key)] : <LinkOp>[MoveLinksFrom(series.id, key, fresh.id)];
      return ScopedChange(upserts: [old, fresh], deletes: const [], seriesId: series.id, seriesBaseRevision: series.revision, linkOps: ops);
  }
}

/// Xóa một lần của [series] theo [scope]: chỉ lần này = thêm EXDATE; từ lần này trở đi = cắt chuỗi (lần đầu thì xóa cả chuỗi);
/// tất cả = xóa chuỗi. Sự kiện không lặp luôn bị xóa thẳng.
ScopedChange applyScopedDelete(CalendarEvent series, DateTime occurrenceStartUtc, EditScope scope) {
  ScopedChange drop() => ScopedChange(upserts: const [], deletes: [series.id], seriesId: series.id, seriesBaseRevision: series.revision);
  if (!series.isRecurring || scope == EditScope.all) return drop();
  if (scope == EditScope.thisOnly) {
    final c = _addExdate(series, occurrenceStartUtc);
    return ScopedChange(upserts: c.upserts, deletes: c.deletes, seriesId: c.seriesId, seriesBaseRevision: c.seriesBaseRevision, linkOps: [DropLink(series.id, _key(series, occurrenceStartUtc))]);
  }
  // Từ lần này trở đi: lần đầu thì xóa cả chuỗi, ngược lại cắt chuỗi.
  if (_isFirst(series, occurrenceStartUtc) || !_understood(series.rrule!)) return drop();
  final (old, _) = _truncate(series, occurrenceStartUtc);
  return ScopedChange(upserts: [old], deletes: const [], seriesId: series.id, seriesBaseRevision: series.revision, linkOps: [DropLinksFrom(series.id, _key(series, occurrenceStartUtc))]);
}
