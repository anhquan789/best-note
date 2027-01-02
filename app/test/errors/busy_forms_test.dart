import 'dart:async';
import 'dart:io';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/app_widgets.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/fake/fake_tasks_repository.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/data/repositories/tasks_repository.dart';
import 'package:best_note/features/calendar/calendar_event_edit_page.dart';
import 'package:best_note/features/calendar/quick_event_sheet.dart';
import 'package:best_note/features/calendar/widgets/day_tasks.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

/// Q322: trong lúc lưu chậm thì không sửa được (mà con trỏ còn khi hỏng); lưu xong lúc đang bị che thì màn tự đóng khi lộ ra, không tạo trùng.
final vi = lookupAppLocalizations(const Locale('vi'));

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// Lần ghi đứng chờ [gate]; test cho xong hoặc cho hỏng.
class _Calendar extends FakeCalendarRepository {
  final gate = Completer<void>();

  /// Lần ghi đã thật sự bắt đầu (không thì test chẳng kiểm được gì).
  var started = false;
  Future<void> _wait() {
    started = true;
    return gate.future;
  }

  @override
  Future<CalendarEvent> createEvent(CalendarEvent draft) async {
    await _wait();
    return super.createEvent(draft);
  }

  @override
  Future<CalendarEvent> updateEvent(CalendarEvent event) async {
    await _wait();
    return super.updateEvent(event);
  }

  @override
  Future<void> deleteEvent(String id, {required int revision}) async {
    await _wait();
    return super.deleteEvent(id, revision: revision);
  }
}

class _Tasks extends FakeTasksRepository {
  final gate = Completer<void>();
  var started = false;

  @override
  Future<DayTask> create(DayTask task) async {
    started = true;
    await gate.future;
    return super.create(task);
  }
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

/// Màn gốc "/" rồi mở [second] đè lên, để nhận ra việc đóng nhầm.
Future<(BuildContext, GoRouter)> _pump(WidgetTester tester, {required _Calendar calendar, _Tasks? tasks, Widget? second}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  late BuildContext context;
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('MÀN GỐC'))),
    GoRoute(path: '/second', builder: (_, _) => Scaffold(body: Builder(builder: (c) {
      context = c;
      return second ?? const Text('MÀN HAI');
    }))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    retry: (_, _) => null,
    overrides: [
      currentRoleProvider.overrideWith(_Owner.new),
      clockProvider.overrideWithValue(() => DateTime(2026, 10, 28, 9)),
      calendarRepositoryProvider.overrideWithValue(calendar),
      if (tasks != null) tasksRepositoryProvider.overrideWithValue(tasks),
    ],
    child: MaterialApp.router(theme: buildTheme(Brightness.light), locale: const Locale('vi'), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, routerConfig: router),
  ));
  await _settle(tester);
  router.push('/second').ignore();
  await _settle(tester);
  return (context, router);
}

Finder _primary(Type within) => find.descendant(of: find.byType(within), matching: find.byWidgetPredicate((w) => w is PillButton && (w.kind == BtnKind.primary || w.kind == BtnKind.danger)));


Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 30));
}

typedef _Form = ({String name, Future<void> Function(WidgetTester t, _Calendar cal, _Tasks tasks) open, Finder Function() save, bool sheet});

void main() {
  setUpAll(loadTestFonts);

  final forms = <_Form>[
    (
      name: 'màn sửa sự kiện',
      sheet: false,
      save: () => find.text(vi.calQuickSave),
      open: (t, cal, tasks) async {
        await _pump(t, calendar: cal);
        Navigator.of(t.element(find.text('MÀN HAI'))).push(MaterialPageRoute<void>(builder: (_) => const CalendarEventEditPage(eventId: 'e1'))).ignore();
        await _settle(t);
      },
    ),
    (
      name: 'bảng tạo nhanh sự kiện',
      sheet: true,
      save: () => _primary(BottomSheet),
      open: (t, cal, tasks) async {
        final (context, _) = await _pump(t, calendar: cal);
        ProviderScope.containerOf(context).listen(calendarProvider, (_, _) {});
        await _settle(t);
        showQuickEvent(context, day: DateTime(2026, 10, 28)).ignore();
        await _settle(t);
      },
    ),
    (
      name: 'bảng thêm việc',
      sheet: true,
      save: () => _primary(BottomSheet),
      open: (t, cal, tasks) async {
        final (context, _) = await _pump(t, calendar: cal, tasks: tasks);
        ProviderScope.containerOf(context).listen(tasksProvider, (_, _) {});
        await _settle(t);
        showAddTask(context, DateTime(2026, 10, 28)).ignore();
        await _settle(t);
      },
    ),
  ];

  for (final form in forms) {
    Future<(TextEditingController, _Calendar, _Tasks)> start(WidgetTester t) async {
      final cal = _Calendar(), tasks = _Tasks();
      await form.open(t, cal, tasks);
      final field = find.byType(TextField).first;
      await t.tap(field);
      await t.enterText(field, 'Tên trước khi lưu');
      await t.pump();
      await t.tap(form.save());
      await t.pump(const Duration(milliseconds: 50));
      expect(cal.started || tasks.started, isTrue, reason: 'lần ghi phải đang chạy');
      return (t.widget<TextField>(field).controller!, cal, tasks);
    }

    testWidgets('${form.name}: đang lưu thì gõ thêm không đổi chữ, báo "đang lưu"; hỏng thì còn con trỏ và sửa tiếp được', (t) async {
      final handle = t.ensureSemantics();
      final (text, cal, tasks) = await start(t);
      t.testTextInput.enterText('gõ thêm sau khi bấm Lưu');
      await t.pump();
      expect(text.text, 'Tên trước khi lưu', reason: 'phần gõ thêm sẽ mất im lặng');
      expect(find.semantics.byLabel(RegExp(vi.daySaving)), findsWidgets, reason: 'trình đọc phải biết đang lưu');
      cal.started ? cal.gate.completeError(CalendarException('Không lưu được')) : tasks.gate.completeError(const TaskException('Không lưu được'));
      await _settle(t);
      final field = t.state<EditableTextState>(find.byType(EditableText).first);
      expect(field.widget.focusNode.hasFocus, isTrue, reason: 'giữ con trỏ');
      expect(field.widget.readOnly, isFalse);
      handle.dispose();
      await _finish(t);
    });

    testWidgets('${form.name}: lưu xong khi bị hộp thoại che thì tự đóng lúc lộ ra, không tạo trùng', (t) async {
      final (_, cal, tasks) = await start(t);
      showDialog<void>(context: t.element(find.byType(TextField).first), builder: (_) => const AlertDialog(title: Text('LỚP CHE'))).ignore();
      await _settle(t);
      (cal.started ? cal.gate : tasks.gate).complete();
      await _settle(t);
      await t.binding.handlePopRoute(); // đóng lớp che
      await _settle(t);
      expect(find.text('MÀN HAI'), findsOneWidget);
      expect(find.byType(form.sheet ? BottomSheet : CalendarEventEditPage), findsNothing, reason: 'đã lưu thì không nằm lại');
      await _finish(t);
    });
  }

  testWidgets('màn sửa sự kiện: đang lưu thì hàng chọn không mở bảng', (t) async {
    final cal = _Calendar(), tasks = _Tasks();
    await forms.first.open(t, cal, tasks);
    await t.enterText(find.byType(TextField).first, 'Tên mới');
    await t.pump();
    await t.tap(find.text(vi.calQuickSave));
    await t.pump(const Duration(milliseconds: 50));
    for (final row in [vi.calLocationTitle, vi.calColor]) {
      final f = find.text(row);
      if (f.evaluate().isEmpty) continue;
      await t.ensureVisible(f.first);
      await t.tap(f.first, warnIfMissed: false);
      await _settle(t);
      expect(find.byType(BottomSheet), findsNothing, reason: '"$row" vẫn mở được bảng khi đang lưu');
    }
    cal.gate.complete();
    await _settle(t);
    await _finish(t);
  });

  test('mọi màn và bảng có ô nhập và trạng thái đang lưu đều khóa bằng BusyLock', () {
    // Tệp → lý do không cần khóa.
    const allowed = <String, String>{
      'lib/features/auth/widgets/email_auth_form.dart': 'ô đăng nhập: không có gì được lưu từ phần gõ thêm',
      'lib/core/widgets/reauth_sheet.dart': 'mật khẩu xác minh: không lưu nội dung',
      'lib/features/auth/delete/delete_confirm_page.dart': 'chữ xác nhận xóa: không lưu nội dung',
      'lib/features/workspace_admin/ws_delete_page.dart': 'chữ xác nhận xóa: không lưu nội dung',
      'lib/features/editor/note_find_page.dart': 'ô tìm / thay thế: không phải biểu mẫu đang lưu chữ vừa gõ',
    };
    final bad = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      if (!f.path.startsWith('lib/features/') && !f.path.startsWith('lib/core/widgets/')) continue;
      final text = f.readAsStringSync();
      final busy = RegExp(r'\b(_busy|_saving|_sending)\b').hasMatch(text);
      final input = RegExp(r'\b(TextField|SheetField|SheetTextBox|CommentField)\(').hasMatch(text);
      if (busy && input && !allowed.containsKey(f.path) && !text.contains('BusyLock(')) bad.add(f.path);
    }
    expect(bad, isEmpty);
  });

  test('ô đã đặt readOnly lúc lưu thì không tắt hẳn (tắt là mất con trỏ khi lưu hỏng)', () {
    final both = RegExp(r'readOnly: _?(busy|saving|sending)\b.*enabled: [^,]*!_?(busy|saving|sending)\b|enabled: [^,]*!_?(busy|saving|sending)\b.*readOnly: _?(busy|saving|sending)\b');
    final bad = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      for (final line in f.readAsLinesSync()) {
        if (both.hasMatch(line)) bad.add(f.path);
      }
    }
    expect(bad, isEmpty);
  });
}
