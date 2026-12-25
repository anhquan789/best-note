// Chuẩn hóa văn bản để so khớp: bỏ dấu tiếng Việt (kể cả dấu rời dạng NFD), đ→d, hạ chữ, toàn chiều → bán chiều.
// Dùng chung cho tìm kiếm ghi chú, Cài đặt, Thành viên (giống `fold` của prototype).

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

/// Kết quả chuẩn hóa nhớ theo ký tự: văn bản dài lặp lại ít ký tự khác nhau nên chỉ tính mỗi ký tự một lần.
final _runeCache = <int, String>{};

String _foldRune(int rune) => _runeCache[rune] ??= _foldRuneRaw(rune);

/// Bỏ dấu tiếng Việt, đ→d, hạ chữ, toàn chiều → bán chiều (giống `fold` của prototype).
String _foldRuneRaw(int rune) {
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

/// Như [foldText] nhưng chỉ lấy chữ (không bảng vị trí): dùng để lọc nhanh trên văn bản dài, cần tô sáng mới gọi [foldText].
String foldPlain(String s) {
  final out = StringBuffer();
  for (final rune in s.runes) {
    out.write(_foldRune(rune));
  }
  return out.toString();
}
