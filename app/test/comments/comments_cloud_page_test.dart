import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/comments/cloud_comments_repository.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/data/providers/comments_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/features/comments/comments_list_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

class _Docs implements NoteDocumentsRepository {
  NoteDocument doc = const NoteDocument(id: 'n1', title: 'Họp ngân sách', revision: 1, blocks: [
    DocBlock(id: 'a', kind: DocBlockKind.heading, text: 'Mục tiêu quý 4'),
    DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'Chốt ngân sách marketing 120 triệu'),
    DocBlock(id: 'c', kind: DocBlockKind.paragraph, text: '予算を決める'),
  ]);
  @override
  Future<NoteDocument> load(String id) async => doc;
  @override
  Future<NoteDocument> create(NoteDocument d) async => d;
  @override
  Future<NoteDocument> save(NoteDocument d) async => d;
  @override
  Future<void> discard(String id) async {}
}

class _Down extends InMemoryDocStore {
  @override
  Future<List<DocSnap>> list(String collectionPath, {required int limit}) => Future.error(const DocUnavailable());

  @override
  Stream<List<DocSnap>> watch(String collectionPath, {required int limit}) => const Stream.empty();
}

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

final vi = lookupAppLocalizations(const Locale('vi'));

/// Bình luận mẫu viết lúc 08:00 giờ Việt Nam cùng ngày: ghim đồng hồ để ảnh không đổi khi qua ngày ("08:00" thành "Hôm qua").
final _now = DateTime.utc(2026, 12, 25, 2);

Future<void> pump(WidgetTester tester, {required CloudCommentsRepository? repo, bool dark = false, Widget? page}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [commentsRepositoryProvider.overrideWithValue(repo), noteDocumentsRepositoryProvider.overrideWithValue(_Docs()), currentRoleProvider.overrideWith(_Owner.new), clockProvider.overrideWithValue(() => _now)],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const CommentsListPage(noteId: 'n1'),
    ),
  ));
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 1)); // danh sách thành viên giả trả lời sau 300 ms
  await tester.pumpAndSettle();
}

CloudCommentsRepository cloud(DocStore store, String uid) {
  final db = AppDatabase(NativeDatabase.memory(), workspaceId: 'w1');
  addTearDown(db.close);
  var ops = 0;
  return CloudCommentsRepository(store: store, wid: 'w1', uid: uid, db: db, outbox: OutboxRecorder(db, now: () => DateTime.utc(2026, 12, 25), newOpId: () => 'op${ops++}'));
}

Future<void> put(InMemoryDocStore store, String id, String thread, String by, String block, String quote, String body, int minute) =>
    store.commit([DocWrite.set('workspaces/w1/notes/n1/comments/$id', {'threadId': thread, 'blockId': block, 'quote': quote, 'by': by, 'body': body, 'at': DateTime.utc(2026, 12, 25, 1, minute)}, merge: false)]);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadTestFonts);

  testWidgets('mở lại danh sách thì tải lại: thấy lời người khác viết sau đó', (tester) async {
    final store = InMemoryDocStore();
    await put(store, 't1', 't1', 'u2', 'b', 'Chốt ngân sách marketing 120 triệu', 'Số này đã duyệt chưa?', 0);
    final repo = cloud(store, 'u1');
    final container = ProviderContainer(overrides: [commentsRepositoryProvider.overrideWithValue(repo), noteDocumentsRepositoryProvider.overrideWithValue(_Docs())]);
    addTearDown(container.dispose);
    container.listen(commentThreadsProvider('n1'), (_, _) {}); // trình soạn đang giữ danh sách (chip số bình luận)
    await container.read(commentThreadsProvider('n1').future);
    await put(store, 't2', 't2', 'u4', 'a', 'Mục tiêu quý 4', 'Thêm mục tuyển dụng nhé', 5);
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(theme: buildTheme(Brightness.light), locale: const Locale('vi'), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: const CommentsListPage(noteId: 'n1')),
    ));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1)); // danh sách thành viên giả trả lời sau 300 ms
    await tester.pumpAndSettle();
    expect(find.text('Thêm mục tuyển dụng nhé'), findsOneWidget);
    expect(find.text('Số này đã duyệt chưa?'), findsOneWidget);
  });

  testWidgets('không gian cá nhân (chưa có cổng): nói rõ chỉ có ở không gian chung', (tester) async {
    await pump(tester, repo: null);
    expect(find.byKey(const Key('cmt-unavailable')), findsOneWidget);
    expect(find.text(vi.commentsUnavailableText), findsOneWidget);
    expect(vi.commentsUnavailableText, contains('không gian chung'));
  });

  for (final dark in [false, true]) {
    testWidgets('ảnh: mở lại lúc mất mạng vẫn đọc được bản đã lưu (${dark ? 'tối' : 'sáng'})', (tester) async {
      final store = _Down();
      final db = AppDatabase(NativeDatabase.memory(), workspaceId: 'w1');
      addTearDown(db.close);
      await db.comments.put('n1', 't1', {'threadId': 't1', 'blockId': 'b', 'quote': 'Chốt ngân sách marketing 120 triệu', 'by': 'u2', 'body': 'Đã lưu từ lần mở trước', 'at': DateTime.utc(2026, 12, 25, 1)});
      final repo = CloudCommentsRepository(store: store, wid: 'w1', uid: 'u1', db: db, outbox: OutboxRecorder(db, now: () => DateTime.utc(2026, 12, 25), newOpId: () => 'op'));
      await pump(tester, repo: repo, dark: dark);
      expect(find.text('Đã lưu từ lần mở trước'), findsOneWidget);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/cmt_offline_${dark ? 'dark' : 'light'}.png'));
    });
  }

  for (final dark in [false, true]) {
    testWidgets('ảnh: bình luận ở không gian chung (${dark ? 'tối' : 'sáng'})', (tester) async {
      final store = InMemoryDocStore();
      await put(store, 't1', 't1', 'u2', 'b', 'Chốt ngân sách marketing 120 triệu', 'Số này đã duyệt chưa?', 0);
      await put(store, 'r1', 't1', 'u4', 'b', '', 'Duyệt rồi, chờ ký.', 3);
      await put(store, 't2', 't2', 'u4', 'a', 'Mục tiêu quý 4', 'Thêm mục tuyển dụng nhé', 5);
      await put(store, 't3', 't3', 'u2', 'da-xoa', 'Đoạn đã bỏ', 'Đoạn này còn cần không?', 7);
      await pump(tester, repo: cloud(store, 'u1'), dark: dark);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/cmt_shared_${dark ? 'dark' : 'light'}.png'));
    });
  }

  testWidgets('mất quyền khi màn đang mở: khối "không có quyền", không còn chữ bình luận cũ', (tester) async {
    final store = InMemoryDocStore();
    await store.commit([DocWrite.set('workspaces/w1/notes/n1/comments/t1', {'threadId': 't1', 'blockId': 'b', 'quote': 'Chốt', 'by': 'u2', 'body': 'Lời riêng của nhóm', 'at': DateTime.utc(2026, 12, 24)}, merge: false)]);
    await pump(tester, repo: cloud(store, 'u1'));
    expect(find.text('Lời riêng của nhóm'), findsOneWidget);
    store.revoke();
    await tester.pumpAndSettle();
    expect(find.text(vi.commentsNoAccessTitle), findsOneWidget);
    expect(find.text('Lời riêng của nhóm'), findsNothing);
    expect(find.byKey(const Key('cmt-error')), findsNothing);
  });

  for (final dark in [false, true]) {
    testWidgets('ảnh: mất quyền ${dark ? 'tối' : 'sáng'}', (tester) async {
      useTolerantGoldenComparator();
      final store = InMemoryDocStore();
      await pump(tester, repo: cloud(store, 'u1'), dark: dark);
      store.revoke();
      await tester.pumpAndSettle();
      expect(find.text(vi.commentsNoAccessTitle), findsOneWidget);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/comments_no_access_${dark ? 'dark' : 'light'}.png'));
    });
  }
}
