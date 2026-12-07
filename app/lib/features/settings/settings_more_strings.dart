import '../../data/settings/layout_class.dart';
import '../../data/settings/setting_scopes.dart';
import '../../data/settings/settings_log.dart' show settingLabel;

/// Chuỗi của ba màn: Tải sẵn ngoại tuyến, Bố cục và xoay màn hình, Phạm vi cài đặt.
class SettingsMoreStrings {
  static const back = 'Quay lại';

  // Tải sẵn để dùng ngoại tuyến.
  static const offlineTitle = 'Dùng khi không có mạng';
  static const offlineLead =
      'Chọn nơi app giữ sẵn bản sao trên máy để bạn vẫn đọc và sửa được trên tàu, trong thang máy hay khi mất sóng. Khi có mạng lại, mọi thay đổi tự gộp.';
  static const offlineWait =
      'Ngoại tuyến — việc tải xuống sẽ chờ đến khi có mạng.';
  static const offlineNone = 'Chưa giữ sẵn không gian nào';
  static String offlineSummary(int n, int months) =>
      'Giữ sẵn $n không gian · $months tháng lịch';
  static const offlineWorkspacesHead = 'Không gian giữ sẵn';
  static const offlineMonthsHead = 'Số tháng lịch giữ sẵn';
  static String months(int n) => '$n tháng';
  static const offlineNoList = 'Chưa có danh sách không gian';
  static const offlineNoListText =
      'Danh sách không gian chưa khả dụng ở bản này. Số tháng lịch vẫn chỉnh được.';
  static const offlineReset = 'Đặt lại nhóm Dữ liệu';
  static const offlineStorage = 'Xem dữ liệu đã tải';
  static const offlineStorageSub = 'Dung lượng và số bản ghi trên máy';

  // Bố cục và xoay màn hình.
  static const layoutTitle = 'Bố cục và xoay màn hình';
  static const layoutLead =
      'App tự đổi bố cục theo bề rộng cửa sổ (đơn vị dp), không theo loại máy.';
  static const layoutNow = 'Cửa sổ thật của bạn lúc này';
  static String layoutName(LayoutClass c) => switch (c) {
    LayoutClass.compact => 'Compact',
    LayoutClass.medium => 'Medium',
    LayoutClass.expanded => 'Expanded',
  };
  static String layoutRange(LayoutClass c) => switch (c) {
    LayoutClass.compact => 'dưới 600dp',
    LayoutClass.medium => '600–839dp',
    LayoutClass.expanded => '≥ 840dp',
  };
  static String width(double dp) => '${dp.round()}dp';
  static const layoutSizesHead = 'Ba cỡ bố cục';
  static const rotateHead = 'Xoay màn hình không mất việc đang làm';
  static const rotatePoints = [
    'Hộp thoại đang mở vẫn ở đó sau khi xoay.',
    'Vị trí con trỏ và chữ đang gõ được giữ nguyên.',
    'Chữ đang soạn bằng bộ gõ tiếng Việt/Nhật không mất, không lặp.',
    'Vị trí cuộn được giữ nguyên. Máy khóa xoay thì app theo hệ điều hành.',
  ];
  static const demoField = 'Gõ thử rồi xoay máy';
  static const demoDialog = 'Mở hộp thoại';
  static const demoDialogTitle = 'Hộp thoại thử';
  static const demoDialogText =
      'Hộp thoại này vẫn ở đây sau khi bạn xoay màn hình.';
  static const close = 'Đóng';
  static const navHead = 'Thanh điều hướng';
  static const navLead =
      'Chọn 3 hay 4 mục ở thanh dưới (thanh bên trên máy bảng).';
  static String navChoice(int n) => '$n mục';
  static const navHint = '4 mục thêm Thông báo cạnh Ghi chú, Lịch, Cài đặt.';

  // Phạm vi cài đặt.
  static const scopesTitle = 'Phạm vi cài đặt';
  static const scopesLead =
      'Mỗi cài đặt chỉ có hiệu lực ở một phạm vi: Tài khoản, Máy này hoặc Không gian làm việc.';
  static const scopesOffline =
      'Ngoại tuyến — cài đặt Máy này đổi được; cài đặt Tài khoản và Không gian sẽ đồng bộ khi có mạng.';
  static String scopeTitle(SettingScope s, {String? workspaceName}) =>
      switch (s) {
        SettingScope.account => 'Tài khoản của bạn',
        SettingScope.device => 'Máy này',
        SettingScope.workspace =>
          workspaceName == null
              ? 'Không gian đang mở'
              : 'Không gian: $workspaceName',
      };
  static String scopeSub(SettingScope s) => switch (s) {
    SettingScope.account => 'Theo bạn trên mọi máy',
    SettingScope.device => 'Chỉ trên máy đang cầm',
    SettingScope.workspace => 'Cho mọi thành viên của không gian này',
  };
  static String label(String id) => switch (id) {
    'language' => 'Ngôn ngữ',
    'dark_theme' => 'Giao diện tối',
    'trash_days' => 'Giữ thùng rác (ngày)',
    'nav_items' => 'Số mục thanh điều hướng',
    'offline_months' => 'Tháng lịch giữ sẵn',
    'offline_workspaces' => 'Không gian giữ sẵn',
    _ => settingLabel(id),
  };
  static const changedHead = 'Mọi cài đặt đã đổi khác mặc định';
  static const changedNone = 'Chưa có gì đổi khác mặc định';
  static const changedNoneSub =
      'Mặc định đã được chọn để hợp với đa số người dùng.';
  static const resetDevice = 'Đặt lại cài đặt Máy này';
  static const precedence =
      'Khi quy tắc của không gian và cài đặt của bạn xung đột (ví dụ ghi chú hằng ngày), quy tắc của không gian được ưu tiên và có chú thích.';
  static String onOff(bool v) => v ? 'Bật' : 'Tắt';
}
