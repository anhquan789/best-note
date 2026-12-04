// Tìm toàn văn trong ghi chú họp kèm bộ lọc (SCR-MEET-FIND, Gói WP-10). Logic thuần.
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
  int get count => 0;

  MeetingFindFilters copyWith({MeetingDateRange? date, Set<String>? attendeeIds, Set<String>? tagIds, bool? recurringOnly}) => this;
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
List<MeetingHit> findMeetingNotes(List<MeetingNote> notes, {required String query, MeetingFindFilters filters = const MeetingFindFilters(), required DateTime today}) => const [];
