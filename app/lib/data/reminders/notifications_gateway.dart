/// Một thông báo đang chờ ở hệ điều hành: [id] số (do ta đặt) và [payload] chuỗi (do ta ghi lúc lên lịch).
class PendingNotification {
  const PendingNotification({required this.id, this.payload});
  final int id;
  final String? payload;
}

/// Cổng mỏng tới thông báo cục bộ của hệ điều hành (bản thật: plugin `flutter_local_notifications`), để phần còn lại test được không cần plugin.
/// Mọi giờ là UTC. Thông báo chỉ có tiêu đề (không nội dung phụ).
abstract class NotificationsGateway {
  /// Khởi tạo plugin và kênh thông báo; gọi lại không làm gì.
  Future<void> initialize();

  Future<List<PendingNotification>> pending();

  /// Lên lịch (hoặc thay thế nếu đã có cùng [id]) một thông báo hiện lúc [fireAtUtc] với [payload] trả lại khi người dùng chạm vào.
  /// [silent]: hiện không tiếng, không rung.
  Future<void> schedule({required int id, required String title, required DateTime fireAtUtc, required String payload, bool silent = false});

  Future<void> cancel(int id);

  /// Thông báo của app đang được hệ điều hành cho phép?
  Future<bool> isEnabled();

  /// Hiện hộp thoại xin quyền; trả true nếu được cấp.
  Future<bool> requestPermission();

  /// Mở phần cài đặt thông báo của app trong hệ điều hành.
  Future<void> openSettings();

  /// Payload của thông báo người dùng vừa chạm khi app đang chạy.
  Stream<String> get taps;

  /// Payload của thông báo đã mở app từ trạng thái tắt (null nếu app không mở từ thông báo).
  Future<String?> launchPayload();
}
