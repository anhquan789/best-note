import 'dart:convert';

import 'package:drift/drift.dart';

import '../app_database.dart';

/// Trường giờ trong tài liệu bình luận (lưu chuỗi ISO, đọc ra [DateTime] UTC).
const _times = ['at', 'editedAt', 'resolvedAt'];

/// Bản lưu bình luận đã tải, theo không gian của DB ([AppDatabase.workspaceId]).
class CommentCacheDao {
  CommentCacheDao(this._db);
  final AppDatabase _db;

  $CommentCacheRowsTable get _t => _db.commentCacheRows;
  Expression<bool> _note($CommentCacheRowsTable r, String noteId) => r.workspaceId.equals(_db.workspaceId) & r.noteId.equals(noteId);

  CommentCacheRowsCompanion _row(String noteId, String id, Map<String, Object?> doc) => CommentCacheRowsCompanion.insert(
        workspaceId: _db.workspaceId,
        noteId: noteId,
        commentId: id,
        data: jsonEncode({for (final e in doc.entries) e.key: e.value is DateTime ? (e.value! as DateTime).toUtc().toIso8601String() : e.value}),
      );

  Future<Map<String, Map<String, Object?>>> load(String noteId) async {
    final out = <String, Map<String, Object?>>{};
    for (final r in await (_db.select(_t)..where((r) => _note(r, noteId))).get()) {
      final Map<String, Object?> m;
      try {
        m = jsonDecode(r.data) as Map<String, Object?>;
      } catch (_) {
        continue; // một dòng lưu tạm hỏng: bỏ qua, lần tải sau ghi lại (Q328)
      }
      for (final k in _times) {
        final v = m[k];
        if (v is String) m[k] = DateTime.tryParse(v)?.toUtc();
      }
      out[r.commentId] = m;
    }
    return out;
  }

  /// Thay toàn bộ bản lưu của ghi chú (nguyên tử).
  Future<void> replace(String noteId, Map<String, Map<String, Object?>> docs) => _db.transaction(() async {
        await (_db.delete(_t)..where((r) => _note(r, noteId))).go();
        for (final e in docs.entries) {
          await _db.into(_t).insert(_row(noteId, e.key, e.value));
        }
      });

  Future<void> put(String noteId, String id, Map<String, Object?> doc) => _db.into(_t).insertOnConflictUpdate(_row(noteId, id, doc));

  Future<void> deleteNote(String noteId) => (_db.delete(_t)..where((r) => _note(r, noteId))).go();

  /// Khóa ghi chú: xóa bản lưu dù nó thuộc không gian nào.
  Future<void> deleteNoteEverywhere(String noteId) => (_db.delete(_t)..where((r) => r.noteId.equals(noteId))).go();
}
