/// Chuỗi của Khóa ghi chú (SCR-NOTE-LOCK). TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class NoteLockStrings {
  static const chip = 'Khóa';
  static const chipOn = 'Đã khóa';
  static const back = 'Quay lại';
  static const title = 'Khóa ghi chú';
  static const switchLabel = 'Khóa ghi chú này';
  static const switchSub = 'Chỉ ghi chú này, không ảnh hưởng ghi chú khác';
  static const hideLabel = 'Ẩn xem trước ở danh sách';
  static const hideSub = 'Cũng ẩn khỏi kết quả tìm kiếm (tiêu đề vẫn hiện)';
  static const relockLabel = 'Khóa lại sau';
  static const infoOff = 'Bật để yêu cầu xác thực mỗi khi mở ghi chú này.';
  static const infoOn = 'Mở bằng Face ID/vân tay hoặc mã của thiết bị. Nội dung được che khi app vào nền, nên màn hình đa nhiệm không lộ ghi chú. Cài đặt chỉ áp dụng trên máy này.';
  static const unavailable = 'Khóa ghi chú chưa khả dụng ở bản này (chưa nối xác thực của thiết bị).';
  static const offTitle = 'Tắt khóa ghi chú này?';
  static const offText = 'Ghi chú sẽ lại hiện xem trước trong danh sách và tìm kiếm.';
  static const keep = 'Giữ khóa';
  static const turnOff = 'Tắt khóa';

  // Màn hình khóa
  static const lockedTitle = 'Ghi chú đã khóa';
  static const lockedText = 'Xác thực để xem nội dung.';
  static const unlock = 'Mở bằng sinh trắc học';
  static const authenticating = 'Đang xác thực…';
  static const failed = 'Chưa nhận ra. Hãy thử lại.';
  static const tooMany = 'Sai quá 3 lần. Thử lại sau 30 giây.';
  static const unavailableAuth = 'Thiết bị chưa bật xác thực nên chưa mở được ghi chú này.';
}
