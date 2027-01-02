// Q409: ghi chú trống mới thì con trỏ ở tiêu đề và bàn phím mở; các lối vào khác giữ nguyên.
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/providers/editor_providers.dart';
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

/// Ô tiêu đề là ô nhập đầu tiên của trình soạn thảo.
bool titleHasFocus(WidgetTester tester) => tester.widget<EditableText>(find.descendant(of: find.byType(EditorPage), matching: find.byType(EditableText)).first).focusNode.hasFocus;

void main() {
  setUpAll(loadTestFonts);

  testWidgets('ghi chú trống mới: tiêu đề nhận con trỏ, bàn phím mở, gõ được ngay', (tester) async {
    final c = await pumpApp(tester, WorkspaceRole.editor);
    await go(tester, c, '/notes/editor?start=blank');
    expect(titleHasFocus(tester), isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
    tester.testTextInput.enterText('Biên bản');
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Biên bản'), findsWidgets);
  });

  testWidgets('danh sách việc và mẫu: không tự đặt con trỏ vào tiêu đề', (tester) async {
    for (final loc in ['/notes/editor?start=checklist', '/notes/editor?start=template&tpl=retro']) {
      final c = await pumpApp(tester, WorkspaceRole.editor);
      await go(tester, c, loc);
      expect(titleHasFocus(tester), isFalse, reason: loc);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
    }
  });

  testWidgets('đã bỏ con trỏ thì xoay máy hay quay lại từ màn khác không giật bàn phím lại', (tester) async {
    final c = await pumpApp(tester, WorkspaceRole.editor);
    await go(tester, c, '/notes/editor?start=blank');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.binding.setSurfaceSize(const Size(874, 402));
    await tester.pump(const Duration(milliseconds: 400));
    expect(titleHasFocus(tester), isFalse, reason: 'xoay máy');
    await tester.binding.setSurfaceSize(const Size(402, 874));
    final nav = Navigator.of(tester.element(find.byType(EditorPage)));
    nav.push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    nav.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(titleHasFocus(tester), isFalse, reason: 'quay lại');
  });

  testWidgets('bàn phím đã ẩn mà con trỏ còn ở tiêu đề: mở màn khác rồi quay lại không bật bàn phím', (tester) async {
    final c = await pumpApp(tester, WorkspaceRole.editor);
    await go(tester, c, '/notes/editor?start=blank');
    tester.testTextInput.hide(); // như bấm nút quay lại của Android: bàn phím ẩn, con trỏ vẫn còn
    final nav = Navigator.of(tester.element(find.byType(EditorPage)));
    nav.push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    nav.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(titleHasFocus(tester), isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  final titleField = find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'Tiêu đề');
  final lines = List.generate(260, (i) => 'dòng $i').join('\n');

  Future<void> pasteIntoBody(WidgetTester tester) async {
    final body = find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText != 'Tiêu đề').first;
    await tester.tap(body);
    await tester.pump();
    await tester.enterText(body, lines);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('dán văn bản rất dài vào thân ghi chú trống: con trỏ không nhảy lên tiêu đề', (tester) async {
    final c = await pumpApp(tester, WorkspaceRole.editor);
    await go(tester, c, '/notes/editor?start=blank');
    await pasteIntoBody(tester);
    expect(find.byType(CustomScrollView), findsWidgets, reason: 'đã sang thân ghi chú dài');
    expect(titleField, findsOneWidget);
    expect(tester.widget<EditableText>(find.descendant(of: titleField, matching: find.byType(EditableText))).focusNode.hasFocus, isFalse);
  });

  testWidgets('ghi chú đã dài, đã bỏ con trỏ: cuộn xuống rồi lên đầu không bật bàn phím', (tester) async {
    final c = await pumpApp(tester, WorkspaceRole.editor);
    await go(tester, c, '/notes/editor?start=blank');
    await pasteIntoBody(tester);
    final before = tester.state(find.descendant(of: titleField, matching: find.byType(EditableText)));
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump(const Duration(milliseconds: 400));
    final scroll = tester.widget<CustomScrollView>(find.byType(CustomScrollView).first).controller!;
    scroll.jumpTo(scroll.position.maxScrollExtent);
    await tester.pump(const Duration(milliseconds: 400));
    expect(titleField, findsNothing, reason: 'tiêu đề đã ra ngoài màn');
    scroll.jumpTo(0);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.state(find.descendant(of: titleField, matching: find.byType(EditableText))), same(before), reason: 'ô tiêu đề không bị tạo lại nên autofocus không chạy lần nữa');
    expect(tester.widget<EditableText>(find.descendant(of: titleField, matching: find.byType(EditableText))).focusNode.hasFocus, isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('ghi chú dài co lại khi không ô nào giữ con trỏ: tiêu đề dựng lại mà không bật bàn phím', (tester) async {
    final c = await pumpApp(tester, WorkspaceRole.editor);
    await go(tester, c, '/notes/editor?start=blank');
    await pasteIntoBody(tester);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump(const Duration(milliseconds: 400));
    const args = EditorArgs(start: 'blank');
    final notifier = c.read(editorProvider(args).notifier);
    for (final b in c.read(editorProvider(args)).requireValue.doc.blocks.skip(1).toList()) {
      notifier.remove(b.id);
    }
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(CustomScrollView), findsNothing, reason: 'đã về thân ngắn');
    expect(tester.widget<EditableText>(find.descendant(of: titleField, matching: find.byType(EditableText))).focusNode.hasFocus, isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
  });
}
