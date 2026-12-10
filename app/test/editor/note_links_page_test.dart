import 'package:best_note/core/utils/note_time.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/editor_providers.dart' show noteDocumentsRepositoryProvider;
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/data/repositories/notes_repository.dart';
import 'package:best_note/features/editor/note_links_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

NoteItem item(String id) => NoteItem(id: id, title: id, preview: '', time: NoteTime.none, pinned: false, folderId: '', tagIds: const [], by: const NoteUser('A', 'A', 0), collab: 0, colorIndex: 0);

class _Notes implements NotesRepository {
  @override
  Future<NotesSnapshot> loadNotes() async => NotesSnapshot(notes: [item('n1'), item('n2'), item('n3')]);
}

class FakeLinkDocs implements NoteDocumentsRepository {
  final docs = <String, NoteDocument>{
    'n1': const NoteDocument(id: 'n1', title: 'Họp kế hoạch', revision: 1, blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'Xem [[Retro sprint]] và [[Bản đã xóa]]')]),
    'n2': const NoteDocument(id: 'n2', title: 'Retro sprint', revision: 1, blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'Cần chốt lại trong [[Họp kế hoạch]] trước thứ 6')]),
    'n3': const NoteDocument(id: 'n3', title: 'Onboarding', revision: 1, blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'chưa nhắc ai')]),
  };
  final saved = <NoteDocument>[];
  @override
  Future<NoteDocument> load(String id) async => docs[id] ?? (throw const DocumentException('không có'));
  @override
  Future<NoteDocument> create(NoteDocument d) async => d;
  @override
  Future<NoteDocument> save(NoteDocument d) async {
    final out = d.copyWith(revision: d.revision + 1);
    saved.add(out);
    docs[d.id] = out;
    return out;
  }

  @override
  Future<void> discard(String id) async {}
}

late FakeLinkDocs docs;
late GoRouter router;

Future<void> pump(WidgetTester tester, {String id = 'n1', WorkspaceRole role = WorkspaceRole.owner, double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  docs = FakeLinkDocs();
  router = GoRouter(initialLocation: '/home', routes: [
    GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('HOME'))),
    GoRoute(path: '/links', builder: (_, _) => NoteLinksPage(noteId: id)),
    GoRoute(path: '/notes/edit/:id', builder: (_, s) => Scaffold(body: Text('NOTE ${s.pathParameters['id']}'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      notesRepositoryProvider.overrideWithValue(_Notes()),
      noteDocumentsRepositoryProvider.overrideWithValue(docs),
      currentRoleProvider.overrideWith(() => _Role(role)),
    ],
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      routerConfig: router,
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: c!),
    ),
  ));
  router.push('/links');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

Future<void> tapKey(WidgetTester tester, String k) async {
  final f = find.byKey(Key(k));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

/// SCR-NOTE-BACKLINK: liên kết giữa ghi chú và "Được nhắc ở".
void main() {
  setUpAll(loadTestFonts);

  testWidgets('hiện liên kết trong ghi chú (còn và không còn) và mục Được nhắc ở kèm đoạn trích', (tester) async {
    await pump(tester);
    expect(find.byKey(const Key('lk-out-n2')), findsOneWidget);
    expect(find.byKey(const Key('lk-gone-1')), findsOneWidget, reason: 'liên kết tới ghi chú đã xóa');
    expect(find.text('Ghi chú không còn (đã xóa hoặc đổi tên)'), findsOneWidget);
    expect(find.text('Được nhắc ở 1'), findsOneWidget);
    expect(find.byKey(const Key('lk-back-n2')), findsOneWidget);
    expect(find.textContaining('[[Họp kế hoạch]]', findRichText: true), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('liên kết còn mở được ghi chú đích; liên kết không còn thì không mở', (tester) async {
    await pump(tester);
    await tapKey(tester, 'lk-gone-1');
    expect(find.textContaining('NOTE'), findsNothing);
    await tapKey(tester, 'lk-out-n2');
    expect(find.text('NOTE n2'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('chạm ghi chú nhắc tới: mở ghi chú đó', (tester) async {
    await pump(tester);
    await tapKey(tester, 'lk-back-n2');
    expect(find.text('NOTE n2'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('ghi chú chưa ai nhắc và không liên kết ai: hai mục rỗng đều có lời giải thích', (tester) async {
    await pump(tester, id: 'n3');
    expect(find.byKey(const Key('lk-out-empty')), findsOneWidget);
    expect(find.byKey(const Key('lk-back-empty')), findsOneWidget);
    expect(find.text('Được nhắc ở 0'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('thêm liên kết: chọn ghi chú thì chèn [[Tiêu đề]] vào cuối ghi chú và báo đã thêm', (tester) async {
    await pump(tester, id: 'n3');
    await tapKey(tester, 'lk-add');
    expect(find.byKey(const Key('lk-pick-n3')), findsNothing, reason: 'không tự liên kết tới chính nó');
    await tapKey(tester, 'lk-pick-n1');
    expect(find.text('Đã thêm liên kết vào cuối ghi chú'), findsOneWidget);
    expect(docs.saved.last.blocks.last.text, 'chưa nhắc ai [[Họp kế hoạch]]', reason: 'đã lưu ngay vào kho, không chờ đóng màn');
    await unmount(tester);
  });

  testWidgets('người xem: đọc được nhưng không có nút thêm liên kết, có giải thích', (tester) async {
    await pump(tester, role: WorkspaceRole.viewer);
    expect(find.byKey(const Key('lk-add')), findsNothing);
    expect(find.text('Bạn chỉ có quyền xem hoặc bình luận nên không thêm được liên kết.'), findsOneWidget);
    expect(find.byKey(const Key('lk-back-n2')), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('chữ lớn 200% không tràn; liên kết không còn và ghi chú nhắc tới có tên cho trình đọc màn hình', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester, scale: 2);
    expect(find.bySemanticsLabel(RegExp('^Liên kết tới Bản đã xóa: ghi chú không còn')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Được nhắc ở Retro sprint')), findsOneWidget);
    expect(find.bySemanticsLabel('Mở ghi chú Retro sprint'), findsOneWidget);
    expect(tester.takeException(), isNull);
    h.dispose();
    await unmount(tester);
  });
}
