// Thay thế trong một khối chữ của ghi chú (SCR-EDIT-FIND, Q268). Logic thuần.

import 'inline_spans.dart';

/// Thay các khoảng [ranges] (theo thứ tự, không chồng nhau, chỉ số UTF-16 của [text]) bằng [replacement]. Định dạng của chữ xung quanh giữ
/// nguyên (dời theo); chữ thay vào mang định dạng của ký tự đầu tiên bị thay.
({String text, List<StyleSpan> spans}) replaceRanges(String text, List<StyleSpan> spans, List<(int, int)> ranges, String replacement) {
  final out = StringBuffer();
  final flags = <StyleSpan>[];
  var from = 0;
  void copy(int a, int b) {
    for (var i = a; i < b; i++) {
      final f = styleFlagsAt(spans, i);
      if (f != 0) flags.add(StyleSpan(out.length, out.length + 1, f));
      out.write(text[i]);
    }
  }

  for (final (a, b) in ranges) {
    copy(from, a);
    final f = styleFlagsAt(spans, a);
    if (f != 0 && replacement.isNotEmpty) flags.add(StyleSpan(out.length, out.length + replacement.length, f));
    out.write(replacement);
    from = b;
  }
  copy(from, text.length);
  final result = out.toString();
  return (text: result, spans: normalizeSpans(flags, result.length));
}
