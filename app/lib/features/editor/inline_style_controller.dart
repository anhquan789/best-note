import 'package:flutter/material.dart';

import '../../core/utils/inline_spans.dart';

/// Ô nhập của một khối có định dạng chữ trong dòng (Q121): vẽ đậm/nghiêng/gạch chân theo [spans] và tự dời/cắt [spans] theo chữ mỗi khi chữ đổi
/// (gõ, xóa, dán, bộ gõ thay chữ). Không đổi con trỏ hay vùng chọn.
class InlineStyleController extends TextEditingController {
  InlineStyleController({super.text, List<StyleSpan> spans = const []}) : _spans = normalizeSpans(spans, text?.length ?? 0);

  List<StyleSpan> _spans;

  List<StyleSpan> get spans => _spans;

  /// Đặt lại định dạng (đã ở dạng chuẩn hoặc sẽ được chuẩn hóa theo chữ hiện tại) và vẽ lại.
  set spans(List<StyleSpan> v) {
    _spans = normalizeSpans(v, text.length);
    notifyListeners();
  }

  @override
  set value(TextEditingValue newValue) {
    if (newValue.text != text && _spans.isNotEmpty) _spans = adjustSpansForEdit(_spans, text, newValue.text);
    super.value = newValue;
  }

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    final t = text;
    final comp = withComposing && value.composing.isValid && !value.composing.isCollapsed ? value.composing : TextRange.empty;
    if (_spans.isEmpty && comp.isCollapsed) return super.buildTextSpan(context: context, style: style, withComposing: withComposing);
    // Cắt chữ tại mọi ranh giới của đoạn định dạng và của vùng đang soạn dở rồi dựng từng mẩu.
    final cuts = <int>{0, t.length};
    for (final s in _spans) {
      cuts..add(s.start.clamp(0, t.length))..add(s.end.clamp(0, t.length));
    }
    if (!comp.isCollapsed) cuts..add(comp.start.clamp(0, t.length))..add(comp.end.clamp(0, t.length));
    final sorted = cuts.toList()..sort();
    final children = <TextSpan>[];
    for (var i = 0; i + 1 < sorted.length; i++) {
      final a = sorted[i], b = sorted[i + 1];
      if (a == b) continue;
      final f = styleFlagsAt(_spans, a);
      final composing = !comp.isCollapsed && a >= comp.start && b <= comp.end;
      final underline = f & styleUnderline != 0 || composing;
      children.add(TextSpan(
        text: t.substring(a, b),
        style: TextStyle(
          fontWeight: f & styleBold != 0 ? FontWeight.w700 : null,
          fontStyle: f & styleItalic != 0 ? FontStyle.italic : null,
          decoration: underline ? TextDecoration.underline : null,
        ),
      ));
    }
    return TextSpan(style: style, children: children);
  }
}
