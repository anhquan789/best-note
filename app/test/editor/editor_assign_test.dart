import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_note_documents_repository.dart';
import 'package:best_note/data/fake/fake_tasks_repository.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

Future<ProviderContainer> pump(WidgetTester tester, {WorkspaceRole role = WorkspaceRole.owner, FakeTasksRepository? tasks, EditorArgs args = const EditorArgs(noteId: 'n1')}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  var n = 0;
  final c = ProviderContainer(overrides: [
    noteDocumentsRepositoryProvider.overrideWithValue(FakeNoteDocumentsRepository()),
    tasksRepositoryProvider.overrideWithValue(tasks ?? FakeTasksRepository(empty: true)),
    clockProvider.overrideWithValue(() => DateTime(2026, 10, 26, 10)),
    currentRoleProvider.overrideWith(() => _Role(role)),
    taskIdProvider.overrideWithValue(() => 'k${n++}'),
  ]);
  addTearDown(c.dispose);
  c.listen(membersProvider, (_, _) {}); // bản giả trễ bằng Timer: nạp sẵn
  c.listen(tasksProvider, (_, _) {});
  final router = GoRouter(initialLocation: '/home', routes: [
    GoRoute(path: '/home', builder: (_, _) => const SizedBox()),
    GoRoute(path: '/page', builder: (_, _) => Scaffold(body: EditorPage(args: args))),
    GoRoute(path: '/notes', builder: (_, _) => const Text('LIST')),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp.router(debugShowCheckedModeBanner: false, theme: buildTheme(Brightness.light), routerConfig: router)));
  router.go('/page');
  await settle(tester);
  return c;
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
}

void main() {
  setUpAll(loadTestFonts);

  // n1 của dữ liệu mẫu: b4 (xong), b5 "Phân công", b6 "Đặt phòng họp" là khối việc; b2 là đoạn văn.
  testWidgets('người có quyền giao thấy nút giao việc ở mọi khối việc và chỉ ở khối việc', (tester) async {
    await pump(tester);
    for (final id in ['b4', 'b5', 'b6']) {
      expect(find.byKey(Key('assign-$id')), findsOneWidget, reason: id);
    }
    expect(find.byKey(const Key('assign-b2')), findsNothing);
    expect(find.byKey(const Key('assign-b1')), findsNothing);
  });

  testWidgets('người bình luận và người xem không thấy nút giao việc', (tester) async {
    for (final role in [WorkspaceRole.commenter, WorkspaceRole.viewer]) {
      await pump(tester, role: role);
      expect(find.byKey(const Key('assign-b5')), findsNothing, reason: '$role');
    }
  });

  testWidgets('giao việc: chọn người và hạn rồi Xong → việc có liên kết ghi chú, hiện thẻ người nhận + hạn ở dòng', (tester) async {
    final c = await pump(tester);
    expect(find.byKey(const Key('task-chip-b5')), findsNothing);
    await tester.tap(find.byKey(const Key('assign-b5')));
    await tester.pumpAndSettle();
    expect(find.text('Giao việc'), findsOneWidget);
    expect(find.text('Phân công'), findsWidgets);
    await tester.tap(find.byKey(const Key('as-assignee-u2')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('as-quick-tomorrow')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('as-done')));
    await settle(tester);
    final t = c.read(tasksProvider).value!.tasks.single;
    expect((t.title, t.assigneeId, t.noteId, t.blockId), ('Phân công', 'u2', 'n1', 'b5'));
    expect(t.dueDate, DateTime.utc(2026, 10, 27));
    expect(find.byKey(const Key('task-chip-b5')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('task-chip-b5')), matching: find.text('27/10')), findsOneWidget);
    expect(find.byKey(const Key('task-chip-b6')), findsNothing);
  });

  testWidgets('mở lại việc đã giao: sheet điền sẵn người nhận; giao lại không tạo việc thứ hai', (tester) async {
    final c = await pump(tester);
    await tester.tap(find.byKey(const Key('assign-b5')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('as-assignee-u2')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('as-done')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('assign-b5')));
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byKey(const Key('as-assignee-u2')), matching: find.byKey(const Key('as-radio-on'))), findsOneWidget);
    await tester.tap(find.byKey(const Key('as-assignee-u3')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('as-done')));
    await settle(tester);
    final tasks = c.read(tasksProvider).value!.tasks;
    expect(tasks, hasLength(1));
    expect(tasks.single.assigneeId, 'u3');
  });

  testWidgets('khối việc còn trống: báo lỗi, không tạo việc', (tester) async {
    final c = await pump(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Phân công'), '');
    await tester.pump();
    await tester.tap(find.byKey(const Key('assign-b5')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('as-done')));
    await settle(tester);
    expect(find.text('Hãy nhập nội dung việc trước khi giao.'), findsOneWidget);
    expect(c.read(tasksProvider).value!.tasks, isEmpty);
  });

  testWidgets('tích khối việc trong ghi chú → việc đã giao trên lịch cũng xong', (tester) async {
    final c = await pump(tester);
    await tester.tap(find.byKey(const Key('assign-b5')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('as-done')));
    await settle(tester);
    expect(c.read(tasksProvider).value!.byId('k0')!.done, isFalse);
    // b5 là khối việc thứ hai trong n1; nút tích theo thứ tự: b4, b5, b6.
    await tester.tap(find.bySemanticsLabel('Tích hoàn thành việc').first);
    await settle(tester);
    expect(c.read(tasksProvider).value!.byId('k0')!.done, isTrue);
  });

  testWidgets('đổi chữ khối việc đã giao → tiêu đề việc trên lịch đổi theo', (tester) async {
    final c = await pump(tester);
    await tester.tap(find.byKey(const Key('assign-b5')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('as-done')));
    await settle(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Phân công'), 'Phân công lại');
    await settle(tester);
    expect(c.read(tasksProvider).value!.byId('k0')!.title, 'Phân công lại');
  });

  testWidgets('nút giao việc đủ 44dp và có tên cho trình đọc màn hình', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    expect(tester.getSize(find.byKey(const Key('assign-b5'))).height, greaterThanOrEqualTo(44));
    expect(find.bySemanticsLabel('Giao việc'), findsWidgets);
    handle.dispose();
  });
}
