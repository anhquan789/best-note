import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart' show currentWorkspaceIdProvider;
import 'package:best_note/data/providers/workspace_guard_providers.dart' show lostWorkspaceIdsProvider;
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/wait_until.dart';
import '../support/test_fonts.dart';

/// Q287: đang soạn mà máy khác đưa ghi chú vào thùng rác (hay xóa hẳn) thì không được lặng lẽ ghi tiếp; báo rõ và cho cứu chữ.
final vi = lookupAppLocalizations(const Locale('vi'));
final now = DateTime.utc(2026, 12, 20, 9);

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

const args = EditorArgs(noteId: 'n1');

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadTestFonts);
  late AppDatabase db;
  late ProviderContainer c;

  Future<void> setup({WorkspaceRole role = WorkspaceRole.owner, bool trashed = false}) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    db = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
    addTearDown(db.close);
    await db.notes.insert(NoteRecord(
        doc: const NoteDocument(id: 'n1', title: 'Biên bản', folderId: '', revision: 1, blocks: [DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'cũ')]),
        updatedAt: now,
        authorId: 'u1',
        deletedAt: trashed ? now : null,
        deletedBy: trashed ? 'u2' : ''));
    c = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      useLocalDataProvider.overrideWithValue(true),
      currentRoleProvider.overrideWith(() => _Role(role)),
      currentUserIdProvider.overrideWithValue('u1'),
      appDatabaseProvider.overrideWithValue(db),
    ]);
    addTearDown(c.dispose);
  }

  void pulled() => c.read(localWriteTickProvider.notifier).bump();
  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 40));
  Future<EditorNotifier> open() async {
    c.listen(editorProvider(args), (_, _) {}, fireImmediately: true);
    await c.read(editorProvider(args).future);
    await settle();
    return c.read(editorProvider(args).notifier);
  }

  EditorState state() => c.read(editorProvider(args)).requireValue;
  Future<String> stored() async => (await db.notes.byId('n1'))!.doc.blocks.single.text;
  Future<void> remoteTrash() async {
    await db.notes.softDelete('n1', by: 'u2', at: now);
    pulled();
    await settle();
  }

  test('kho: không ghi vào ghi chú đang ở thùng rác', () async {
    await setup(trashed: true);
    final repo = c.read(noteDocumentsRepositoryProvider);
    final doc = await repo.load('n1');
    await expectLater(repo.save(doc.copyWith(title: 'lén')), throwsA(isA<DocumentException>()));
    expect((await db.notes.byId('n1'))!.doc.title, 'Biên bản');
  });

  test('bị đưa vào thùng rác khi đang gõ dở: biết ngay, giữ chữ, không ghi vào thùng rác; khôi phục thì lưu như thường', () async {
    await setup();
    final n = await open();
    n.setText('b1', 'đang gõ dở');
    await remoteTrash();
    expect(state().fate, NoteFate.trashed);
    await n.flush();
    expect(state().doc.blocks.single.text, 'đang gõ dở');
    expect(await stored(), 'cũ');
    expect(await n.close(), isFalse, reason: 'còn chữ chưa lưu thì không đóng lặng lẽ');

    await n.restore();
    await settle();
    expect(state().fate, NoteFate.active);
    expect((await db.notes.byId('n1'))!.isTrashed, isFalse);
    expect(await stored(), 'đang gõ dở');
    expect(state().save, isNot(SaveStatus.conflict));
  });

  test('khôi phục mà bản trong thùng rác đã được người khác sửa: không đè lặng lẽ, báo xung đột', () async {
    await setup();
    final n = await open();
    n.setText('b1', 'của tôi');
    final cur = (await db.notes.byId('n1'))!;
    await db.notes.upsert(cur.copyWith(doc: cur.doc.copyWith(revision: 5, blocks: [const DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'của máy kia')])));
    await remoteTrash();
    await n.restore();
    await settle();
    expect(state().save, SaveStatus.conflict);
    expect(await stored(), 'của máy kia');
    expect(state().doc.blocks.single.text, 'của tôi');
  });

  test('máy khác tự khôi phục: dải báo tự hết, chữ đang chờ được lưu', () async {
    await setup();
    final n = await open();
    await remoteTrash();
    n.setText('b1', 'thêm');
    await n.flush();
    await db.notes.restore('n1');
    pulled();
    await settleFor(const Duration(milliseconds: 100));
    await waitUntil(() => state().fate == NoteFate.active);
    await n.flush();
    expect(state().fate, NoteFate.active);
    expect(await stored(), 'thêm');
  });

  test('bị xóa hẳn: giữ chữ thành ghi chú mới', () async {
    await setup();
    final n = await open();
    n.setText('b1', 'cứu lấy');
    await db.notes.purge('n1');
    pulled();
    await settle();
    expect(state().fate, NoteFate.purged);
    final id = await n.keepAsNew();
    expect(id, isNot('n1'));
    final copy = (await db.notes.byId(id!))!;
    expect(copy.doc.title, 'Biên bản');
    expect(copy.doc.blocks.single.text, 'cứu lấy');
    expect(await db.notes.byId('n1'), isNull);
    expect(await n.close(), isTrue, reason: 'chữ đã được giữ ở ghi chú mới');
  });

  test('bị xóa hẳn vì đã mất quyền vào không gian: không tạo ghi chú mồ côi ở không gian đó', () async {
    await setup();
    final n = await open();
    n.setText('b1', 'cứu lấy');
    await db.notes.purge('n1');
    pulled();
    await settle();
    c.read(lostWorkspaceIdsProvider.notifier).add(c.read(currentWorkspaceIdProvider));
    await expectLater(n.keepAsNew(), throwsA(isA<DocumentException>()));
    expect(await db.notes.listActive(), isEmpty);
    expect(state().doc.blocks.single.text, 'cứu lấy', reason: 'chữ vẫn còn trên màn hình');
  });

  test('mở thẳng ghi chú đang ở thùng rác: báo ngay', () async {
    await setup(trashed: true);
    await open();
    expect(state().fate, NoteFate.trashed);
  });

  Future<void> showPage(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(theme: buildTheme(Brightness.light), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, locale: const Locale('vi'), home: const Scaffold(body: EditorPage(args: args))),
    ));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> closePage(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets('dải báo: người sửa được có Khôi phục và Đóng', (tester) async {
    await tester.runAsync(() => setup(trashed: true));
    await showPage(tester);
    expect(find.text(vi.edGoneTrashedClean), findsOneWidget);
    expect(find.text(vi.edGoneTrashed), findsNothing, reason: 'chưa gõ gì thì không nói là chữ chưa lưu');
    c.read(editorProvider(args).notifier).setText('b1', 'gõ thêm');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(vi.edGoneTrashed), findsOneWidget);
    expect(find.byKey(const Key('gone-restore')), findsOneWidget);
    expect(find.byKey(const Key('gone-close')), findsOneWidget);
    await closePage(tester);
  });

  testWidgets('dải báo: người chỉ xem không có Khôi phục', (tester) async {
    await tester.runAsync(() => setup(trashed: true, role: WorkspaceRole.viewer));
    await showPage(tester);
    expect(find.text(vi.edGoneTrashedView), findsOneWidget);
    expect(find.byKey(const Key('gone-restore')), findsNothing);
    expect(find.byKey(const Key('gone-close')), findsOneWidget);
    await closePage(tester);
  });
}
