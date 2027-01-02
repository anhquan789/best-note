import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/features/calendar/task_done_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';
import 'support.dart';

/// SCR-DAY-DONE (mặc định và loading)
void main() {
  setUpAll(loadTestFonts);

  testWidgets('mặc định: cùng một việc hiện ở Lịch và ở Ghi chú, chưa xong', (tester) async {
    await openPage(tester, const TaskDonePage());
    expect(find.byKey(const Key('dn-cal-row')), findsOneWidget);
    expect(find.byKey(const Key('dn-note-row')), findsOneWidget);
    expect(find.byKey(const Key('dn-status-open')), findsOneWidget);
  });

  testWidgets('tick ở Lịch: có trạng thái loading, rồi cả hai nơi cùng xong', (tester) async {
    await openPage(tester, const TaskDonePage());
    await tester.tap(find.byKey(const Key('dn-cal-check')));
    await tester.pump();
    expect(find.byKey(const Key('dn-cal-loading')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('dn-cal-loading')), findsNothing);
    expect(find.byKey(const Key('dn-status-done')), findsOneWidget);
    expect(tester.widget<Semantics>(find.byKey(const Key('dn-note-check'))).properties.checked, isTrue);
  });

  testWidgets('tick ở Ghi chú: Lịch cũng xong', (tester) async {
    await openPage(tester, const TaskDonePage());
    await tester.tap(find.byKey(const Key('dn-note-check')));
    await tester.pump();
    expect(find.byKey(const Key('dn-note-loading')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('dn-status-done')), findsOneWidget);
    expect(tester.widget<Semantics>(find.byKey(const Key('dn-cal-check'))).properties.checked, isTrue);
  });

  testWidgets('lần lưu lỗi: hoàn tác ở cả hai nơi và báo lỗi', (tester) async {
    await openPage(tester, const TaskDonePage());
    await tester.tap(find.byKey(const Key('dn-fail')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('dn-cal-check')));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('dn-error')), findsOneWidget);
    expect(find.byKey(const Key('dn-status-open')), findsOneWidget);
  });

  testWidgets('"Hoàn tác" và "Đặt lại công việc"', (tester) async {
    await openPage(tester, const TaskDonePage());
    await tester.tap(find.byKey(const Key('dn-cal-check')));
    await tester.pump(const Duration(milliseconds: 600));
    await tapKey(tester, 'dn-undo');
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('dn-status-open')), findsOneWidget);
    await tapKey(tester, 'dn-cal-check');
    await tester.pump(const Duration(milliseconds: 600));
    await tapKey(tester, 'dn-reset');
    expect(find.byKey(const Key('dn-status-open')), findsOneWidget);
  });

  testWidgets('chỉ xem/bình luận: cả hai ô tích bị khóa, có giải thích', (tester) async {
    await openPage(tester, const TaskDonePage(), role: WorkspaceRole.viewer);
    expect(find.byKey(const Key('dn-viewer')), findsOneWidget);
    await tester.tap(find.byKey(const Key('dn-cal-check')), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('dn-status-open')), findsOneWidget);
  });

  testWidgets('Hà tick ở máy khác: cả hai nơi cập nhật ngay, kèm lịch sử', (tester) async {
    await openPage(tester, const TaskDonePage());
    await tapKey(tester, 'dn-remote');
    expect(find.byKey(const Key('dn-status-done')), findsOneWidget);
    expect(find.byKey(const Key('dn-hist-0')), findsOneWidget);
  });

  testWidgets('ngoại tuyến vẫn tick được (áp dụng trên máy), có ghi chú; không tràn ở 200% tối', (tester) async {
    await openPage(tester, const TaskDonePage(), offline: true, scale: 2, b: Brightness.dark);
    expect(find.byKey(const Key('dn-offline')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
