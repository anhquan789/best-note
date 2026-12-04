/// Chuỗi dùng chung của các sheet (nút) và của sheet giao việc, đặt ở `core` để mọi feature dùng được.
/// TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class SheetStrings {
  static const cancel = 'Hủy';
  static const close = 'Đóng';
  static const done = 'Xong';

  // Giao việc (DAY-ASSIGN)
  static const assignTitle = 'Giao việc';
  static const assignTo = 'Giao cho';
  static const assignNone = 'Chưa giao';
  static const assignDue = 'Hạn (hiện trên lịch)';
  static const assignToday = 'Hôm nay';
  static const assignTomorrow = 'Ngày mai';
  static const assignNextWeek = 'Tuần sau';
  static const assignTime = 'Đặt giờ';
  static const remindTitle = 'Nhắc việc';
  static const remindNone = 'Không nhắc';
  static const remindAtDue = 'Đúng hạn';
  static const remind15 = 'Trước 15 phút';
  static const remind60 = 'Trước 1 giờ';
  static const remindNote = 'Việc có hạn tự hiện trong Việc đến hạn của Lịch. Việc chỉ có ngày nhắc lúc 09:00.';
  static const assignLocked = 'Bạn chỉ có quyền xem hoặc bình luận nên không đổi được người được giao, hạn hay trạng thái.';
}
