/// Chuỗi của lớp khóa ứng dụng (`AppLockGate`), đặt ở `core` vì lớp này bọc cả app (không import ngược từ `features`).
/// TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class AppLockStrings {
  static const failed = 'Xác thực chưa thành công. Hãy thử lại.';
  static const tooMany = 'Thử sai quá nhiều lần. Hãy đợi một lúc rồi thử lại.';
  static const unavailable = 'Thiết bị chưa bật khóa màn hình hoặc sinh trắc học.';
  static const lockedTitle = 'Ứng dụng đã khóa';
  static const lockedSub = 'Xác thực để tiếp tục xem ghi chú.';
  static const unlock = 'Mở khóa';
  static const authenticating = 'Đang xác thực…';
}
