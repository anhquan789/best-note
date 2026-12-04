/// Chuỗi của Xuất ghi chú (SCR-NOTE-EXPORT). TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class NoteExportStrings {
  static const chip = 'Xuất';
  static const back = 'Quay lại';
  static const title = 'Xuất ghi chú';
  static const loadError = 'Không mở được ghi chú';
  static const retry = 'Thử lại';
  static const format = 'Định dạng';
  static const markdown = 'Markdown';
  static const text = 'Văn bản';
  static const pdf = 'PDF';
  static const pdfUnavailable = 'PDF chưa khả dụng ở bản này (chưa có bộ tạo PDF). Dùng Markdown hoặc Văn bản.';
  static const offlineOk = 'Tạo ngay trên máy, dùng được khi ngoại tuyến.';
  static const notIncluded = 'Bình luận và tệp đính kèm chưa được đưa vào tệp xuất.';
  static const create = 'Tạo tệp';
  static const creating = 'Đang tạo tệp…';
  static const done = 'Đã tạo tệp';
  static const share = 'Chia sẻ';
  static const shareUnavailable = 'Chia sẻ tệp chưa khả dụng ở bản này.';
  static const shared = 'Đã chuyển tệp tới hộp thoại chia sẻ';
  static const shareFailed = 'Chưa chia sẻ được tệp.';
  static const again = 'Xuất lại với tùy chọn khác';
  static const previewTitle = 'Xem trước';
  static const untitled = 'Ghi chú không tên';
  static String size(int bytes) => bytes < 1024 ? '$bytes B' : '${(bytes / 1024).toStringAsFixed(1)} KB';
  static String fileInfo(String name, int bytes) => '$name · ${size(bytes)}';
}
