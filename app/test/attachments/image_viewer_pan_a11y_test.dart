import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';
import 'note_images_page_test.dart' show openViewer, pump, tapKey, unmount;

/// Q317: ảnh đã phóng to chỉ xem phần khác bằng cách kéo; thêm thao tác cho trình đọc màn hình và công tắc.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('phóng to thì có bốn thao tác dịch ảnh, không vượt mép; ở 100% thì không có', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    await openViewer(tester, 'bang-trang.jpg');
    final actionable = find.semantics.byAction(SemanticsAction.customAction);
    expect(actionable.evaluate(), isEmpty);

    await tapKey(tester, 'iv-zin');
    await tapKey(tester, 'iv-zin'); // 200%
    final viewer = tester.widget<InteractiveViewer>(find.byType(InteractiveViewer));
    final size = tester.getSize(find.byType(InteractiveViewer));
    Offset at() {
      final v = viewer.transformationController!.value.getTranslation();
      return Offset(v.x, v.y);
    }

    Future<void> act(String label) async {
      tester.semantics.customAction(actionable, CustomSemanticsAction(label: label));
      await tester.pump();
    }

    expect(at(), Offset.zero);
    await act('Xem phần bên phải');
    expect(at(), Offset(-size.width / 2, 0));
    await act('Xem phần bên phải');
    await act('Xem phần bên phải');
    expect(at(), Offset(-size.width, 0), reason: 'mép phải');
    await act('Xem phần phía dưới');
    expect(at(), Offset(-size.width, -size.height / 2));
    await act('Xem phần bên trái');
    await act('Xem phần phía trên');
    await act('Xem phần phía trên');
    expect(at(), Offset(-size.width / 2, 0));

    await tapKey(tester, 'iv-zout');
    await tapKey(tester, 'iv-zout');
    expect(actionable.evaluate(), isEmpty);
    handle.dispose();
    await unmount(tester);
  });
}
