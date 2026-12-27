import 'package:best_note/data/providers/inbox_providers.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';
import 'notifications_page_test.dart' show pump;

/// Q304: chấm "đánh dấu đã đọc" nằm trong dòng đã loại con khỏi cây trợ năng, nên dòng phải tự mang thao tác đó.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('dòng chưa đọc: bấm để mở và có thao tác "Đánh dấu đã đọc" qua cây trợ năng', (tester) async {
    final handle = tester.ensureSemantics();
    final c = await pump(tester);
    int unread() => c.read(inboxProvider).requireValue.where((e) => !e.read).length;
    final before = unread();
    const action = CustomSemanticsAction(label: 'Đánh dấu đã đọc');
    final row = find.semantics.byAction(SemanticsAction.customAction);
    expect(row.evaluate(), hasLength(before));
    expect(row.evaluate().first.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    tester.semantics.customAction(row.first, action);
    await tester.pumpAndSettle();
    expect(unread(), before - 1);
    handle.dispose();
  });
}
