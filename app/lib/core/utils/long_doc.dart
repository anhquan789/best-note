// Ghi chú dài (SCR-EDIT-LONG, Gói WP-03): ngưỡng bật chế độ dựng lười, ước lượng vị trí khối và mục đang đọc. Logic thuần.
import 'note_outline.dart';

/// Từ chừng này khối trở lên thì dựng lười (chỉ các khối gần màn hình).
const longDocMinBlocks = 200;

bool isLongDoc(int blockCount) => blockCount >= longDocMinBlocks;

/// Chiều cao trung bình mỗi khối ước lượng từ tổng chiều dài cuộn; 0 khi chưa có số liệu.
double averageExtent({required double scrollableExtent, required double headerExtent, required int blockCount}) {
  if (blockCount <= 0) return 0;
  final rows = scrollableExtent - headerExtent;
  return rows <= 0 ? 0 : rows / blockCount;
}

/// Vị trí cuộn ước lượng để khối thứ [index] nằm ở đầu vùng cuộn.
double estimatedOffsetOf(int index, {required double averageExtent, required double headerExtent}) => headerExtent + index * averageExtent;

/// Chỉ số khối ước lượng đang ở đầu vùng cuộn tại [offset], luôn nằm trong `0..blockCount-1`.
int estimatedIndexAt(double offset, {required double averageExtent, required double headerExtent, required int blockCount}) {
  if (averageExtent <= 0 || blockCount <= 0) return 0;
  return ((offset - headerExtent) / averageExtent).floor().clamp(0, blockCount - 1);
}

/// Tiêu đề mục chứa khối [index] (tiêu đề gần nhất ở hoặc trước khối đó); null nếu chưa có tiêu đề nào.
String? sectionAt(List<OutlineBlock> blocks, int index) {
  for (var i = (index < blocks.length ? index : blocks.length - 1); i >= 0; i--) {
    final b = blocks[i];
    if (b.isHeading && b.text.trim().isNotEmpty) return b.text.trim();
  }
  return null;
}
