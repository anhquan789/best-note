import 'package:best_note/core/utils/inline_spans.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/note_merge.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:flutter_test/flutter_test.dart';

const b = styleBold;

/// Q121: mô hình khối mang định dạng chữ trong dòng và tương thích ngược với ghi chú cũ.
void main() {
  group('DocBlock', () {
    test('mặc định không có định dạng (ghi chú cũ)', () => expect(const DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'xin chào').spans, isEmpty));

    test('sameContentAs coi khác định dạng là khác nội dung; withId và copyWith giữ định dạng', () {
      const x = DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'abcdef', spans: [StyleSpan(0, 3, b)]);
      const y = DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'abcdef');
      expect(x.sameContentAs(y), isFalse);
      expect(x.sameContentAs(x.withId('z')), isTrue);
      expect(x.withId('z').spans, x.spans);
      expect(x.copyWith(done: true).spans, x.spans);
      expect(x.copyWith(highlight: 2).spans, x.spans);
    });

    test('đổi chữ mà không nêu định dạng thì định dạng được cắt cho vừa chữ mới', () {
      const x = DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'abcdef', spans: [StyleSpan(2, 6, b)]);
      expect(x.copyWith(text: 'abcd').spans, [const StyleSpan(2, 4, b)]);
      expect(x.copyWith(text: '').spans, isEmpty);
      expect(x.copyWith(text: 'abc', spans: const [StyleSpan(0, 1, b)]).spans, [const StyleSpan(0, 1, b)]);
    });

    test('văn bản thuần không chứa dấu định dạng (tìm kiếm bỏ qua định dạng)', () {
      const x = DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'Họp kế hoạch', spans: [StyleSpan(0, 3, b)]);
      expect(x.plainText, 'Họp kế hoạch');
    });
  });

  group('payload đồng bộ', () {
    NoteDocument doc(List<DocBlock> blocks) => NoteDocument(id: 'n1', title: 'T', blocks: blocks);

    test('có định dạng thì ghi và đọc lại đúng; không có thì không thêm khóa (payload cũ không đổi)', () {
      final d = doc([const DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'abc def', spans: [StyleSpan(0, 3, b)]), const DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'plain')]);
      final p = documentPayload(d);
      final blocks = p['blocks']! as List;
      expect((blocks[0] as Map)['spans'], '[[0,3,1]]');
      expect((blocks[1] as Map).containsKey('spans'), isFalse);
      final back = documentFromPayload(p, revision: 1);
      expect(back.blocks[0].spans, [const StyleSpan(0, 3, b)]);
      expect(back.blocks[1].spans, isEmpty);
    });

    test('payload của bản cũ (không có spans) và spans sai kiểu vẫn đọc được', () {
      final back = documentFromPayload({
        'id': 'n1',
        'title': 'T',
        'blocks': [
          {'id': 'a', 'kind': 'paragraph', 'text': 'abc'},
          {'id': 'b', 'kind': 'paragraph', 'text': 'abc', 'spans': 42},
          {'id': 'c', 'kind': 'paragraph', 'text': 'abc', 'spans': '[[0,9,2]]'},
        ],
      }, revision: 1);
      expect(back.blocks[0].spans, isEmpty);
      expect(back.blocks[1].spans, isEmpty);
      expect(back.blocks[2].spans, [const StyleSpan(0, 3, styleItalic)]);
    });
  });

  group('gộp hai bản', () {
    test('khối khác nhau chỉ ở định dạng là một chỗ trùng; chọn "cả hai" ghép đúng khối và giữ định dạng của khối đó', () {
      const mine = DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'abc', spans: [StyleSpan(0, 3, b)]);
      const theirs = DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'abc');
      final r = mergeDocuments(NoteDocument(id: 'n', title: 'T', blocks: [mine]), NoteDocument(id: 'n', title: 'T', blocks: [theirs]));
      expect(r.conflictCount, 1);
      final mineWins = applyMerge(r, {'a': MergeChoice.mine});
      expect(mineWins.blocks.single.spans, [const StyleSpan(0, 3, b)]);
      final theirsWin = applyMerge(r, {'a': MergeChoice.theirs});
      expect(theirsWin.blocks.single.spans, isEmpty);
    });
  });
}
