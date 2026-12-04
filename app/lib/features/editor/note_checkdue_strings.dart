/// Chuỗi của màn Checklist có hạn và nhắc (SCR-NOTE-CHECKDUE). TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class NoteCheckDueStrings {
  static const title = 'Checklist có hạn';
  static const back = 'Quay lại ghi chú';
  static const chip = 'Việc có hạn';
  static String chipCount(int n) => 'Việc có hạn · $n';
  static const loadError = 'Không mở được ghi chú';
  static const retry = 'Thử lại';
  static const emptyTitle = 'Chưa có việc cần làm';
  static const emptyText = 'Thêm khối "Việc cần làm" trong ghi chú rồi quay lại đây để đặt hạn và nhắc.';
  static const info = 'Việc có hạn tự xuất hiện trong Việc đến hạn của Lịch và nhắc theo giờ bạn chọn.';
  static const noDue = 'Chưa đặt hạn';
  static const untitled = 'Việc chưa có nội dung';
  static const viewOnly = 'Bạn chỉ có quyền xem hoặc bình luận nên không đặt được hạn.';
  static const viewOnlyToast = 'Chỉ người chỉnh sửa trở lên mới đặt được hạn.';
  static const failed = 'Chưa đặt được hạn. Thử lại sau.';
  static const saved = 'Đã lưu hạn';
  static const gateTitle = 'Chưa bật thông báo';
  static const gateText = 'Có việc đã đặt nhắc nhưng thông báo đang tắt nên lời nhắc chưa được gửi.';
  static const gateAction = 'Bật thông báo';
  static const remindUnavailable = 'Lời nhắc chưa khả dụng ở bản này. Hạn vẫn hiện trên Lịch.';
  static String total(int n) => '$n việc';
  static String today(int n) => '$n hôm nay';
  static String overdue(int n) => '$n quá hạn';
  static String done(int n) => '$n đã xong';
  static String remindLabel(int minutes) => switch (minutes) { 0 => 'nhắc đúng hạn', 60 => 'nhắc trước 1 giờ', _ => 'nhắc trước $minutes phút' };
  static String rowLabel({required String title, required String due, required String state, String? remind}) => '$title, hạn $due, $state${remind == null ? '' : ', $remind'}';
  static const stateDone = 'đã xong';
  static const stateOverdue = 'quá hạn';
  static const stateToday = 'hôm nay';
  static const stateUpcoming = 'sắp tới';
  static const stateNone = 'chưa đặt hạn';
}
