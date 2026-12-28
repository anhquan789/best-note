import 'dart:convert';
import 'dart:typed_data';

import '../../core/utils/text_fold.dart';
import '../../core/utils/zoned_time.dart' show wallTime;
import '../db/note_record.dart';
import '../models/note_document.dart';
import '../models/calendar_event.dart';
import 'ics.dart';
import 'json_export.dart';
import 'markdown.dart';
import 'zip_store.dart';

/// Định dạng tệp xuất (SCR-SET-EXPORT).
enum ExportFormat { readable, json, both }

/// Phần dữ liệu được đưa vào. Bình luận và tệp đính kèm chưa có trong bản xuất cục bộ nên chưa chọn được.
class ExportInclude {
  const ExportInclude({this.notes = true, this.events = true});
  final bool notes, events;
  ExportInclude copyWith({bool? notes, bool? events}) => ExportInclude(notes: notes ?? this.notes, events: events ?? this.events);
}

const lockedNoteTitle = 'Ghi chú đã khóa';

String _slug(String s, String fallback, {int max = 60}) {
  var slug = foldText(s.trim()).text.replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), '-').replaceAll(RegExp(r'^-+|-+$'), '');
  if (slug.length > max) slug = slug.substring(0, max).replaceAll(RegExp(r'-+$'), '');
  return slug.isEmpty ? fallback : slug;
}

/// Che hẳn nội dung của ghi chú khóa ẩn xem trước: không còn tiêu đề, khối, thẻ (giữ id và mốc thời gian để bản JSON vẫn nhất quán).
NoteRecord _redact(NoteRecord n) => NoteRecord(
      doc: NoteDocument(id: n.doc.id, title: lockedNoteTitle, blocks: const [], folderId: n.doc.folderId, revision: n.doc.revision),
      updatedAt: n.updatedAt,
      pinned: n.pinned,
      colorIndex: n.colorIndex,
      authorId: n.authorId,
      deletedAt: n.deletedAt,
      deletedBy: n.deletedBy,
    );

ArchiveFile _text(String path, String body) => ArchiveFile(path, Uint8List.fromList(utf8.encode(body)));

/// Dựng các tệp của gói xuất, chạy hoàn toàn trên máy. Ghi chú có id trong [hiddenNoteIds] (khóa + ẩn xem trước) bị che ở MỌI tệp.
/// Không gồm thông tin thành viên (email, vai trò).
List<ArchiveFile> buildArchive(WorkspaceExport e, {required ExportInclude include, required ExportFormat format, Set<String> hiddenNoteIds = const {}}) {
  final notes = include.notes ? [for (final n in e.notes) hiddenNoteIds.contains(n.id) ? _redact(n) : n] : <NoteRecord>[];
  final events = include.events ? e.events : const <CalendarEvent>[];
  final hiddenCount = include.notes ? e.notes.where((n) => hiddenNoteIds.contains(n.id)).length : 0;
  final files = <ArchiveFile>[];
  final wantReadable = format != ExportFormat.json, wantJson = format != ExportFormat.readable;

  if (wantReadable) {
    final tagName = {for (final t in e.tags) t.id: t.name};
    final used = <String>{};
    for (final n in notes) {
      final dir = n.isTrashed ? 'thung-rac' : 'doc-ghi-chu';
      final base = _slug(n.doc.title, 'ghi-chu');
      var name = base, i = 1;
      while (!used.add('$dir/$name')) {
        i++;
        name = '$base-$i';
      }
      files.add(_text('$dir/$name.md', noteToMarkdown(n.doc, tags: [for (final id in n.tagIds) if (tagName[id] != null) tagName[id]!])));
    }
    if (include.events && events.isNotEmpty) files.add(_text('lich/su-kien.ics', eventsToIcs(events, now: e.exportedAt)));
  }
  if (wantJson) {
    files.add(_text('du-lieu.json', exportJson(WorkspaceExport(workspaceName: e.workspaceName, exportedAt: e.exportedAt, folders: e.folders, tags: include.notes ? e.tags : const [], notes: notes, events: events, tasks: e.tasks, templates: e.templates, eventNotes: [
      for (final l in e.eventNotes)
        if (events.any((v) => v.id == l.eventId) && notes.any((n) => n.doc.id == l.noteId)) l,
    ]))));
  }
  files.add(_text('DOC-TOI-DAY.txt', _readme(e, include: include, format: format, noteCount: notes.length, hiddenCount: hiddenCount)));
  return files;
}

String _readme(WorkspaceExport e, {required ExportInclude include, required ExportFormat format, required int noteCount, required int hiddenCount}) {
  final b = StringBuffer()
    ..writeln('Bản xuất dữ liệu không gian "${e.workspaceName}"')
    ..writeln('Thời điểm xuất: ${e.exportedAt.toUtc().toIso8601String()}')
    ..writeln()
    ..writeln('Gồm: ${[if (include.notes) '$noteCount ghi chú', if (include.events) '${e.events.length} sự kiện'].join(', ')}.');
  if (format != ExportFormat.json) b.writeln('Ghi chú dạng Markdown (.md), lịch dạng iCalendar (.ics) — mở được bằng mọi ứng dụng.');
  if (format != ExportFormat.readable) b.writeln('du-lieu.json là dữ liệu thô để chuyển sang dịch vụ khác.');
  if (hiddenCount > 0) b.writeln('$hiddenCount ghi chú đang được khóa và ẩn xem trước nên nội dung không được đưa vào tệp này.');
  b.writeln('Không gồm thông tin thành viên (email, vai trò).');
  return b.toString();
}

/// Tên tệp zip: tên không gian bỏ dấu + ngày xuất theo đồng hồ ở múi giờ [zone] của người dùng (Q369).
String archiveName(String workspaceName, DateTime now, {String zone = 'UTC'}) {
  final d = wallTime(now.toUtc(), zone);
  String two(int n) => n.toString().padLeft(2, '0');
  return '${_slug(workspaceName, 'khong-gian', max: 40)}-${d.year}-${two(d.month)}-${two(d.day)}.zip';
}

/// Dung lượng dễ đọc, dấu phẩy thập phân kiểu Việt.
String formatSize(int bytes) {
  String one(double v) => v.toStringAsFixed(1).replaceAll('.', ',');
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${one(bytes / 1024)} KB';
  return '${one(bytes / (1024 * 1024))} MB';
}
