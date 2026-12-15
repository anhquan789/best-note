import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/app_widgets.dart' show PillButton;
import 'package:best_note/data/comments/comments.dart';
import 'package:best_note/data/fake/fake_comments_repository.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/comments_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/features/comments/comment_new_page.dart';
import 'package:best_note/features/comments/comment_thread_page.dart';
import 'package:best_note/features/comments/comments_list_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'dart:ui' as ui;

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

class _Offline extends OfflineNotifier {
  @override
  bool build() => true;
}

class _Docs implements NoteDocumentsRepository {
  _Docs({this.noAccess = false});
  final bool noAccess;
  NoteDocument doc = const NoteDocument(id: 'n1', title: 'Họp ngân sách', revision: 1, blocks: [
    DocBlock(id: 'a', kind: DocBlockKind.heading, text: 'Mục tiêu quý 4'),
    DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'Chốt ngân sách marketing 120 triệu'),
    DocBlock(id: 'c', kind: DocBlockKind.paragraph, text: '予算を決める'),
  ]);
  @override
  Future<NoteDocument> load(String id) async => noAccess ? throw const DocumentException('không có quyền', noAccess: true) : doc;
  @override
  Future<NoteDocument> create(NoteDocument d) async => d;
  @override
  Future<NoteDocument> save(NoteDocument d) async => d;
  @override
  Future<void> discard(String id) async {}
}

DateTime at(int m) => DateTime.utc(2026, 12, 5, 1).add(Duration(minutes: m));
CommentThread th(String id, String block, String body, {String author = 'u9', int m = 0, bool resolved = false, List<Comment> more = const []}) => CommentThread(
      id: id,
      noteId: 'n1',
      blockId: block,
      quote: 'trích $block',
      createdAt: at(m),
      resolved: resolved,
      resolvedBy: resolved ? 'u2' : null,
      resolvedAt: resolved ? at(m + 5) : null,
      comments: [Comment(id: '$id-c', authorId: author, body: body, createdAt: at(m)), ...more],
    );

late GoRouter router;
late FakeCommentsRepository repo;
// ignore: library_private_types_in_public_api
late _Docs docs;

Future<void> pump(
  WidgetTester tester, {
  required String start,
  List<CommentThread> seed = const [],
  WorkspaceRole role = WorkspaceRole.owner,
  bool offline = false,
  bool release = false,
  bool noAccess = false,
  bool failLoad = false,
  bool dark = false,
  String lang = 'vi',
  double scale = 1,
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  repo = FakeCommentsRepository(seed: seed, failLoad: failLoad);
  docs = _Docs(noAccess: noAccess);
  router = GoRouter(initialLocation: '/home', routes: [
    GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('HOME'))),
    GoRoute(path: '/notes', builder: (_, _) => const Scaffold(body: Text('NOTES'))),
    GoRoute(path: '/notes/edit/:id', builder: (_, s) => Scaffold(body: Text('NOTE ${s.pathParameters['id']}')), routes: [
      GoRoute(path: 'comments', builder: (_, s) => CommentsListPage(noteId: s.pathParameters['id']!), routes: [
        GoRoute(path: 'new', builder: (_, s) => CommentNewPage(noteId: s.pathParameters['id']!, blockId: s.uri.queryParameters['block'])),
        GoRoute(path: ':tid', builder: (_, s) => CommentThreadPage(noteId: s.pathParameters['id']!, threadId: s.pathParameters['tid']!)),
      ]),
    ]),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      if (release) releaseModeProvider.overrideWithValue(true) else commentsRepositoryProvider.overrideWithValue(repo),
      noteDocumentsRepositoryProvider.overrideWithValue(docs),
      currentRoleProvider.overrideWith(() => _Role(role)),
      if (offline) offlineProvider.overrideWith(_Offline.new),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 5, 12)),
    ],
    child: MaterialApp.router(debugShowCheckedModeBanner: false, locale: Locale(lang), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, theme: buildTheme(dark ? Brightness.dark : Brightness.light), routerConfig: router, builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: true, textScaler: TextScaler.linear(scale)), child: c!)),
  ));
  router.push(start);
  await settle(tester);
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

Future<void> tapKey(WidgetTester tester, String k) async {
  final f = find.byKey(Key(k));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await settle(tester);
}


Finder k(String key) => find.byKey(Key(key));

final seed = [
  th('t1', 'b', 'Cần chốt lại con số này', m: 3, author: 'u2', more: [Comment(id: 't1-r', authorId: 'u1', body: 'Đồng ý, để tôi kiểm tra', createdAt: at(4))]),
  th('t2', 'a', 'Mục tiêu hơi rộng', m: 1),
  th('t3', 'c', '日本語のコメント', m: 2, resolved: true),
  th('t4', 'zz', 'Bình luận của đoạn đã xóa', m: 5),
  th('t5', 'a', '@Quân xem giúp mục này nhé', m: 6, author: 'u2'),
  th('t6', 'b', 'Tôi đã ghi chú xong', m: 7, author: 'u1', resolved: true),
];

/// Q141: danh sách bình luận có số đếm Đang mở/Đã xử lý, bộ lọc Tôi đã viết / @ Nhắc tôi / Mất neo và thẻ luồng đầy đủ hơn (prototype cmt-list.html).
void main() {
  setUpAll(loadTestFonts);

  testWidgets('số đếm khớp dữ liệu: Đang mở · 4, Đã xử lý · 2', (tester) async {
    await pump(tester, start: '/notes/edit/n1/comments', seed: seed);
    expect(find.descendant(of: k('cmt-filter-open'), matching: find.text('Đang mở · 4')), findsOneWidget);
    expect(find.descendant(of: k('cmt-filter-resolved'), matching: find.text('Đã xử lý · 2')), findsOneWidget);
  });

  testWidgets('"Tôi đã viết": chỉ luồng mình có bình luận (đang mở); chuyển sang Đã xử lý thì ra luồng đã xử lý của mình', (tester) async {
    await pump(tester, start: '/notes/edit/n1/comments', seed: seed);
    await tapKey(tester, 'cmt-scope-mine');
    expect(k('cmt-thread-t1'), findsOneWidget);
    for (final id in ['t2', 't4', 't5', 't3', 't6']) {
      expect(k('cmt-thread-$id'), findsNothing, reason: id);
    }
    await tapKey(tester, 'cmt-filter-resolved');
    expect(k('cmt-thread-t6'), findsOneWidget);
    expect(k('cmt-thread-t3'), findsNothing);
  });

  testWidgets('"@ Nhắc tôi": chỉ luồng có người khác gõ @tên mình', (tester) async {
    await pump(tester, start: '/notes/edit/n1/comments', seed: seed);
    await tapKey(tester, 'cmt-scope-mention');
    expect(k('cmt-thread-t5'), findsOneWidget);
    expect(k('cmt-thread-t1'), findsNothing);
    expect(k('cmt-thread-t2'), findsNothing);
  });

  testWidgets('"Mất neo": chỉ luồng của đoạn đã xóa; bấm lại chip thì bỏ lọc', (tester) async {
    await pump(tester, start: '/notes/edit/n1/comments', seed: seed);
    await tapKey(tester, 'cmt-scope-orphan');
    expect(k('cmt-thread-t4'), findsOneWidget);
    expect(k('cmt-thread-t1'), findsNothing);
    await tapKey(tester, 'cmt-scope-orphan');
    expect(k('cmt-thread-t1'), findsOneWidget);
  });

  testWidgets('bộ lọc không có kết quả: báo rỗng riêng của bộ lọc', (tester) async {
    await pump(tester, start: '/notes/edit/n1/comments', seed: [th('x', 'a', 'Chỉ có tôi', author: 'u9')]);
    await tapKey(tester, 'cmt-scope-mine');
    expect(k('cmt-empty-scope'), findsOneWidget);
    expect(k('cmt-empty'), findsNothing);
  });

  testWidgets('thẻ luồng: chồng avatar người tham gia, "N bình luận · thời gian"; luồng đã xử lý và mồ côi có nhãn', (tester) async {
    await pump(tester, start: '/notes/edit/n1/comments', seed: seed);
    expect(k('cmt-avatars-t1'), findsOneWidget);
    expect(find.descendant(of: k('cmt-avatars-t1'), matching: find.byType(Container)), findsWidgets);
    expect(find.descendant(of: k('cmt-meta-t1'), matching: find.textContaining('2 bình luận')), findsOneWidget);
    expect(find.descendant(of: k('cmt-meta-t2'), matching: find.textContaining('1 bình luận')), findsOneWidget);
    expect(k('cmt-orphan-badge-t4'), findsOneWidget);
    expect(k('cmt-orphan-badge-t1'), findsNothing);
  });

  testWidgets('trích dẫn của luồng mất neo bị gạch ngang; của luồng còn neo thì không', (tester) async {
    await pump(tester, start: '/notes/edit/n1/comments', seed: seed);
    Text quote(String id) => tester.widget<Text>(find.descendant(of: k(id), matching: find.byType(Text)).first);
    expect(quote('cmt-quote-orphan-t4').style?.decoration, TextDecoration.lineThrough);
    expect(find.byKey(const Key('cmt-quote-orphan-t1')), findsNothing);
  });

  testWidgets('Semantics: chip lọc có trạng thái chọn; nhãn thẻ mất neo nêu "Mất neo"', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester, start: '/notes/edit/n1/comments', seed: seed);
    expect(tester.getSemantics(k('cmt-scope-mine')).flagsCollection.isSelected, ui.Tristate.isFalse);
    await tapKey(tester, 'cmt-scope-mine');
    expect(tester.getSemantics(k('cmt-scope-mine')).flagsCollection.isSelected, ui.Tristate.isTrue);
    await tapKey(tester, 'cmt-scope-mine');
    expect(tester.getSemantics(k('cmt-thread-t4')).label, contains('Mất neo'));
    h.dispose();
  });

  for (final (lang, open, mine, orphan) in [('en', 'Open · 4', 'Written by me', 'Orphaned'), ('ja', '未解決 · 4', '自分が書いた', 'アンカー切れ')]) {
    testWidgets('nhãn $lang', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments', seed: seed, lang: lang);
      expect(find.descendant(of: k('cmt-filter-open'), matching: find.text(open)), findsOneWidget);
      expect(find.descendant(of: k('cmt-scope-mine'), matching: find.text(mine)), findsOneWidget);
      expect(find.descendant(of: k('cmt-scope-orphan'), matching: find.text(orphan)), findsOneWidget);
    });
  }

  testWidgets('tối và chữ 200% không tràn; chip ≥ 44', (tester) async {
    await pump(tester, start: '/notes/edit/n1/comments', seed: seed, dark: true, scale: 2);
    expect(tester.takeException(), isNull);
    for (final key in ['cmt-filter-open', 'cmt-scope-mine', 'cmt-scope-mention', 'cmt-scope-orphan']) {
      expect(tester.getSize(k(key)).height, greaterThanOrEqualTo(44), reason: key);
    }
  });
}
