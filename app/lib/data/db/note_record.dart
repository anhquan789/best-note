import '../models/note_document.dart';

/// Một ghi chú như lưu trong DB: nội dung ([doc], gồm id, tiêu đề, khối, thư mục, revision) cộng siêu dữ liệu.
/// Ghi chú trong thùng rác là ghi chú có [deletedAt] khác null (xóa mềm); khôi phục chỉ cần đặt lại null.
class NoteRecord {
  const NoteRecord({
    required this.doc,
    required this.updatedAt,
    this.pinned = false,
    this.colorIndex = 0,
    this.authorId = '',
    this.deletedAt,
    this.deletedBy = '',
    this.tagIds = const [],
  });
  final NoteDocument doc;
  final bool pinned;
  final int colorIndex;
  final String authorId, deletedBy;

  /// UTC. Dùng để sắp xếp và hiển thị "sửa lần cuối".
  final DateTime updatedAt;

  /// UTC; null = ghi chú còn hoạt động.
  final DateTime? deletedAt;
  final List<String> tagIds;

  String get id => doc.id;
  bool get isTrashed => deletedAt != null;

  NoteRecord copyWith({NoteDocument? doc, bool? pinned, int? colorIndex, DateTime? updatedAt, DateTime? deletedAt, String? deletedBy, List<String>? tagIds, bool clearDeleted = false}) => NoteRecord(
        doc: doc ?? this.doc,
        updatedAt: updatedAt ?? this.updatedAt,
        pinned: pinned ?? this.pinned,
        colorIndex: colorIndex ?? this.colorIndex,
        authorId: authorId,
        deletedAt: clearDeleted ? null : (deletedAt ?? this.deletedAt),
        deletedBy: clearDeleted ? '' : (deletedBy ?? this.deletedBy),
        tagIds: tagIds ?? this.tagIds,
      );
}
