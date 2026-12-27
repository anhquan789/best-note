import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mọi đoạn chữ trong [root] không hiện đủ (quá số dòng, hoặc bị ép thấp hơn chữ), trừ chữ người dùng đặt trong [userText] (được rút gọn).
List<String> cutTexts(WidgetTester tester, Finder root, [List<String> userText = const []]) {
  final cut = <String>[];
  void visit(RenderObject o) {
    if (o is RenderParagraph && o.hasSize) {
      final text = o.text.toPlainText();
      final short = o.size.height + .5 < o.getMaxIntrinsicHeight(o.size.width);
      if ((o.didExceedMaxLines || short) && !userText.any(text.contains)) cut.add(text);
    }
    o.visitChildren(visit);
  }

  for (final e in root.evaluate()) {
    visit(e.renderObject!);
  }
  return cut;
}
