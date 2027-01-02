import '../db/note_record.dart';
import '../firebase/firestore_remote_gateway.dart' show FirestoreRemoteGateway;
import '../import/note_import.dart';
import 'json_export.dart';
import 'markdown.dart';
import 'workspace_archive.dart';

/// Phần của bản xuất vượt mức bộ nhập nhận (Q345).
enum ImportLimit { notes, events, tasks, templates, zipEntries, hugeNotes, unzipped }

/// [count] mục so với mức [max]; riêng [ImportLimit.hugeNotes] thì [max] là số KB mỗi ghi chú.
class ImportLimitIssue {
  const ImportLimitIssue(this.limit, this.count, this.max);
  final ImportLimit limit;
  final int count, max;
}

/// Bản Markdown đọc lại thành khối có thể dài hơn hay ngắn hơn bản gốc một chút, nên ghi chú lớn từ mức này được đo đúng như bộ nhập.
const _roundTripFrom = FirestoreRemoteGateway.noteMaxBytes ~/ 2;

bool _tooBig(NoteRecord n, {required bool markdown, required Map<String, String> tagName}) {
  var size = importedNoteBytes(n.doc.title, n.doc.blocks);
  if (markdown && size > _roundTripFrom) {
    final read = markdownToNote(noteToMarkdown(n.doc, tags: [for (final id in n.tagIds) ?tagName[id]])).doc;
    size = importedNoteBytes(read.title.isEmpty ? n.doc.title : read.title, read.blocks);
  }
  return size > FirestoreRemoteGateway.noteMaxBytes;
}

/// Kiểm trước khi xuất: phần nào của gói sắp tạo mà bộ nhập không nhận. Cùng hằng số với bộ nhập. Dung lượng tệp (50 MB) kiểm riêng
/// bằng số ước tính.
List<ImportLimitIssue> importLimitIssues(WorkspaceExport e, {required ExportInclude include, required ExportFormat format, Set<String> hiddenNoteIds = const {}}) {
  // Gói "chỉ đọc được" không có du-lieu.json: bộ nhập chỉ đọc các tệp Markdown, không đọc lịch, việc, mẫu.
  final json = format != ExportFormat.readable;
  final notes = include.notes ? e.notes : const <NoteRecord>[];
  final tagName = {for (final t in e.tags) t.id: t.name};
  var imported = 0, huge = 0;
  for (final n in notes) {
    // Thùng rác và ghi chú bị che thì bộ nhập bỏ qua.
    if (n.isTrashed || hiddenNoteIds.contains(n.id) || (n.doc.title == lockedNoteTitle && n.doc.blocks.isEmpty)) continue;
    if (_tooBig(n, markdown: !json, tagName: tagName)) {
      huge++;
    } else {
      imported++;
    }
  }
  final events = include.events ? e.events.length : 0;
  // Số tệp trong gói (xem buildArchive): mỗi ghi chú một .md, lịch .ics, du-lieu.json và tệp hướng dẫn.
  final entries = 1 + (format != ExportFormat.json ? notes.length + (events > 0 ? 1 : 0) : 0) + (json ? 1 : 0);
  return [
    if (imported > maxImportNotes) ImportLimitIssue(ImportLimit.notes, imported, maxImportNotes),
    if (json && events > maxImportEvents) ImportLimitIssue(ImportLimit.events, events, maxImportEvents),
    if (json && e.tasks.length > maxImportTasks) ImportLimitIssue(ImportLimit.tasks, e.tasks.length, maxImportTasks),
    if (json && e.templates.length > maxImportTemplates) ImportLimitIssue(ImportLimit.templates, e.templates.length, maxImportTemplates),
    if (entries > maxImportZipEntries) ImportLimitIssue(ImportLimit.zipEntries, entries, maxImportZipEntries),
    if (huge > 0) ImportLimitIssue(ImportLimit.hugeNotes, huge, FirestoreRemoteGateway.noteMaxBytes ~/ 1024),
  ];
}
