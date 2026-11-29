import '../../data/models/note.dart';

/// Văn bản đã chuẩn hóa kèm ánh xạ về vị trí gốc để tô sáng đúng chỗ.
class Folded {
  const Folded(this.text, this.map);
  final String text;
  final List<int> map;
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
String _foldChar(String ch) {
  final lower = ch.toLowerCase();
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
  final map = <int>[];
  for (var i = 0; i < s.length; i++) {
    final c = _foldChar(s[i]);
    for (var j = 0; j < c.length; j++) {
      out.write(c[j]);
      map.add(i);
    }
  }
  return Folded(out.toString(), map);
}

/// Các khoảng [bắt đầu, kết thúc) trong văn bản gốc khớp với [term] (đã chuẩn hóa), tối đa 20.
List<(int, int)> findRanges(Folded f, String term) {
  if (term.isEmpty) return const [];
  final out = <(int, int)>[];
  var i = 0;
  while (out.length < 20) {
    final idx = f.text.indexOf(term, i);
    if (idx < 0) break;
    out.add((f.map[idx], f.map[idx + term.length - 1] + 1));
    i = idx + (term.isEmpty ? 1 : term.length);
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
List<SearchHit> searchNotes(List<NoteItem> notes, String query, {String folder = '', String tag = ''}) {
  final terms = queryTerms(query);
  final folded = terms.map((t) => foldText(t).text).toList();
  final hits = <SearchHit>[];
  for (final n in notes) {
    if (folder.isNotEmpty && n.folder != folder) continue;
    if (tag.isNotEmpty && !n.tags.contains(tag)) continue;
    final nt = foldText(n.title), nb = foldText(n.preview);
    var score = 0, ok = true, fold = false;
    final tr = <(int, int)>[], br = <(int, int)>[];
    for (var k = 0; k < folded.length; k++) {
      final a = findRanges(nt, folded[k]), b = findRanges(nb, folded[k]);
      final tg = n.tags.any((g) => foldText(g).text.contains(folded[k]));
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
    hits.add(SearchHit(note: n, score: score, titleRanges: mergeRanges(tr), bodyRanges: mergeRanges(br), foldedMatch: fold && RegExp('[a-zA-Z]').hasMatch(query)));
  }
  if (terms.isNotEmpty) hits.sort((a, b) => b.score.compareTo(a.score));
  return hits;
}

/// Đoạn trích quanh chỗ khớp đầu tiên; khoảng tô sáng được dịch theo đoạn trích.
({String text, List<(int, int)> ranges}) snippet(String body, List<(int, int)> ranges) {
  if (ranges.isEmpty) return (text: body.length > 90 ? body.substring(0, 90) : body, ranges: const []);
  final a = (ranges.first.$1 - 24).clamp(0, body.length);
  final b = (a + 96).clamp(0, body.length);
  final pre = a > 0 ? 1 : 0;
  final text = '${pre == 1 ? '…' : ''}${body.substring(a, b)}${b < body.length ? '…' : ''}';
  final r = <(int, int)>[
    for (final x in ranges)
      if (x.$1 >= a && x.$1 < b) (x.$1 - a + pre, (x.$2 < b ? x.$2 : b) - a + pre),
  ];
  return (text: text, ranges: r);
}
