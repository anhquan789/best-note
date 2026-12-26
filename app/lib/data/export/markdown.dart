import '../../core/utils/inline_spans.dart';
import '../../core/utils/note_table.dart';
import '../models/note_document.dart';

/// Ghi chú đọc từ Markdown: nội dung và các thẻ (tên đã chuẩn hóa).
class MarkdownNote {
  const MarkdownNote(this.doc, this.tags);
  final NoteDocument doc;
  final List<String> tags;
}

// `*` đầu dòng chỉ cần thoát khi là gạch đầu dòng (`* a`) hoặc đường kẻ (`***`); `**đậm**` ở đầu dòng thì giữ nguyên.
final _needsEscape = RegExp(r'^(\\|#|>|-|\+|\*(\s|$)|(\*\s*){3,}$|\||`{3,}|\d+[.)](\s|$))');
final _task = RegExp(r'^- \[( |x|X)\](?:\s(.*))?$');
final _heading = RegExp(r'^#{2,}\s*(.*)$');

final _fence = RegExp(r'^(`{3,})[^`]*$');
final _tableSep = RegExp(r'^\|?\s*:?-{3,}:?\s*(\|\s*:?-{3,}:?\s*)*\|?$');

bool _isTableRow(String line) => line.trimLeft().startsWith('|') && line.trimRight().endsWith('|') && line.trim().length > 1;

/// Tách ô của một hàng bảng: bỏ `|` đầu/cuối, `\|` là ký tự `|` trong ô.
List<String> _splitRow(String line) {
  final s = line.trim();
  final inner = s.substring(1, s.length - 1);
  final cells = <String>[];
  final cur = StringBuffer();
  for (var k = 0; k < inner.length; k++) {
    final ch = inner[k];
    if (ch == r'\' && k + 1 < inner.length && inner[k + 1] == '|') {
      cur.write('|');
      k++;
    } else if (ch == '|') {
      cells.add(cur.toString().trim());
      cur.clear();
    } else {
      cur.write(ch);
    }
  }
  cells.add(cur.toString().trim());
  return cells;
}

String _oneLine(String s) => s.replaceAll(RegExp(r'\s*[\r\n]+\s*'), ' ').trim();

/// Một dòng của đoạn văn: dòng rỗng thành "\" (giữ chỗ), dòng bắt đầu bằng ký hiệu Markdown được thêm "\" để đọc lại không nhầm kiểu khối.
String _encodeLine(String line) => line.isEmpty ? r'\' : (_needsEscape.hasMatch(line) ? '\\$line' : line);

String _decodeLine(String line) => line == r'\' ? '' : (line.startsWith(r'\') ? line.substring(1) : line);

/// Chữ của khối kèm định dạng trong dòng: `**đậm**`, `*nghiêng*`, `<u>gạch chân</u>`; `\\`, `*`, `<` trong chữ được thoát (đọc lại đúng bằng [markdownToInline]).
String _inline(DocBlock b) => inlineToMarkdown(b.text, b.spans);

/// Xuất ghi chú sang Markdown: `# tiêu đề`, tùy chọn `> thẻ: a, b`, đề mục `## ...`, tiêu đề phụ `### ...`, khối mã rào ```, bảng `| a | b |`,
/// đoạn văn, việc `- [ ]`/`- [x]`. Định dạng trong dòng (đậm, nghiêng, gạch chân) được giữ. Tô sáng không có cú pháp Markdown chuẩn nên chỉ xuất chữ.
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
        out.write('- [${b.done ? 'x' : ' '}] ${_oneLine(_inline(b))}\n'.replaceFirst(RegExp(r' \n$'), '\n'));
        prevTask = true;
        continue;
      case DocBlockKind.heading:
        if (text.isEmpty) continue;
        out.write('\n## ${_oneLine(_inline(b))}\n');
      case DocBlockKind.paragraph:
        if (text.isEmpty) continue;
        final lines = _inline(b).trim().split(RegExp(r'\r\n|\r|\n'));
        out.write('\n');
        for (var i = 0; i < lines.length; i++) {
          out.write(_encodeLine(lines[i].trimRight()));
          out.write(i < lines.length - 1 ? '  \n' : '\n');
        }
      case DocBlockKind.subheading:
        if (text.isEmpty) continue;
        out.write('\n### ${_oneLine(_inline(b))}\n');
      case DocBlockKind.mono:
        if (text.isEmpty) continue;
        // Rào dài hơn mọi chuỗi ``` trong nội dung để khối mã không bị đóng sớm.
        final longest = RegExp('`+').allMatches(b.text).fold<int>(0, (m, x) => x.end - x.start > m ? x.end - x.start : m);
        final fence = '`' * (longest >= 3 ? longest + 1 : 3);
        out.write('\n$fence\n${b.text.replaceAll(RegExp(r'\s+$'), '')}\n$fence\n');
      case DocBlockKind.table:
        if (b.cells.isEmpty) continue;
        out.write('\n${tableToMarkdown(b.cells, header: b.headerRow)}\n');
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
  void add(DocBlockKind kind, String md, {bool done = false}) {
    final r = markdownToInline(md);
    blocks.add(DocBlock(id: 'b${blocks.length + 1}', kind: kind, text: r.text, done: done, spans: r.spans));
  }

  void addMono(String code) => blocks.add(DocBlock(id: 'b${blocks.length + 1}', kind: DocBlockKind.mono, text: code));
  void addTable(List<List<String>> cells) {
    var header = true;
    var rows = cells;
    // Hàng tiêu đề toàn khoảng trắng là hàng giữ chỗ do bảng "không có hàng tiêu đề" sinh ra: bỏ và đặt cờ.
    if (rows.length > 1 && rows.first.every((c) => c.isEmpty)) {
      header = false;
      rows = rows.sublist(1);
    }
    blocks.add(DocBlock(id: 'b${blocks.length + 1}', kind: DocBlockKind.table, cells: tableCellsFromJson(rows), headerRow: header));
  }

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
    final fence = _fence.firstMatch(line.trimRight());
    if (fence != null) {
      flush();
      final ticks = fence.group(1)!.length;
      final body = <String>[];
      for (i++; i < lines.length; i++) {
        final l = lines[i].trimRight();
        final close = RegExp('^`{$ticks,}\\s*\$').hasMatch(l);
        if (close) break;
        body.add(lines[i].trimRight());
      }
      final code = body.join('\n').replaceAll(RegExp(r'\s+$'), '');
      if (code.trim().isNotEmpty) addMono(code);
      continue;
    }
    if (_isTableRow(line) && i + 1 < lines.length && _tableSep.hasMatch(lines[i + 1].trim())) {
      flush();
      final width = _splitRow(line).length;
      final rows = <List<String>>[_splitRow(line)];
      for (i += 2; i < lines.length && _isTableRow(lines[i]); i++) {
        rows.add(_splitRow(lines[i]));
      }
      i--;
      addTable([for (final r in rows) [...r.take(width), ...List<String>.filled(r.length >= width ? 0 : width - r.length, '')]]);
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
