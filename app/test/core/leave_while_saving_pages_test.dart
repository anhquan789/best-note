import 'dart:async';
import 'dart:typed_data';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/member_widgets.dart';
import 'package:best_note/data/comments/comments.dart';
import 'package:best_note/data/fake/fake_comments_repository.dart';
import 'package:best_note/data/fake/fake_members_repository.dart';
import 'package:best_note/data/fake/fake_note_actions_repository.dart';
import 'package:best_note/data/fake/fake_notes_repository.dart';
import 'package:best_note/data/fake/fake_trash_repository.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/comments_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/trash_providers.dart';
import 'package:best_note/data/repositories/comments_repository.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/features/comments/comment_new_page.dart';
import 'package:best_note/features/members/members_page.dart';
import 'package:best_note/features/notes/note_style_page.dart';
import 'package:best_note/features/notes/quick_note_page.dart';
import 'package:best_note/features/trash/trash_page.dart';
import 'package:best_note/data/import/note_import.dart';
import 'package:best_note/data/import/note_importer.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/import_providers.dart';
import 'package:best_note/features/settings/import_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// Q338 ở tầng màn hình: bấm ghi, rời trang khi kho chưa trả lời, rồi mới xong hoặc hỏng.
late Completer<void> _gate;
late bool _fail;
late int _writes;

Future<void> _slow(Object Function() error) async {
  await _gate.future;
  if (_fail) throw error();
  _writes++;
}

class _Docs implements NoteDocumentsRepository {
  static const doc = NoteDocument(id: 'n1', title: 'n', revision: 1, blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'chữ')]);
  @override
  Future<NoteDocument> load(String id) async => doc;
  @override
  Future<NoteDocument> create(NoteDocument d) async {
    await _slow(() => const DocumentException('hỏng'));
    return d;
  }

  @override
  Future<NoteDocument> save(NoteDocument d) async => d;
  final discarded = <String>[];
  @override
  Future<void> discard(String id) async => discarded.add(id);
}

class _Actions extends FakeNoteActionsRepository {
  _Actions(super.store);
  @override
  Future<void> setStyle(String id, {required int colorIndex, required String icon}) => _slow(() => StateError('hỏng'));
}

class _Trash extends FakeTrashRepository {
  @override
  Future<void> restore(String id) => _slow(() => StateError('hỏng'));
}

class _Members extends FakeMembersRepository {
  @override
  Future<void> setRole(String id, {required WorkspaceRole expected, required WorkspaceRole to}) => _slow(() => StateError('hỏng'));
}

class _Comments extends FakeCommentsRepository {
  @override
  Future<void> save(CommentThread thread) => _slow(() => const CommentException(CommentError.invalid));
}

class _Importer implements NoteImporter {
  bool? cancelled;
  @override
  Future<int> newFolderCount(ImportPreview preview) async => 0;
  @override
  Future<ImportResult> run(ImportPreview preview, {Set<String> members = const {}, void Function(int done, int total)? onProgress, bool Function()? isCancelled}) async {
    await _gate.future;
    cancelled = isCancelled?.call();
    if (cancelled ?? false) throw const ImportCancelled();
    return const ImportResult(noteIds: ['a'], createdTagIds: []);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

final l = lookupAppLocalizations(const Locale('vi'));

Future<void> wait(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

/// Mở [page] đè lên trang nhà.
Future<GoRouter> open(WidgetTester tester, Widget page, List<Override> overrides) async {
  _gate = Completer<void>(); // tạo trong vùng giờ giả của test
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(initialLocation: '/home', routes: [
    GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('HOME'))),
    GoRoute(path: '/page', builder: (_, _) => Scaffold(body: page)),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    overrides: [currentRoleProvider.overrideWith(_Owner.new), ...overrides],
    child: MaterialApp.router(theme: buildTheme(Brightness.light), routerConfig: router),
  ));
  router.push('/page');
  await wait(tester);
  return router;
}

/// Bấm [button] (kho đang bận), rời trang, rồi mới cho kho trả lời.
Future<void> tapAndLeave(WidgetTester tester, GoRouter router, Finder button) async {
  await tester.ensureVisible(button);
  await tester.pump();
  await tester.tap(button);
  await tester.pump();
  router.go('/home');
  await wait(tester);
  expect(find.text('HOME'), findsOneWidget);
  _gate.complete();
  await wait(tester);
  expect(tester.takeException(), isNull);
}

void main() {
  setUpAll(loadTestFonts);
  setUp(() {
    _fail = false;
    _writes = 0;
  });

  Future<(GoRouter, SharedPreferences)> quick(WidgetTester tester, {_Docs? docs}) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final router = await open(tester, const QuickNotePage(), [noteDocumentsRepositoryProvider.overrideWithValue(docs ?? _Docs()), sharedPreferencesProvider.overrideWithValue(prefs)]);
    await tester.enterText(find.byKey(const Key('quick-text')), 'mua sữa');
    await wait(tester);
    return (router, prefs);
  }

  testWidgets('tạo (ghi nhanh): xong sau khi rời trang thì bản nháp được xóa, không lưu trùng lần sau', (tester) async {
    final (router, prefs) = await quick(tester);
    await tapAndLeave(tester, router, find.byKey(const Key('quick-save')));
    expect(_writes, 1);
    expect(prefs.getKeys(), isEmpty);
  });

  testWidgets('tạo (ghi nhanh): rời trang rồi gõ nháp mới, lần lưu cũ xong muộn không xóa nháp mới', (tester) async {
    final (router, prefs) = await quick(tester);
    await tester.tap(find.byKey(const Key('quick-save')));
    await tester.pump();
    router.go('/home');
    await wait(tester);
    await prefs.setString('quick.draft', 'việc khác vừa gõ');
    _gate.complete();
    await wait(tester);
    expect(prefs.getString('quick.draft'), 'việc khác vừa gõ');
  });

  testWidgets('tạo (ghi nhanh): lưu xong, rời trang rồi bấm Hoàn tác: ghi chú được bỏ, chữ quay lại nháp', (tester) async {
    final docs = _Docs();
    final (router, prefs) = await quick(tester, docs: docs);
    _gate.complete();
    await tester.tap(find.byKey(const Key('quick-save')));
    await wait(tester);
    router.go('/home');
    await wait(tester);
    await tester.tap(find.text(l.noteActUndo).last);
    await wait(tester);
    expect(docs.discarded, hasLength(1));
    expect(prefs.getString('quick.draft'), 'mua sữa');
  });

  testWidgets('tạo (ghi nhanh): hỏng sau khi rời trang thì báo ở trang đang mở, bản nháp còn nguyên', (tester) async {
    final (router, prefs) = await quick(tester);
    _fail = true;
    await tapAndLeave(tester, router, find.byKey(const Key('quick-save')));
    expect(find.text(l.quickSaveFailed), findsOneWidget);
    expect(prefs.getKeys(), isNotEmpty);
  });

  Future<GoRouter> style(WidgetTester tester) async {
    final store = FakeNotesStore();
    final router = await open(tester, const NoteStylePage(noteId: 'n1'), [fakeNotesStoreProvider.overrideWithValue(store), noteActionsRepositoryProvider.overrideWithValue(_Actions(store))]);
    await tester.tap(find.byKey(const Key('st-i-globe')));
    await tester.pump();
    return router;
  }

  for (final fail in [false, true]) {
    testWidgets('sửa (kiểu ghi chú): ${fail ? 'hỏng' : 'xong'} sau khi rời trang thì báo đúng kết quả', (tester) async {
      final router = await style(tester);
      _fail = fail;
      await tapAndLeave(tester, router, find.byKey(const Key('st-apply')));
      expect(find.text(fail ? l.noteStyleFailed : l.noteStyleApplied), findsOneWidget);
    });

    testWidgets('xóa/khôi phục (thùng rác): ${fail ? 'hỏng thì báo' : 'xong thì im lặng'} sau khi rời trang', (tester) async {
      final router = await open(tester, const TrashPage(), [trashRepositoryProvider.overrideWithValue(_Trash())]);
      _fail = fail;
      await tapAndLeave(tester, router, find.text(l.trashRestoreAll));
      expect(find.byType(SnackBar), fail ? findsOneWidget : findsNothing);
    });
  }

  testWidgets('đổi quyền (thành viên): hỏng sau khi rời trang thì báo ở trang đang mở', (tester) async {
    final router = await open(tester, const MembersPage(), [membersRepositoryProvider.overrideWithValue(_Members())]);
    final row = find.descendant(of: find.byWidgetPredicate((w) => w is MemberRow && w.member.id == 'u4'), matching: find.byType(RoleChip));
    await tester.ensureVisible(row);
    await tester.tap(row);
    await wait(tester);
    await tester.tap(find.byKey(const Key('role-viewer')));
    await tester.pump();
    _fail = true;
    await tapAndLeave(tester, router, find.text(l.membersPageSaveRole));
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('bình luận: hỏng sau khi rời trang thì báo ở trang đang mở', (tester) async {
    final router = await open(tester, const CommentNewPage(noteId: 'n1', blockId: 'a'), [noteDocumentsRepositoryProvider.overrideWithValue(_Docs()), commentsRepositoryProvider.overrideWithValue(_Comments())]);
    await tester.enterText(find.byKey(const Key('cmt-new-field')), 'hay');
    await tester.pump();
    _fail = true;
    await tapAndLeave(tester, router, find.byKey(const Key('cmt-send')));
    expect(find.text(l.commentsInvalid), findsOneWidget);
  });
  testWidgets('nhập: rời trang thì lượt nhập tự dừng (chủ ý), không lỗi ngầm', (tester) async {
    final importer = _Importer();
    final router = await open(tester, const ImportPage(), [
      useLocalDataProvider.overrideWithValue(true),
      noteImporterProvider.overrideWithValue(importer),
      importPickerProvider.overrideWithValue(() async => (name: 'a.md', bytes: Uint8List.fromList('# A\n\nb\n'.codeUnits))),
    ]);
    await tester.tap(find.byKey(const Key('import-pick')));
    await wait(tester);
    await tapAndLeave(tester, router, find.byKey(const Key('import-confirm')));
    expect(importer.cancelled, isTrue);
  });

}
