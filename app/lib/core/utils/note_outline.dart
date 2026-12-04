// Mục lục và thời gian đọc của ghi chú (SCR-NOTE-OUTLINE, Gói WP-03). Logic thuần, không phụ thuộc giao diện hay dữ liệu.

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
List<OutlineEntry> outlineOf(List<OutlineBlock> blocks) {
  final entries = [
    for (final b in blocks)
      if (b.isHeading && b.text.trim().isNotEmpty) OutlineEntry(blockId: b.id, title: b.text.trim()),
  ];
  return entries.length < outlineMinHeadings ? const [] : entries;
}

class ReadStats {
  const ReadStats({required this.words, required this.minutes});

  /// Số từ (chữ Latin tính theo từ; chữ Hán/kana tính từng ký tự).
  final int words;

  /// Số phút đọc, làm tròn lên; 0 khi không có chữ nào.
  final int minutes;
}

/// Đếm từ và thời gian đọc (200 từ/phút cho chữ Latin, 500 ký tự/phút cho chữ Hán/kana).
ReadStats readStats(Iterable<String> texts) {
  var latin = 0, cjk = 0;
  for (final text in texts) {
    for (final token in text.split(RegExp(r'\s+'))) {
      if (token.isEmpty) continue;
      // Tách chữ Hán/kana (mỗi ký tự một đơn vị) khỏi phần còn lại của token.
      final rest = StringBuffer();
      for (final r in token.runes) {
        if (_isCjk(r)) {
          cjk++;
          rest.write(' ');
        } else {
          rest.writeCharCode(r);
        }
      }
      for (final part in rest.toString().split(' ')) {
        if (part.isNotEmpty && _wordChar.hasMatch(part)) latin++;
      }
    }
  }
  final words = latin + cjk;
  if (words == 0) return const ReadStats(words: 0, minutes: 0);
  final m = (latin / 200 + cjk / 500).ceil();
  return ReadStats(words: words, minutes: m < 1 ? 1 : m);
}

final _wordChar = RegExp(r'[\p{L}\p{N}]', unicode: true);

bool _isCjk(int r) => (r >= 0x4E00 && r <= 0x9FFF) || (r >= 0x3400 && r <= 0x4DBF) || (r >= 0x3040 && r <= 0x30FF) || (r >= 0xFF66 && r <= 0xFF9F) || (r >= 0xAC00 && r <= 0xD7AF);
