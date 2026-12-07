import '../../data/settings/personalize_prefs.dart';
import '../../data/settings/setup_flow.dart';

/// Chuỗi của bốn màn: Nhật ký cài đặt, Cài đặt nhanh, Tùy chỉnh lần đầu, Studio giao diện. TODO(i18n): chuyển sang ARB.
class More2Strings {
  // SCR-SET-LOG
  static const logTitle = 'Nhật ký cài đặt';
  static const logOffline = 'Ngoại tuyến — hoàn tác cài đặt Máy này dùng được; thay đổi Tài khoản và Không gian sẽ đồng bộ khi có mạng';
  static const logEmptyTitle = 'Chưa có thay đổi nào';
  static const logEmptyText = 'Khi bạn đổi một cài đặt, nó hiện ở đây: đã đổi gì, lúc nào, từ giá trị nào — và bạn hoàn tác được.';
  static const logLead = 'Mọi thay đổi cài đặt của bạn, mới nhất ở trên. Chạm một dòng để quay về mốc đó.';
  static const logPrivacy = 'Nhật ký chỉ lưu tên cài đặt, giờ và giá trị cũ/mới của cài đặt an toàn — không có nội dung ghi chú.';
  static const logHidden = 'Giá trị không được ghi';
  static String logChange(String from, String to) => '$from → $to';
  static const logRevert = 'Quay về mốc này';
  static const logRevertNo = 'Dòng này không lưu giá trị nên không hoàn tác được';
  static const logRevertNet = 'Cần có mạng để hoàn tác cài đặt này';
  static const logClose = 'Đóng';
  static const logReset = 'Đặt lại về mặc định';
  static const logResetSub = 'Xác nhận hai bước, hoàn tác được ngay sau đó. Dữ liệu của bạn không bị đụng tới.';
  static const logResetNot = 'KHÔNG bị đặt lại';
  static const logResetKeep = [
    'Ghi chú, sự kiện, bình luận và tệp đính kèm của bạn',
    'Tài khoản đăng nhập, hồ sơ và các máy đã đăng nhập',
    'Thành viên, vai trò và gói đăng ký',
    'Quyền thông báo và cài đặt của hệ điều hành',
  ];
  static const logResetContinue = 'Tiếp tục';
  static const logResetStep2 = 'Bước cuối. Sau khi đặt lại, bạn vẫn hoàn tác được ngay bằng nút ở dưới.';
  static const logResetNow = 'Đặt lại ngay';
  static const cancel = 'Hủy';
  static const logResetDone = 'Đã đặt lại mọi cài đặt về mặc định';
  static const undo = 'Hoàn tác';
  static String scopeName(String s) => switch (s) { 'device' => 'Máy này', 'account' => 'Tài khoản', _ => 'Không gian' };

  // SCR-SET-QUICK
  static const quickTitle = 'Cài đặt nhanh';
  static const quickLead = 'Chạm để bật/tắt · nhấn giữ một ô để mở trang chi tiết. Chấm màu = khác mặc định. Chỉ áp dụng cho máy này.';
  static const quickProposal = 'Đề xuất CS-14 — chờ chủ dự án duyệt ở G1 (GQ-33)';
  static const quickReset = 'Đặt lại về mặc định';
  static const quickTheme = 'Giao diện tối';
  static const quickLowData = 'Tiết kiệm dữ liệu';
  static const quickBigText = 'Chữ lớn';
  static const quickHaptics = 'Rung phản hồi';
  static const on = 'Bật';
  static const off = 'Tắt';
  static const quickBigTextOn = 'Bật · 130%';
  static const quickBigTextOff = 'Theo hệ thống';
  static const quickDetail = 'Mở trang chi tiết';
  static const quickChanged = 'khác mặc định';

  // SCR-SET-SETUP
  static const setupTitle = 'Tùy chỉnh lần đầu';
  static const setupProposal = 'Đề xuất CS-14 — chờ chủ dự án duyệt ở G1 (GQ-33)';
  static const setupSkipAll = 'Bỏ qua tất cả';
  static const setupSkipStep = 'Bỏ qua bước này';
  static const setupBack = 'Quay lại';
  static const setupNext = 'Tiếp tục';
  static const setupFinish = 'Xem tóm tắt';
  static const setupDone = 'Xong';
  static const setupRestart = 'Làm lại từ đầu';
  static const setupSummaryTitle = 'Mọi thứ đã sẵn sàng';
  static const setupSummaryText = 'Bạn đổi lại được bất cứ lúc nào trong Cài đặt.';
  static String stepTitle(SetupStep s) => switch (s) {
        SetupStep.language => 'Chọn ngôn ngữ',
        SetupStep.theme => 'Chọn giao diện',
        SetupStep.textSize => 'Chọn cỡ chữ',
      };
  static String stepOf(int i, int n) => 'Bước $i/$n';
  static const themeSystem = 'Theo hệ thống';
  static const themeLight = 'Sáng';
  static const themeDark = 'Tối';
  static const textSystem = 'Theo hệ thống';
  static String textPercent(int p) => '$p%';

  // SCR-SET-PERSONALIZE
  static const studioTitle = 'Studio giao diện';
  static const studioProposal = 'Đề xuất CS-02 · CS-03 — chờ chủ dự án duyệt ở G1 (GQ-33)';
  static const studioOffline = 'Ngoại tuyến — màu nhấn sẽ đồng bộ sang máy khác khi có mạng; phần còn lại chỉ ở máy này nên vẫn đổi được';
  static const studioPreview = 'Xem trước sống';
  static const studioPreviewTitle = 'Họp kế hoạch quý 4';
  static const studioPreviewText = 'Mục tiêu: ra bản beta trước 15/12.';
  static const studioPresets = 'Bộ chủ đề đặt sẵn';
  static const studioPresetsHint = 'Một chạm đổi cả bộ: màu nhấn, mật độ, bo góc. Chưa ưng thì Hoàn tác.';
  static String presetName(String id) => switch (id) { 'focus' => 'Tập trung', 'airy' => 'Thoáng', _ => 'Mặc định' };
  static const studioAccent = 'Màu nhấn';
  static const studioAccentDefault = 'Mặc định';
  static const studioAccentNote = 'Chỉ chọn trong bảng màu của app, không nhập màu tùy ý.';
  static String accentName(int i) => 'Màu ${i + 1}';
  static const studioDensity = 'Mật độ';
  static const studioRadius = 'Độ bo góc';
  static const studioTouch = 'Vùng chạm tối thiểu';
  static String dp(int v) => '${v}dp';
  static const studioHand = 'Cầm một tay';
  static const studioLeftHand = 'Tay thuận — nút + nằm cùng bên';
  static const studioLeftHandHint = 'Bật nếu bạn thuận tay trái.';
  static const studioScope = 'Màu nhấn theo tài khoản; các mục còn lại chỉ ở máy này. Mọi thay đổi có trong Nhật ký cài đặt.';
  static const studioApplyNote = 'Hiện chỉ xem trước; áp dụng cho cả app ở bước sau.';
  static const studioReset = 'Đặt lại Studio';
  static String density(Density d) => switch (d) { Density.compact => 'Gọn', Density.comfortable => 'Vừa', Density.spacious => 'Thoáng' };
  static String corners(Corners c) => switch (c) { Corners.sharp => 'Vuông', Corners.soft => 'Mềm', Corners.round => 'Tròn' };
}
