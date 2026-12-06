import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/features/calendar/meeting_tasks_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/meeting_page_fixtures.dart';
import '../support/test_fonts.dart';

Future<void> pump(WidgetTester tester, {List<DayTask>? tasks, bool offline = false, bool brokenTasks = false, WorkspaceRole role = WorkspaceRole.owner, double scale = 1}) =>
    pumpMeetingPage(tester, path: '/calendar/meetings/tasks', page: const MeetingTasksPage(), tasks: tasks, offline: offline, brokenTasks: brokenTasks, role: role, scale: scale);

List<String> rows() => [
      for (final e in find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key as ValueKey<String>).value.startsWith('mt-task-')).evaluate()) ((e.widget.key! as ValueKey<String>).value).replaceFirst('mt-task-', ''),
    ];

List<String> groups() => [
      for (final e in find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key as ValueKey<String>).value.startsWith('mt-g-')).evaluate()) ((e.widget.key! as ValueKey<String>).value).replaceFirst('mt-g-', ''),
    ];

String progress(WidgetTester tester) => tester.widget<Text>(find.byKey(const Key('mt-progress'))).data!;

/// SCR-MEET-TODO: việc từ cuộc họp.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('mặc định theo cuộc họp: họp mới nhất trước, việc chưa xong hiện, việc đã xong và việc tự do không hiện; tiến độ 1/4', (tester) async {
    await pump(tester);
    expect(groups(), ['budget', 'beta']);
    expect(rows(), ['t2', 't1', 't3']);
    expect(progress(tester), '1/4 việc xong');
    expect(find.text('Việc tự do'), findsNothing);
    await unmountMeeting(tester);
  });

  testWidgets('"Hiện việc đã xong" thêm việc đã xong, tiến độ không đổi', (tester) async {
    await pump(tester);
    await tapMeetingKey(tester, 'mt-show-done');
    expect(rows(), ['t2', 't1', 't3', 't4']);
    expect(progress(tester), '1/4 việc xong');
    await unmountMeeting(tester);
  });

  testWidgets('"Của tôi" chỉ việc giao cho mình và tính lại tiến độ', (tester) async {
    await pump(tester);
    await tapMeetingKey(tester, 'mt-mine');
    expect(rows(), ['t1', 't3']);
    expect(progress(tester), '0/2 việc xong');
    await tapMeetingKey(tester, 'mt-all');
    expect(rows(), ['t2', 't1', 't3']);
    await unmountMeeting(tester);
  });

  testWidgets('theo hạn: quá hạn, hôm nay, trong tuần; mỗi dòng ghi cuộc họp nguồn; nhãn hạn đúng', (tester) async {
    await pump(tester);
    await tapMeetingKey(tester, 'mt-by-due');
    expect(groups(), ['overdue', 'today', 'week']);
    expect(rows(), ['t2', 't3', 't1']);
    expect(find.text('Quá hạn 2 ngày'), findsOneWidget);
    expect(find.text('Hôm nay'), findsWidgets);
    expect(find.text('Ngày mai'), findsOneWidget);
    expect(find.text('Họp ngân sách · 2/12'), findsWidgets, reason: 'nguồn của việc hiện ở chế độ theo hạn');
    await unmountMeeting(tester);
  });

  testWidgets('theo hạn có việc đã xong: có nhóm "Đã xong" riêng', (tester) async {
    await pump(tester);
    await tapMeetingKey(tester, 'mt-by-due');
    await tapMeetingKey(tester, 'mt-show-done');
    expect(groups().last, 'done');
    await unmountMeeting(tester);
  });

  testWidgets('đánh dấu xong: việc biến khỏi danh sách (đang ẩn việc xong), tiến độ 2/4, có thông báo và Hoàn tác', (tester) async {
    await pump(tester);
    await tapMeetingKey(tester, 'mt-tick-t1');
    expect(rows(), ['t2', 't3']);
    expect(progress(tester), '2/4 việc xong');
    expect(find.textContaining('Đã xong'), findsWidgets);
    await tester.tap(find.text('Hoàn tác'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(rows(), ['t2', 't1', 't3']);
    expect(progress(tester), '1/4 việc xong');
    await unmountMeeting(tester);
  });

  testWidgets('mở lại việc đã xong từ danh sách "hiện việc đã xong"', (tester) async {
    await pump(tester);
    await tapMeetingKey(tester, 'mt-show-done');
    await tapMeetingKey(tester, 'mt-tick-t4');
    expect(progress(tester), '0/4 việc xong');
    expect(find.text('Đã mở lại việc'), findsOneWidget);
    await unmountMeeting(tester);
  });

  testWidgets('chỉ xem: chạm ô tích chỉ báo không đổi được, trạng thái giữ nguyên', (tester) async {
    await pump(tester, role: WorkspaceRole.viewer);
    await tapMeetingKey(tester, 'mt-tick-t1');
    expect(find.textContaining('chỉ có quyền xem'), findsOneWidget);
    expect(progress(tester), '1/4 việc xong');
    await unmountMeeting(tester);
  });

  testWidgets('chạm tiêu đề nhóm theo cuộc họp mở ghi chú họp', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('mt-open-budget')));
    await tester.pumpAndSettle();
    expect(find.text('NOTE n1'), findsOneWidget);
    await unmountMeeting(tester);
  });

  testWidgets('hết việc chưa xong: "Không còn việc từ họp"; chưa có việc nào: trạng thái riêng', (tester) async {
    await pump(tester, tasks: [DayTask.dated(id: 'x', title: 'Xong rồi', dueDate: DateTime.utc(2026, 12, 3), noteId: 'n1', done: true)]);
    expect(find.text('Không còn việc từ họp'), findsOneWidget);
    await unmountMeeting(tester);
    await pump(tester, tasks: [DayTask.dated(id: 'y', title: 'Việc tự do', dueDate: DateTime.utc(2026, 12, 3))]);
    expect(find.text('Chưa có việc nào từ họp'), findsOneWidget);
    await unmountMeeting(tester);
  });

  testWidgets('ngoại tuyến có banner; lỗi tải việc có Thử lại', (tester) async {
    await pump(tester, offline: true);
    expect(find.textContaining('Ngoại tuyến'), findsOneWidget);
    await unmountMeeting(tester);
    await pump(tester, brokenTasks: true);
    expect(find.text('Chưa tải được việc'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
    await unmountMeeting(tester);
  });

  testWidgets('trợ năng: ô tích có nhãn theo trạng thái; ở 200% chữ không tràn', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester, scale: 2);
    expect(find.bySemanticsLabel('Đánh dấu xong việc Gửi báo giá'), findsOneWidget);
    expect(tester.takeException(), isNull);
    h.dispose();
    await unmountMeeting(tester);
  });
}
