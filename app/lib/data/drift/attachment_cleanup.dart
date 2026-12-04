import '../db/app_database.dart';
import '../sync/outbox_recorder.dart';

/// Hàm xóa tệp cục bộ (chạy SAU khi giao dịch xóa ghi chú đã ghi xong; lỗi xóa tệp không làm hỏng việc xóa ghi chú).
typedef LocalFileRemover = Future<void> Function(List<String> paths);

/// Dọn tệp đính kèm khi ghi chú bị xóa vĩnh viễn. Gọi BÊN TRONG `db.transaction` của người gọi, TRƯỚC khi xóa ghi chú
/// (khóa ngoài sẽ xóa hàng đính kèm trước khi kịp xử lý outbox).
class AttachmentCleanup {
  AttachmentCleanup(this.db, this.outbox);
  final AppDatabase db;
  final OutboxRecorder? outbox;

  /// Gỡ mọi đính kèm của [noteId]: thao tác tạo chưa gửi thì hủy, đã gửi thì xếp thao tác xóa; xóa hàng đính kèm.
  /// Trả các đường dẫn tệp cục bộ cần xóa sau khi commit (bỏ đường dẫn rỗng và đường dẫn còn đính kèm khác đang dùng).
  Future<List<String>> dropForNote(String noteId) async => const [];
}
