import 'dart:typed_data';

import '../import/note_import.dart' show maxImportUnzippedBytes;
import 'import_limits.dart';
import 'json_export.dart';
import 'workspace_archive.dart';
import 'zip_store.dart';

/// Phần việc thuần của màn xuất (không chạm DB hay giao diện), để chạy được ở isolate khác khi dữ liệu lớn (Q352).
typedef ExportJob = ({WorkspaceExport data, ExportInclude include, ExportFormat format, Set<String> hidden});

/// Dung lượng ước tính và phần bộ nhập sẽ không nhận, tính từ cùng một lượt đọc.
typedef ExportAnalysis = ({int bytes, List<ImportLimitIssue> issues});

ExportAnalysis analyzeExport(ExportJob j) {
  final files = buildArchive(j.data, include: j.include, format: j.format, hiddenNoteIds: j.hidden);
  // Bộ nhập chỉ giải nén du-lieu.json nếu có, không thì mọi tệp Markdown; phần đó không được quá trần.
  var unzipped = 0;
  for (final f in files) {
    if (j.format == ExportFormat.readable ? f.path.endsWith('.md') && !f.path.startsWith('thung-rac/') : f.path == 'du-lieu.json') unzipped += f.bytes.length;
  }
  return (
    // Dung lượng là cỡ tệp thật (đã nén) vì trần 50 MB của bộ nhập tính trên tệp.
    bytes: zipCompressed(files).length,
    issues: [
      ...importLimitIssues(j.data, include: j.include, format: j.format, hiddenNoteIds: j.hidden),
      if (unzipped > maxImportUnzippedBytes) ImportLimitIssue(ImportLimit.unzipped, (unzipped / (1024 * 1024)).ceil(), maxImportUnzippedBytes ~/ (1024 * 1024)),
    ],
  );
}

Uint8List zipExport(ExportJob j) => zipCompressed(buildArchive(j.data, include: j.include, format: j.format, hiddenNoteIds: j.hidden));

/// Từ mức này (số mục, hoặc số ký tự nội dung ghi chú) thì làm ở isolate khác; nhỏ hơn thì gửi dữ liệu đi còn tốn hơn làm tại chỗ.
const exportOffloadItems = 500, exportOffloadChars = 200 * 1024;

bool isLargeExport(WorkspaceExport e) {
  if (e.notes.length + e.events.length + e.tasks.length > exportOffloadItems) return true;
  var chars = 0;
  for (final n in e.notes) {
    for (final b in n.doc.blocks) {
      chars += b.text.length;
      for (final row in b.cells) {
        for (final cell in row) {
          chars += cell.length;
        }
      }
    }
    if (chars > exportOffloadChars) return true;
  }
  return false;
}
