import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute;

import '../../core/utils/note_style.dart';
import '../export/json_export.dart';
import '../export/markdown.dart';
import '../export/workspace_archive.dart' show lockedNoteTitle;
import '../firebase/firestore_remote_gateway.dart' show FirestoreRemoteGateway;
import '../models/note_document.dart';
import '../providers/tags_providers.dart' show maxTagName;
import '../sync/payloads.dart';

/// Tệp nhập lớn hơn mức này không được đọc.
const maxImportBytes = 5 * 1024 * 1024;

/// Số ghi chú tối đa mỗi lần nhập; hơn thì không nhập gì (không nhập một phần).
const maxImportNotes = 500;

/// Tệp lớn hơn mức này được đọc ở isolate khác để giao diện không khựng.
const importIsolateThreshold = 200 * 1024;

/// Số màu chọn được (bảng `eventColors`).
const _colors = 8;

enum ImportError { tooLarge, tooMany, wrongType, broken, empty }

class ImportException implements Exception {
  const ImportException(this.error);
  final ImportError error;
  @override
  String toString() => 'ImportException(${error.name})';
}

class ImportNote {
  const ImportNote({required this.title, required this.blocks, this.colorIndex = 0, this.icon = '', this.tags = const []});
  final String title, icon;
  final List<DocBlock> blocks;
  final int colorIndex;
  final List<({String name, int colorIndex})> tags;
}

/// Những gì sẽ nhập, và những phần không đọc được / không nhập (hiện ở màn xem trước).
class ImportPreview {
  const ImportPreview({required this.notes, this.trashed = 0, this.locked = 0, this.tooLarge = 0, this.badBlocks = 0, this.images = 0, this.events = 0, this.tasks = 0, this.templates = 0, this.folders = 0});
  final List<ImportNote> notes;
  final int trashed, locked, tooLarge, badBlocks, images, events, tasks, templates, folders;
}

final _image = RegExp(r'!\[[^\]]*\]\([^)]*\)');

/// [parseNoteImport], chạy ở isolate khác khi tệp lớn.
Future<ImportPreview> readNoteImport(String fileName, Uint8List bytes) async =>
    bytes.length > importIsolateThreshold ? compute(_parse, (fileName, bytes)) : parseNoteImport(fileName, bytes);

ImportPreview _parse((String, Uint8List) file) => parseNoteImport(file.$1, file.$2);

// Nội dung tệp là dữ liệu KHÔNG TIN CẬY: màu và biểu tượng lạ về mặc định (biểu tượng lạ làm `AppIcon` sập), tên thẻ được cắt gọn.
int _color(int i) => i >= 0 && i < _colors ? i : 0;
String _icon(String s) => noteIcons.contains(s) ? s : '';
List<({String name, int colorIndex})> _tags(Iterable<({String name, int colorIndex})> raw) => [
      for (final t in raw)
        if (t.name.trim().isNotEmpty) (name: String.fromCharCodes(t.name.trim().runes.take(maxTagName)).trim(), colorIndex: _color(t.colorIndex)),
    ];

/// Đọc tệp Markdown hoặc tệp JSON do chính app xuất. Lỗi ném [ImportException]; không ghi gì.
ImportPreview parseNoteImport(String fileName, Uint8List bytes) {
  if (bytes.length > maxImportBytes) throw const ImportException(ImportError.tooLarge);
  final dot = fileName.lastIndexOf('.');
  final ext = dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
  if (ext != 'md' && ext != 'markdown' && ext != 'json') throw const ImportException(ImportError.wrongType);
  try {
    var text = utf8.decode(bytes);
    if (text.startsWith('\uFEFF')) text = text.substring(1);
    final preview = ext == 'json' ? _fromJson(text) : _fromMarkdown(text, dot < 0 ? fileName : fileName.substring(0, dot));
    if (preview.notes.isEmpty) throw const ImportException(ImportError.empty);
    return preview;
  } on ImportException {
    rethrow;
  } catch (_) {
    // Tệp của người dùng: mọi lỗi đọc (UTF-8, JSON, sai kiểu) đều là "tệp hỏng", không làm sập.
    throw const ImportException(ImportError.broken);
  }
}

bool _fits(ImportNote n) => utf8.encode(jsonEncode(documentPayload(NoteDocument(id: '', title: n.title, blocks: n.blocks)))).length <= FirestoreRemoteGateway.noteMaxBytes;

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
  var trashed = 0, locked = 0, tooLarge = 0, badBlocks = 0;
  final notes = <ImportNote>[];
  for (final n in data.notes) {
    if (n.isTrashed) {
      trashed++;
    } else if (n.doc.title == lockedNoteTitle && n.doc.blocks.isEmpty) {
      locked++;
    } else {
      final note = ImportNote(title: n.doc.title, blocks: n.doc.blocks, colorIndex: _color(n.colorIndex), icon: _icon(n.icon), tags: _tags([for (final id in n.tagIds) if (tags[id] != null) tags[id]!]));
      if (!_fits(note)) {
        tooLarge++;
        continue;
      }
      badBlocks += (rawBlocks[n.id] ?? n.doc.blocks.length) - n.doc.blocks.length;
      notes.add(note);
      if (notes.length > maxImportNotes) throw const ImportException(ImportError.tooMany);
    }
  }
  return ImportPreview(notes: notes, trashed: trashed, locked: locked, tooLarge: tooLarge, badBlocks: badBlocks, events: data.events.length, tasks: data.tasks.length, templates: data.templates.length, folders: data.folders.length);
}
