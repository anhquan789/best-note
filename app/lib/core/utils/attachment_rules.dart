// Luật tệp đính kèm (SCR-NOTE-ATTACH, Gói WP-02): giới hạn cỡ, loại và tên hợp lệ. Logic thuần.

/// 25 MB mỗi tệp.
const attachmentMaxBytes = 25 * 1024 * 1024;

/// Độ dài tên tệp tối đa (ký tự, gồm phần mở rộng).
const attachmentNameMax = 120;

enum AttachmentProblem { badName, typeNotAllowed, empty, tooLarge }

enum AttachmentKind { image, pdf, document, spreadsheet, presentation, text }

/// Phần mở rộng viết thường, không dấu chấm; null nếu tên không có phần mở rộng.
String? attachmentExtension(String name) {
  final i = name.lastIndexOf('.');
  if (i < 0 || i == name.length - 1) return null;
  return name.substring(i + 1).toLowerCase();
}

/// Loại tệp theo phần mở rộng; null nếu loại không được phép.
AttachmentKind? attachmentKindOf(String name) => _kinds[attachmentExtension(name)];

const _kinds = <String, AttachmentKind>{
  'png': AttachmentKind.image,
  'jpg': AttachmentKind.image,
  'jpeg': AttachmentKind.image,
  'gif': AttachmentKind.image,
  'webp': AttachmentKind.image,
  'heic': AttachmentKind.image,
  'heif': AttachmentKind.image,
  'pdf': AttachmentKind.pdf,
  'doc': AttachmentKind.document,
  'docx': AttachmentKind.document,
  'xls': AttachmentKind.spreadsheet,
  'xlsx': AttachmentKind.spreadsheet,
  'csv': AttachmentKind.spreadsheet,
  'ppt': AttachmentKind.presentation,
  'pptx': AttachmentKind.presentation,
  'txt': AttachmentKind.text,
  'md': AttachmentKind.text,
};

bool isImageName(String name) => attachmentKindOf(name) == AttachmentKind.image;

/// Chuẩn hóa tên người dùng/nền tảng đưa vào: bỏ đường dẫn (lấy phần sau `/` hoặc `\`), bỏ ký tự điều khiển, gộp khoảng trắng, cắt hai đầu.
String cleanAttachmentName(String raw) {
  final last = raw.split(RegExp(r'[/\\]')).last;
  return last.replaceAll(RegExp(r'\s+'), ' ').replaceAll(RegExp(r'\p{Cc}', unicode: true), '').trim();
}

/// Kiểm một tệp sắp đính kèm. null = hợp lệ. Thứ tự: tên → loại → rỗng → quá cỡ.
AttachmentProblem? checkAttachment({required String name, required int sizeBytes}) {
  final n = cleanAttachmentName(name);
  if (n.isEmpty || n.runes.length > attachmentNameMax || n.startsWith('.') || RegExp(r'[:*?"<>|]').hasMatch(n)) return AttachmentProblem.badName;
  if (attachmentKindOf(n) == null) return AttachmentProblem.typeNotAllowed;
  if (sizeBytes <= 0) return AttachmentProblem.empty;
  if (sizeBytes > attachmentMaxBytes) return AttachmentProblem.tooLarge;
  return null;
}

/// Tên chưa trùng trong [existing] (so không phân biệt hoa thường): "a.pdf" đã có thì "a (2).pdf", rồi "a (3).pdf"…
String uniqueAttachmentName(String name, Iterable<String> existing) {
  final taken = {for (final e in existing) e.toLowerCase()};
  if (!taken.contains(name.toLowerCase())) return name;
  final dot = name.lastIndexOf('.');
  final base = dot > 0 ? name.substring(0, dot) : name, ext = dot > 0 ? name.substring(dot) : '';
  for (var n = 2;; n++) {
    final candidate = '$base ($n)$ext';
    if (!taken.contains(candidate.toLowerCase())) return candidate;
  }
}
