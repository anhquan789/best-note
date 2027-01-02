import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/app_widgets.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/features/auth/login_page.dart';
import 'package:best_note/features/calendar/calendar_event_edit_page.dart';
import 'package:best_note/features/calendar/daily_note_page.dart';
import 'package:best_note/features/calendar/location_sheet.dart';
import 'package:best_note/features/calendar/meeting_find_page.dart';
import 'package:best_note/features/calendar/quick_event_sheet.dart';
import 'package:best_note/features/calendar/widgets/day_tasks.dart';
import 'package:best_note/features/calendar/widgets/task_edit_sheet.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:best_note/features/editor/meeting_mode_sheets.dart';
import 'package:best_note/features/editor/note_find_page.dart';
import 'package:best_note/features/editor/save_template_sheet.dart';
import 'package:best_note/features/folders/folders_page.dart';
import 'package:best_note/features/members/invite_link_page.dart';
import 'package:best_note/features/members/members_page.dart';
import 'package:best_note/features/notes/quick_note_page.dart';
import 'package:best_note/features/notes/smart_folders_page.dart';
import 'package:best_note/features/notes/templates_page.dart';
import 'package:best_note/features/search/search_page.dart';
import 'package:best_note/features/settings/report_page.dart';
import 'package:best_note/features/settings/settings_page.dart';
import 'package:best_note/features/tags/tags_page.dart';
import 'package:best_note/features/workspace/create_page.dart';
import 'package:best_note/features/workspace_admin/ws_settings_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// Q314: máy xoay ngang, bàn phím đang mở (640×320, bàn phím che 200): không tràn, ô đang nhập thấy được, nút chính cuộn tới và bấm được.
class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

const _width = 640.0, _height = 320.0, _keyboard = 200.0;
const _visible = _height - _keyboard;

final _now = DateTime(2026, 10, 28, 9);
final _day = DateTime(2026, 10, 28);
final _task = DayTask.timed(id: 't', title: 'Gửi báo giá', dueUtc: DateTime.utc(2026, 10, 28, 8), tz: 'Asia/Ho_Chi_Minh', blockId: '', noteId: '');

typedef _Open = Future<void> Function(WidgetTester tester, BuildContext context, WidgetRef ref, AppLocalizations l);

void main() {
  setUpAll(loadTestFonts);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  /// Danh sách dựng lười: kéo khung cuộn dọc cho tới khi mục được dựng.
  Future<void> reveal(WidgetTester tester, Finder finder) async {
    final vertical = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down && w.physics is! NeverScrollableScrollPhysics);
    for (var i = 0; i < 40 && finder.evaluate().isEmpty; i++) {
      await tester.drag(vertical.first, const Offset(0, -60), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(finder, findsWidgets);
  }

  Finder pill(String label) => find.byWidgetPredicate((w) => w is PillButton && w.label == label);

  Future<void> tapLabel(WidgetTester tester, Pattern label) async {
    final finder = find.bySemanticsLabel(label).first;
    await tester.ensureVisible(finder);
    await settle(tester);
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> run(WidgetTester tester, String lang, double scale, {Widget? page, _Open? open, Finder Function()? field, Finder Function(AppLocalizations l)? button, List<Override> overrides = const []}) async {
    tester.view.physicalSize = const Size(_width, _height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    final l = lookupAppLocalizations(Locale(lang));
    late BuildContext context;
    late WidgetRef ref;
    final home = Consumer(builder: (c, r, _) {
      context = c;
      ref = r;
      return page ?? const SizedBox.expand();
    });
    final router = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => Scaffold(body: home))]);
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      retry: (_, _) => null,
      overrides: [sharedPreferencesProvider.overrideWithValue(sp), currentRoleProvider.overrideWith(_Owner.new), clockProvider.overrideWithValue(() => _now), localeProvider.overrideWithValue(Locale(lang)), ...overrides],
      child: MaterialApp.router(
        theme: buildTheme(Brightness.light),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ));
    await settle(tester);
    tester.takeException();
    if (open != null) {
      await open(tester, context, ref, l);
      await settle(tester);
    }
    // Bàn phím mở ra.
    tester.view.viewInsets = const FakeViewPadding(bottom: _keyboard);
    await settle(tester);
    expect(tester.takeException(), isNull, reason: 'tràn khi bàn phím mở');

    final sheet = find.byType(BottomSheet);
    final all = field?.call() ?? (sheet.evaluate().isEmpty ? find.byType(EditableText) : find.descendant(of: sheet, matching: find.byType(EditableText)));
    await reveal(tester, all);
    final input = field == null && all.evaluate().length > 1 ? all.first : all;
    await tester.ensureVisible(input);
    await settle(tester);
    await tester.showKeyboard(input);
    await settle(tester);
    expect(tester.takeException(), isNull, reason: 'tràn khi nhập');
    final box = tester.getRect(input);
    expect(box.top, inInclusiveRange(-1, _visible - 16), reason: 'ô đang nhập phải nằm trong vùng trên bàn phím: $box');

    if (button != null) {
      final main = button(l);
      await reveal(tester, main);
      await tester.ensureVisible(main.first);
      await settle(tester);
      final r = tester.getRect(main.first);
      expect(r.center.dy, inInclusiveRange(0, _visible), reason: 'nút chính phải cuộn tới được phía trên bàn phím: $r');
      expect(main.first.hitTestable(), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 30));
  }

  void screen(String name, {Widget? Function()? page, _Open? open, Finder Function()? field, Finder Function(AppLocalizations l)? button, List<Override> Function()? overrides}) {
    for (final lang in ['vi', 'ja']) {
      for (final scale in [1.0, 1.3]) {
        testWidgets('$lang ${(scale * 100).round()}%: $name', (tester) async => run(tester, lang, scale, page: page?.call(), open: open, field: field, button: button, overrides: overrides?.call() ?? const []));
      }
    }
  }

  Finder byKey(String key) => find.byKey(Key(key));

  screen('đăng nhập', page: () => const LoginPage(), overrides: () => [releaseModeProvider.overrideWithValue(true), firebaseReadyProvider.overrideWithValue(true), firebaseAuthGatewayProvider.overrideWithValue(FakeFirebaseAuthGateway())], button: (l) => byKey('login-submit'));
  screen('soạn thảo: tiêu đề', page: () => const EditorPage(args: EditorArgs(noteId: 'n1')));
  screen('soạn thảo: đoạn cuối', page: () => const EditorPage(args: EditorArgs(noteId: 'n1')), field: () => find.byType(EditableText).last);
  screen('tạo sự kiện', page: () => const CalendarEventEditPage(eventId: 'e1'), button: (l) => pill(l.calQuickSave));
  screen('tìm kiếm', page: () => const SearchPage());
  screen('ghi nhanh', page: () => const QuickNotePage(), button: (l) => byKey('quick-save'));
  screen('nhật ký ngày', page: () => DailyNotePage(day: _day), open: (t, c, r, l) async {
    await reveal(t, pill(l.dailyCreate));
    await t.ensureVisible(pill(l.dailyCreate));
    await t.tap(pill(l.dailyCreate));
    await settle(t);
  }, field: () => byKey('daily-editor'));
  screen('tìm ghi chú họp', page: () => const MeetingFindPage());
  screen('tìm trong ghi chú', page: () => const NoteFindPage(noteId: 'n1'));
  screen('tìm trong cài đặt', page: () => const SettingsPage());
  screen('tìm thành viên', page: () => const MembersPage());
  screen('mời bằng liên kết', page: () => const InviteLinkPage(), field: () => byKey('invite-message'));
  screen('báo lỗi', page: () => const ReportPage(), field: () => byKey('report-note'), button: (l) => byKey('report-send'));
  screen('tạo không gian', page: () => const CreatePage(), button: (l) => find.byType(PillButton).last);
  screen('cài đặt không gian', page: () => const WsSettingsPage(), button: (l) => byKey('ws-save'));
  screen('bảng tạo thư mục', page: () => const FoldersPage(), open: (t, c, r, l) async => tapLabel(t, l.foldersCreateLabel), button: (l) => pill(l.foldersSave));
  screen('bảng sửa thẻ', page: () => const TagsPage(), open: (t, c, r, l) async => tapLabel(t, RegExp('^${RegExp.escape(l.tagsEditLabel('\u0001')).replaceAll('\u0001', '.+')}\$')), field: () => find.descendant(of: find.byType(BottomSheet), matching: find.byType(EditableText)), button: (l) => pill(l.tagsSave));
  screen('bảng lưu mẫu', open: (t, c, r, l) async => showSaveTemplateSheet(c, noteId: 'n1').ignore(), button: (l) => byKey('tpl-save'));
  screen('bảng lưu thành mẫu mới', page: () => const TemplatesPage(), open: (t, c, r, l) async => tapLabel(t, l.tplSaveAs), button: (l) => pill(l.tplSave));
  screen('bảng thư mục thông minh', open: (t, c, r, l) async => showSmartFolderSheet(c).ignore(), button: (l) => byKey('smart-create'));
  screen('bảng sự kiện nhanh', open: (t, c, r, l) async => showQuickEvent(c, day: _day).ignore(), button: (l) => find.descendant(of: find.byType(BottomSheet), matching: find.byWidgetPredicate((w) => w is PillButton && w.kind == BtnKind.primary)));
  screen('bảng thêm việc', open: (t, c, r, l) async => showAddTask(c, _day).ignore(), button: (l) => pill(l.dayAdd));
  screen('bảng sửa việc', open: (t, c, r, l) async => showTaskEditSheet(c, _task).ignore(), button: (l) => byKey('task-save'));
  screen('bảng địa điểm', open: (t, c, r, l) async => showLocationSheet(c, initial: '', canEdit: true).ignore(), button: (l) => find.descendant(of: find.byType(BottomSheet), matching: find.byWidgetPredicate((w) => w is PillButton && w.kind == BtnKind.primary)));
  screen('bảng ghi quyết định', open: (t, c, r, l) async => showMeetingDecisionSheet(c).ignore(), button: (l) => find.descendant(of: find.byType(BottomSheet), matching: find.byWidgetPredicate((w) => w is PillButton && w.kind == BtnKind.primary)));
}
