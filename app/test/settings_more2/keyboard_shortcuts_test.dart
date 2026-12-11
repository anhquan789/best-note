import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/app_shortcuts.dart';
import 'package:best_note/data/settings/shortcuts.dart';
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

late GoRouter _router;
String get _loc => _router.routerDelegate.currentConfiguration.last.matchedLocation;

/// Q87: phím tắt bàn phím ngoài/iPad (SCR-SET-SHORTCUTS) chạy thật qua Shortcuts/Actions, tra bằng `shortcutFor`.
bool _signedIn = true;

Future<void> _pump(WidgetTester tester, {WorkspaceRole role = WorkspaceRole.owner, bool signedIn = true}) async {
  _signedIn = signedIn;
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  Widget stub(String s) => Scaffold(body: Text(s));
  _router = GoRouter(initialLocation: '/', routes: [
    ShellRoute(
      builder: (_, _, child) => AppShortcutsHost(router: () => _router, child: child),
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Column(children: [TextField(key: Key('field')), Text('HOME')]))),
        GoRoute(path: '/notes/new', builder: (_, _) => stub('NEW')),
        GoRoute(path: '/notes/quick', builder: (_, _) => stub('QUICK')),
        GoRoute(path: '/notes/search', builder: (_, _) => stub('SEARCH')),
        GoRoute(path: '/settings', builder: (_, _) => stub('SETTINGS')),
      ],
    ),
  ]);
  addTearDown(_router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [currentRoleProvider.overrideWith(() => _Role(role)), sessionProvider.overrideWith(_Session.new)],
    child: MaterialApp.router(routerConfig: _router, theme: buildTheme(Brightness.light)),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _chord(WidgetTester tester, LogicalKeyboardKey key, {bool shift = false, bool control = false}) async {
  final mod = control ? LogicalKeyboardKey.controlLeft : LogicalKeyboardKey.metaLeft;
  await tester.sendKeyDownEvent(mod);
  if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyDownEvent(key);
  await tester.sendKeyUpEvent(key);
  if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyUpEvent(mod);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('⌘N mở ghi chú mới, ⌘⇧N ghi chú nhanh, ⌘F tìm kiếm, ⌘, cài đặt', (tester) async {
    await _pump(tester);
    await _chord(tester, LogicalKeyboardKey.keyN);
    expect(_loc, '/notes/new');
    _router.go('/');
    await tester.pump(const Duration(milliseconds: 400));
    await _chord(tester, LogicalKeyboardKey.keyN, shift: true);
    expect(_loc, '/notes/quick');
    _router.go('/');
    await tester.pump(const Duration(milliseconds: 400));
    await _chord(tester, LogicalKeyboardKey.keyF);
    expect(_loc, '/notes/search');
    _router.go('/');
    await tester.pump(const Duration(milliseconds: 400));
    await _chord(tester, LogicalKeyboardKey.comma);
    expect(_loc, '/settings');
  });

  testWidgets('⌘[ quay lại màn trước', (tester) async {
    await _pump(tester);
    _router.push('/notes/search');
    await tester.pump(const Duration(milliseconds: 400));
    expect(_loc, '/notes/search');
    await _chord(tester, LogicalKeyboardKey.bracketLeft);
    expect(_loc, '/');
  });

  testWidgets('Ctrl cũng như ⌘ (bàn phím không có phím ⌘)', (tester) async {
    await _pump(tester);
    await _chord(tester, LogicalKeyboardKey.keyN, control: true);
    expect(_loc, '/notes/new');
  });

  testWidgets('không giữ ⌘ thì chữ thường không làm gì; ⌘N có ⇧ thừa/thiếu không nhầm sang phím khác', (tester) async {
    await _pump(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await tester.pump(const Duration(milliseconds: 400));
    expect(_loc, '/');
    await _chord(tester, LogicalKeyboardKey.keyF, shift: true); // ⌘⇧F không có trong bảng
    expect(_loc, '/');
  });

  for (final r in [WorkspaceRole.commenter, WorkspaceRole.viewer]) {
    testWidgets('${r.name}: phím tắt cần quyền sửa (⌘N, ⌘⇧N) không chạy; ⌘F vẫn chạy', (tester) async {
      await _pump(tester, role: r);
      await _chord(tester, LogicalKeyboardKey.keyN);
      expect(_loc, '/');
      await _chord(tester, LogicalKeyboardKey.keyN, shift: true);
      expect(_loc, '/');
      await _chord(tester, LogicalKeyboardKey.keyF);
      expect(_loc, '/notes/search');
    });
  }

  testWidgets('đang gõ trong ô nhập: phím tắt không kích hoạt; rời ô nhập thì chạy', (tester) async {
    await _pump(tester);
    await tester.tap(find.byKey(const Key('field')));
    await tester.pump();
    await _chord(tester, LogicalKeyboardKey.keyN);
    await _chord(tester, LogicalKeyboardKey.keyF);
    expect(_loc, '/');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await _chord(tester, LogicalKeyboardKey.keyF);
    expect(_loc, '/notes/search');
  });

  test('bảng tra: mọi phím tắt có hành động đều nằm trong shortcutDefs, tra được bằng shortcutFor và khớp matchShortcut', () {
    expect(appShortcutIds, isNotEmpty);
    for (final id in appShortcutIds) {
      final d = shortcutFor(id);
      expect(d, isNotNull, reason: id);
      expect(matchShortcut(key: d!.key, meta: true, shift: d.shift)?.id, id, reason: id);
    }
    expect(appShortcutIds, containsAll(['new', 'quick', 'search', 'settings', 'back']));
  });

  testWidgets('chưa đăng nhập / chưa chọn không gian: phím tắt không chạy', (tester) async {
    await _pump(tester, signedIn: false);
    await _chord(tester, LogicalKeyboardKey.keyF);
    expect(_loc, '/');
  });

  testWidgets('trong ứng dụng thật: ⌘F mở màn Tìm kiếm, ⌘N mở Ghi chú mới', (tester) async {
    _signedIn = true;
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final p = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(overrides: [sharedPreferencesProvider.overrideWithValue(p), sessionProvider.overrideWith(_Session.new), currentRoleProvider.overrideWith(() => _Role(WorkspaceRole.owner))], child: const BestNoteApp()));
    await tester.pump(const Duration(seconds: 1));
    final c = ProviderScope.containerOf(tester.element(find.byType(BestNoteApp)));
    c.read(routerProvider).go('/notes');
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    await _chord(tester, LogicalKeyboardKey.keyF);
    expect(c.read(routerProvider).routerDelegate.currentConfiguration.last.matchedLocation, '/notes/search');
    c.read(routerProvider).go('/notes');
    await tester.pump(const Duration(milliseconds: 400));
    await _chord(tester, LogicalKeyboardKey.keyN);
    expect(c.read(routerProvider).routerDelegate.currentConfiguration.last.matchedLocation, '/notes/new');
  });
}

class _Session extends SessionNotifier {
  @override
  SessionState build() => SessionState(signedIn: _signedIn, consented: _signedIn, workspaceChosen: _signedIn);
}
