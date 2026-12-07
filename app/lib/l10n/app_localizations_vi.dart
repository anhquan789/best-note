// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get commonBack => 'Quay lại';

  @override
  String get settingsSearchHint => 'Tìm cài đặt';

  @override
  String get aboutTitle => 'Trợ giúp và phiên bản';

  @override
  String get aboutVersion => 'Phiên bản';

  @override
  String aboutVersionLine(String version) {
    return 'Phiên bản $version';
  }

  @override
  String get aboutBuild => 'Bản dựng';

  @override
  String get aboutPlatform => 'Nền tảng';

  @override
  String get aboutOffline =>
      'Ngoại tuyến — liên kết web (trang hỗ trợ, chính sách) chưa mở được';

  @override
  String get aboutSupport => 'Hỗ trợ';

  @override
  String get aboutMail => 'Gửi email cho hỗ trợ';

  @override
  String get aboutCopiedMail => 'Đã sao chép địa chỉ email hỗ trợ';

  @override
  String get aboutLangs => 'Hỗ trợ bằng';

  @override
  String get aboutLangsSub => 'Tiếng Việt · 日本語 · English';

  @override
  String get aboutInfoTitle => 'Thông tin để kèm khi báo lỗi';

  @override
  String get aboutCopyInfo => 'Sao chép thông tin';

  @override
  String get aboutCopiedInfo => 'Đã sao chép thông tin phiên bản';

  @override
  String get aboutLegal => 'Pháp lý';

  @override
  String get aboutPrivacy => 'Chính sách quyền riêng tư';

  @override
  String get aboutTerms => 'Điều khoản sử dụng';

  @override
  String get aboutCopyright => '© 2026 Team Calendar Notes';

  @override
  String get helpTitle => 'Trợ giúp';

  @override
  String get helpFaq => 'Câu hỏi thường gặp';

  @override
  String get faq1Q => 'App có dùng được khi không có mạng không?';

  @override
  String get faq1A =>
      'Có. Ghi chú và lịch được lưu ngay trên máy nên bạn xem và sửa được mà không cần mạng.';

  @override
  String get faq2Q => 'Ghi chú đã xóa có lấy lại được không?';

  @override
  String get faq2A =>
      'Có. Ghi chú nằm trong thùng rác một thời gian trước khi bị xóa hẳn; bạn khôi phục từ đó.';

  @override
  String get faq3Q => 'Tuần của tôi bắt đầu từ Chủ Nhật, đổi thế nào?';

  @override
  String get faq3A =>
      'Vào Cài đặt › Ngôn ngữ và khu vực › Tuần bắt đầu từ, rồi chọn ngày bạn muốn.';

  @override
  String get faq4Q => 'Chữ trong app quá nhỏ, làm sao phóng to?';

  @override
  String get faq4A =>
      'Vào Cài đặt › Cỡ chữ và trợ năng, rồi chọn cỡ chữ bạn muốn hoặc để app theo cỡ chữ của máy.';

  @override
  String get faq5Q => 'Làm sao đổi giữa giao diện sáng và tối?';

  @override
  String get faq5A =>
      'Vào Cài đặt › Giao diện, rồi chọn Sáng, Tối hoặc Theo hệ thống.';

  @override
  String get languageTitle => 'Ngôn ngữ';

  @override
  String get languageLead =>
      'Chọn ngôn ngữ ưu tiên. Đổi ngay, không cần cài lại hay đăng nhập lại.';

  @override
  String get languageOffline =>
      'Ngoại tuyến — đổi ngôn ngữ vẫn áp dụng ngay (chuỗi nằm sẵn trong app)';

  @override
  String get languageSystem => 'Theo ngôn ngữ của máy';

  @override
  String get languageNameVi => 'Tiếng Việt';

  @override
  String get languageNameEn => 'English';

  @override
  String get languageNameJa => '日本語';

  @override
  String get languagePreview => 'Xem trước';

  @override
  String get languagePreviewKept =>
      'Nội dung bạn viết giữ nguyên, không bị dịch';

  @override
  String get languageScope =>
      'Áp dụng ngay cho Giới thiệu, Trợ giúp, Ngôn ngữ và lịch; các màn khác sẽ được dịch dần ở các bước sau.';

  @override
  String languageFormatLine(String date, String number) {
    return 'Ngày: $date · Số: $number';
  }
}
