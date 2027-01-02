import 'text_fold.dart';

/// Các khoảng [bắt đầu, kết thúc) trong văn bản gốc khớp với [term] (đã chuẩn hóa), tối đa [limit] (mặc định 20).
List<(int, int)> findRanges(Folded f, String term, {int limit = 20}) {
  if (term.isEmpty) return const [];
  final out = <(int, int)>[];
  var i = 0;
  while (out.length < limit) {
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
