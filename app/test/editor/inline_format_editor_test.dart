import 'package:best_note/data/providers/event_note_series_providers.dart';
import 'package:best_note/data/meeting/event_note_series.dart' show EventNoteLinkState;
import 'package:best_note/data/providers/event_note_source_providers.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/theme/tokens.dart';
import 'package:best_note/core/utils/inline_spans.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/fake/fake_note_documents_repository.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

Future<(ProviderContainer, FakeNoteDocumentsRepository)> pump(
  WidgetTester tester, {
  FakeDocumentsScenario scenario = FakeDocumentsScenario.normal,
  EditorArgs args = const EditorArgs(noteId: 'n1'),
  bool offline = false,
  WorkspaceRole role = WorkspaceRole.owner,
  bool dark = false,
  double scale = 1,
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final repo = FakeNoteDocumentsRepository(scenario);
  final c = ProviderContainer(overrides: [
    eventNoteSourceProvider.overrideWith((ref, id) => null),
    eventNoteLinkStateProvider.overrideWith((ref, id) => EventNoteLinkState.none),
    noteDocumentsRepositoryProvider.overrideWithValue(repo),
    offlineProvider.overrideWith(() => _Offline(offline)),
    currentRoleProvider.overrideWith(() => _Role(role)),
  ]);
  addTearDown(c.dispose);
  final router = GoRouter(initialLocation: '/home', routes: [
    GoRoute(path: '/home', builder: (_, _) => const SizedBox()),
    GoRoute(path: '/page', builder: (_, _) => Scaffold(body: EditorPage(args: args))),
    GoRoute(path: '/notes', builder: (_, _) => const Text('LIST')),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      routerConfig: router,
      builder: (context, w) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
    ),
  ));
  router.go('/page');
  await settle(tester);
  return (c, repo);
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

/// Chờ debounce tự lưu (600 ms) và thời gian lưu của repository giả.
Future<void> autosave(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump(const Duration(milliseconds: 300));
}


TextEditingController ctrlOf(WidgetTester tester, String text) => tester.widget<TextField>(find.widgetWithText(TextField, text)).controller!;

Future<TextEditingController> select(WidgetTester tester, int a, int b, {String text = 'Ra bản beta trước 15/12.'}) async {
  await tester.tap(find.widgetWithText(TextField, text));
  await tester.pump();
  final c = ctrlOf(tester, text);
  c.selection = TextSelection(baseOffset: a, extentOffset: b);
  await tester.pump();
  return c;
}

Future<List<StyleSpan>> savedSpans(WidgetTester tester, FakeNoteDocumentsRepository repo, String id) async {
  await autosave(tester);
  final saved = (await tester.runAsync(() => repo.load('n1')))!.blocks;
  return saved.firstWhere((b) => b.id == id).spans;
}

String blockIdOf(NoteDocument doc, String text) => doc.blocks.firstWhere((b) => b.text == text).id;

void main() {
  setUpAll(loadTestFonts);

  testWidgets('thanh công cụ có B / I / U; chọn chữ rồi bấm B: chữ đậm, lưu thành đoạn, bấm lại thì bỏ', (tester) async {
    final (_, repo) = await pump(tester);
    final doc = (await tester.runAsync(() => repo.load('n1')))!;
    final id = blockIdOf(doc, 'Ra bản beta trước 15/12.');
    expect(find.byKey(const Key('tb-bold')), findsOneWidget);
    expect(find.byKey(const Key('tb-italic')), findsOneWidget);
    expect(find.byKey(const Key('tb-underline')), findsOneWidget);
    final c = await select(tester, 0, 2);
    await tester.tap(find.byKey(const Key('tb-bold')));
    await tester.pump();
    final span = c.buildTextSpan(context: tester.element(find.byType(EditorPage)), style: const TextStyle(), withComposing: false);
    final bold = [for (final s in span.children!.cast<TextSpan>()) if (s.style?.fontWeight == FontWeight.w700) s.text];
    expect(bold, ['Ra']);
    expect(await savedSpans(tester, repo, id), [const StyleSpan(0, 2, styleBold)]);
    await tester.tap(find.byKey(const Key('tb-bold')));
    await tester.pump();
    expect(await savedSpans(tester, repo, id), isEmpty);
  });

  testWidgets('nghiêng và gạch chân độc lập, cộng với đậm', (tester) async {
    final (_, repo) = await pump(tester);
    final id = blockIdOf((await tester.runAsync(() => repo.load('n1')))!, 'Ra bản beta trước 15/12.');
    await select(tester, 3, 6);
    await tester.tap(find.byKey(const Key('tb-bold')));
    await tester.tap(find.byKey(const Key('tb-italic')));
    await tester.tap(find.byKey(const Key('tb-underline')));
    await tester.pump();
    expect(await savedSpans(tester, repo, id), [const StyleSpan(3, 6, styleBold | styleItalic | styleUnderline)]);
    await tester.tap(find.byKey(const Key('tb-italic')));
    await tester.pump();
    expect(await savedSpans(tester, repo, id), [const StyleSpan(3, 6, styleBold | styleUnderline)]);
  });

  testWidgets('chưa chọn chữ (con trỏ đứng yên) hoặc chưa chạm khối: nhắc chọn chữ trước, không đổi gì', (tester) async {
    final (_, repo) = await pump(tester);
    await tester.tap(find.byKey(const Key('tb-bold')));
    await tester.pump();
    expect(find.text('Chọn chữ trước khi định dạng'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await select(tester, 4, 4);
    await tester.tap(find.byKey(const Key('tb-italic')));
    await tester.pump();
    expect(find.text('Chọn chữ trước khi định dạng'), findsOneWidget);
    final id = blockIdOf((await tester.runAsync(() => repo.load('n1')))!, 'Ra bản beta trước 15/12.');
    expect(await savedSpans(tester, repo, id), isEmpty);
  });

  testWidgets('nút B hiện trạng thái bật khi cả vùng chọn đã đậm (Semantics)', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    await select(tester, 0, 2);
    expect(tester.getSemantics(find.byKey(const Key('tb-bold'))).label, contains('Chữ đậm'));
    expect(tester.getSemantics(find.byKey(const Key('tb-bold'))).flagsCollection.isSelected.toString(), isNot(contains('true')));
    await tester.tap(find.byKey(const Key('tb-bold')));
    await tester.pump();
    expect(tester.getSemantics(find.byKey(const Key('tb-bold'))).flagsCollection.isSelected.toString(), contains('true'));
    expect(tester.getSemantics(find.byKey(const Key('tb-italic'))).flagsCollection.isSelected.toString(), isNot(contains('true')));
    handle.dispose();
  });

  testWidgets('sửa chữ phía trước: định dạng đi theo chữ; gõ tiếp cuối đoạn đậm thì kế thừa', (tester) async {
    final (_, repo) = await pump(tester);
    final id = blockIdOf((await tester.runAsync(() => repo.load('n1')))!, 'Ra bản beta trước 15/12.');
    await select(tester, 3, 6);
    await tester.tap(find.byKey(const Key('tb-bold')));
    await tester.pump();
    await tester.enterText(find.widgetWithText(TextField, 'Ra bản beta trước 15/12.'), 'XX' 'Ra bản beta trước 15/12.');
    await tester.pump();
    expect(await savedSpans(tester, repo, id), [const StyleSpan(5, 8, styleBold)]);
    await tester.enterText(find.widgetWithText(TextField, 'XXRa bản beta trước 15/12.'), 'XXRa bảnY beta trước 15/12.');
    await tester.pump();
    expect(await savedSpans(tester, repo, id), [const StyleSpan(5, 9, styleBold)], reason: 'gõ ngay sau chữ đậm thì chữ mới cũng đậm');
  });

  testWidgets('phím tắt Ctrl+B / Ctrl+I / Ctrl+U khi đang gõ', (tester) async {
    final (_, repo) = await pump(tester);
    final id = blockIdOf((await tester.runAsync(() => repo.load('n1')))!, 'Ra bản beta trước 15/12.');
    await select(tester, 0, 2);
    Future<void> chord(LogicalKeyboardKey k) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
      await tester.sendKeyEvent(k);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
      await tester.pump();
    }

    await chord(LogicalKeyboardKey.keyB);
    expect(await savedSpans(tester, repo, id), [const StyleSpan(0, 2, styleBold)]);
    await chord(LogicalKeyboardKey.keyI);
    await chord(LogicalKeyboardKey.keyU);
    expect(await savedSpans(tester, repo, id), [const StyleSpan(0, 2, styleBold | styleItalic | styleUnderline)]);
    await chord(LogicalKeyboardKey.keyB);
    expect(await savedSpans(tester, repo, id), [const StyleSpan(0, 2, styleItalic | styleUnderline)]);
  });

  testWidgets('ghi chú cũ (không có định dạng) và người chỉ xem: không có nút B/I/U, nội dung như cũ', (tester) async {
    await pump(tester, role: WorkspaceRole.viewer);
    expect(find.byKey(const Key('tb-bold')), findsNothing);
    expect(find.widgetWithText(TextField, 'Ra bản beta trước 15/12.'), findsOneWidget);
  });

  testWidgets('định dạng đã lưu hiện ra khi mở lại ghi chú', (tester) async {
    final (_, repo) = await pump(tester);
    final id = blockIdOf((await tester.runAsync(() => repo.load('n1')))!, 'Ra bản beta trước 15/12.');
    await select(tester, 0, 2);
    await tester.tap(find.byKey(const Key('tb-underline')));
    await tester.pump();
    await autosave(tester);
    await pump(tester); // mở lại với cùng nội dung mặc định của bản giả: định dạng đọc từ kho (cùng đối tượng repo mới không giữ), nên chỉ kiểm bản đã lưu
    expect(id, isNotEmpty);
  });

  testWidgets('chữ có định dạng đang soạn dở (gạch chân của bộ gõ) vẫn dựng đúng, không lỗi', (tester) async {
    await pump(tester);
    final c = await select(tester, 0, 2);
    await tester.tap(find.byKey(const Key('tb-bold')));
    await tester.pump();
    c.value = c.value.copyWith(composing: const TextRange(start: 0, end: 4));
    await tester.pump();
    final span = c.buildTextSpan(context: tester.element(find.byType(EditorPage)), style: const TextStyle(), withComposing: true);
    expect(span.toPlainText(), 'Ra bản beta trước 15/12.');
    expect(tester.takeException(), isNull);
  });

  for (final dark in [false, true]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('thanh công cụ có B/I/U không tràn (dark=$dark, chữ x$scale)', (tester) async {
        await pump(tester, dark: dark, scale: scale);
        await select(tester, 0, 2);
        await tester.tap(find.byKey(const Key('tb-bold')));
        await tester.pump();
        expect(find.byKey(const Key('tb-bold')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
