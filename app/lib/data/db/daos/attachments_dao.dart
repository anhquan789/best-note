import 'package:drift/drift.dart';

import '../../models/note_attachment.dart';
import '../app_database.dart';

class AttachmentsDao {
  AttachmentsDao(this._db);
  final AppDatabase _db;

  /// Theo thứ tự thêm: giờ thêm (giây) rồi thứ tự ghi vào bảng.
  Future<List<NoteAttachment>> forNote(String noteId) async {
    final rows = await (_db.select(_db.noteAttachmentRows)
          ..where((t) => t.noteId.equals(noteId))
          ..orderBy([(t) => OrderingTerm.asc(t.addedAt), (t) => OrderingTerm.asc(const CustomExpression<int>('rowid'))]))
        .get();
    return [for (final r in rows) _toModel(r)];
  }

  Future<NoteAttachment?> byId(String id) async {
    final r = await (_db.select(_db.noteAttachmentRows)..where((t) => t.id.equals(id))).getSingleOrNull();
    return r == null ? null : _toModel(r);
  }

  Future<void> insert(NoteAttachment a) => _db.into(_db.noteAttachmentRows).insert(NoteAttachmentRowsCompanion.insert(
        id: a.id,
        noteId: a.noteId,
        name: a.name,
        sizeBytes: a.sizeBytes,
        localPath: Value(a.localPath),
        status: Value(a.status.index),
        addedBy: Value(a.addedBy),
        addedAt: a.addedAt.toUtc(),
      ));

  /// Chuyển mọi đính kèm sang ghi chú [to] (đã có trong DB); tệp trên máy giữ nguyên.
  Future<int> moveToNote(String from, String to) => (_db.update(_db.noteAttachmentRows)..where((t) => t.noteId.equals(from))).write(NoteAttachmentRowsCompanion(noteId: Value(to)));

  Future<int> delete(String id) => (_db.delete(_db.noteAttachmentRows)..where((t) => t.id.equals(id))).go();

  /// Xóa mọi đính kèm của ghi chú; trả số hàng đã xóa.
  Future<int> deleteForNote(String noteId) => (_db.delete(_db.noteAttachmentRows)..where((t) => t.noteId.equals(noteId))).go();

  /// Trong [paths], những đường dẫn cục bộ còn được một đính kèm (của ghi chú nào) dùng.
  Future<Set<String>> pathsInUse(Iterable<String> paths) async {
    final list = paths.where((p) => p.isNotEmpty).toList();
    if (list.isEmpty) return const {};
    final rows = await (_db.select(_db.noteAttachmentRows)..where((t) => t.localPath.isIn(list))).get();
    return {for (final r in rows) r.localPath};
  }

  Future<void> setStatus(String id, AttachmentStatus s) => (_db.update(_db.noteAttachmentRows)..where((t) => t.id.equals(id))).write(NoteAttachmentRowsCompanion(status: Value(s.index)));

  NoteAttachment _toModel(NoteAttachmentRow r) => NoteAttachment(
        id: r.id,
        noteId: r.noteId,
        name: r.name,
        sizeBytes: r.sizeBytes,
        addedBy: r.addedBy,
        addedAt: r.addedAt.toUtc(),
        status: AttachmentStatus.values[r.status.clamp(0, AttachmentStatus.values.length - 1)],
        localPath: r.localPath,
      );
}
