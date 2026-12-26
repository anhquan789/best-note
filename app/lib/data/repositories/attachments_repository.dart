import '../../core/utils/attachment_rules.dart';
import '../models/note_attachment.dart';

/// Tệp đính kèm của ghi chú (WP-02, lát 1: chỉ lưu cục bộ, chưa tải lên Storage).
/// Quyền (editor+ thêm/xóa; mọi vai trò xem) PHẢI do Security Rules thực thi; kiểm ở giao diện chỉ để ẩn nút.
abstract class AttachmentsRepository {
  /// Theo thứ tự thêm (cũ trước).
  Future<List<NoteAttachment>> list(String noteId);

  /// Kiểm bằng [checkAttachment] (ném [AttachmentException] kèm lý do), làm sạch tên và đổi tên nếu trùng trong cùng ghi chú.
  Future<NoteAttachment> add(String noteId, {required String name, required int sizeBytes, String localPath = ''});

  /// Gỡ tệp; không tồn tại thì không làm gì.
  Future<void> remove(String id);

  /// Đánh dấu tải lên thất bại (giữ tệp để thử lại).
  Future<void> markFailed(String id);

  /// Thử lại tệp thất bại: về trạng thái chờ tải lên. Tệp không ở trạng thái thất bại thì không đổi.
  Future<void> retry(String id);
}

class AttachmentException implements Exception {
  const AttachmentException(this.problem);
  final AttachmentProblem problem;
  @override
  String toString() => 'AttachmentException($problem)';
}
