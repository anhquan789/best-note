/// Chuỗi của kiểu chữ/tô sáng (SCR-NOTE-TEXTSTYLE) và bảng trong ghi chú (SCR-NOTE-TABLE). TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class NoteFormatStrings {
  static const touchBlockFirst = 'Chạm vào một khối trước';

  // Kiểu chữ
  static const styleButton = 'Kiểu chữ và tô sáng';
  static const styleTitle = 'Kiểu chữ và tô sáng';
  static const styleHint = 'Chọn kiểu và màu tô cho khối đang chọn (tô cả khối).';
  static const styleSection = 'Kiểu chữ (áp dụng cho khối đang chọn)';
  static const highlightSection = 'Màu tô sáng';
  static const styleHeading = 'Tiêu đề';
  static const styleSubheading = 'Tiêu đề phụ';
  static const styleBody = 'Nội dung';
  static const styleMono = 'Monospace';
  static const noHighlight = 'Bỏ tô sáng';
  static const highlightNames = ['Vàng', 'Xanh lá', 'Xanh dương', 'Đỏ', 'Cam'];
  static String highlightLabel(int n) => 'Tô màu ${highlightNames[n - 1]}';
  static const close = 'Xong';

  // Bảng
  static const tableButton = 'Chèn bảng';
  static const addRow = 'Hàng';
  static const addCol = 'Cột';
  static const delRow = 'Xóa hàng';
  static const delCol = 'Xóa cột';
  static const addRowLabel = 'Thêm hàng sau hàng đang chọn';
  static const addColLabel = 'Thêm cột sau cột đang chọn';
  static const options = 'Tùy chọn bảng';
  static const headerRow = 'Hàng đầu là tiêu đề';
  static const deleteTable = 'Xóa bảng';
  static const tableHint = 'Chạm một ô để sửa. Hàng và cột mới chèn sau ô đang chọn. Tối đa 6 cột và 20 hàng.';
  static const maxRows = 'Tối đa 20 hàng';
  static const maxCols = 'Tối đa 6 cột';
  static const minRows = 'Bảng cần ít nhất 1 hàng';
  static const minCols = 'Bảng cần ít nhất 1 cột';
  static String size(int rows, int cols) => '$rows hàng × $cols cột';
  static String cellLabel(int row, int col) => 'Hàng $row, cột $col';
  static String tableLabel(int rows, int cols) => 'Bảng $rows hàng $cols cột';
}
