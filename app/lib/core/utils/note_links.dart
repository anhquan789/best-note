// Liên kết giữa ghi chú (SCR-NOTE-BACKLINK, Gói WP-04): `[[Tiêu đề]]` trong văn bản, tra ngược "Được nhắc ở". Logic thuần.

/// Độ dài tối đa của tiêu đề trong một liên kết.
const noteLinkMaxTitle = 120;

/// Một liên kết tìm thấy trong văn bản: [title] đã cắt khoảng trắng, [start]/[end] là khoảng của cả `[[...]]` trong văn bản gốc.
class NoteLinkRef {
  const NoteLinkRef(this.title, this.start, this.end);
  final String title;
  final int start, end;
}

/// Chuỗi chèn vào văn bản cho liên kết tới [title].
String linkToken(String title) => '';

/// Mọi liên kết `[[...]]` trong [text] theo thứ tự xuất hiện; bỏ liên kết rỗng, quá dài hoặc có xuống dòng/ngoặc lồng nhau.
List<NoteLinkRef> parseNoteLinks(String text) => const [];

/// Ghi chú có thể được liên kết tới.
class LinkTarget {
  const LinkTarget(this.id, this.title);
  final String id, title;
}

/// Một liên kết đã tra: [noteId] null nghĩa là ghi chú đích không còn (đã xóa hoặc đổi tên).
class ResolvedLink {
  const ResolvedLink(this.title, this.noteId);
  final String title;
  final String? noteId;
}

/// Tra các liên kết trong [texts] tới [notes] (so khớp không phân biệt hoa/thường và dấu); mỗi tiêu đề một lần, theo thứ tự xuất hiện.
List<ResolvedLink> resolveLinks(Iterable<String> texts, List<LinkTarget> notes) => const [];

/// Ghi chú nguồn để tìm ngược.
class LinkSource {
  const LinkSource({required this.id, required this.title, required this.blocks});
  final String id, title;
  final List<String> blocks;
}

/// Một ghi chú nhắc tới ghi chú đích, kèm đoạn trích quanh liên kết đầu tiên.
class Backlink {
  const Backlink({required this.noteId, required this.title, required this.snippet, required this.ranges});
  final String noteId, title, snippet;

  /// Khoảng cần tô sáng trong [snippet].
  final List<(int, int)> ranges;
}

/// Các ghi chú trong [sources] có liên kết tới ghi chú [targetTitle] (không tính chính nó [targetId]); sắp theo tiêu đề.
List<Backlink> backlinksOf(String targetId, String targetTitle, List<LinkSource> sources) => const [];
