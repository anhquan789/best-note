import '../../data/repositories/workspace_admin_repository.dart';

/// Chuỗi của nhóm màn quản trị không gian (SCR-WS-SETTINGS/ROLES/MEMBER-DETAIL/SWITCHER). TODO(i18n): chuyển sang ARB.
abstract final class WsAdminStrings {
  // Chung
  static const back = 'Quay lại';
  static const soon = 'Màn này sẽ có ở bước sau';
  static const needNet = 'Cần có mạng để thực hiện thao tác này';
  static const unavailable = 'Tính năng này chưa khả dụng ở bản này';
  static const retry = 'Thử lại';
  static const cancel = 'Hủy';

  // Cài đặt không gian
  static const settingsTitle = 'Cài đặt không gian làm việc';
  static const offlineSettings = 'Ngoại tuyến — chưa thể đổi tên hay màu';
  static const nameLabel = 'Tên không gian làm việc';
  static const colorLabel = 'Màu';
  static const onlyAdminEdits = 'Chỉ Chủ sở hữu và Quản trị viên đổi được tên và màu.';
  static const save = 'Lưu thay đổi';
  static const saved = 'Đã lưu';
  static const people = 'Mọi người';
  static const members = 'Thành viên';
  static const inviteLinks = 'Liên kết mời';
  static const inviteLinksSub = 'Hạn dùng, thu hồi';
  static const rolesRow = 'Vai trò và quyền';
  static const rolesSub = 'Ai làm được gì';
  static const data = 'Dữ liệu';
  static const export = 'Xuất dữ liệu';
  static const exportSub = 'Tải bản sao ghi chú';
  static const leaveMemberSub = 'Rời khỏi không gian này';
  static const ownership = 'Quyền sở hữu';
  static const transfer = 'Chuyển quyền chủ sở hữu';
  static const transferSub = 'Bạn trở thành Quản trị viên';
  static const leave = 'Rời khỏi';
  static const leaveSub = 'Cần chuyển quyền trước';
  static const deleteWs = 'Xóa không gian làm việc';
  static const deleteSub = 'Cần gõ tên để xác nhận';
  static const noOwnerRows = 'Bạn không có mục chuyển quyền hay xóa vì chỉ Chủ sở hữu mới có.';
  static const noOwnerTitle = 'Không gian này đang gặp lỗi quyền sở hữu';
  static const noOwnerText = 'Không tìm thấy chủ sở hữu của không gian này. Đây là lỗi bất thường, không phải trạng thái bình thường của app. Bạn vẫn xem được nội dung theo quyền hiện có. Hãy liên hệ hỗ trợ để được khôi phục; app không cho phép tự nhận quyền chủ sở hữu.';
  static const contactSupport = 'Liên hệ hỗ trợ';
  static const viewMembersReadOnly = 'Xem thành viên (chỉ đọc)';
  static const switchWs = 'Chuyển không gian làm việc';
  static const loadErrorTitle = 'Chưa tải được không gian';

  // Vai trò và quyền
  static const rolesTitle = 'Vai trò và quyền';
  static const rolesIntro = 'Chạm một vai trò để xem họ làm được gì. Vai trò cao có đủ quyền của vai trò thấp.';
  static const myRole = 'Về vai trò của tôi';
  static const yes = 'Có';
  static const conditional = 'Có điều kiện';
  static const no = 'Không';
  static const legend = 'Có · Có điều kiện (chạm dòng để xem) · Không';

  // Chi tiết thành viên
  static const memberTitle = 'Thành viên';
  static const roleSection = 'Vai trò';
  static const changeRole = 'Đổi vai trò';
  static const willBeAbleTo = 'Họ sẽ làm được';
  static const dangerZone = 'Vùng cần cẩn thận';
  static const keepNotes = 'Ghi chú họ đã tạo vẫn ở lại cho team.';
  static const removeMember = 'Xóa thành viên';
  static const mine = 'Của bạn';
  static const undo = 'Hoàn tác';
  static const offlineMember = 'Cần có mạng — đổi vai trò và xóa là thay đổi quyền';
  static const memberGone = 'Thành viên này không còn trong không gian làm việc';
  static const lastOwnerCannot = 'Chủ sở hữu không xóa được qua đây. Dùng “Chuyển quyền chủ sở hữu”.';
  static const youCannotChangeSelf = 'Bạn không thể đổi vai trò của chính mình';

  // Chuyển nhanh
  static const switcherTitle = 'Chuyển không gian làm việc';
  static const switcherOffline = 'Ngoại tuyến — chỉ mở được mục đã tải trước';
  static const single = 'Bạn mới ở một nơi. Tạo thêm hoặc tham gia bằng lời mời.';
  static const create = 'Tạo mới';
  static const haveInvite = 'Có lời mời';
  static const current = 'Đang mở';

  static String removeTitle(String name) => 'Xóa $name khỏi không gian?';
  static String removeText(String name) => '$name sẽ không còn xem được không gian này. Ghi chú họ đã tạo vẫn ở lại cho team.';
  static String removed(String name) => 'Đã xóa $name';
  static String unread(int n) => n > 99 ? '99+ chưa đọc' : '$n chưa đọc';
  static String removedFrom(String name) => 'Bạn đã bị gỡ khỏi “$name”';
  static String roleOf(String name) => 'Vai trò của $name';

  static String error(WorkspaceAdminError e) => switch (e) {
        WorkspaceAdminError.unavailable => unavailable,
        WorkspaceAdminError.forbidden => 'Bạn không có quyền thực hiện thao tác này',
        WorkspaceAdminError.needsNetwork => needNet,
        WorkspaceAdminError.emptyName => 'Hãy nhập tên không gian',
        WorkspaceAdminError.nameTooLong => 'Tên dài quá $workspaceNameMax ký tự',
        WorkspaceAdminError.notFound => 'Không tìm thấy không gian này',
        WorkspaceAdminError.removed => 'Bạn đã bị gỡ khỏi không gian này',
        WorkspaceAdminError.ownerMustTransfer => 'Hãy chuyển quyền Chủ sở hữu cho người khác trước khi rời',
        WorkspaceAdminError.onlyMember => 'Bạn là thành viên duy nhất. Muốn bỏ không gian này, hãy xóa nó',
        WorkspaceAdminError.notMember => 'Bạn không còn là thành viên của không gian này',
        WorkspaceAdminError.nameMismatch => 'Tên bạn gõ chưa khớp với tên không gian',
        WorkspaceAdminError.invalidTarget => 'Người nhận phải đang là thành viên khác của không gian này',
        WorkspaceAdminError.undoExpired => 'Đã quá hạn hoàn tác',
      };
}
