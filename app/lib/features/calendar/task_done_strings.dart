/// Chuỗi của SCR-DAY-DONE. TODO(i18n): chuyển sang ARB cùng lát i18n của Lịch.
class TaskDoneStrings {
  static const title = 'Hoàn thành công việc';
  static const offline = 'Ngoại tuyến — đánh dấu áp dụng trên máy, đồng bộ sau';
  static const lead = 'Một công việc, hai nơi: tick ở lịch hoặc ở ghi chú đều được, nơi kia cập nhật ngay.';
  static const calHead = 'Trên lịch · Việc đến hạn';
  static const noteHead = 'Trong ghi chú sự kiện';
  static const noteTitle = 'Việc cần làm';
  static const taskTitle = 'Gửi báo giá cho Kuma';
  static const taskSub = '09:30 · Họp kế hoạch quý 4';
  static const open = 'Chưa hoàn thành';
  static String done(String by, String at) => '$by hoàn thành lúc $at';
  static const assignee = 'Người được giao: Linh Trần · mọi người có quyền sửa đều tick được';
  static const viewer = 'Bạn chỉ có quyền xem hoặc bình luận nên ô hoàn thành bị khóa. Người có quyền chỉnh sửa tick được, kể cả khi không phải người được giao.';
  static const saving = 'Đang lưu';
  static const error = 'Không lưu được, đã hoàn tác. Kiểm tra mạng rồi thử lại.';
  static const undo = 'Hoàn tác';
  static const histHead = 'Lịch sử gần đây';
  static const histEmpty = 'Chưa có lịch sử — thử tick.';
  static String histDone(String n, String at) => '$n hoàn thành lúc $at';
  static String histUndone(String n, String at) => '$n bỏ dấu lúc $at';
  static const labHead = 'Phòng thử';
  static const remote = 'Hà tick ở máy khác';
  static const failNext = 'Lần lưu tới sẽ lỗi';
  static const reset = 'Đặt lại công việc';
  static const me = 'Bạn';
  static const ha = 'Hà';
}
