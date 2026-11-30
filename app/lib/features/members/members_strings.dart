/// Chuỗi của màn Thành viên, gom một chỗ để bước i18n thay một lần. TODO(i18n): chuyển sang ARB.
abstract final class MembersStrings {
  static const title = 'Thành viên';
  static const back = 'Quay lại';
  static const rolesTooltip = 'Vai trò và quyền';
  static const offlineBanner = 'Ngoại tuyến — đây là bản đã tải gần nhất, có thể đã cũ';
  static const searchHint = 'Tìm tên hoặc email';
  static const searchHintName = 'Tìm tên';
  static const all = 'Tất cả';
  static const pending = 'Đang chờ phản hồi';
  static const me = 'Bạn';
  static const invite = 'Mời';
  static const online = 'đang online';
  static const soon = 'Màn này sẽ có ở bước sau';
  static const needNet = 'Cần có mạng để thực hiện thao tác này';
  static const noResultTitle = 'Không tìm thấy ai';
  static const noResultText = 'Thử tên khác hoặc bỏ lọc vai trò.';
  static const aloneTitle = 'Mới có mình bạn';
  static const aloneText = 'Mời đồng đội để cùng xem và sửa ghi chú.';
  static const errorTitle = 'Chưa tải được thành viên';
  static const retry = 'Thử lại';
  static const loading = 'Đang tải thành viên';
  static const cancel = 'Hủy';
  static const saveRole = 'Lưu vai trò';
  static const undo = 'Hoàn tác';
  static const lockOwner = 'Chỉ chuyển được bằng “Chuyển quyền chủ sở hữu”';
  static const lockAdmin = 'Chỉ Chủ sở hữu mới cấp Quản trị viên';
  static const capView = 'Xem';
  static const capComment = 'Bình luận';
  static const capEdit = 'Sửa nội dung';
  static const capManage = 'Quản lý thành viên';

  static String count(int n) => 'Thành viên · $n';
  static String roleFor(String name) => 'Vai trò của $name';
  static String changeRoleOf(String name) => 'Đổi vai trò của $name';
  static String roleChanged(String name, String role) => 'Đã đổi $name thành $role';
  static String viewerWarn(String name) => 'Nếu đang mở ghi chú, $name sẽ chuyển sang chỉ đọc nhưng không mất chữ đã gõ.';
  static String sent(Duration ago) {
    if (ago.inMinutes < 1) return 'Gửi vừa xong';
    if (ago.inHours < 1) return 'Gửi ${ago.inMinutes} phút trước';
    if (ago.inHours < 24) return 'Gửi ${ago.inHours} giờ trước';
    if (ago.inDays == 1) return 'Gửi hôm qua';
    return 'Gửi ${ago.inDays} ngày trước';
  }
}
