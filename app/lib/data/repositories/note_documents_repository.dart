import '../models/note_document.dart';

/// Lưu và đọc nội dung ghi chú. M3: bản thật ghi vào Drift (nguồn cục bộ) + outbox, đồng bộ Yjs lên Firestore.
/// Quyền sửa (editor+) PHẢI do Security Rules thực thi; đọc cần là thành viên không gian.
abstract class NoteDocumentsRepository {
  /// Ném [DocumentException] (kèm `noAccess` nếu người dùng không có quyền xem).
  Future<NoteDocument> load(String id);

  /// Tạo ghi chú mới, trả về bản có `id`.
  Future<NoteDocument> create(NoteDocument draft);
  Future<void> save(NoteDocument doc);

  /// Bỏ ghi chú (ví dụ ghi chú mới còn trống khi thoát).
  Future<void> discard(String id);
}

class DocumentException implements Exception {
  const DocumentException(this.message, {this.noAccess = false});
  final String message;
  final bool noAccess;
  @override
  String toString() => message;
}
