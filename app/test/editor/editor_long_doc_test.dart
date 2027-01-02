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

import '../support/perf_stats.dart';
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

late GoRouter router;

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

/// Ngân sách dựng ghi chú 5000 khối (đồng hồ thật, máy CI); ghi trong PR.
const buildBudget = Duration(seconds: 4);

DocBlock h(String id, String t) => DocBlock(id: id, kind: DocBlockKind.heading, text: t);
DocBlock p(String id, String t) => DocBlock(id: id, kind: DocBlockKind.paragraph, text: t);

/// 5000 khối: cứ 500 khối có một tiêu đề "Mục k" (k = 0..9), còn lại là đoạn "Đoạn i".
NoteDocument bigDoc([int n = 5000]) => NoteDocument(id: 'n1', title: 'Nhật ký dự án', revision: 1, blocks: [
      for (var i = 0; i < n; i++) i % 500 == 0 ? h('b$i', 'Mục ${i ~/ 500}') : p('b$i', 'Đoạn $i'),
    ]);

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

bool onScreen(WidgetTester tester, Finder f) {
  if (f.evaluate().isEmpty) return false;
  final r = tester.getRect(f.first);
  return r.top >= 0 && r.bottom <= 874;
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('5000 khối: chỉ dựng các khối gần màn hình và trong ngân sách thời gian', (tester) async {
    // Dựng ba lần, lấy lần nhanh nhất (Q337): máy đang bận chỉ làm chậm đi.
    final elapsed = await fastestOf(3, () async {
      await tester.pumpWidget(const SizedBox.shrink());
      final sw = Stopwatch()..start();
      await pump(tester, bigDoc());
      sw.stop();
      return sw.elapsed;
    });
    final fields = find.byType(TextField).evaluate().length;
    expect(fields, greaterThan(0));
    expect(fields, lessThan(60), reason: 'không dựng toàn bộ 5000 khối');
    expect(elapsed, lessThan(buildBudget), reason: 'dựng ghi chú 5000 khối mất ${elapsed.inMilliseconds}ms');
    await unmount(tester);
  });

  testWidgets('mục lục nhảy tới đúng khối tiêu đề (ở giữa ghi chú) và nó nằm trong màn hình', (tester) async {
    final h0 = tester.ensureSemantics();
    await pump(tester, bigDoc());
    expect(find.text('Mục 7'), findsNothing);
    await openOutline(tester);
    await tester.tap(find.byKey(const Key('ol-item-b3500')));
    await settle(tester);
    expect(onScreen(tester, find.widgetWithText(TextField, 'Mục 7')), isTrue);
    expect(tester.getTopLeft(find.widgetWithText(TextField, 'Mục 7')).dy, lessThan(300));
    expect(find.byType(TextField).evaluate().length, lessThan(60));
    h0.dispose();
    await unmount(tester);
  });

  testWidgets('thanh mục đang đọc hiện tiêu đề của mục chứa khối ở đầu màn hình', (tester) async {
    final h0 = tester.ensureSemantics();
    await pump(tester, bigDoc());
    expect(find.byKey(const Key('lg-section')), findsNothing, reason: 'ở đầu ghi chú chưa có mục nào');
    await openOutline(tester);
    await tester.tap(find.byKey(const Key('ol-item-b2000')));
    await settle(tester);
    expect(find.descendant(of: find.byKey(const Key('lg-section')), matching: find.text('Mục 4')), findsOneWidget);
    h0.dispose();
    await unmount(tester);
  });

  testWidgets('nút xuống cuối rồi lên đầu: tới đúng khối cuối và tiêu đề ghi chú', (tester) async {
    await pump(tester, bigDoc());
    await tester.tap(find.byKey(const Key('lg-bottom')));
    await settle(tester);
    expect(onScreen(tester, find.widgetWithText(TextField, 'Đoạn 4999')), isTrue);
    await tester.tap(find.byKey(const Key('lg-top')));
    await settle(tester);
    expect(onScreen(tester, find.widgetWithText(TextField, 'Mục 0')), isTrue);
    await unmount(tester);
  });

  testWidgets('người chỉ xem vẫn nhảy mục lục được', (tester) async {
    final h0 = tester.ensureSemantics();
    await pump(tester, bigDoc(), role: WorkspaceRole.viewer);
    await openOutline(tester);
    await tester.ensureVisible(find.byKey(const Key('ol-item-b4500')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('ol-item-b4500')));
    await settle(tester);
    expect(onScreen(tester, find.widgetWithText(TextField, 'Mục 9')), isTrue);
    h0.dispose();
    await unmount(tester);
  });

  testWidgets('ghi chú ngắn không có nút lên đầu / xuống cuối', (tester) async {
    await pump(tester, bigDoc(30));
    expect(find.byKey(const Key('lg-bottom')), findsNothing);
    expect(find.byKey(const Key('lg-top')), findsNothing);
    await unmount(tester);
  });
}
