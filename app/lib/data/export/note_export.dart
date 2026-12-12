// Xuất một ghi chú ra tệp (SCR-NOTE-EXPORT, Gói WP-05). Logic thuần, chạy trên máy (dùng được khi ngoại tuyến).
import 'dart:convert';
import 'dart:typed_data';

import '../../core/utils/text_fold.dart';
import '../models/note_document.dart';
import 'markdown.dart';

enum NoteExportFormat { markdown, text, pdf }

extension NoteExportFormatInfo on NoteExportFormat {
  String get extension => switch (this) { NoteExportFormat.markdown => 'md', NoteExportFormat.text => 'txt', NoteExportFormat.pdf => 'pdf' };
  String get mimeType => switch (this) { NoteExportFormat.markdown => 'text/markdown', NoteExportFormat.text => 'text/plain', NoteExportFormat.pdf => 'application/pdf' };
}

class ExportedNote {
  const ExportedNote({required this.fileName, required this.bytes, required this.mimeType});
  final String fileName, mimeType;
  final Uint8List bytes;
  int get size => bytes.length;
}

/// Tên tệp từ tiêu đề: bỏ dấu tiếng Việt, ký tự lạ thành "-", tối đa [maxLength] ký tự (không cắt giữa chữ), rỗng thì "ghi-chu"; kèm đuôi theo định dạng.
String exportFileName(String title, NoteExportFormat format, {int maxLength = 60}) {
  var slug = foldText(title.trim()).text.replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), '-').replaceAll(RegExp(r'^-+|-+$'), '');
  if (slug.length > maxLength) slug = slug.substring(0, maxLength).replaceAll(RegExp(r'-+$'), '');
  if (slug.isEmpty) slug = 'ghi-chu';
  return '$slug.${format.extension}';
}

/// Văn bản thuần: tiêu đề, dòng "Thẻ: a, b" (nếu có), rồi từng khối một dòng; việc là `[ ] việc` / `[x] việc`, bảng là các hàng ngăn bằng tab.
String noteToPlainText(NoteDocument doc, {List<String> tags = const []}) {
  final out = <String>[doc.title];
  if (tags.isNotEmpty) out.add('Thẻ: ${tags.join(', ')}');
  final blocks = <String>[];
  for (final b in doc.blocks) {
    switch (b.kind) {
      case DocBlockKind.task:
        blocks.add('[${b.done ? 'x' : ' '}] ${b.text}');
      case DocBlockKind.table:
        for (final row in b.cells) {
          blocks.add(row.join('\t'));
        }
      default:
        if (b.text.isNotEmpty) blocks.add(b.text);
    }
  }
  if (blocks.isNotEmpty) out..add('')..addAll(blocks);
  return '${out.join('\n')}\n';
}

/// Tạo nội dung tệp. PDF cần bộ dựng PDF (chưa có ở bản này) nên trả null.
ExportedNote? exportNote(NoteDocument doc, {List<String> tags = const [], required NoteExportFormat format}) {
  final String text;
  switch (format) {
    case NoteExportFormat.markdown:
      text = noteToMarkdown(doc, tags: tags);
    case NoteExportFormat.text:
      text = noteToPlainText(doc, tags: tags);
    case NoteExportFormat.pdf:
      return null;
  }
  return ExportedNote(fileName: exportFileName(doc.title, format), bytes: Uint8List.fromList(utf8.encode(text)), mimeType: format.mimeType);
}
