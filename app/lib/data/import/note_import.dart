import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute;

import '../../core/utils/note_style.dart';
import '../export/json_export.dart';
import '../export/markdown.dart';
import '../export/workspace_archive.dart' show lockedNoteTitle;
import '../firebase/firestore_remote_gateway.dart' show FirestoreRemoteGateway;
import '../meeting/meeting_notes.dart';
import '../models/calendar_event.dart';
import '../models/day_task.dart';
import '../models/note_template.dart';
import '../models/note_document.dart';
import '../providers/folders_providers.dart' show maxFolderName;
import '../providers/tags_providers.dart' show maxTagName;
import '../sync/payloads.dart';
import 'calendar_import.dart';
import 'zip_entries.dart';

// Các mức dưới đây phải đủ rộng để bản xuất của chính app nhập lại được (Q330); chúng chỉ để chặn tệp lạ quá lớn và zip nén bom.

/// Tệp nhập lớn hơn mức này không được đọc.
const maxImportBytes = 50 * 1024 * 1024;

/// Số ghi chú tối đa mỗi lần nhập; hơn thì không nhập gì (không nhập một phần).
const maxImportNotes = 10000;

/// Tệp lớn hơn mức này được đọc ở isolate khác để giao diện không khựng.
const importIsolateThreshold = 200 * 1024;

/// Gói zip: tổng dung lượng SAU giải nén và số mục tối đa (chặn zip bom).
const maxImportUnzippedBytes = 100 * 1024 * 1024;
const maxImportZipEntries = 25000; // mỗi ghi chú một tệp .md, cộng thùng rác

/// Số mục lịch và mẫu tối đa mỗi lần nhập.
const maxImportEvents = 20000, maxImportTasks = 20000, maxImportTemplates = 500;

/// Thư mục và thẻ không gắn ghi chú nào: tạo tối đa chừng này mỗi loại (tệp là dữ liệu không tin cậy).
const maxImportFolders = 2000, maxImportTags = 2000;

/// Số màu chọn được (bảng `eventColors`).
const _colors = 8;

enum ImportError { tooLarge, tooMany, tooManyItems, wrongType, broken, empty, encrypted }

class ImportException implements Exception {
  const ImportException(this.error);
  final ImportError error;
  @override
  String toString() => 'ImportException(${error.name})';
}

class ImportNote {
  const ImportNote({required this.title, required this.blocks, this.colorIndex = 0, this.icon = '', this.tags = const [], this.folder, this.sourceId = '', this.pinned = false, this.updatedAt});
  final String title, icon;
  final List<DocBlock> blocks;
  final int colorIndex;
  final List<({String name, int colorIndex})> tags;
  final ({String name, int colorIndex})? folder;

  /// Ghim và ngày sửa trong tệp (chỉ bản JSON có). Cả hai chỉ giữ trên máy nhập: ghim là của riêng máy, còn máy chủ tự đóng dấu ngày.
  final bool pinned;
  final DateTime? updatedAt;

  /// Mã trong tệp, chỉ để nối liên kết (không bao giờ dùng làm mã ghi chú mới).
  final String sourceId;
}

/// Những gì sẽ nhập, và những phần không đọc được / không nhập (hiện ở màn xem trước).
class ImportPreview {
  const ImportPreview({required this.notes, this.trashed = 0, this.locked = 0, this.tooLarge = 0, this.badBlocks = 0, this.images = 0, this.badItems = 0, this.events = const [], this.tasks = const [], this.templates = const [], this.links = const [], this.folders = const [], this.tags = const []});
  final List<ImportNote> notes;
  final int trashed, locked, tooLarge, badBlocks, images;

  /// Sự kiện, việc, mẫu không dùng được nên bị bỏ.
  final int badItems;

  /// Mã bên trong là mã CỦA TỆP; lúc nhập được thay hết bằng mã mới.
  final List<CalendarEvent> events;
  final List<DayTask> tasks;
  final List<NoteTemplate> templates;
  final List<EventNoteLink> links;

  /// Mọi thư mục và thẻ trong tệp, kể cả cái không có ghi chú nào (tên không trùng nhau).
  final List<({String name, int colorIndex})> folders, tags;

  bool get isEmpty => notes.isEmpty && events.isEmpty && tasks.isEmpty && templates.isEmpty;
}

final _image = RegExp(r'!\[[^\]]*\]\([^)]*\)');

/// [parseNoteImport], chạy ở isolate khác khi tệp lớn.
Future<ImportPreview> readNoteImport(String fileName, Uint8List bytes) async =>
    bytes.length > importIsolateThreshold ? compute(_parse, (fileName, bytes)) : parseNoteImport(fileName, bytes);

ImportPreview _parse((String, Uint8List) file) => parseNoteImport(file.$1, file.$2);

/// Tên lấy từ tệp: cắt khoảng trắng và giới hạn [max] ký tự như app vẫn làm; rỗng thì null.
({String name, int colorIndex})? _named(String raw, int colorIndex, int max) {
  final name = String.fromCharCodes(raw.trim().runes.take(max)).trim();
  return name.isEmpty ? null : (name: name, colorIndex: _color(colorIndex));
}

// Nội dung tệp là dữ liệu KHÔNG TIN CẬY: màu và biểu tượng lạ về mặc định (biểu tượng lạ làm `AppIcon` sập), tên thẻ được cắt gọn.
int _color(int i) => i >= 0 && i < _colors ? i : 0;
String _icon(String s) => noteIcons.contains(s) ? s : '';
List<({String name, int colorIndex})> _tags(Iterable<({String name, int colorIndex})> raw) => [
      for (final t in raw) ?_named(t.name, t.colorIndex, maxTagName),
    ];

/// Bỏ tên trùng (không phân biệt hoa thường), giữ cái đầu.
List<({String name, int colorIndex})> _unique(Iterable<({String name, int colorIndex})> raw) {
  final seen = <String>{};
  return [for (final x in raw) if (seen.add(x.name.toLowerCase())) x];
}

/// Đọc tệp Markdown, tệp JSON hoặc gói zip do chính app xuất. Lỗi ném [ImportException]; không ghi gì.
ImportPreview parseNoteImport(String fileName, Uint8List bytes) {
  if (bytes.length > maxImportBytes) throw const ImportException(ImportError.tooLarge);
  final dot = fileName.lastIndexOf('.');
  final ext = dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
  if (ext != 'md' && ext != 'markdown' && ext != 'json' && ext != 'zip') throw const ImportException(ImportError.wrongType);
  try {
    final preview = switch (ext) {
      'zip' => _fromZip(bytes),
      'json' => _fromJson(_text(bytes)),
      _ => _fromMarkdown(_text(bytes), dot < 0 ? fileName : fileName.substring(0, dot)),
    };
    if (preview.isEmpty) throw const ImportException(ImportError.empty);
    return preview;
  } on ImportException {
    rethrow;
  } on ZipTooBig {
    throw const ImportException(ImportError.tooLarge);
  } catch (_) {
    // Tệp của người dùng: mọi lỗi đọc (UTF-8, JSON, sai kiểu) đều là "tệp hỏng", không làm sập.
    throw const ImportException(ImportError.broken);
  }
}

String _text(Uint8List bytes) {
  final text = utf8.decode(bytes);
  return text.startsWith('\uFEFF') ? text.substring(1) : text;
}

final _markdownName = RegExp(r'\.(md|markdown)$', caseSensitive: false);

/// Tệp phụ do hệ điều hành thêm khi nén (macOS: `__MACOSX/`, `._x`), không phải ghi chú.
bool _osJunk(String name) => name.startsWith('__MACOSX/') || name.split('/').last.startsWith('.');

/// Thư mục do chính app tạo trong gói xuất: không phải thư mục bọc ngoài.
const _archiveDirs = {'doc-ghi-chu', 'thung-rac'};

/// Gói zip: có `du-lieu.json` thì đọc nó (đủ màu, biểu tượng, thẻ), không thì đọc các tệp Markdown; `thung-rac/` không nhập.
ImportPreview _fromZip(Uint8List bytes) {
  final entries = [
    for (final e in readZipEntries(bytes, maxEntries: maxImportZipEntries, onTooMany: () => throw const ImportException(ImportError.tooMany)))
      if (isSafeZipPath(e.name) && !_osJunk(e.name)) e,
  ];
  // Người dùng nén lại cả thư mục: mọi mục nằm trong một thư mục bọc ngoài, bỏ nó đi để vẫn nhận ra `du-lieu.json` và `thung-rac/`.
  final roots = {for (final e in entries) e.name.split('/').first};
  final wrapper = roots.length == 1 && !_archiveDirs.contains(roots.single) && entries.every((e) => e.name.contains('/')) ? '${roots.single}/' : '';
  var budget = maxImportUnzippedBytes;
  String read(ZipEntry e) {
    if (e.encrypted) throw const ImportException(ImportError.encrypted);
    final data = e.read(budget);
    budget -= data.length;
    return _text(data);
  }

  final json = entries.where((e) => e.name == '${wrapper}du-lieu.json').firstOrNull;
  if (json != null) return _fromJson(read(json));
  // Gói cứu dữ liệu (Q329): mỗi không gian một thư mục, mỗi thư mục một `du-lieu.json`; gộp hết vào một lượt nhập.
  final many = [for (final e in entries) if (e.name.split('/') case [_, 'du-lieu.json']) e];
  if (many.isNotEmpty) return _merge([for (final e in many) _fromJson(read(e))]);

  final notes = <ImportNote>[];
  var trashed = 0, locked = 0, tooLarge = 0, images = 0;
  for (final e in entries) {
    if (!_markdownName.hasMatch(e.name)) continue;
    if (e.name.startsWith('${wrapper}thung-rac/')) {
      trashed++;
      continue;
    }
    final file = e.name.split('/').last.replaceFirst(_markdownName, '');
    final one = _fromMarkdown(read(e), file);
    images += one.images;
    tooLarge += one.tooLarge;
    for (final n in one.notes) {
      if (n.title == lockedNoteTitle && n.blocks.isEmpty) {
        locked++;
      } else {
        notes.add(n);
      }
    }
    if (notes.length > maxImportNotes) throw const ImportException(ImportError.tooMany);
  }
  return ImportPreview(notes: notes, trashed: trashed, locked: locked, tooLarge: tooLarge, images: images);
}

ImportPreview _merge(List<ImportPreview> parts) {
  int sum(int Function(ImportPreview) of) => parts.fold(0, (n, p) => n + of(p));
  final all = ImportPreview(
    notes: [for (final p in parts) ...p.notes],
    trashed: sum((p) => p.trashed),
    locked: sum((p) => p.locked),
    tooLarge: sum((p) => p.tooLarge),
    badBlocks: sum((p) => p.badBlocks),
    badItems: sum((p) => p.badItems),
    events: [for (final p in parts) ...p.events],
    tasks: [for (final p in parts) ...p.tasks],
    templates: [for (final p in parts) ...p.templates],
    links: [for (final p in parts) ...p.links],
    folders: _unique([for (final p in parts) ...p.folders]),
    tags: _unique([for (final p in parts) ...p.tags]),
  );
  if (all.notes.length > maxImportNotes) throw const ImportException(ImportError.tooMany);
  if (all.events.length > maxImportEvents || all.tasks.length > maxImportTasks || all.templates.length > maxImportTemplates) throw const ImportException(ImportError.tooManyItems);
  return all;
}

/// Dung lượng một ghi chú như bộ nhập đo (byte); màn xuất dùng chung để cảnh báo trước (Q345).
int importedNoteBytes(String title, List<DocBlock> blocks) => utf8.encode(jsonEncode(documentPayload(NoteDocument(id: '', title: title, blocks: blocks)))).length;

bool _fits(ImportNote n) => importedNoteBytes(n.title, n.blocks) <= FirestoreRemoteGateway.noteMaxBytes;

ImportPreview _fromMarkdown(String text, String fileTitle) {
  if (text.trim().isEmpty) return const ImportPreview(notes: []);
  final md = markdownToNote(text);
  final note = ImportNote(
    title: md.doc.title.isEmpty ? fileTitle : md.doc.title,
    blocks: md.doc.blocks,
    tags: _tags([for (final name in md.tags) (name: name, colorIndex: 0)]),
  );
  final fits = _fits(note);
  return ImportPreview(notes: [if (fits) note], tooLarge: fits ? 0 : 1, images: _image.allMatches(text).length);
}

ImportPreview _fromJson(String text) {
  final data = importJson(text);
  final raw = jsonDecode(text) as Map<String, Object?>;
  final rawBlocks = <Object?, int>{for (final m in (raw['notes'] as List? ?? const [])) (m as Map)['id']: (m['blocks'] as List? ?? const []).length};
  final tags = {for (final t in data.tags) t.id: (name: t.name, colorIndex: t.colorIndex)};
  final folders = {for (final f in data.folders) f.id: _named(f.name, f.colorIndex, maxFolderName)};
  var trashed = 0, locked = 0, tooLarge = 0, badBlocks = 0;
  final notes = <ImportNote>[];
  for (final n in data.notes) {
    if (n.isTrashed) {
      trashed++;
    } else if (n.doc.title == lockedNoteTitle && n.doc.blocks.isEmpty) {
      locked++;
    } else {
      final note = ImportNote(title: n.doc.title, blocks: n.doc.blocks, colorIndex: _color(n.colorIndex), icon: _icon(n.icon), tags: _tags([for (final id in n.tagIds) if (tags[id] != null) tags[id]!]), folder: folders[n.doc.folderId], sourceId: n.id, pinned: n.pinned, updatedAt: n.updatedAt);
      if (!_fits(note)) {
        tooLarge++;
        continue;
      }
      badBlocks += (rawBlocks[n.id] ?? n.doc.blocks.length) - n.doc.blocks.length;
      notes.add(note);
      if (notes.length > maxImportNotes) throw const ImportException(ImportError.tooMany);
    }
  }
  if (data.events.length > maxImportEvents || data.tasks.length > maxImportTasks || data.templates.length > maxImportTemplates) throw const ImportException(ImportError.tooManyItems);
  final events = [for (final e in data.events) ?cleanEvent(e, colors: _colors)];
  final tasks = [for (final t in data.tasks) ?cleanTask(t)];
  final templates = [for (final t in data.templates) ?cleanTemplate(t)];
  final allFolders = _unique(folders.values.nonNulls), allTags = _unique(_tags([for (final t in data.tags) (name: t.name, colorIndex: t.colorIndex)]));
  final extraDropped = (allFolders.length - maxImportFolders).clamp(0, allFolders.length) + (allTags.length - maxImportTags).clamp(0, allTags.length);
  return ImportPreview(
    folders: allFolders.take(maxImportFolders).toList(),
    tags: allTags.take(maxImportTags).toList(),
    notes: notes,
    trashed: trashed,
    locked: locked,
    tooLarge: tooLarge,
    badBlocks: badBlocks,
    badItems: data.events.length + data.tasks.length + data.templates.length - events.length - tasks.length - templates.length + extraDropped,
    events: events,
    tasks: tasks,
    templates: templates,
    links: data.eventNotes,
  );
}
