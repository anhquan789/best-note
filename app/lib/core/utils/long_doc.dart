// Ghi chú dài (SCR-EDIT-LONG, Gói WP-03): ngưỡng bật chế độ dựng lười, ước lượng vị trí khối và mục đang đọc. Logic thuần.
import 'note_outline.dart';

/// Từ chừng này khối trở lên thì dựng lười (chỉ các khối gần màn hình).
const longDocMinBlocks = 200;

bool isLongDoc(int blockCount) => blockCount >= longDocMinBlocks;

/// Số dòng tối đa của một khối trong chế độ dài (phần dư cuộn trong ô); khớp prototype `--rowh`.
const longRowLines = 2;

/// Bảng trong chế độ dài cao bằng chừng này hàng, phần dư cuộn trong bảng.
const longTableRows = 4;

/// Chiều cao cố định của một hàng khối: [longRowLines] dòng chữ ([bodySize] đã nhân cỡ chữ hệ thống) cộng [padding] dọc.
double longRowExtent({required double bodySize, required double lineHeight, required double padding}) => 0;

/// Bố cục các hàng có chiều cao biết trước: vị trí chính xác của từng khối mà không cần dựng các khối phía trên.
class LongDocLayout {
  LongDocLayout(List<double> extents);

  int get count => 0;

  /// Tổng chiều cao mọi hàng.
  double get total => 0;

  double extentOf(int index) => 0;

  /// Vị trí đầu hàng [index] (kẹp trong `0..count-1`).
  double offsetOf(int index) => 0;

  /// Hàng chứa vị trí [offset] (kẹp trong `0..count-1`; 0 khi rỗng).
  int indexAt(double offset) => 0;
}

/// Tiêu đề mục chứa khối [index] (tiêu đề gần nhất ở hoặc trước khối đó); null nếu chưa có tiêu đề nào.
String? sectionAt(List<OutlineBlock> blocks, int index) {
  for (var i = (index < blocks.length ? index : blocks.length - 1); i >= 0; i--) {
    final b = blocks[i];
    if (b.isHeading && b.text.trim().isNotEmpty) return b.text.trim();
  }
  return null;
}
