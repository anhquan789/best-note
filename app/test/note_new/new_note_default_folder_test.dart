import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_templates_repository.dart';
import 'package:best_note/data/providers/scoped_settings_providers.dart';
import 'package:best_note/data/providers/templates_providers.dart';
import 'package:best_note/data/settings/notes_prefs.dart';
import 'package:best_note/features/notes/new_note_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// Q85: màn tạo ghi chú mới đọc "Thư mục mặc định cho ghi chú mới" của SCR-SET-NOTES (`notesPrefsProvider`).
Future<ProviderContainer> _pump(WidgetTester tester, {String? defaultFolder, bool dark = false, double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final c = ProviderContainer(overrides: [
    templatesRepositoryProvider.overrideWithValue(FakeTemplatesRepository()),
    currentRoleProvider.overrideWith(_Role.new),
  ]);
  addTearDown(c.dispose);
  if (defaultFolder != null) c.read(scopedSettingsProvider.notifier).set(defNotesFolder, defaultFolder);
  final router = GoRouter(initialLocation: '/new', routes: [
    GoRoute(path: '/new', builder: (_, _) => const Scaffold(body: NewNotePage())),
    GoRoute(path: '/notes/editor', builder: (_, s) => Text('EDITOR ${s.uri.query}')),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp.router(
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      routerConfig: router,
      builder: (context, w) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
    ),
  ));
  await _settle(tester);
  return c;
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

Future<void> _blank(WidgetTester tester) async {
  await tester.tap(find.text('Ghi chú trống'));
  await tester.pumpAndSettle();
}

bool _selected(WidgetTester tester, String label) => tester.getSemantics(find.ancestor(of: find.text(label), matching: find.byType(Semantics)).first).flagsCollection.isSelected.name == 'isTrue';

void main() {
  setUpAll(loadTestFonts);

  testWidgets('chưa đặt thư mục mặc định: "Không thư mục" được chọn, không có tham số folder', (tester) async {
    final h = tester.ensureSemantics();
    await _pump(tester);
    expect(_selected(tester, 'Không thư mục'), isTrue);
    await _blank(tester);
    expect(find.text('EDITOR start=blank'), findsOneWidget);
    h.dispose();
  });

  testWidgets('có thư mục mặc định: được chọn sẵn và truyền sang trình soạn thảo', (tester) async {
    final h = tester.ensureSemantics();
    await _pump(tester, defaultFolder: 'f3');
    expect(_selected(tester, 'Khách hàng'), isTrue);
    expect(_selected(tester, 'Không thư mục'), isFalse);
    await _blank(tester);
    expect(find.text('EDITOR start=blank&folder=f3'), findsOneWidget);
    h.dispose();
  });

  testWidgets('người dùng chọn thư mục khác (hoặc "Không thư mục") thì thắng mặc định', (tester) async {
    await _pump(tester, defaultFolder: 'f3');
    await tester.tap(find.text('Ý tưởng sản phẩm'));
    await tester.pump();
    await _blank(tester);
    expect(find.text('EDITOR start=blank&folder=f2'), findsOneWidget);
  });

  testWidgets('chọn "Không thư mục" dù có mặc định: không truyền thư mục', (tester) async {
    await _pump(tester, defaultFolder: 'f3');
    await tester.tap(find.text('Không thư mục'));
    await tester.pump();
    await _blank(tester);
    expect(find.text('EDITOR start=blank'), findsOneWidget);
  });

  testWidgets('thư mục mặc định đã bị xóa: coi như không có', (tester) async {
    final h = tester.ensureSemantics();
    await _pump(tester, defaultFolder: 'da-xoa');
    expect(_selected(tester, 'Không thư mục'), isTrue);
    await _blank(tester);
    expect(find.text('EDITOR start=blank'), findsOneWidget);
    h.dispose();
  });

  testWidgets('đổi cài đặt khi màn đang mở (chưa tự chọn): mặc định mới được dùng', (tester) async {
    final c = await _pump(tester, defaultFolder: 'f3');
    c.read(scopedSettingsProvider.notifier).set(defNotesFolder, 'f2');
    await tester.pump();
    await _blank(tester);
    expect(find.text('EDITOR start=blank&folder=f2'), findsOneWidget);
  });

  testWidgets('đặt lại cài đặt Ghi chú khi màn đang mở: về không có thư mục mặc định', (tester) async {
    final c2 = await _pump(tester, defaultFolder: 'f3');
    c2.read(scopedSettingsProvider.notifier).resetNotes();
    await tester.pump();
    await _blank(tester);
    expect(find.text('EDITOR start=blank'), findsOneWidget);
  });

  testWidgets('chọn mẫu hoặc checklist cũng mang thư mục mặc định', (tester) async {
    await _pump(tester, defaultFolder: 'f3');
    await tester.tap(find.text('Checklist'));
    await tester.pumpAndSettle();
    expect(find.text('EDITOR start=checklist&folder=f3'), findsOneWidget);
  });

  testWidgets('200% nền tối: không tràn', (tester) async {
    await _pump(tester, defaultFolder: 'f3', dark: true, scale: 2);
    expect(tester.takeException(), isNull);
  });
}
