import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/l10n/role_l10n.dart';
import 'package:best_note/data/fake/fake_folders_repository.dart';
import 'package:best_note/data/fake/fake_members_repository.dart';
import 'package:best_note/data/fake/fake_note_actions_repository.dart';
import 'package:best_note/data/fake/fake_notes_repository.dart';
import 'package:best_note/data/fake/fake_templates_repository.dart';
import 'package:best_note/data/fake/fake_trash_repository.dart';
import 'package:best_note/data/providers/folders_providers.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/templates_providers.dart';
import 'package:best_note/data/providers/trash_providers.dart';
import 'package:best_note/features/calendar/meeting_tasks_page.dart';
import 'package:best_note/features/folders/folders_page.dart';
import 'package:best_note/features/members/members_page.dart';
import 'package:best_note/features/notes/note_actions_sheet.dart';
import 'package:best_note/features/notes/pinned_page.dart';
import 'package:best_note/features/notes/quick_note_page.dart';
import 'package:best_note/features/notes/templates_page.dart';
import 'package:best_note/features/tags/tags_page.dart';
import 'package:best_note/features/trash/trash_page.dart';
import 'package:best_note/features/workspace_admin/ws_member_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:best_note/core/state/prefs.dart';

import '../support/leave_harness.dart';
import '../support/meeting_page_fixtures.dart';
import '../support/test_fonts.dart';

/// Q343: nút trên thông báo còn hiện sau khi đã rời màn. Bấm vào phải làm đúng việc, không lỗi.
class _Trash extends FakeTrashRepository {
  final restored = <String>[], undone = <String>[];
  @override
  Future<void> restore(String id) async => restored.add(id);
  @override
  Future<void> undoRestore(String id) async => undone.add(id);
}

void main() {
  setUpAll(loadTestFonts);

  Future<void> tapAction(WidgetTester tester, String label) async {
    final action = find.widgetWithText(SnackBarAction, label);
    expect(action, findsOneWidget, reason: 'thông báo có nút $label còn hiện ở trang đang mở');
    await tester.tap(action);
    await wait(tester);
    expect(tester.takeException(), isNull);
  }

  Future<void> pickRole(WidgetTester tester) async {
    await press(tester, find.text(vi.roleName(WorkspaceRole.editor)).last);
    await press(tester, find.text('Lưu vai trò'));
  }

  testWidgets('thư mục: Hoàn tác sắp xếp sau khi rời trang thì trả lại thứ tự', (tester) async {
    final repo = FakeFoldersRepository();
    final router = await openPage(tester, (_) => const FoldersPage(), [foldersRepositoryProvider.overrideWithValue(repo)]);
    Future<List<String>> order() async => [for (final f in (await tester.runAsync(repo.load))!) f.id];
    final before = await order();
    await press(tester, find.bySemanticsLabel(RegExp('^Thao tác thư mục ')).first);
    await press(tester, find.text(vi.foldersActDown));
    expect(await order(), isNot(before));
    await leave(tester, router);
    await tapAction(tester, vi.foldersUndo);
    expect(await order(), before);
  });

  testWidgets('mẫu: Hoàn tác xóa sau khi rời trang thì mẫu trở lại', (tester) async {
    final repo = FakeTemplatesRepository();
    final router = await openPage(tester, (_) => const TemplatesPage(), [templatesRepositoryProvider.overrideWithValue(repo)]);
    Future<int> count() async => (await tester.runAsync(repo.load))!.length;
    final before = await count();
    for (var i = 0; i < 12 && find.bySemanticsLabel('Thao tác mẫu Họp 1-1 với khách').evaluate().isEmpty; i++) {
      await press(tester, find.bySemanticsLabel('Mẫu sau'));
    }
    await press(tester, find.bySemanticsLabel('Thao tác mẫu Họp 1-1 với khách'));
    await press(tester, find.text('Xóa mẫu'));
    expect(await count(), before - 1);
    await leave(tester, router);
    await tapAction(tester, vi.noteActUndo);
    expect(await count(), before);
  });

  testWidgets('thùng rác: Hoàn tác khôi phục sau khi rời trang thì ghi chú về lại thùng rác', (tester) async {
    final repo = _Trash();
    final router = await openPage(tester, (_) => const TrashPage(), [trashRepositoryProvider.overrideWithValue(repo)]);
    await press(tester, find.text('Khôi phục').first);
    expect(repo.restored, hasLength(1));
    await leave(tester, router);
    await tapAction(tester, vi.trashUndo);
    expect(repo.undone, repo.restored);
  });

  testWidgets('trang thành viên: Hoàn tác đổi vai trò sau khi rời trang', (tester) async {
    final repo = FakeMembersRepository();
    final router = await openPage(tester, (_) => const MembersPage(), [membersRepositoryProvider.overrideWithValue(repo)]);
    Future<WorkspaceRole> role() async => (await tester.runAsync(repo.load))!.firstWhere((m) => m.id == 'u4').role;
    final before = await role();
    final row = find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'Đổi vai trò của Minh Nguyễn');
    await tester.scrollUntilVisible(row, 200, scrollable: find.byType(Scrollable).last);
    await press(tester, row);
    await pickRole(tester);
    expect(await role(), isNot(before));
    await leave(tester, router);
    await tapAction(tester, vi.membersPageUndo);
    expect(await role(), before);
  });

  testWidgets('chi tiết thành viên: Hoàn tác đổi vai trò sau khi rời trang', (tester) async {
    final repo = FakeMembersRepository();
    final router = await openPage(tester, (_) => const WsMemberDetailPage(memberId: 'u4'), [membersRepositoryProvider.overrideWithValue(repo)]);
    Future<WorkspaceRole> role() async => (await tester.runAsync(repo.load))!.firstWhere((m) => m.id == 'u4').role;
    final before = await role();
    await press(tester, find.byKey(const Key('change-role')));
    await pickRole(tester);
    expect(await role(), isNot(before));
    await leave(tester, router);
    await tapAction(tester, vi.wsAdminUndo);
    expect(await role(), before);
  });

  testWidgets('việc từ họp: Hoàn tác đánh dấu xong sau khi rời trang', (tester) async {
    await pumpMeetingPage(tester, path: '/calendar/meetings/tasks', page: const MeetingTasksPage());
    await tapMeetingKey(tester, 'mt-tick-t1');
    meetingRouter.go('/');
    await wait(tester);
    await tapAction(tester, vi.meetTasksUndo);
    meetingRouter.go('/calendar/meetings/tasks');
    await wait(tester);
    expect(find.byKey(const Key('mt-task-t1')), findsOneWidget, reason: 'việc đã mở lại');
    await unmountMeeting(tester);
  });

  testWidgets('trang ghim: Hoàn tác bỏ ghim sau khi rời trang', (tester) async {
    final store = FakeNotesStore();
    final router = await openPage(tester, (_) => const PinnedPage(), [fakeNotesStoreProvider.overrideWithValue(store), noteActionsRepositoryProvider.overrideWithValue(FakeNoteActionsRepository(store))]);
    int pinned() => store.items.where((n) => n.pinned).length;
    final before = pinned();
    await press(tester, find.bySemanticsLabel(RegExp('^Bỏ ghim ')).first);
    await leave(tester, router);
    await tapAction(tester, vi.noteActUndo);
    expect(pinned(), before);
  });

  testWidgets('bảng thao tác: Hoàn tác xóa ghi chú sau khi rời trang', (tester) async {
    final store = FakeNotesStore();
    final note = store.items.first;
    final repo = _Trash();
    final router = await openPage(tester, (_) => opener((c, ref) => showNoteActionsSheet(c, ref, note)), [trashRepositoryProvider.overrideWithValue(repo), fakeNotesStoreProvider.overrideWithValue(store), noteActionsRepositoryProvider.overrideWithValue(FakeNoteActionsRepository(store))]);
    await press(tester, find.text('MỞ'));
    await press(tester, find.byKey(const Key('act-del')));
    await leave(tester, router);
    await tapAction(tester, vi.noteActUndo);
    expect(repo.restored, [note.id]);
  });

  testWidgets('ghi nhanh: Hoàn tác nút Xóa chữ sau khi rời trang không lỗi', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
    final router = await openPage(tester, (_) => const QuickNotePage(), [sharedPreferencesProvider.overrideWithValue(prefs)]);
    await tester.enterText(find.byType(TextField).first, 'chữ sắp xóa');
    await tester.pump();
    await press(tester, find.bySemanticsLabel(vi.quickClear));
    await leave(tester, router);
    await tapAction(tester, vi.noteActUndo);
    await reopen(tester, router);
    expect(tester.widget<TextField>(find.byType(TextField).first).controller!.text, 'chữ sắp xóa');
  });

  testWidgets('thẻ: nút Chọn màu sau khi rời trang không lỗi', (tester) async {
    final router = await openPage(tester, (_) => const TagsPage());
    await tester.enterText(find.byType(TextField).first, 'dự-án');
    await tester.pump();
    await press(tester, find.text(vi.tagsCreateTag('dự-án')));
    await leave(tester, router);
    final action = find.widgetWithText(SnackBarAction, vi.tagsPickColor);
    if (action.evaluate().isNotEmpty) await tapAction(tester, vi.tagsPickColor);
  });
}
