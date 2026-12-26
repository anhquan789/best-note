import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/workspace_switcher_sheet.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/features/settings/settings_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/role_l10n.dart';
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

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

class _SignedIn extends SessionNotifier {
  @override
  SessionState build() => const SessionState(signedIn: true, consented: true, workspaceChosen: true);
}

Future<GoRouter> pump(WidgetTester tester, {WorkspaceRole role = WorkspaceRole.owner, bool offline = false, bool signedIn = true, bool dark = false, double scale = 1, String lang = 'vi'}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: SettingsPage())),
    GoRoute(path: '/settings/profile', builder: (_, _) => const Scaffold(body: Text('ROUTE:profile'))),
    GoRoute(path: '/settings/plan', builder: (_, _) => const Scaffold(body: Text('ROUTE:plan'))),
    GoRoute(path: '/notes/sync', builder: (_, _) => const Scaffold(body: Text('ROUTE:sync'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      currentRoleProvider.overrideWith(() => _Role(role)),
      offlineProvider.overrideWith(() => _Offline(offline)),
      // "Ngoại tuyến" chỉ có nghĩa khi đang đồng bộ.
      if (offline) syncBlockProvider.overrideWithValue(SyncBlock.none),
      if (signedIn) sessionProvider.overrideWith(_SignedIn.new),
    ],
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: Locale(lang),
      routerConfig: router,
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: c!),
    ),
  ));
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
  return router;
}

Future<void> tapRow(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pump();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

/// Q123: thẻ hồ sơ ở đầu `SCR-SET-HOME` (prototype `set-home.html`): avatar, tên, email, nhãn vai trò, hàng không gian làm việc có nút chuyển,
/// hàng Gói và hàng Đồng bộ; mỗi hàng mở đúng màn hiện có.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('vai Chủ sở hữu: thẻ hiện đủ các phần', (tester) async {
    await pump(tester);
    expect(find.byKey(const Key('prof-card')), findsOneWidget);
    expect(find.byKey(const Key('prof-avatar')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('prof-card')), matching: find.text('Quân Phạm')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('prof-card')), matching: find.text('quan@example.com')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('prof-card')), matching: find.text('Chủ sở hữu')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('prof-workspace')), matching: find.text('Studio Hoa Mai')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('prof-plan')), matching: find.text('Miễn phí')), findsOneWidget);
    // Phiên không có tài khoản thật: nói đúng là chỉ trên máy (Q204), không còn "Đã đồng bộ 14:32" ghi cứng.
    expect(find.descendant(of: find.byKey(const Key('prof-sync')), matching: find.text('Chỉ trên máy này')), findsOneWidget);
  });

  testWidgets('vai Thành viên (người chỉnh sửa): nhãn vai đúng và vẫn đủ các hàng', (tester) async {
    await pump(tester, role: WorkspaceRole.editor);
    final l = await AppLocalizations.delegate.load(const Locale('vi'));
    expect(find.descendant(of: find.byKey(const Key('prof-card')), matching: find.text(l.roleName(WorkspaceRole.editor))), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('prof-card')), matching: find.text('Chủ sở hữu')), findsNothing);
    for (final k in ['prof-me', 'prof-workspace', 'prof-plan', 'prof-sync']) {
      expect(find.byKey(Key(k)), findsOneWidget, reason: k);
    }
  });

  testWidgets('bấm hàng hồ sơ, gói, đồng bộ mở đúng màn', (tester) async {
    for (final e in {'prof-me': 'profile', 'prof-plan': 'plan', 'prof-sync': 'sync'}.entries) {
      await pump(tester);
      await tapRow(tester, e.key);
      expect(find.text('ROUTE:${e.value}'), findsOneWidget, reason: e.key);
      await tester.pump(const Duration(seconds: 2));
    }
  });

  testWidgets('bấm hàng không gian làm việc (và nút chuyển) mở bảng chọn không gian', (tester) async {
    await pump(tester);
    await tapRow(tester, 'prof-workspace');
    expect(find.byType(WorkspaceSwitcherBody), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    await tapRow(tester, 'prof-switch');
    expect(find.byType(WorkspaceSwitcherBody), findsOneWidget);
  });

  testWidgets('ngoại tuyến: hàng đồng bộ báo ngoại tuyến', (tester) async {
    await pump(tester, offline: true);
    expect(find.descendant(of: find.byKey(const Key('prof-sync')), matching: find.textContaining('Ngoại tuyến')), findsOneWidget);
  });

  testWidgets('chưa đăng nhập: không có thẻ hồ sơ; nhóm "Tài khoản" cho người đã đăng nhập vẫn còn', (tester) async {
    await pump(tester, signedIn: false);
    expect(find.byKey(const Key('prof-card')), findsNothing);
    await pump(tester);
    expect(find.text('Tài khoản'), findsWidgets);
  });

  testWidgets('Semantics: mỗi hàng có nhãn đọc được', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester);
    expect(tester.getSemantics(find.byKey(const Key('prof-plan'))).label, allOf(contains('Gói'), contains('Miễn phí')));
    expect(tester.getSemantics(find.byKey(const Key('prof-workspace'))).label, contains('Studio Hoa Mai'));
    expect(tester.getSemantics(find.byKey(const Key('prof-me'))).label, allOf(contains('Quân Phạm'), contains('quan@example.com')));
    h.dispose();
  });

  for (final lang in ['en', 'ja']) {
    testWidgets('chuỗi mới ở $lang', (tester) async {
      await pump(tester, lang: lang);
      final l = await AppLocalizations.delegate.load(Locale(lang));
      expect(find.descendant(of: find.byKey(const Key('prof-workspace')), matching: find.text(l.settingsProfileWorkspace)), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('prof-plan')), matching: find.text(l.settingsProfilePlan)), findsOneWidget);
    });
  }

  for (final dark in [false, true]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('thẻ hồ sơ không tràn (dark=$dark, chữ x$scale)', (tester) async {
        await pump(tester, dark: dark, scale: scale);
        expect(find.byKey(const Key('prof-card')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
