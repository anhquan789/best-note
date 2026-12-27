import 'dart:typed_data';

import 'import_limits.dart';
import 'json_export.dart';
import 'workspace_archive.dart';
import 'zip_store.dart';

/// Phần việc thuần của màn xuất (không chạm DB hay giao diện), để chạy được ở isolate khác khi dữ liệu lớn (Q352).
typedef ExportJob = ({WorkspaceExport data, ExportInclude include, ExportFormat format, Set<String> hidden});

/// Dung lượng ước tính và phần bộ nhập sẽ không nhận, tính từ cùng một lượt đọc.
typedef ExportAnalysis = ({int bytes, List<ImportLimitIssue> issues});

ExportAnalysis analyzeExport(ExportJob j) => (
      bytes: estimateArchiveBytes(buildArchive(j.data, include: j.include, format: j.format, hiddenNoteIds: j.hidden)),
      issues: importLimitIssues(j.data, include: j.include, format: j.format, hiddenNoteIds: j.hidden),
    );

Uint8List zipExport(ExportJob j) => zipStore(buildArchive(j.data, include: j.include, format: j.format, hiddenNoteIds: j.hidden));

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
