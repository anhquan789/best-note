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
import 'package:best_note/features/calendar/calendar_event_page.dart';
import 'package:best_note/features/calendar/quick_event_sheet.dart';
import 'package:best_note/features/calendar/widgets/day_tasks.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

/// Q318: thao tác chạy xong SAU khi người dùng đã tự đóng bảng/hộp thoại/màn thì không được `pop()` đóng nhầm màn phía dưới, và hỏng vẫn phải báo.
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

/// Người dùng tự đóng lớp trên cùng; thao tác chờ xong khi lớp đó còn đang trượt đi.
Future<void> _closeThenFinish(WidgetTester tester, Completer<void> gate, {required bool Function() started, Object? error}) async {
  expect(started(), isTrue, reason: 'lần ghi phải đang chạy');
  await tester.binding.handlePopRoute();
  await tester.pump(const Duration(milliseconds: 30));
  error == null ? gate.complete() : gate.completeError(error);
  await _settle(tester);
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 30));
}

void main() {
  setUpAll(loadTestFonts);

  for (final fail in [false, true]) {
    final how = fail ? 'hỏng' : 'xong';
    const message = 'Không lưu được. Kiểm tra mạng rồi thử lại.';

    testWidgets('bảng tạo nhanh sự kiện: đóng giữa chừng rồi $how', (tester) async {
      final repo = _Calendar();
      final (context, _) = await _pump(tester, calendar: repo);
      final calendarSub = ProviderScope.containerOf(context).listen(calendarProvider, (_, _) {});
      await _settle(tester);
      showQuickEvent(context, day: DateTime(2026, 10, 28)).ignore();
      await _settle(tester);
      await tester.enterText(find.byType(TextField).first, 'Họp nhóm');
      await tester.pump();
      await tester.tap(_primary(BottomSheet));
      await tester.pump();
      await _closeThenFinish(tester, repo.gate, started: () => repo.started, error: fail ? CalendarException(message) : null);
      expect(find.text('MÀN HAI'), findsOneWidget, reason: 'không được đóng màn phía dưới');
      if (fail) expect(find.text(message), findsOneWidget, reason: 'hỏng vẫn phải báo');
      calendarSub.close();
      await _finish(tester);
    });

    testWidgets('bảng thêm việc: đóng giữa chừng rồi $how', (tester) async {
      final repo = _Tasks();
      final (context, _) = await _pump(tester, calendar: _Calendar(), tasks: repo);
      final sub = ProviderScope.containerOf(context).listen(tasksProvider, (_, _) {});
      await _settle(tester);
      showAddTask(context, DateTime(2026, 10, 28)).ignore();
      await _settle(tester);
      await tester.enterText(find.byType(TextField).first, 'Gửi báo giá');
      await tester.pump();
      await tester.tap(_primary(BottomSheet));
      await tester.pump();
      await _closeThenFinish(tester, repo.gate, started: () => repo.started, error: fail ? const TaskException(message) : null);
      expect(find.text('MÀN HAI'), findsOneWidget);
      if (fail) expect(find.text(message), findsOneWidget);
      sub.close();
      await _finish(tester);
    });

    testWidgets('hộp xóa sự kiện: đóng giữa chừng rồi $how', (tester) async {
      final repo = _Calendar();
      await _pump(tester, calendar: repo, second: const CalendarEventPage(eventId: 'e1'));
      await tester.ensureVisible(find.text(vi.calDelete).first);
      await tester.tap(find.text(vi.calDelete).first);
      await _settle(tester);
      await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text(vi.calDelete)));
      await tester.pump();
      await _closeThenFinish(tester, repo.gate, started: () => repo.started, error: fail ? CalendarException(message) : null);
      expect(find.byType(CalendarEventPage), findsOneWidget, reason: 'đóng hộp thoại không được kéo theo cả màn sự kiện');
      if (fail) expect(find.text(message), findsOneWidget);
      await _finish(tester);
    });

    testWidgets('màn sửa sự kiện: quay lại giữa chừng rồi $how', (tester) async {
      final repo = _Calendar();
      final (_, router) = await _pump(tester, calendar: repo);
      // Màn sửa đè lên "màn hai".
      Navigator.of(tester.element(find.text('MÀN HAI'))).push(MaterialPageRoute<void>(builder: (_) => const CalendarEventEditPage(eventId: 'e1'))).ignore();
      await _settle(tester);
      await tester.enterText(find.byType(TextField).first, 'Tên mới');
      await tester.pump();
      await tester.tap(find.text(vi.calQuickSave));
      await tester.pump();
      if (find.byType(Dialog).evaluate().isNotEmpty) {
        await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.byType(PillButton)).first);
        await tester.pump();
      }
      await _closeThenFinish(tester, repo.gate, started: () => repo.started, error: fail ? CalendarException(message) : null);
      expect(find.text('MÀN HAI'), findsOneWidget);
      expect(router.routerDelegate.currentConfiguration.matches.length, 2);
      if (fail) expect(find.text(message), findsOneWidget);
      await _finish(tester);
    });
  }

  testWidgets('màn sửa sự kiện đang bị một bảng khác che lúc lưu hỏng: màn vẫn dùng tiếp được, không kẹt ở trạng thái đang lưu', (tester) async {
    const message = 'Không lưu được. Kiểm tra mạng rồi thử lại.';
    final repo = _Calendar();
    await _pump(tester, calendar: repo);
    Navigator.of(tester.element(find.text('MÀN HAI'))).push(MaterialPageRoute<void>(builder: (_) => const CalendarEventEditPage(eventId: 'e1'))).ignore();
    await _settle(tester);
    await tester.enterText(find.byType(TextField).first, 'Tên mới');
    await tester.pump();
    await tester.tap(find.text(vi.calQuickSave));
    await tester.pump();
    if (find.byType(Dialog).evaluate().isNotEmpty) {
      await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.byType(PillButton)).first);
      await _settle(tester);
    }
    expect(repo.started, isTrue);
    showModalBottomSheet<void>(context: tester.element(find.byType(CalendarEventEditPage)), builder: (_) => const Text('BẢNG CHE')).ignore();
    await _settle(tester);
    repo.gate.completeError(const CalendarException(message));
    await _settle(tester);
    await tester.binding.handlePopRoute();
    await _settle(tester);
    expect(find.byType(CalendarEventEditPage), findsOneWidget);
    expect(find.text(message), findsWidgets);
    final save = tester.widget<PillButton>(find.ancestor(of: find.text(vi.calQuickSave), matching: find.byType(PillButton)).first);
    expect(save.onTap, isNotNull, reason: 'phải lưu lại được');
    await _finish(tester);
  });

  test('mọi pop() sau await trong app/lib đều kiểm isOnTop (hoặc có lý do)', () {
    // Đoạn mã → lý do an toàn. Chỉ thêm khi đóng bằng tay không thể xảy ra trước dòng đó.
    const allowed = <String, String>{
      "Navigator.of(ctx).pop();": 'trong onTap nhiều dòng (sắp xếp thư viện): bấm trực tiếp, không sau await',
      "if (nav.canPop()) nav.pop();": 'sau khi bảng CON trả kết quả: lớp trên cùng lúc đó là bảng này',
      "if (created == true && nav.canPop()) nav.pop();": 'sau khi bảng CON trả kết quả',
    };
    final bad = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      final lines = f.readAsLinesSync();
      var awaited = false;
      var depth = 0, start = -1;
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (start < 0 && RegExp(r'async\s*\{').hasMatch(line)) {
          start = depth;
          awaited = false;
        }
        depth += '{'.allMatches(line).length - '}'.allMatches(line).length;
        if (start < 0) continue;
        final pop = RegExp(r'\b(?:pop|maybePop|popUntil)\s*\(').hasMatch(line);
        // `onTap: () => Navigator.of(ctx).pop()` là thao tác bấm trực tiếp, không phải sau await.
        final tapped = RegExp(r'(onTap|onPressed)\s*:[^;]*=>[^;]*pop\(').hasMatch(line);
        final inCallback = f.path.endsWith('note_table_block.dart') && lines[i - 1].contains('onDelete: () {'); // bấm trực tiếp trong bảng tùy chọn
        if (pop && awaited && !tapped && !inCallback && !allowed.containsKey(line.trim())) {
          final near = lines.sublist(i < 3 ? 0 : i - 3, i + 1).join('\n');
          if (!near.contains('isOnTop(')) bad.add('${f.path}:${i + 1} ${line.trim()}');
        }
        if (RegExp(r'\bawait\b').hasMatch(line)) awaited = true;
        if (depth <= start) start = -1;
      }
    }
    expect(bad, isEmpty, reason: 'đóng sau await phải kiểm isOnTop(context) — bảng đang trượt đi vẫn còn mounted');
  });
}
