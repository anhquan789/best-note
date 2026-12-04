// Xuất một ghi chú ra tệp (SCR-NOTE-EXPORT, Gói WP-05). Logic thuần, chạy trên máy (dùng được khi ngoại tuyến).
import 'dart:typed_data';

import '../models/note_document.dart';

enum NoteExportFormat { markdown, text, pdf }

extension NoteExportFormatInfo on NoteExportFormat {
  String get extension => '';
  String get mimeType => '';
}

class ExportedNote {
  const ExportedNote({required this.fileName, required this.bytes, required this.mimeType});
  final String fileName, mimeType;
  final Uint8List bytes;
  int get size => 0;
}

/// Tên tệp từ tiêu đề: bỏ dấu tiếng Việt, ký tự lạ thành "-", tối đa [maxLength] ký tự (không cắt giữa chữ), rỗng thì "ghi-chu"; kèm đuôi theo định dạng.
String exportFileName(String title, NoteExportFormat format, {int maxLength = 60}) => '';

/// Văn bản thuần: tiêu đề, dòng "Thẻ: a, b" (nếu có), rồi từng khối một dòng; việc là `[ ] việc` / `[x] việc`, bảng là các hàng ngăn bằng tab.
String noteToPlainText(NoteDocument doc, {List<String> tags = const []}) => '';

/// Tạo nội dung tệp. PDF cần bộ dựng PDF (chưa có ở bản này) nên trả null.
ExportedNote? exportNote(NoteDocument doc, {List<String> tags = const [], required NoteExportFormat format}) => null;
