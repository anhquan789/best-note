import 'note_export.dart';

/// Lỗi ghi/chia sẻ tệp xuất; [message] là bản tiếng Việt của mã lỗi (hiển thị bằng `context.l10n.errMsg`).
class ExportFileException implements Exception {
  ExportFileException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Nơi đưa tệp đã tạo ra ngoài app (hộp thoại chia sẻ / lưu vào Tệp). Bản thật: `LocalNoteFileSink` + `share_plus`; bản giả cho debug và test.
abstract class NoteFileSink {
  /// true nếu người dùng đã chia sẻ/lưu; false nếu hủy. Lỗi ghi/chia sẻ ném [ExportFileException].
  Future<bool> share(ExportedNote file);
}
