// Tìm trong một ghi chú (SCR-NOTE-FIND, Gói WP-03). Logic thuần: tìm theo khối, nhảy giữa kết quả.

class FindBlock {
  const FindBlock(this.id, this.text);
  final String id, text;
}

/// Một chỗ khớp: khối [blockId], khoảng [start, end) trong văn bản gốc của khối.
class FindMatch {
  const FindMatch(this.blockId, this.start, this.end);
  final String blockId;
  final int start, end;
}

/// Các chỗ khớp của [query] theo thứ tự khối rồi vị trí. Mặc định bỏ dấu, không phân biệt hoa/thường, toàn/bán chiều (như tìm ghi chú);
/// [matchCase] = so khớp nguyên văn (phân biệt hoa/thường và dấu). Tối đa [limit] kết quả.
List<FindMatch> findInNote(List<FindBlock> blocks, String query, {bool matchCase = false, int limit = 500}) => const [];

/// Chỉ số kết quả kế tiếp ([delta] = +1) hoặc trước ([delta] = -1), vòng tròn; 0 khi không có kết quả.
int stepMatch(int current, int count, int delta) => 0;
