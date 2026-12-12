// Tìm toàn văn trong ghi chú họp kèm bộ lọc (SCR-MEET-FIND, Gói WP-10). Logic thuần.
import '../../core/utils/search_ranges.dart';
import '../../core/utils/text_fold.dart';
import 'meeting_marks.dart';

/// Khoảng thời gian tính từ hôm nay (so với ngày của cuộc họp).
enum MeetingDateRange { any, last7, last30, lastWeek }

/// Một ghi chú họp để tìm: cuộc họp ([entry], đã có ghi chú) cùng tên, nội dung chữ thuần, thẻ của ghi chú.
class MeetingNote {
  const MeetingNote({required this.entry, required this.title, required this.body, this.tagIds = const [], this.recurring = false});
  final MeetingEntry entry;
  final String title, body;
  final List<String> tagIds;

  /// Cuộc họp thuộc chuỗi họp lặp.
  final bool recurring;

  String get noteId => entry.noteId ?? '';
  List<String> get attendeeIds => entry.event.attendees;
}

class MeetingFindFilters {
  const MeetingFindFilters({this.date = MeetingDateRange.any, this.attendeeIds = const {}, this.tagIds = const {}, this.recurringOnly = false});
  final MeetingDateRange date;

  /// Phải có MẶT CẢ những người này; thẻ thì chỉ cần MỘT trong các thẻ.
  final Set<String> attendeeIds, tagIds;
  final bool recurringOnly;

  /// Số điều kiện lọc đang bật (thời gian 1, mỗi người 1, mỗi thẻ 1, họp lặp 1).
  int get count => (date == MeetingDateRange.any ? 0 : 1) + attendeeIds.length + tagIds.length + (recurringOnly ? 1 : 0);

  MeetingFindFilters copyWith({MeetingDateRange? date, Set<String>? attendeeIds, Set<String>? tagIds, bool? recurringOnly}) =>
      MeetingFindFilters(date: date ?? this.date, attendeeIds: attendeeIds ?? this.attendeeIds, tagIds: tagIds ?? this.tagIds, recurringOnly: recurringOnly ?? this.recurringOnly);
}

class MeetingHit {
  const MeetingHit({required this.note, required this.titleRanges, required this.snippet, required this.snippetRanges});
  final MeetingNote note;

  /// Khoảng khớp trong tên ghi chú; đoạn trích quanh chỗ khớp đầu tiên của nội dung kèm khoảng khớp (đã dịch theo đoạn trích).
  final List<(int, int)> titleRanges, snippetRanges;
  final String snippet;
}

/// Các ghi chú họp khớp [query] (MỌI từ phải có ở tên hoặc nội dung; bỏ dấu, không phân biệt hoa/thường, toàn/bán chiều, tiếng Nhật theo chuỗi)
/// và qua [filters]; mới nhất trước. Truy vấn rỗng chỉ lọc. [today] là ngày hiện tại của người xem (00:00).
List<MeetingHit> findMeetingNotes(List<MeetingNote> notes, {required String query, MeetingFindFilters filters = const MeetingFindFilters(), required DateTime today}) {
  final terms = [for (final t in queryTerms(query)) foldText(t).text].where((t) => t.isNotEmpty).toList();
  final hits = <MeetingHit>[];
  for (final n in notes) {
    if (!_passes(n, filters, today)) continue;
    final ft = foldText(n.title), fb = foldText(n.body);
    if (!terms.every((t) => ft.text.contains(t) || fb.text.contains(t))) continue;
    final titleRanges = mergeRanges([for (final t in terms) ...findRanges(ft, t)]);
    final bodyRanges = mergeRanges([for (final t in terms) ...findRanges(fb, t)]);
    final sn = snippet(n.body, bodyRanges);
    hits.add(MeetingHit(note: n, titleRanges: titleRanges, snippet: sn.text, snippetRanges: sn.ranges));
  }
  hits.sort((a, b) {
    final c = b.note.entry.event.startUtc!.compareTo(a.note.entry.event.startUtc!);
    return c != 0 ? c : a.note.entry.event.id.compareTo(b.note.entry.event.id);
  });
  return hits;
}

bool _passes(MeetingNote n, MeetingFindFilters f, DateTime today) {
  if (f.recurringOnly && !n.recurring) return false;
  if (!f.attendeeIds.every(n.attendeeIds.contains)) return false;
  if (f.tagIds.isNotEmpty && !n.tagIds.any(f.tagIds.contains)) return false;
  // Số ngày so với hôm nay (âm = đã qua), tính trên lịch nên không lệch vì giờ mùa hè.
  final d = n.entry.day;
  final off = DateTime.utc(d.year, d.month, d.day).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
  return switch (f.date) {
    MeetingDateRange.any => true,
    MeetingDateRange.last7 => off <= 0 && off >= -7,
    MeetingDateRange.last30 => off <= 0 && off >= -30,
    MeetingDateRange.lastWeek => off <= -1 && off >= -7,
  };
}
