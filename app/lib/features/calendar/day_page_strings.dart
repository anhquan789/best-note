/// Chuỗi hiển thị của trang ngày (ghi chú + việc + sự kiện), gom một chỗ để bước i18n thay một lần.
/// TODO(i18n): chuyển sang ARB; không thêm chuỗi mới ở nơi khác trong màn hình.
abstract final class DayPageStrings {
  static const today = 'Hôm nay';
  static const prevDay = 'Ngày trước';
  static const nextDay = 'Ngày sau';
  static const more = 'Thêm';
  static const monthView = 'Xem theo tháng';
  static const listView = 'Dạng danh sách';
  static const back = 'Quay lại';
  static const addToDay = 'Thêm vào ngày này';
  static const newEvent = 'Sự kiện mới';
  static const newTask = 'Việc có hạn';
  static const dailyNote = 'Ghi chú hằng ngày';
  static const shared = 'chung';
  static const dailySoon = 'Ghi chú hằng ngày sẽ có ở bước sau';
  static String dailyNone(String dm) => 'Chưa có — chạm để viết ghi chú cho $dm';
  static const tasksDue = 'Việc đến hạn';
  static const overdue = 'Quá hạn';
  static String overdueMore(int n) => 'và $n việc quá hạn khác';
  static const noTasks = 'Không có công việc nào đến hạn ngày này.';
  static const events = 'Sự kiện';
  static const allDay = 'Cả ngày';
  static const noEvents = 'Chưa có sự kiện nào trong ngày này.';
  static const live = 'Đang diễn ra';
  static const setTime = 'Đặt giờ';
  static const setTimeTitle = 'Đặt giờ cho công việc';
  static const removeTime = 'Bỏ giờ (chỉ giữ ngày hạn)';
  static const offlineBanner = 'Ngoại tuyến — hiện dữ liệu đã tải; thay đổi sẽ đồng bộ sau';
  static String summary(int events, int open, int total) => '$events sự kiện · $open/$total việc còn lại';
  static const addTaskTitle = 'Thêm việc có hạn';
  static String addTaskFor(String day) => 'Hạn: $day';
  static const taskHint = 'Ví dụ: Gửi báo giá';
  static const add = 'Thêm';
  static const tasksFailedTitle = 'Chưa tải được danh sách việc';
  static const retry = 'Thử lại';
  static String taskDone(String title) => 'Hoàn thành: $title';
  static const saving = 'Đang lưu';
  static String taskOpen(String title) => 'Chưa xong: $title';
  static String checked(bool done) => done ? 'Bỏ đánh dấu hoàn thành' : 'Đánh dấu hoàn thành';
}
