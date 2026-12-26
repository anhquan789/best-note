import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/theme/tokens.dart';
import 'package:best_note/features/calendar/meeting_find_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/meeting_page_fixtures.dart';
import '../support/test_fonts.dart';

Future<void> pump(WidgetTester tester, {bool offline = false, bool brokenCalendar = false, WorkspaceRole role = WorkspaceRole.owner, double scale = 1, bool noNotes = false}) => pumpMeetingPage(
      tester,
      path: '/calendar/meetings/find',
      page: const MeetingFindPage(),
      offline: offline,
      brokenCalendar: brokenCalendar,
      role: role,
      scale: scale,
      events: noNotes ? [] : null,
    );

Future<void> type(WidgetTester tester, String q) async {
  await tester.enterText(find.byKey(const Key('mf-field')), q);
  await tester.pump(const Duration(milliseconds: 200));
}

List<String> hits() => [
      for (final e in find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key as ValueKey<String>).value.startsWith('mf-hit-')).evaluate()) ((e.widget.key! as ValueKey<String>).value).replaceFirst('mf-hit-', ''),
    ];

String summary(WidgetTester tester) => tester.widget<Text>(find.byKey(const Key('mf-summary'))).data!;

/// SCR-MEET-FIND: tìm toàn văn trong ghi chú họp kèm bộ lọc.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('mặc định: mọi ghi chú họp, mới nhất trước, kèm câu tóm tắt', (tester) async {
    await pump(tester);
    expect(summary(tester), 'Tất cả ghi chú họp, mới nhất trước');
    expect(hits(), ['n1', 'n2', 'n3']);
    expect(find.text('Gặp Kuma'), findsNothing, reason: 'cuộc họp chưa có ghi chú không được tìm');
    await unmountMeeting(tester);
  });

  testWidgets('gõ không dấu: chỉ còn ghi chú khớp, đếm kết quả, tô sáng chỗ khớp ở tên', (tester) async {
    await pump(tester);
    await type(tester, 'ngan sach');
    expect(hits(), ['n1']);
    expect(summary(tester), '1 cuộc họp có ghi chú khớp');
    final marked = <String>[];
    final tokens = AppTokens.light;
    for (final w in tester.widgetList<RichText>(find.byType(RichText))) {
      w.text.visitChildren((s) {
        if (s is TextSpan && s.style?.backgroundColor == tokens.accentSoft) marked.add(s.text ?? '');
        return true;
      });
    }
    expect(marked, containsAll(['ngân', 'sách']));
    await unmountMeeting(tester);
  });

  testWidgets('tiếng Nhật khớp theo chuỗi ký tự', (tester) async {
    await pump(tester);
    await type(tester, 'オフライン');
    expect(hits(), ['n3']);
    await unmountMeeting(tester);
  });

  testWidgets('không khớp: trạng thái trống; nút xóa từ khóa đưa về danh sách đầy đủ', (tester) async {
    await pump(tester);
    await type(tester, 'zzz');
    expect(hits(), isEmpty);
    expect(find.text('Không thấy cuộc họp nào'), findsOneWidget);
    await tester.tap(find.byKey(const Key('mf-clear')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(hits(), ['n1', 'n2', 'n3']);
    await unmountMeeting(tester);
  });

  testWidgets('bộ lọc thời gian: 7 ngày giữ ghi chú 02/12; chip có số đếm và nút bỏ lọc', (tester) async {
    await pump(tester);
    await tapMeetingKey(tester, 'mf-filters');
    await tester.tap(find.byKey(const Key('mf-d-last7')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Xem 1 cuộc họp'), findsOneWidget, reason: 'số kết quả cập nhật ngay trong sheet');
    await tester.tap(find.byKey(const Key('mf-apply')));
    await tester.pumpAndSettle();
    expect(hits(), ['n1']);
    expect(find.text('Bộ lọc · 1'), findsOneWidget);
    await tapMeetingKey(tester, 'mf-x-date');
    expect(hits(), ['n1', 'n2', 'n3']);
    expect(find.text('Bộ lọc'), findsOneWidget);
    await unmountMeeting(tester);
  });

  testWidgets('người tham dự phải có mặt cả; thẻ chỉ cần một; chỉ họp lặp', (tester) async {
    await pump(tester);
    await tapMeetingKey(tester, 'mf-filters');
    await tester.tap(find.byKey(const Key('mf-p-u2')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Xem 2 cuộc họp'), findsOneWidget);
    await tester.tap(find.byKey(const Key('mf-p-u1')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Xem 1 cuộc họp'), findsOneWidget, reason: 'u1 và u2 cùng dự chỉ có họp ngân sách');
    await tester.tap(find.byKey(const Key('mf-clear-sheet')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const Key('mf-t-t3')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Xem 2 cuộc họp'), findsOneWidget);
    await tester.tap(find.byKey(const Key('mf-clear-sheet')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.ensureVisible(find.byKey(const Key('mf-ser')));
    await tester.tap(find.byKey(const Key('mf-ser')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const Key('mf-apply')));
    await tester.pumpAndSettle();
    expect(hits(), ['n1']);
    await unmountMeeting(tester);
  });

  testWidgets('không khớp vì bộ lọc: có nút "Xóa bộ lọc" để làm lại', (tester) async {
    await pump(tester);
    await type(tester, 'beta');
    await tapMeetingKey(tester, 'mf-filters');
    await tester.tap(find.byKey(const Key('mf-d-last7')));
    await tester.tap(find.byKey(const Key('mf-apply')));
    await tester.pumpAndSettle();
    expect(hits(), isEmpty);
    await tapMeetingKey(tester, 'mf-clear-filters');
    expect(hits(), ['n2']);
    await unmountMeeting(tester);
  });

  testWidgets('gửi tìm (Enter) lưu vào "Tìm gần đây"; chạm lại điền sẵn từ khóa', (tester) async {
    await pump(tester);
    await type(tester, 'ngan sach');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    await tester.tap(find.byKey(const Key('mf-clear')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Tìm gần đây'), findsOneWidget);
    await tester.tap(find.byKey(const Key('mf-recent-ngan sach')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(hits(), ['n1']);
    await unmountMeeting(tester);
  });

  testWidgets('chạm kết quả mở đúng ghi chú họp', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('mf-hit-n2')));
    await tester.pumpAndSettle();
    expect(find.text('NOTE n2'), findsOneWidget);
    await unmountMeeting(tester);
  });

  testWidgets('ngoại tuyến: có banner; chỉ xem vẫn tìm được', (tester) async {
    await pump(tester, offline: true, role: WorkspaceRole.viewer);
    expect(find.textContaining('Ngoại tuyến'), findsOneWidget);
    await type(tester, 'beta');
    expect(hits(), ['n2']);
    await unmountMeeting(tester);
  });

  testWidgets('chưa có ghi chú họp nào: trạng thái trống riêng', (tester) async {
    await pump(tester, noNotes: true);
    expect(find.text('Chưa có ghi chú họp nào'), findsOneWidget);
    await unmountMeeting(tester);
  });

  testWidgets('lịch lỗi: báo lỗi và Thử lại', (tester) async {
    await pump(tester, brokenCalendar: true);
    expect(find.text('Chưa tải được ghi chú họp'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
    await unmountMeeting(tester);
  });

  testWidgets('trợ năng: nhãn cho ô tìm, bộ lọc và kết quả; ở 200% chữ không tràn', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester, scale: 2);
    expect(find.bySemanticsLabel('Tìm trong ghi chú họp'), findsWidgets);
    expect(find.bySemanticsLabel(RegExp('^Bộ lọc')), findsWidgets);
    expect(tester.takeException(), isNull);
    h.dispose();
    await unmountMeeting(tester);
  });
}
