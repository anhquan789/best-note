import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/features/calendar/meeting_tasks_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/meeting_page_fixtures.dart';
import '../support/test_fonts.dart';

Future<void> pump(WidgetTester tester, {List<DayTask>? tasks, bool dark = false, double scale = 1}) =>
    pumpMeetingPage(tester, path: '/calendar/meetings/tasks', page: const MeetingTasksPage(), tasks: tasks, dark: dark, scale: scale);

List<String> rows() => [
      for (final e in find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key as ValueKey<String>).value.startsWith('mt-task-')).evaluate()) ((e.widget.key! as ValueKey<String>).value).replaceFirst('mt-task-', ''),
    ];

String progress(WidgetTester tester) => tester.widget<Text>(find.byKey(const Key('mt-progress'))).data!;

/// Q79: SCR-MEET-TODO lọc việc theo người được giao (u1 là mình; u2 Linh Trần có 1 việc đang mở; u3 田中 優子 chỉ có việc đã xong; u4 không có việc).
void main() {
  setUpAll(loadTestFonts);

  testWidgets('có nút cho từng người đang có việc (không có mình, không có người không việc), kèm số việc đang mở', (tester) async {
    await pump(tester);
    expect(find.byKey(const Key('mt-who-u2')), findsOneWidget);
    expect(find.byKey(const Key('mt-who-u3')), findsOneWidget);
    expect(find.byKey(const Key('mt-who-u1')), findsNothing, reason: 'mình đã có nút "Của tôi"');
    expect(find.byKey(const Key('mt-who-u4')), findsNothing);
    expect(find.text('Linh Trần (1)'), findsOneWidget);
    expect(find.text('田中 優子 (0)'), findsOneWidget);
    await unmountMeeting(tester);
  });

  testWidgets('chọn người thì chỉ còn việc của người đó và tiến độ tính lại; bấm lại thì trả đủ', (tester) async {
    await pump(tester);
    await tapMeetingKey(tester, 'mt-who-u2');
    expect(rows(), ['t2']);
    expect(progress(tester), '0/1 việc xong');
    await tapMeetingKey(tester, 'mt-who-u2');
    expect(rows(), ['t2', 't1', 't3']);
    expect(progress(tester), '1/4 việc xong');
    await unmountMeeting(tester);
  });

  testWidgets('chọn "Tất cả" cũng bỏ chọn người', (tester) async {
    await pump(tester);
    await tapMeetingKey(tester, 'mt-who-u2');
    await tapMeetingKey(tester, 'mt-all');
    expect(rows(), ['t2', 't1', 't3']);
    await unmountMeeting(tester);
  });

  testWidgets('chỉ một lựa chọn tại một lúc: sang "Của tôi" thì bỏ người, sang người khác thì bỏ "Của tôi"', (tester) async {
    await pump(tester);
    await tapMeetingKey(tester, 'mt-who-u2');
    await tapMeetingKey(tester, 'mt-mine');
    expect(rows(), ['t1', 't3']);
    final h = tester.ensureSemantics();
    expect(tester.getSemantics(find.byKey(const Key('mt-who-u2'))).flagsCollection.isSelected.name, isNot('isTrue'));
    await tapMeetingKey(tester, 'mt-who-u3');
    expect(tester.getSemantics(find.byKey(const Key('mt-who-u3'))).flagsCollection.isSelected.name, 'isTrue');
    expect(tester.getSemantics(find.byKey(const Key('mt-mine'))).flagsCollection.isSelected.name, isNot('isTrue'));
    h.dispose();
    await unmountMeeting(tester);
  });

  testWidgets('người không còn việc đang mở: trạng thái rỗng nêu tên; "Hiện việc đã xong" hiện việc của họ', (tester) async {
    await pump(tester);
    await tapMeetingKey(tester, 'mt-who-u3');
    expect(rows(), isEmpty);
    expect(find.text('田中 優子 không có việc nào đang mở'), findsOneWidget);
    await tapMeetingKey(tester, 'mt-show-done');
    expect(rows(), ['t4']);
    expect(find.text('田中 優子 không có việc nào đang mở'), findsNothing);
    await unmountMeeting(tester);
  });

  testWidgets('nút người có nhãn Semantics gồm tên và số việc, là nút chọn được', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester);
    final n = tester.getSemantics(find.byKey(const Key('mt-who-u2')));
    expect(n.label, 'Linh Trần (1)');
    expect(n.flagsCollection.isButton, isTrue);
    h.dispose();
    await unmountMeeting(tester);
  });

  testWidgets('200% và nền tối: hàng nút người xuống dòng, không tràn', (tester) async {
    await pump(tester, scale: 2, dark: true);
    expect(tester.takeException(), isNull);
    await tapMeetingKey(tester, 'mt-who-u3');
    expect(tester.takeException(), isNull);
    await unmountMeeting(tester);
  });
}
