import '../../data/models/note.dart';

/// Văn bản đã chuẩn hóa kèm ánh xạ về ranh giới ký tự trong văn bản gốc (đơn vị UTF-16 của String)
/// để tô sáng đúng chỗ và không bao giờ cắt giữa cặp thay thế (emoji, chữ Hán hiếm như 𠮷).
class Folded {
  const Folded(this.text, this.starts, this.ends);
  final String text;

  /// Với mỗi đơn vị UTF-16 của [text]: vị trí bắt đầu / kết thúc (loại trừ) của ký tự gốc sinh ra nó.
  final List<int> starts, ends;
}

const _accents = {
  'a': 'àáạảãâầấậẩẫăằắặẳẵ',
  'e': 'èéẹẻẽêềếệểễ',
  'i': 'ìíịỉĩ',
  'o': 'òóọỏõôồốộổỗơờớợởỡ',
  'u': 'ùúụủũưừứựửữ',
  'y': 'ỳýỵỷỹ',
  'd': 'đ',
};
final Map<int, String> _fold = {
  for (final e in _accents.entries) for (final r in e.value.runes) r: e.key,
};

/// Bỏ dấu tiếng Việt, đ→d, hạ chữ, toàn chiều → bán chiều (giống `fold` của prototype).
String _foldRune(int rune) {
  final lower = String.fromCharCode(rune).toLowerCase();
  final b = StringBuffer();
  for (final r in lower.runes) {
    if (r >= 0x0300 && r <= 0x036F) continue; // dấu rời (chuỗi NFD)
    if (r >= 0xFF01 && r <= 0xFF5E) {
      b.writeCharCode(r - 0xFEE0);
    } else if (r == 0x3000) {
      b.write(' ');
    } else {
      b.write(_fold[r] ?? String.fromCharCode(r));
    }
  }
  return b.toString();
}

Folded foldText(String s) {
  final out = StringBuffer();
  final starts = <int>[], ends = <int>[];
  var pos = 0;
  for (final rune in s.runes) {
    final len = rune > 0xFFFF ? 2 : 1;
    final c = _foldRune(rune);
    out.write(c);
    for (var j = 0; j < c.length; j++) {
      starts.add(pos);
      ends.add(pos + len);
    }
    pos += len;
  }
  return Folded(out.toString(), starts, ends);
}

/// Các khoảng [bắt đầu, kết thúc) trong văn bản gốc khớp với [term] (đã chuẩn hóa), tối đa 20.
List<(int, int)> findRanges(Folded f, String term) {
  if (term.isEmpty) return const [];
  final out = <(int, int)>[];
  var i = 0;
  while (out.length < 20) {
    final idx = f.text.indexOf(term, i);
    if (idx < 0) break;
    out.add((f.starts[idx], f.ends[idx + term.length - 1]));
    i = idx + term.length;
  }
  return out;
}

/// Gộp các khoảng chồng nhau.
List<(int, int)> mergeRanges(List<(int, int)> r) {
  if (r.isEmpty) return const [];
  final s = [...r]..sort((a, b) => a.$1.compareTo(b.$1));
  final m = <(int, int)>[];
  var c = s.first;
  for (final x in s.skip(1)) {
    if (x.$1 <= c.$2) {
      c = (c.$1, x.$2 > c.$2 ? x.$2 : c.$2);
    } else {
      m.add(c);
      c = x;
    }
  }
  return [...m, c];
}

List<String> queryTerms(String q) => q.split(RegExp(r'[\s　]+')).where((s) => s.isNotEmpty).toList();

class SearchHit {
  const SearchHit({required this.note, required this.score, required this.titleRanges, required this.bodyRanges, required this.foldedMatch});
  final NoteItem note;
  final int score;
  final List<(int, int)> titleRanges, bodyRanges;

  /// Khớp nhờ bỏ dấu (người dùng gõ không dấu) — giao diện nhắc "đã bỏ dấu".
  final bool foldedMatch;
}

/// Tìm trong tiêu đề, nội dung xem trước và thẻ. Mọi từ khóa phải khớp; điểm: tiêu đề ×3, nội dung ×1, thẻ +2.
/// Truy vấn rỗng trả toàn bộ (sau lọc thư mục/thẻ) theo thứ tự gốc.
List<SearchHit> searchNotes(List<NoteItem> notes, String query, {String folder = '', String tag = '', Map<String, String> tagNames = const {}}) {
  final terms = queryTerms(query);
  final folded = terms.map((t) => foldText(t).text).toList();
  final hits = <SearchHit>[];
  final order = <SearchHit, int>{};
  for (final n in notes) {
    if (folder.isNotEmpty && n.folderId != folder) continue;
    if (tag.isNotEmpty && !n.tagIds.contains(tag)) continue;
    final nt = foldText(n.title), nb = foldText(n.preview);
    var score = 0, ok = true, fold = false;
    final tr = <(int, int)>[], br = <(int, int)>[];
    for (var k = 0; k < folded.length; k++) {
      final a = findRanges(nt, folded[k]), b = findRanges(nb, folded[k]);
      final tg = n.tagIds.any((id) => foldText(tagNames[id] ?? '').text.contains(folded[k]));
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

/// Đoạn trích quanh chỗ khớp đầu tiên; khoảng tô sáng được dịch theo đoạn trích.
({String text, List<(int, int)> ranges}) snippet(String body, List<(int, int)> ranges) {
  if (ranges.isEmpty) {
    var e = body.length > 90 ? 90 : body.length;
    if (e < body.length && body.codeUnitAt(e) >= 0xDC00 && body.codeUnitAt(e) <= 0xDFFF) e++;
    return (text: body.substring(0, e), ranges: const []);
  }
  bool low(int i) => i > 0 && i < body.length && body.codeUnitAt(i) >= 0xDC00 && body.codeUnitAt(i) <= 0xDFFF;
  var a = (ranges.first.$1 - 24).clamp(0, body.length);
  if (low(a)) a--; // không cắt giữa cặp thay thế
  var b = (a + 96).clamp(0, body.length);
  if (low(b)) b++;
  final pre = a > 0 ? 1 : 0;
  final text = '${pre == 1 ? '…' : ''}${body.substring(a, b)}${b < body.length ? '…' : ''}';
  final r = <(int, int)>[
    for (final x in ranges)
      if (x.$1 >= a && x.$1 < b) (x.$1 - a + pre, (x.$2 < b ? x.$2 : b) - a + pre),
  ];
  return (text: text, ranges: r);
}
