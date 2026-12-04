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

  // Chi tiết / sửa / xóa sự kiện
  static const eventTitle = 'Sự kiện';
  static const eventOpenError = 'Chưa mở được sự kiện';
  static const eventNotFound = 'Sự kiện này không còn nữa hoặc chưa tải về máy.';
  static const back = 'Quay lại';
  static const edit = 'Sửa';
  static const delete = 'Xóa';
  static const share = 'Chia sẻ sự kiện';
  static const shareSoon = 'Chia sẻ sự kiện sẽ có ở bước sau';
  static const more = 'Thêm';
  static const duplicateSoon = 'Nhân bản sự kiện sẽ có ở bước sau';
  static const deleteEvent = 'Xóa sự kiện';
  static const offlineViewing = 'Ngoại tuyến — đang xem bản đã tải';
  static const viewOnlyEvent = 'Bạn chỉ xem được sự kiện này — không có lệnh Sửa hoặc Xóa.';
  static const noNote = 'Sự kiện này chưa có ghi chú.';
  static const openNote = 'Mở ghi chú sự kiện';
  static const noteSoon = 'Ghi chú sự kiện sẽ có ở bước sau';
  static const yourTime = 'Giờ theo múi giờ của bạn · ';
  static const originalZone = 'Múi giờ gốc: ';
  static const ongoing = 'Đang diễn ra';
  static const ended = 'Đã kết thúc';
  static String startsIn(String d) => 'Bắt đầu sau $d';
  static String remaining(String d) => 'Đang diễn ra · còn $d';
  static String deleteTitle() => 'Xóa sự kiện?';
  static const deleteViewOnly = 'Bạn chỉ có quyền xem nên không xóa được sự kiện.';
  static const cancel = 'Hủy';
  static String deleted(String title) => 'Đã xóa “$title”';
  static const undo = 'Hoàn tác';
  static const editTitle = 'Sửa sự kiện';
  static const close = 'Đóng';
  static const eventName = 'Tên sự kiện';
  static const allDayLabel = 'Cả ngày';
  static const date = 'Ngày';
  static const starts = 'Bắt đầu';
  static const ends = 'Kết thúc';
  static const endAfterStart = 'Giờ kết thúc phải sau giờ bắt đầu.';
  static const color = 'Màu';
  static String deleteNotifies(int n) => '$n người tham gia sẽ nhận thông báo hủy.';
  static const deleteKeepsNote = 'Ghi chú của sự kiện vẫn được giữ lại.';
  static const noTitle = '(Chưa đặt tên)';
  static const saveEvent = 'Lưu sự kiện';
  static const savedChanges = 'Đã lưu thay đổi';
  static const editLocked = 'Bạn chỉ có quyền xem lịch nên các ô bên dưới bị khóa.';
  static const discardTitle = 'Bỏ thay đổi?';
  static const discardText = 'Các thay đổi chưa lưu sẽ mất.';
  static const keepEditing = 'Tiếp tục sửa';
  static const discard = 'Bỏ thay đổi';
  /// Mỗi màu kèm một hình riêng để phân biệt được khi không thấy rõ màu (NFR-022).
  static const colorGlyphs = ['●', '▲', '■', '◆', '★', '✚', '▼', '♥'];
  static const colorNames = ['Xanh ngọc', 'Xanh dương', 'Tím', 'Hồng', 'Cam', 'Vàng', 'Xanh lá', 'Xám'];
  // Xung đột khi sửa/xóa
  static const conflictTitle = 'Sự kiện đã được sửa ở nơi khác';
  static String conflictText(String remoteTitle) => 'Bản mới có tên “$remoteTitle”. Bạn muốn giữ bản nào?';
  static const keepMine = 'Giữ bản của tôi';
  static const useRemote = 'Dùng bản mới';
  static const later = 'Để sau';
  static String deleteConflict(String remoteTitle) => 'Sự kiện vừa được sửa ở nơi khác (“$remoteTitle”). Bạn vẫn muốn xóa bản mới này?';
  static const deleteAnyway = 'Vẫn xóa';

  // Màn Lặp (SCR-CAL-REPEAT)
  static const repeatTitle = 'Lặp lại';
  static const repeatNone = 'Không lặp';
  static const repeatDaily = 'Hằng ngày';
  static const repeatWeekly = 'Hằng tuần';
  static const repeatMonthly = 'Hằng tháng';
  static const repeatCustom = 'Tùy chỉnh';
  static const repeatCustomHint = 'Mỗi 2 tuần, thứ Hai và thứ Tư…';
  static String repeatOnWeekday(String dow) => 'Vào $dow';
  static String repeatOnDay(int day) => 'Vào ngày $day mỗi tháng';
  static const repeatEvery = 'Mỗi';
  static const repeatUnitDay = 'Ngày';
  static const repeatUnitWeek = 'Tuần';
  static const repeatUnitMonth = 'Tháng';
  static const repeatDecrease = 'Giảm';
  static const repeatIncrease = 'Tăng';
  static const repeatEnds = 'Kết thúc';
  static const repeatEndNever = 'Không bao giờ';
  static const repeatEndDate = 'Đến ngày';
  static const repeatEndCount = 'Sau số lần';
  static const repeatEndDateField = 'Ngày kết thúc';
  static const repeatPlus1Month = '+1 tháng';
  static const repeatPlus3Months = '+3 tháng';
  static const repeatYearEnd = 'Hết năm';
  static const repeatTimes = 'lần';
  static const repeatNext = 'Các lần kế tiếp';
  static const repeatDone = 'Xong';
  static const repeatLocked = 'Bạn chỉ có quyền xem nên không đổi được kiểu lặp.';
  static const repeatRawKept = 'Luật lặp này được giữ nguyên. Chọn một kiểu bên dưới để thay thế.';

  // Phạm vi sửa/xóa sự kiện lặp (EVT-SCOPE)
  static const scopeEditTitle = 'Áp dụng thay đổi cho…';
  static const scopeThis = 'Chỉ sự kiện này';
  static const scopeFuture = 'Sự kiện này và các lần sau';
  static const scopeAll = 'Tất cả các lần';
  static const scopeSave = 'Lưu';
  static const deleteRepeatTitle = 'Xóa sự kiện lặp lại?';
  static const deletedNoUndo = 'Đã xóa';

  // Địa điểm, người tham gia, múi giờ (CAL-LOCATION / CAL-INVITEES / CAL-TZ)
  static const locationTitle = 'Địa điểm';
  static const locationHint = 'Phòng họp, địa chỉ hoặc liên kết họp';
  static const locationLocked = 'Bạn xem được địa điểm nhưng không sửa.';
  static const locationNote = 'Địa điểm chỉ là chữ (chưa có bản đồ). Liên kết web sẽ hỏi xác nhận trước khi mở.';
  static const locationLink = 'Liên kết họp trực tuyến';
  static const clear = 'Xóa';
  static const inviteesTitle = 'Người tham gia';
  static const inviteesSearch = 'Tìm thành viên';
  static const inviteesAll = 'Chọn tất cả';
  static const inviteesNone = 'Bỏ chọn tất cả';
  static const inviteesEmpty = 'Không tìm thấy thành viên nào.';
  static const inviteesOrganizer = 'Người tổ chức';
  static const inviteesLocked = 'Bạn xem được danh sách người tham gia nhưng không sửa.';
  static String inviteeRemove(String name) => 'Bỏ $name';
  static const tzTitle = 'Múi giờ';
  static const tzSearch = 'Tìm thành phố (Tokyo, 東京, Hà Nội…)';
  static const tzEmpty = 'Không tìm thấy múi giờ nào.';
  static const tzYourTime = 'giờ của bạn';
  static const tzSame = 'Cùng giờ';
  static const tzDst = 'giờ mùa hè/đổi giờ';
  static const tzNextDay = 'hôm sau';
  static const tzPrevDay = 'hôm trước';
  static const tzSameDay = 'cùng ngày';
  static const tzLocked = 'Bạn xem được múi giờ nhưng không sửa.';
  static String tzDiff(int minutes) {
    if (minutes == 0) return tzSame;
    final a = minutes.abs();
    final mm = a % 60 == 0 ? '' : ':${(a % 60).toString().padLeft(2, '0')}';
    return '${minutes < 0 ? '−' : '+'}${a ~/ 60}$mm giờ';
  }
  static const eventLocation = 'Địa điểm';
  static const eventAttendees = 'Người tham gia';
  static const eventTimeZone = 'Múi giờ';
  static const noneYet = 'Chưa có';
  static const noInvitees = 'Chưa mời ai';
  static String peopleCount(int n) => '$n người';

  // Lời nhắc (NOTIF-REMINDER)
  static const reminderTitle = 'Lời nhắc';
  static const reminderBefore = 'Nhắc tôi trước';
  static const reminderAdd = 'Thêm';
  static const reminderUnitMin = 'phút';
  static const reminderUnitHour = 'giờ';
  static const reminderUnitDay = 'ngày';
  static const reminderRemove = 'Bỏ';
  static const reminderPreview = 'Sẽ nhắc lúc';
  static const reminderPast = 'Đã qua';
  static const reminderLimit = 'Tối đa 5 lời nhắc cho mỗi sự kiện.';
  static const reminderLocked = 'Bạn xem được lời nhắc nhưng không sửa.';
  static const reminderFoot = 'Nếu sự kiện đổi giờ, lời nhắc dời theo. Nếu bị hủy, lời nhắc tự hủy.';
  static const eventReminders = 'Lời nhắc';
  static const noReminders = 'Không nhắc';
  static const remindersUnavailable = 'Chưa khả dụng';

  // Xin quyền thông báo (NOTIF-PRIMER / NOTIF-DENIED)
  static const primerTitle = 'Để bạn không lỡ cuộc họp';
  static const primerLead = 'Team Notes chỉ nhắn khi có việc thật sự cần bạn: lời nhắc sự kiện, việc được giao và bình luận nhắc đến bạn. Bạn tắt được bất cứ lúc nào.';
  static const primerBadge1 = 'Chỉ 3 loại';
  static const primerBadge2 = 'Không quảng cáo';
  static const primerBadge3 = 'Tắt từng loại';
  static const primerFoot = 'Từ chối cũng không sao — mọi tính năng vẫn dùng được, bạn bật lại ở Cài đặt.';
  static const primerYes = 'Bật thông báo';
  static const primerLater = 'Để sau';
  static const deniedTitle = 'Thông báo đang tắt';
  static const deniedSub = 'Bật lại trong 3 bước';
  static const deniedLead = 'Bạn vẫn dùng đủ mọi tính năng. Lời nhắc vẫn được ghi trong app, chỉ là máy sẽ không đẩy lên màn hình.';
  static const deniedStep1 = 'Mở Cài đặt của máy';
  static const deniedStep2 = 'Chọn Team Notes › Thông báo';
  static const deniedStep3 = 'Bật "Cho phép thông báo"';
  static const deniedNote = 'Tên các mục có thể khác chút tùy phiên bản hệ điều hành.';
  static const deniedOpen = 'Mở Cài đặt';
  static const deniedStillOff = 'Thông báo vẫn đang tắt. Hãy bật rồi quay lại app.';

  // Ghi chú sự kiện
  static const createNote = 'Tạo ghi chú họp';
  static const noteCreating = 'Đang tạo…';
  static const openOccurrenceNote = 'Mở ghi chú buổi này';
  static const createOccurrenceNote = 'Tạo ghi chú buổi này';
  static const openPreviousNote = 'Mở ghi chú buổi trước';
  static const openSeriesNote = 'Mở ghi chú cả chuỗi';
  static const createSeriesNote = 'Tạo ghi chú cả chuỗi';
  static const noteCreateFailed = 'Không tạo được ghi chú. Kiểm tra mạng rồi thử lại.';
}

/// Chuỗi của bảng chọn màu (SCR-CAL-COLOR).
abstract final class ColorSheetStrings {
  static const title = 'Màu sự kiện';
  static const group = 'Màu';
  static const locked = 'Bạn thấy màu nhưng không đổi được.';
  static const hint = 'Mỗi màu có kèm tên và hình riêng, nên vẫn phân biệt được khi không nhìn rõ màu.';
  static String preview(String range, String name) => '$range · $name';
}
