import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_versions_repository.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/versions_providers.dart';
import 'package:best_note/features/editor/note_version_restore_page.dart';
import 'package:best_note/features/editor/note_version_view_page.dart';
import 'package:best_note/features/editor/note_versions_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'dart:ui' as ui;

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
  @override
  bool build() => true;
}

late FakeVersionsRepository repo;
late GoRouter router;

String idOf(int n) => 'n1-v$n';

Future<void> pump(WidgetTester tester, {String start = '/notes/edit/n1/versions', WorkspaceRole role = WorkspaceRole.owner, bool offline = false, bool release = false, bool dark = false, String lang = 'vi', double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  var n = 0;
  repo = FakeVersionsRepository(now: () => DateTime.utc(2026, 12, 4, 9), newId: () => 'new-${n++}');
  router = GoRouter(initialLocation: '/home', routes: [
    GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('HOME'))),
    GoRoute(path: '/notes/edit/:id', builder: (_, s) => Scaffold(body: Text('NOTE ${s.pathParameters['id']}')), routes: [
      GoRoute(path: 'versions', builder: (_, s) => NoteVersionsPage(noteId: s.pathParameters['id']!), routes: [
        GoRoute(path: ':vid', builder: (_, s) => NoteVersionViewPage(noteId: s.pathParameters['id']!, versionId: s.pathParameters['vid']!), routes: [
          GoRoute(path: 'restore', builder: (_, s) => NoteVersionRestorePage(noteId: s.pathParameters['id']!, versionId: s.pathParameters['vid']!)),
        ]),
      ]),
    ]),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      versionsRepositoryProvider.overrideWithValue(release ? null : repo),
      currentRoleProvider.overrideWith(() => _Role(role)),
      if (offline) offlineProvider.overrideWith(_Offline.new),
      releaseModeProvider.overrideWithValue(release),
    ],
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      routerConfig: router,
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: c!),
    ),
  ));
  router.push(start);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> tapKey(WidgetTester tester, String k) async {
  final f = find.byKey(Key(k));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await settle(tester);
}

Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}


Finder k(String key) => find.byKey(Key(key));

/// Q140: lịch sử phiên bản dạng dòng thời gian (prototype ver-list.html): nhóm ngày, trục chấm, avatar, bộ đếm +/−, lọc Bản đặt tên, menu ⋮.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('nhóm theo ngày: hai tiêu đề ngày (giờ Việt Nam), bản mới ở ngày mới', (tester) async {
    await pump(tester);
    expect(k('ver-day-2026-12-02'), findsOneWidget);
    expect(k('ver-day-2026-12-01'), findsOneWidget);
    final y = (String key) => tester.getTopLeft(k(key)).dy;
    expect(y('ver-day-2026-12-02'), lessThan(y('ver-row-n1-v5')));
    expect(y('ver-row-n1-v3'), lessThan(y('ver-day-2026-12-01')));
    expect(y('ver-day-2026-12-01'), lessThan(y('ver-row-n1-v2')));
    await unmount(tester);
  });

  testWidgets('mỗi bản có chấm trên trục, avatar người sửa; nhãn "Bản hiện tại" chỉ ở bản mới nhất', (tester) async {
    await pump(tester);
    for (var i = 1; i <= 5; i++) {
      expect(k('ver-dot-n1-v$i'), findsOneWidget, reason: 'chấm v$i');
      expect(k('ver-avatar-n1-v$i'), findsOneWidget, reason: 'avatar v$i');
    }
    expect(k('ver-current-badge'), findsOneWidget);
    expect(find.descendant(of: k('ver-row-n1-v5'), matching: k('ver-current-badge')), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('bộ đếm thêm/xóa: bản đầu +2, bản có thêm khối +1, bản bỏ khối −1, bản chỉ sửa chữ không có bộ đếm', (tester) async {
    await pump(tester);
    String t(String id) => find.descendant(of: k('ver-delta-$id'), matching: find.byType(Text)).evaluate().map((e) => (e.widget as Text).data).join(' ');
    expect(t('n1-v1'), '+2');
    expect(t('n1-v2'), '+1');
    expect(t('n1-v5'), '−1');
    expect(k('ver-delta-n1-v3'), findsNothing);
    await unmount(tester);
  });

  testWidgets('ghi chú giải thích và chip lọc "Tất cả" (chọn sẵn) / "Bản đặt tên"', (tester) async {
    await pump(tester);
    expect(k('ver-info'), findsOneWidget);
    expect(find.descendant(of: k('ver-filter-all'), matching: find.text('Tất cả')), findsOneWidget);
    expect(find.descendant(of: k('ver-filter-named'), matching: find.text('Bản đặt tên')), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('lọc Bản đặt tên: chưa có bản nào thì báo rỗng; đặt tên một bản thì chỉ bản đó hiện, kèm sao', (tester) async {
    await pump(tester);
    await tapKey(tester, 'ver-filter-named');
    expect(k('ver-named-empty'), findsOneWidget);
    expect(k('ver-row-n1-v2'), findsNothing);
    await repo.rename('n1', 'n1-v2', 'Bản gửi khách');
    router.go('/home');
    await settle(tester);
    router.push('/notes/edit/n1/versions');
    await settle(tester);
    await tapKey(tester, 'ver-filter-named');
    expect(k('ver-row-n1-v2'), findsOneWidget);
    expect(k('ver-row-n1-v1'), findsNothing);
    expect(find.text('Bản gửi khách'), findsOneWidget);
    await tapKey(tester, 'ver-filter-all');
    expect(k('ver-row-n1-v1'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('menu ⋮ của bản cũ: Xem, So sánh với bản hiện tại, Đặt tên, Khôi phục; chạm Xem mở màn xem', (tester) async {
    await pump(tester);
    await tapKey(tester, 'ver-more-n1-v2');
    for (final key in ['ver-act-view', 'ver-act-compare', 'ver-act-name', 'ver-act-restore']) {
      expect(k(key), findsOneWidget, reason: key);
    }
    await tapKey(tester, 'ver-act-view');
    expect(find.text('Phiên bản'), findsWidgets);
    expect(k('vv-name-edit'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('menu ⋮ của bản hiện tại: So sánh và Khôi phục bị khóa; người xem không có Đặt tên/Khôi phục', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester);
    await tapKey(tester, 'ver-more-n1-v5');
    expect(tester.getSemantics(k('ver-act-compare')).flagsCollection.isEnabled, ui.Tristate.isFalse);
    expect(tester.getSemantics(k('ver-act-restore')).flagsCollection.isEnabled, ui.Tristate.isFalse);
    h.dispose();
    await unmount(tester);
    await pump(tester, role: WorkspaceRole.viewer);
    await tapKey(tester, 'ver-more-n1-v2');
    expect(k('ver-act-view'), findsOneWidget);
    expect(k('ver-act-name'), findsNothing);
    expect(k('ver-act-restore'), findsNothing);
    await unmount(tester);
  });

  testWidgets('chạm thân thẻ vẫn mở màn xem (hành vi cũ), nút ⋮ có nhãn Semantics', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester);
    expect(tester.getSemantics(k('ver-more-n1-v2')).label, 'Tùy chọn phiên bản');
    await tapKey(tester, 'ver-row-n1-v2');
    expect(k('vv-name-edit'), findsOneWidget);
    h.dispose();
    await unmount(tester);
  });

  for (final (lang, all, named, info) in [('en', 'All', 'Named', 'Versions are saved automatically'), ('ja', 'すべて', '名前付き', '自動')]) {
    testWidgets('nhãn $lang', (tester) async {
      await pump(tester, lang: lang);
      expect(find.descendant(of: k('ver-filter-all'), matching: find.text(all)), findsOneWidget);
      expect(find.descendant(of: k('ver-filter-named'), matching: find.text(named)), findsOneWidget);
      expect(find.descendant(of: k('ver-info'), matching: find.textContaining(info)), findsOneWidget);
      await unmount(tester);
    });
  }

  testWidgets('tối và chữ 200% không tràn; nút ⋮ và chip ≥ 44', (tester) async {
    await pump(tester, dark: true, scale: 2);
    expect(tester.takeException(), isNull);
    for (final key in ['ver-more-n1-v5', 'ver-filter-all', 'ver-filter-named']) {
      final s = tester.getSize(k(key));
      expect(s.height, greaterThanOrEqualTo(44), reason: key);
    }
    await unmount(tester);
  });
}
