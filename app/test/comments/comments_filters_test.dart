import 'package:best_note/data/comments/comments.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:flutter_test/flutter_test.dart';

final _at = DateTime.utc(2026, 12, 5, 1);
Comment c(String id, String by, String body, {bool deleted = false}) => Comment(id: id, authorId: by, body: body, createdAt: _at, deleted: deleted);
CommentThread th(String id, String block, List<Comment> cs, {bool resolved = false}) => CommentThread(id: id, noteId: 'n1', blockId: block, quote: 'q', createdAt: _at, comments: cs, resolved: resolved);

const blocks = [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'A'), DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'B')];

/// Q141: hàm thuần của bộ lọc và số đếm của danh sách bình luận.
void main() {
  group('mentionsMember', () {
    test('@ rồi một từ trong tên (bỏ dấu, không phân biệt hoa thường)', () {
      expect(mentionsMember('@Quân xem giúp nhé', 'Quân Phạm'), isTrue);
      expect(mentionsMember('nhờ @quan kiểm tra', 'Quân Phạm'), isTrue);
      expect(mentionsMember('@PHẠM ơi', 'Quân Phạm'), isTrue);
    });
    test('không có @, hoặc @ tên khác, hoặc chỉ khớp một phần từ: không tính', () {
      expect(mentionsMember('Quân xem giúp', 'Quân Phạm'), isFalse);
      expect(mentionsMember('@Quang xem giúp', 'Quân Phạm'), isFalse);
      expect(mentionsMember('@Quân', ''), isFalse);
      expect(mentionsMember('email a@quan.com', 'Quân Phạm'), isFalse, reason: '@ phải đứng đầu từ');
    });
  });

  group('countThreads', () {
    test('đếm luồng đang mở và đã xử lý, bỏ luồng mà mọi bình luận đã xóa', () {
      final n = countThreads([
        th('1', 'a', [c('x', 'u1', 'ok')]),
        th('2', 'a', [c('x', 'u1', 'ok')], resolved: true),
        th('3', 'a', [c('x', 'u1', '', deleted: true)]),
        th('4', 'b', [c('x', 'u2', 'ok')]),
      ]);
      expect((n.open, n.resolved), (2, 1));
    });
    test('rỗng', () => expect(countThreads(const []), (open: 0, resolved: 0)));
  });

  group('filterByScope', () {
    final all = [
      th('mine', 'a', [c('1', 'u2', 'x'), c('2', 'me', 'y')]),
      th('mineDeleted', 'a', [c('1', 'u2', 'x'), c('2', 'me', '', deleted: true)]),
      th('ment', 'a', [c('1', 'u2', '@Quân xem giúp')]),
      th('selfMent', 'b', [c('1', 'me', 'ghi chú cho @Quân')]),
      th('orphan', 'zz', [c('1', 'u2', 'x')]),
    ];
    List<String> ids(CommentScope s) => [for (final t in filterByScope(all, blocks, s, meId: 'me', meName: 'Quân Phạm')) t.id];

    test('all giữ nguyên', () => expect(ids(CommentScope.all), ['mine', 'mineDeleted', 'ment', 'selfMent', 'orphan']));
    test('mine: có bình luận CÒN của mình (bình luận đã xóa không tính)', () => expect(ids(CommentScope.mine), ['mine', 'selfMent']));
    test('mentionsMe: có bình luận của NGƯỜI KHÁC nhắc tên mình (tự nhắc mình không tính)', () => expect(ids(CommentScope.mentionsMe), ['ment']));
    test('orphan: luồng của đoạn không còn trong ghi chú', () => expect(ids(CommentScope.orphan), ['orphan']));
  });

  group('threadParticipants / commentCount', () {
    final t = th('1', 'a', [c('1', 'u2', 'x'), c('2', 'me', 'y'), c('3', 'u2', 'z'), c('4', 'u3', '', deleted: true)]);
    test('người tham gia theo thứ tự xuất hiện, không lặp, bỏ bình luận đã xóa', () => expect(threadParticipants(t), ['u2', 'me']));
    test('số bình luận không tính bình luận đã xóa', () => expect(commentCount(t), 3));
  });
}
