import 'dart:convert';

import 'package:best_note/data/export/markdown.dart';
import 'package:best_note/data/export/note_export.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:flutter_test/flutter_test.dart';

const doc = NoteDocument(id: 'n1', title: 'Họp kế hoạch quý 4', blocks: [
  DocBlock(id: 'a', kind: DocBlockKind.heading, text: 'Mục tiêu'),
  DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'Ra bản beta trước 15/12. 日本語UIの確認お願い'),
  DocBlock(id: 'c', kind: DocBlockKind.task, text: 'Gửi báo giá cho Kuma'),
  DocBlock(id: 'd', kind: DocBlockKind.task, text: 'Chốt phạm vi', done: true),
  DocBlock(id: 'e', kind: DocBlockKind.mono, text: 'flutter test\n--coverage'),
  DocBlock(id: 'f', kind: DocBlockKind.table, cells: [
    ['Hạng mục', 'Giá'],
    ['In ấn', '45.000'],
  ]),
]);

void main() {
  group('định dạng', () {
    test('đuôi và kiểu MIME', () {
      expect(NoteExportFormat.markdown.extension, 'md');
      expect(NoteExportFormat.text.extension, 'txt');
      expect(NoteExportFormat.pdf.extension, 'pdf');
      expect(NoteExportFormat.markdown.mimeType, 'text/markdown');
      expect(NoteExportFormat.text.mimeType, 'text/plain');
      expect(NoteExportFormat.pdf.mimeType, 'application/pdf');
    });
  });

  group('exportFileName', () {
    test('bỏ dấu tiếng Việt, khoảng trắng thành gạch nối, kèm đuôi', () {
      expect(exportFileName('Họp kế hoạch quý 4', NoteExportFormat.markdown), 'hop-ke-hoach-quy-4.md');
      expect(exportFileName('Đặng Thị  Hồng!!', NoteExportFormat.text), 'dang-thi-hong.txt');
    });
    test('giữ chữ Nhật, bỏ ký tự cấm trong tên tệp', () {
      expect(exportFileName('顧客インタビュー: 要約/2026', NoteExportFormat.markdown), '顧客インタビュー-要約-2026.md');
    });
    test('tiêu đề rỗng hoặc toàn ký tự lạ thì "ghi-chu"', () {
      expect(exportFileName('', NoteExportFormat.pdf), 'ghi-chu.pdf');
      expect(exportFileName('???***', NoteExportFormat.text), 'ghi-chu.txt');
    });
    test('quá dài thì cắt ở maxLength, không để gạch nối ở cuối', () {
      final name = exportFileName('a' * 50 + ' ' + 'b' * 50, NoteExportFormat.markdown, maxLength: 52);
      expect(name.endsWith('-.md'), isFalse);
      expect(name.length, lessThanOrEqualTo(52 + 3));
      expect(name.endsWith('.md'), isTrue);
    });
  });

  group('noteToPlainText', () {
    test('tiêu đề, thẻ, mỗi khối một dòng; việc có [ ]/[x]; bảng ngăn bằng tab; không có ký hiệu Markdown', () {
      final t = noteToPlainText(doc, tags: ['kế-hoạch', '設計']);
      final lines = t.split('\n');
      expect(lines.first, 'Họp kế hoạch quý 4');
      expect(t, contains('Thẻ: kế-hoạch, 設計'));
      expect(t, contains('Mục tiêu\n'));
      expect(t, contains('[ ] Gửi báo giá cho Kuma'));
      expect(t, contains('[x] Chốt phạm vi'));
      expect(t, contains('Hạng mục\tGiá'));
      expect(t, contains('In ấn\t45.000'));
      expect(t, isNot(contains('## ')));
      expect(t, isNot(contains('|')));
    });
    test('không có thẻ thì không có dòng Thẻ; ghi chú trống chỉ có tiêu đề', () {
      expect(noteToPlainText(doc), isNot(contains('Thẻ:')));
      expect(noteToPlainText(const NoteDocument(id: 'x', title: 'Chỉ tiêu đề', blocks: [])).trim(), 'Chỉ tiêu đề');
    });
  });

  group('exportNote', () {
    test('Markdown: nội dung là noteToMarkdown, tên tệp từ tiêu đề, byte UTF-8', () {
      final e = exportNote(doc, tags: ['kế-hoạch'], format: NoteExportFormat.markdown)!;
      expect(e.fileName, 'hop-ke-hoach-quy-4.md');
      expect(e.mimeType, 'text/markdown');
      expect(utf8.decode(e.bytes), noteToMarkdown(doc, tags: ['kế-hoạch']));
      expect(e.size, e.bytes.length);
    });

    test('XUẤT VÒNG TRÒN: xuất Markdown rồi đọc lại bằng bộ đọc Markdown giữ nguyên tiêu đề, thẻ, kiểu khối, chữ, việc xong, bảng', () {
      final e = exportNote(doc, tags: ['kế-hoạch', '設計'], format: NoteExportFormat.markdown)!;
      final back = markdownToNote(utf8.decode(e.bytes));
      expect(back.doc.title, doc.title);
      expect(back.tags, ['kế-hoạch', '設計']);
      expect([for (final b in back.doc.blocks) (b.kind, b.text, b.done)], [for (final b in doc.blocks) (b.kind, b.text, b.done)]);
      expect(back.doc.blocks.last.cells, doc.blocks.last.cells);
    });

    test('Văn bản: nội dung là noteToPlainText, đuôi .txt', () {
      final e = exportNote(doc, format: NoteExportFormat.text)!;
      expect(e.fileName, 'hop-ke-hoach-quy-4.txt');
      expect(utf8.decode(e.bytes), noteToPlainText(doc));
    });

    test('PDF cần bộ dựng PDF: chưa có thì null (giao diện báo chưa khả dụng)', () {
      expect(exportNote(doc, format: NoteExportFormat.pdf), isNull);
    });

    test('ghi chú chỉ có tiêu đề vẫn xuất được; ký tự đặc biệt/emoji không hỏng', () {
      const d = NoteDocument(id: 'x', title: 'Vui 😀 *đậm* | cột', blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: '# không phải tiêu đề 😀')]);
      final md = exportNote(d, format: NoteExportFormat.markdown)!;
      final back = markdownToNote(utf8.decode(md.bytes));
      expect(back.doc.title, d.title);
      expect(back.doc.blocks.single.text, '# không phải tiêu đề 😀');
    });
  });
}
