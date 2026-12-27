import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/utils/inline_spans.dart';
import '../../../core/utils/note_table.dart';
import '../../models/note_document.dart';
import '../../sync/note_merge.dart' show blockFromPayload;
import '../app_database.dart';
import '../note_record.dart';

class NotesDao {
  NotesDao(this._db);
  final AppDatabase _db;

  /// Điều kiện lọc theo không gian đang chọn (mọi truy vấn bảng `notes` đều gắn vào).
  Expression<bool> _ws($NoteRowsTable t) => t.workspaceId.equals(_db.workspaceId);

  /// Thêm ghi chú mới cùng khối và thẻ trong một giao dịch (lỗi bất kỳ → không để lại gì). Id đã có thì ném.
  Future<void> insert(NoteRecord n) => _db.transaction(() async {
        await _db.into(_db.noteRows).insert(_row(n));
        await _writeChildren(n);
      });

  /// Thêm cả lô ghi chú mới (mã chưa có) trong một lượt ghi; lỗi bất kỳ → không để lại gì.
  Future<void> insertAll(List<NoteRecord> notes) => _db.batch((b) {
        b.insertAll(_db.noteRows, [for (final n in notes) _row(n)]);
        b.insertAll(_db.noteBlockRows, [
          for (final n in notes)
            for (var i = 0; i < n.doc.blocks.length; i++) _blockRow(n.id, i, n.doc.blocks[i]),
        ]);
        b.insertAll(_db.noteTagRows, [
          for (final n in notes)
            for (final t in n.tagIds.toSet()) NoteTagRowsCompanion.insert(noteId: n.id, tagId: t),
        ]);
      });

  /// Ghi đè toàn bộ ghi chú (siêu dữ liệu, khối, thẻ) trong một giao dịch; chưa có thì thêm.
  Future<void> upsert(NoteRecord n) => _db.transaction(() async {
        final foreign = await (_db.select(_db.noteRows)..where((t) => t.id.equals(n.id) & t.workspaceId.equals(_db.workspaceId).not())).getSingleOrNull();
        if (foreign != null) throw WorkspaceIdCollision('note', n.id);
        await _db.into(_db.noteRows).insertOnConflictUpdate(_row(n));
        await (_db.delete(_db.noteBlockRows)..where((t) => t.noteId.equals(n.id))).go();
        await (_db.delete(_db.noteTagRows)..where((t) => t.noteId.equals(n.id))).go();
        await _writeChildren(n);
      });

  Future<NoteRecord?> byId(String id) async {
    final r = await (_db.select(_db.noteRows)..where((t) => t.id.equals(id) & _ws(t))).getSingleOrNull();
    return r == null ? null : (await _hydrate([r])).single;
  }

  /// Cứu ghi chú mà [byId] không đọc nổi (trang hỏng ở khối hoặc thẻ, Q329): lấy hàng ghi chú rồi từng khối một, khối hỏng thì bỏ.
  Future<NoteRecord?> salvage(String id) async {
    final r = await (_db.select(_db.noteRows)..where((t) => t.id.equals(id) & _ws(t))).getSingleOrNull();
    if (r == null) return null;
    final blocks = <NoteBlockRow>[];
    try {
      final b = _db.noteBlockRows;
      final ids = await (_db.selectOnly(b)
            ..addColumns([b.blockId])
            ..where(b.noteId.equals(id)))
          .map((row) => row.read(b.blockId)!)
          .get();
      for (final blockId in ids) {
        try {
          blocks.add(await (_db.select(b)..where((t) => t.noteId.equals(id) & t.blockId.equals(blockId))).getSingle());
        } catch (_) {}
      }
    } catch (_) {}
    blocks.sort((x, y) => x.position.compareTo(y.position));
    return NoteRecord(
      doc: NoteDocument(id: r.id, title: r.title, folderId: r.folderId ?? '', revision: r.revision, blocks: [for (final b in blocks) _blockFromRow(b)]),
      updatedAt: r.updatedAt.toUtc(),
      pinned: r.pinned,
      colorIndex: r.colorIndex,
      icon: r.icon,
      authorId: r.authorId,
      deletedAt: r.deletedAt?.toUtc(),
      deletedBy: r.deletedBy,
    );
  }

  /// Còn hoạt động: ghim trước, rồi sửa gần nhất trước, rồi theo id.
  Future<List<NoteRecord>> listActive() async {
    final rows = await (_db.select(_db.noteRows)
          ..where((t) => t.deletedAt.isNull() & _ws(t))
          ..orderBy([(t) => OrderingTerm.desc(t.pinned), (t) => OrderingTerm.desc(t.updatedAt), (t) => OrderingTerm.asc(t.id)]))
        .get();
    return _hydrate(rows);
  }

  /// Thùng rác: xóa gần nhất trước.
  Future<List<NoteRecord>> listTrashed() async {
    final rows = await (_db.select(_db.noteRows)
          ..where((t) => t.deletedAt.isNotNull() & _ws(t))
          ..orderBy([(t) => OrderingTerm.desc(t.deletedAt), (t) => OrderingTerm.asc(t.id)]))
        .get();
    return _hydrate(rows);
  }

  /// Chỉ đổi ngày "sửa lần cuối" trên máy này (nhập bản sao lưu, Q353).
  Future<void> setUpdatedAt(String id, DateTime at) => (_db.update(_db.noteRows)..where((t) => t.id.equals(id) & _ws(t))).write(NoteRowsCompanion(updatedAt: Value(at.toUtc())));

  Future<void> setPinned(String id, bool pinned) => (_db.update(_db.noteRows)..where((t) => t.id.equals(id) & _ws(t))).write(NoteRowsCompanion(pinned: Value(pinned)));

  /// [folderId] null hoặc rỗng = bỏ khỏi thư mục. Thư mục không tồn tại → khóa ngoài từ chối.
  Future<void> moveToFolder(String id, String? folderId) =>
      (_db.update(_db.noteRows)..where((t) => t.id.equals(id) & _ws(t))).write(NoteRowsCompanion(folderId: Value((folderId == null || folderId.isEmpty) ? null : folderId)));

  Future<void> setStyle(String id, int colorIndex, String icon) => (_db.update(_db.noteRows)..where((t) => t.id.equals(id) & _ws(t))).write(NoteRowsCompanion(colorIndex: Value(colorIndex), icon: Value(icon)));

  Future<void> setTags(String id, List<String> tagIds) => _db.transaction(() async {
        await (_db.delete(_db.noteTagRows)..where((t) => t.noteId.equals(id))).go();
        for (final tag in tagIds.toSet()) {
          await _db.into(_db.noteTagRows).insert(NoteTagRowsCompanion.insert(noteId: id, tagId: tag));
        }
      });

  Future<void> softDelete(String id, {required String by, required DateTime at}) =>
      (_db.update(_db.noteRows)..where((t) => t.id.equals(id) & _ws(t))).write(NoteRowsCompanion(deletedAt: Value(at.toUtc()), deletedBy: Value(by)));

  Future<void> restore(String id) => (_db.update(_db.noteRows)..where((t) => t.id.equals(id) & _ws(t))).write(const NoteRowsCompanion(deletedAt: Value(null), deletedBy: Value('')));

  /// Xóa hẳn; khối và liên kết thẻ đi theo nhờ khóa ngoài `ON DELETE CASCADE`, bình luận đã lưu (`comment_cache`, không có khóa ngoài) được gỡ trong cùng giao dịch.
  /// Người gọi phải dọn đính kèm TRƯỚC (`AttachmentCleanup`) để xử lý outbox và tệp cục bộ.
  Future<int> purge(String id) => _db.transaction(() async {
        final n = await (_db.delete(_db.noteRows)..where((t) => t.id.equals(id) & _ws(t))).go();
        await _db.comments.deleteNote(id);
        return n;
      });

  NoteRowsCompanion _row(NoteRecord n) => NoteRowsCompanion.insert(
        workspaceId: _db.workspaceId,
        id: n.id,
        title: n.doc.title,
        folderId: Value(n.doc.folderId.isEmpty ? null : n.doc.folderId),
        pinned: Value(n.pinned),
        colorIndex: Value(n.colorIndex),
        icon: Value(n.icon),
        authorId: Value(n.authorId),
        revision: Value(n.doc.revision),
        updatedAt: n.updatedAt.toUtc(),
        deletedAt: Value(n.deletedAt?.toUtc()),
        deletedBy: Value(n.deletedBy),
      );

  /// Bảng lưu ô dạng JSON ở `body` (xem `encodeTable`); khối khác lưu chữ như cũ.
  NoteBlockRowsCompanion _blockRow(String noteId, int position, DocBlock b) => NoteBlockRowsCompanion.insert(
        noteId: noteId,
        position: position,
        blockId: b.id,
        kind: b.foreign == null ? b.kind.index : (b.foreign!['kindIndex'] is int ? b.foreign!['kindIndex']! as int : -1),
        body: Value(b.isTable ? encodeTable(b.cells, header: b.headerRow) : (b.foreign != null && b.foreign!['kindIndex'] is! int ? encodeForeignBlock(b.foreign) : b.text)),
        done: Value(b.done),
        highlight: Value(b.isTable ? 0 : b.highlight),
        spans: Value(b.isTable ? '' : encodeSpans(b.spans)),
      );

  DocBlock _blockFromRow(NoteBlockRow r) {
    // Kiểu lạ (bản app mới hơn ghi): hiện như đoạn văn nhưng giữ nguyên để ghi lại không mất (Q328).
    if (r.kind < 0 || r.kind >= DocBlockKind.values.length) return _foreignFromRow(r);
    final kind = DocBlockKind.values[r.kind];
    if (kind == DocBlockKind.table) {
      final t = decodeTable(r.body);
      return DocBlock(id: r.blockId, kind: kind, cells: t.cells, headerRow: t.header);
    }
    return DocBlock(id: r.blockId, kind: kind, text: r.body, done: r.done, highlight: r.highlight.clamp(0, highlightColors), spans: decodeSpans(r.spans, r.body.length));
  }

  /// `kind = -1`: thân là nguyên JSON của khối (kéo từ máy chủ). Chỉ số khác: DB của bản mới hơn, giữ chỉ số và thân.
  DocBlock _foreignFromRow(NoteBlockRow r) {
    if (r.kind == -1) {
      try {
        final m = jsonDecode(r.body);
        // Đọc lại từ đầu: app đã cập nhật và biết kiểu này thì thành khối thường, sửa được.
        final b = m is Map ? blockFromPayload({...m, 'id': r.blockId}) : null;
        if (b != null) return b;
      } on FormatException {
        // thân hỏng: rơi xuống nhánh giữ nguyên chỉ số và thân
      }
    }
    return DocBlock(id: r.blockId, kind: DocBlockKind.paragraph, text: r.body, done: r.done, highlight: r.highlight, spans: decodeSpans(r.spans, r.body.length), foreign: {'kind': 'unknown', 'kindIndex': r.kind, 'text': r.body, 'done': r.done});
  }

  Future<void> _writeChildren(NoteRecord n) async {
    await _db.batch((b) {
      b.insertAll(_db.noteBlockRows, [
        for (var i = 0; i < n.doc.blocks.length; i++)
          _blockRow(n.id, i, n.doc.blocks[i]),
      ]);
      b.insertAll(_db.noteTagRows, [for (final t in n.tagIds.toSet()) NoteTagRowsCompanion.insert(noteId: n.id, tagId: t)]);
    });
  }

  /// Nạp khối và thẻ của [rows] bằng hai truy vấn (không N+1).
  Future<List<NoteRecord>> _hydrate(List<NoteRow> rows) async {
    if (rows.isEmpty) return const [];
    final ids = [for (final r in rows) r.id];
    final blocks = await (_db.select(_db.noteBlockRows)
          ..where((t) => t.noteId.isIn(ids))
          ..orderBy([(t) => OrderingTerm.asc(t.noteId), (t) => OrderingTerm.asc(t.position)]))
        .get();
    final tags = await (_db.select(_db.noteTagRows)
          ..where((t) => t.noteId.isIn(ids))
          ..orderBy([(t) => OrderingTerm.asc(t.tagId)]))
        .get();
    final blocksBy = <String, List<DocBlock>>{};
    for (final b in blocks) {
      (blocksBy[b.noteId] ??= []).add(_blockFromRow(b));
    }
    final tagsBy = <String, List<String>>{};
    for (final t in tags) {
      (tagsBy[t.noteId] ??= []).add(t.tagId);
    }
    return [
      for (final r in rows)
        NoteRecord(
          doc: NoteDocument(id: r.id, title: r.title, folderId: r.folderId ?? '', revision: r.revision, blocks: blocksBy[r.id] ?? const []),
          updatedAt: r.updatedAt.toUtc(),
          pinned: r.pinned,
          colorIndex: r.colorIndex,
          icon: r.icon,
          authorId: r.authorId,
          deletedAt: r.deletedAt?.toUtc(),
          deletedBy: r.deletedBy,
          tagIds: tagsBy[r.id] ?? const [],
        ),
    ];
  }
}
