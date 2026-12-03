import 'dart:async';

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

/// Chạm một điều khiển trong sheet (cuộn tới nó trước vì sheet có thể dài hơn màn hình).
Future<void> tapIn(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  await tester.pump();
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

  for (final role in [WorkspaceRole.commenter, WorkspaceRole.viewer]) {
    testWidgets('${role.name} không thấy nút giao việc', (tester) async {
      await pump(tester, role: role);
      expect(find.byKey(const Key('assign-b5')), findsNothing);
    });
  }

  testWidgets('giao việc: chọn người và hạn rồi Xong → việc có liên kết ghi chú, hiện thẻ người nhận + hạn ở dòng', (tester) async {
    final c = await pump(tester);
    expect(find.byKey(const Key('task-chip-b5')), findsNothing);
    await tester.tap(find.byKey(const Key('assign-b5')));
    await tester.pumpAndSettle();
    expect(find.text('Giao việc'), findsOneWidget);
    expect(find.text('Phân công'), findsWidgets);
    await tapIn(tester, 'as-assignee-u2');
    await tapIn(tester, 'as-quick-tomorrow');
    await tapIn(tester, 'as-done');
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
    await tapIn(tester, 'as-assignee-u2');
    await tapIn(tester, 'as-done');
    await settle(tester);
    await tester.tap(find.byKey(const Key('assign-b5')));
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byKey(const Key('as-assignee-u2')), matching: find.byKey(const Key('as-radio-on'))), findsOneWidget);
    await tapIn(tester, 'as-assignee-u3');
    await tapIn(tester, 'as-done');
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
    await tapIn(tester, 'as-done');
    await settle(tester);
    expect(find.text('Hãy nhập nội dung việc trước khi giao.'), findsOneWidget);
    expect(c.read(tasksProvider).value!.tasks, isEmpty);
  });

  testWidgets('tích khối việc trong ghi chú → việc đã giao trên lịch cũng xong', (tester) async {
    final c = await pump(tester);
    await tester.tap(find.byKey(const Key('assign-b5')));
    await tester.pumpAndSettle();
    await tapIn(tester, 'as-done');
    await settle(tester);
    expect(c.read(tasksProvider).value!.byId('k0')!.done, isFalse);
    // b5 là khối việc thứ hai trong n1; nút tích theo thứ tự: b4, b5, b6.
    await tester.tap(find.bySemanticsLabel('Tích hoàn thành việc').first);
    await settle(tester);
    expect(c.read(tasksProvider).value!.byId('k0')!.done, isTrue);
  });

  testWidgets('tích việc ở LỊCH → khối trong ghi chú đang mở cũng được tích (và không dội lại thành vòng lặp)', (tester) async {
    final c = await pump(tester);
    await tester.tap(find.byKey(const Key('assign-b5')));
    await tester.pumpAndSettle();
    await tapIn(tester, 'as-done');
    await settle(tester);
    bool b5Done() => c.read(editorProvider(const EditorArgs(noteId: 'n1'))).value!.doc.blocks.firstWhere((b) => b.id == 'b5').done;
    expect(b5Done(), isFalse);
    // Repository giả trễ bằng Timer: không `await` trực tiếp (sẽ treo dưới đồng hồ giả), để `settle` chạy đồng hồ.
    unawaited(c.read(tasksProvider.notifier).toggleDone('k0'));
    await settle(tester);
    expect(b5Done(), isTrue);
    expect(c.read(tasksProvider).value!.byId('k0')!.done, isTrue, reason: 'không bị đảo ngược bởi chiều kia');
    // bỏ tích ở lịch → khối bỏ tích theo
    unawaited(c.read(tasksProvider.notifier).toggleDone('k0'));
    await settle(tester);
    expect(b5Done(), isFalse);
    expect(c.read(tasksProvider).value!.byId('k0')!.done, isFalse);
  });

  testWidgets('đổi chữ khối việc đã giao → tiêu đề việc trên lịch đổi theo', (tester) async {
    final c = await pump(tester);
    await tester.tap(find.byKey(const Key('assign-b5')));
    await tester.pumpAndSettle();
    await tapIn(tester, 'as-done');
    await settle(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Phân công'), 'Phân công lại');
    await settle(tester);
    expect(c.read(tasksProvider).value!.byId('k0')!.title, 'Phân công lại');
  });

  testWidgets('hạn có giờ gần nửa đêm hiện đúng ngày theo múi giờ người xem (02:00 Việt Nam = hôm trước theo UTC)', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('assign-b5')));
    await tester.pumpAndSettle();
    await tapIn(tester, 'as-quick-tomorrow');
    await tapIn(tester, 'as-time-toggle');
    await tester.ensureVisible(find.byKey(const Key('as-time')));
    await tester.tap(find.byKey(const Key('as-time')));
    await tester.pumpAndSettle();
    // Bộ chọn giờ ở chế độ nhập: nhập 02:00.
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(fields.evaluate().length - 2), '02');
    await tester.enterText(fields.at(fields.evaluate().length - 1), '00');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tapIn(tester, 'as-done');
    await settle(tester);
    expect(find.descendant(of: find.byKey(const Key('task-chip-b5')), matching: find.text('27/10')), findsOneWidget);
  });

  testWidgets('ghi chú chưa lưu (chưa có mã): báo hãy lưu trước, không mở sheet', (tester) async {
    await pump(tester, args: const EditorArgs(start: 'checklist'));
    final assignButtons = find.byWidgetPredicate((w) => w.key.toString().startsWith("[<'assign-"));
    expect(assignButtons, findsWidgets);
    await tester.tap(assignButtons.first);
    await tester.pumpAndSettle();
    expect(find.text('Hãy lưu ghi chú trước khi giao việc.'), findsOneWidget);
    expect(find.text('Giao việc'), findsNothing, reason: 'không có sheet (chỉ có nhãn nút bị ẩn)');
  });

  testWidgets('nút giao việc đủ 44dp và có tên cho trình đọc màn hình', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    expect(tester.getSize(find.byKey(const Key('assign-b5'))).height, greaterThanOrEqualTo(44));
    expect(find.bySemanticsLabel('Giao việc'), findsWidgets);
    handle.dispose();
  });
}
