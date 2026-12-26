import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/utils/inline_spans.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/drift/drift_templates_repository.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/note_lock_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/providers/templates_providers.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/data/repositories/templates_repository.dart';
import 'package:best_note/data/security/note_lock.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:best_note/core/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q270: lưu ghi chú đang mở thành mẫu.
class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

const _doc = NoteDocument(id: 'x', title: 'Họp tuần', revision: 1, blocks: [
  DocBlock(id: 'h', kind: DocBlockKind.subheading, text: 'Mục tiêu'),
  DocBlock(id: 'p', kind: DocBlockKind.paragraph, text: 'Chữ đậm', spans: [StyleSpan(0, 3, styleBold)], highlight: 2),
  DocBlock(id: 'm', kind: DocBlockKind.mono, text: 'x = 1'),
  DocBlock(id: 't', kind: DocBlockKind.task, text: 'Gửi biên bản', done: true),
  DocBlock(id: 'b', kind: DocBlockKind.table, cells: [['Ai', 'Việc'], ['Lan', 'Ghi']], headerRow: true),
]);

class _Docs implements NoteDocumentsRepository {
  @override
  Future<NoteDocument> load(String id) async => _doc;
  @override
  Future<NoteDocument> create(NoteDocument d) async => d;
  @override
  Future<NoteDocument> save(NoteDocument d) async => d;
  @override
  Future<void> discard(String id) async {}
}

class _Templates implements TemplatesRepository {
  final items = <NoteTemplate>[];
  var failLoad = false;
  @override
  Future<List<NoteTemplate>> load() async => failLoad ? throw StateError('hỏng') : [...items];
  @override
  Future<NoteTemplate> create(String name, List<TemplateBlock> blocks) async {
    final t = NoteTemplate(id: 'n${items.length}', name: name, description: '', icon: 'star', colorIndex: 0, blocks: blocks, custom: true);
    items.add(t);
    return t;
  }

  @override
  Future<void> rename(String id, String name) async {}
  @override
  Future<void> delete(String id) async {}
  @override
  Future<void> restore(NoteTemplate template, {required int index}) async {}
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<_Templates> _pump(WidgetTester tester, {WorkspaceRole role = WorkspaceRole.editor}) async {
  await tester.binding.setSurfaceSize(const Size(402, 1200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final repo = _Templates();
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      currentRoleProvider.overrideWith(() => _Role(role)),
      noteDocumentsRepositoryProvider.overrideWithValue(_Docs()),
      templatesRepositoryProvider.overrideWithValue(repo),
      noteRejectedProvider('x').overrideWith((ref) async => null),
    ],
    child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: EditorPage(args: EditorArgs(noteId: 'x')))),
  ));
  await _settle(tester);
  return repo;
}

Future<void> _openMore(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('chip-more')));
  await _settle(tester);
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 6));
}

void _expectSameAsNote(List<DocBlock> got) {
  expect([for (final b in got) b.kind], [for (final b in _doc.blocks) b.kind]);
  expect(got[1].spans, _doc.blocks[1].spans);
  expect(got[1].highlight, 2);
  expect(got[3].done, isFalse, reason: 'mẫu không mang trạng thái đã xong');
  expect(got[4].cells, _doc.blocks[4].cells);
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('mẫu giữ khối và định dạng qua lưu cục bộ và qua payload đồng bộ; mẫu cũ vẫn đọc được', () async {
    final db = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
    addTearDown(db.close);
    final repo = DriftTemplatesRepository(db);
    await repo.create('Mẫu', templateBlocksOf(_doc));
    final loaded = (await repo.load()).single;
    expect(loaded.blocks.first.kind, TemplateBlockKind.title);
    expect(loaded.blocks.first.text, 'Họp tuần');
    _expectSameAsNote([for (final b in loaded.blocks.skip(1)) b.toDocBlock('n')]);
    final wire = templatePayload(loaded)['blocks']! as List;
    final back = [for (final b in wire.cast<Map<String, Object?>>()) TemplateBlock.fromWire(b)];
    _expectSameAsNote([for (final b in back.skip(1)) b.toDocBlock('n')]);
    // Bản app cũ chỉ đọc kind + text: kind luôn là một trong bốn loại cũ.
    expect({for (final b in wire.cast<Map<String, Object?>>()) b['kind']}.difference({'title', 'heading', 'paragraph', 'task'}), isEmpty);
    final old = TemplateBlock.fromWire({'kind': 'paragraph', 'text': 'cũ'}).toDocBlock('o');
    expect((old.kind, old.text, old.spans.isEmpty), (DocBlockKind.paragraph, 'cũ', true));
  });

  test('ô bảng hỏng hoặc lệch cột từ máy chủ: không làm vỡ bảng, chữ không mất', () {
    DocBlock read(Object? cells) => TemplateBlock.fromWire({'kind': 'paragraph', 'text': 'Ai\tViệc', 'style': 'table', 'cells': cells}).toDocBlock('n');
    expect(read('[["a","b"],["c"]]').cells, [['a', 'b'], ['c', '']]);
    for (final bad in <Object?>['{', '[]', '[[]]', 7, null]) {
      final b = read(bad);
      expect((b.kind, b.text), (DocBlockKind.paragraph, 'Ai\tViệc'), reason: '$bad');
    }
  });

  testWidgets('Người chỉnh sửa: menu Thêm có "Lưu thành mẫu", nói rõ phần bị bỏ, lưu được', (tester) async {
    final repo = await _pump(tester);
    await _openMore(tester);
    await tester.tap(find.byKey(const Key('chip-savetpl')));
    await _settle(tester);
    expect(find.text('Không kèm tệp đính kèm, bình luận và người được giao.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('tpl-name')), 'Họp hằng tuần');
    await tester.tap(find.byKey(const Key('tpl-save')));
    await _settle(tester);
    expect(repo.items.single.name, 'Họp hằng tuần');
    _expectSameAsNote([for (final b in repo.items.single.blocks.skip(1)) b.toDocBlock('n')]);
    expect(find.text('Đã lưu thành mẫu'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('không tải được danh sách mẫu: báo lỗi và bấm lại được, không kẹt', (tester) async {
    final repo = await _pump(tester);
    repo.failLoad = true;
    await _openMore(tester);
    await tester.tap(find.byKey(const Key('chip-savetpl')));
    await _settle(tester);
    await tester.tap(find.byKey(const Key('tpl-save')));
    await _settle(tester);
    expect(repo.items, isEmpty);
    expect(find.byKey(const Key('tpl-error')), findsOneWidget);
    expect(tester.widget<PillButton>(find.byKey(const Key('tpl-save'))).onTap, isNotNull);
    await _close(tester);
  });

  testWidgets('tên trống thì báo lỗi, chưa lưu', (tester) async {
    final repo = await _pump(tester);
    await _openMore(tester);
    await tester.tap(find.byKey(const Key('chip-savetpl')));
    await _settle(tester);
    await tester.enterText(find.byKey(const Key('tpl-name')), '  ');
    await tester.tap(find.byKey(const Key('tpl-save')));
    await _settle(tester);
    expect(repo.items, isEmpty);
    expect(find.byKey(const Key('tpl-error')), findsOneWidget);
    await _close(tester);
  });

  testWidgets('người xem, người bình luận và ghi chú khóa: không có mục này', (tester) async {
    for (final role in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
      await _pump(tester, role: role);
      await _openMore(tester);
      expect(find.byKey(const Key('chip-savetpl')), findsNothing, reason: '$role');
      await _close(tester);
    }
    await _pump(tester);
    ProviderScope.containerOf(tester.element(find.byType(EditorPage))).read(noteLockSettingsProvider.notifier).set('x', const NoteLockSettings(enabled: true));
    await _settle(tester);
    await _openMore(tester);
    expect(find.byKey(const Key('chip-savetpl')), findsNothing);
    await _close(tester);
  });
}
