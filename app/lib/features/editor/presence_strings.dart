/// Chuỗi của SCR-EDIT-PRESENCE. TODO(i18n): chuyển sang ARB cùng lát i18n của Ghi chú.
class PresenceStrings {
  static String title(int total) => 'Đang xem · $total';
  static const me = 'Bạn';
  static const typing = 'Đang gõ';
  static const viewing = 'Đang xem';
  static String more(int n) => '+$n';
  static const barFew = 'Ảnh của họ hiện ở đầu ghi chú. Khi họ thoát, ảnh tự biến mất.';
  static String barMany(int n) => 'Thanh ghi chú chỉ đủ chỗ cho vài ảnh — số “+$n” là người còn lại. Danh sách dưới đây có đủ tên.';
  static const offline = 'Bạn đang ngoại tuyến nên app không hiện người đang xem và cũng không báo lỗi. Bạn vẫn đọc và sửa bình thường; mọi thay đổi gộp khi có mạng.';
  static const unavailableTitle = 'Chưa xem được người đang mở ghi chú';
  static const unavailableText = 'Tính năng này chưa khả dụng ở bản này. Bạn vẫn đọc và sửa ghi chú bình thường.';
  static const lockedTitle = 'Ghi chú đang khóa';
  static const lockedText = 'Mở khóa ghi chú để xem ai đang mở nó.';
  static String row(String name, String role, String state) => '$name, $role, $state';
  static const barHint = 'Chạm để xem đủ tên';
}
