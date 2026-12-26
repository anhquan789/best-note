import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/comments/comments.dart';
import 'package:best_note/data/fake/fake_comments_repository.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/comments_providers.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/repositories/comments_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

const block = DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'Chốt ngân sách');

ProviderContainer make({WorkspaceRole role = WorkspaceRole.commenter, FakeCommentsRepository? repo, bool release = false}) {
  final c = ProviderContainer(overrides: [
    if (release) releaseModeProvider.overrideWithValue(true) else commentsRepositoryProvider.overrideWithValue(repo ?? FakeCommentsRepository()),
    currentRoleProvider.overrideWith(() => _Role(role)),
    clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 5, 3)),
  ]);
  addTearDown(c.dispose);
  c.listen(commentThreadsProvider('n1'), (_, _) {});
  return c;
}

Future<void> expectError(Future<Object?> f, CommentError e) async {
  try {
    await f;
    fail('đáng lẽ phải lỗi $e');
  } on CommentException catch (x) {
    expect(x.error, e);
  }
}

CommentNotifierHandle h(ProviderContainer c) => CommentNotifierHandle(c);

class CommentNotifierHandle {
  CommentNotifierHandle(this.c);
  final ProviderContainer c;
  CommentThreadsNotifier get n => c.read(commentThreadsProvider('n1').notifier);
  List<CommentThread> get list => c.read(commentThreadsProvider('n1')).value ?? const [];
}

/// Bình luận: người bình luận trở lên thêm/trả lời/xử lý; sửa-xóa chỉ của mình; người xem chỉ đọc; release chưa khả dụng.
void main() {
  test('thêm luồng: lưu vào repository, hiện trong danh sách, tác giả là mình, đếm luồng đang mở', () async {
    final repo = FakeCommentsRepository();
    final c = make(repo: repo);
    await c.read(commentThreadsProvider('n1').future);
    final t = await h(c).n.addThread(block, '  Cần chốt lại ');
    expect(t.comments.single.body, 'Cần chốt lại');
    expect(t.comments.single.authorId, c.read(meIdProvider));
    expect(h(c).list.map((x) => x.id), [t.id]);
    expect((await repo.load('n1')).single.id, t.id);
    expect(c.read(openCommentCountProvider('n1')), 1);
  });

  test('nội dung trống → invalid, không lưu', () async {
    final repo = FakeCommentsRepository();
    final c = make(repo: repo);
    await c.read(commentThreadsProvider('n1').future);
    await expectError(h(c).n.addThread(block, '   '), CommentError.invalid);
    expect(repo.saves, 0);
  });

  test('người xem không thêm/trả lời/xử lý được (forbidden), người bình luận trở lên được', () async {
    final seed = [CommentThread(id: 't1', noteId: 'n1', blockId: 'b', quote: 'q', createdAt: DateTime.utc(2026, 12, 4), comments: [Comment(id: 'c1', authorId: 'u9', body: 'x', createdAt: DateTime.utc(2026, 12, 4))])];
    final v = make(role: WorkspaceRole.viewer, repo: FakeCommentsRepository(seed: seed));
    await v.read(commentThreadsProvider('n1').future);
    await expectError(h(v).n.addThread(block, 'a'), CommentError.forbidden);
    await expectError(h(v).n.reply('t1', 'a'), CommentError.forbidden);
    await expectError(h(v).n.setThreadResolved('t1', true), CommentError.forbidden);
    for (final r in [WorkspaceRole.commenter, WorkspaceRole.editor, WorkspaceRole.admin, WorkspaceRole.owner]) {
      final c = make(role: r, repo: FakeCommentsRepository(seed: seed));
      await c.read(commentThreadsProvider('n1').future);
      expect((await h(c).n.reply('t1', 'ok')).comments.length, 2, reason: '$r');
    }
  });

  test('trả lời, đánh dấu đã xử lý và mở lại', () async {
    final c = make();
    await c.read(commentThreadsProvider('n1').future);
    final t = await h(c).n.addThread(block, 'gốc');
    await h(c).n.reply(t.id, 'đồng ý');
    final r = await h(c).n.setThreadResolved(t.id, true);
    expect((r.resolved, r.resolvedBy), (true, c.read(meIdProvider)));
    expect(c.read(openCommentCountProvider('n1')), 0);
    await h(c).n.setThreadResolved(t.id, false);
    expect(c.read(openCommentCountProvider('n1')), 1);
  });

  test('sửa và xóa: chỉ bình luận của mình', () async {
    final me = 'u1';
    final seed = [
      CommentThread(id: 't1', noteId: 'n1', blockId: 'b', quote: 'q', createdAt: DateTime.utc(2026, 12, 4), comments: [
        Comment(id: 'mine', authorId: me, body: 'của tôi', createdAt: DateTime.utc(2026, 12, 4)),
        Comment(id: 'other', authorId: 'u9', body: 'của người khác', createdAt: DateTime.utc(2026, 12, 4, 1)),
      ]),
    ];
    final c = make(repo: FakeCommentsRepository(seed: seed));
    expect(c.read(meIdProvider), me);
    await c.read(commentThreadsProvider('n1').future);
    expect((await h(c).n.edit('t1', 'mine', 'đã sửa')).comments.first.body, 'đã sửa');
    await expectError(h(c).n.edit('t1', 'other', 'x'), CommentError.forbidden);
    await expectError(h(c).n.remove('t1', 'other'), CommentError.forbidden);
    final d = await h(c).n.remove('t1', 'mine');
    expect(d.comments.first.deleted, isTrue);
    await expectError(h(c).n.edit('t1', 'khong-co', 'x'), CommentError.notFound);
    await expectError(h(c).n.reply('khong-co', 'x'), CommentError.notFound);
  });

  test('gắn lại luồng mồ côi vào khối khác', () async {
    final seed = [CommentThread(id: 't1', noteId: 'n1', blockId: 'da-xoa', quote: 'cũ', createdAt: DateTime.utc(2026, 12, 4), comments: [Comment(id: 'c1', authorId: 'u9', body: 'x', createdAt: DateTime.utc(2026, 12, 4))])];
    final c = make(repo: FakeCommentsRepository(seed: seed));
    await c.read(commentThreadsProvider('n1').future);
    final t = await h(c).n.moveTo('t1', block);
    expect((t.blockId, t.quote), ('b', 'Chốt ngân sách'));
  });

  test('lỗi lưu: ném failed và GIỮ nguyên danh sách cũ', () async {
    final repo = FakeCommentsRepository();
    final c = make(repo: repo);
    await c.read(commentThreadsProvider('n1').future);
    repo.failSave = true;
    await expectError(h(c).n.addThread(block, 'a'), CommentError.failed);
    expect(h(c).list, isEmpty);
  });

  test('lỗi tải: trạng thái lỗi; release chưa có cổng: unavailable', () async {
    final c = make(repo: FakeCommentsRepository(failLoad: true));
    await expectLater(c.read(commentThreadsProvider('n1').future), throwsA(isA<CommentException>()));
    final r = make(release: true);
    try {
      await r.read(commentThreadsProvider('n1').future);
      fail('đáng lẽ lỗi');
    } on CommentException catch (e) {
      expect(e.error, CommentError.unavailable);
    }
    expect(r.read(openCommentCountProvider('n1')), 0);
  });
}
