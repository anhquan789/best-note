import '../../core/utils/search_ranges.dart';
import '../../core/utils/text_fold.dart';
import '../../data/models/calendar_event.dart';
import '../../data/models/note.dart';

export '../../core/utils/search_ranges.dart';
export '../../core/utils/text_fold.dart';

class SearchHit {
  const SearchHit({required this.note, required this.score, required this.titleRanges, required this.bodyRanges, required this.foldedMatch});
  final NoteItem note;
  final int score;
  final List<(int, int)> titleRanges, bodyRanges;

  /// Khớp nhờ bỏ dấu (người dùng gõ không dấu) — giao diện nhắc "đã bỏ dấu".
  final bool foldedMatch;
}

/// Tiêu đề và nội dung xem trước đã bỏ dấu của từng ghi chú, nhớ theo chính đối tượng [NoteItem] (Expando nên tự nhả khi ghi chú bị bỏ):
/// mỗi phím gõ không phải bỏ dấu lại 5.000 ghi chú (Q112: phần tốn nhất của lần lọc). Không đổi kết quả.
final _foldedFields = Expando<(Folded, Folded)>('searchFolded');

(Folded, Folded) _folded(NoteItem n) => _foldedFields[n] ??= (foldText(n.title), foldText(n.preview));

/// Tìm trong tiêu đề, nội dung xem trước và thẻ. Mọi từ khóa phải khớp; điểm: tiêu đề ×3, nội dung ×1, thẻ +2.
/// Truy vấn rỗng trả toàn bộ (sau lọc thư mục/thẻ) theo thứ tự gốc.
List<SearchHit> searchNotes(List<NoteItem> notes, String query, {String folder = '', String tag = '', Map<String, String> tagNames = const {}}) {
  final terms = queryTerms(query);
  final folded = terms.map((t) => foldText(t).text).toList();
  final foldedTags = {for (final e in tagNames.entries) e.key: foldText(e.value).text};
  final hits = <SearchHit>[];
  final order = <SearchHit, int>{};
  for (final n in notes) {
    if (folder.isNotEmpty && n.folderId != folder) continue;
    if (tag.isNotEmpty && !n.tagIds.contains(tag)) continue;
    final (nt, nb) = _folded(n);
    var score = 0, ok = true, fold = false;
    final tr = <(int, int)>[], br = <(int, int)>[];
    for (var k = 0; k < folded.length; k++) {
      final a = findRanges(nt, folded[k]), b = findRanges(nb, folded[k]);
      final tg = n.tagIds.any((id) => (foldedTags[id] ?? '').contains(folded[k]));
      if (a.isEmpty && b.isEmpty && !tg) {
        ok = false;
        break;
      }
      score += a.length * 3 + b.length + (tg ? 2 : 0);
      tr.addAll(a);
      br.addAll(b);
      final raw = terms[k].toLowerCase();
      if ((a.isNotEmpty && !n.title.toLowerCase().contains(raw)) || (a.isEmpty && b.isNotEmpty && !n.preview.toLowerCase().contains(raw))) fold = true;
    }
    if (terms.isNotEmpty && !ok) continue;
    final hit = SearchHit(note: n, score: score, titleRanges: mergeRanges(tr), bodyRanges: mergeRanges(br), foldedMatch: fold && RegExp('[a-zA-Z]').hasMatch(query));
    order[hit] = hits.length;
    hits.add(hit);
  }
  // List.sort của Dart không ổn định: cùng điểm thì giữ thứ tự gốc để kết quả không nhảy giữa các lần gõ.
  if (terms.isNotEmpty) {
    hits.sort((a, b) {
      final c = b.score.compareTo(a.score);
      return c != 0 ? c : order[a]!.compareTo(order[b]!);
    });
  }
  return hits;
}

/// Một kết quả ở tab Sự kiện: [titleRanges] trỏ vào tiêu đề, [locationRanges] vào địa điểm của [event].
class EventHit {
  const EventHit({required this.event, required this.score, required this.titleRanges, required this.locationRanges, required this.foldedMatch});
  final CalendarEvent event;
  final int score;
  final List<(int, int)> titleRanges, locationRanges;
  final bool foldedMatch;
}

/// Tiêu đề và địa điểm đã bỏ dấu của sự kiện, nhớ theo đối tượng (như [_foldedFields]); lọc từng phím không phải bỏ dấu lại.
final _foldedEventFields = Expando<(Folded, Folded)>('searchEventFolded');

(Folded, Folded) _foldedEvent(CalendarEvent e) => _foldedEventFields[e] ??= (foldText(e.title), foldText(e.location));

DateTime _startOf(CalendarEvent e) => e.startUtc ?? e.startDate!;

/// Tìm trong tiêu đề, địa điểm và tiêu đề ghi chú liên kết ([noteTitles] theo `noteId`) của sự kiện. Mọi từ khóa phải khớp; bỏ dấu, không phân biệt
/// hoa thường (như [searchNotes]). Điểm: tiêu đề x3, địa điểm x1, ghi chú liên kết +1. Truy vấn rỗng trả danh sách rỗng (màn hiện "gõ để tìm").
/// Cùng điểm thì sự kiện bắt đầu sớm hơn đứng trước, rồi theo thứ tự gốc (sắp ổn định).
List<EventHit> searchEvents(List<CalendarEvent> events, String query, {Map<String, String> noteTitles = const {}}) {
  final terms = queryTerms(query);
  if (terms.isEmpty) return const [];
  final folded = terms.map((t) => foldText(t).text).toList();
  final hits = <EventHit>[];
  final order = <EventHit, int>{};
  for (final e in events) {
    final (nt, nl) = _foldedEvent(e);
    final noteTitle = e.noteId.isEmpty ? '' : foldText(noteTitles[e.noteId] ?? '').text;
    var score = 0, ok = true, fold = false;
    final tr = <(int, int)>[], lr = <(int, int)>[];
    for (var k = 0; k < folded.length; k++) {
      final a = findRanges(nt, folded[k]), b = findRanges(nl, folded[k]);
      final inNote = noteTitle.isNotEmpty && noteTitle.contains(folded[k]);
      if (a.isEmpty && b.isEmpty && !inNote) {
        ok = false;
        break;
      }
      score += a.length * 3 + b.length + (inNote ? 1 : 0);
      tr.addAll(a);
      lr.addAll(b);
      final raw = terms[k].toLowerCase();
      if ((a.isNotEmpty && !e.title.toLowerCase().contains(raw)) || (a.isEmpty && b.isNotEmpty && !e.location.toLowerCase().contains(raw))) fold = true;
    }
    if (!ok) continue;
    final hit = EventHit(event: e, score: score, titleRanges: mergeRanges(tr), locationRanges: mergeRanges(lr), foldedMatch: fold && RegExp('[a-zA-Z]').hasMatch(query));
    order[hit] = hits.length;
    hits.add(hit);
  }
  hits.sort((a, b) {
    final c = b.score.compareTo(a.score);
    if (c != 0) return c;
    final d = _startOf(a.event).compareTo(_startOf(b.event));
    return d != 0 ? d : order[a]!.compareTo(order[b]!);
  });
  return hits;
}
