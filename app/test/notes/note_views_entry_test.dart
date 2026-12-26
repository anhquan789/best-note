import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/features/notes/notes_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

late GoRouter router;
String get location => router.routerDelegate.currentConfiguration.last.matchedLocation;

Future<void> open(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: NotesPage())),
    GoRoute(path: '/notes/gallery', builder: (_, _) => const Scaffold(body: Text('THU VIEN'))),
    GoRoute(path: '/notes/smart', builder: (_, _) => const Scaffold(body: Text('THONG MINH'))),
    GoRoute(path: '/notes/folders', builder: (_, _) => const Scaffold(body: Text('THU MUC'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [currentRoleProvider.overrideWith(_Role.new)],
    child: MaterialApp.router(debugShowCheckedModeBanner: false, theme: buildTheme(Brightness.light), routerConfig: router),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
}

/// Lối vào SCR-NOTE-GALLERY (nút dạng lưới ở đầu danh sách) và SCR-NOTE-SMART (menu Thêm).
void main() {
  setUpAll(loadTestFonts);

  testWidgets('nút "Dạng lưới" ở đầu danh sách mở chế độ thư viện', (tester) async {
    final h = tester.ensureSemantics();
    await open(tester);
    await tester.tap(find.bySemanticsLabel('Dạng lưới').first);
    await tester.pumpAndSettle();
    expect(location, '/notes/gallery');
    h.dispose();
  });

  testWidgets('menu Thêm có "Thư mục thông minh" mở màn tương ứng', (tester) async {
    final h = tester.ensureSemantics();
    await open(tester);
    await tester.tap(find.bySemanticsLabel('Thêm').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thư mục thông minh'));
    await tester.pumpAndSettle();
    expect(location, '/notes/smart');
    h.dispose();
  });
}
