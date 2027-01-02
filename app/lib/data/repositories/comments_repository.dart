import '../comments/comments.dart';

/// Bình luận của ghi chú (SCR-CMT-*, Gói WP-07). Bản thật lưu cục bộ + xếp outbox rồi đồng bộ lên máy chủ (lát sau); bản giả cho debug và test.
/// Quyền thêm/sửa (từ người bình luận trở lên) PHẢI do Security Rules thực thi; giao diện chỉ ẩn/khóa nút.
abstract class CommentsRepository {
  /// Mọi luồng của ghi chú (thứ tự bất kỳ). Ném [CommentException] nếu không tải được.
  Future<List<CommentThread>> load(String noteId);

  /// Thêm hoặc thay cả luồng theo mã (idempotent: lưu lại cùng mã là cùng một luồng).
  Future<void> save(CommentThread thread);
}

enum CommentError { forbidden, invalid, notFound, unavailable, failed }

class CommentException implements Exception {
  const CommentException(this.error);
  final CommentError error;
  @override
  String toString() => 'CommentException($error)';
}
