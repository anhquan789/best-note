import 'package:best_note/data/export/markdown.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:flutter_test/flutter_test.dart';

NoteDocument doc(List<DocBlock> blocks, {String title = 'T'}) => NoteDocument(id: 'n1', title: title, blocks: blocks);
DocBlock table(List<List<String>> cells, {bool header = true}) => DocBlock(id: 'x', kind: DocBlockKind.table, cells: cells, headerRow: header);

/// Xuất/đọc Markdown với kiểu chữ (tiêu đề phụ, mono), tô sáng và bảng.
void main() {
  group('xuất', () {
    test('tiêu đề phụ thành "### ", mono thành khối mã rào ```', () {
      final md = noteToMarkdown(doc(const [
        DocBlock(id: 'a', kind: DocBlockKind.subheading, text: 'Ưu tiên'),
        DocBlock(id: 'b', kind: DocBlockKind.mono, text: 'flutter test --coverage'),
      ]));
      expect(md, '# T\n\n### Ưu tiên\n\n```\nflutter test --coverage\n```\n');
    });

    test('mono nhiều dòng giữ nguyên dòng; chứa ``` thì dùng rào dài hơn', () {
      final md = noteToMarkdown(doc(const [DocBlock(id: 'b', kind: DocBlockKind.mono, text: 'a\n```\nb')]));
      expect(md, '# T\n\n````\na\n```\nb\n````\n');
    });

    test('khối rỗng (tiêu đề phụ, mono) không được xuất', () {
      expect(noteToMarkdown(doc(const [DocBlock(id: 'a', kind: DocBlockKind.subheading), DocBlock(id: 'b', kind: DocBlockKind.mono, text: '  ')])), '# T\n');
    });

    test('bảng thành bảng Markdown sau một dòng trống; bảng rỗng hoàn toàn vẫn xuất khung', () {
      final md = noteToMarkdown(doc([
        table([
          ['Hạng mục', 'Giá'],
          ['In ấn', '45.000'],
        ]),
      ]));
      expect(md, '# T\n\n| Hạng mục | Giá |\n| --- | --- |\n| In ấn | 45.000 |\n');
    });

    test('việc đứng sau bảng bắt đầu danh sách mới (cách một dòng trống)', () {
      final md = noteToMarkdown(doc([
        table([
          ['a'],
        ]),
        const DocBlock(id: 'k', kind: DocBlockKind.task, text: 'Việc'),
      ]));
      expect(md, '# T\n\n| a |\n| --- |\n\n- [ ] Việc\n');
    });

    test('tô sáng không có cú pháp Markdown chuẩn: văn bản vẫn xuất đủ, không kèm ký hiệu lạ', () {
      final md = noteToMarkdown(doc(const [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'Quan trọng', highlight: 2)]));
      expect(md, '# T\n\nQuan trọng\n');
    });
  });

  group('đọc', () {
    test('bảng Markdown thành khối bảng (hàng đầu là tiêu đề)', () {
      final d = markdownToNote('# T\n\n| Hạng mục | Giá |\n| --- | --- |\n| In ấn | 45.000 |\n').doc;
      final b = d.blocks.single;
      expect(b.kind, DocBlockKind.table);
      expect(b.cells, [
        ['Hạng mục', 'Giá'],
        ['In ấn', '45.000'],
      ]);
      expect(b.headerRow, isTrue);
    });

    test('khối mã rào thành mono, giữ dòng và nội dung giống Markdown (kể cả dòng giống tiêu đề)', () {
      final d = markdownToNote('# T\n\n```\n# không phải tiêu đề\n- [ ] không phải việc\n\nsau dòng trống\n```\n\nĐoạn sau\n').doc;
      expect([for (final b in d.blocks) (b.kind, b.text)], [(DocBlockKind.mono, '# không phải tiêu đề\n- [ ] không phải việc\n\nsau dòng trống'), (DocBlockKind.paragraph, 'Đoạn sau')]);
    });

    test('khối mã không đóng: lấy hết phần còn lại (không mất chữ)', () {
      final d = markdownToNote('# T\n\n```\nchưa đóng\nvẫn là mã\n').doc;
      expect(d.blocks.single.kind, DocBlockKind.mono);
      expect(d.blocks.single.text, 'chưa đóng\nvẫn là mã');
    });

    test('"###" vẫn đọc thành tiêu đề như trước (khoan dung với Markdown viết tay)', () {
      expect(markdownToNote('# T\n\n### Phụ\n').doc.blocks.single.kind, DocBlockKind.heading);
    });

    test('dòng có dấu | nhưng không có dòng phân cách: vẫn là đoạn văn', () {
      final d = markdownToNote('# T\n\na | b | c\n').doc;
      expect(d.blocks.single.kind, DocBlockKind.paragraph);
      expect(d.blocks.single.text, 'a | b | c');
    });

    test('hàng thiếu/thừa ô được chuẩn hóa thành hình chữ nhật', () {
      final d = markdownToNote('# T\n\n| a | b |\n| --- | --- |\n| 1 |\n| 1 | 2 | 3 |\n').doc;
      final cells = d.blocks.single.cells;
      expect(cells.map((r) => r.length).toSet(), {2});
      expect(cells[1], ['1', '']);
      expect(cells[2], ['1', '2']);
    });
  });

  group('khứ hồi', () {
    test('bảng (kể cả | thoát) và mono giữ nguyên; tiêu đề phụ về tiêu đề (đã nêu trong tài liệu)', () {
      final original = doc([
        const DocBlock(id: 'a', kind: DocBlockKind.mono, text: 'x = 1\ny = 2'),
        table([
          ['a|b', 'c'],
          ['', 'd'],
        ]),
        const DocBlock(id: 'c', kind: DocBlockKind.paragraph, text: 'Hết'),
      ]);
      final back = markdownToNote(noteToMarkdown(original)).doc;
      expect(back.blocks[0].kind, DocBlockKind.mono);
      expect(back.blocks[0].text, 'x = 1\ny = 2');
      expect(back.blocks[1].cells, [
        ['a|b', 'c'],
        ['', 'd'],
      ]);
      expect(back.blocks[2].text, 'Hết');
    });
  });
}
