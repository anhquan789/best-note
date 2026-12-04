/// Chuỗi của màn Việc từ cuộc họp (SCR-MEET-TODO). TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class MeetingTasksStrings {
  static const title = 'Việc từ cuộc họp';
  static const back = 'Quay lại';
  static const offline = 'Ngoại tuyến — thay đổi lưu trên máy, đồng bộ khi có mạng';
  static const byMeeting = 'Theo cuộc họp';
  static const byDue = 'Theo hạn';
  static const everyone = 'Tất cả';
  static const mine = 'Của tôi';
  static const showDone = 'Hiện việc đã xong';
  static const groupLabel = 'Cách nhóm việc';
  static const whoLabel = 'Lọc theo người nhận';
  static const emptyTitle = 'Không còn việc từ họp';
  static const emptyText = 'Mọi việc phát sinh từ cuộc họp đã xong.';
  static const noneTitle = 'Chưa có việc nào từ họp';
  static const noneText = 'Việc trong ghi chú họp sẽ hiện ở đây.';
  static const errorTitle = 'Chưa tải được việc';
  static const retry = 'Thử lại';
  static const undo = 'Hoàn tác';
  static const today = 'Hôm nay';
  static const tomorrow = 'Ngày mai';
  static const overdue = 'Quá hạn';
  static const week = 'Trong tuần';
  static const later = 'Sau đó';
  static const done = 'Đã xong';
  static const reopened = 'Đã mở lại việc';
  static const viewOnly = 'Bạn chỉ có quyền xem nên không đổi được trạng thái việc';

  static String progress(int done, int total) => '$done/$total việc xong';
  static String overdueDays(int n) => 'Quá hạn $n ngày';
  static String dueDate(DateTime d) => '${d.day}/${d.month}';
  static String sourceLine(String title, DateTime d) => '$title · ${d.day}/${d.month}';
  static String groupCount(String label, int n) => '$label · $n';
  static String doneToast(String title) => 'Đã xong · ghi chú họp “$title” sẽ cập nhật khi bạn mở';
  static String tickLabel(String task, bool done) => done ? 'Mở lại việc $task' : 'Đánh dấu xong việc $task';
  static String openMeeting(String title) => 'Mở ghi chú họp $title';
}
