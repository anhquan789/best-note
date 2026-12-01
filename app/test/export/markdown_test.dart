import 'package:best_note/data/export/markdown.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:flutter_test/flutter_test.dart';

DocBlock p(String t) => DocBlock(id: 'x', kind: DocBlockKind.paragraph, text: t);
DocBlock h(String t) => DocBlock(id: 'x', kind: DocBlockKind.heading, text: t);
DocBlock k(String t, {bool done = false}) => DocBlock(id: 'x', kind: DocBlockKind.task, text: t, done: done);
NoteDocument doc(String title, List<DocBlock> blocks) => NoteDocument(id: 'n1', title: title, blocks: blocks);

List<(DocBlockKind, String, bool)> shape(NoteDocument d) => [for (final b in d.blocks) (b.kind, b.text, b.done)];

void main() {
  group('định dạng xuất', () {
    test('tiêu đề, đề mục, đoạn văn, việc (có/chưa xong) theo Markdown chuẩn', () {
      final md = noteToMarkdown(doc('Họp kế hoạch quý 4', [h('Mục tiêu'), p('Ra bản beta trước 15/12.'), k('Chốt phạm vi', done: true), k('Phân công')]));
      expect(md, '# Họp kế hoạch quý 4\n\n## Mục tiêu\n\nRa bản beta trước 15/12.\n\n- [x] Chốt phạm vi\n- [ ] Phân công\n');
    });

    test('có thẻ: dòng "> thẻ: ..." ngay sau tiêu đề; không có thẻ thì không có dòng đó', () {
      expect(noteToMarkdown(doc('A', [p('x')]), tags: ['kế-hoạch', 'retro']), '# A\n\n> thẻ: kế-hoạch, retro\n\nx\n');
      expect(noteToMarkdown(doc('A', [p('x')])), isNot(contains('thẻ:')));
    });

    test('ghi chú rỗng: chỉ có tiêu đề; tiêu đề rỗng thành "# " (không mất dòng)', () {
      expect(noteToMarkdown(doc('A', const [])), '# A\n');
      expect(noteToMarkdown(doc('', [p('x')])), startsWith('# \n'));
    });

    test('các việc liên tiếp nằm sát nhau (một danh sách), đoạn văn cách nhau một dòng trống', () {
      final md = noteToMarkdown(doc('A', [k('1'), k('2'), p('a'), p('b')]));
      expect(md, '# A\n\n- [ ] 1\n- [ ] 2\n\na\n\nb\n');
    });
  });

  group('thoát ký tự để đọc lại không nhầm kiểu khối', () {
    final tricky = <String>[
      '# không phải đề mục',
      '## cũng không',
      '- [ ] không phải việc',
      '- [x] không phải việc đã xong',
      '- gạch đầu dòng thường',
      '> trích dẫn',
      '1. danh sách có số',
      r'\ gạch chéo đầu dòng',
      'chữ có # ở giữa và - [ ] ở giữa',
      '*nhấn* và _gạch_ và `mã`',
      '顧客インタビュー #メモ',
      '🎯 emoji đầu dòng',
    ];
    for (final text in tricky) {
      test('đoạn văn "$text" khứ hồi đúng', () {
        final d = doc('T', [p(text), h(text), k(text, done: true)]);
        final back = markdownToNote(noteToMarkdown(d)).doc;
        expect(shape(back), shape(d));
      });
    }

    test('đoạn văn nhiều dòng (xuống dòng mềm) khứ hồi đúng, kể cả dòng trống bên trong', () {
      final d = doc('T', [p('dòng một\ndòng hai\n\ndòng bốn'), p('sau')]);
      expect(shape(markdownToNote(noteToMarkdown(d)).doc), shape(d));
    });

    test('tiêu đề có ký tự đặc biệt hoặc xuống dòng: xuống dòng thành khoảng trắng, còn lại giữ nguyên', () {
      expect(markdownToNote(noteToMarkdown(doc('# Tiêu đề: có # và \\', [p('x')]))).doc.title, '# Tiêu đề: có # và \\');
      expect(markdownToNote(noteToMarkdown(doc('Hai\ndòng', [p('x')]))).doc.title, 'Hai dòng');
    });
  });

  group('khứ hồi', () {
    test('ghi chú đầy đủ: tiêu đề, thứ tự khối, loại, trạng thái xong, thẻ', () {
      final d = doc('Họp 🎯', [h('A'), p('1'), k('v1', done: true), k('v2'), h('B'), p('顧客'), k('v3')]);
      final r = markdownToNote(noteToMarkdown(d, tags: ['a-b', '設計']));
      expect(r.doc.title, 'Họp 🎯');
      expect(shape(r.doc), shape(d));
      expect(r.tags, ['a-b', '設計']);
    });

    test('khối rỗng không được xuất (đoạn văn rỗng) nhưng việc rỗng thì giữ; còn lại không đổi', () {
      final d = doc('T', [p(''), p('a'), k(''), p('   '), p('b')]);
      expect(shape(markdownToNote(noteToMarkdown(d)).doc), [(DocBlockKind.paragraph, 'a', false), (DocBlockKind.task, '', false), (DocBlockKind.paragraph, 'b', false)]);
    });

    test('id khối do bộ đọc cấp: duy nhất và ổn định giữa hai lần đọc', () {
      final md = noteToMarkdown(doc('T', [p('a'), p('b'), h('c')]));
      final a = markdownToNote(md).doc.blocks.map((b) => b.id).toList();
      final b = markdownToNote(md).doc.blocks.map((b) => b.id).toList();
      expect(a.toSet().length, 3);
      expect(a, b);
    });
  });

  group('đọc Markdown viết tay (khoan dung)', () {
    test('kết thúc dòng CRLF, nhiều dòng trống, khoảng trắng thừa, việc viết hoa [X]', () {
      final r = markdownToNote('# Ghi chú\r\n\r\n\r\n## Mục\r\n\r\nNội dung   \r\n\r\n- [X] xong\r\n- [ ]   chưa\r\n');
      expect(r.doc.title, 'Ghi chú');
      expect(shape(r.doc), [(DocBlockKind.heading, 'Mục', false), (DocBlockKind.paragraph, 'Nội dung', false), (DocBlockKind.task, 'xong', true), (DocBlockKind.task, 'chưa', false)]);
    });

    test('không có tiêu đề cấp 1: tiêu đề rỗng, mọi dòng là nội dung; rác/rỗng không sập', () {
      expect(markdownToNote('chỉ có chữ').doc.title, '');
      expect(shape(markdownToNote('chỉ có chữ').doc), [(DocBlockKind.paragraph, 'chỉ có chữ', false)]);
      expect(markdownToNote('').doc.blocks, isEmpty);
      expect(markdownToNote('\n\n  \n').doc.blocks, isEmpty);
    });

    test('đề mục cấp 3 trở lên coi là đề mục (mất độ sâu, không mất chữ)', () {
      expect(shape(markdownToNote('# T\n\n### Phụ\n').doc), [(DocBlockKind.heading, 'Phụ', false)]);
    });
  });
}
