import 'package:flutter/foundation.dart' show visibleForTesting;

import '../../core/utils/search_ranges.dart';
import '../../core/utils/text_fold.dart';
import '../../data/models/calendar_event.dart';
import '../../data/models/note.dart';
import '../../data/search/note_bodies.dart';

export '../../core/utils/search_ranges.dart';
export '../../core/utils/text_fold.dart';

class SearchHit {
  SearchHit._({required this.note, required this.score, required this.titleRanges, required this.body, required this._terms, required this._foldedTerms, required this._titleFolded, required this._hasLatin});

  final NoteItem note;
  final int score;
  final List<(int, int)> titleRanges;

  /// Nội dung mà [bodyRanges] trỏ vào; rỗng với ghi chú khóa (không trích).
  final String body;
  final List<String> _terms, _foldedTerms;
  final bool _titleFolded, _hasLatin;

  /// Chỉ tính khi dòng kết quả được vẽ: toàn văn dài nên không dựng bảng vị trí cho mọi kết quả.
  late final List<(int, int)> bodyRanges = _bodyRanges();

  List<(int, int)> _bodyRanges() {
    if (body.isEmpty) return const [];
    final folded = foldText(body);
    return mergeRanges([for (final t in _foldedTerms) ...findRanges(folded, t)]);
  }

  /// Khớp nhờ bỏ dấu (người dùng gõ không dấu) — giao diện nhắc "đã bỏ dấu".
  late final bool foldedMatch = _hasLatin && (_titleFolded || _bodyFolded());

  bool _bodyFolded() {
    if (body.isEmpty || bodyRanges.isEmpty) return false;
    final lower = body.toLowerCase(), title = note.title.toLowerCase();
    return _terms.any((t) => !title.contains(t.toLowerCase()) && !lower.contains(t.toLowerCase()) && foldPlain(body).contains(foldPlain(t)));
  }
}

/// Tiêu đề và nội dung xem trước đã bỏ dấu của từng ghi chú, nhớ theo chính đối tượng [NoteItem] (Expando nên tự nhả khi ghi chú bị bỏ):
/// mỗi phím gõ không phải bỏ dấu lại 5.000 ghi chú (Q112: phần tốn nhất của lần lọc). Không đổi kết quả.
final _foldedTitles = Expando<Folded>('searchFoldedTitle');
final _foldedPreviews = Expando<Folded>('searchFoldedPreview');

/// Số lần lọc (để test khẳng định di con trỏ, vẽ lại không lọc lại).
@visibleForTesting
int noteSearchRuns = 0, eventSearchRuns = 0;

int _count(String text, String term) {
  var n = 0, i = 0;
  while (n < 20) {
    final at = text.indexOf(term, i);
    if (at < 0) break;
    n++;
    i = at + term.length;
  }
  return n;
}

/// Tìm trong tiêu đề, toàn văn ([bodies]; không có thì đoạn xem trước) và thẻ. Mọi từ khóa phải khớp; điểm: tiêu đề ×3, nội dung ×1, thẻ +2.
/// Ghi chú khóa chỉ khớp tiêu đề. Truy vấn rỗng trả toàn bộ (sau lọc thư mục/thẻ) theo thứ tự gốc.
List<SearchHit> searchNotes(List<NoteItem> notes, String query, {String folder = '', String tag = '', Map<String, String> tagNames = const {}, NoteBodies? bodies}) {
  noteSearchRuns++;
  final terms = queryTerms(query);
  final folded = terms.map((t) => foldText(t).text).toList();
  final foldedTags = {for (final e in tagNames.entries) e.key: foldText(e.value).text};
  final hasLatin = RegExp('[a-zA-Z]').hasMatch(query);
  // Kèm thứ tự gốc ngay trong phần tử: tra bảng băm trong hàm so sánh tốn hàng chục nghìn lần mỗi phím gõ.
  final found = <(SearchHit, int)>[];
  for (final n in notes) {
    if (folder.isNotEmpty && n.folderId != folder) continue;
    if (tag.isNotEmpty && !n.tagIds.contains(tag)) continue;
    final nt = _foldedTitles[n] ??= foldText(n.title);
    final full = n.locked ? null : bodies?.of(n.id);
    final body = n.locked ? '' : (full ?? n.preview);
    final foldedBody = n.locked || terms.isEmpty ? '' : (full != null ? bodies!.foldedOf(n.id) : (_foldedPreviews[n] ??= foldText(n.preview)).text);
    var score = 0, ok = true, titleFolded = false;
    final tr = <(int, int)>[];
    for (var k = 0; k < folded.length; k++) {
      final a = findRanges(nt, folded[k]);
      final b = _count(foldedBody, folded[k]);
      final tg = !n.locked && n.tagIds.any((id) => (foldedTags[id] ?? '').contains(folded[k]));
      if (a.isEmpty && b == 0 && !tg) {
        ok = false;
        break;
      }
      score += a.length * 3 + b + (tg ? 2 : 0);
      tr.addAll(a);
      if (a.isNotEmpty && !n.title.toLowerCase().contains(terms[k].toLowerCase())) titleFolded = true;
    }
    if (terms.isNotEmpty && !ok) continue;
    final hit = SearchHit._(note: n, score: score, titleRanges: mergeRanges(tr), body: body, terms: terms, foldedTerms: folded, titleFolded: titleFolded, hasLatin: hasLatin);
    found.add((hit, found.length));
  }
  // List.sort của Dart không ổn định: cùng điểm thì giữ thứ tự gốc để kết quả không nhảy giữa các lần gõ.
  if (terms.isNotEmpty) {
    found.sort((a, b) {
      final c = b.$1.score.compareTo(a.$1.score);
      return c != 0 ? c : a.$2.compareTo(b.$2);
    });
  }
  return [for (final f in found) f.$1];
}

/// Một kết quả ở tab Sự kiện: [titleRanges] trỏ vào tiêu đề, [locationRanges] vào địa điểm của [event].
class EventHit {
  const EventHit({required this.event, required this.score, required this.titleRanges, required this.locationRanges, required this.foldedMatch});
  final CalendarEvent event;
  final int score;
  final List<(int, int)> titleRanges, locationRanges;
  final bool foldedMatch;
}

/// Tiêu đề và địa điểm đã bỏ dấu của sự kiện, nhớ theo đối tượng (như [_foldedTitles]); lọc từng phím không phải bỏ dấu lại.
final _foldedEventFields = Expando<(Folded, Folded)>('searchEventFolded');

(Folded, Folded) _foldedEvent(CalendarEvent e) => _foldedEventFields[e] ??= (foldText(e.title), foldText(e.location));

DateTime _startOf(CalendarEvent e) => e.startUtc ?? e.startDate!;

/// Tìm trong tiêu đề, địa điểm và tiêu đề ghi chú liên kết ([noteTitles] theo `noteId`) của sự kiện. Mọi từ khóa phải khớp; bỏ dấu, không phân biệt
/// hoa thường (như [searchNotes]). Điểm: tiêu đề x3, địa điểm x1, ghi chú liên kết +1. Truy vấn rỗng trả danh sách rỗng (màn hiện "gõ để tìm").
/// Cùng điểm thì sự kiện gần hôm nay hơn đứng trước ([daysAway], nếu có), rồi sự kiện bắt đầu sớm hơn, rồi theo thứ tự gốc (sắp ổn định).
List<EventHit> searchEvents(List<CalendarEvent> events, String query, {Map<String, String> noteTitles = const {}, int Function(CalendarEvent)? daysAway}) {
  eventSearchRuns++;
  final terms = queryTerms(query);
  if (terms.isEmpty) return const [];
  final folded = terms.map((t) => foldText(t).text).toList();
  // (kết quả, số ngày cách hôm nay, giờ bắt đầu, thứ tự gốc): tính sẵn để hàm so sánh không phải tính hay tra lại.
  final found = <(EventHit, int, DateTime, int)>[];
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
    found.add((hit, daysAway?.call(e) ?? 0, _startOf(e), found.length));
  }
  found.sort((a, b) {
    var c = b.$1.score.compareTo(a.$1.score);
    if (c == 0) c = a.$2.compareTo(b.$2);
    if (c == 0) c = a.$3.compareTo(b.$3);
    return c != 0 ? c : a.$4.compareTo(b.$4);
  });
  return [for (final f in found) f.$1];
}
