import 'package:best_note/core/widgets/app_widgets.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/fake/fake_tasks_repository.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/data/repositories/tasks_repository.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/features/calendar/calendar_event_edit_page.dart';
import 'package:best_note/features/calendar/quick_event_sheet.dart';
import 'package:best_note/features/calendar/widgets/day_tasks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/leave_harness.dart';
import '../support/test_fonts.dart';

/// Q343: sự kiện và việc, rời màn giữa lúc ghi.
class _Events extends FakeCalendarRepository {
  _Events(this.gate);
  final Gate gate;
  @override
  Future<CalendarEvent> createEvent(CalendarEvent draft) async {
    await gate.pass(() => const CalendarException('hỏng'));
    return super.createEvent(draft);
  }

  @override
  Future<CalendarEvent> updateEvent(CalendarEvent event) async {
    await gate.pass(() => const CalendarException('hỏng'));
    return super.updateEvent(event);
  }
}

class _Tasks extends FakeTasksRepository {
  _Tasks(this.gate);
  final Gate gate;
  @override
  Future<DayTask> create(DayTask task) async {
    await gate.pass(() => const TaskException('hỏng'));
    return super.create(task);
  }
}

final _day = DateTime(2026, 10, 26);

void main() {
  setUpAll(loadTestFonts);

  Finder save() => find.descendant(of: find.byType(BottomSheet), matching: find.byWidgetPredicate((w) => w is PillButton && w.kind == BtnKind.primary));

  Future<void> closeSheet(WidgetTester tester) async {
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await wait(tester);
    expect(find.byType(BottomSheet), findsNothing);
  }

  String typed(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField).first).controller!.text;

  for (final (name, open, override) in [
    ('sự kiện tạo nhanh', (BuildContext c) => showQuickEvent(c, day: _day), (Gate g) => calendarRepositoryProvider.overrideWithValue(_Events(g))),
    ('việc thêm trong ngày', (BuildContext c) => showAddTask(c, _day), (Gate g) => tasksRepositoryProvider.overrideWithValue(_Tasks(g))),
  ]) {
    Future<Gate> start(WidgetTester tester) async {
      final gate = Gate();
      await openPage(tester, (_) => opener((c, _) => open(c), watch: (ref) => ref..watch(calendarProvider)..watch(tasksProvider)), [override(gate)]);
      await press(tester, find.text('MỞ'));
      await tester.enterText(find.byType(TextField).first, 'Họp đội');
      await tester.pump();
      await press(tester, save());
      await closeSheet(tester);
      return gate;
    }

    for (final fail in [false, true]) {
      testWidgets('$name: đóng bảng rồi mới ${fail ? 'hỏng thì báo' : 'xong'}', (tester) async {
        final gate = await start(tester);
        await release(tester, gate, fail: fail);
        if (fail) expect(find.byType(SnackBar), findsOneWidget);
        if (!fail) expect(gate.done, 1);
      });
    }

    testWidgets('$name: mở lại bảng, gõ mới, lần ghi cũ mới xong thì chữ mới còn nguyên', (tester) async {
      final gate = await start(tester);
      await press(tester, find.text('MỞ'));
      await tester.enterText(find.byType(TextField).first, 'Việc mới');
      await tester.pump();
      await release(tester, gate);
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(typed(tester), 'Việc mới');
    });
  }

  group('sự kiện trang sửa', () {
    Future<(Gate, dynamic)> start(WidgetTester tester) async {
      final gate = Gate();
      final router = await openPage(tester, (_) => const CalendarEventEditPage(eventId: 'e2'), [calendarRepositoryProvider.overrideWithValue(_Events(gate))]);
      await tester.enterText(find.byType(TextField).first, 'Tên đã sửa');
      await tester.pump();
      await press(tester, find.text(vi.calSaveEvent));
      await leave(tester, router);
      return (gate, router);
    }

    for (final fail in [false, true]) {
      testWidgets('rời trang rồi mới ${fail ? 'hỏng thì báo' : 'xong'}', (tester) async {
        final (gate, _) = await start(tester);
        await release(tester, gate, fail: fail);
        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.text('HOME'), findsOneWidget);
      });
    }

    testWidgets('mở lại, gõ mới, lần lưu cũ mới xong thì chữ mới còn và trang không tự đóng', (tester) async {
      final (gate, router) = await start(tester);
      await reopen(tester, router);
      await tester.enterText(find.byType(TextField).first, 'Sửa lần hai');
      await tester.pump();
      await release(tester, gate);
      expect(find.byType(CalendarEventEditPage), findsOneWidget);
      expect(typed(tester), 'Sửa lần hai');
    });
  });
}
