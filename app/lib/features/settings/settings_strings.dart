/// Chuỗi hiển thị của màn Cài đặt, Giao diện, Ngôn ngữ, gom một chỗ để bước i18n thay một lần.
/// TODO(i18n): chuyển sang ARB; không thêm chuỗi mới ở nơi khác trong màn hình.
abstract final class SettingsStrings {
  static const title = 'Cài đặt';
  static const back = 'Quay lại';
  static const offlineBanner = 'Ngoại tuyến — cài đặt trên máy vẫn dùng được, mục cần mạng sẽ báo rõ';
  static const searchHint = 'Tìm cài đặt';
  static const clearSearch = 'Xóa tìm kiếm';
  static const signedOutTitle = 'Bạn chưa đăng nhập';
  static const signedOutText = 'Chỉ có Ngôn ngữ, Giao diện, Chính sách và Hỗ trợ. Đăng nhập để dùng đủ cài đặt.';
  static const signIn = 'Đăng nhập';
  static const quick = 'Cài đặt nhanh';
  static const quickLargeText = 'Chữ lớn';
  static const quickDark = 'Tối';
  static const quickPlan = 'Gói';
  static const quickExport = 'Xuất dữ liệu';
  static const allSettings = 'Mọi cài đặt';
  static const syncTitle = 'Đồng bộ';
  static const synced = 'Đã đồng bộ 14:32';
  static const syncOffline = 'Ngoại tuyến · 3 chờ';
  static const yourAccount = 'Tài khoản của bạn';
  static const signOut = 'Đăng xuất';
  static const deleteAccount = 'Xóa tài khoản';
  static const soon = 'Màn này sẽ có ở bước sau';
  static const noResultTitle = 'Không thấy cài đặt phù hợp';
  static const noResultText = 'Thử từ khác, ví dụ “ngôn ngữ”, “gói”, “tối”.';
  static const openHelp = 'Mở Trợ giúp';
  static const themeSystem = 'Theo hệ thống';
  static const themeLight = 'Sáng';
  static const themeDark = 'Tối';
  static const version = '1.0.0';

  static const appearanceTitle = 'Giao diện';
  static const appearanceLead = 'Chạm một thẻ để đổi ngay. Lựa chọn được giữ khi mở lại app.';
  static const appearanceOffline = 'Ngoại tuyến — đổi giao diện vẫn áp dụng ngay';
  static const statusTitle = 'Thông tin không chỉ dựa vào màu';
  static const statusSynced = 'Đã đồng bộ';
  static const statusOffline = 'Ngoại tuyến';
  static const statusError = 'Lỗi đồng bộ';
  static const statusSyncing = 'Đang đồng bộ';
  static const statusNote = 'Cả giao diện sáng và tối đều đạt độ tương phản chữ ≥ 4,5:1 (NFR-020); trạng thái luôn có biểu tượng và chữ đi kèm (NFR-022).';
  static const preferenceNotSaved = 'Lựa chọn chỉ giữ trong phiên này (lưu bền sẽ có ở bước sau).';

  static const languageTitle = 'Ngôn ngữ';
  static const languageLead = 'Chọn ngôn ngữ cho giao diện. Đổi ngay, không cần cài lại hay đăng nhập lại.';
  static const languageOffline = 'Ngoại tuyến — đổi ngôn ngữ vẫn áp dụng ngay (chuỗi nằm sẵn trong app)';
  static const systemLanguage = 'Theo ngôn ngữ của máy';
  static const preview = 'Xem trước';
  static const previewKept = 'Nội dung bạn viết giữ nguyên, không bị dịch';
  static const languageTodo = 'Nhãn ngày giờ của lịch đã đổi theo ngay; phần chữ còn lại của app đổi ở bước i18n.';
}
