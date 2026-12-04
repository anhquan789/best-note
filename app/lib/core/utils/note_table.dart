// Bảng trong ghi chú (SCR-NOTE-TABLE, Gói WP-04). Logic thuần: thêm/xóa hàng cột, giới hạn, mã hóa lưu trữ, văn bản và Markdown.

const tableMaxCols = 6;
const tableMaxRows = 20;

typedef TableCells = List<List<String>>;

/// Bảng trống [rows] × [cols] (mặc định 3 × 3), kẹp trong 1..giới hạn.
TableCells newTable({int rows = 3, int cols = 3}) => const [];

/// Chèn một hàng trống SAU hàng [after]; null khi đã đủ [tableMaxRows].
TableCells? addRow(TableCells cells, int after) => null;

/// Chèn một cột trống SAU cột [after]; null khi đã đủ [tableMaxCols].
TableCells? addCol(TableCells cells, int after) => null;

/// Xóa hàng [at]; null khi bảng chỉ còn một hàng.
TableCells? deleteRow(TableCells cells, int at) => null;

/// Xóa cột [at]; null khi bảng chỉ còn một cột.
TableCells? deleteCol(TableCells cells, int at) => null;

TableCells setCell(TableCells cells, int row, int col, String value) => cells;

/// Mã hóa để lưu (JSON). [decodeTable] đọc lại.
String encodeTable(TableCells cells, {bool header = true}) => '';

/// Đọc lại; dữ liệu hỏng/thiếu không làm sập: về bảng 1 × 1 trống, hàng ngắn được bù ô trống, vượt giới hạn bị cắt.
({TableCells cells, bool header}) decodeTable(String body) => (cells: const [], header: true);

/// Các ô, cách nhau bằng tab, mỗi hàng một dòng.
String tableToText(TableCells cells) => '';

/// Bảng Markdown (`| a | b |`, dòng phân cách sau hàng đầu); ký tự `|` và xuống dòng trong ô được thoát/đổi.
String tableToMarkdown(TableCells cells, {bool header = true}) => '';
