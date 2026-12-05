/// Chuỗi của chế độ họp (SCR-EVN-MEETING) và chữ thành sự kiện (SCR-NOTE-TOEVENT). TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class MeetingModeStrings {
  static const title = 'Chế độ họp';
  static const back = 'Quay lại';
  static const finish = 'Kết thúc';
  static const offline = 'Ngoại tuyến — ghi nhanh vẫn lưu trên máy';
  static const viewerNotice = 'Bạn xem được đồng hồ họp; ghi quyết định và việc cần quyền chỉnh sửa.';
  static const decision = 'Ghi quyết định';
  static const addTask = 'Thêm việc';
  static const next = 'Mục tiếp theo';
  static const finishMeeting = 'Kết thúc buổi họp';
  static const pause = 'Tạm dừng';
  static const resume = 'Tiếp tục';
  static const paused = 'Đang tạm dừng';
  static const decisionTitle = 'Ghi quyết định';
  static const decisionHint = 'Quyết định là gì?';
  static const decisionField = 'Nội dung quyết định';
  static const record = 'Ghi lại';
  static const cancel = 'Hủy';
  static const taskTitle = 'Thêm việc';
  static const taskHint = 'Việc cần làm';
  static const taskField = 'Nội dung việc';
  static const assignTo = 'Giao cho';
  static const nobody = 'Chưa giao';
  static const due = 'Hạn';
  static const noDue = 'Không hạn';
  static const today = 'Hôm nay';
  static const tomorrow = 'Ngày mai';
  static const inAWeek = '7 ngày nữa';
  static const summaryTitle = 'Tóm tắt buổi họp';
  static const share = 'Chia sẻ';
  static const saveToNote = 'Lưu vào ghi chú';
  static const savedToNote = 'Đã lưu vào ghi chú';
  static const done = 'Xong';
  static const exitTitle = 'Thoát chế độ họp?';
  static const exitBody = 'Quyết định và việc đã ghi vẫn nằm trong ghi chú.';
  static const stay = 'Ở lại';
  static const leave = 'Thoát';
  static const loadError = 'Không mở được ghi chú họp';
  static const retry = 'Thử lại';
  static const copied = 'Đã sao chép tóm tắt';
  static const decisionSaved = 'Đã ghi quyết định';
  static const taskSaved = 'Đã thêm việc';
  static const agenda = 'Chương trình';

  static String itemOf(int i, int n) => 'Mục $i/$n';
  static String planned(int minutes) => 'Kế hoạch $minutes phút';
  static String over(String clock) => 'Quá giờ $clock';
  static String counts(int d, int t) => 'Đã ghi $d quyết định · $t việc';
  static String assigneeChip(String name) => 'Giao cho $name';

  /// `m:ss` (phút có thể lớn hơn 59).
  static String clock(Duration d) {
    final s = d.inSeconds;
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  // Chữ thành sự kiện.
  static const toEventTitle = 'Chữ thành sự kiện';
  static const toEventOffline = 'Ngoại tuyến — sự kiện lưu trên máy, đồng bộ khi có mạng';
  static const toEventHint = 'Chạm vào cụm được gạch chấm để tạo sự kiện. Chỉ phân tích trên máy bạn.';
  static const toEventViewer = 'Chỉ người có quyền chỉnh sửa mới tạo được sự kiện.';
  static const noMatch = 'Không thấy ngày giờ nào trong ghi chú này.';
  static const found = 'Ngày giờ tìm thấy';
  static const sheetTitle = 'Tạo sự kiện từ ghi chú?';
  static const eventName = 'Tên sự kiện';
  static const duration = 'Thời lượng';
  static const color = 'Màu';
  static const skip = 'Bỏ qua';
  static const create = 'Tạo sự kiện';
  static const askTime = 'Giờ nào?';
  static const noTimeNote = 'Chưa có giờ trong chữ nên đặt 09:00; bạn sửa được sau.';
  static const view = 'Xem';
  static const savedOffline = 'Đã lưu trên máy, sẽ đồng bộ khi có mạng';
  static const emptyName = 'Hãy đặt tên cho sự kiện';
  static String createdEvent(String title) => 'Đã tạo sự kiện “$title”';
  static String hitLabel(String text) => 'Tạo sự kiện từ “$text”';
  static String minutes(int m) => m == 60 ? '1 giờ' : m % 60 == 0 ? '${m ~/ 60} giờ' : '$m phút';
}
