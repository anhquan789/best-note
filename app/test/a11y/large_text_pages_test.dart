import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/fake/fake_members_repository.dart';
import 'package:best_note/data/fake/fake_notes_repository.dart';
import 'package:best_note/data/fake/fake_trash_repository.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/trash_providers.dart';
import 'package:best_note/features/auth/login_page.dart';
import 'package:best_note/features/calendar/calendar_day_page.dart';
import 'package:best_note/features/calendar/calendar_page.dart';
import 'package:best_note/features/calendar/calendar_week_page.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:best_note/features/members/members_page.dart';
import 'package:best_note/features/notes/notes_page.dart';
import 'package:best_note/features/search/search_page.dart';
import 'package:best_note/features/settings/settings_page.dart';
import 'package:best_note/features/sync/sync_pending_page.dart';
import 'package:best_note/features/sync/sync_status_page.dart';
import 'package:best_note/features/trash/trash_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/cut_texts.dart';
import '../support/route_sweep.dart';
import '../support/test_fonts.dart';

/// Q310: các màn đầy đủ ở 320 px, chữ 200%, tiếng Việt và Nhật: không tràn, câu cảnh báo/lỗi/nút không bị cắt. Tên người dùng đặt được rút gọn.
class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

class _Offline extends OfflineNotifier {
  @override
  bool build() => true;
}

final _now = DateTime(2026, 10, 28, 9);

/// Tên và nội dung người dùng đặt trong dữ liệu mẫu (được rút gọn). Chỉ lấy chuỗi đủ dài để không che nhầm chữ của ứng dụng.
Future<List<String>> _userTexts() async {
  final notes = (await const FakeNotesRepository().loadNotes()).notes;
  final events = (await FakeCalendarRepository().load(_now)).events;
  final trash = await FakeTrashRepository(FakeTrashScenario.normal, () => _now).load();
  final members = await FakeMembersRepository().load();
  final invites = await FakeMembersRepository().loadPending();
  return [
    'Studio Hoa Mai',
    for (final n in notes) ...[n.title, n.preview, n.by.name],
    for (final e in events) e.title,
    for (final t in trash) t.title,
    for (final m in members) ...[m.name, m.email ?? ''],
    for (final i in invites) i.email,
    // Thư mục và khối "việc" trong ghi chú mẫu.
    'Ý tưởng sản phẩm', 'Họp hằng tuần', 'Việc cần làm',
  ].where((t) => t.length >= 4).toList();
}

void main() {
  setUpAll(loadTestFonts);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> run(WidgetTester tester, String lang, Widget page, {double width = 320, List<Override> overrides = const [], Future<void> Function(WidgetTester t)? act}) async {
    final userText = (await tester.runAsync(_userTexts))!;
    // Giữ lại lỗi tràn kèm chỗ trong mã, để biết sửa ở đâu.
    final prevOnError = FlutterError.onError;
    final overflows = <String>[];
    FlutterError.onError = (d) => overflows.add('tràn: ${d.exceptionAsString().split('\n').first} @ ${RegExp(r'error-causing widget[^\n]*\n[^\n]*app/(lib/[\w/]+\.dart:\d+)').firstMatch(d.toString())?.group(1) ?? RegExp(r'app/(lib/[\w/]+\.dart:\d+)').firstMatch(d.toDiagnosticsNode().toStringDeep())?.group(1)}');
    addTearDown(() => FlutterError.onError = prevOnError);
    tester.view.physicalSize = Size(width, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    final router = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => Scaffold(body: page))]);
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sp),
        currentRoleProvider.overrideWith(_Owner.new),
        clockProvider.overrideWithValue(() => _now),
        localeProvider.overrideWithValue(Locale(lang)),
        ...overrides,
      ],
      child: MaterialApp.router(
        theme: buildTheme(Brightness.light),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ));
    await settle(tester);
    if (act != null) await act(tester);
    // Xét từng khung hình khi cuộn hết trang (danh sách dựng lười).
    final problems = <String>{};
    final vertical = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);
    for (var step = 0; step < 30; step++) {
      final error = tester.takeException();
      if (error != null) problems.add('tràn: ${error.toString().split('\n').first}');
      problems.addAll(overflows);
      final hints = [lookupAppLocalizations(Locale(lang)).searchHint, lookupAppLocalizations(Locale(lang)).membersPageSearchHint, lookupAppLocalizations(Locale(lang)).settingsSearchHint];
      problems.addAll(cutTexts(tester, find.byType(Scaffold).first, [...userText, ...hints]));
      if (vertical.evaluate().isEmpty) break;
      final position = tester.state<ScrollableState>(vertical.first).position;
      if (position.pixels >= position.maxScrollExtent) break;
      position.jumpTo((position.pixels + 300).clamp(0, position.maxScrollExtent).toDouble());
      await settle(tester);
    }
    FlutterError.onError = prevOnError;
    expect(problems, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 30));
  }

  void screen(String name, Widget Function() page, {List<Override> Function()? overrides, Future<void> Function(WidgetTester t)? act}) {
    for (final lang in ['vi', 'en', 'ja']) {
      for (final width in [300.0, 402.0]) {
        testWidgets('$lang ${width.round()}: $name', (tester) async => run(tester, lang, page(), width: width, overrides: overrides?.call() ?? const [], act: act));
      }
    }
  }

  screen('đăng nhập', () => const LoginPage());
  for (final s in ['', 'empty', 'error']) {
    screen('danh sách ghi chú $s', () => NotesPage(scenario: s));
    screen('lịch tháng $s', () => CalendarPage(scenario: s));
    screen('lịch tuần $s', () => CalendarWeekPage(scenario: s));
    screen('lịch ngày $s', () => CalendarDayPage(scenario: s));
  }
  screen('soạn thảo', () => const EditorPage(args: EditorArgs(noteId: 'n1')));
  screen('tìm kiếm, chưa gõ', () => const SearchPage());
  screen('tìm kiếm có kết quả', () => const SearchPage(), act: (t) async {
    await t.enterText(find.byType(TextField), 'a');
    await settle(t);
  });
  screen('tìm kiếm không có kết quả', () => const SearchPage(), act: (t) async {
    await t.enterText(find.byType(TextField), 'khong-co-tu-nay');
    await settle(t);
  });
  for (final s in [FakeTrashScenario.normal, FakeTrashScenario.empty, FakeTrashScenario.error]) {
    screen('thùng rác ${s.name}', () => const TrashPage(), overrides: () => [trashRepositoryProvider.overrideWithValue(FakeTrashRepository(s, () => _now))]);
  }
  for (final s in [FakeMembersScenario.normal, FakeMembersScenario.empty, FakeMembersScenario.error]) {
    screen('thành viên ${s.name}', () => const MembersPage(), overrides: () => [membersRepositoryProvider.overrideWithValue(FakeMembersRepository(s))]);
  }
  // Q350: trạng thái ngoại tuyến của các màn chính (biểu ngữ, nút bị khóa).
  screen('danh sách ghi chú ngoại tuyến', () => const NotesPage(), overrides: () => [offlineProvider.overrideWith(_Offline.new)]);
  screen('lịch tháng ngoại tuyến', () => const CalendarPage(), overrides: () => [offlineProvider.overrideWith(_Offline.new)]);
  screen('lịch tuần ngoại tuyến', () => const CalendarWeekPage(), overrides: () => [offlineProvider.overrideWith(_Offline.new)]);
  screen('lịch ngày ngoại tuyến', () => const CalendarDayPage(), overrides: () => [offlineProvider.overrideWith(_Offline.new)]);
  screen('soạn thảo ngoại tuyến', () => const EditorPage(args: EditorArgs(noteId: 'n1')), overrides: () => [offlineProvider.overrideWith(_Offline.new)]);
  screen('cài đặt ngoại tuyến', () => const SettingsPage(), overrides: () => [offlineProvider.overrideWith(_Offline.new)]);
  screen('thành viên ngoại tuyến', () => const MembersPage(), overrides: () => [offlineProvider.overrideWith(_Offline.new)]);
  screen('thùng rác ngoại tuyến', () => const TrashPage(), overrides: () => [offlineProvider.overrideWith(_Offline.new)]);
  screen('cài đặt', () => const SettingsPage());
  screen('đồng bộ', () => const SyncStatusPage());
  screen('đồng bộ: mục chờ gửi', () => const SyncPendingPage());

  // Q347: duyệt MỌI route của app ở 200%, 300 px và 402 px: chữ không bị ép thấp hơn chiều cao cần / không bị cắt số dòng.
  // Màn nào cắt chữ thì test đỏ và liệt kê màn + chữ. Chỗ cố ý không sửa nằm trong [_sweepExcluded] kèm lý do.
  for (final lang in ['vi', 'en', 'ja']) {
    testWidgets('mọi route ở $lang, 200%, 300 và 402 px: không có chữ bị cắt', (tester) async {
      final userText = (await tester.runAsync(_userTexts))!;
      SharedPreferences.setMockInitialValues({});
      final probeSp = await SharedPreferences.getInstance();
      final probe = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(probeSp)]);
      addTearDown(probe.dispose);
      final paths = {for (final p in routePaths(probe.read(routerProvider).configuration.routes)) fillRoute(p)}.toList()..sort();
      expect(paths.length, greaterThan(100));
      final failures = <String>[];
      for (final width in [300.0, 402.0]) {
        for (final path in paths) {
          final session = routeSweepSessions.firstWhere((s) => guardRedirect(s, Uri.parse(path)) == null, orElse: () => routeSweepSessions.first);
          tester.view.physicalSize = Size(width, 874);
          tester.view.devicePixelRatio = 1;
          final prev = FlutterError.onError;
          addTearDown(() => FlutterError.onError = prev);
          FlutterError.onError = (_) {}; // tràn ngang đã có test Q57; ở đây chỉ đo chữ bị cắt
          try {
          SharedPreferences.setMockInitialValues({'pref.language': lang, 'pref.textScale': 200});
          final sp = await SharedPreferences.getInstance();
          await tester.pumpWidget(ProviderScope(
            retry: (_, _) => null,
            overrides: [sharedPreferencesProvider.overrideWithValue(sp), sessionProvider.overrideWith(() => FixedSession(session))],
            child: const BestNoteApp(),
          ));
          await tester.pump(const Duration(milliseconds: 500));
          final router = ProviderScope.containerOf(tester.element(find.byType(BestNoteApp))).read(routerProvider);
          router.go(path);
          for (var i = 0; i < 5; i++) {
            await tester.pump(const Duration(milliseconds: 300));
          }
          if (router.routerDelegate.currentConfiguration.uri.path == Uri.parse(path).path) {
            // Gợi ý (hint) của ô nhập một dòng: gõ vào là mất, cắt bằng dấu … là chủ ý.
            final hints = [
              for (final f in tester.widgetList<TextField>(find.byType(TextField, skipOffstage: false)))
                if ((f.maxLines ?? 1) == 1) ...[f.decoration?.hintText, f.decoration?.labelText],
            ].whereType<String>().where((h) => h.isNotEmpty);
            for (final t in cutTexts(tester, find.byType(BestNoteApp), [...userText, ...hints])) {
              final text = t.replaceAll('\n', ' ');
              if (!_glyph.hasMatch(text) && !_sweepExcluded.any((e) => e.matches(path, text))) failures.add('[$lang ${width.round()}] $path: "$text"');
            }
          }
          } catch (e) {
            failures.add('[$lang ${width.round()}] $path: NGOẠI LỆ ${e.toString().split('\n').first}');
          }
          tester.takeException();
          FlutterError.onError = prev;
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 3));
          tester.takeException();
        }
      }
      final found = failures.toSet().toList()..sort();
      expect(found, isEmpty, reason: found.join('\n'));
    }, timeout: const Timeout(Duration(minutes: 30)));
  }
}

/// Chữ cố ý không sửa: tranh minh họa, chữ cái đại diện... Mỗi mục có LÝ DO.
class _Excluded {
  const _Excluded(this.route, this.text, this.reason);
  final Pattern route, text;
  final String reason;
  bool matches(String r, String t) => r.contains(route) && t.contains(text);
}

/// Chữ cái đại diện (avatar "Q", "S", "Aa") và số thứ tự trong vòng tròn cố định ("1", "2", "3"): hình tròn cố định là chủ ý, chữ đã có tên trong trình đọc màn hình.
final _glyph = RegExp(r'^(\S|[^\s\u3040-\u30FF\u4E00-\u9FFF]{2})$');
const _sweepExcluded = <_Excluded>[];
