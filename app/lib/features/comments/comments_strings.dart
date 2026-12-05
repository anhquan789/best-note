/// Chuỗi của bình luận (SCR-CMT-LIST/NEW/THREAD). TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class CommentsStrings {
  static const title = 'Bình luận';
  static const back = 'Quay lại ghi chú';
  static const backToList = 'Quay lại danh sách bình luận';
  static const retry = 'Thử lại';
  static const offline = 'Ngoại tuyến — bình luận được giữ trên máy và gửi khi có mạng';
  static const unavailableTitle = 'Bình luận chưa khả dụng ở bản này';
  static const unavailableText = 'Ghi chú vẫn dùng bình thường. Bình luận sẽ có khi kết nối máy chủ.';
  static const loadError = 'Không tải được bình luận';
  static const loadErrorText = 'Kiểm tra kết nối rồi thử lại.';
  static const noAccessTitle = 'Không có quyền truy cập';
  static const noAccessText = 'Bạn không có quyền xem ghi chú này nên bình luận không được hiển thị.';
  static const toNotes = 'Về danh sách ghi chú';

  static const filterOpen = 'Đang mở';
  static const filterResolved = 'Đã xử lý';
  static const filterAll = 'Tất cả';
  static const emptyTitle = 'Chưa có bình luận';
  static const emptyText = 'Thêm bình luận vào một đoạn để góp ý đúng chỗ.';
  static const emptyResolved = 'Chưa có bình luận nào đã xử lý.';
  static const orphans = 'Bình luận của đoạn đã xóa';
  static const orphansHint = 'Đoạn gốc đã bị xóa nhưng bình luận không mất: vẫn đọc, trả lời và xử lý được.';
  static const newComment = 'Thêm bình luận';
  static const viewerHint = 'Bạn chỉ xem được bình luận. Người bình luận trở lên mới thêm và trả lời được.';
  static const resolvedBadge = 'Đã xử lý';
  static String replies(int n) => n == 0 ? 'Chưa có trả lời' : '$n trả lời';
  static const deletedComment = 'Bình luận đã xóa';
  static const unknownAuthor = 'Thành viên cũ';
  static const me = 'Bạn';
  static const edited = 'đã sửa';

  static const newTitle = 'Thêm bình luận';
  static const pickBlock = 'Chọn đoạn để bình luận';
  static const changeBlock = 'Gắn vào đoạn khác';
  static const noBlocks = 'Ghi chú chưa có đoạn nào để bình luận.';
  static const emptyBlock = '(đoạn trống)';
  static const bodyHint = 'Viết bình luận…';
  static const send = 'Gửi bình luận';
  static const sending = 'Đang gửi…';
  static const invalid = 'Hãy viết nội dung bình luận.';
  static const failed = 'Chưa gửi được. Thử lại sau.';
  static const forbidden = 'Bạn không có quyền bình luận.';
  static String counter(int n, int max) => '$n/$max';

  static const threadTitle = 'Bình luận';
  static const threadNotFound = 'Không tìm thấy luồng bình luận';
  static const threadNotFoundText = 'Luồng này không còn trong ghi chú.';
  static const orphanBanner = 'Đoạn gốc đã bị xóa — bình luận vẫn còn';
  static const attach = 'Gắn vào đoạn khác';
  static const resolve = 'Đánh dấu đã xử lý';
  static const reopen = 'Mở lại';
  static const reply = 'Gửi trả lời';
  static const replyHint = 'Trả lời…';
  static const edit = 'Sửa';
  static const delete = 'Xóa';
  static const save = 'Lưu';
  static const cancel = 'Hủy';
  static const editTitle = 'Sửa bình luận';
  static const deleteTitle = 'Xóa bình luận này?';
  static const deleteText = 'Bình luận được thay bằng "Bình luận đã xóa"; các trả lời khác vẫn còn.';
  static String resolvedBy(String name) => 'Đã xử lý bởi $name';
}
