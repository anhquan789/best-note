/// Mục lục và thời gian đọc của ghi chú (SCR-NOTE-OUTLINE, Gói WP-03). Logic thuần, không phụ thuộc giao diện hay dữ liệu.

/// Một khối của ghi chú, chỉ giữ phần cần cho mục lục.
class OutlineBlock {
  const OutlineBlock(this.id, this.text, {this.isHeading = false});
  final String id, text;
  final bool isHeading;
}

class OutlineEntry {
  const OutlineEntry({required this.blockId, required this.title});
  final String blockId, title;
}

/// Mục lục chỉ hiện khi có từ chừng này tiêu đề (không rỗng) trở lên.
const outlineMinHeadings = 3;

/// Các tiêu đề không rỗng theo thứ tự trong ghi chú; rỗng (không có mục lục) nếu ít hơn [outlineMinHeadings] tiêu đề.
List<OutlineEntry> outlineOf(List<OutlineBlock> blocks) => throw UnimplementedError();

class ReadStats {
  const ReadStats({required this.words, required this.minutes});

  /// Số từ (chữ Latin tính theo từ; chữ Hán/kana tính từng ký tự).
  final int words;

  /// Số phút đọc, làm tròn lên; 0 khi không có chữ nào.
  final int minutes;
}

/// Đếm từ và thời gian đọc (200 từ/phút cho chữ Latin, 500 ký tự/phút cho chữ Hán/kana).
ReadStats readStats(Iterable<String> texts) => throw UnimplementedError();
