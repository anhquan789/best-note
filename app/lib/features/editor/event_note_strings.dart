/// Chuỗi của ghi chú thuộc sự kiện (SCR-EVN-NOTE, SCR-EVN-ACCESS, SCR-EVN-OFFLINE). TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class EventNoteStrings {
  static const badge = 'Từ sự kiện · tự cập nhật';
  static const openEvent = 'Mở sự kiện';
  static const whoCanView = 'Ai xem và sửa';
  static String ordinal(int n) => 'Lần $n của chuỗi';
  static const series = 'Ghi chú chung của cả chuỗi';
  static String attendees(int n) => n == 0 ? 'Chưa mời ai' : '$n người được mời';

  static const accessTitle = 'Ai xem và sửa';
  static const accessBack = 'Quay lại ghi chú';
  static const accessIntro = 'Quyền xem và sửa theo vai trò trong không gian làm việc, không theo danh sách người được mời vào sự kiện.';
  static const accessNote = 'Người được mời vào sự kiện chỉ nhận thông báo; việc mời không đổi quyền của họ với ghi chú này.';
  static const accessNotMember = 'Người ngoài không gian làm việc không xem được ghi chú này, dù được mời vào sự kiện.';
  static const me = 'Bạn';
  static const inEvent = 'Có trong sự kiện';
  static const canView = 'Xem';
  static const canComment = 'Bình luận';
  static const canEdit = 'Sửa';
  static const loadError = 'Không tải được danh sách thành viên';
  static const retry = 'Thử lại';
  static const noMembers = 'Chưa có thành viên nào.';
  static String rowLabel(String name, String role, String perms) => '$name, $role: $perms';
  static const none = 'Không có quyền nào';

  static const offlineTitle = 'Chưa có dữ liệu của ghi chú này';
  static const offlineText = 'Ghi chú này chưa được tải về máy và đang ngoại tuyến nên chưa mở được. Đây không phải ghi chú trống — nội dung vẫn an toàn trên máy chủ.';
  static const offlineAction = 'Thử tải lại';
  static const offlineBack = 'Về danh sách ghi chú';
}
