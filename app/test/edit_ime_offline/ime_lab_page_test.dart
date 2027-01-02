import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/widgets/app_widgets.dart';
import 'package:best_note/features/settings/ime_lab_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';
import 'support.dart';

TextEditingController ctrl(WidgetTester t) => t.widget<TextField>(find.byKey(const Key('ime-field'))).controller!;

/// SCR-EDIT-IME
void main() {
  setUpAll(loadTestFonts);

  testWidgets('đang soạn → nhật ký ghi vùng soạn; soạn xong → ghi đã chốt', (tester) async {
    await openPage(tester, const ImeLabPage());
    await tester.tap(find.byKey(const Key('ime-field')));
    await tester.pump();
    tester.testTextInput.updateEditingValue(const TextEditingValue(text: 'tiế', selection: TextSelection.collapsed(offset: 3), composing: TextRange(start: 0, end: 3)));
    await tester.pump();
    expect(find.text('Đang soạn [0–3]'), findsOneWidget);
    tester.testTextInput.updateEditingValue(const TextEditingValue(text: 'tiếng', selection: TextSelection.collapsed(offset: 5)));
    await tester.pump();
    expect(find.text('Soạn xong, chữ đã chốt'), findsOneWidget);
    expect(find.byKey(const Key('ime-log-empty')), findsNothing);
  });

  testWidgets('"Linh gõ chen vào trước": chữ chèn phía trước, vùng đang soạn dời đúng và vẫn là vùng soạn', (tester) async {
    await openPage(tester, const ImeLabPage());
    await tester.tap(find.byKey(const Key('ime-field')));
    await tester.pump();
    tester.testTextInput.updateEditingValue(const TextEditingValue(text: 'tiế', selection: TextSelection.collapsed(offset: 3), composing: TextRange(start: 0, end: 3)));
    await tester.pump();
    await tapKey(tester, 'ime-insert');
    final v = ctrl(tester).value;
    expect(v.text, 'Linh: tiế');
    expect((v.composing.start, v.composing.end), (6, 9));
    expect(v.text.substring(v.composing.start, v.composing.end), 'tiế');
    expect(find.text('Linh chèn chữ phía trước, vùng đang soạn giữ nguyên'), findsOneWidget);
  });

  testWidgets('xóa nhật ký', (tester) async {
    await openPage(tester, const ImeLabPage());
    await tester.tap(find.byKey(const Key('ime-field')));
    tester.testTextInput.updateEditingValue(const TextEditingValue(text: 'a', selection: TextSelection.collapsed(offset: 1), composing: TextRange(start: 0, end: 1)));
    await tester.pump();
    await tapKey(tester, 'ime-clear');
    expect(find.byKey(const Key('ime-log-empty')), findsOneWidget);
  });

  testWidgets('chỉ có quyền xem: ô không mở bàn phím, nút chèn tắt, có giải thích', (tester) async {
    await openPage(tester, const ImeLabPage(), role: WorkspaceRole.viewer);
    expect(tester.widget<TextField>(find.byKey(const Key('ime-field'))).readOnly, isTrue);
    expect(find.byKey(const Key('ime-viewer')), findsOneWidget);
    expect(tester.widget<PillButton>(find.byKey(const Key('ime-insert'))).onTap, isNull);
  });

  testWidgets('ngoại tuyến vẫn dùng được, có ghi chú; không tràn ở 200% tối', (tester) async {
    await openPage(tester, const ImeLabPage(), offline: true, scale: 2, b: Brightness.dark);
    expect(find.byKey(const Key('ime-offline')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
