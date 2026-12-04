import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/features/editor/editor_page.dart';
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

class _Repo implements NoteDocumentsRepository {
  _Repo(this.doc);
  final NoteDocument doc;
  @override
  Future<NoteDocument> load(String id) async => doc;
  @override
  Future<NoteDocument> create(NoteDocument d) async => d;
  @override
  Future<NoteDocument> save(NoteDocument d) async => d.copyWith(revision: d.revision + 1);
  @override
  Future<void> discard(String id) async {}
}

DocBlock h(String id, String t) => DocBlock(id: id, kind: DocBlockKind.heading, text: t);
DocBlock p(String id, String t) => DocBlock(id: id, kind: DocBlockKind.paragraph, text: t);

String long(int n) => List.filled(n, 'chữ').join(' ');

/// Ghi chú dài có bốn tiêu đề, mỗi mục một đoạn dài để tiêu đề cuối nằm ngoài màn hình.
final longDoc = NoteDocument(id: 'n1', title: 'Quy trình onboarding', revision: 1, blocks: [
  h('h1', 'Ngày 1: tài khoản'),
  p('p1', long(150)),
  h('h2', 'Ngày 2: giới thiệu team'),
  p('p2', long(150)),
  h('h3', 'Tuần 1: dự án đầu tiên'),
  p('p3', long(150)),
  h('h4', 'Tuần 2: đánh giá'),
  p('p4', long(150)),
]);

late GoRouter router;

/// SCR-NOTE-OUTLINE: số từ, thời gian đọc, mục lục (từ 3 tiêu đề) nhảy tới mục, mọi vai trò.
Future<void> pump(WidgetTester tester, NoteDocument doc, {WorkspaceRole role = WorkspaceRole.owner, double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  router = GoRouter(initialLocation: '/home', routes: [
    GoRoute(path: '/home', builder: (_, _) => const SizedBox()),
    GoRoute(path: '/page', builder: (_, _) => const Scaffold(body: EditorPage(args: EditorArgs(noteId: 'n1')))),
    GoRoute(path: '/notes', builder: (_, _) => const Text('LIST')),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      noteDocumentsRepositoryProvider.overrideWithValue(_Repo(doc)),
      currentRoleProvider.overrideWith(() => _Role(role)),
      noteRejectedProvider('n1').overrideWith((ref) async => null),
    ],
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      routerConfig: router,
      builder: (context, w) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
    ),
  ));
  router.go('/page');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

Future<void> openOutline(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Mục lục'));
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('hiện số từ và thời gian đọc của ghi chú (tiếng Việt, 200 từ/phút)', (tester) async {
    await pump(tester, longDoc);
    // Tiêu đề 3 từ + bốn tiêu đề mục (4 + 5 + 6 + 4) + bốn đoạn 150 chữ = 625 từ → 625/200 làm tròn lên 4 phút.
    expect(find.text('625 từ'), findsOneWidget);
    expect(find.text('~4 phút đọc'), findsOneWidget);
    expect(find.byKey(const Key('ol-words')), findsOneWidget);
    expect(find.byKey(const Key('ol-read')), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('tiếng Nhật: đếm từng ký tự', (tester) async {
    await pump(tester, NoteDocument(id: 'n1', title: '顧客インタビュー', revision: 1, blocks: [p('a', '田中さん')]));
    expect(find.text('12 từ'), findsOneWidget);
    expect(find.text('~1 phút đọc'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('ghi chú trống: 0 từ và không có thời gian đọc', (tester) async {
    await pump(tester, NoteDocument(id: 'n1', title: '', revision: 1, blocks: [p('a', '')]));
    expect(find.text('0 từ'), findsOneWidget);
    expect(find.byKey(const Key('ol-read')), findsNothing);
    await unmount(tester);
  });

  testWidgets('ghi chú ngắn (dưới 3 tiêu đề): không có nút Mục lục nhưng vẫn có số từ', (tester) async {
    final h0 = tester.ensureSemantics();
    await pump(tester, NoteDocument(id: 'n1', title: 'Ngắn', revision: 1, blocks: [h('a', 'Một'), p('b', 'nội dung'), h('c', 'Hai')]));
    expect(find.bySemanticsLabel('Mục lục'), findsNothing);
    expect(find.byKey(const Key('ol-words')), findsOneWidget);
    h0.dispose();
    await unmount(tester);
  });

  testWidgets('từ 3 tiêu đề: có nút Mục lục; mở ra liệt kê đúng các tiêu đề theo thứ tự', (tester) async {
    final h0 = tester.ensureSemantics();
    await pump(tester, longDoc);
    await openOutline(tester);
    expect(find.text('Mục lục'), findsWidgets);
    for (final id in ['h1', 'h2', 'h3', 'h4']) {
      expect(find.byKey(Key('ol-item-$id')), findsOneWidget, reason: id);
    }
    final y = [for (final id in ['h1', 'h2', 'h3', 'h4']) tester.getTopLeft(find.byKey(Key('ol-item-$id'))).dy];
    expect(y, [...y]..sort());
    h0.dispose();
    await unmount(tester);
  });

  testWidgets('chạm một mục: đóng bảng và cuộn tới tiêu đề đó (nằm trong màn hình)', (tester) async {
    final h0 = tester.ensureSemantics();
    await pump(tester, longDoc);
    expect(find.text('Tuần 2: đánh giá'), findsNothing, reason: 'tiêu đề cuối chưa được dựng/nhìn thấy ban đầu');
    await openOutline(tester);
    await tester.tap(find.byKey(const Key('ol-item-h4')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.byKey(const Key('ol-item-h4')), findsNothing, reason: 'bảng đã đóng');
    final f = find.widgetWithText(TextField, 'Tuần 2: đánh giá');
    expect(f, findsOneWidget);
    final top = tester.getTopLeft(f).dy;
    expect(top, inInclusiveRange(0, 874));
    h0.dispose();
    await unmount(tester);
  });

  for (final r in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
    testWidgets('${r.name}: vẫn dùng được mục lục để đọc ghi chú dài', (tester) async {
      final h0 = tester.ensureSemantics();
      await pump(tester, longDoc, role: r);
      expect(find.bySemanticsLabel('Mục lục'), findsOneWidget);
      await openOutline(tester);
      expect(find.byKey(const Key('ol-item-h3')), findsOneWidget);
      h0.dispose();
      await unmount(tester);
    });
  }

  testWidgets('ở 200% không tràn (ghi chú dài và mục lục đang mở)', (tester) async {
    final h0 = tester.ensureSemantics();
    await pump(tester, longDoc, scale: 2);
    expect(tester.takeException(), isNull);
    await openOutline(tester);
    expect(tester.takeException(), isNull);
    h0.dispose();
    await unmount(tester);
  });
}
