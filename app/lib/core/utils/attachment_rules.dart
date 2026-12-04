// Luật tệp đính kèm (SCR-NOTE-ATTACH, Gói WP-02): giới hạn cỡ, loại và tên hợp lệ. Logic thuần.

/// 25 MB mỗi tệp.
const attachmentMaxBytes = 25 * 1024 * 1024;

/// Độ dài tên tệp tối đa (ký tự, gồm phần mở rộng).
const attachmentNameMax = 120;

enum AttachmentProblem { badName, typeNotAllowed, empty, tooLarge }

enum AttachmentKind { image, pdf, document, spreadsheet, presentation, text }

/// Phần mở rộng viết thường, không dấu chấm; null nếu tên không có phần mở rộng.
String? attachmentExtension(String name) => throw UnimplementedError();

/// Loại tệp theo phần mở rộng; null nếu loại không được phép.
AttachmentKind? attachmentKindOf(String name) => throw UnimplementedError();

bool isImageName(String name) => attachmentKindOf(name) == AttachmentKind.image;

/// Chuẩn hóa tên người dùng/nền tảng đưa vào: bỏ đường dẫn (lấy phần sau `/` hoặc `\`), bỏ ký tự điều khiển, gộp khoảng trắng, cắt hai đầu.
String cleanAttachmentName(String raw) => throw UnimplementedError();

/// Kiểm một tệp sắp đính kèm. null = hợp lệ. Thứ tự: tên → loại → rỗng → quá cỡ.
AttachmentProblem? checkAttachment({required String name, required int sizeBytes}) => throw UnimplementedError();

/// Tên chưa trùng trong [existing] (so không phân biệt hoa thường): "a.pdf" đã có thì "a (2).pdf", rồi "a (3).pdf"…
String uniqueAttachmentName(String name, Iterable<String> existing) => throw UnimplementedError();
