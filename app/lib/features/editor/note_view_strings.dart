/// Chuỗi của tìm trong ghi chú (SCR-NOTE-FIND) và gập/mở mục (SCR-NOTE-COLLAPSE). TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class NoteViewStrings {
  static const back = 'Quay lại ghi chú';
  static const loadError = 'Không mở được ghi chú';
  static const retry = 'Thử lại';

  // Tìm
  static const findChip = 'Tìm trong ghi chú';
  static const findHint = 'Tìm trong ghi chú';
  static const none = 'Không có';
  static const prev = 'Kết quả trước';
  static const next = 'Kết quả sau';
  static const matchCase = 'Phân biệt hoa/thường';
  static const clear = 'Xóa từ khóa';
  static const findEmptyDoc = 'Ghi chú này chưa có nội dung để tìm.';
  static String count(int index, int total) => '${index + 1}/$total';
  static String countLabel(int index, int total) => 'Kết quả ${index + 1} trên $total';

  // Gập/mở
  static const collapseChip = 'Gập/mở mục';
  static const collapseTitle = 'Gập/mở mục';
  static const expandAll = 'Mở tất cả';
  static const collapseAll = 'Gập tất cả';
  static const collapseNote = 'Trạng thái gập được nhớ riêng trên máy bạn, không ảnh hưởng người khác trong ghi chú chung.';
  static const noSectionsTitle = 'Chưa có mục nào để gập';
  static const noSectionsText = 'Thêm tiêu đề mục trong ghi chú để gập/mở từng phần.';
  static String hidden(int n) => '$n dòng ẩn';
  static String sectionLabel(String title, bool open) => open ? 'Gập mục $title' : 'Mở mục $title';
}
