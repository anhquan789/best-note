import '../errors/err_code.dart';
import '../db/note_record.dart';
import '../models/note_document.dart';

/// Lưu và đọc nội dung ghi chú. M3: bản thật ghi vào Drift (nguồn cục bộ) + outbox, đồng bộ Yjs lên Firestore.
/// Quyền sửa (editor+) PHẢI do Security Rules thực thi; đọc cần là thành viên không gian.
/// Kho ghi được cả lô ghi chú MỚI trong một lượt (nhập bản sao lưu, Q354): mỗi ghi chú vẫn xếp một thao tác tạo đồng bộ.
/// Mã trong [notes] phải là mã mới; ghim, màu, thẻ, ngày sửa lấy nguyên từ bản ghi.
abstract class BulkNoteImport {
  Future<void> createImported(List<NoteRecord> notes);
}

abstract class NoteDocumentsRepository {
  /// Ném [DocumentException] (kèm `noAccess` nếu người dùng không có quyền xem).
  Future<NoteDocument> load(String id);

  /// Tạo ghi chú mới, trả về bản có `id`.
  Future<NoteDocument> create(NoteDocument draft);

  /// Lưu và trả về tài liệu với `revision` mới. Ném [DocumentException.conflict] nếu `doc.revision` đã cũ
  /// (nơi khác đã sửa), kèm bản hiện có của máy chủ để giao diện cho người dùng chọn.
  Future<NoteDocument> save(NoteDocument doc);

  /// Bỏ ghi chú (ví dụ ghi chú mới còn trống khi thoát).
  Future<void> discard(String id);
}

/// Ghi chú còn dùng được, đang ở thùng rác, hay đã bị xóa hẳn (Q287).
enum NoteFate { active, trashed, purged }

/// Kho biết được số phận của ghi chú đang mở và đưa nó khỏi thùng rác. Tách riêng: kho không có thùng rác (dữ liệu thử) không cần cài.
abstract class NoteFateSource {
  Future<NoteFate> fate(String id);
  Future<void> restore(String id);
}

class DocumentException implements Exception {
  const DocumentException(this.message, {this.noAccess = false, this.remote});

  /// Xung đột phiên bản: [remote] là bản đang có trên máy chủ.
  DocumentException.conflict(NoteDocument this.remote) : message = ErrCode.noteEditedElsewhere.msg, noAccess = false;
  final String message;
  final bool noAccess;
  final NoteDocument? remote;
  bool get isConflict => remote != null;
  @override
  String toString() => message;
}
