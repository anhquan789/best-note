import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_tasks_repository.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/reminders/task_reminders.dart';
import 'package:best_note/features/calendar/widgets/day_tasks.dart';
import 'package:best_note/features/calendar/widgets/task_edit_sheet.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

/// Q295: sửa tên, dời ngày, đổi giờ, nhắc và xóa việc (có Hoàn tác).
class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

/// Xóa luôn lỗi (đĩa hỏng, kho đóng).
class _BrokenRemove extends FakeTasksRepository {
  @override
  Future<void> remove(String id) async => throw StateError('hỏng');
}

final l = lookupAppLocalizations(const Locale('vi'));
final _now = DateTime(2026, 12, 26, 9);

void main() {
  setUpAll(loadTestFonts);
  late FakeTasksRepository repo;
  late ProviderContainer c;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  List<DayTask> tasks() => c.read(tasksProvider).requireValue.tasks;
  DayTask byId(String id) => tasks().firstWhere((t) => t.id == id);

  Future<void> boot(WidgetTester tester, {WorkspaceRole role = WorkspaceRole.owner, List<DayTask> extra = const [], FakeTasksRepository? store}) async {
    await tester.binding.setSurfaceSize(const Size(402, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    repo = store ?? FakeTasksRepository();
    final router = GoRouter(routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(
          body: Consumer(builder: (context, ref, _) {
            final data = ref.watch(tasksProvider).asData?.value;
            final labels = ref.watch(calendarLabelsProvider);
            return ListView(children: [for (final t in data?.tasks ?? const <DayTask>[]) TaskLine(key: ValueKey(t.id), task: t, labels: labels, canEdit: role.canEdit)]);
          }),
        ),
      ),
      GoRoute(path: '/notes/edit/:id', builder: (_, s) => Scaffold(body: Text('GHI CHÚ ${s.pathParameters['id']}'))),
    ]);
    await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [tasksRepositoryProvider.overrideWithValue(repo), currentRoleProvider.overrideWith(() => _Role(role)), clockProvider.overrideWithValue(() => _now)],
      child: MaterialApp.router(theme: buildTheme(Brightness.light), routerConfig: router),
    ));
    c = ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
    await settle(tester);
    for (final t in extra) {
      final done = repo.create(t);
      await settle(tester);
      await done;
    }
    if (extra.isNotEmpty) {
      c.invalidate(tasksProvider);
      await settle(tester);
    }
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 6));
  }

  Future<void> open(WidgetTester tester, String id) async {
    await tester.tap(find.byKey(Key('task-open-$id')));
    await settle(tester);
  }

  testWidgets('sửa tên, ngày, giờ và nhắc rồi Lưu', (tester) async {
    await boot(tester);
    await open(tester, 't2');
    await tester.enterText(find.byKey(const Key('task-title-field')), 'Gửi báo giá mới');
    await tester.tap(find.byKey(const Key('task-date-next')));
    await tester.tap(find.byKey(const Key('task-time-600')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('task-remind-60')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('task-save')));
    await settle(tester);
    final t = byId('t2');
    expect((t.title, t.dayIn('Asia/Ho_Chi_Minh'), t.minutesIn(c.read(viewerTzProvider)), t.remindMinutes), ('Gửi báo giá mới', DateTime(2026, 12, 27), 600, 60));
    expect(find.byKey(const Key('task-title-field')), findsNothing, reason: 'bảng đã đóng');
    await close(tester);
  });

  testWidgets('chỉ trường đã đổi mới ghi: thay đổi từ nơi khác không bị đè', (tester) async {
    await boot(tester);
    await open(tester, 't2');
    repo.simulateRemoteToggle('t2');
    c.invalidate(tasksProvider);
    await settle(tester);
    await tester.enterText(find.byKey(const Key('task-title-field')), 'Tên mới');
    await tester.tap(find.byKey(const Key('task-save')));
    await settle(tester);
    expect((byId('t2').title, byId('t2').done), ('Tên mới', true));
    await close(tester);
  });

  testWidgets('tên rỗng thì báo và không đóng bảng', (tester) async {
    await boot(tester);
    await open(tester, 't2');
    await tester.enterText(find.byKey(const Key('task-title-field')), '   ');
    await tester.tap(find.byKey(const Key('task-save')));
    await settle(tester);
    expect(find.text(l.errTaskTitleEmpty), findsOneWidget);
    expect(byId('t2').title, 'Gửi báo giá cho Kuma');
    await close(tester);
  });

  testWidgets('xóa rồi Hoàn tác; việc đã xóa không còn lời nhắc', (tester) async {
    await boot(tester);
    await open(tester, 't2');
    await tester.tap(find.byKey(const Key('task-delete')));
    await settle(tester);
    expect(tasks().where((t) => t.title == 'Gửi báo giá cho Kuma'), isEmpty);
    expect(planTaskReminders(tasks(), now: _now.toUtc(), viewerTz: 'Asia/Ho_Chi_Minh').where((r) => r.title.contains('Kuma')), isEmpty);
    await tester.tap(find.text(l.noteActUndo));
    await settle(tester);
    expect(tasks().where((t) => t.title == 'Gửi báo giá cho Kuma'), hasLength(1));
    await close(tester);
  });

  testWidgets('việc gắn với khối ghi chú: không sửa tên ở đây, mở được ghi chú, xóa được', (tester) async {
    await boot(tester, extra: [DayTask.dated(id: 'kb', title: 'Từ ghi chú', dueDate: _now, noteId: 'n9', blockId: 'b1')]);
    await open(tester, 'kb');
    expect(find.byKey(const Key('task-title-field')), findsNothing);
    expect(find.text(l.dayTaskFromNote), findsOneWidget);
    await tester.tap(find.byKey(const Key('task-open-note')));
    await settle(tester);
    expect(find.text('GHI CHÚ n9'), findsOneWidget);
    await close(tester);
  });

  testWidgets('việc cũ trước năm 2000 (nhập từ tệp): bộ chọn ngày vẫn mở được', (tester) async {
    await boot(tester);
    showTaskEditSheet(tester.element(find.byType(ListView)), DayTask.dated(id: 'xua', title: 'Việc xưa', dueDate: DateTime.utc(1985, 3, 2)));
    await settle(tester);
    await tester.tap(find.byKey(const Key('task-date')));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await close(tester);
  });

  testWidgets('thanh Hoàn tác tự tắt, không nằm lại mãi', (tester) async {
    await boot(tester);
    await open(tester, 't2');
    await tester.tap(find.byKey(const Key('task-delete')));
    await settle(tester);
    expect(find.text(l.noteActUndo), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await settle(tester);
    expect(find.text(l.noteActUndo), findsNothing);
    await close(tester);
  });

  testWidgets('tạo lại việc đã bị xóa giữ trạng thái xong, người được giao và ghi chú nguồn', (tester) async {
    await boot(tester, extra: [DayTask.dated(id: 'kb', title: 'Từ ghi chú', dueDate: DateTime.utc(2026, 12, 26), noteId: 'n9', blockId: 'b1', assigneeId: 'u5', done: true)]);
    await open(tester, 'kb');
    await tester.tap(find.byKey(const Key('task-date-next')));
    await tester.tap(find.byKey(const Key('task-remind-60')));
    await tester.pump();
    final gone = repo.remove('kb');
    await settle(tester);
    await gone;
    c.invalidate(tasksProvider);
    await settle(tester);
    await tester.tap(find.byKey(const Key('task-save')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('task-recreate')));
    await settle(tester);
    final t = tasks().singleWhere((t) => t.title == 'Từ ghi chú');
    expect((t.id == 'kb', t.done, t.assigneeId, t.noteId, t.blockId, t.dueDate, t.remindMinutes), (false, true, 'u5', 'n9', 'b1', DateTime.utc(2026, 12, 27), 60));
    await close(tester);
  });

  testWidgets('chỉ đổi giờ của việc có giờ: giữ ngày; xóa rồi Hoàn tác giữ nguyên giờ, múi giờ và nhắc', (tester) async {
    await boot(tester, extra: [DayTask.timed(id: 'g', title: 'Gọi khách', dueUtc: DateTime.utc(2026, 12, 26, 3), tz: 'Asia/Tokyo', remindMinutes: 15)]);
    final tz = c.read(viewerTzProvider);
    final day = byId('g').dayIn(tz);
    await open(tester, 'g');
    await tester.tap(find.byKey(const Key('task-time-900')));
    await tester.tap(find.byKey(const Key('task-save')));
    await settle(tester);
    final edited = byId('g');
    expect((edited.dayIn(tz), edited.minutesIn(tz), edited.remindMinutes), (day, 900, 15));
    await open(tester, 'g');
    await tester.tap(find.byKey(const Key('task-delete')));
    await settle(tester);
    await tester.tap(find.text(l.noteActUndo));
    await settle(tester);
    final back = tasks().singleWhere((t) => t.title == 'Gọi khách');
    expect((back.dueUtc, back.tz, back.remindMinutes), (edited.dueUtc, edited.tz, 15));
    await close(tester);
  });

  testWidgets('xóa bị lỗi: báo rõ, việc hiện lại, bảng còn mở', (tester) async {
    await boot(tester, store: _BrokenRemove());
    await open(tester, 't2');
    await tester.tap(find.byKey(const Key('task-delete')));
    await settle(tester);
    expect(find.text(l.errTaskSaveFailed), findsOneWidget);
    expect(find.text(l.noteActUndo), findsNothing);
    expect(byId('t2').title, 'Gửi báo giá cho Kuma');
    await close(tester);
  });

  testWidgets('bấm Xóa khi việc đã bị xóa ở nơi khác: báo không còn', (tester) async {
    await boot(tester);
    await open(tester, 't2');
    final gone = repo.remove('t2');
    await settle(tester);
    await gone;
    c.invalidate(tasksProvider);
    await settle(tester);
    await tester.tap(find.byKey(const Key('task-delete')));
    await settle(tester);
    expect(find.text(l.errTaskNotFoundDeleted), findsOneWidget);
    await close(tester);
  });

  testWidgets('người chỉ xem không mở được bảng sửa', (tester) async {
    await boot(tester, role: WorkspaceRole.viewer);
    expect(find.byKey(const Key('task-open-t2')), findsNothing);
    await close(tester);
  });

  testWidgets('việc đã bị xóa ở máy khác: Lưu báo rõ, giữ chữ, tạo lại được', (tester) async {
    await boot(tester);
    await open(tester, 't2');
    await tester.enterText(find.byKey(const Key('task-title-field')), 'Chữ tôi gõ');
    final gone = repo.remove('t2');
    await settle(tester);
    await gone;
    c.invalidate(tasksProvider);
    await settle(tester);
    await tester.tap(find.byKey(const Key('task-save')));
    await settle(tester);
    expect(find.text(l.errTaskNotFoundDeleted), findsOneWidget);
    expect(find.text('Chữ tôi gõ'), findsOneWidget);
    expect(tasks().where((t) => t.title == 'Chữ tôi gõ'), isEmpty, reason: 'không lặng lẽ tạo lại');
    await tester.tap(find.byKey(const Key('task-recreate')));
    await settle(tester);
    expect(tasks().where((t) => t.title == 'Chữ tôi gõ'), hasLength(1));
    await close(tester);
  });
}
