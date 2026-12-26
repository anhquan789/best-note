import 'package:best_note/features/settings/merge_lab_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';
import 'support.dart';

String mergedText(WidgetTester t) => find.descendant(of: find.byKey(const Key('merge-result')), matching: find.byType(Text)).evaluate().map((e) => (e.widget as Text).data ?? '').join('\n');

/// SCR-EDIT-OFFLINE
void main() {
  setUpAll(loadTestFonts);

  testWidgets('mặc định: chưa chọn tình huống, chỉ có bản gốc', (tester) async {
    await openPage(tester, const MergeLabPage());
    expect(find.byKey(const Key('merge-idle')), findsOneWidget);
    expect(find.byKey(const Key('merge-go')), findsNothing);
  });

  testWidgets('hai khối khác nhau: ngoại tuyến có hàng đợi; có mạng thì gộp ngay, không mất chữ của bên nào', (tester) async {
    await openPage(tester, const MergeLabPage());
    await tapKey(tester, 'merge-sc-different');
    expect(find.byKey(const Key('merge-offline')), findsOneWidget);
    expect(find.byKey(const Key('merge-queue')), findsOneWidget);
    await tapKey(tester, 'merge-go');
    expect(find.byKey(const Key('merge-result')), findsOneWidget);
    final t = mergedText(tester);
    expect(t, contains('50 người dùng thử'));
    expect(t, contains('gửi báo giá cho khách'));
    expect(find.byKey(const Key('merge-conflict-date')), findsNothing);
  });

  testWidgets('cùng một khối: hiện xung đột; chọn "của tôi" giữ đúng bản của tôi', (tester) async {
    await openPage(tester, const MergeLabPage());
    await tapKey(tester, 'merge-sc-same');
    await tapKey(tester, 'merge-go');
    expect(find.byKey(const Key('merge-conflict-date')), findsOneWidget);
    expect(find.byKey(const Key('merge-result')), findsNothing);
    await tapKey(tester, 'merge-mine-date');
    await tapKey(tester, 'merge-apply');
    final t = mergedText(tester);
    expect(t, contains('10/12'));
    expect(t, isNot(contains('20/12')));
  });

  testWidgets('xung đột: chọn "của Linh" hoặc giữ cả hai (mặc định) đều không mất chữ cần giữ', (tester) async {
    await openPage(tester, const MergeLabPage());
    await tapKey(tester, 'merge-sc-same');
    await tapKey(tester, 'merge-go');
    await tapKey(tester, 'merge-theirs-date');
    await tapKey(tester, 'merge-apply');
    expect(mergedText(tester), allOf(contains('20/12'), isNot(contains('10/12'))));
    await tapKey(tester, 'merge-reset');
    await tapKey(tester, 'merge-sc-same');
    await tapKey(tester, 'merge-go');
    await tapKey(tester, 'merge-apply');
    expect(mergedText(tester), allOf(contains('10/12'), contains('20/12')));
  });

  testWidgets('thử lại từ đầu về trạng thái mặc định', (tester) async {
    await openPage(tester, const MergeLabPage());
    await tapKey(tester, 'merge-sc-different');
    await tapKey(tester, 'merge-go');
    await tapKey(tester, 'merge-reset');
    expect(find.byKey(const Key('merge-idle')), findsOneWidget);
    expect(find.byKey(const Key('merge-result')), findsNothing);
  });

  testWidgets('không tràn ở chữ 200% và giao diện tối ở cả ba trạng thái', (tester) async {
    await openPage(tester, const MergeLabPage(), offline: true, scale: 2, b: Brightness.dark);
    await tapKey(tester, 'merge-sc-same');
    expect(tester.takeException(), isNull);
    await tapKey(tester, 'merge-go');
    expect(tester.takeException(), isNull);
    await tapKey(tester, 'merge-apply');
    expect(tester.takeException(), isNull);
  });
}
