import 'json_export.dart';
import 'workspace_archive.dart';

/// Phần của bản xuất vượt mức bộ nhập nhận (Q345).
enum ImportLimit { notes, events, tasks, templates, zipEntries, hugeNotes }

/// [count] mục so với mức [max]; riêng [ImportLimit.hugeNotes] thì [max] là số KB mỗi ghi chú.
class ImportLimitIssue {
  const ImportLimitIssue(this.limit, this.count, this.max);
  final ImportLimit limit;
  final int count, max;
}

/// Kiểm trước khi xuất: phần nào của gói sẽ tạo ra mà bộ nhập không nhận.
List<ImportLimitIssue> importLimitIssues(WorkspaceExport e, {required ExportInclude include, required ExportFormat format, Set<String> hiddenNoteIds = const {}}) => const [];
