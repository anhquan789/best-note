import '../../data/settings/gesture_prefs.dart';
import '../../data/settings/shortcuts.dart';

/// Chuỗi của bốn màn: Ghi chú, Cử chỉ và phản hồi, Phím tắt iPad, Xuất dữ liệu. TODO(i18n): chuyển sang ARB cùng đợt i18n.
class PrefsStrings {
  static const reset = 'Đặt lại nhóm này';

  // SCR-SET-NOTES
  static const notesTitle = 'Ghi chú';
  static const notesLead = 'Cách trình soạn thảo hoạt động. Lưu theo tài khoản, đổi ngoại tuyến vẫn được.';
  static const notesTryHead = 'Thử ngay';
  static const notesTryHint = 'Gõ [] hoặc [x] ở đầu dòng để thử';
  static const notesTryFallback = '[] Gửi báo giá\n[x] Đặt phòng họp\nGhi chú thường';
  static const notesSizeHead = 'Cỡ chữ trong trình soạn thảo';
  static String percent(int v) => '$v%';
  static const notesSizeNote = 'Chỉ đổi chữ trong ghi chú. Cỡ chữ cả app chỉnh ở Cỡ chữ và trợ năng.';
  static const notesLineHead = 'Giãn dòng';
  static String lineHeight(int v) => switch (v) { 140 => 'Gọn', 165 => 'Vừa', _ => 'Thoáng' };
  static const notesAutoChecklist = 'Gõ [] tự thành checklist';
  static const notesAutoChecklistHint = 'Dòng bắt đầu bằng [] hoặc [x] thành việc cần làm.';
  static const notesSpell = 'Kiểm tra chính tả';
  static const notesSpellHint = 'Gạch chân từ sai khi bạn gõ.';
  static const notesOpenLast = 'Mở lại ghi chú đang sửa dở';
  static const notesOpenLastHint = 'Khi vào app, quay lại đúng ghi chú bạn đang sửa.';
  static const notesFolderHead = 'Thư mục mặc định cho ghi chú mới';
  static const notesFolderNone = 'Không có';
  static const notesTextSizeLink = 'Cỡ chữ cả app';

  // SCR-SET-GESTURES
  static const gestTitle = 'Cử chỉ và phản hồi';
  static const gestLead = 'Cử chỉ là tùy chọn trợ giúp, không phải cách duy nhất: mọi việc vẫn làm được bằng menu. Chỉ lưu trên máy này.';
  static const gestViewerNote = 'Bạn đang là Người xem hoặc Người bình luận: cử chỉ Xóa và Chuyển thư mục bị khóa vì đây là ghi chú chung. Ghim vẫn dùng được và chỉ lưu riêng cho bạn.';
  static const gestSwipeLeft = 'Vuốt trái trên ghi chú';
  static const gestSwipeRight = 'Vuốt phải trên ghi chú';
  static const gestLong = 'Nhấn giữ một ghi chú';
  static const gestFab = 'Nút + chạm một lần';
  static const gestUndo = 'Xóa luôn có Hoàn tác — không tắt được.';
  static const gestFeedbackHead = 'Rung và âm thanh';
  static const gestHaptics = 'Rung phản hồi';
  static const gestHapticsHint = 'Rung nhẹ khi vuốt chạm ngưỡng, khi xong việc và khi xóa.';
  static const gestHapticsTry = 'Thử rung';
  static const gestSounds = 'Âm thanh thao tác';
  static const gestSoundsHint = 'Tiếng “tích” rất nhỏ khi vuốt, xong và xóa. Tôn trọng chế độ im lặng của máy.';
  static const gestLocked = 'Bị khóa theo vai trò';
  static const gestReset = 'Đặt lại cử chỉ về mặc định';
  static const gestSwapped = 'Hai bên không thể giống nhau: bên kia đã đổi sang lựa chọn cũ của bên này.';
  static String swipe(SwipeAction a) => switch (a) {
    SwipeAction.trash => 'Xóa',
    SwipeAction.pin => 'Ghim / bỏ ghim',
    SwipeAction.move => 'Chuyển thư mục',
    SwipeAction.none => 'Giữ nguyên',
  };
  static String longPress(LongPressAction a) => switch (a) {
    LongPressAction.select => 'Chọn nhiều',
    LongPressAction.menu => 'Mở menu',
    LongPressAction.preview => 'Xem nhanh',
  };
  static String fab(FabAction a) => switch (a) {
    FabAction.note => 'Ghi chú mới',
    FabAction.checklist => 'Danh sách việc',
    FabAction.event => 'Sự kiện mới',
    FabAction.quick => 'Ghi nhanh',
  };

  // SCR-SET-SHORTCUTS
  static const keysTitle = 'Phím tắt iPad';
  static const keysLead = 'Dành cho iPad có bàn phím rời. Giữ phím ⌘ trong app để hệ điều hành hiện danh sách này bằng ngôn ngữ đang chọn.';
  static const keysTryHead = 'Thử phím tắt';
  static const keysTryHint = 'Nhấn tổ hợp phím trên bàn phím (⌘ hoặc Ctrl), hoặc chạm bàn phím ảo bên dưới.';
  static const keysNeedMeta = 'Cần giữ ⌘ cùng phím này';
  static const keysNone = 'Chưa có phím tắt này';
  static const keysNoPerm = 'Không có gì chạy: bạn chỉ có quyền xem hoặc bình luận';
  static const keysMetaLabel = 'Phím lệnh ⌘';
  static const keysShiftLabel = 'Phím ⇧ Shift';
  static const keysOffline = 'Ngoại tuyến — phím tắt vẫn chạy với mọi thao tác hỗ trợ ngoại tuyến';
  static String keysRan(String name, String result) => '$name — $result';
  static String group(ShortcutGroup g) => switch (g) {
    ShortcutGroup.notes => 'Ghi chú',
    ShortcutGroup.calendar => 'Lịch',
    ShortcutGroup.editing => 'Khi soạn ghi chú',
    ShortcutGroup.general => 'Chung',
  };
  static String shortcutName(String id) => switch (id) {
    'new' => 'Tạo ghi chú',
    'quick' => 'Ghi chú nhanh',
    'search' => 'Tìm kiếm',
    'today' => 'Tới hôm nay',
    'prev' => 'Ngày hoặc tuần trước',
    'next' => 'Ngày hoặc tuần sau',
    'viewDay' => 'Xem theo ngày',
    'viewWeek' => 'Xem theo tuần',
    'viewMonth' => 'Xem theo tháng',
    'newEvent' => 'Tạo sự kiện',
    'bold' => 'Chữ đậm',
    'italic' => 'Chữ nghiêng',
    'underline' => 'Gạch chân',
    'undo' => 'Hoàn tác',
    'redo' => 'Làm lại',
    'settings' => 'Mở Cài đặt',
    _ => 'Quay lại',
  };
  static String shortcutResult(String id) => switch (id) {
    'new' => 'Đã tạo ghi chú mới',
    'quick' => 'Mở ghi chú nhanh',
    'search' => 'Mở tìm kiếm',
    'today' => 'Về hôm nay',
    'prev' => 'Lùi một ngày hoặc tuần',
    'next' => 'Tiến một ngày hoặc tuần',
    'viewDay' => 'Chuyển sang xem theo ngày',
    'viewWeek' => 'Chuyển sang xem theo tuần',
    'viewMonth' => 'Chuyển sang xem theo tháng',
    'newEvent' => 'Mở tạo sự kiện',
    'bold' => 'Đã bật chữ đậm',
    'italic' => 'Đã bật chữ nghiêng',
    'underline' => 'Đã bật gạch chân',
    'undo' => 'Đã hoàn tác',
    'redo' => 'Đã làm lại',
    'settings' => 'Mở Cài đặt',
    _ => 'Quay lại màn trước',
  };

  // SCR-SET-EXPORT
  static const exportTitle = 'Xuất dữ liệu';
  static const exportNoPermTitle = 'Chỉ Chủ sở hữu mới xuất được dữ liệu';
  static String exportNoPermText(String ws) => 'Bạn không phải Chủ sở hữu của $ws nên không có lệnh Xuất dữ liệu.';
  static const exportBack = 'Quay lại Cài đặt';
  static String exportLead(String ws) => 'Tải về toàn bộ dữ liệu của $ws ở dạng đọc được, để có bản của riêng bạn hoặc để rời đi khi cần.';
  static const exportIncludeHead = 'Bao gồm';
  static const exportNotes = 'Ghi chú';
  static const exportEvents = 'Sự kiện';
  static const exportAttach = 'Bình luận và tệp đính kèm chưa đưa vào bản xuất này';
  static const exportFormatHead = 'Định dạng';
  static const exportReadable = 'Dễ đọc (khuyên dùng)';
  static const exportReadableHint = 'Ghi chú dạng Markdown, lịch dạng .ics — mở được bằng mọi app.';
  static const exportJson = 'Dữ liệu thô (JSON)';
  static const exportJsonHint = 'Dành cho người muốn chuyển sang dịch vụ khác.';
  static const exportBoth = 'Cả hai';
  static const exportBothHint = 'Tệp lớn hơn.';
  static const exportLocked = 'Ghi chú đang khóa và ẩn xem trước sẽ không được đưa nội dung vào tệp.';
  static const exportLog = 'Bạn chỉ nhận dữ liệu của không gian bạn làm chủ.';
  static const exportCreate = 'Tạo tệp xuất';
  static const exportOffline = 'Ngoại tuyến — cần có mạng để tạo tệp xuất';
  static const exportRunning = 'Đang tạo tệp…';
  static const exportDoneTitle = 'Tệp xuất đã sẵn sàng';
  static const exportShare = 'Lưu hoặc chia sẻ';
  static const exportAgain = 'Xuất lại';
  static const exportKeep = 'Tệp chỉ nằm trên máy bạn. Hãy cất ở nơi an toàn: trong đó có nội dung của cả team.';
  static const exportError = 'Tạo tệp bị gián đoạn. Chưa có dữ liệu nào bị đổi, hãy thử lại.';
  static const exportRetry = 'Thử lại';
  static const exportShared = 'Đã lưu hoặc chia sẻ tệp';
  static const exportNotShared = 'Chưa lưu tệp';
  static const exportUnavailable = 'Chưa chia sẻ được tệp ở bản này.';
  static const exportNothing = 'Hãy chọn ít nhất một mục để xuất';
  static String exportEstimate(String size) => 'Dung lượng ước tính: $size';
  static String exportFile(String name, String size) => '$name · $size';
}
