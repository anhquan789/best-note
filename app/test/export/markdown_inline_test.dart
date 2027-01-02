import 'dart:convert';

import 'package:best_note/core/utils/inline_spans.dart';
import 'package:best_note/data/export/markdown.dart';
import 'package:best_note/data/export/note_export.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:flutter_test/flutter_test.dart';

const b = styleBold, i = styleItalic, u = styleUnderline;

NoteDocument doc(List<DocBlock> blocks) => NoteDocument(id: 'n', title: 'Ghi chú', blocks: blocks);

/// Q121: xuất/nhập Markdown giữ định dạng chữ trong dòng (đậm, nghiêng, gạch chân).
void main() {
  test('đoạn văn, việc, tiêu đề, tiêu đề phụ xuất dấu định dạng', () {
    final md = noteToMarkdown(doc([
      const DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'Mục tiêu: ra bản beta', spans: [StyleSpan(0, 8, b), StyleSpan(10, 12, i)]),
      const DocBlock(id: 'b', kind: DocBlockKind.task, text: 'Gửi báo giá', spans: [StyleSpan(0, 3, u)]),
      const DocBlock(id: 'c', kind: DocBlockKind.heading, text: 'Chương trình', spans: [StyleSpan(0, 12, b)]),
      const DocBlock(id: 'd', kind: DocBlockKind.subheading, text: 'Phụ', spans: [StyleSpan(0, 3, i)]),
    ]));
    expect(md, contains('**Mục tiêu**: *ra* bản beta'));
    expect(md, contains('- [ ] <u>Gửi</u> báo giá'));
    expect(md, contains('## **Chương trình**'));
    expect(md, contains('### *Phụ*'));
  });

  test('vòng đi vòng về: chữ và định dạng giữ nguyên, kể cả đoạn nhiều dòng và định dạng ở đầu dòng', () {
    final d = doc([
      const DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'dòng một đậm\nđầu dòng nghiêng rồi thường', spans: [StyleSpan(0, 8, b), StyleSpan(13, 21, i)]),
      const DocBlock(id: 'b', kind: DocBlockKind.task, text: 'việc gạch chân', spans: [StyleSpan(5, 14, u)]),
      const DocBlock(id: 'c', kind: DocBlockKind.paragraph, text: '日本語のテキスト', spans: [StyleSpan(0, 3, b | u)]),
    ]);
    final back = markdownToNote(noteToMarkdown(d)).doc;
    expect([for (final x in back.blocks) x.text], [for (final x in d.blocks) x.text]);
    expect([for (final x in back.blocks) x.spans], [for (final x in d.blocks) x.spans]);
    expect([for (final x in back.blocks) x.kind], [for (final x in d.blocks) x.kind]);
  });

  test('chữ thường có dấu * < \\ vẫn đọc lại đúng, không thành định dạng', () {
    final d = doc([
      const DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'giá 5 * 3 = 15 và a*b*c'),
      const DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: '*bắt đầu bằng sao* và <u>thẻ</u> và C:\\temp'),
    ]);
    final back = markdownToNote(noteToMarkdown(d)).doc;
    expect([for (final x in back.blocks) x.text], [for (final x in d.blocks) x.text]);
    expect(back.blocks.every((x) => x.spans.isEmpty), isTrue);
  });

  test('ghi chú cũ không có định dạng xuất như trước (không thêm dấu)', () {
    final md = noteToMarkdown(doc([const DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'Họp kế hoạch quý 4')]));
    expect(md, contains('\nHọp kế hoạch quý 4\n'));
    expect(md, isNot(contains('*')));
  });

  test('xuất tệp .md giữ định dạng; xuất .txt chỉ có chữ', () {
    final d = doc([const DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'đậm và thường', spans: [StyleSpan(0, 3, b)])]);
    final md = utf8.decode(exportNote(d, format: NoteExportFormat.markdown)!.bytes);
    expect(md, contains('**đậm**'));
    final txt = utf8.decode(exportNote(d, format: NoteExportFormat.text)!.bytes);
    expect(txt, isNot(contains('*')));
    expect(txt, contains('đậm và thường'));
  });
}
