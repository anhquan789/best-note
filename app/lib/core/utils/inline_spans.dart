import 'dart:convert';

/// Q121: định dạng chữ trong dòng (in đậm, nghiêng, gạch chân). Mỗi khối có danh sách [StyleSpan] trên chuỗi UTF-16 của chính khối;
/// danh sách luôn ở dạng chuẩn ([normalizeSpans]): theo thứ tự, không chồng nhau, mỗi đoạn có ít nhất một cờ, đoạn kề nhau cùng cờ đã gộp.
const styleBold = 1, styleItalic = 2, styleUnderline = 4;
const _allFlags = styleBold | styleItalic | styleUnderline;

class StyleSpan {
  const StyleSpan(this.start, this.end, this.flags);

  /// Vị trí [start, end) trong chuỗi của khối.
  final int start, end;
  final int flags;

  @override
  bool operator ==(Object other) => other is StyleSpan && other.start == start && other.end == end && other.flags == flags;

  @override
  int get hashCode => Object.hash(start, end, flags);

  @override
  String toString() => 'StyleSpan($start, $end, $flags)';
}

/// Đưa danh sách đoạn về dạng chuẩn cho chuỗi dài [length]: cắt vào [0, length], bỏ đoạn rỗng hoặc không cờ, tách chỗ chồng nhau (cộng cờ), gộp đoạn kề cùng cờ.
List<StyleSpan> normalizeSpans(Iterable<StyleSpan> spans, int length) {
  final flags = List<int>.filled(length < 0 ? 0 : length, 0);
  for (final sp in spans) {
    final f = sp.flags & _allFlags;
    if (f == 0) continue;
    final a = sp.start < 0 ? 0 : sp.start, b = sp.end > length ? length : sp.end;
    for (var k = a; k < b; k++) {
      flags[k] |= f;
    }
  }
  return _fromFlags(flags);
}

List<StyleSpan> _fromFlags(List<int> flags) {
  final out = <StyleSpan>[];
  var i = 0;
  while (i < flags.length) {
    if (flags[i] == 0) {
      i++;
      continue;
    }
    var j = i + 1;
    while (j < flags.length && flags[j] == flags[i]) {
      j++;
    }
    out.add(StyleSpan(i, j, flags[i]));
    i = j;
  }
  return out;
}

List<int> _toFlags(List<StyleSpan> spans, int length) {
  final flags = List<int>.filled(length, 0);
  for (final sp in spans) {
    final a = sp.start < 0 ? 0 : sp.start, b = sp.end > length ? length : sp.end;
    for (var k = a; k < b; k++) {
      flags[k] |= sp.flags & _allFlags;
    }
  }
  return flags;
}

/// Mọi ký tự trong [start, end) đều có cờ [flag]. Vùng rỗng thì sai.
bool rangeHasStyle(List<StyleSpan> spans, int start, int end, int flag) {
  if (end <= start) return false;
  for (var k = start; k < end; k++) {
    if (styleFlagsAt(spans, k) & flag != flag) return false;
  }
  return true;
}

/// Cờ của ký tự ở vị trí [index] (0 nếu không có định dạng).
int styleFlagsAt(List<StyleSpan> spans, int index) {
  var f = 0;
  for (final sp in spans) {
    if (index >= sp.start && index < sp.end) f |= sp.flags;
  }
  return f;
}

/// Bật/tắt [flag] cho vùng [start, end) (vùng ngược được đảo lại): cả vùng đã có kiểu thì bỏ, ngược lại thì áp cho cả vùng. Vùng rỗng không đổi gì.
List<StyleSpan> toggleStyle(List<StyleSpan> spans, int start, int end, int flag, int length) {
  var a = start, b = end;
  if (a > b) {
    a = end;
    b = start;
  }
  a = a.clamp(0, length);
  b = b.clamp(0, length);
  if (b <= a) return normalizeSpans(spans, length);
  final flags = _toFlags(spans, length);
  final remove = rangeHasStyle(spans, a, b, flag);
  for (var k = a; k < b; k++) {
    flags[k] = remove ? flags[k] & ~flag : flags[k] | flag;
  }
  return _fromFlags(flags);
}

/// Dời/cắt các đoạn sau một lần sửa chữ ([oldText] thành [newText]; vùng sửa là phần khác nhau giữa đầu và cuối chung). Gõ tiếp ngay sau một đoạn thì kế thừa kiểu của đoạn đó.
List<StyleSpan> adjustSpansForEdit(List<StyleSpan> spans, String oldText, String newText) {
  if (oldText == newText) return normalizeSpans(spans, newText.length);
  var p = 0;
  final maxP = oldText.length < newText.length ? oldText.length : newText.length;
  while (p < maxP && oldText.codeUnitAt(p) == newText.codeUnitAt(p)) {
    p++;
  }
  var suffix = 0;
  while (suffix < oldText.length - p && suffix < newText.length - p && oldText.codeUnitAt(oldText.length - 1 - suffix) == newText.codeUnitAt(newText.length - 1 - suffix)) {
    suffix++;
  }
  final oldEnd = oldText.length - suffix; // hết vùng bị thay trong chuỗi cũ
  final ins = newText.length - suffix - p; // độ dài phần chèn vào
  final delta = newText.length - oldText.length;
  final removed = oldEnd - p;
  final out = <StyleSpan>[];
  for (final sp in spans) {
    final a = sp.start, b = sp.end;
    if (b <= p) {
      // Trước vùng sửa; gõ chèn đúng cuối đoạn thì kế thừa kiểu.
      out.add(b == p && a < p && removed == 0 && ins > 0 ? StyleSpan(a, b + ins, sp.flags) : sp);
    } else if (a >= oldEnd) {
      out.add(StyleSpan(a + delta, b + delta, sp.flags));
    } else if (a < p && b > oldEnd) {
      out.add(StyleSpan(a, b + delta, sp.flags));
    } else if (a < p) {
      out.add(StyleSpan(a, p, sp.flags));
    } else if (b > oldEnd) {
      out.add(StyleSpan(p + ins, b + delta, sp.flags));
    }
  }
  return normalizeSpans(out, newText.length);
}

/// Lưu thành chuỗi JSON `[[bắt đầu, kết thúc, cờ], ...]`; không có định dạng thì chuỗi rỗng.
String encodeSpans(List<StyleSpan> spans) => spans.isEmpty ? '' : jsonEncode([for (final s in spans) [s.start, s.end, s.flags]]);

/// Đọc chuỗi đã lưu cho khối có chữ dài [length]; dữ liệu hỏng hoặc rỗng cho danh sách rỗng, mục sai bị bỏ.
List<StyleSpan> decodeSpans(String raw, int length) {
  if (raw.isEmpty) return const [];
  try {
    final j = jsonDecode(raw);
    if (j is! List) return const [];
    final out = <StyleSpan>[];
    for (final e in j) {
      if (e is List && e.length == 3 && e[0] is int && e[1] is int && e[2] is int) out.add(StyleSpan(e[0] as int, e[1] as int, (e[2] as int) & _allFlags));
    }
    return normalizeSpans(out, length);
  } catch (_) {
    return const [];
  }
}

// ---- Markdown: **đậm**, *nghiêng*, <u>gạch chân</u>; ký tự `\`, `*`, `<` trong chữ được thoát bằng `\`. ----

String _escape(String s) => s.replaceAll('\\', r'\\').replaceAll('*', r'\*').replaceAll('<', r'\<');

/// Chữ của khối kèm định dạng ở dạng Markdown. Khoảng trắng ở đầu/cuối vùng định dạng được đưa ra ngoài dấu (Markdown không nhận `** a**`).
String inlineToMarkdown(String text, List<StyleSpan> spans) {
  final flags = _toFlags(spans, text.length);
  final out = StringBuffer();
  var i = 0;
  while (i < text.length) {
    var j = i + 1;
    while (j < text.length && flags[j] == flags[i]) {
      j++;
    }
    final seg = text.substring(i, j);
    final f = flags[i];
    if (f == 0) {
      out.write(_escape(seg));
    } else {
      final lead = seg.length - seg.trimLeft().length, trail = seg.length - seg.trimRight().length;
      if (lead == seg.length) {
        out.write(seg);
      } else {
        final core = _escape(seg.substring(lead, seg.length - trail));
        final marks = '${f & styleItalic != 0 ? '*' : ''}${f & styleBold != 0 ? '**' : ''}';
        final wrapped = '$marks$core${marks.split('').reversed.join()}';
        out.write(seg.substring(0, lead));
        out.write(f & styleUnderline != 0 ? '<u>$wrapped</u>' : wrapped);
        out.write(seg.substring(seg.length - trail));
      }
    }
    i = j;
  }
  return out.toString();
}

/// Ngược lại của [inlineToMarkdown]. Dấu mở không có dấu đóng tương ứng được coi là chữ thường.
({String text, List<StyleSpan> spans}) markdownToInline(String md) {
  // Bước 1: tách thành các token (chữ, dấu mở/đóng) để biết dấu nào có cặp.
  final toks = <(String kind, String value)>[];
  final lit = StringBuffer();
  void flush() {
    if (lit.isNotEmpty) {
      toks.add(('t', lit.toString()));
      lit.clear();
    }
  }

  var i = 0;
  while (i < md.length) {
    final c = md[i];
    if (c == '\\' && i + 1 < md.length) {
      lit.write(md[i + 1]);
      i += 2;
    } else if (md.startsWith('<u>', i)) {
      flush();
      toks.add(('u', '<u>'));
      i += 3;
    } else if (md.startsWith('</u>', i)) {
      flush();
      toks.add(('u', '</u>'));
      i += 4;
    } else if (md.startsWith('**', i)) {
      flush();
      toks.add(('b', '**'));
      i += 2;
    } else if (c == '*') {
      flush();
      toks.add(('i', '*'));
      i++;
    } else {
      lit.write(c);
      i++;
    }
  }
  flush();
  // Bước 2: dấu chỉ là dấu thật khi có cặp (mở rồi đóng cùng loại); còn lại là chữ.
  final isMark = List<bool>.filled(toks.length, false);
  for (final kind in ['b', 'i', 'u']) {
    final idx = [for (var k = 0; k < toks.length; k++) if (toks[k].$1 == kind) k];
    if (kind == 'u') {
      final stack = <int>[];
      for (final k in idx) {
        if (toks[k].$2 == '<u>') {
          stack.add(k);
        } else if (stack.isNotEmpty) {
          isMark[stack.removeLast()] = true;
          isMark[k] = true;
        }
      }
    } else {
      for (var m = 0; m + 1 < idx.length; m += 2) {
        isMark[idx[m]] = true;
        isMark[idx[m + 1]] = true;
      }
    }
  }
  // Bước 3: dựng chữ và cờ từng ký tự.
  final text = StringBuffer();
  final flags = <int>[];
  var cur = 0;
  for (var k = 0; k < toks.length; k++) {
    final (kind, value) = toks[k];
    if (kind != 't' && isMark[k]) {
      cur ^= switch (kind) { 'b' => styleBold, 'i' => styleItalic, _ => styleUnderline };
    } else {
      text.write(value);
      for (var x = 0; x < value.length; x++) {
        flags.add(cur);
      }
    }
  }
  return (text: text.toString(), spans: _fromFlags(flags));
}
