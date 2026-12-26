import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/theme/tokens.dart';
import 'package:best_note/core/utils/note_find.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/features/editor/note_find_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../a11y/token_contrast_test.dart' show contrast;

/// Q271: tìm và thay thế trong ô bảng.
class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

const _doc = NoteDocument(id: 'x', title: 'Phân công', revision: 1, blocks: [
  DocBlock(id: 'p', kind: DocBlockKind.paragraph, text: 'Lan lo phần đầu.'),
  DocBlock(id: 't', kind: DocBlockKind.table, cells: [
    ['Người', 'Việc'],
    ['Lan', 'Gọi Lan Anh'],
    ['Minh', 'Làn gió'],
  ]),
  DocBlock(id: 'q', kind: DocBlockKind.paragraph, text: 'Hỏi lại Lan.'),
]);

class _Repo implements NoteDocumentsRepository {
  NoteDocument doc = _doc;
  var saves = 0;
  @override
  Future<NoteDocument> load(String id) async => doc;
  @override
  Future<NoteDocument> create(NoteDocument d) async => d;
  @override
  Future<NoteDocument> save(NoteDocument d) async {
    saves++;
    return doc = d.copyWith(revision: d.revision + 1);
  }

  @override
  Future<void> discard(String id) async {}
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

Future<_Repo> _pump(WidgetTester tester, {Brightness brightness = Brightness.light}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final repo = _Repo();
  await tester.pumpWidget(ProviderScope(
    overrides: [currentRoleProvider.overrideWith(_Owner.new), noteDocumentsRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp(theme: buildTheme(brightness), home: const Scaffold(body: NoteFindPage(noteId: 'x'))),
  ));
  await _settle(tester);
  return repo;
}

String _count(WidgetTester tester) => tester.widget<Text>(find.byKey(const Key('find-count'))).data!;

/// Chữ đang được tô màu "kết quả hiện tại" nằm trong ô nào.
String _currentCell(WidgetTester tester) {
  for (final (r, row) in _doc.blocks[1].cells.indexed) {
    for (var c = 0; c < row.length; c++) {
      final cell = find.byKey(Key('cell-t-$r-$c'));
      final text = tester.widget<Text>(find.descendant(of: cell, matching: find.byType(Text)));
      var hit = false;
      text.textSpan!.visitChildren((s) {
        if (s is TextSpan && s.style?.backgroundColor == AppTokens.light.accent) hit = true;
        return true;
      });
      if (hit) return '$r-$c';
    }
  }
  return '';
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 6));
}

void main() {
  test('kết quả theo thứ tự đọc: khối trước, ô theo hàng rồi cột', () {
    final m = findInNote(findBlocksOf(_doc), 'lan', keepMarks: true);
    expect([for (final x in m) (x.blockId, x.row, x.col).toString()], ['(p, -1, -1)', '(t, 1, 0)', '(t, 1, 1)', '(q, -1, -1)']);
  });

  testWidgets('tìm thấy chữ trong bảng, tô sáng và nhảy tới đúng ô', (tester) async {
    await _pump(tester);
    await tester.enterText(find.byKey(const Key('find-field')), 'Anh');
    await _settle(tester);
    expect(_count(tester), '1/1');
    expect(_currentCell(tester), '1-1');
    await tester.enterText(find.byKey(const Key('find-field')), 'Minh');
    await _settle(tester);
    expect(_currentCell(tester), '2-0');
    await _close(tester);
  });

  testWidgets('chỗ đang chọn dùng chữ tối trên nền hổ phách (đọc được ở chế độ tối)', (tester) async {
    await _pump(tester, brightness: Brightness.dark);
    await tester.enterText(find.byKey(const Key('find-field')), 'Anh');
    await _settle(tester);
    final text = tester.widget<Text>(find.descendant(of: find.byKey(const Key('cell-t-1-1')), matching: find.byType(Text)));
    TextStyle? cur;
    text.textSpan!.visitChildren((s) {
      if (s is TextSpan && s.style?.backgroundColor == AppTokens.dark.accent) cur = s.style;
      return true;
    });
    expect(cur?.color, AppTokens.dark.onAccent);
    expect(contrast(AppTokens.dark.onAccent, AppTokens.dark.accent), greaterThan(4.5));
    await _close(tester);
  });

  testWidgets('Thay tất cả đổi cả khối chữ và ô bảng, đúng dấu; một lần Hoàn tác trả lại hết', (tester) async {
    final repo = await _pump(tester);
    await tester.enterText(find.byKey(const Key('find-field')), 'lan');
    await tester.tap(find.byKey(const Key('replace-toggle')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('replace-field')), 'Mai');
    await tester.pump();
    await tester.tap(find.byKey(const Key('replace-all')));
    await _settle(tester);
    expect(repo.doc.blocks[0].text, 'Mai lo phần đầu.');
    expect(repo.doc.blocks[1].cells, [['Người', 'Việc'], ['Mai', 'Gọi Mai Anh'], ['Minh', 'Làn gió']]);
    expect(repo.doc.blocks[2].text, 'Hỏi lại Mai.');
    expect(find.text('Đã thay 4 chỗ'), findsOneWidget);
    await tester.tap(find.text('Hoàn tác'));
    await _settle(tester);
    expect(repo.doc.blocks[0].text, _doc.blocks[0].text);
    expect(repo.doc.blocks[1].cells, _doc.blocks[1].cells);
    await _close(tester);
  });

  testWidgets('Thay một chỗ trong ô: chỉ ô đang chọn đổi', (tester) async {
    final repo = await _pump(tester);
    await tester.enterText(find.byKey(const Key('find-field')), 'Lan');
    await tester.tap(find.byKey(const Key('replace-toggle')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('replace-field')), 'Mai');
    await tester.pump();
    await tester.tap(find.byKey(const Key('find-next')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('replace-one')));
    await _settle(tester);
    expect(repo.doc.blocks[1].cells[1], ['Mai', 'Gọi Lan Anh']);
    expect(repo.doc.blocks[0].text, _doc.blocks[0].text);
    await _close(tester);
  });
}
