// Tìm trong một ghi chú (SCR-NOTE-FIND, Gói WP-03). Logic thuần: tìm theo khối, nhảy giữa kết quả.

import 'search_ranges.dart';
import 'text_fold.dart';

/// Một đoạn chữ để tìm: cả khối, hoặc một ô của bảng ([row], [col]; -1 = không phải ô).
class FindBlock {
  const FindBlock(this.id, this.text, {this.row = -1, this.col = -1});
  final String id, text;
  final int row, col;
}

/// Một chỗ khớp: khối [blockId], khoảng [start, end) trong chữ của khối, hoặc của ô ([row], [col]) nếu là bảng.
class FindMatch {
  const FindMatch(this.blockId, this.start, this.end, {this.row = -1, this.col = -1});
  final String blockId;
  final int start, end, row, col;

  bool get inCell => row >= 0;
}

/// Các chỗ khớp của [query] theo thứ tự khối rồi vị trí. Mặc định bỏ dấu, không phân biệt hoa/thường, toàn/bán chiều (như tìm ghi chú);
/// [keepMarks] = như mặc định nhưng phải đúng dấu (dùng khi thay thế); [matchCase] = so khớp nguyên văn (phân biệt hoa/thường và dấu). Tối đa [limit] kết quả.
List<FindMatch> findInNote(List<FindBlock> blocks, String query, {bool matchCase = false, bool keepMarks = false, int limit = 500}) {
  if (query.isEmpty) return const [];
  final term = matchCase ? query : foldText(query, keepMarks: keepMarks).text;
  if (term.isEmpty) return const [];
  final out = <FindMatch>[];
  for (final b in blocks) {
    if (out.length >= limit) break;
    final room = limit - out.length;
    final ranges = matchCase ? _exact(b.text, term, room) : findRanges(foldText(b.text, keepMarks: keepMarks), term, limit: room);
    for (final r in ranges) {
      // Dấu rời (NFD) ngay sau chỗ khớp thuộc về chữ cuối: "ba" không khớp "bạ".
      if (keepMarks && r.$2 < b.text.length && _isCombining(b.text.codeUnitAt(r.$2))) continue;
      out.add(FindMatch(b.id, r.$1, r.$2, row: b.row, col: b.col));
    }
  }
  return out;
}

bool _isCombining(int unit) => unit >= 0x0300 && unit <= 0x036F;

List<(int, int)> _exact(String text, String term, int limit) {
  final out = <(int, int)>[];
  var i = 0;
  while (out.length < limit) {
    final idx = text.indexOf(term, i);
    if (idx < 0) break;
    out.add((idx, idx + term.length));
    i = idx + term.length;
  }
  return out;
}

/// Chỉ số kết quả kế tiếp ([delta] = +1) hoặc trước ([delta] = -1), vòng tròn; 0 khi không có kết quả.
int stepMatch(int current, int count, int delta) => count <= 0 ? 0 : ((current + delta) % count + count) % count;
