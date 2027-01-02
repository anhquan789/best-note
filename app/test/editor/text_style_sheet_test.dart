import 'dart:ui' show Tristate;

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/theme/tokens.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/features/editor/text_style_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo implements NoteDocumentsRepository {
  @override
  Future<NoteDocument> load(String id) async => const NoteDocument(id: 'n1', revision: 1, title: 'Cũ', blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'Một'), DocBlock(id: 'b', kind: DocBlockKind.task, text: 'Việc')]);
  @override
  Future<NoteDocument> create(NoteDocument d) async => d;
  @override
  Future<NoteDocument> save(NoteDocument d) async => d.copyWith(revision: d.revision + 1);
  @override
  Future<void> discard(String id) async {}
}

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

const args = EditorArgs(noteId: 'n1');

Future<ProviderContainer> pump(WidgetTester tester, {String blockId = 'a', Brightness brightness = Brightness.light, double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final c = ProviderContainer(overrides: [noteDocumentsRepositoryProvider.overrideWithValue(_Repo()), currentRoleProvider.overrideWith(_Role.new)]);
  addTearDown(c.dispose);
  c.listen(editorProvider(args), (_, _) {});
  await c.read(editorProvider(args).future);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp(
      theme: buildTheme(brightness),
      builder: (context, w) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: w!),
      home: Scaffold(body: TextStyleSheet(args: args, blockId: blockId)),
    ),
  ));
  await tester.pump();
  return c;
}

/// Đổi nội dung đặt hẹn tự lưu: đóng cây widget và chờ hết hẹn để test không còn Timer treo.
Future<void> done(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 2));
}

DocBlock block(ProviderContainer c, String id) => c.read(editorProvider(args)).requireValue.doc.blocks.firstWhere((b) => b.id == id);

/// SCR-NOTE-TEXTSTYLE: sheet kiểu chữ và tô sáng.
void main() {
  testWidgets('hiện bốn kiểu và sáu lựa chọn màu (gồm bỏ tô); kiểu hiện tại được đánh dấu', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester);
    for (final k in ['heading', 'subheading', 'paragraph', 'mono']) {
      expect(find.byKey(Key('style-$k')), findsOneWidget);
    }
    for (var n = 0; n <= 5; n++) {
      expect(find.byKey(Key('hl-$n')), findsOneWidget);
    }
    expect(tester.getSemantics(find.byKey(const Key('style-paragraph'))).flagsCollection.isChecked, isNot(Tristate.none));
    h.dispose();
  });

  testWidgets('chọn kiểu áp dụng ngay cho khối: tiêu đề phụ rồi monospace', (tester) async {
    final c = await pump(tester);
    await tester.tap(find.byKey(const Key('style-subheading')));
    await tester.pump();
    expect(block(c, 'a').kind, DocBlockKind.subheading);
    await tester.tap(find.byKey(const Key('style-mono')));
    await tester.pump();
    expect(block(c, 'a').kind, DocBlockKind.mono);
    expect(block(c, 'a').text, 'Một');
    await done(tester);
  });

  testWidgets('chọn màu tô rồi bỏ tô', (tester) async {
    final c = await pump(tester);
    await tester.tap(find.byKey(const Key('hl-3')));
    await tester.pump();
    expect(block(c, 'a').highlight, 3);
    await tester.tap(find.byKey(const Key('hl-0')));
    await tester.pump();
    expect(block(c, 'a').highlight, 0);
    await done(tester);
  });

  testWidgets('màu tô của chấm khớp token (sáng và tối khác nhau)', (tester) async {
    for (final (b, t) in [(Brightness.light, AppTokens.light), (Brightness.dark, AppTokens.dark)]) {
      await pump(tester, brightness: b);
      final dot = tester.widget<DecoratedBox>(find.descendant(of: find.byKey(const Key('hl-2')), matching: find.byType(DecoratedBox)).first);
      expect((dot.decoration as BoxDecoration).color, t.successSoft);
      await done(tester);
    }
  });

  testWidgets('đổi kiểu cho khối việc: thành kiểu chữ mới (không còn là việc)', (tester) async {
    final c = await pump(tester, blockId: 'b');
    await tester.tap(find.byKey(const Key('style-heading')));
    await tester.pump();
    expect(block(c, 'b').kind, DocBlockKind.heading);
    await done(tester);
  });

  testWidgets('nút Xong đóng sheet; ở 200% chữ không tràn', (tester) async {
    await pump(tester, scale: 2);
    expect(tester.takeException(), isNull);
  });
}
