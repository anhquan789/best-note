import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Hai chữ Nhật (kana, kanji) là một nhãn thật như 保存, 削除: vẫn phải hiện đủ, không được coi là hình vẽ.
final _glyph = RegExp(r'^(\S|[^\s\u3040-\u30FF\u4E00-\u9FFF]{2})$');

/// Mọi đoạn chữ trong [root] không hiện đủ (quá số dòng, hoặc bị ép thấp hơn chữ), trừ chữ người dùng đặt trong [userText] (được rút gọn)
/// , chữ 1–2 ký tự (số trong bánh xe chọn giờ, chữ cái đại diện, hình ●▲ trong ô tròn/ô vuông cố định: hình vẽ, đã có tên cho trình đọc màn hình)
/// và gợi ý/nhãn của ô nhập MỘT dòng (gõ vào là mất, cắt bằng dấu … là chủ ý).
List<String> cutTexts(WidgetTester tester, Finder root, [List<String> userText = const []]) {
  final hints = <String>[
    for (final f in tester.widgetList<TextField>(find.descendant(of: root, matching: find.byType(TextField), skipOffstage: false)))
      if ((f.maxLines ?? 1) == 1) ...[f.decoration?.hintText ?? '', f.decoration?.labelText ?? ''],
  ].where((h) => h.isNotEmpty).toList();
  final cut = <String>[];
  void visit(RenderObject o) {
    if (o is RenderParagraph && o.hasSize) {
      final text = o.text.toPlainText();
      final short = o.size.height + .5 < o.getMaxIntrinsicHeight(o.size.width);
      if ((o.didExceedMaxLines || short) && !_glyph.hasMatch(text) && !userText.any(text.contains) && !hints.any(text.contains)) cut.add(text);
    }
    o.visitChildren(visit);
  }

  for (final e in root.evaluate()) {
    visit(e.renderObject!);
  }
  return cut;
}
