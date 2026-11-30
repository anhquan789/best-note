/// Chuỗi hiển thị của lịch dạng danh sách, gom một chỗ để bước i18n (vi/en/ja) thay một lần.
/// TODO(i18n): chuyển sang ARB; không thêm chuỗi mới ở nơi khác trong màn hình.
abstract final class CalendarStrings {
  // Toast "sẽ có ở bước sau" (các màn chưa làm)
  static const searchSoon = 'Tìm sự kiện sẽ có ở bước sau';
  static const moreSoon = 'Màn này sẽ có ở bước sau';
  static const offlineDetailsSoon = 'Màn xem khi ngoại tuyến sẽ có ở bước sau';

  // Trạng thái
  static const noAccessTitle = 'Bạn chưa có quyền xem lịch';
  static const noAccessText = 'Hãy nhờ chủ sở hữu hoặc quản trị viên của không gian làm việc cấp quyền.';
  static const errorTitle = 'Chưa tải được lịch';
  static const errorFallback = 'Thử lại khi có mạng.';
  static const retry = 'Thử lại';
  static const emptyTitle = 'Chưa có sự kiện nào';
  static const emptyText = 'Tạo cuộc họp đầu tiên — cả team sẽ thấy trên lịch.';

  // Thành phần
  static const createEvent = 'Tạo sự kiện';
  static const loadEarlier = 'Tải các ngày trước';
  static const backToToday = 'Về hôm nay';
  static const allDay = 'Cả ngày';
  static const offlineTail = 'Chỉ hiện sự kiện đã tải trên máy · ';
  static String shownUpTo(String date) => 'Đã hiện đến $date';
  static String eventLabel(String title, String time) => '$title, $time';
  static String timeRange(String start, String end) => '$start đến $end';

  // Tạo sự kiện nhanh
  static const quickTitle = 'Sự kiện mới';
  static const quickOffline = 'Ngoại tuyến — sự kiện lưu trên máy, đồng bộ khi có mạng';
  static const quickLocked = 'Bạn chỉ có quyền xem lịch nên chưa thể tạo sự kiện.';
  static const quickField = 'Gõ tự nhiên — app tự hiểu giờ và ngày';
  static const quickHint = 'Họp 3pm mai';
  static const quickTry = 'Thử:';
  static const quickExample1 = 'Họp 3pm mai';
  static const quickExample2 = '明日15時 会議';
  static const quickEndsAfter = 'Kết thúc sau';
  static const quickMore = 'Thêm chi tiết';
  static const quickSave = 'Lưu';
  static const quickDetailSoon = 'Màn chi tiết sự kiện (lặp, mời, địa điểm…) sẽ có ở bước sau';
  static const quickTimeSoon = 'Chọn giờ và múi giờ chi tiết sẽ có ở bước sau';
  static String quickSavedOffline() => 'Đã lưu trên máy — sẽ đồng bộ khi có mạng';
  static String quickCreated(String title) => 'Đã tạo “$title”';
  static String durationLabel(int minutes) => minutes == 60 ? '+1h' : (minutes == 120 ? '+2h' : '+$minutes');
}
