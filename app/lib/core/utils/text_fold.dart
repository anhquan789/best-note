// Chuẩn hóa văn bản để so khớp: bỏ dấu tiếng Việt (kể cả dấu rời dạng NFD), đ→d, hạ chữ, toàn chiều → bán chiều.
// Dùng chung cho tìm kiếm ghi chú, Cài đặt, Thành viên (giống `fold` của prototype).

import 'dart:typed_data';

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

/// Chỉ hạ chữ và đổi toàn chiều → bán chiều, GIỮ dấu: dùng khi thay thế, để "ban" không khớp "bạn".
String _lowerRune(int rune) => String.fromCharCode(rune >= 0xFF01 && rune <= 0xFF5E ? rune - 0xFEE0 : (rune == 0x3000 ? 0x20 : rune)).toLowerCase();

Folded foldText(String s, {bool keepMarks = false}) {
  final out = StringBuffer();
  final starts = <int>[], ends = <int>[];
  var pos = 0;
  for (final rune in s.runes) {
    final len = rune > 0xFFFF ? 2 : 1;
    final c = keepMarks ? _lowerRune(rune) : _foldRune(rune);
    out.write(c);
    for (var j = 0; j < c.length; j++) {
      starts.add(pos);
      ends.add(pos + len);
    }
    pos += len;
  }
  return Folded(out.toString(), starts, ends);
}

/// Đơn vị UTF-16 → đơn vị đã chuẩn hóa; 0 = chưa tính, hoặc kết quả không phải đúng một đơn vị (đi đường chậm).
final _unitCache = Uint16List(0x10000);

/// Như [foldText] nhưng chỉ lấy chữ (không bảng vị trí): dùng để lọc nhanh trên văn bản dài, cần tô sáng mới gọi [foldText].
String foldPlain(String s) {
  var out = Uint16List(s.length);
  var n = 0;
  for (var i = 0; i < s.length; i++) {
    final u = s.codeUnitAt(i);
    final hit = _unitCache[u];
    if (hit != 0 && n < out.length) {
      out[n++] = hit;
      continue;
    }
    var rune = u;
    if (u & 0xFC00 == 0xD800 && i + 1 < s.length && s.codeUnitAt(i + 1) & 0xFC00 == 0xDC00) {
      rune = 0x10000 + ((u & 0x3FF) << 10) + (s.codeUnitAt(++i) & 0x3FF);
    }
    final c = _foldRune(rune);
    if (rune <= 0xFFFF && c.length == 1) _unitCache[u] = c.codeUnitAt(0);
    if (n + c.length > out.length) out = Uint16List(out.length * 2 + c.length)..setRange(0, n, out);
    for (var j = 0; j < c.length; j++) {
      out[n++] = c.codeUnitAt(j);
    }
  }
  return String.fromCharCodes(out, 0, n);
}
