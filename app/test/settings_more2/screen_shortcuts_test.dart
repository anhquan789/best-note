import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/app_shortcuts.dart';
import 'package:best_note/data/settings/shortcuts.dart';
import 'package:best_note/features/calendar/widgets/calendar_chrome.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _Session extends SessionNotifier {
  @override
  SessionState build() => const SessionState(signedIn: true, consented: true, workspaceChosen: true);
}

late GoRouter _router;
final _log = <String>[];

/// Q89: phím tắt của màn Lịch (⌘T, ⌘←/→, ⌘1-3, ⌘⇧E) do chính màn Lịch đăng ký; chỉ chạy khi màn đó đang hiện.
Future<void> _pump(WidgetTester tester, {WorkspaceRole role = WorkspaceRole.owner, bool withEvent = true}) async {
  _log.clear();
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  _router = GoRouter(initialLocation: '/cal', routes: [
    ShellRoute(
      builder: (_, _, child) => AppShortcutsHost(router: () => _router, child: child),
      routes: [
        GoRoute(
          path: '/cal',
          builder: (_, _) => Scaffold(
            body: Column(children: [
              CalendarSwitch(active: 2, onSelect: (i) => _log.add('switch$i')),
              CalendarTitleRow(title: 'Tháng 12', calm: false, onPrev: () => _log.add('prev'), onNext: () => _log.add('next'), onToday: () => _log.add('today'), onNewEvent: withEvent ? () => _log.add('newEvent') : null),
              const TextField(key: Key('field')),
            ]),
          ),
        ),
        GoRoute(path: '/other', builder: (_, _) => const Scaffold(body: Text('OTHER'))),
      ],
    ),
  ]);
  addTearDown(_router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [currentRoleProvider.overrideWith(() => _Role(role)), sessionProvider.overrideWith(_Session.new)],
    child: MaterialApp.router(
      routerConfig: _router,
      theme: buildTheme(Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('vi'),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _chord(WidgetTester tester, LogicalKeyboardKey key, {bool shift = false}) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
  if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyDownEvent(key);
  await tester.sendKeyUpEvent(key);
  if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  setUpAll(loadTestFonts);

  test('sổ đăng ký: mục đang hiện đăng ký sau cùng thắng; mục không hiện bị bỏ qua; hủy đăng ký thì mất', () {
    final r = ScreenShortcutRegistry();
    var a = 0, b = 0;
    var bActive = true;
    final ea = ScreenShortcutEntry({'today': () => a++}, () => true);
    final eb = ScreenShortcutEntry({'today': () => b++}, () => bActive);
    r
      ..register(ea)
      ..register(eb);
    r.find('today')!();
    expect((a, b), (0, 1), reason: 'mục đăng ký sau cùng thắng');
    bActive = false;
    r.find('today')!();
    expect((a, b), (1, 1), reason: 'mục không hiện thì rơi xuống mục trước');
    r.unregister(ea);
    expect(r.find('today'), isNull);
    expect(r.find('prev'), isNull);
  });

  test('phím lịch có trong bảng tra và cần đúng quyền: ⌘⇧E cần quyền sửa, các phím điều hướng thì không', () {
    for (final id in screenShortcutIds) {
      expect(shortcutFor(id), isNotNull, reason: id);
    }
    expect(screenShortcutIds, containsAll(['today', 'prev', 'next', 'viewDay', 'viewWeek', 'viewMonth', 'newEvent']));
    expect(canRunShortcut(shortcutFor('newEvent')!, WorkspaceRole.viewer), isFalse);
    expect(canRunShortcut(shortcutFor('today')!, WorkspaceRole.viewer), isTrue);
  });

  testWidgets('⌘T hôm nay, ⌘← trước, ⌘→ sau; ⌘1/2/3 chuyển ngày/tuần/tháng', (tester) async {
    await _pump(tester);
    await _chord(tester, LogicalKeyboardKey.keyT);
    await _chord(tester, LogicalKeyboardKey.arrowLeft);
    await _chord(tester, LogicalKeyboardKey.arrowRight);
    await _chord(tester, LogicalKeyboardKey.digit1);
    await _chord(tester, LogicalKeyboardKey.digit2);
    await _chord(tester, LogicalKeyboardKey.digit3);
    expect(_log, ['today', 'prev', 'next', 'switch0', 'switch1', 'switch2']);
  });

  testWidgets('⌘⇧E tạo sự kiện khi có quyền sửa; viewer thì không', (tester) async {
    await _pump(tester);
    await _chord(tester, LogicalKeyboardKey.keyE, shift: true);
    expect(_log, ['newEvent']);
    await _pump(tester, role: WorkspaceRole.viewer);
    await _chord(tester, LogicalKeyboardKey.keyE, shift: true);
    await _chord(tester, LogicalKeyboardKey.keyT);
    expect(_log, ['today'], reason: 'viewer: ⌘⇧E không chạy, phím điều hướng vẫn chạy');
  });

  testWidgets('⌘E không có ⇧ không làm gì', (tester) async {
    await _pump(tester);
    await _chord(tester, LogicalKeyboardKey.keyE);
    expect(_log, isEmpty);
  });

  testWidgets('không đúng màn: khi màn Lịch không còn hiện (màn khác đè lên) thì phím lịch không chạy; quay lại thì chạy', (tester) async {
    await _pump(tester);
    _router.push('/other');
    await tester.pump(const Duration(milliseconds: 500));
    await _chord(tester, LogicalKeyboardKey.keyT);
    await _chord(tester, LogicalKeyboardKey.digit2);
    expect(_log, isEmpty);
    _router.pop();
    await tester.pump(const Duration(milliseconds: 500));
    await _chord(tester, LogicalKeyboardKey.keyT);
    expect(_log, ['today']);
  });

  testWidgets('đang gõ trong ô nhập: phím lịch không chạy', (tester) async {
    await _pump(tester);
    await tester.tap(find.byKey(const Key('field')));
    await tester.pump();
    await _chord(tester, LogicalKeyboardKey.keyT);
    expect(_log, isEmpty);
  });

  testWidgets('chưa đăng ký ở màn khác: ⌘T ở màn không phải Lịch không làm gì', (tester) async {
    await _pump(tester);
    _router.go('/other');
    await tester.pump(const Duration(milliseconds: 500));
    await _chord(tester, LogicalKeyboardKey.keyT);
    expect(_log, isEmpty);
  });

  testWidgets('trong ứng dụng thật ở màn Lịch tháng: ⌘1 sang xem ngày, ⌘2 sang tuần; ⌘3 từ đó về tháng', (tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final p = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(overrides: [sharedPreferencesProvider.overrideWithValue(p), sessionProvider.overrideWith(_Session.new), currentRoleProvider.overrideWith(() => _Role(WorkspaceRole.owner))], child: const BestNoteApp()));
    await tester.pump(const Duration(seconds: 1));
    final c = ProviderScope.containerOf(tester.element(find.byType(BestNoteApp)));
    String loc() => c.read(routerProvider).routerDelegate.currentConfiguration.last.matchedLocation;
    c.read(routerProvider).go('/calendar');
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    await _chord(tester, LogicalKeyboardKey.digit1);
    expect(loc(), '/calendar/day');
    await _chord(tester, LogicalKeyboardKey.digit2);
    expect(loc(), '/calendar/week');
    await _chord(tester, LogicalKeyboardKey.digit3);
    expect(loc(), '/calendar');
  });
}
