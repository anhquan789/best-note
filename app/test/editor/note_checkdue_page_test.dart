import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_reminder_permission_service.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/note_view_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/reminders/reminder_permission.dart';
import 'package:best_note/data/repositories/tasks_repository.dart';
import 'package:best_note/features/editor/note_checkdue_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class FakeDueTasks implements TasksRepository {
  FakeDueTasks(this.items);
  final List<DayTask> items;
  final created = <DayTask>[], updated = <DayTask>[];
  @override
  Future<TasksData> load({required DateTime today, required DateTime from, required DateTime to}) async => TasksData(tasks: List.of(items), from: from, to: to);
  @override
  Future<DayTask> create(DayTask task) async {
    final saved = task.copyWith(revision: 1);
    created.add(saved);
    return saved;
  }

  @override
  Future<DayTask> update(DayTask task) async {
    final saved = task.copyWith(revision: task.revision + 1);
    updated.add(saved);
    return saved;
  }
}

const vn = 'Asia/Ho_Chi_Minh';
final today = DateTime(2026, 12, 4, 10);
DateTime day(int off) => DateTime.utc(2026, 12, 4 + off);

const doc = NoteDocument(id: 'n1', title: 'Danh sách việc tuần này', blocks: [
  DocBlock(id: 'a', kind: DocBlockKind.task, text: 'Gửi báo giá'),
  DocBlock(id: 'b', kind: DocBlockKind.task, text: 'Chốt lịch demo'),
  DocBlock(id: 'c', kind: DocBlockKind.task, text: 'Việc chưa có hạn'),
  DocBlock(id: 'd', kind: DocBlockKind.task, text: 'Việc đã xong', done: true),
  DocBlock(id: 'p', kind: DocBlockKind.paragraph, text: 'Ghi chú thường'),
]);

late FakeDueTasks repo;
late FakeReminderPermissionService perm;

List<DayTask> seed() => [
      DayTask.dated(id: 'ta', title: 'Gửi báo giá', dueDate: day(-1), noteId: 'n1', blockId: 'a', revision: 1),
      DayTask.dated(id: 'tb', title: 'Chốt lịch demo', dueDate: day(0), noteId: 'n1', blockId: 'b', revision: 1, remindMinutes: 15),
    ];

Future<void> pump(WidgetTester tester, {NoteDocument d = doc, WorkspaceRole role = WorkspaceRole.owner, ReminderPermission permission = ReminderPermission.granted, ReminderPermission? onRequest, bool release = false, double scale = 1, Object? error, List<DayTask>? tasks}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  repo = FakeDueTasks(tasks ?? seed());
  perm = FakeReminderPermissionService(permission, onRequest: onRequest);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      noteViewDocProvider('n1').overrideWith((ref) async {
        if (error != null) throw error;
        return d;
      }),
      tasksRepositoryProvider.overrideWithValue(repo),
      clockProvider.overrideWithValue(() => today),
      currentRoleProvider.overrideWith(() => _Role(role)),
      taskIdProvider.overrideWithValue(() => 'new-task'),
      releaseModeProvider.overrideWithValue(release),
      reminderPermissionServiceProvider.overrideWithValue(release ? null : perm),
    ],
    child: MaterialApp(
      theme: buildTheme(Brightness.light),
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: c!),
      home: const NoteCheckDuePage(noteId: 'n1'),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

Future<void> tapKey(WidgetTester tester, String k) async {
  final f = find.byKey(Key(k));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await settle(tester);
}

/// SCR-NOTE-CHECKDUE: checklist có hạn và nhắc.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('liệt kê các việc cần làm của ghi chú (bỏ đoạn thường) với chip hạn đúng trạng thái và tóm tắt', (tester) async {
    await pump(tester);
    for (final id in ['a', 'b', 'c', 'd']) {
      expect(find.byKey(Key('cd-row-$id')), findsOneWidget, reason: id);
    }
    expect(find.byKey(const Key('cd-row-p')), findsNothing);
    expect(find.text('4 việc'), findsOneWidget);
    expect(find.text('1 hôm nay'), findsOneWidget);
    expect(find.text('1 quá hạn'), findsOneWidget);
    expect(find.text('1 đã xong'), findsOneWidget);
    expect(find.text('Chưa đặt hạn'), findsNWidgets(2), reason: 'việc c và việc d (đã xong) đều chưa đặt hạn');
    await unmount(tester);
  });

  testWidgets('chạm một việc: mở sheet, đặt hạn Hôm nay + nhắc 15 phút, lưu → tạo việc có mức nhắc', (tester) async {
    await pump(tester);
    await tapKey(tester, 'cd-row-c');
    expect(find.byKey(const Key('as-remind-15')), findsOneWidget);
    await tapKey(tester, 'as-quick-today');
    await tapKey(tester, 'as-remind-15');
    await tapKey(tester, 'as-done');
    await tester.pump(const Duration(milliseconds: 600));
    expect(repo.created, hasLength(1));
    expect((repo.created.single.blockId, repo.created.single.remindMinutes, repo.created.single.noteId), ('c', 15, 'n1'));
    expect(find.text('Đã lưu hạn'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('sửa việc đã có: đổi mức nhắc thành không nhắc giữ nguyên hạn', (tester) async {
    await pump(tester);
    await tapKey(tester, 'cd-row-b');
    await tapKey(tester, 'as-remind-none');
    await tapKey(tester, 'as-done');
    await tester.pump(const Duration(milliseconds: 600));
    expect(repo.updated.single.id, 'tb');
    expect(repo.updated.single.remindMinutes, isNull);
    expect(repo.updated.single.dueDate, day(0));
    await unmount(tester);
  });

  testWidgets('người xem: chạm việc chỉ báo không đặt được hạn, không mở sheet; có giải thích', (tester) async {
    await pump(tester, role: WorkspaceRole.viewer);
    expect(find.text('Bạn chỉ có quyền xem hoặc bình luận nên không đặt được hạn.'), findsOneWidget);
    await tapKey(tester, 'cd-row-c');
    expect(find.byKey(const Key('as-remind-15')), findsNothing);
    expect(find.text('Chỉ người chỉnh sửa trở lên mới đặt được hạn.'), findsOneWidget);
    expect(repo.created, isEmpty);
    await unmount(tester);
  });

  group('quyền thông báo', () {
    testWidgets('có việc đã đặt nhắc mà chưa cấp quyền: hiện thẻ giải thích; bật thì thẻ biến mất', (tester) async {
      await pump(tester, permission: ReminderPermission.notDetermined, onRequest: ReminderPermission.granted);
      expect(find.byKey(const Key('cd-gate')), findsOneWidget);
      await tapKey(tester, 'cd-gate-enable');
      expect(perm.requestCalls, 1);
      expect(find.byKey(const Key('cd-gate')), findsNothing);
      await unmount(tester);
    });

    testWidgets('đã cấp quyền: không hiện thẻ', (tester) async {
      await pump(tester);
      expect(find.byKey(const Key('cd-gate')), findsNothing);
      await unmount(tester);
    });

    testWidgets('chưa cấp quyền nhưng không việc nào đặt nhắc: không làm phiền', (tester) async {
      await pump(tester, permission: ReminderPermission.notDetermined, tasks: [seed().first]);
      expect(find.byKey(const Key('cd-gate')), findsNothing);
      await unmount(tester);
    });

    testWidgets('lời nhắc chưa khả dụng (bản release): báo rõ, sheet không có phần nhắc, hạn vẫn đặt được', (tester) async {
      await pump(tester, release: true);
      expect(find.text('Lời nhắc chưa khả dụng ở bản này. Hạn vẫn hiện trên Lịch.'), findsOneWidget);
      await tapKey(tester, 'cd-row-c');
      expect(find.byKey(const Key('as-quick-today')), findsOneWidget);
      expect(find.byKey(const Key('as-remind-15')), findsNothing);
      await unmount(tester);
    });
  });

  testWidgets('ghi chú không có việc cần làm: trạng thái rỗng', (tester) async {
    await pump(tester, d: const NoteDocument(id: 'n1', title: 'Trống', blocks: [DocBlock(id: 'p', kind: DocBlockKind.paragraph, text: 'chỉ có chữ')]));
    expect(find.text('Chưa có việc cần làm'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('lỗi tải ghi chú: hiện thông báo và nút Thử lại', (tester) async {
    await pump(tester, error: Exception('x'));
    expect(find.text('Không mở được ghi chú'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('tên việc, hạn, trạng thái và mức nhắc có cho trình đọc màn hình; chữ lớn 200% không tràn', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester, scale: 2);
    expect(find.bySemanticsLabel(RegExp('^Chốt lịch demo, hạn .*hôm nay, nhắc trước 15 phút')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Gửi báo giá, hạn .*quá hạn')), findsOneWidget);
    expect(tester.takeException(), isNull);
    h.dispose();
    await unmount(tester);
  });
}
