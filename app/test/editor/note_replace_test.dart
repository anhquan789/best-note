import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/utils/inline_spans.dart';
import 'package:best_note/core/utils/note_find.dart';
import 'package:best_note/core/utils/note_replace.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/security/note_lock.dart';
import 'package:best_note/data/providers/note_lock_providers.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/features/editor/note_find_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q268: thay thế trong một ghi chú (SCR-EDIT-FIND).
class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

const _doc = NoteDocument(id: 'x', title: 'Kế hoạch', revision: 1, blocks: [
  DocBlock(id: 'h', kind: DocBlockKind.heading, text: 'Tiếng Việt và 東京'),
  DocBlock(id: 'p', kind: DocBlockKind.paragraph, text: 'Người mới, người cũ.', spans: [StyleSpan(0, 5, styleBold), StyleSpan(10, 19, styleItalic)]),
  DocBlock(id: 't', kind: DocBlockKind.task, text: 'Gọi người phụ trách', done: true),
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

Future<_Repo> _pump(WidgetTester tester, {WorkspaceRole role = WorkspaceRole.editor, bool locked = false}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final repo = _Repo();
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [currentRoleProvider.overrideWith(() => _Role(role)), noteDocumentsRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: NoteFindPage(noteId: 'x'))),
  ));
  await _settle(tester);
  if (locked) {
    ProviderScope.containerOf(tester.element(find.byType(NoteFindPage))).read(noteLockSettingsProvider.notifier).set('x', const NoteLockSettings(enabled: true));
    await _settle(tester);
  }
  return repo;
}

Future<void> _enter(WidgetTester tester, String query, String replacement) async {
  await tester.enterText(find.byKey(const Key('find-field')), query);
  await tester.pump();
  await tester.tap(find.byKey(const Key('replace-toggle')));
  await tester.pump();
  await tester.enterText(find.byKey(const Key('replace-field')), replacement);
  await tester.pump();
}

List<String> _texts(_Repo r) => [for (final b in r.doc.blocks) b.text];

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 6));
}

void main() {
  test('giữ định dạng quanh chỗ thay; chỗ thay mang định dạng của chữ đầu tiên bị thay', () {
    final r = replaceRanges('Người mới, người cũ.', const [StyleSpan(0, 5, styleBold), StyleSpan(10, 19, styleItalic)], const [(0, 5), (11, 16)], 'Ai đó');
    expect(r.text, 'Ai đó mới, Ai đó cũ.');
    expect(r.spans, const [StyleSpan(0, 5, styleBold), StyleSpan(10, 19, styleItalic)]);
    final longer = replaceRanges('ab cd ef', const [StyleSpan(6, 8, styleBold)], const [(0, 2)], 'xyzxyz');
    expect(longer.text, 'xyzxyz cd ef');
    expect(longer.spans, const [StyleSpan(10, 12, styleBold)]);
    final gone = replaceRanges('ab cd', const [StyleSpan(0, 2, styleBold)], const [(0, 2)], '');
    expect(gone.text, ' cd');
    expect(gone.spans, isEmpty);
  });

  testWidgets('Thay tất cả: đúng tiếng Việt có dấu, báo số chỗ, một lần Hoàn tác trả lại hết', (tester) async {
    final repo = await _pump(tester);
    await _enter(tester, 'người', 'bạn');
    await tester.tap(find.byKey(const Key('replace-all')));
    await _settle(tester);
    expect(_texts(repo), ['Tiếng Việt và 東京', 'bạn mới, bạn cũ.', 'Gọi bạn phụ trách']);
    expect(repo.doc.blocks[1].spans, const [StyleSpan(0, 3, styleBold), StyleSpan(8, 15, styleItalic)]);
    expect(repo.doc.blocks[2].done, isTrue);
    expect(find.text('Đã thay 3 chỗ'), findsOneWidget);
    await tester.tap(find.text('Hoàn tác'));
    await _settle(tester);
    expect(_texts(repo), _doc.blocks.map((b) => b.text).toList());
    expect(repo.doc.blocks[1].spans, _doc.blocks[1].spans);
    await _close(tester);
  });

  testWidgets('Thay một chỗ: chỉ chỗ đang chọn; tiếng Nhật', (tester) async {
    final repo = await _pump(tester);
    await _enter(tester, 'người', 'ai');
    await tester.tap(find.byKey(const Key('find-next')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('replace-one')));
    await _settle(tester);
    expect(_texts(repo)[1], 'Người mới, ai cũ.');
    expect(_texts(repo)[2], 'Gọi người phụ trách');
    await tester.enterText(find.byKey(const Key('find-field')), '東京');
    await tester.enterText(find.byKey(const Key('replace-field')), '大阪');
    await tester.pump();
    await tester.tap(find.byKey(const Key('replace-all')));
    await _settle(tester);
    expect(_texts(repo)[0], 'Tiếng Việt và 大阪');
    await _close(tester);
  });

  test('khớp đúng dấu khi thay: "ban" không đụng "bạn", "bàn"; vẫn bỏ qua hoa/thường và toàn/bán chiều', () {
    List<(int, int)> hits(String text, String q) => [for (final m in findInNote([FindBlock('b', text)], q, keepMarks: true)) (m.start, m.end)];
    expect(hits('Ban ngày bạn dọn bàn ở ban công', 'ban'), const [(0, 3), (23, 26)]);
    expect(hits('Ban ngày bạn dọn bàn', 'BẠN'), const [(9, 12)]);
    expect(hits('ánana', 'ana'), const [(2, 5)]);
    expect(hits('ＡＢＣ abc', 'abc'), const [(0, 3), (4, 7)]);
    expect(hits('ba\u0323', 'ba'), isEmpty, reason: 'dấu rời: thay "ba" sẽ để lại dấu mồ côi');
  });

  testWidgets('Thay tất cả chỉ đổi chữ đúng dấu và không dừng ở 500 chỗ', (tester) async {
    final repo = await _pump(tester);
    repo.doc = _doc.copyWith(blocks: [DocBlock(id: 'p', kind: DocBlockKind.paragraph, text: 'bạn ban ' * 600)]);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [currentRoleProvider.overrideWith(() => _Role(WorkspaceRole.editor)), noteDocumentsRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: NoteFindPage(noteId: 'x'))),
    ));
    await _settle(tester);
    await _enter(tester, 'ban', 'X');
    expect(find.text('Khi thay thế, chữ phải khớp đúng dấu.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('replace-all')));
    await _settle(tester);
    expect(_texts(repo).single, 'bạn X ' * 600);
    await _close(tester);
  });

  testWidgets('rời màn thì cất nút Hoàn tác (không để nút bấm không có tác dụng)', (tester) async {
    await _pump(tester);
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: NoteFindPage(noteId: 'x'))));
    await _settle(tester);
    await _enter(tester, 'người', 'bạn');
    await tester.tap(find.byKey(const Key('replace-all')));
    await _settle(tester);
    expect(find.text('Hoàn tác'), findsWidgets);
    nav.pop();
    await _settle(tester);
    await _settle(tester);
    expect(find.text('Hoàn tác'), findsNothing);
    await _close(tester);
  });

  testWidgets('người xem, người bình luận và ghi chú khóa: không có thay thế', (tester) async {
    for (final (role, locked) in [(WorkspaceRole.viewer, false), (WorkspaceRole.commenter, false), (WorkspaceRole.owner, true)]) {
      await _pump(tester, role: role, locked: locked);
      expect(find.byKey(const Key('replace-toggle')), findsNothing, reason: '$role khóa=$locked');
      await _close(tester);
    }
  });
}
