import 'package:best_note/core/router/app_shell.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/providers/scoped_settings_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

late GoRouter router;

String get location => router.routerDelegate.currentConfiguration.last.matchedLocation;

Future<void> open(WidgetTester tester, {int items = 3, Size size = const Size(402, 874)}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  win(tester, size);
  addTearDown(tester.view.reset);
  router = GoRouter(initialLocation: '/notes', routes: [
    GoRoute(path: '/notifications', builder: (_, _) => const Scaffold(body: Text('trang thông báo'))),
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => AppShell(shell: shell),
      branches: [
        for (final n in ['notes', 'calendar', 'settings']) StatefulShellBranch(routes: [GoRoute(path: '/$n', builder: (_, _) => Scaffold(body: Text('trang $n')))]),
      ],
    ),
  ]);
  addTearDown(router.dispose);
  final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
  addTearDown(c.dispose);
  c.read(scopedSettingsProvider.notifier).setNavItems(items);
  await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp.router(theme: buildTheme(Brightness.light), routerConfig: router)));
  await tester.pump(const Duration(milliseconds: 400));
}

/// Thanh điều hướng theo cài đặt (3 hoặc 4 mục) và theo bề rộng cửa sổ (đáy / bên).
/// Đặt kích thước cửa sổ logic (MediaQuery cũng đổi theo).
void win(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('3 mục (mặc định): ghi chú, lịch, cài đặt; không có Thông báo', (tester) async {
    await open(tester);
    for (final l in ['Ghi chú', 'Lịch', 'Cài đặt']) {
      expect(find.text(l), findsOneWidget, reason: l);
    }
    expect(find.text('Thông báo'), findsNothing);
  });

  testWidgets('4 mục: thêm Thông báo giữa Lịch và Cài đặt; chạm mở trang thông báo, không đổi tab', (tester) async {
    await open(tester, items: 4);
    final xs = [for (final l in ['Ghi chú', 'Lịch', 'Thông báo', 'Cài đặt']) tester.getCenter(find.text(l)).dx];
    expect(xs, orderedEquals([...xs]..sort()), reason: 'đúng thứ tự trái sang phải');
    await tester.tap(find.text('Thông báo'));
    await tester.pumpAndSettle();
    expect(location, '/notifications');
  });

  testWidgets('4 mục: Cài đặt vẫn chuyển tab Cài đặt', (tester) async {
    await open(tester, items: 4);
    await tester.tap(find.text('Cài đặt'));
    await tester.pumpAndSettle();
    expect(location, '/settings');
  });

  testWidgets('cửa sổ hẹp: thanh nằm ở đáy', (tester) async {
    await open(tester);
    expect(tester.getCenter(find.text('Lịch')).dy, greaterThan(700));
  });

  testWidgets('cửa sổ rộng (xoay ngang máy bảng): thanh nằm bên trái, nội dung bên phải, không tràn', (tester) async {
    await open(tester, size: const Size(900, 600));
    expect(tester.takeException(), isNull);
    expect(tester.getCenter(find.text('Lịch')).dx, lessThan(150));
    expect(tester.getTopLeft(find.text('trang notes')).dx, greaterThanOrEqualTo(96), reason: 'nội dung bắt đầu sau thanh bên');
  });

  testWidgets('xoay màn hình giữa chừng: đổi từ đáy sang bên mà không mất tab đang mở', (tester) async {
    await open(tester);
    await tester.tap(find.text('Lịch'));
    await tester.pumpAndSettle();
    expect(find.text('trang calendar'), findsOneWidget);
    win(tester, const Size(900, 600));
    await tester.pumpAndSettle();
    expect(find.text('trang calendar'), findsOneWidget);
    expect(location, '/calendar');
    expect(tester.takeException(), isNull);
  });
}
