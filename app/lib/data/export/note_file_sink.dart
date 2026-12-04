import 'note_export.dart';

/// Nơi đưa tệp đã tạo ra ngoài app (hộp thoại chia sẻ / lưu vào Tệp). Bản thật: `share_plus` (TODO); bản giả cho debug và test.
abstract class NoteFileSink {
  /// true nếu người dùng đã chia sẻ/lưu; false nếu hủy hoặc thất bại.
  Future<bool> share(ExportedNote file);
}
