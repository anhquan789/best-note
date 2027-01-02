import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/app_widgets.dart';
import 'package:best_note/core/widgets/assign_task_sheet.dart';
import 'package:best_note/core/widgets/share_event_sheet.dart';
import 'package:best_note/core/widgets/share_note_sheet.dart';
import 'package:best_note/data/calendar/repeat_draft.dart';
import 'package:best_note/data/calendar/time_steps.dart';
import 'package:best_note/data/fake/fake_notes_repository.dart';
import 'package:best_note/data/versions/version_history.dart';
import 'package:best_note/data/meeting/text_to_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/features/calendar/color_sheet.dart';
import 'package:best_note/features/calendar/invitees_sheet.dart';
import 'package:best_note/features/calendar/location_sheet.dart';
import 'package:best_note/features/calendar/quick_event_sheet.dart';
import 'package:best_note/features/calendar/reminder_sheet.dart';
import 'package:best_note/features/calendar/repeat_sheet.dart';
import 'package:best_note/features/calendar/time_sheet.dart';
import 'package:best_note/features/calendar/timezone_sheet.dart';
import 'package:best_note/features/calendar/widgets/day_tasks.dart';
import 'package:best_note/features/calendar/widgets/task_edit_sheet.dart';
import 'package:best_note/features/comments/comments_widgets.dart';
import 'package:best_note/features/editor/meeting_mode_sheets.dart';
import 'package:best_note/features/editor/note_to_event_sheet.dart';
import 'package:best_note/features/editor/note_version_name_sheet.dart';
import 'package:best_note/features/editor/save_template_sheet.dart';
import 'package:best_note/features/editor/text_style_sheet.dart';
import 'package:best_note/features/folders/folders_page.dart';
import 'package:best_note/features/notes/note_actions_sheet.dart';
import 'package:best_note/features/notes/smart_folders_page.dart';
import 'package:best_note/features/notes/templates_page.dart';
import 'package:best_note/features/tags/tags_page.dart';
import 'package:best_note/data/fake/fake_tags_repository.dart';
import 'package:best_note/features/calendar/meeting_find_page.dart';
import 'package:best_note/features/calendar/meeting_marks_page.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:best_note/features/editor/note_links_page.dart';
import 'package:best_note/features/editor/note_versions_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/cut_texts.dart';
import '../support/test_fonts.dart';

/// Q305: mọi bảng kéo lên ở máy hẹp 320, chữ 200%, tiếng Việt và tiếng Nhật không được tràn.
class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

final _now = DateTime(2026, 12, 26, 9);
final _day = DateTime(2026, 12, 26);

typedef _Open = Future<void> Function(WidgetTester tester, BuildContext context, WidgetRef ref, AppLocalizations l);

void main() {
  setUpAll(loadTestFonts);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> run(WidgetTester tester, String lang, Widget? page, _Open open, double width) async {
    // Đổi cửa sổ thật (không chỉ khung vẽ) để `MediaQuery` cũng thấy máy hẹp.
    tester.view.physicalSize = Size(width, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    late BuildContext context;
    late WidgetRef ref;
    final home = Consumer(builder: (c, r, _) {
      context = c;
      ref = r;
      return page ?? const SizedBox.expand();
    });
    await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [currentRoleProvider.overrideWith(_Owner.new), clockProvider.overrideWithValue(() => _now), localeProvider.overrideWithValue(Locale(lang))],
      child: MaterialApp.router(
        theme: buildTheme(Brightness.light),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => Scaffold(body: home))]),
      ),
    ));
    await settle(tester);
    expect((MediaQuery.sizeOf(context).width, MediaQuery.textScalerOf(context).scale(10)), (width, 20));
    tester.takeException(); // chỉ xét bảng kéo lên; màn nền có bộ kiểm riêng
    // Giữ lại lỗi tràn kèm chỗ trong mã, để biết sửa ở đâu.
    final prev = FlutterError.onError;
    final errors = <String>[];
    FlutterError.onError = (d) => errors.add('${d.exceptionAsString().split('\n').first} @ ${RegExp(r'error-causing widget[^\n]*\n[^\n]*app/(lib/[\w/]+\.dart:\d+)').firstMatch(d.toString())?.group(1) ?? RegExp(r'app/(lib/[\w/]+\.dart:\d+)').firstMatch(d.toDiagnosticsNode().toStringDeep())?.group(1)}');
    addTearDown(() => FlutterError.onError = prev);
    await open(tester, context, ref, lookupAppLocalizations(Locale(lang)));
    await settle(tester);
    FlutterError.onError = prev;
    expect(find.byType(BottomSheet), findsWidgets, reason: 'bảng phải mở được');
    expect(errors.toSet(), isEmpty, reason: 'tràn');
    // Q350: không đoạn chữ nào trong bảng bị ép thấp hơn chiều cao cần (chữ người dùng gõ vào thì được rút gọn).
    expect(cutTexts(tester, find.byType(BottomSheet).last, const ['Nguyễn Hoàng Phương Linh', '佐藤 健太郎', 'Gửi báo giá cho khách hàng Kuma', 'Phòng họp tầng 3', 'Họp 3pm mai', 'Biên bản họp kế hoạch quý', 'Họp kế hoạch quý', 'Một đoạn văn khá dài', '#khách-hàng', '#kế-hoạch']), isEmpty, reason: 'chữ bị cắt');
    // Nút cuối (nút chính hoặc Hủy/Xong) cuộn tới được và bấm được.
    final buttons = find.descendant(of: find.byType(BottomSheet).last, matching: find.byType(PillButton));
    if (buttons.evaluate().isNotEmpty) {
      await tester.ensureVisible(buttons.last);
      await settle(tester);
      expect(buttons.last.hitTestable(), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 30));
  }

  Future<void> tapLabel(WidgetTester tester, Pattern label) async {
    final finder = find.bySemanticsLabel(label).first;
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle(tester);
  }

  const members = [Member(id: 'u1', name: 'Nguyễn Hoàng Phương Linh', initial: 'L', colorIndex: 1, email: 'a@example.com', role: WorkspaceRole.owner), Member(id: 'u2', name: '佐藤 健太郎', initial: '佐', colorIndex: 2, email: 'b@example.com', role: WorkspaceRole.editor)];
  final task = DayTask.timed(id: 't', title: 'Gửi báo giá cho khách hàng Kuma trước thứ Sáu', dueUtc: DateTime.utc(2026, 12, 26, 15), tz: 'Asia/Ho_Chi_Minh', blockId: '', noteId: '');

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text).last;
    await tester.ensureVisible(finder);
    await settle(tester);
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final finder = find.byKey(Key(key));
    await tester.ensureVisible(finder);
    await settle(tester);
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> actions(WidgetTester t, BuildContext c, WidgetRef r) async {
    final loading = const FakeNotesRepository().loadNotes();
    await settle(t);
    final snap = await loading;
    showNoteActionsSheet(c, r, snap.notes.first).ignore();
    await settle(t);
  }

  final cases = <String, ({Widget? page, _Open open})>{
    'chọn thư mục cho ghi chú': (page: null, open: (t, c, r, l) async {
      await actions(t, c, r);
      await tapKey(t, 'act-folder');
    }),
    'chọn thẻ cho ghi chú': (page: null, open: (t, c, r, l) async {
      await actions(t, c, r);
      await tapKey(t, 'act-tag');
    }),
    'sửa thẻ trùng tên (hiện nút gộp)': (page: const TagsPage(), open: (t, c, r, l) async {
      final loading = FakeTagsRepository().load();
      await settle(t);
      final tags = await loading;
      await tapLabel(t, l.tagsEditLabel(tags.first.name));
      await t.enterText(find.byType(TextField).last, tags[1].name);
      await settle(t);
    }),
    'thư mục trùng tên': (page: const FoldersPage(), open: (t, c, r, l) async {
      await tapLabel(t, l.foldersCreateLabel);
      await t.enterText(find.byType(TextField), 'Khách hàng');
      await tapText(t, l.foldersSave);
    }),
    'sửa thư mục': (page: const FoldersPage(), open: (t, c, r, l) async {
      await tapLabel(t, l.foldersActionsLabel('Họp hằng tuần'));
      await tapText(t, l.foldersActRename);
    }),
    'mẫu: đổi tên trùng': (page: const TemplatesPage(), open: (t, c, r, l) async {
      await tapLabel(t, l.tplSaveAs);
      await t.enterText(find.byType(TextField), 'Retro');
      await tapText(t, l.tplSave);
    }),
    'sự kiện nhanh đã gõ': (page: null, open: (t, c, r, l) async {
      showQuickEvent(c, day: _day).ignore();
      await settle(t);
      await t.enterText(find.byType(TextField).first, 'Họp 3pm mai với khách hàng 会議');
      await settle(t);
    }),
    'bộ lọc tìm ghi chú họp': (page: const MeetingFindPage(), open: (t, c, r, l) async => tapKey(t, 'mf-filters')),
    'ghi nhanh cuộc họp': (page: const MeetingMarksPage(), open: (t, c, r, l) async {
      final quick = find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('mk-quick-'));
      await t.scrollUntilVisible(quick.first, 200, scrollable: find.byType(Scrollable).first);
      await t.ensureVisible(quick.first);
      await settle(t);
      await t.tap(quick.first);
      await settle(t);
    }),
    'thao tác phiên bản': (page: const NoteVersionsPage(noteId: 'n1'), open: (t, c, r, l) async {
      final menu = find.byWidgetPredicate((w) => w.key.toString().contains('ver-more-'));
      // Danh sách dựng lười: nút đầu trang cao hơn khi chữ to nên phải cuộn tới mục đã.
      for (var i = 0; i < 20 && menu.evaluate().isEmpty; i++) {
        await t.drag(find.byType(Scrollable).first, const Offset(0, -200));
        await t.pump();
      }
      await t.ensureVisible(menu.first);
      await settle(t);
      await t.tap(menu.first);
      await settle(t);
    }),
    'thêm liên kết': (page: const NoteLinksPage(noteId: 'n1'), open: (t, c, r, l) async {
      await t.scrollUntilVisible(find.byKey(const Key('lk-add')), 200, scrollable: find.byType(Scrollable).first);
      await tapKey(t, 'lk-add');
    }),
    'menu Thêm của trình soạn': (page: const EditorPage(args: EditorArgs(noteId: 'n1')), open: (t, c, r, l) async => tapKey(t, 'chip-more')),
    // Trạng thái sau thao tác: nhiều hàng chỉ tràn khi đã chọn gì đó hoặc đang báo lỗi.
    'thêm việc đã chọn giờ': (page: null, open: (t, c, r, l) async {
      showAddTask(c, _day).ignore();
      await settle(t);
      await tapText(t, l.dayOtherTime);
      await tapKey(t, 'time-done');
    }),
    'thêm việc báo thiếu tên': (page: null, open: (t, c, r, l) async {
      showAddTask(c, _day).ignore();
      await settle(t);
      await tapText(t, l.dayAdd);
    }),
    'sửa việc đã chọn giờ, ngày khác': (page: null, open: (t, c, r, l) async {
      showTaskEditSheet(c, task).ignore();
      await settle(t);
      await tapKey(t, 'task-date-next');
      await tapKey(t, 'task-remind-60');
    }),
    'sửa việc đã bị xóa ở nơi khác': (page: null, open: (t, c, r, l) async {
      showTaskEditSheet(c, task).ignore();
      await settle(t);
      await tapKey(t, 'task-save'); // việc mẫu không có trong kho nên báo đã bị xóa và hiện nút tạo lại
    }),
    'sự kiện nhanh': (page: null, open: (t, c, r, l) async => showQuickEvent(c, day: _day).ignore()),
    'chọn khoảng giờ': (page: null, open: (t, c, r, l) async => showTimeSheet(c, range: const DayRange(540, 600), editEnd: true, canEdit: true, day: _day, zone: 'Asia/Ho_Chi_Minh').ignore()),
    'chọn một giờ': (page: null, open: (t, c, r, l) async => showClockSheet(c, initial: 540, day: _day, zone: 'Asia/Ho_Chi_Minh').ignore()),
    'múi giờ': (page: null, open: (t, c, r, l) async => showTimeZoneSheet(c, current: 'Asia/Tokyo', viewerTz: 'Asia/Ho_Chi_Minh', atUtc: DateTime.utc(2026, 12, 26), canEdit: true, labels: r.read(calendarLabelsProvider)).ignore()),
    'màu': (page: null, open: (t, c, r, l) async => showColorSheet(c, current: 1, canEdit: true, title: 'Họp kế hoạch quý', rangeText: '09:00 – 10:00').ignore()),
    'nhắc sự kiện': (page: null, open: (t, c, r, l) async => showReminderSheet(c, initial: const [10], canEdit: true, startUtc: DateTime.utc(2026, 12, 28), viewerTz: 'Asia/Ho_Chi_Minh', now: _now.toUtc(), labels: r.read(calendarLabelsProvider)).ignore()),
    'người tham gia': (page: null, open: (t, c, r, l) async => showInviteesSheet(c, members: members, selected: const ['u1'], meId: 'u1', canEdit: true).ignore()),
    'địa điểm': (page: null, open: (t, c, r, l) async => showLocationSheet(c, initial: 'Phòng họp tầng 3, toà nhà A', canEdit: true).ignore()),
    'lặp lại': (page: null, open: (t, c, r, l) async => showRepeatSheet(c, initial: RepeatDraft.fromRule('FREQ=WEEKLY;BYDAY=MO', _day), canEdit: true, labels: r.read(calendarLabelsProvider)).ignore()),
    'đặt giờ việc': (page: null, open: (t, c, r, l) async => showTaskTimeSheet(c, task).ignore()),
    'thêm việc': (page: null, open: (t, c, r, l) async => showAddTask(c, _day).ignore()),
    'sửa việc': (page: null, open: (t, c, r, l) async => showTaskEditSheet(c, task).ignore()),
    'giao việc': (page: null, open: (t, c, r, l) async => showAssignTaskSheet(c, taskTitle: task.title, members: members, initialAssignee: 'u1', initialDue: _day, today: _day, canEdit: true, labels: r.read(calendarLabelsProvider), remindAvailable: true).ignore()),
    'chia sẻ sự kiện': (page: null, open: (t, c, r, l) async => showShareEventSheet(c, eventId: 'e1', eventTitle: 'Họp kế hoạch quý với khách hàng').ignore()),
    'chia sẻ ghi chú': (page: null, open: (t, c, r, l) async => showShareNoteSheet(c, noteId: 'n1', title: 'Biên bản họp kế hoạch quý').ignore()),
    'ghi quyết định': (page: null, open: (t, c, r, l) async => showMeetingDecisionSheet(c).ignore()),
    'thêm việc trong họp': (page: null, open: (t, c, r, l) async => showMeetingTaskSheet(c, members: members, today: _day).ignore()),
    'chữ thành sự kiện': (page: null, open: (t, c, r, l) async => showToEventSheet(c, hit: DateHit(start: 0, end: 10, text: 'thứ Sáu 15h', day: _day, minuteOfDay: 900), initialTitle: 'Gửi báo giá cho khách hàng', labels: r.read(calendarLabelsProvider)).ignore()),
    'kiểu chữ': (page: null, open: (t, c, r, l) async {
      final sub = ProviderScope.containerOf(c).listen(editorProvider(const EditorArgs(noteId: 'n1')), (_, _) {});
      await settle(t);
      showTextStyleSheet(c, args: const EditorArgs(noteId: 'n1'), blockId: sub.read().requireValue.doc.blocks.first.id).ignore();
    }),
    'lưu làm mẫu': (page: null, open: (t, c, r, l) async => showSaveTemplateSheet(c, noteId: 'n1').ignore()),
    'đặt tên phiên bản': (page: null, open: (t, c, r, l) async => showVersionNameSheet(c, noteId: 'n1', version: DocVersion(id: 'v1', createdAt: _now, authorId: 'u1', doc: const NoteDocument(id: 'n1', title: 'Biên bản', blocks: []))).ignore()),
    'chọn đoạn để bình luận': (page: null, open: (t, c, r, l) async => pickBlock(c, const [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'Một đoạn văn khá dài để xem có tràn khi chữ phóng to hay không')]).ignore()),
    'thao tác ghi chú': (page: null, open: (t, c, r, l) async {
      final repo = const FakeNotesRepository();
      final loading = repo.loadNotes();
      await settle(t);
      final snap = await loading;
      showNoteActionsSheet(c, r, snap.notes.first).ignore();
    }),
    'thư mục thông minh': (page: null, open: (t, c, r, l) async => showSmartFolderSheet(c).ignore()),
    'tạo thư mục': (page: const FoldersPage(), open: (t, c, r, l) async => tapLabel(t, l.foldersCreateLabel)),
    'thao tác thư mục': (page: const FoldersPage(), open: (t, c, r, l) async => tapLabel(t, RegExp(RegExp.escape(l.foldersActionsLabel('Họp hằng tuần'))))),
    'sửa thẻ': (page: const TagsPage(), open: (t, c, r, l) async => tapLabel(t, RegExp('^${RegExp.escape(l.tagsEditLabel('\u0001')).replaceAll('\u0001', '.+')}\$'))),
    'mẫu: lưu thành mẫu mới': (page: const TemplatesPage(), open: (t, c, r, l) async => tapLabel(t, l.tplSaveAs)),
  };

  for (final lang in ['vi', 'en', 'ja']) {
    for (final width in [300.0, 402.0]) {
      for (final entry in cases.entries) {
        testWidgets('$lang ${width.round()}: ${entry.key}', (tester) async => run(tester, lang, entry.value.page, entry.value.open, width));
      }
    }
  }
}
