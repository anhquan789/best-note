import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/theme/tokens.dart';
import 'package:best_note/data/comments/comments.dart';
import 'package:best_note/data/fake/fake_comments_repository.dart';
import 'package:best_note/data/fake/fake_note_documents_repository.dart';
import 'package:best_note/data/meeting/event_note_series.dart' show EventNoteLinkState;
import 'package:best_note/data/providers/comments_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/event_note_series_providers.dart';
import 'package:best_note/data/providers/event_note_source_providers.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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

final _at = DateTime.utc(2026, 10, 26, 9);
Comment cm(String id, String body) => Comment(id: id, authorId: 'u1', body: body, createdAt: _at);
CommentThread th(String id, String block, {bool resolved = false, List<Comment>? comments}) =>
    CommentThread(id: id, noteId: 'n1', blockId: block, quote: 'q', createdAt: _at, comments: comments ?? [cm('c$id', 'Bình luận $id')], resolved: resolved);

Future<GoRouter> pump(
  WidgetTester tester, {
  List<CommentThread> seed = const [],
  WorkspaceRole role = WorkspaceRole.owner,
  Locale locale = const Locale('vi'),
  bool dark = false,
  double scale = 1,
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(initialLocation: '/home', routes: [
    GoRoute(path: '/home', builder: (_, _) => const SizedBox()),
    GoRoute(path: '/page', builder: (_, _) => const Scaffold(body: EditorPage(args: EditorArgs(noteId: 'n1')))),
    GoRoute(path: '/notes', builder: (_, _) => const Text('LIST')),
    GoRoute(path: '/notes/edit/:id/comments', builder: (_, _) => const Scaffold(body: Text('ROUTE:list'))),
    GoRoute(path: '/notes/edit/:id/comments/:tid', builder: (_, s) => Scaffold(body: Text('ROUTE:thread:${s.pathParameters['tid']}'))),
    GoRoute(path: '/notes/edit/:id/:sub', builder: (_, s) => Scaffold(body: Text('ROUTE:${s.pathParameters['sub']}'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      eventNoteSourceProvider.overrideWith((ref, id) => null),
      eventNoteLinkStateProvider.overrideWith((ref, id) => EventNoteLinkState.none),
      noteDocumentsRepositoryProvider.overrideWithValue(FakeNoteDocumentsRepository(FakeDocumentsScenario.normal)),
      commentsRepositoryProvider.overrideWithValue(FakeCommentsRepository(seed: seed)),
      currentRoleProvider.overrideWith(() => _Role(role)),
    ],
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      routerConfig: router,
      builder: (context, w) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
    ),
  ));
  router.go('/page');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
  return router;
}

Color? fillOf(WidgetTester tester, String blockId) {
  final c = tester.widget<Container>(find.byKey(Key('block-$blockId')));
  return (c.decoration as BoxDecoration?)?.color;
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('đoạn có bình luận đang mở được tô accentSoft; đoạn khác thì không', (tester) async {
    await pump(tester, seed: [th('t1', 'b2')]);
    final tokens = Theme.of(tester.element(find.byKey(const Key('block-b2')))).extension<AppTokens>()!;
    expect(fillOf(tester, 'b2'), tokens.accentSoft);
    expect(fillOf(tester, 'b4'), isNull);
    expect(find.byKey(const Key('block-comments-b2')), findsOneWidget);
    expect(find.byKey(const Key('block-comments-b4')), findsNothing);
  });

  testWidgets('luồng đã xử lý hoặc đã xóa hết không đánh dấu đoạn', (tester) async {
    final gone = th('t2', 'b4', comments: [const Comment(id: 'x', authorId: 'u1', body: '', createdAt: _at2, deleted: true)]);
    await pump(tester, seed: [th('t1', 'b2', resolved: true), gone]);
    expect(find.byKey(const Key('block-comments-b2')), findsNothing);
    expect(find.byKey(const Key('block-comments-b4')), findsNothing);
    expect(fillOf(tester, 'b2'), isNull);
  });

  testWidgets('bấm dấu bình luận của đoạn có một luồng mở đúng luồng đó', (tester) async {
    await pump(tester, seed: [th('t1', 'b2'), th('t9', 'b4')]);
    await tester.tap(find.byKey(const Key('block-comments-b4')));
    await tester.pumpAndSettle();
    expect(find.text('ROUTE:thread:t9'), findsOneWidget);
  });

  testWidgets('đoạn có nhiều luồng mở: dấu hiện số và mở danh sách', (tester) async {
    await pump(tester, seed: [th('t1', 'b2'), th('t2', 'b2')]);
    expect(find.descendant(of: find.byKey(const Key('block-comments-b2')), matching: find.text('2')), findsOneWidget);
    await tester.tap(find.byKey(const Key('block-comments-b2')));
    await tester.pumpAndSettle();
    expect(find.text('ROUTE:list'), findsOneWidget);
  });

  testWidgets('nút bình luận ở tiêu đề: số luồng chưa xử lý khớp dữ liệu; mở danh sách', (tester) async {
    await pump(tester, seed: [th('t1', 'b2'), th('t2', 'b4'), th('t3', 'b5', resolved: true)]);
    expect(find.descendant(of: find.byKey(const Key('hdr-comments')), matching: find.text('2')), findsOneWidget);
    await tester.tap(find.byKey(const Key('hdr-comments')));
    await tester.pumpAndSettle();
    expect(find.text('ROUTE:list'), findsOneWidget);
  });

  testWidgets('0 bình luận chưa xử lý: nút vẫn có nhưng không hiện số', (tester) async {
    await pump(tester, seed: [th('t3', 'b5', resolved: true)]);
    expect(find.byKey(const Key('hdr-comments')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('hdr-comments')), matching: find.byType(Text)), findsNothing);
  });

  testWidgets('người xem cũng thấy nút và dấu (chỉ đọc bình luận)', (tester) async {
    await pump(tester, role: WorkspaceRole.viewer, seed: [th('t1', 'b2')]);
    expect(find.byKey(const Key('hdr-comments')), findsOneWidget);
    expect(find.byKey(const Key('block-comments-b2')), findsOneWidget);
  });

  testWidgets('Semantics nêu có bình luận (vi, en, ja)', (tester) async {
    final sem = tester.ensureSemantics();
    await pump(tester, seed: [th('t1', 'b2'), th('t2', 'b2')]);
    expect(find.bySemanticsLabel('Đoạn có 2 bình luận'), findsOneWidget);
    expect(find.bySemanticsLabel('Bình luận, 2 chưa xử lý'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await pump(tester, seed: [th('t1', 'b2')], locale: const Locale('en'));
    expect(find.bySemanticsLabel('Paragraph has 1 comment'), findsOneWidget);
    expect(find.bySemanticsLabel('Comments, 1 unresolved'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await pump(tester, seed: [th('t1', 'b2')], locale: const Locale('ja'));
    expect(find.byKey(const Key('block-comments-b2')), findsOneWidget);
    sem.dispose();
  });

  testWidgets('vùng chạm ≥ 44dp; tối và chữ 200% không tràn', (tester) async {
    await pump(tester, seed: [th('t1', 'b2')], dark: true, scale: 2);
    for (final k in ['block-comments-b2', 'hdr-comments']) {
      final s = tester.getSize(find.byKey(Key(k)));
      expect(s.width, greaterThanOrEqualTo(44), reason: k);
      expect(s.height, greaterThanOrEqualTo(44), reason: k);
    }
    expect(tester.takeException(), isNull);
  });
}

final _at2 = DateTime.utc(2026, 10, 26, 9);
