/// Chuỗi của màn Họp và ghi chú (SCR-MEET-MARKS). TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class MeetingStrings {
  static const title = 'Họp và ghi chú';
  static const back = 'Quay lại';
  static const offline = 'Ngoại tuyến — chỉ hiện ghi chú đã tải';
  static const weekGroup = 'Tuần này';
  static const filterGroup = 'Lọc theo ghi chú';
  static const preview = 'Xem trước';
  static const today = 'Hôm nay';
  static const yesterday = 'Hôm qua';
  static const tomorrow = 'Ngày mai';
  static const note = 'Ghi chú';
  static const noNote = 'Chưa ghi';
  static const quick = 'Ghi nhanh';
  static const legendHas = 'Có ghi chú';
  static const legendMissed = 'Đã họp, chưa ghi';
  static const legendUpcoming = 'Sắp tới';
  static const emptyTitle = 'Không có cuộc họp nào';
  static const noMatch = 'Không có cuộc họp nào khớp';
  static const noMeetingThatDay = 'Ngày này chưa có cuộc họp';
  static const errorTitle = 'Chưa tải được lịch';
  static const retry = 'Thử lại';
  static const quickTitle = 'Ghi nhanh cho cuộc họp';
  static const quickHint = 'Quyết định, việc cần làm, ý chính…';
  static const quickField = 'Nội dung ghi nhanh';
  static const later = 'Để sau';
  static const save = 'Lưu vào cuộc họp';
  static const saving = 'Đang lưu…';
  static const findEntry = 'Tìm trong ghi chú họp';
  static const tasksEntry = 'Việc từ cuộc họp';

  static String all(int n) => 'Tất cả $n';
  static String withNote(int n) => 'Có ghi chú $n';
  static String withoutNote(int n) => 'Chưa có ghi chú $n';
  static String openTasks(int n) => '$n việc mở';
  static String saved(String title) => 'Đã lưu ghi chú cho “$title”';
  static String quickLabel(String title) => 'Ghi nhanh cho $title';
}
