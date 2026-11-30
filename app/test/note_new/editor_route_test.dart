import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:best_note/bootstrap.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

Future<ProviderContainer> pumpApp(WidgetTester tester, WorkspaceRole role) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final c = ProviderContainer(overrides: [currentRoleProvider.overrideWith(() => _Role(role))]);
  addTearDown(c.dispose);
  c.read(sessionProvider.notifier)
    ..signIn()
    ..consent()
    ..chooseWorkspace();
  await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const BestNoteApp()));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  return c;
}

Future<void> go(WidgetTester tester, ProviderContainer c, String loc) async {
  c.read(routerProvider).go(loc);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

void main() {
  setUpAll(loadTestFonts);

  for (final role in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
    testWidgets('${role.name} mở thẳng /notes/editor (liên kết sâu) thì bị đưa về /notes', (tester) async {
      final c = await pumpApp(tester, role);
      await go(tester, c, '/notes/editor?start=blank');
      expect(c.read(routerProvider).state.uri.path, '/notes');
      expect(find.text('Trình soạn thảo sẽ có ở bước sau'), findsNothing);
    });
  }

  testWidgets('người chỉnh sửa vào được; start lạ thành ghi chú trống', (tester) async {
    final c = await pumpApp(tester, WorkspaceRole.editor);
    await go(tester, c, '/notes/editor?start=hack');
    expect(c.read(routerProvider).state.uri.path, '/notes/editor');
    expect(find.text('Tiêu đề'), findsOneWidget, reason: 'gợi ý ô tiêu đề của ghi chú trống');
    expect(find.text('Họp: [Chủ đề]'), findsNothing);
  });

  testWidgets('mẫu không tồn tại bị bỏ qua; mẫu có thật thì điền tiêu đề và thư mục', (tester) async {
    final c = await pumpApp(tester, WorkspaceRole.owner);
    await go(tester, c, '/notes/editor?start=template&folder=khong-co&tpl=khong-co');
    expect(find.text('Tiêu đề'), findsOneWidget, reason: 'tpl lạ thành ghi chú trống');
    await go(tester, c, '/notes/editor?start=template&folder=f3&tpl=retro');
    expect(find.text('Retro sprint [số]'), findsWidgets);
    await go(tester, c, '/notes/editor?start=checklist&tpl=retro');
    expect(find.text('Retro sprint [số]'), findsNothing, reason: 'tpl chỉ có nghĩa khi start=template');
    expect(find.text('Việc cần làm'), findsOneWidget);
  });

  test('sanitizeStart chỉ nhận blank, checklist, template', () {
    expect(EditorRoute.sanitizeStart('blank'), 'blank');
    expect(EditorRoute.sanitizeStart('checklist'), 'checklist');
    expect(EditorRoute.sanitizeStart('template'), 'template');
    for (final bad in ['', 'x', 'BLANK', 'template ', '../notes']) {
      expect(EditorRoute.sanitizeStart(bad), 'blank', reason: bad);
    }
  });
}
