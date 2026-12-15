/// Cổng mỏng tới bảng chia sẻ/lưu tệp của hệ điều hành (bản thật: `share_plus`), để phần còn lại test được không cần plugin.
abstract class FileShareGateway {
  /// Mở bảng chia sẻ cho tệp ở [path]; true nếu người dùng đã chọn nơi gửi/lưu (hoặc nền tảng không cho biết), false nếu đóng bảng.
  Future<bool> shareFile({required String path, required String name, required String mimeType});
}
