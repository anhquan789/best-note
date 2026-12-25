import 'package:best_note/features/settings/reach_page.dart';
import 'package:best_note/features/settings/scopes_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';
import 'support.dart';

/// Q256: thanh công cụ soạn thảo vốn đã ở đáy màn, nên không còn gợi ý hay công tắc "một tay" không có tác dụng.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('kết quả đo không gợi ý chế độ một tay, kể cả khi đã lưu lựa chọn cũ', (tester) async {
    await openPage(tester, const ReachPage(), prefs: {});
    await tapKey(tester, 'reach-sample');
    expect(find.byKey(const Key('reach-result')), findsOneWidget);
    expect(find.byKey(const Key('reach-apply-all')), findsNothing);
    expect(find.byKey(const Key('reach-sugg-oneHand')), findsNothing);
    expect(find.textContaining('một tay'), findsNothing);
    expect(find.byKey(const Key('reach-studio')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tầm với của "Thanh công cụ" tính theo vị trí thật ở đáy màn', (tester) async {
    await openPage(tester, const ReachPage());
    await tapKey(tester, 'reach-sample');
    final row = tester.widget<Text>(find.textContaining('Thanh công cụ:')).data!;
    expect(row, isNot(contains('đỏ')), reason: row);
  });

  testWidgets('trang phạm vi cài đặt không liệt kê chế độ một tay', (tester) async {
    await openPage(tester, const ScopesPage());
    expect(find.byKey(const Key('scope-row-look_onehand')), findsNothing);
  });

  testWidgets('chưa đo: không hứa "gợi ý" vì màn chỉ còn kết quả đo', (tester) async {
    await openPage(tester, const ReachPage());
    expect(find.textContaining('gợi ý'), findsNothing);
    expect(find.textContaining('để xem kết quả'), findsOneWidget);
  });
}
