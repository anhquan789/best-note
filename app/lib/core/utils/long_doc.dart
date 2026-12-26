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
double longRowExtent({required double bodySize, required double lineHeight, required double padding}) => bodySize * lineHeight * longRowLines + padding;

/// Bố cục các hàng có chiều cao biết trước: vị trí chính xác của từng khối mà không cần dựng các khối phía trên.
class LongDocLayout {
  LongDocLayout(List<double> extents)
      : _extents = List.unmodifiable(extents),
        _starts = _prefix(extents);

  final List<double> _extents;

  /// `_starts[i]` = tổng chiều cao các hàng trước hàng i; phần tử cuối là tổng chiều cao.
  final List<double> _starts;

  static List<double> _prefix(List<double> extents) {
    final starts = List<double>.filled(extents.length + 1, 0);
    for (var i = 0; i < extents.length; i++) {
      starts[i + 1] = starts[i] + extents[i];
    }
    return starts;
  }

  int get count => _extents.length;

  /// Tổng chiều cao mọi hàng.
  double get total => _starts.last;

  double extentOf(int index) => _extents[index];

  /// Vị trí đầu hàng [index] (kẹp trong `0..count-1`).
  double offsetOf(int index) => count == 0 ? 0 : _starts[index.clamp(0, count - 1)];

  /// Hàng chứa vị trí [offset] (kẹp trong `0..count-1`; 0 khi rỗng).
  int indexAt(double offset) {
    if (count == 0 || offset <= 0) return 0;
    var lo = 0, hi = count - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (_starts[mid] <= offset) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo;
  }
}

/// Tiêu đề mục chứa khối [index] (tiêu đề gần nhất ở hoặc trước khối đó); null nếu chưa có tiêu đề nào.
String? sectionAt(List<OutlineBlock> blocks, int index) {
  for (var i = (index < blocks.length ? index : blocks.length - 1); i >= 0; i--) {
    final b = blocks[i];
    if (b.isHeading && b.text.trim().isNotEmpty) return b.text.trim();
  }
  return null;
}
