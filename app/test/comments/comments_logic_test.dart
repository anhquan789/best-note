import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/comments/comments.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:flutter_test/flutter_test.dart';

DocBlock b(String id, String text, {DocBlockKind kind = DocBlockKind.paragraph}) => DocBlock(id: id, kind: kind, text: text);
final t0 = DateTime.utc(2026, 12, 5, 2);
DateTime at(int m) => t0.add(Duration(minutes: m));

CommentThread thread(String id, String blockId, {int m = 0, bool resolved = false, List<Comment>? comments}) => CommentThread(
      id: id,
      noteId: 'n1',
      blockId: blockId,
      quote: 'trích $blockId',
      createdAt: at(m),
      resolved: resolved,
      comments: comments ?? [Comment(id: '$id-c1', authorId: 'u1', body: 'nội dung', createdAt: at(m))],
    );

void main() {
  final blocks = [b('a', 'Mục tiêu quý 4', kind: DocBlockKind.heading), b('b', 'Chốt ngân sách 120 triệu'), b('c', '予算を決める')];

  group('normalizeCommentBody', () {
    test('rỗng/khoảng trắng/null → null', () {
      expect(normalizeCommentBody(null), isNull);
      expect(normalizeCommentBody('  \n '), isNull);
    });
    test('cắt khoảng trắng hai đầu, giữ xuống dòng giữa nội dung', () => expect(normalizeCommentBody('  Dòng 1\nDòng 2  '), 'Dòng 1\nDòng 2'));
    test('tối đa $commentBodyMax ký tự (không cắt đôi cặp thay thế)', () {
      expect(commentBodyMax, 2000);
      expect(normalizeCommentBody('x' * 2500)!.runes.length, 2000);
      expect(normalizeCommentBody('😀' * 2001)!.runes.length, 2000);
    });
  });

  group('quoteOf', () {
    test('lấy chữ của khối, gộp khoảng trắng', () => expect(quoteOf(b('x', '  Chốt   ngân\nsách ')), 'Chốt ngân sách'));
    test('cắt còn $quoteMax ký tự kèm …', () {
      final q = quoteOf(b('x', 'a' * 200));
      expect(q.runes.length, quoteMax + 1);
      expect(q.endsWith('…'), isTrue);
    });
    test('tiếng Nhật không bị cắt đôi; khối bảng lấy chữ các ô', () {
      expect(quoteOf(b('x', '確' * 100)).runes.length, quoteMax + 1);
      expect(quoteOf(const DocBlock(id: 't', kind: DocBlockKind.table, cells: [['Hạng mục', 'Giá'], ['In ấn', '45.000']])), contains('In ấn'));
    });
    test('khối trống → chuỗi rỗng', () => expect(quoteOf(b('x', '   ')), ''));
  });

  group('neo bình luận vào khối', () {
    test('khối còn: attached; khối bị xóa: orphan', () {
      expect(anchorOf(thread('t1', 'b'), blocks), AnchorState.attached);
      expect(anchorOf(thread('t2', 'zz'), blocks), AnchorState.orphan);
    });
    test('bình luận đi theo khối khi khối đổi chữ hoặc đổi vị trí (neo theo id, không theo nội dung)', () {
      final edited = [b('b', 'Chốt ngân sách 150 triệu'), b('a', 'Mục tiêu', kind: DocBlockKind.heading)];
      expect(anchorOf(thread('t1', 'b'), edited), AnchorState.attached);
    });
    test('khôi phục bản cũ làm khối quay lại: bình luận tự gắn lại đúng chỗ', () {
      final t = thread('t1', 'x');
      expect(anchorOf(t, blocks), AnchorState.orphan);
      expect(anchorOf(t, [...blocks, b('x', 'đoạn quay lại')]), AnchorState.attached);
    });
    test('reattach đổi khối và trích dẫn, giữ nguyên các bình luận', () {
      final t = thread('t2', 'zz');
      final r = reattach(t, blocks[1]);
      expect((r.blockId, r.quote), ('b', quoteOf(blocks[1])));
      expect(r.comments, same(t.comments));
      expect(anchorOf(r, blocks), AnchorState.attached);
    });
  });

  group('groupThreads', () {
    final ts = [
      thread('t1', 'c', m: 5),
      thread('t2', 'a', m: 3),
      thread('t3', 'a', m: 1, resolved: true),
      thread('t4', 'zz', m: 2),
      thread('t5', 'a', m: 2),
      thread('t6', 'b', m: 4, comments: [Comment(id: 'x', authorId: 'u1', body: '', createdAt: at(4), deleted: true)]),
    ];
    test('theo thứ tự khối trong ghi chú; chỉ khối có bình luận; đang mở trước, đã xử lý sau, cùng loại theo thời gian', () {
      final g = groupThreads(ts, blocks);
      expect(g.blocks.map((x) => x.block.id), ['a', 'c']);
      expect(g.blocks.first.threads.map((x) => x.id), ['t5', 't2', 't3']);
    });
    test('mồ côi gom riêng, theo thời gian', () => expect(groupThreads(ts, blocks).orphans.map((x) => x.id), ['t4']));
    test('luồng mà mọi bình luận đã xóa thì không hiện', () {
      final g = groupThreads(ts, blocks);
      expect([...g.blocks.expand((x) => x.threads), ...g.orphans].map((x) => x.id), isNot(contains('t6')));
    });
    test('lọc đang mở / đã xử lý', () {
      expect(groupThreads(ts, blocks, resolved: false).blocks.expand((x) => x.threads).map((x) => x.id), unorderedEquals(['t1', 't2', 't5']));
      expect(groupThreads(ts, blocks, resolved: true).blocks.expand((x) => x.threads).map((x) => x.id), ['t3']);
      expect(groupThreads(ts, blocks, resolved: true).orphans, isEmpty);
    });
    test('không có luồng nào → rỗng', () {
      final g = groupThreads(const [], blocks);
      expect(g.blocks, isEmpty);
      expect(g.orphans, isEmpty);
    });
  });

  group('thao tác', () {
    test('newThread: trích dẫn lấy từ khối, bình luận đầu tiên, chưa xử lý', () {
      final t = newThread(noteId: 'n1', block: blocks[1], threadId: 't9', commentId: 'c9', authorId: 'u2', body: '  Cần chốt lại  ', now: at(10))!;
      expect((t.id, t.noteId, t.blockId, t.quote, t.resolved), ('t9', 'n1', 'b', quoteOf(blocks[1]), false));
      expect(t.comments.single.body, 'Cần chốt lại');
      expect((t.comments.single.authorId, t.comments.single.createdAt), ('u2', at(10).toUtc()));
    });
    test('newThread: nội dung trống → null', () => expect(newThread(noteId: 'n1', block: blocks[0], threadId: 't', commentId: 'c', authorId: 'u', body: '  ', now: at(0)), isNull));
    test('addReply nối cuối; không sửa luồng gốc; nội dung trống → null', () {
      final t = thread('t1', 'b');
      final r = addReply(t, commentId: 'c2', authorId: 'u2', body: ' Đồng ý ', now: at(3))!;
      expect(r.comments.map((c) => c.body), ['nội dung', 'Đồng ý']);
      expect(t.comments.length, 1);
      expect(addReply(t, commentId: 'c3', authorId: 'u2', body: '', now: at(4)), isNull);
    });
    test('setResolved đánh dấu người và thời điểm; mở lại xóa dấu', () {
      final r = setResolved(thread('t1', 'b'), true, by: 'u2', now: at(5));
      expect((r.resolved, r.resolvedBy, r.resolvedAt), (true, 'u2', at(5).toUtc()));
      final o = setResolved(r, false, by: 'u3', now: at(6));
      expect((o.resolved, o.resolvedBy, o.resolvedAt), (false, null, null));
    });
    test('editComment đổi nội dung, ghi giờ sửa; bình luận lạ hoặc nội dung trống → null; bình luận đã xóa không sửa được', () {
      final t = thread('t1', 'b');
      final e = editComment(t, 't1-c1', ' sửa lại ', now: at(7))!;
      expect((e.comments.single.body, e.comments.single.editedAt), ('sửa lại', at(7).toUtc()));
      expect(editComment(t, 'khong-co', 'x', now: at(7)), isNull);
      expect(editComment(t, 't1-c1', '  ', now: at(7)), isNull);
      final d = deleteComment(t, 't1-c1')!;
      expect(editComment(d, 't1-c1', 'x', now: at(8)), isNull);
    });
    test('deleteComment xóa mềm: giữ chỗ trong luồng, xóa nội dung; bình luận lạ → null', () {
      final t = thread('t1', 'b', comments: [Comment(id: 'c1', authorId: 'u1', body: 'gốc', createdAt: at(0)), Comment(id: 'c2', authorId: 'u2', body: 'trả lời', createdAt: at(1))]);
      final d = deleteComment(t, 'c1')!;
      expect(d.comments.length, 2);
      expect((d.comments.first.deleted, d.comments.first.body), (true, ''));
      expect(d.comments.last.body, 'trả lời');
      expect(deleteComment(t, 'khong-co'), isNull);
    });
  });

  group('quyền (khớp canComment trong firebase/permissions.json)', () {
    final mine = Comment(id: 'c', authorId: 'me', body: 'x', createdAt: at(0));
    final theirs = Comment(id: 'c', authorId: 'other', body: 'x', createdAt: at(0));
    test('thêm và xử lý: từ người bình luận trở lên; người xem chỉ đọc', () {
      for (final r in WorkspaceRole.values) {
        final ok = r != WorkspaceRole.viewer;
        expect(canAddComment(r), ok, reason: '$r');
        expect(canResolveThread(r), ok, reason: '$r');
      }
    });
    test('sửa/xóa: chỉ bình luận CỦA MÌNH và chỉ khi còn quyền bình luận', () {
      for (final r in WorkspaceRole.values) {
        final ok = r != WorkspaceRole.viewer;
        expect(canEditComment(r, mine, 'me'), ok, reason: '$r');
        expect(canDeleteComment(r, mine, 'me'), ok, reason: '$r');
        expect(canEditComment(r, theirs, 'me'), isFalse, reason: '$r');
        expect(canDeleteComment(r, theirs, 'me'), isFalse, reason: '$r');
      }
    });
    test('bình luận đã xóa không sửa/xóa lại được', () {
      final gone = Comment(id: 'c', authorId: 'me', body: '', createdAt: at(0), deleted: true);
      expect(canEditComment(WorkspaceRole.owner, gone, 'me'), isFalse);
      expect(canDeleteComment(WorkspaceRole.owner, gone, 'me'), isFalse);
    });
  });
}
