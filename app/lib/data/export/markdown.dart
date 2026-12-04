import '../models/note_document.dart';

/// Ghi chú đọc từ Markdown: nội dung và các thẻ (tên đã chuẩn hóa).
class MarkdownNote {
  const MarkdownNote(this.doc, this.tags);
  final NoteDocument doc;
  final List<String> tags;
}

final _needsEscape = RegExp(r'^(\\|#|>|-|\+|\*|\d+[.)](\s|$))');
final _task = RegExp(r'^- \[( |x|X)\](?:\s(.*))?$');
final _heading = RegExp(r'^#{2,}\s*(.*)$');

String _oneLine(String s) => s.replaceAll(RegExp(r'\s*[\r\n]+\s*'), ' ').trim();

/// Một dòng của đoạn văn: dòng rỗng thành "\" (giữ chỗ), dòng bắt đầu bằng ký hiệu Markdown được thêm "\" để đọc lại không nhầm kiểu khối.
String _encodeLine(String line) => line.isEmpty ? r'\' : (_needsEscape.hasMatch(line) ? '\\$line' : line);

String _decodeLine(String line) => line == r'\' ? '' : (line.startsWith(r'\') ? line.substring(1) : line);

/// Xuất ghi chú sang Markdown: `# tiêu đề`, tùy chọn `> thẻ: a, b`, đề mục `## ...`, đoạn văn, việc `- [ ]`/`- [x]`.
/// Đoạn văn rỗng không được xuất; đoạn nhiều dòng dùng ngắt dòng cứng (hai khoảng trắng cuối dòng).
String noteToMarkdown(NoteDocument doc, {List<String> tags = const []}) {
  final out = StringBuffer('# ${_oneLine(doc.title)}\n');
  if (tags.isNotEmpty) out.write('\n> thẻ: ${tags.join(', ')}\n');
  var prevTask = false;
  for (final b in doc.blocks) {
    final text = b.text.trim();
    switch (b.kind) {
      case DocBlockKind.task:
        if (!prevTask) out.write('\n');
        out.write('- [${b.done ? 'x' : ' '}] ${_oneLine(b.text)}\n'.replaceFirst(RegExp(r' \n$'), '\n'));
        prevTask = true;
        continue;
      case DocBlockKind.heading:
        if (text.isEmpty) continue;
        out.write('\n## ${_oneLine(b.text)}\n');
      case DocBlockKind.paragraph:
        if (text.isEmpty) continue;
        final lines = text.split(RegExp(r'\r\n|\r|\n'));
        out.write('\n');
        for (var i = 0; i < lines.length; i++) {
          out.write(_encodeLine(lines[i].trimRight()));
          out.write(i < lines.length - 1 ? '  \n' : '\n');
        }
      case DocBlockKind.subheading || DocBlockKind.mono || DocBlockKind.table:
        break;
    }
    prevTask = false;
  }
  return out.toString();
}

/// Đọc Markdown (do [noteToMarkdown] sinh ra hoặc viết tay): khoan dung với CRLF, dòng trống thừa, `[X]`, đề mục cấp 3+.
/// Khối nhận id `b1`, `b2`… (ổn định giữa các lần đọc).
MarkdownNote markdownToNote(String md, {String id = ''}) {
  final lines = md.split(RegExp(r'\r\n|\r|\n'));
  var i = 0;
  while (i < lines.length && lines[i].trim().isEmpty) {
    i++;
  }
  var title = '';
  if (i < lines.length && (lines[i].startsWith('# ') || lines[i].trim() == '#')) {
    title = lines[i].substring(1).trim();
    i++;
  }
  final tags = <String>[];
  var j = i;
  while (j < lines.length && lines[j].trim().isEmpty) {
    j++;
  }
  if (j < lines.length && lines[j].startsWith('> thẻ:')) {
    tags.addAll(lines[j].substring('> thẻ:'.length).split(',').map((t) => t.trim()).where((t) => t.isNotEmpty));
    i = j + 1;
  }

  final blocks = <DocBlock>[];
  void add(DocBlockKind kind, String text, {bool done = false}) => blocks.add(DocBlock(id: 'b${blocks.length + 1}', kind: kind, text: text, done: done));

  final para = <String>[];
  void flush() {
    if (para.isEmpty) return;
    final sb = StringBuffer();
    for (var k = 0; k < para.length; k++) {
      final raw = para[k];
      final hard = raw.endsWith('  ');
      sb.write(_decodeLine(raw.trimRight()));
      if (k < para.length - 1) sb.write(hard ? '\n' : ' ');
    }
    final text = sb.toString();
    if (text.trim().isNotEmpty) add(DocBlockKind.paragraph, text);
    para.clear();
  }

  for (; i < lines.length; i++) {
    final line = lines[i];
    if (line.trim().isEmpty) {
      flush();
      continue;
    }
    final t = _task.firstMatch(line.trimRight());
    if (t != null) {
      flush();
      add(DocBlockKind.task, (t.group(2) ?? '').trim(), done: t.group(1) != ' ');
      continue;
    }
    final h = _heading.firstMatch(line.trimRight());
    if (h != null) {
      flush();
      add(DocBlockKind.heading, h.group(1)!.trim());
      continue;
    }
    para.add(line);
  }
  flush();
  return MarkdownNote(NoteDocument(id: id, title: title, blocks: blocks), tags);
}
