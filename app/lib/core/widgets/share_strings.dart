/// Chuỗi của màn chia sẻ, gom một chỗ cho bước i18n. TODO(i18n): chuyển sang ARB.
abstract final class ShareStrings {
  static const share = 'Chia sẻ';
  static const sheetTitle = 'Chia sẻ ghi chú';
  static const whoCanOpen = 'Ai có thể mở';
  static const link = 'Liên kết';
  static const publicOn = 'Liên kết công khai đang bật';
  static const publicOnText = 'Chỉ xem, không bình luận, không cần tài khoản. Tắt là ngừng dùng ngay.';
  static const publicOption = 'Bất kỳ ai có liên kết';
  static const publicOptionText = 'Chỉ xem, không cần tài khoản';
  static const adminOnly = 'Quản trị viên trở lên';
  static const warnTitle = 'Ai có liên kết đều xem được';
  static const warnText = 'Kể cả người ngoài team và người không có tài khoản. Bạn tắt được bất cứ lúc nào, liên kết ngừng dùng ngay.';
  static const warnYes = 'Bật liên kết công khai';
  static const cancel = 'Hủy';
  static const noExtra = 'Liên kết không cấp thêm quyền';
  static const capView = 'Xem';
  static const capComment = 'Bình luận';
  static const capEdit = 'Sửa';
  static const roleViewer = 'Người xem';
  static const roleCommenter = 'Bình luận';
  static const roleEditor = 'Chỉnh sửa';
  static const changeRoles = 'Đổi vai trò ở Thành viên';
  static const anatomy = 'Tên miền của app + mã ngẫu nhiên. Liên kết không chứa tiêu đề hay nội dung ghi chú.';
  static const copy = 'Sao chép liên kết';
  static const copied = 'Đã sao chép';
  static const copiedToast = 'Đã sao chép liên kết';
  static const send = 'Gửi…';
  static const soon = 'Bảng chia sẻ của hệ điều hành sẽ có ở bước sau';
  static const noLinkYet = 'Chưa có liên kết — cần mạng để tạo';
  static const unavailableText = 'Chia sẻ bằng liên kết chưa khả dụng ở bản này.';
  static const offlineNoLink = 'Ngoại tuyến — cần mạng để tạo liên kết cho ghi chú này.';
  static const offlineHasLink = 'Ngoại tuyến — liên kết đã tạo sẵn vẫn chia sẻ được.';
  static const needNetPublic = 'Cần mạng để bật liên kết công khai';
  static const trashTitle = 'Ghi chú đang trong thùng rác';
  static const trashText = 'Khôi phục ghi chú trước khi chia sẻ.';
  static const noAccessTitle = 'Bạn không có quyền xem ghi chú này';
  static const noAccessText = 'Chỉ người xem được ghi chú mới chia sẻ được liên kết.';
  static const close = 'Đóng';
  static const retry = 'Thử lại';
  static const loading = 'Đang tải trạng thái chia sẻ';

  static String members(String ws) => 'Thành viên của $ws';
  static const membersText = 'Mỗi người mở với đúng vai trò của mình';
  static String roleHelp(String ws) => 'Mỗi người mở với đúng vai trò của mình trong $ws. Thử xem từng vai trò thấy gì:';
}
