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
    child: MaterialApp.router(debugShowCheckedModeBanner: false, theme: buildTheme(Brightness.light), routerConfig: router, builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: true), child: c!)),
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

/// SCR-CMT-LIST, SCR-CMT-NEW, SCR-CMT-THREAD (WP-07 lát 1).
void main() {
  setUpAll(loadTestFonts);

  final seed = [
    th('t1', 'b', 'Cần chốt lại con số này', m: 3, author: 'u2', more: [Comment(id: 't1-r', authorId: 'u1', body: 'Đồng ý, để tôi kiểm tra', createdAt: at(4))]),
    th('t2', 'a', 'Mục tiêu hơi rộng', m: 1),
    th('t3', 'c', '日本語のコメント', m: 2, resolved: true),
    th('t4', 'zz', 'Bình luận của đoạn đã xóa', m: 5),
  ];

  group('SCR-CMT-LIST', () {
    testWidgets('gom theo đoạn đúng thứ tự trong ghi chú; mồ côi gom riêng; mặc định chỉ luồng đang mở', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments', seed: seed);
      expect(find.byKey(const Key('cmt-block-a')), findsOneWidget);
      expect(find.byKey(const Key('cmt-block-b')), findsOneWidget);
      expect(find.byKey(const Key('cmt-block-c')), findsNothing, reason: 'luồng của đoạn c đã xử lý, bị lọc ở chế độ đang mở');
      expect(tester.getTopLeft(find.byKey(const Key('cmt-block-a'))).dy < tester.getTopLeft(find.byKey(const Key('cmt-block-b'))).dy, isTrue);
      expect(find.byKey(const Key('cmt-thread-t1')), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('cmt-meta-t1'))).data, startsWith('2 bình luận · '), reason: 'thẻ nay ghi số bình luận và thời gian thay cho "1 trả lời"');
      expect(find.byKey(const Key('cmt-orphans')), findsOneWidget);
      expect(find.byKey(const Key('cmt-thread-t4')), findsOneWidget);
    });

    testWidgets('lọc đã xử lý / tất cả', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments', seed: seed);
      await tapKey(tester, 'cmt-filter-resolved');
      expect(find.byKey(const Key('cmt-thread-t3')), findsOneWidget);
      expect(find.byKey(const Key('cmt-thread-t1')), findsNothing);
      expect(find.text('Đã xử lý'), findsWidgets);
      await tapKey(tester, 'cmt-filter-all');
      expect(find.byKey(const Key('cmt-thread-t3')), findsOneWidget);
      expect(find.byKey(const Key('cmt-thread-t1')), findsOneWidget);
    });

    testWidgets('chạm một luồng mở trang luồng; nút "Thêm bình luận" mở trang mới', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments', seed: seed);
      await tapKey(tester, 'cmt-thread-t1');
      expect(find.byKey(const Key('cmt-msg-t1-c')), findsOneWidget);
      router.pop();
      await settle(tester);
      await tapKey(tester, 'cmt-new-open');
      expect(find.byKey(const Key('cmt-new-field')), findsOneWidget);
    });

    testWidgets('chưa có bình luận: trạng thái rỗng', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments');
      expect(find.byKey(const Key('cmt-empty')), findsOneWidget);
      expect(find.text('Chưa có bình luận'), findsOneWidget);
    });

    testWidgets('người xem: không có nút thêm, có giải thích; vẫn đọc được', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments', seed: seed, role: WorkspaceRole.viewer);
      expect(find.byKey(const Key('cmt-new-open')), findsNothing);
      expect(find.byKey(const Key('cmt-viewer-hint')), findsOneWidget);
      expect(find.byKey(const Key('cmt-thread-t1')), findsOneWidget);
    });

    testWidgets('ngoại tuyến: có biển báo, vẫn thêm được', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments', seed: seed, offline: true);
      expect(find.textContaining('Ngoại tuyến'), findsOneWidget);
      expect(find.byKey(const Key('cmt-new-open')), findsOneWidget);
    });

    testWidgets('release chưa có cổng: báo chưa khả dụng, không có nút thêm', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments', release: true);
      expect(find.byKey(const Key('cmt-unavailable')), findsOneWidget);
      expect(find.byKey(const Key('cmt-new-open')), findsNothing);
    });

    testWidgets('lỗi tải: báo lỗi và thử lại được', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments', failLoad: true);
      expect(find.byKey(const Key('cmt-error')), findsOneWidget);
      repo.failLoad = false;
      await tester.tap(find.text('Thử lại'));
      await settle(tester);
      expect(find.byKey(const Key('cmt-error')), findsNothing);
    });

    testWidgets('không có quyền xem ghi chú: báo không có quyền', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments', noAccess: true);
      expect(find.text('Không có quyền truy cập'), findsOneWidget);
    });
  });

  group('SCR-CMT-NEW', () {
    testWidgets('chọn đoạn, viết nội dung, gửi → tạo luồng và mở trang luồng; đã lưu vào kho', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments/new');
      expect(find.byKey(const Key('cmt-choose-block')), findsOneWidget);
      expect(tester.widget<PillButton>(find.byKey(const Key('cmt-send'))).onTap, isNull);
      await tapKey(tester, 'cmt-choose-block');
      await tapKey(tester, 'cmt-pick-b');
      expect(find.byKey(const Key('cmt-change-block')), findsOneWidget);
      await tester.enterText(find.byKey(const Key('cmt-new-field')), '  Cần chốt lại ');
      await tester.pump();
      await tapKey(tester, 'cmt-send');
      expect(find.byKey(const Key('cmt-reply-field')), findsOneWidget, reason: 'đã sang trang luồng');
      final saved = await repo.load('n1');
      expect(saved.single.blockId, 'b');
      expect(saved.single.comments.single.body, 'Cần chốt lại');
    });

    testWidgets('mở với ?block=: đoạn đã chọn sẵn; nút Gửi chỉ bật khi có chữ; đổi đoạn được', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments/new?block=c');
      expect(find.byKey(const Key('cmt-choose-block')), findsNothing);
      expect(find.text('予算を決める'), findsOneWidget);
      expect(tester.widget<PillButton>(find.byKey(const Key('cmt-send'))).onTap, isNull);
      await tester.enterText(find.byKey(const Key('cmt-new-field')), 'ok');
      await tester.pump();
      expect(tester.widget<PillButton>(find.byKey(const Key('cmt-send'))).onTap, isNotNull);
      await tapKey(tester, 'cmt-change-block');
      await tapKey(tester, 'cmt-pick-a');
      expect(find.text('Mục tiêu quý 4'), findsOneWidget);
    });

    testWidgets('bộ đếm không quá 2000', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments/new?block=b');
      await tester.enterText(find.byKey(const Key('cmt-new-field')), 'x' * 2300);
      await tester.pump();
      expect(tester.widget<Text>(find.byKey(const Key('cmt-new-counter'))).data, '2000/2000');
    });

    testWidgets('người xem: chỉ có giải thích, không có ô nhập', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments/new', role: WorkspaceRole.viewer);
      expect(find.byKey(const Key('cmt-new-forbidden')), findsOneWidget);
      expect(find.byKey(const Key('cmt-new-field')), findsNothing);
    });

    testWidgets('lỗi lưu: báo lỗi, ở lại trang, không mất chữ', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments/new?block=b');
      await tester.enterText(find.byKey(const Key('cmt-new-field')), 'nội dung');
      await tester.pump();
      repo.failSave = true;
      await tapKey(tester, 'cmt-send');
      expect(find.byKey(const Key('cmt-new-error')), findsOneWidget);
      expect(find.text('nội dung'), findsOneWidget);
    });

    testWidgets('ngoại tuyến vẫn gửi được', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments/new?block=b', offline: true);
      await tester.enterText(find.byKey(const Key('cmt-new-field')), 'gửi khi mất mạng');
      await tester.pump();
      await tapKey(tester, 'cmt-send');
      expect((await repo.load('n1')).length, 1);
    });
  });

  group('SCR-CMT-THREAD', () {
    testWidgets('hiện đoạn được bình luận và các bình luận theo thứ tự', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments/t1', seed: seed);
      expect(find.text('Chốt ngân sách marketing 120 triệu'), findsOneWidget);
      expect(find.byKey(const Key('cmt-orphan-banner')), findsNothing);
      expect(find.text('Cần chốt lại con số này'), findsOneWidget);
      expect(find.text('Đồng ý, để tôi kiểm tra'), findsOneWidget);
    });

    testWidgets('trả lời: lưu, hiện ngay, ô nhập được xóa', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments/t1', seed: seed);
      await tester.enterText(find.byKey(const Key('cmt-reply-field')), 'Tôi đã chốt');
      await tester.pump();
      await tapKey(tester, 'cmt-reply-send');
      expect(find.text('Tôi đã chốt'), findsOneWidget);
      expect((await repo.load('n1')).firstWhere((t) => t.id == 't1').comments.length, 3);
      expect(tester.widget<TextField>(find.byKey(const Key('cmt-reply-field'))).controller!.text, isEmpty);
    });

    testWidgets('đánh dấu đã xử lý rồi mở lại', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments/t1', seed: seed);
      await tapKey(tester, 'cmt-resolve');
      expect(find.byKey(const Key('cmt-resolved-by')), findsOneWidget);
      expect((await repo.load('n1')).firstWhere((t) => t.id == 't1').resolved, isTrue);
      await tapKey(tester, 'cmt-resolve');
      expect(find.byKey(const Key('cmt-resolved-by')), findsNothing);
      expect(find.text('Đánh dấu đã xử lý'), findsOneWidget);
    });

    testWidgets('sửa bình luận của mình (chỉ của mình có nút sửa/xóa)', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments/t1', seed: seed);
      expect(find.byKey(const Key('cmt-edit-t1-c')), findsNothing, reason: 'bình luận của u2');
      expect(find.byKey(const Key('cmt-edit-t1-r')), findsOneWidget, reason: 'bình luận của mình (u1)');
      await tapKey(tester, 'cmt-edit-t1-r');
      await tester.enterText(find.byKey(const Key('cmt-edit-field')), 'Đã kiểm tra xong');
      await tester.pump();
      await tapKey(tester, 'cmt-edit-save');
      expect(find.text('Đã kiểm tra xong'), findsOneWidget);
      expect(find.text('· đã sửa'), findsOneWidget);
    });

    testWidgets('xóa bình luận của mình: hỏi xác nhận, rồi thành "Bình luận đã xóa"', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments/t1', seed: seed);
      await tapKey(tester, 'cmt-delete-t1-r');
      await tapKey(tester, 'cmt-delete-cancel');
      expect(find.text('Đồng ý, để tôi kiểm tra'), findsOneWidget);
      await tapKey(tester, 'cmt-delete-t1-r');
      await tapKey(tester, 'cmt-delete-confirm');
      expect(find.text('Đồng ý, để tôi kiểm tra'), findsNothing);
      expect(find.text('Bình luận đã xóa'), findsOneWidget);
    });

    testWidgets('người xem: đọc được, không trả lời/xử lý/sửa được', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments/t1', seed: seed, role: WorkspaceRole.viewer);
      expect(find.byKey(const Key('cmt-reply-field')), findsNothing);
      expect(find.byKey(const Key('cmt-thread-viewer-hint')), findsOneWidget);
      expect(find.byKey(const Key('cmt-resolve')), findsNothing);
      expect(find.byKey(const Key('cmt-edit-t1-r')), findsNothing);
    });

    testWidgets('luồng mồ côi (đoạn đã xóa): có biểu ngữ, vẫn trả lời được, gắn lại vào đoạn khác', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments/t4', seed: seed);
      expect(find.byKey(const Key('cmt-orphan-banner')), findsOneWidget);
      expect(find.text('trích zz'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('cmt-reply-field')), 'vẫn trả lời được');
      await tester.pump();
      await tapKey(tester, 'cmt-reply-send');
      expect(find.text('vẫn trả lời được'), findsOneWidget);
      await tapKey(tester, 'cmt-attach');
      await tapKey(tester, 'cmt-pick-b');
      expect(find.byKey(const Key('cmt-orphan-banner')), findsNothing);
      expect(find.text('Chốt ngân sách marketing 120 triệu'), findsOneWidget);
      expect((await repo.load('n1')).firstWhere((t) => t.id == 't4').blockId, 'b');
    });

    testWidgets('khôi phục đoạn đã xóa: bình luận tự gắn lại (không còn mồ côi)', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments/t4', seed: [th('t4', 'zz', 'x', m: 5)]);
      expect(find.byKey(const Key('cmt-orphan-banner')), findsOneWidget);
      docs.doc = NoteDocument(id: 'n1', title: 'Họp ngân sách', revision: 2, blocks: [...docs.doc.blocks, const DocBlock(id: 'zz', kind: DocBlockKind.paragraph, text: 'đoạn quay lại')]);
      // Mở lại trang (tải lại nội dung ghi chú): luồng gắn lại đúng đoạn.
      router.pop();
      await settle(tester);
      router.push('/notes/edit/n1/comments/t4');
      await settle(tester);
      expect(find.byKey(const Key('cmt-orphan-banner')), findsNothing);
      expect(find.text('đoạn quay lại'), findsOneWidget);
    });

    testWidgets('luồng không tồn tại: báo rõ', (tester) async {
      await pump(tester, start: '/notes/edit/n1/comments/khong-co', seed: seed);
      expect(find.byKey(const Key('cmt-thread-missing')), findsOneWidget);
    });
  });
}
