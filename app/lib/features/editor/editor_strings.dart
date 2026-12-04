/// Chuỗi của trình soạn thảo ở chế độ chỉ đọc (SCR-EDIT-READONLY) và mục lục (SCR-NOTE-OUTLINE). TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class EditorStrings {
  static const chipViewer = 'Chỉ xem';
  static const chipCommenter = 'Chỉ bình luận';
  static const bannerViewer = 'Chỉ xem: nội dung cập nhật theo thời gian thực nhưng bạn không gõ được.';
  static const bannerCommenter = 'Bạn đọc và bình luận được, chưa sửa được nội dung.';
  static const checkBlocked = 'Bạn chỉ có quyền xem nên không đổi được ô này';

  static const rejectedTitle = 'Thay đổi của bạn bị từ chối';
  static const rejectedText = 'Quyền của bạn bị hạ xuống lúc đang ngoại tuyến. Bản nháp vẫn giữ trên máy để bạn sao chép.';
  static const draftCaption = 'Bản nháp trên máy';
  static const copyDraft = 'Sao chép bản nháp';
  static const draftCopied = 'Đã sao chép bản nháp';
  static const rejectedDetails = 'Chi tiết bị từ chối';

  static const outline = 'Mục lục';
  static const outlineClose = 'Đóng';
  static const toTop = 'Lên đầu ghi chú';
  static const toBottom = 'Xuống cuối ghi chú';
  static String sectionNow(String title) => 'Đang ở mục $title';
  static String words(int n) => '$n từ';
  static String readMinutes(int m) => '~$m phút đọc';
  static String outlineItem(String title) => 'Đến mục $title';
  static String attachmentsChip(int n) => 'Tệp đính kèm · $n';
  static String imagesChip(int n) => 'Ảnh · $n';

  /// Lối vào Bình luận (SCR-CMT-LIST) kèm số luồng đang mở.
  static String commentsChip(int n) => n == 0 ? 'Bình luận' : 'Bình luận · $n';
}
