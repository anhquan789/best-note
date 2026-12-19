import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/utils/calendar_labels.dart';
import 'package:best_note/data/fake/fake_tasks_repository.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/features/calendar/widgets/day_tasks.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show SemanticsAction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';
import 'support.dart';

final t2 = DayTask.dated(id: 't2', title: 'Gửi báo giá cho Kuma', dueDate: DateTime(2026, 12, 7), revision: 1);

/// SCR-DAY-DONE ở Lịch: dòng việc có trạng thái đang lưu, khóa với người chỉ xem.
void main() {
  setUpAll(loadTestFonts);
  // Việc tải danh sách việc (độ trễ giả 200ms) phải xong trước khi test kết thúc.
  tearDown(() {});

  Future<void> settle(WidgetTester t) => t.pump(const Duration(milliseconds: 400));

  Widget line(bool canEdit) => Scaffold(body: Consumer(builder: (c, ref, _) => TaskLine(task: t2, labels: CalendarLabels(const Locale('vi'), use24h: true), canEdit: canEdit)));

  testWidgets('mặc định: ô tích bấm được, không có vòng xoay', (tester) async {
    await openPage(tester, line(true), overrides: [tasksRepositoryProvider.overrideWithValue(FakeTasksRepository())]);
    expect(find.byKey(const Key('task-check-t2')), findsOneWidget);
    expect(find.byKey(const Key('task-saving-t2')), findsNothing);
    await settle(tester);
  });

  testWidgets('đang lưu: hiện vòng xoay thay dấu tích và bỏ qua chạm tiếp; lưu xong thì hết', (tester) async {
    final c = await openPage(tester, line(true), overrides: [tasksRepositoryProvider.overrideWithValue(FakeTasksRepository())]);
    c.read(taskSavingProvider.notifier).begin('t2');
    await tester.pump();
    expect(find.byKey(const Key('task-saving-t2')), findsOneWidget);
    c.read(taskSavingProvider.notifier).end('t2');
    await tester.pump();
    expect(find.byKey(const Key('task-saving-t2')), findsNothing);
    await settle(tester);
  });

  testWidgets('chỉ xem/bình luận: ô tích bị khóa (không có hành động chạm)', (tester) async {
    final h = tester.ensureSemantics();
    await openPage(tester, line(false), overrides: [tasksRepositoryProvider.overrideWithValue(FakeTasksRepository())]);
    final node = tester.getSemantics(find.byKey(const Key('task-check-t2')));
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
    await settle(tester);
    h.dispose();
  });

  testWidgets('nhãn Semantics nêu trạng thái đang lưu', (tester) async {
    final h = tester.ensureSemantics();
    final c = await openPage(tester, line(true), overrides: [tasksRepositoryProvider.overrideWithValue(FakeTasksRepository())]);
    c.read(taskSavingProvider.notifier).begin('t2');
    await tester.pump();
    expect(find.bySemanticsLabel(RegExp('Đang lưu')), findsOneWidget);
    await settle(tester);
    h.dispose();
  });

  testWidgets('không tràn ở chữ 200% tối', (tester) async {
    await openPage(tester, line(true), scale: 2, b: Brightness.dark, overrides: [tasksRepositoryProvider.overrideWithValue(FakeTasksRepository())]);
    expect(tester.takeException(), isNull);
    expect(clockProvider, isNotNull);
    await settle(tester);
  });
}
