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
  String aboutCopyright(String app) {
    return '© 2026 $app';
  }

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
  String languageFormatLine(String date, String number) {
    return 'Ngày: $date · Số: $number';
  }

  @override
  String get noteActPin => 'Ghim';

  @override
  String get noteActUnpin => 'Bỏ ghim';

  @override
  String get noteActPinSub => 'Chỉ bạn thấy ghim này';

  @override
  String get noteActMoveFolder => 'Di chuyển vào thư mục';

  @override
  String get noteActNoFolder => 'Không thư mục';

  @override
  String get noteActAddTags => 'Gắn thẻ';

  @override
  String get noteActNoTags => 'Chưa có thẻ';

  @override
  String get noteActLockedPreview => 'Ghi chú đã khóa';

  @override
  String get noteActStyle => 'Màu và biểu tượng';

  @override
  String get noteActStyleSub => 'Hiện ở danh sách và thẻ ghi chú';

  @override
  String get noteActDuplicate => 'Nhân đôi';

  @override
  String get noteActDuplicateSub => 'Tạo bản sao để sửa riêng';

  @override
  String get noteActDelete => 'Xóa';

  @override
  String get noteActDeleteSub => 'Vào thùng rác, hoàn tác được';

  @override
  String get noteActViewOnlyHint =>
      'Bạn chỉ có quyền xem nên chỉ Ghim được. Di chuyển, Gắn thẻ, Nhân đôi và Xóa dành cho Người chỉnh sửa trở lên.';

  @override
  String get noteActTagsTitle => 'Gắn thẻ';

  @override
  String get noteActFolderTitle => 'Di chuyển vào thư mục';

  @override
  String get noteActDone => 'Xong';

  @override
  String get noteActUndo => 'Hoàn tác';

  @override
  String get noteActToastPinned => 'Đã ghim — chỉ bạn thấy';

  @override
  String get noteActToastUnpinned => 'Đã bỏ ghim';

  @override
  String get noteActToastPinLimit =>
      'Đã ghim đủ 5 ghi chú. Bỏ ghim một ghi chú để ghim thêm.';

  @override
  String get noteActToastOutOfFolder => 'Đã chuyển ra ngoài thư mục';

  @override
  String get noteActToastTags => 'Đã cập nhật thẻ';

  @override
  String get noteActToastDuplicated => 'Đã nhân đôi ghi chú';

  @override
  String get noteActToastTrashed => 'Đã chuyển vào thùng rác';

  @override
  String get noteActToastFailed => 'Chưa thực hiện được. Thử lại sau.';

  @override
  String noteActLockedLabel(String title) {
    return '$title, đã khóa';
  }

  @override
  String noteActToastMoved(String folder) {
    return 'Đã chuyển vào “$folder”';
  }

  @override
  String noteActSemanticsMore(String title) {
    return 'Thao tác ghi chú: $title';
  }

  @override
  String get pinnedTitle => 'Ghim và Gần đây';

  @override
  String get pinnedBack => 'Quay lại';

  @override
  String get pinnedPinned => 'Đã ghim';

  @override
  String get pinnedRecent => 'Mở gần đây';

  @override
  String get pinnedAll => 'Tất cả ghi chú';

  @override
  String get pinnedNonePinned => 'Chưa ghim ghi chú nào.';

  @override
  String get pinnedHint =>
      'Chạm biểu tượng ghim trên thẻ để ghim hoặc bỏ ghim. Ghim tối đa 5 ghi chú.';

  @override
  String get pinnedEmptyTitle => 'Chưa có ghi chú nào gần đây';

  @override
  String get pinnedEmptyText =>
      'Các ghi chú bạn mở sẽ hiện ở đây để quay lại nhanh.';

  @override
  String get pinnedEmptyAction => 'Về danh sách';

  @override
  String get pinnedToastPinned => 'Đã ghim';

  @override
  String get pinnedErrorTitle => 'Chưa tải được ghi chú';

  @override
  String get pinnedRetry => 'Thử lại';

  @override
  String pinnedOpenLabel(String title) {
    return 'Mở ghi chú $title';
  }

  @override
  String get quickTitle => 'Ghi chú nhanh';

  @override
  String get quickClose => 'Đóng';

  @override
  String get quickCloseKept => 'Đã giữ nội dung cho lần sau';

  @override
  String get quickExpand => 'Mở rộng';

  @override
  String get quickOffline => 'Ngoại tuyến — lưu trên máy, đồng bộ khi có mạng';

  @override
  String get quickHint => 'Gõ ý tưởng, địa chỉ, lời nhắc…';

  @override
  String get quickField => 'Nội dung ghi chú nhanh';

  @override
  String get quickFolderChip => 'Ghi chú nhanh';

  @override
  String get quickSaving => 'Đang lưu…';

  @override
  String get quickSaved => 'Đã lưu tự động';

  @override
  String get quickTask => '☐ Công việc';

  @override
  String get quickTime => 'Giờ';

  @override
  String get quickDate => 'Ngày';

  @override
  String get quickBullet => '• Gạch đầu dòng';

  @override
  String get quickClear => 'Xóa nội dung';

  @override
  String get quickCleared => 'Đã xóa nội dung';

  @override
  String get quickSave => 'Lưu';

  @override
  String get quickSaveFailed => 'Chưa lưu được. Nội dung vẫn được giữ.';

  @override
  String get quickDoneTitle => 'Đã lưu';

  @override
  String get quickDoneToast => 'Đã lưu ghi chú nhanh';

  @override
  String get quickSyncLater => 'Sẽ đồng bộ khi có mạng.';

  @override
  String get quickAgain => 'Ghi thêm';

  @override
  String get quickOpenNote => 'Mở ghi chú để sửa tiếp';

  @override
  String get quickFinish => 'Xong';

  @override
  String get quickBlockedTitle => 'Không gian này chỉ cho xem';

  @override
  String get quickBlockedText =>
      'Bạn chỉ có quyền xem nên chưa thể ghi nhanh. Hãy nhờ quản trị viên cấp quyền sửa.';

  @override
  String get quickBackToList => 'Về danh sách';

  @override
  String quickStats(int chars, int words) {
    return '$chars ký tự · $words từ';
  }

  @override
  String quickSavedIn(String first) {
    return '“$first”';
  }

  @override
  String get noteStyleTitle => 'Màu và biểu tượng';

  @override
  String get noteStyleBack => 'Quay lại';

  @override
  String get noteStyleColorSection => 'Màu';

  @override
  String get noteStyleIconSection => 'Biểu tượng';

  @override
  String get noteStyleReset => 'Đặt lại';

  @override
  String get noteStyleApply => 'Áp dụng';

  @override
  String get noteStyleHint =>
      'Màu và biểu tượng hiện ở danh sách và thẻ ghi chú. Màu hiển thị đúng ở giao diện sáng và tối.';

  @override
  String get noteStyleApplied => 'Đã cập nhật màu và biểu tượng';

  @override
  String get noteStyleFailed => 'Không lưu được. Thử lại sau.';

  @override
  String get noteStyleNotFoundTitle => 'Không tìm thấy ghi chú';

  @override
  String get noteStyleNotFoundText =>
      'Ghi chú có thể đã bị xóa hoặc chuyển vào thùng rác.';

  @override
  String get noteStyleLoadError => 'Không mở được ghi chú';

  @override
  String get noteStyleRetry => 'Thử lại';

  @override
  String get noteStyleNoPermission =>
      'Chỉ người chỉnh sửa trở lên mới đổi được màu và biểu tượng.';

  @override
  String get noteViewsBack => 'Quay lại';

  @override
  String get noteViewsRetry => 'Thử lại';

  @override
  String get noteViewsErrorTitle => 'Chưa tải được ghi chú';

  @override
  String get noteViewsLocked => 'Ghi chú đã khóa';

  @override
  String get noteViewsGalleryTitle => 'Chế độ thư viện';

  @override
  String get noteViewsListView => 'Dạng danh sách';

  @override
  String get noteViewsGalleryView => 'Dạng thư viện';

  @override
  String get noteViewsSortLabel => 'Sắp xếp';

  @override
  String get noteViewsEmptyTitle => 'Chưa có ghi chú nào';

  @override
  String get noteViewsEmptyText =>
      'Ghi chú bạn tạo sẽ hiện ở đây dưới dạng thẻ.';

  @override
  String get noteViewsSmartTitle => 'Thư mục thông minh';

  @override
  String get noteViewsSmartLead =>
      'Thư mục thông minh tự cập nhật theo điều kiện. Ghi chú không bị chuyển đi, chỉ được gom để xem.';

  @override
  String get noteViewsSmartNew => 'Tạo thư mục thông minh';

  @override
  String get noteViewsSmartEmptyTitle => 'Chưa có thư mục thông minh';

  @override
  String get noteViewsSmartEmptyText =>
      'Tạo thư mục để gom ghi chú theo thẻ, việc cần làm, ngày sửa…';

  @override
  String get noteViewsSheetTitle => 'Thư mục thông minh mới';

  @override
  String get noteViewsNameLabel => 'Tên';

  @override
  String get noteViewsNameHint => 'Ví dụ: Việc cần làm';

  @override
  String get noteViewsGatherHead => 'Gom các ghi chú thỏa';

  @override
  String get noteViewsModeAll => 'Tất cả điều kiện';

  @override
  String get noteViewsModeAny => 'Một trong các điều kiện';

  @override
  String get noteViewsRulesHead => 'Điều kiện';

  @override
  String get noteViewsPickRule => 'Chọn ít nhất một điều kiện';

  @override
  String get noteViewsCancel => 'Hủy';

  @override
  String get noteViewsCreate => 'Tạo thư mục';

  @override
  String get noteViewsDeleteText =>
      'Chỉ xóa thư mục thông minh. Ghi chú vẫn còn nguyên.';

  @override
  String get noteViewsDelete => 'Xóa';

  @override
  String get noteViewsResultEmptyTitle => 'Chưa có ghi chú nào khớp';

  @override
  String get noteViewsResultEmptyText =>
      'Khi có ghi chú thỏa điều kiện, chúng sẽ hiện ở đây.';

  @override
  String get noteViewsMissingTitle => 'Không tìm thấy thư mục này';

  @override
  String get noteViewsMissingText => 'Thư mục thông minh có thể đã bị xóa.';

  @override
  String get noteViewsBackToList => 'Về danh sách';

  @override
  String get noteViewsCreateFailed =>
      'Chưa tạo được thư mục. Hãy kiểm tra lại tên và điều kiện.';

  @override
  String noteViewsPinned(String title) {
    return '$title, đã ghim';
  }

  @override
  String noteViewsMatches(int n) {
    return '$n ghi chú khớp';
  }

  @override
  String noteViewsCreated(String name) {
    return 'Đã tạo “$name”';
  }

  @override
  String noteViewsDeleteTitle(String name) {
    return 'Xóa “$name”?';
  }

  @override
  String noteViewsDeleteLabel(String name) {
    return 'Xóa thư mục $name';
  }

  @override
  String pinnedPinLabel(String title) {
    return 'Ghim $title';
  }

  @override
  String pinnedUnpinLabel(String title) {
    return 'Bỏ ghim $title';
  }

  @override
  String get noteStyleColor0 => 'Xanh dương';

  @override
  String get noteStyleColor1 => 'Xanh lá';

  @override
  String get noteStyleColor2 => 'Cam';

  @override
  String get noteStyleColor3 => 'Hồng';

  @override
  String get noteStyleColor4 => 'Tím';

  @override
  String get noteStyleColor5 => 'Vàng';

  @override
  String get noteStyleColor6 => 'Đỏ';

  @override
  String get noteStyleColor7 => 'Xám';

  @override
  String noteStyleColorLabel(String name) {
    return 'Màu $name';
  }

  @override
  String get noteStyleIconNote => 'Ghi chú';

  @override
  String get noteStyleIconStar => 'Ngôi sao';

  @override
  String get noteStyleIconFolder => 'Thư mục';

  @override
  String get noteStyleIconTag => 'Thẻ';

  @override
  String get noteStyleIconSparkle => 'Lấp lánh';

  @override
  String get noteStyleIconCalendar => 'Lịch';

  @override
  String get noteStyleIconChecklist => 'Danh sách việc';

  @override
  String get noteStyleIconFlag => 'Cờ';

  @override
  String get noteStyleIconMapPin => 'Địa điểm';

  @override
  String get noteStyleIconMail => 'Thư';

  @override
  String get noteStyleIconImage => 'Ảnh';

  @override
  String get noteStyleIconGlobe => 'Địa cầu';

  @override
  String noteStyleIconLabel(String name) {
    return 'Biểu tượng $name';
  }

  @override
  String noteViewsSortedBy(String name) {
    return 'Sắp theo: $name';
  }

  @override
  String get noteViewsSortEdited => 'Ngày sửa';

  @override
  String get noteViewsSortName => 'Tên (A–Z)';

  @override
  String get noteViewsGroupToday => 'Hôm nay';

  @override
  String get noteViewsGroupWeek => '7 ngày qua';

  @override
  String get noteViewsGroupOlder => 'Cũ hơn';

  @override
  String get noteViewsGroupAll => 'Tất cả';

  @override
  String get noteViewsRuleTag => 'Thẻ';

  @override
  String get noteViewsRulePinned => 'Đã ghim';

  @override
  String get noteViewsRuleChecklist => 'Có checklist';

  @override
  String noteViewsRuleEditedWithin(int days) {
    return 'Sửa trong $days ngày';
  }

  @override
  String noteViewsRuleEditedBetween(String from, String to) {
    return 'Sửa từ $from đến $to';
  }

  @override
  String get notesLoadErrorText =>
      'Dữ liệu đã lưu trên máy vẫn dùng được. Thử lại khi có mạng.';

  @override
  String get notesRetrying => 'Đang thử lại…';

  @override
  String get notesEmptyText =>
      'Ghi lại ý tưởng, biên bản họp, danh sách việc — cả team cùng xem và sửa.';

  @override
  String get notesEmptyTextSolo =>
      'Ghi lại ý tưởng, biên bản họp, danh sách việc.';

  @override
  String get notesCreate => 'Tạo ghi chú';

  @override
  String get notesFabHint => 'Giữ để chọn mẫu';

  @override
  String get notesFabHintClose => 'Đóng gợi ý';

  @override
  String get notesFabPickTemplate => 'Chọn mẫu';

  @override
  String get notesViewOnlyCreate =>
      'Bạn chỉ có quyền xem nên chưa thể tạo ghi chú.';

  @override
  String get notesNoneInFilter => 'Không có ghi chú nào trong mục này.';

  @override
  String get notesTitle => 'Ghi chú';

  @override
  String get newNoteTitle => 'Ghi chú mới';

  @override
  String get newNoteViewOnlyTitle => 'Bạn chỉ có quyền xem';

  @override
  String newNoteViewOnlyText(String name) {
    return 'Vai trò hiện tại của bạn ở $name chưa cho tạo ghi chú. Nhờ Quản trị viên nâng quyền, hoặc chuyển sang không gian làm việc khác.';
  }

  @override
  String get notesSwitchWorkspace => 'Chuyển không gian làm việc';

  @override
  String get newNoteSaveIn => 'Lưu vào';

  @override
  String get newNoteStartFrom => 'Bắt đầu từ';

  @override
  String get newNoteBlank => 'Ghi chú trống';

  @override
  String get newNoteBlankSub => 'Con trỏ nằm sẵn ở tiêu đề';

  @override
  String get newNoteChecklist => 'Checklist';

  @override
  String get newNoteChecklistSub => 'Tích khi xong từng mục';

  @override
  String get newNoteQuickSub => 'Gõ ngay, một chạm để lưu';

  @override
  String get newNoteFromTemplate => 'Từ mẫu';

  @override
  String get newNoteTemplateBadge => 'Mẫu';

  @override
  String get newNoteTemplatesLoading => 'Đang tải mẫu';

  @override
  String get newNoteTemplatesError => 'Chưa tải được mẫu.';

  @override
  String get newNoteSeeAll => 'Xem tất cả mẫu';

  @override
  String get newNoteExitHint =>
      'Thoát khi chưa gõ gì thì ghi chú trống không được lưu.';

  @override
  String get newNoteOffline =>
      'Ngoại tuyến — ghi chú lưu trên máy, đồng bộ khi có mạng';

  @override
  String get tplSaveAs => 'Lưu thành mẫu';

  @override
  String get tplNameHint => 'Ví dụ: Họp 1-1 với khách';

  @override
  String get tplRenameTitle => 'Đổi tên mẫu';

  @override
  String get tplRenamed => 'Đã đổi tên mẫu';

  @override
  String get tplLoadError => 'Chưa tải được mẫu';

  @override
  String get tplLoadErrorText => 'Thử lại khi có mạng.';

  @override
  String get tplEmptyTitle => 'Chưa có mẫu nào';

  @override
  String get tplEmptyText =>
      'Lưu một ghi chú hay dùng thành mẫu để cả không gian làm việc dùng lại.';

  @override
  String get tplHint =>
      'Vuốt ngang để xem trước. Mẫu sinh ra ghi chú mới, bạn sửa tự do.';

  @override
  String get tplPrev => 'Mẫu trước';

  @override
  String get tplNext => 'Mẫu sau';

  @override
  String get tplTitle => 'Mẫu ghi chú';

  @override
  String get tplOffline => 'Ngoại tuyến — dùng được các mẫu đã tải';

  @override
  String get tplUse => 'Dùng mẫu này';

  @override
  String get tplTeam => 'Mẫu của team';

  @override
  String get tplBuiltin => 'Mẫu có sẵn';

  @override
  String get tplRename => 'Đổi tên';

  @override
  String get tplDelete => 'Xóa mẫu';

  @override
  String get tplNameLabel => 'Tên mẫu';

  @override
  String get tplSave => 'Lưu mẫu';

  @override
  String get notesSearch => 'Tìm kiếm';

  @override
  String get notesNotifications => 'Thông báo';

  @override
  String get notesMore => 'Thêm';

  @override
  String get notesMenuFolders => 'Thư mục';

  @override
  String get notesMenuTrash => 'Thùng rác';

  @override
  String get notesMenuMembers => 'Thành viên';

  @override
  String get notesOffline => 'Ngoại tuyến';

  @override
  String get notesSynced => 'Đã đồng bộ';

  @override
  String get notesGridView => 'Dạng lưới';

  @override
  String tplSaveNote(String name) {
    return 'Mẫu mới lấy nội dung của mẫu “$name” và dùng chung cho cả không gian làm việc.';
  }

  @override
  String tplSaved(String name) {
    return 'Đã lưu mẫu “$name”';
  }

  @override
  String tplDeleted(String name) {
    return 'Đã xóa mẫu “$name”';
  }

  @override
  String tplActions(String name) {
    return 'Thao tác mẫu $name';
  }

  @override
  String notesCount(int n) {
    return '$n ghi chú';
  }

  @override
  String notesClearFilter(String label) {
    return 'Bỏ lọc #$label';
  }

  @override
  String get calNoAccessTitle => 'Bạn chưa có quyền xem lịch';

  @override
  String get calNoAccessText =>
      'Hãy nhờ chủ sở hữu hoặc quản trị viên của không gian làm việc cấp quyền.';

  @override
  String get calErrorTitle => 'Chưa tải được lịch';

  @override
  String get calErrorFallback => 'Thử lại khi có mạng.';

  @override
  String get calRetry => 'Thử lại';

  @override
  String get calEmptyTitle => 'Chưa có sự kiện nào';

  @override
  String get calEmptyText =>
      'Tạo cuộc họp đầu tiên — cả team sẽ thấy trên lịch.';

  @override
  String get calEmptyTextSolo => 'Tạo cuộc họp đầu tiên để thấy trên lịch.';

  @override
  String get calCreateEvent => 'Tạo sự kiện';

  @override
  String get calLoadEarlier => 'Tải các ngày trước';

  @override
  String get calBackToToday => 'Về hôm nay';

  @override
  String get calAllDay => 'Cả ngày';

  @override
  String get calOfflineTail => 'Chỉ hiện sự kiện đã tải trên máy · ';

  @override
  String get calQuickTitle => 'Sự kiện mới';

  @override
  String get calQuickOffline =>
      'Ngoại tuyến — sự kiện lưu trên máy, đồng bộ khi có mạng';

  @override
  String get calQuickLocked =>
      'Bạn chỉ có quyền xem lịch nên chưa thể tạo sự kiện.';

  @override
  String get calQuickField => 'Gõ tự nhiên — app tự hiểu giờ và ngày';

  @override
  String get calQuickHint => 'Họp 3pm mai';

  @override
  String get calQuickTry => 'Thử:';

  @override
  String get calQuickExample1 => 'Họp 3pm mai';

  @override
  String get calQuickExample2 => '明日15時 会議';

  @override
  String get calQuickEndsAfter => 'Kết thúc sau';

  @override
  String get calQuickMore => 'Thêm chi tiết';

  @override
  String get calQuickSave => 'Lưu';

  @override
  String get calEventTitle => 'Sự kiện';

  @override
  String get calEventOpenError => 'Chưa mở được sự kiện';

  @override
  String get calEventNotFound =>
      'Sự kiện này không còn nữa hoặc chưa tải về máy.';

  @override
  String get calBack => 'Quay lại';

  @override
  String get calEdit => 'Sửa';

  @override
  String get calDelete => 'Xóa';

  @override
  String get calShare => 'Chia sẻ sự kiện';

  @override
  String get calMore => 'Thêm';

  @override
  String get calDuplicated => 'Đã nhân bản sự kiện';

  @override
  String get calDeleteEvent => 'Xóa sự kiện';

  @override
  String get calOfflineViewing => 'Ngoại tuyến — đang xem bản đã tải';

  @override
  String get calViewOnlyEvent =>
      'Bạn chỉ xem được sự kiện này — không có lệnh Sửa hoặc Xóa.';

  @override
  String get calNoNote => 'Sự kiện này chưa có ghi chú.';

  @override
  String get calOpenNote => 'Mở ghi chú sự kiện';

  @override
  String get calYourTime => 'Giờ theo múi giờ của bạn · ';

  @override
  String get calOriginalZone => 'Múi giờ gốc: ';

  @override
  String get calEnded => 'Đã kết thúc';

  @override
  String get calDeleteViewOnly =>
      'Bạn chỉ có quyền xem nên không xóa được sự kiện.';

  @override
  String get calCancel => 'Hủy';

  @override
  String get calUndo => 'Hoàn tác';

  @override
  String get calEditTitle => 'Sửa sự kiện';

  @override
  String get calClose => 'Đóng';

  @override
  String get calEventName => 'Tên sự kiện';

  @override
  String get calAllDayLabel => 'Cả ngày';

  @override
  String get calDate => 'Ngày';

  @override
  String get calStarts => 'Bắt đầu';

  @override
  String get calEnds => 'Kết thúc';

  @override
  String get calEndAfterStart => 'Giờ kết thúc phải sau giờ bắt đầu.';

  @override
  String get calColor => 'Màu';

  @override
  String get calDeleteKeepsNote => 'Ghi chú của sự kiện vẫn được giữ lại.';

  @override
  String get calNoTitle => '(Chưa đặt tên)';

  @override
  String get calRecreateEvent => 'Tạo lại thành sự kiện mới';

  @override
  String get calSaveEvent => 'Lưu sự kiện';

  @override
  String get calSavedChanges => 'Đã lưu thay đổi';

  @override
  String get calEditLocked =>
      'Bạn chỉ có quyền xem lịch nên các ô bên dưới bị khóa.';

  @override
  String get calDiscardTitle => 'Bỏ thay đổi?';

  @override
  String get calDiscardText => 'Các thay đổi chưa lưu sẽ mất.';

  @override
  String get calKeepEditing => 'Tiếp tục sửa';

  @override
  String get calDiscard => 'Bỏ thay đổi';

  @override
  String get calConflictTitle => 'Sự kiện đã được sửa ở nơi khác';

  @override
  String get calKeepMine => 'Giữ bản của tôi';

  @override
  String get calUseRemote => 'Dùng bản mới';

  @override
  String get calLater => 'Để sau';

  @override
  String get calDeleteAnyway => 'Vẫn xóa';

  @override
  String get calRepeatTitle => 'Lặp lại';

  @override
  String get calRepeatNone => 'Không lặp';

  @override
  String get calRepeatDaily => 'Hằng ngày';

  @override
  String get calRepeatWeekly => 'Hằng tuần';

  @override
  String get calRepeatMonthly => 'Hằng tháng';

  @override
  String get calRepeatCustom => 'Tùy chỉnh';

  @override
  String get calRepeatCustomHint => 'Mỗi 2 tuần, thứ Hai và thứ Tư…';

  @override
  String get calRepeatEvery => 'Mỗi';

  @override
  String get calRepeatUnitDay => 'Ngày';

  @override
  String get calRepeatUnitWeek => 'Tuần';

  @override
  String get calRepeatUnitMonth => 'Tháng';

  @override
  String get calRepeatDecrease => 'Giảm';

  @override
  String get calRepeatIncrease => 'Tăng';

  @override
  String get calRepeatEnds => 'Kết thúc';

  @override
  String get calRepeatEndNever => 'Không bao giờ';

  @override
  String get calRepeatEndDate => 'Đến ngày';

  @override
  String get calRepeatEndCount => 'Sau số lần';

  @override
  String get calRepeatEndDateField => 'Ngày kết thúc';

  @override
  String get calRepeatPlus1Month => '+1 tháng';

  @override
  String get calRepeatPlus3Months => '+3 tháng';

  @override
  String get calRepeatYearEnd => 'Hết năm';

  @override
  String get calRepeatTimes => 'lần';

  @override
  String get calRepeatNext => 'Các lần kế tiếp';

  @override
  String get calRepeatDone => 'Xong';

  @override
  String get calRepeatLocked =>
      'Bạn chỉ có quyền xem nên không đổi được kiểu lặp.';

  @override
  String get calRepeatRawKept =>
      'Luật lặp này được giữ nguyên. Chọn một kiểu bên dưới để thay thế.';

  @override
  String get calScopeEditTitle => 'Áp dụng thay đổi cho…';

  @override
  String get calScopeThis => 'Chỉ sự kiện này';

  @override
  String get calScopeFuture => 'Sự kiện này và các lần sau';

  @override
  String get calScopeAll => 'Tất cả các lần';

  @override
  String get calScopeSave => 'Lưu';

  @override
  String get calDeleteRepeatTitle => 'Xóa sự kiện lặp lại?';

  @override
  String get calLocationTitle => 'Địa điểm';

  @override
  String get calLocationHint => 'Phòng họp, địa chỉ hoặc liên kết họp';

  @override
  String get calLocationLocked => 'Bạn xem được địa điểm nhưng không sửa.';

  @override
  String get calLocationNote =>
      'Địa điểm chỉ là chữ (chưa có bản đồ). App chưa mở được liên kết web, nên liên kết chỉ được lưu lại.';

  @override
  String get calLocationLink => 'Liên kết họp trực tuyến';

  @override
  String get calClear => 'Xóa';

  @override
  String get calInviteesTitle => 'Người tham gia';

  @override
  String get calInviteesSearch => 'Tìm thành viên';

  @override
  String get calInviteesAll => 'Chọn tất cả';

  @override
  String get calInviteesNone => 'Bỏ chọn tất cả';

  @override
  String get calInviteesEmpty => 'Không tìm thấy thành viên nào.';

  @override
  String get calInviteesOrganizer => 'Người tổ chức';

  @override
  String get calInviteesLocked =>
      'Bạn xem được danh sách người tham gia nhưng không sửa.';

  @override
  String get calTzTitle => 'Múi giờ';

  @override
  String get calTzSearch => 'Tìm thành phố (Tokyo, 東京, Hà Nội…)';

  @override
  String get calTzEmpty => 'Không tìm thấy múi giờ nào.';

  @override
  String get calTzYourTime => 'giờ của bạn';

  @override
  String get calTzSame => 'Cùng giờ';

  @override
  String get calTzDst => 'giờ mùa hè/đổi giờ';

  @override
  String get calTzNextDay => 'hôm sau';

  @override
  String get calTzPrevDay => 'hôm trước';

  @override
  String get calTzSameDay => 'cùng ngày';

  @override
  String get calTzLocked => 'Bạn xem được múi giờ nhưng không sửa.';

  @override
  String calTzStartAt(String zone, String time) {
    return 'Giờ bắt đầu ở $zone: $time';
  }

  @override
  String get calTzRuleShifted => 'Ngày lặp trong tuần đã dời theo múi giờ mới.';

  @override
  String get calTzOccurrencesMoved =>
      'Giờ mùa hè khác nhau nên một số lần lặp sẽ lệch giờ so với trước.';

  @override
  String get calEventLocation => 'Địa điểm';

  @override
  String get calEventAttendees => 'Người tham gia';

  @override
  String get calEventTimeZone => 'Múi giờ';

  @override
  String get calNoneYet => 'Chưa có';

  @override
  String get calNoInvitees => 'Chưa mời ai';

  @override
  String get calReminderTitle => 'Lời nhắc';

  @override
  String get calReminderBefore => 'Nhắc tôi trước';

  @override
  String get calReminderAdd => 'Thêm';

  @override
  String get calReminderUnitMin => 'phút';

  @override
  String get calReminderUnitHour => 'giờ';

  @override
  String get calReminderUnitDay => 'ngày';

  @override
  String get calReminderRemove => 'Bỏ';

  @override
  String get calReminderPreview => 'Sẽ nhắc lúc';

  @override
  String get calReminderPast => 'Đã qua';

  @override
  String get calReminderLimit => 'Tối đa 5 lời nhắc cho mỗi sự kiện.';

  @override
  String get calReminderLocked => 'Bạn xem được lời nhắc nhưng không sửa.';

  @override
  String get calReminderFoot =>
      'Nếu sự kiện đổi giờ, lời nhắc dời theo. Nếu bị hủy, lời nhắc tự hủy.';

  @override
  String get calEventReminders => 'Lời nhắc';

  @override
  String get calNoReminders => 'Không nhắc';

  @override
  String get calRemindersUnavailable => 'Chưa khả dụng';

  @override
  String get calCreateNote => 'Tạo ghi chú họp';

  @override
  String get calNoteCreating => 'Đang tạo…';

  @override
  String get calOpenOccurrenceNote => 'Mở ghi chú buổi này';

  @override
  String get calCreateOccurrenceNote => 'Tạo ghi chú buổi này';

  @override
  String get calOpenPreviousNote => 'Mở ghi chú buổi trước';

  @override
  String get calOpenSeriesNote => 'Mở ghi chú cả chuỗi';

  @override
  String get calCreateSeriesNote => 'Tạo ghi chú cả chuỗi';

  @override
  String get calNoteCreateFailed =>
      'Không tạo được ghi chú. Kiểm tra mạng rồi thử lại.';

  @override
  String calShownUpTo(String date) {
    return 'Đã hiện đến $date';
  }

  @override
  String calEventLabel(String title, String time) {
    return '$title, $time';
  }

  @override
  String calTimeRange(String start, String end) {
    return '$start đến $end';
  }

  @override
  String get calQuickSavedOffline => 'Đã lưu trên máy — sẽ đồng bộ khi có mạng';

  @override
  String calQuickCreated(String title) {
    return 'Đã tạo “$title”';
  }

  @override
  String calStartsIn(String d) {
    return 'Bắt đầu sau $d';
  }

  @override
  String calRemaining(String d) {
    return 'Đang diễn ra · còn $d';
  }

  @override
  String get calDeleteTitle => 'Xóa sự kiện?';

  @override
  String calDeleted(String title) {
    return 'Đã xóa “$title”';
  }

  @override
  String calDeleteNotifies(int n) {
    return '$n người tham gia sẽ nhận thông báo hủy.';
  }

  @override
  String calConflictText(String remoteTitle) {
    return 'Bản mới có tên “$remoteTitle”. Bạn muốn giữ bản nào?';
  }

  @override
  String calDeleteConflict(String remoteTitle) {
    return 'Sự kiện vừa được sửa ở nơi khác (“$remoteTitle”). Bạn vẫn muốn xóa bản mới này?';
  }

  @override
  String calRepeatOnWeekday(String dow) {
    return 'Vào $dow';
  }

  @override
  String calRepeatOnDay(int day) {
    return 'Vào ngày $day mỗi tháng';
  }

  @override
  String calInviteeRemove(String name) {
    return 'Bỏ $name';
  }

  @override
  String calPeopleCount(int n) {
    return '$n người';
  }

  @override
  String get colorSheetTitle => 'Màu sự kiện';

  @override
  String get colorSheetGroup => 'Màu';

  @override
  String get colorSheetLocked => 'Bạn thấy màu nhưng không đổi được.';

  @override
  String get colorSheetHint =>
      'Mỗi màu có kèm tên và hình riêng, nên vẫn phân biệt được khi không nhìn rõ màu.';

  @override
  String colorSheetPreview(String range, String name) {
    return '$range · $name';
  }

  @override
  String get dayToday => 'Hôm nay';

  @override
  String get dayPrevDay => 'Ngày trước';

  @override
  String get dayNextDay => 'Ngày sau';

  @override
  String get dayMore => 'Thêm';

  @override
  String get dayMonthView => 'Xem theo tháng';

  @override
  String get dayListView => 'Dạng danh sách';

  @override
  String get dayBack => 'Quay lại';

  @override
  String get dayAddToDay => 'Thêm vào ngày này';

  @override
  String get dayNewEvent => 'Sự kiện mới';

  @override
  String get dayNewTask => 'Việc có hạn';

  @override
  String get dayDailyNote => 'Ghi chú hằng ngày';

  @override
  String get dayShared => 'chung';

  @override
  String get dayTasksDue => 'Việc đến hạn';

  @override
  String get dayOverdue => 'Quá hạn';

  @override
  String get dayNoTasks => 'Không có công việc nào đến hạn ngày này.';

  @override
  String get dayEvents => 'Sự kiện';

  @override
  String get dayAllDay => 'Cả ngày';

  @override
  String get dayNoEvents => 'Chưa có sự kiện nào trong ngày này.';

  @override
  String get dayLive => 'Đang diễn ra';

  @override
  String get daySetTime => 'Đặt giờ';

  @override
  String get daySetTimeTitle => 'Đặt giờ cho công việc';

  @override
  String get dayRecreateTask => 'Tạo lại thành việc mới';

  @override
  String get dayOpenNote => 'Mở ghi chú';

  @override
  String get dayTaskFromNote => 'Tên việc lấy từ ghi chú.';

  @override
  String get dayTaskDeleted => 'Đã xóa việc';

  @override
  String get dayDeleteTask => 'Xóa việc';

  @override
  String get daySaveTask => 'Lưu việc';

  @override
  String get dayTaskDate => 'Ngày';

  @override
  String get dayTaskName => 'Tên việc';

  @override
  String get dayEditTaskTitle => 'Sửa việc';

  @override
  String get dayTaskBlockGone =>
      'Dòng tạo ra việc này không còn trong ghi chú.';

  @override
  String get dayTaskNoteGone => 'Ghi chú của việc này không còn trên máy này.';

  @override
  String get dayOtherTime => 'Giờ khác';

  @override
  String get dayRemoveTime => 'Bỏ giờ (chỉ giữ ngày hạn)';

  @override
  String get dayAddTaskTitle => 'Thêm việc có hạn';

  @override
  String get dayTaskHint => 'Ví dụ: Gửi báo giá';

  @override
  String get dayAdd => 'Thêm';

  @override
  String get dayTasksFailedTitle => 'Chưa tải được danh sách việc';

  @override
  String get dayRetry => 'Thử lại';

  @override
  String get daySaving => 'Đang lưu';

  @override
  String dayDailyNoneReadOnly(String dm) {
    return 'Chưa có ghi chú cho $dm';
  }

  @override
  String dayDailyNone(String dm) {
    return 'Chưa có — chạm để viết ghi chú cho $dm';
  }

  @override
  String dayOverdueMore(int n) {
    return 'và $n việc quá hạn khác';
  }

  @override
  String daySummary(int events, int open, int total) {
    return '$events sự kiện · $open/$total việc còn lại';
  }

  @override
  String dayAddTaskFor(String day) {
    return 'Hạn: $day';
  }

  @override
  String dayTaskDone(String title) {
    return 'Hoàn thành: $title';
  }

  @override
  String dayTaskOpen(String title) {
    return 'Chưa xong: $title';
  }

  @override
  String get meetFindTitle => 'Tìm trong ghi chú họp';

  @override
  String get meetFindBack => 'Quay lại';

  @override
  String get meetFindOffline =>
      'Ngoại tuyến — chỉ tìm trong ghi chú đã tải trên máy';

  @override
  String get meetFindHint => 'Tìm nội dung họp, ví dụ: ngân sách';

  @override
  String get meetFindField => 'Tìm trong ghi chú họp';

  @override
  String get meetFindClear => 'Xóa từ khóa';

  @override
  String get meetFindRecent => 'Tìm gần đây';

  @override
  String get meetFindAll => 'Tất cả ghi chú họp, mới nhất trước';

  @override
  String get meetFindEmptyTitle => 'Không thấy cuộc họp nào';

  @override
  String get meetFindEmptyText =>
      'Thử từ khóa khác hoặc nới bộ lọc. Chỉ tìm trong những cuộc họp đã có ghi chú.';

  @override
  String get meetFindNoNotesTitle => 'Chưa có ghi chú họp nào';

  @override
  String get meetFindNoNotesText =>
      'Ghi chú gắn vào cuộc họp sẽ tìm được ở đây.';

  @override
  String get meetFindClearFilters => 'Xóa bộ lọc';

  @override
  String get meetFindErrorTitle => 'Chưa tải được ghi chú họp';

  @override
  String get meetFindRetry => 'Thử lại';

  @override
  String get meetFindFilters => 'Bộ lọc';

  @override
  String get meetFindFiltersGroup => 'Bộ lọc đang bật';

  @override
  String get meetFindSheetDate => 'Thời gian';

  @override
  String get meetFindSheetPeople => 'Người tham dự';

  @override
  String get meetFindSheetTags => 'Thẻ / dự án';

  @override
  String get meetFindSheetType => 'Loại họp';

  @override
  String get meetFindRecurringOnly => 'Chỉ họp lặp';

  @override
  String get meetFindRecurring => 'Họp lặp';

  @override
  String get meetFindClearSheet => 'Xóa lọc';

  @override
  String get meetFindAnyTime => 'Mọi lúc';

  @override
  String get meetFindDays7 => '7 ngày';

  @override
  String get meetFindDays30 => '30 ngày';

  @override
  String get meetFindLastWeek => 'Tuần trước';

  @override
  String get meetFindNoPeople =>
      'Chưa có người tham dự nào được ghi trong các cuộc họp này.';

  @override
  String get meetFindNoTags => 'Chưa có thẻ nào ở các ghi chú họp.';

  @override
  String meetFindFiltersWithCount(int n) {
    return 'Bộ lọc · $n';
  }

  @override
  String meetFindSummary(int n) {
    return '$n cuộc họp có ghi chú khớp';
  }

  @override
  String meetFindShow(int n) {
    return 'Xem $n cuộc họp';
  }

  @override
  String meetFindRemoveFilter(String what) {
    return 'Bỏ lọc $what';
  }

  @override
  String meetFindResultLabel(String title, String when) {
    return '$title, $when';
  }

  @override
  String get meetingTitle => 'Họp và ghi chú';

  @override
  String get meetingBack => 'Quay lại';

  @override
  String get meetingOffline => 'Ngoại tuyến — chỉ hiện ghi chú đã tải';

  @override
  String get meetingWeekGroup => 'Tuần này';

  @override
  String get meetingFilterGroup => 'Lọc theo ghi chú';

  @override
  String get meetingPreview => 'Xem trước';

  @override
  String get meetingToday => 'Hôm nay';

  @override
  String get meetingYesterday => 'Hôm qua';

  @override
  String get meetingTomorrow => 'Ngày mai';

  @override
  String get meetingNote => 'Ghi chú';

  @override
  String get meetingNoNote => 'Chưa ghi';

  @override
  String get meetingQuick => 'Ghi nhanh';

  @override
  String get meetingLegendHas => 'Có ghi chú';

  @override
  String get meetingLegendMissed => 'Đã họp, chưa ghi';

  @override
  String get meetingLegendUpcoming => 'Sắp tới';

  @override
  String get meetingEmptyTitle => 'Không có cuộc họp nào';

  @override
  String get meetingNoMatch => 'Không có cuộc họp nào khớp';

  @override
  String get meetingNoMeetingThatDay => 'Ngày này chưa có cuộc họp';

  @override
  String get meetingErrorTitle => 'Chưa tải được lịch';

  @override
  String get meetingRetry => 'Thử lại';

  @override
  String get meetingQuickTitle => 'Ghi nhanh cho cuộc họp';

  @override
  String get meetingQuickHint => 'Quyết định, việc cần làm, ý chính…';

  @override
  String get meetingQuickField => 'Nội dung ghi nhanh';

  @override
  String get meetingLater => 'Để sau';

  @override
  String get meetingSave => 'Lưu vào cuộc họp';

  @override
  String get meetingSaving => 'Đang lưu…';

  @override
  String get meetingFindEntry => 'Tìm trong ghi chú họp';

  @override
  String get meetingTasksEntry => 'Việc từ cuộc họp';

  @override
  String meetingAll(int n) {
    return 'Tất cả $n';
  }

  @override
  String meetingWithNote(int n) {
    return 'Có ghi chú $n';
  }

  @override
  String meetingWithoutNote(int n) {
    return 'Chưa có ghi chú $n';
  }

  @override
  String meetingOpenTasks(int n) {
    return '$n việc mở';
  }

  @override
  String meetingSaved(String title) {
    return 'Đã lưu ghi chú cho “$title”';
  }

  @override
  String get meetTasksTitle => 'Việc từ cuộc họp';

  @override
  String get meetTasksBack => 'Quay lại';

  @override
  String get meetTasksOffline =>
      'Ngoại tuyến — thay đổi lưu trên máy, đồng bộ khi có mạng';

  @override
  String get meetTasksByMeeting => 'Theo cuộc họp';

  @override
  String get meetTasksByDue => 'Theo hạn';

  @override
  String get meetTasksEveryone => 'Tất cả';

  @override
  String get meetTasksMine => 'Của tôi';

  @override
  String meetTasksPersonChip(String name, int count) {
    return '$name ($count)';
  }

  @override
  String meetTasksPersonEmpty(String name) {
    return '$name không có việc nào đang mở';
  }

  @override
  String get meetTasksPersonEmptyText =>
      'Bật “Hiện việc đã xong” để xem các việc đã hoàn thành.';

  @override
  String get meetTasksShowDone => 'Hiện việc đã xong';

  @override
  String get meetTasksGroupLabel => 'Cách nhóm việc';

  @override
  String get meetTasksWhoLabel => 'Lọc theo người nhận';

  @override
  String get meetTasksEmptyTitle => 'Không còn việc từ họp';

  @override
  String get meetTasksEmptyText => 'Mọi việc phát sinh từ cuộc họp đã xong.';

  @override
  String get meetTasksNoneTitle => 'Chưa có việc nào từ họp';

  @override
  String get meetTasksNoneText => 'Việc trong ghi chú họp sẽ hiện ở đây.';

  @override
  String get meetTasksErrorTitle => 'Chưa tải được việc';

  @override
  String get meetTasksRetry => 'Thử lại';

  @override
  String get meetTasksUndo => 'Hoàn tác';

  @override
  String get meetTasksToday => 'Hôm nay';

  @override
  String get meetTasksTomorrow => 'Ngày mai';

  @override
  String get meetTasksOverdue => 'Quá hạn';

  @override
  String get meetTasksWeek => 'Trong tuần';

  @override
  String get meetTasksLater => 'Sau đó';

  @override
  String get meetTasksDone => 'Đã xong';

  @override
  String get meetTasksReopened => 'Đã mở lại việc';

  @override
  String get meetTasksViewOnly =>
      'Bạn chỉ có quyền xem nên không đổi được trạng thái việc';

  @override
  String meetTasksProgress(int done, int total) {
    return '$done/$total việc xong';
  }

  @override
  String meetTasksOverdueDays(int n) {
    return 'Quá hạn $n ngày';
  }

  @override
  String meetTasksGroupCount(String label, int n) {
    return '$label · $n';
  }

  @override
  String meetTasksDoneToast(String title) {
    return 'Đã xong · ghi chú họp “$title” sẽ cập nhật khi bạn mở';
  }

  @override
  String meetTasksOpenMeeting(String title) {
    return 'Mở ghi chú họp $title';
  }

  @override
  String get calOfflineTitle => 'Lịch khi ngoại tuyến';

  @override
  String get calOfflineBack => 'Quay lại';

  @override
  String get calOfflineQueue => 'Hàng đợi đồng bộ';

  @override
  String get calOfflineDeletedFallback => 'Sự kiện đã xóa';

  @override
  String get calOfflineOfflineHint =>
      'Hiện ngay trên lịch của bạn, gửi lên khi có mạng.';

  @override
  String get calOfflineSyncingHint => 'Bạn cứ dùng lịch bình thường.';

  @override
  String get calOfflineOkHint => 'Mọi thay đổi lịch đã được gửi.';

  @override
  String get calOfflineEmpty => 'Không có thay đổi lịch nào đang chờ.';

  @override
  String get calOfflineCreate => 'Tạo sự kiện (ngoại tuyến)';

  @override
  String get calOfflineWaitNetwork => 'Chờ có mạng';

  @override
  String get calOfflineSending => 'Đang gửi…';

  @override
  String get calOfflineSyncNow => 'Đồng bộ ngay';

  @override
  String get calOfflineViewOnly =>
      'Bạn chỉ có quyền xem nên không tạo được sự kiện khi ngoại tuyến.';

  @override
  String get calOfflineFoot =>
      'Thay đổi lưu trên máy, không mất khi tắt và mở lại app. Nếu người khác đã xóa sự kiện bạn sửa, app báo rõ và giữ nội dung của bạn.';

  @override
  String get calOfflineSyncing => 'Đang đồng bộ…';

  @override
  String get calOfflineAllSynced => 'Đã đồng bộ xong';

  @override
  String calOfflineOfflinePill(int n) {
    return 'Ngoại tuyến · $n thay đổi chờ đồng bộ';
  }

  @override
  String calOfflinePendingPill(int n) {
    return '$n thay đổi chờ đồng bộ';
  }

  @override
  String get timeSheetTitle => 'Chọn giờ';

  @override
  String get timeSheetStep => 'Bước 15 phút';

  @override
  String get timeSheetHourGroup => 'Giờ và phút';

  @override
  String get timeSheetHour => 'Giờ';

  @override
  String get timeSheetMinute => 'Phút';

  @override
  String get timeSheetEndsAfter => 'Kết thúc sau';

  @override
  String timeSheetDstGap(String picked, String actual) {
    return 'Giờ $picked không có vào ngày này (đồng hồ nhảy giờ), sẽ lưu thành $actual.';
  }

  @override
  String timeSheetAmbiguous(String picked, String offset) {
    return 'Giờ $picked xảy ra hai lần vào ngày này (đồng hồ lùi), sẽ lưu theo lần đầu ($offset).';
  }

  @override
  String get taskDoneTitle => 'Hoàn thành công việc';

  @override
  String get taskDoneOffline =>
      'Ngoại tuyến — đánh dấu áp dụng trên máy, đồng bộ sau';

  @override
  String get taskDoneLead =>
      'Một công việc, hai nơi: tick ở lịch hoặc ở ghi chú đều được, nơi kia cập nhật ngay.';

  @override
  String get taskDoneCalHead => 'Trên lịch · Việc đến hạn';

  @override
  String get taskDoneNoteHead => 'Trong ghi chú sự kiện';

  @override
  String get taskDoneNoteTitle => 'Việc cần làm';

  @override
  String get taskDoneTaskTitle => 'Gửi báo giá cho Kuma';

  @override
  String get taskDoneTaskSub => '09:30 · Họp kế hoạch quý 4';

  @override
  String get taskDoneOpen => 'Chưa hoàn thành';

  @override
  String get taskDoneAssignee =>
      'Người được giao: Linh Trần · mọi người có quyền sửa đều tick được';

  @override
  String get taskDoneViewer =>
      'Bạn chỉ có quyền xem hoặc bình luận nên ô hoàn thành bị khóa. Người có quyền chỉnh sửa tick được, kể cả khi không phải người được giao.';

  @override
  String get taskDoneSaving => 'Đang lưu';

  @override
  String get taskDoneError =>
      'Không lưu được, đã hoàn tác. Kiểm tra mạng rồi thử lại.';

  @override
  String get taskDoneUndo => 'Hoàn tác';

  @override
  String get taskDoneHistHead => 'Lịch sử gần đây';

  @override
  String get taskDoneHistEmpty => 'Chưa có lịch sử — thử tick.';

  @override
  String get taskDoneLabHead => 'Phòng thử';

  @override
  String get taskDoneRemote => 'Hà tick ở máy khác';

  @override
  String get taskDoneFailNext => 'Lần lưu tới sẽ lỗi';

  @override
  String get taskDoneReset => 'Đặt lại công việc';

  @override
  String get taskDoneMe => 'Bạn';

  @override
  String get taskDoneHa => 'Hà';

  @override
  String taskDoneDone(String by, String at) {
    return '$by hoàn thành lúc $at';
  }

  @override
  String taskDoneHistDone(String n, String at) {
    return '$n hoàn thành lúc $at';
  }

  @override
  String taskDoneHistUndone(String n, String at) {
    return '$n bỏ dấu lúc $at';
  }

  @override
  String calTzDiffHours(String sign, int hours, String minutes) {
    return '$sign$hours$minutes giờ';
  }

  @override
  String get calColor0 => 'Xanh ngọc';

  @override
  String get calColor1 => 'Xanh dương';

  @override
  String get calColor2 => 'Tím';

  @override
  String get calColor3 => 'Hồng';

  @override
  String get calColor4 => 'Cam';

  @override
  String get calColor5 => 'Vàng';

  @override
  String get calColor6 => 'Xanh lá';

  @override
  String get calColor7 => 'Xám';

  @override
  String get dayCheckedOn => 'Bỏ đánh dấu hoàn thành';

  @override
  String get dayCheckedOff => 'Đánh dấu hoàn thành';

  @override
  String meetTasksReopenLabel(String task) {
    return 'Mở lại việc $task';
  }

  @override
  String meetTasksTickLabel(String task) {
    return 'Đánh dấu xong việc $task';
  }

  @override
  String get calOfflineAll =>
      'Mọi sự kiện đã lưu trên máy này đều xem được khi ngoại tuyến.';

  @override
  String calOfflineCacheSameYear(int m1, int m2, int year) {
    return 'Dữ liệu đã tải trên máy: tháng $m1 – tháng $m2/$year. Ngoài khoảng này báo “chưa có dữ liệu”.';
  }

  @override
  String calOfflineCacheDiffYear(int m1, int y1, int m2, int y2) {
    return 'Dữ liệu đã tải trên máy: tháng $m1/$y1 – tháng $m2/$y2. Ngoài khoảng này báo “chưa có dữ liệu”.';
  }

  @override
  String get calOfflineKindCreate => 'Tạo mới';

  @override
  String get calOfflineKindUpdate => 'Đã sửa';

  @override
  String get calOfflineKindDelete => 'Đã xóa';

  @override
  String get calOfflineStateWaiting => 'Chờ đồng bộ';

  @override
  String get calOfflineStateConflict => 'Cần gộp';

  @override
  String get calOfflineStateRejected => 'Bị từ chối';

  @override
  String calOfflineRejectedWith(String error) {
    return 'Không áp dụng được: $error. Nội dung bạn nhập vẫn được giữ để xem hoặc sao chép.';
  }

  @override
  String get calOfflineRejectedWithout =>
      'Không áp dụng được. Nội dung bạn nhập vẫn được giữ để xem hoặc sao chép.';

  @override
  String timeSheetMinutes(int m) {
    return '$m phút';
  }

  @override
  String timeSheetHours(int h) {
    return '$h giờ';
  }

  @override
  String timeSheetHoursMinutes(int h, int m) {
    return '$h giờ $m phút';
  }

  @override
  String timeSheetSummary(String from, String to, String duration) {
    return 'Từ $from đến $to · $duration';
  }

  @override
  String get calDayNotLoaded =>
      'Ngày này chưa được tải về máy. Cần mạng để xem.';

  @override
  String get calDayEmptyHint =>
      'Ngày này còn trống — chạm một khung giờ hoặc nút + để tạo sự kiện.';

  @override
  String get calMonthHint => 'Vuốt ngang để đổi tháng · chạm ngày để xem trước';

  @override
  String calWeekNumber(int n) {
    return 'Tuần $n';
  }

  @override
  String get calRangeNotLoaded =>
      'Khoảng thời gian này chưa được tải về máy. Cần mạng để xem.';

  @override
  String get calNoEventsLabel => 'không có sự kiện';

  @override
  String calEventsCount(int n) {
    return '$n sự kiện';
  }

  @override
  String calEventsAllDayCount(int n) {
    return '$n cả ngày';
  }

  @override
  String get calNoEvents => 'Không có sự kiện';

  @override
  String get calOpenDay => 'Mở ngày';

  @override
  String get calAddEvent => 'Thêm sự kiện';

  @override
  String get calNoDataDay => 'Chưa có dữ liệu ngày này trên máy.';

  @override
  String get calEmptyAdd =>
      'Lịch còn trống — chạm “Thêm” để tạo sự kiện đầu tiên.';

  @override
  String get calDayEmptyShort => 'Ngày này chưa có sự kiện.';

  @override
  String get calWeekNotLoaded =>
      'Tuần này chưa được tải về máy. Cần mạng để xem.';

  @override
  String get calWeekEmpty => 'Tuần này chưa có sự kiện — chạm nút + để tạo.';

  @override
  String get calWeekDragHint =>
      'Kéo trên lưới để tạo sự kiện. Giữ rồi kéo một sự kiện để dời giờ.';

  @override
  String get calWeekDragHintClose => 'Đóng gợi ý';

  @override
  String get calViewOnlyBadge => 'Chỉ xem';

  @override
  String get calSearch => 'Tìm sự kiện';

  @override
  String get calOfflineViewable => 'Ngoại tuyến — xem được sự kiện đã tải';

  @override
  String get calDetails => 'Chi tiết';

  @override
  String get calPrevMonth => 'Tháng trước';

  @override
  String get calNextMonth => 'Tháng sau';

  @override
  String get calViewDay => 'Ngày';

  @override
  String get calViewWeek => 'Tuần';

  @override
  String get calViewMonth => 'Tháng';

  @override
  String get calViewList => 'Danh sách';

  @override
  String get calGoogle => 'Lịch Google';

  @override
  String get calOfflineView => 'Xem khi ngoại tuyến';

  @override
  String calConflictUpdated(String message) {
    return '$message. Đã cập nhật theo bản mới.';
  }

  @override
  String get calDuplicate => 'Nhân bản';

  @override
  String get planBack => 'Quay lại';

  @override
  String get planFree => 'Miễn phí';

  @override
  String get planTeam => 'Team';

  @override
  String get planG1 => 'Chưa bán gói nào. Giới hạn hiển thị chỉ để minh họa.';

  @override
  String get planCurrentTitle => 'Gói';

  @override
  String get planCurrentPlan => 'Gói hiện tại';

  @override
  String get planPlanLimits => 'Giới hạn gói';

  @override
  String get planOffline =>
      'Ngoại tuyến — đang hiện thông tin gói đã tải lần gần nhất, có thể chưa mới';

  @override
  String get planOverBanner =>
      'Team đang vượt giới hạn của gói Miễn phí (do hạ gói). Dữ liệu vẫn nguyên và đọc được; chỉ việc thêm mới bị chặn.';

  @override
  String get planNoUsage =>
      'Bạn chỉ xem được tên gói của team. Mức đang dùng chỉ Chủ sở hữu và Quản trị viên thấy. Cần biết thêm thì hỏi họ.';

  @override
  String get planOwnerOnly =>
      'Chỉ Chủ sở hữu mới mua hoặc quản lý gói. Bạn xem được giới hạn và mức dùng.';

  @override
  String get planUpgrade => 'Nâng cấp';

  @override
  String get planErrorTitle => 'Chưa tải được thông tin gói';

  @override
  String get planErrorText =>
      'Dữ liệu trong app vẫn an toàn. Thử lại khi có mạng.';

  @override
  String get planRetry => 'Thử lại';

  @override
  String get planUnavailableTitle => 'Gói chưa khả dụng';

  @override
  String get planUnavailableText =>
      'Gói và thanh toán chưa khả dụng ở bản này. Dữ liệu của bạn không bị giới hạn.';

  @override
  String get planTryInvite => 'Mời thêm một thành viên';

  @override
  String get planTryInviteHint =>
      'Thanh giới hạn đầy dần; chạm giới hạn thì app chặn và giải thích.';

  @override
  String get planRoomLeft => 'Còn chỗ để mời thêm';

  @override
  String get planMeterOk => 'Còn thoải mái';

  @override
  String get planMeterNear => 'Sắp đạt giới hạn';

  @override
  String get planMeterFull => 'Đã đạt giới hạn — chặn thêm mới';

  @override
  String get planMembers => 'Thành viên';

  @override
  String get planWorkspaces => 'Không gian làm việc';

  @override
  String get planStorage => 'Dung lượng';

  @override
  String get planHistory => 'Lịch sử phiên bản';

  @override
  String get planUpgradeTitle => 'Nâng cấp gói';

  @override
  String get planUpgradeOffline => 'Ngoại tuyến — cần có mạng để nâng cấp';

  @override
  String get planUpgradeOwnerOnly =>
      'Chỉ Chủ sở hữu mới nâng cấp được. Hãy nhờ Chủ sở hữu nâng cấp gói giúp team.';

  @override
  String get planBackToSettings => 'Quay lại Cài đặt';

  @override
  String get planUpgradeUnavailable =>
      'Bản này chưa bán gói nào và chưa có thanh toán.';

  @override
  String get planUpgradeIntro =>
      'Một gói trả phí cho cả team. Giới hạn cao hơn; dữ liệu đã có không bao giờ bị khóa.';

  @override
  String get planCompare => 'Bảng so sánh';

  @override
  String get planAlwaysFree => 'Đọc, xuất và khôi phục luôn miễn phí';

  @override
  String get planRecommended => 'Khuyên dùng';

  @override
  String get planChooseTeam => 'Chọn gói Team';

  @override
  String get planSwitched => 'Đã chuyển sang gói Team';

  @override
  String get planPriceTbd => 'Giá chưa công bố';

  @override
  String get planLimitOffline =>
      'Ngoại tuyến — nội dung bạn tạo vẫn được giữ trên máy và đồng bộ khi có mạng';

  @override
  String get planYourData => 'Dữ liệu của bạn';

  @override
  String get planNoLoss => 'Không mất gì cả.';

  @override
  String get planStillThere => 'Mọi ghi chú, sự kiện, bình luận vẫn nguyên.';

  @override
  String get planStillWorks =>
      'Vẫn đọc, sửa, bình luận và xuất dữ liệu như bình thường.';

  @override
  String get planYouCan => 'Bạn có thể';

  @override
  String get planUpgradeTeam => 'Nâng cấp gói Team';

  @override
  String get planCleanup => 'Dọn bớt để có chỗ';

  @override
  String get planAskOwner => 'Hãy nhờ Chủ sở hữu hoặc Quản trị viên';

  @override
  String get planCopyMessage => 'Sao chép lời nhắn';

  @override
  String get planCopied => 'Đã sao chép lời nhắn';

  @override
  String get planOwnerMessage =>
      'Team mình đã chạm giới hạn gói. Nhờ Chủ sở hữu nâng cấp gói giúp mình nhé.';

  @override
  String get planLimitOwnerOnly =>
      'Chỉ Chủ sở hữu mới nâng cấp được. Bạn có thể dọn bớt hoặc nhờ Chủ sở hữu.';

  @override
  String get notifTitle => 'Thông báo';

  @override
  String get notifBack => 'Quay lại';

  @override
  String get notifMarkAll => 'Đánh dấu tất cả đã đọc';

  @override
  String get notifOffline =>
      'Đang xem thông báo đã tải. Thông báo mới sẽ đến khi có mạng.';

  @override
  String get notifPushOff =>
      'Thông báo đẩy đang tắt trên máy — bạn vẫn thấy chúng ở đây.';

  @override
  String get notifHowToEnable => 'Cách bật';

  @override
  String get notifErrorTitle => 'Chưa tải được thông báo';

  @override
  String get notifErrorText =>
      'Các thông báo đã tải vẫn xem được. Thử lại khi có mạng.';

  @override
  String get notifUnavailable => 'Hộp thông báo chưa khả dụng ở bản này.';

  @override
  String get notifRetry => 'Thử lại';

  @override
  String get notifEmptyTitle => 'Chưa có thông báo nào';

  @override
  String get notifEmptyText =>
      'Lời mời họp, đổi giờ, @nhắc đến và công việc được giao sẽ hiện ở đây.';

  @override
  String get notifHint =>
      'Vuốt sang phải để đánh dấu đã đọc, hoặc chạm chấm xanh.';

  @override
  String get notifFilterAll => 'Tất cả';

  @override
  String notifFilterUnread(int n) {
    return 'Chưa đọc · $n';
  }

  @override
  String get notifCaughtUpTitle => 'Bạn đã đọc hết';

  @override
  String get notifCaughtUpText => 'Thông báo mới sẽ hiện ở đây.';

  @override
  String get notifUnderstood => 'Đã hiểu';

  @override
  String get notifLoading => 'Đang tải thông báo';

  @override
  String get notifToday => 'Hôm nay';

  @override
  String get notifYesterday => 'Hôm qua';

  @override
  String get notifEarlier => 'Trước đó';

  @override
  String get notifNew => 'Mới';

  @override
  String get notifNoAccess => 'Không có quyền';

  @override
  String get shareShare => 'Chia sẻ';

  @override
  String get shareSheetTitle => 'Chia sẻ ghi chú';

  @override
  String get shareWhoCanOpen => 'Ai có thể mở';

  @override
  String get shareLink => 'Liên kết';

  @override
  String get sharePublicOn => 'Liên kết công khai đang bật';

  @override
  String get sharePublicOnText =>
      'Chỉ xem, không bình luận, không cần tài khoản. Tắt là ngừng dùng ngay.';

  @override
  String get sharePublicOption => 'Bất kỳ ai có liên kết';

  @override
  String get sharePublicOptionText => 'Chỉ xem, không cần tài khoản';

  @override
  String get shareAdminOnly => 'Quản trị viên trở lên';

  @override
  String get shareWarnTitle => 'Ai có liên kết đều xem được';

  @override
  String get shareWarnText =>
      'Kể cả người ngoài team và người không có tài khoản. Bạn tắt được bất cứ lúc nào, liên kết ngừng dùng ngay.';

  @override
  String get shareWarnYes => 'Bật liên kết công khai';

  @override
  String get shareCancel => 'Hủy';

  @override
  String get shareNoExtra => 'Liên kết không cấp thêm quyền';

  @override
  String get shareCapView => 'Xem';

  @override
  String get shareCapComment => 'Bình luận';

  @override
  String get shareCapEdit => 'Sửa';

  @override
  String get shareRoleViewer => 'Người xem';

  @override
  String get shareRoleCommenter => 'Bình luận';

  @override
  String get shareRoleEditor => 'Chỉnh sửa';

  @override
  String get shareAnatomy =>
      'Tên miền của app + mã ngẫu nhiên. Liên kết không chứa tiêu đề hay nội dung ghi chú.';

  @override
  String get shareCopy => 'Sao chép liên kết';

  @override
  String get shareCopied => 'Đã sao chép';

  @override
  String get shareCopiedToast => 'Đã sao chép liên kết';

  @override
  String get shareSend => 'Gửi…';

  @override
  String get shareNoLinkYet => 'Chưa có liên kết — cần mạng để tạo';

  @override
  String get shareUnavailableText =>
      'Chia sẻ bằng liên kết chưa khả dụng ở bản này.';

  @override
  String get shareOfflineNoLink =>
      'Ngoại tuyến — cần mạng để tạo liên kết cho ghi chú này.';

  @override
  String get shareOfflineHasLink =>
      'Ngoại tuyến — liên kết đã tạo sẵn vẫn chia sẻ được.';

  @override
  String get shareNeedNetPublic => 'Cần mạng để bật liên kết công khai';

  @override
  String get shareTrashTitle => 'Ghi chú đang trong thùng rác';

  @override
  String get shareTrashText => 'Khôi phục ghi chú trước khi chia sẻ.';

  @override
  String get shareNoAccessTitle => 'Bạn không có quyền xem ghi chú này';

  @override
  String get shareNoAccessText =>
      'Chỉ người xem được ghi chú mới chia sẻ được liên kết.';

  @override
  String get shareClose => 'Đóng';

  @override
  String get shareRetry => 'Thử lại';

  @override
  String get shareLoading => 'Đang tải trạng thái chia sẻ';

  @override
  String get shareMembersText => 'Mỗi người mở với đúng vai trò của mình';

  @override
  String get linkShareCopy => 'Sao chép';

  @override
  String get linkShareCopied => 'Đã sao chép liên kết';

  @override
  String get linkShareSend => 'Gửi…';

  @override
  String get linkShareSendLink => 'Gửi liên kết…';

  @override
  String get linkShareRetry => 'Thử lại';

  @override
  String get linkShareBack => 'Quay lại';

  @override
  String get linkShareUnavailable =>
      'Chia sẻ bằng liên kết chưa khả dụng ở bản này';

  @override
  String get linkShareNeedNet => 'Cần mạng để tạo liên kết';

  @override
  String get linkShareFailed =>
      'Không tạo được liên kết. Kiểm tra mạng rồi thử lại.';

  @override
  String get linkShareLink => 'Liên kết';

  @override
  String get linkSharePreviewTitle => 'Xem trước trong chat';

  @override
  String get linkSharePreviewShow => 'Xem thẻ';

  @override
  String get linkSharePreviewNote =>
      'Trong chat chỉ hiện thẻ chung, không lộ giờ hay địa điểm.';

  @override
  String get linkSharePreviewWhatShows => 'Cái gì hiện, cái gì không';

  @override
  String get linkSharePreviewExplain =>
      'Nhóm chat có thể có người ngoài team. Thẻ chỉ mang thông tin chung — như nhau cho ghi chú, sự kiện và lời mời.';

  @override
  String get linkShareShows => 'Hiện: tên app và tên miền';

  @override
  String get linkShareHides =>
      'Không hiện: tiêu đề, giờ, địa điểm, tên không gian, nội dung';

  @override
  String get linkShareZalo => 'Zalo';

  @override
  String get linkShareLine => 'LINE';

  @override
  String get linkShareEventTitle => 'Chia sẻ sự kiện';

  @override
  String get linkShareEventOpensThis => 'Liên kết mở đúng lần họp này';

  @override
  String get linkShareEventSeries =>
      'Chuỗi lặp hằng tuần — người nhận thấy đúng ngày được chia sẻ, không phải cả chuỗi.';

  @override
  String get linkShareRecipientSees => 'Người nhận sẽ thấy';

  @override
  String get linkShareOwnTimezone => 'Giờ theo múi giờ của từng người';

  @override
  String get linkShareNeedLogin =>
      'Cần đăng nhập và là thành viên. Từ sự kiện, họ vào được ghi chú sự kiện theo quyền của mình.';

  @override
  String get linkShareInviteTitle => 'Gửi liên kết mời';

  @override
  String get linkShareOnlyAdmin =>
      'Chỉ Chủ sở hữu và Quản trị viên mới gửi được liên kết mời';

  @override
  String get linkShareOnlyAdminHint =>
      'Bạn có thể nhờ họ mời đồng đội, hoặc xem ai đang ở trong không gian.';

  @override
  String get linkShareViewMembers => 'Xem thành viên';

  @override
  String get linkShareInviteHeadline => 'Mời đồng đội vào bằng một liên kết';

  @override
  String get linkShareRoleLabel => 'Vai trò khi vào';

  @override
  String get linkShareRoleNoAdmin =>
      'Quản trị viên chỉ cấp qua lời mời email hoặc đổi vai trò — không qua liên kết, vì liên kết có thể bị chuyển tiếp.';

  @override
  String get linkShareRoleNoAdminCode =>
      'Quản trị viên được cấp bằng cách đổi vai trò sau khi người đó đã tham gia, không qua mã mời.';

  @override
  String get linkShareMessageNoNameCode =>
      'Lời nhắn không nêu tên không gian, để người nhận nhầm cũng không biết.';

  @override
  String get linkShareTtlLabel => 'Hạn dùng';

  @override
  String get linkShareTtlDay => '24 giờ';

  @override
  String get linkShareTtlWeek => '7 ngày';

  @override
  String get linkShareTtlMonth => '30 ngày';

  @override
  String get linkShareMessageLabel => 'Lời nhắn gửi kèm';

  @override
  String get linkShareMessageHint => 'Ví dụ: Vào nhóm mình nhé';

  @override
  String get linkShareMessageNoName =>
      'Lời nhắn không nêu tên không gian — thẻ xem trước trong chat cũng không lộ.';

  @override
  String get linkShareMessageLeaks =>
      'Lời nhắn đang nêu tên không gian. Hãy bỏ tên đi.';

  @override
  String get linkShareForwardedHint =>
      'Nếu liên kết bị chuyển tiếp, hạn dùng và thu hồi giúp bạn kiểm soát.';

  @override
  String get linkShareManage => 'Quản lý và thu hồi liên kết';

  @override
  String get linkShareNoLinks => 'Chưa có liên kết nào';

  @override
  String get linkShareRevoke => 'Thu hồi';

  @override
  String get linkShareRevoked => 'Đã thu hồi';

  @override
  String get linkShareWhatNonUsersSee => 'Người chưa cài app sẽ thấy gì?';

  @override
  String get linkShareCreateLink => 'Tạo liên kết';

  @override
  String get linkShareShownOnce =>
      'Liên kết chỉ hiện một lần. Hãy sao chép hoặc gửi ngay.';

  @override
  String get inviteCodeTitle => 'Gửi mã mời';

  @override
  String get inviteCodeManage => 'Quản lý và thu hồi mã';

  @override
  String get linkShareForbidden => 'Bạn không có quyền thực hiện thao tác này';

  @override
  String get linkShareOpenTitle => 'Mở liên kết';

  @override
  String get linkShareOpenEvent => 'Mở sự kiện';

  @override
  String get linkShareViewInvite => 'Xem lời mời';

  @override
  String get linkShareExpiredTitle => 'Liên kết đã hết hạn';

  @override
  String get linkShareExpiredText => 'Nhờ người gửi cho bạn một liên kết mới.';

  @override
  String get linkShareRevokedTitle => 'Liên kết đã bị thu hồi';

  @override
  String get linkShareRevokedText =>
      'Người gửi đã thu hồi liên kết này. Nhờ họ gửi liên kết mới.';

  @override
  String get linkShareExhaustedTitle => 'Liên kết đã hết lượt dùng';

  @override
  String get linkShareExhaustedText =>
      'Liên kết này chỉ dùng được một số lần nhất định. Nhờ người gửi tạo liên kết mới.';

  @override
  String get linkShareNotFoundTitle => 'Không tìm thấy liên kết';

  @override
  String get linkShareNotFoundText =>
      'Liên kết có thể đã bị gõ sai. Kiểm tra lại với người gửi.';

  @override
  String get linkShareValidTitleEvent => 'Bạn được chia sẻ một sự kiện';

  @override
  String get linkShareValidTitleInvite => 'Bạn được mời vào một không gian';

  @override
  String get linkShareValidText =>
      'Đăng nhập bằng tài khoản của bạn để xem. Nội dung chỉ hiện khi bạn là thành viên.';

  @override
  String get linkShareLoading => 'Đang mở liên kết';

  @override
  String get planLimitTitleMembers => 'Đã đạt giới hạn thành viên';

  @override
  String get planLimitTitleWorkspaces => 'Đã đạt giới hạn không gian';

  @override
  String get planLimitTitleStorage => 'Đã đạt giới hạn dung lượng';

  @override
  String planOverflow(int n) {
    return '$n mục bạn tạo khi ngoại tuyến vượt giới hạn lúc đồng bộ. Chúng không mất: app giữ lại cho bạn. Dọn bớt hoặc nâng cấp rồi đồng bộ lại.';
  }

  @override
  String planHistoryYears(int n) {
    return 'giữ $n năm gần nhất';
  }

  @override
  String planHistoryDays(int n) {
    return 'giữ $n ngày gần nhất';
  }

  @override
  String shareMembers(String ws) {
    return 'Thành viên của $ws';
  }

  @override
  String shareRoleHelp(String ws) {
    return 'Mỗi người mở với đúng vai trò của mình trong $ws. Thử xem từng vai trò thấy gì:';
  }

  @override
  String get planInviteMore => 'Mời thêm';

  @override
  String get planLimitPageTitle => 'Chạm giới hạn gói';

  @override
  String get inboxLockedNoteTitle => 'Ghi chú này đang khóa';

  @override
  String get inboxLockedNoteBody =>
      'Nội dung được ẩn khỏi thông báo để bảo vệ ghi chú. Mở khóa ghi chú để xem.';

  @override
  String get inboxNoAccessTitle => 'Bạn không còn quyền xem mục này';

  @override
  String get inboxNoAccessBody =>
      'Nội dung đã được ẩn để bảo vệ không gian làm việc. Liên hệ quản trị viên nếu bạn cần xem lại.';

  @override
  String get reminderLockedTitle => 'Nhắc việc trong ghi chú đã khóa';

  @override
  String get reminderLeadStart => 'Khi bắt đầu';

  @override
  String reminderLeadMinutes(int n) {
    return '$n phút';
  }

  @override
  String reminderLeadHours(int n) {
    return '$n giờ';
  }

  @override
  String reminderLeadDays(int n) {
    return '$n ngày';
  }

  @override
  String reminderLeadWeeks(int n) {
    return '$n tuần';
  }

  @override
  String get roleNameOwner => 'Chủ sở hữu';

  @override
  String get roleNameAdmin => 'Quản trị viên';

  @override
  String get roleNameEditor => 'Người chỉnh sửa';

  @override
  String get roleNameCommenter => 'Người bình luận';

  @override
  String get roleNameViewer => 'Người xem';

  @override
  String get settingsOfflineBanner =>
      'Ngoại tuyến — cài đặt trên máy vẫn dùng được, mục cần mạng sẽ báo rõ';

  @override
  String get settingsClearSearch => 'Xóa tìm kiếm';

  @override
  String get settingsSignedOutTitle => 'Bạn chưa đăng nhập';

  @override
  String get settingsSignedOutText =>
      'Chỉ có Ngôn ngữ, Giao diện, Chính sách và Hỗ trợ. Đăng nhập để dùng đủ cài đặt.';

  @override
  String get settingsSignIn => 'Đăng nhập';

  @override
  String get settingsQuick => 'Cài đặt nhanh';

  @override
  String get settingsQuickLargeText => 'Chữ lớn';

  @override
  String get settingsQuickDark => 'Tối';

  @override
  String get settingsQuickPlan => 'Gói';

  @override
  String get settingsQuickExport => 'Xuất dữ liệu';

  @override
  String get settingsAllSettings => 'Mọi cài đặt';

  @override
  String get settingsSyncTitle => 'Đồng bộ';

  @override
  String get settingsSyncOffline => 'Ngoại tuyến';

  @override
  String settingsSyncOfflinePending(int n) {
    return 'Ngoại tuyến · $n chờ';
  }

  @override
  String get settingsProfileWorkspace => 'Không gian làm việc';

  @override
  String get settingsProfilePlan => 'Gói';

  @override
  String get settingsProfileSwitch => 'Chuyển không gian';

  @override
  String get settingsYourAccount => 'Tài khoản của bạn';

  @override
  String get settingsSignOut => 'Đăng xuất';

  @override
  String get settingsDeleteAccount => 'Xóa tài khoản';

  @override
  String get settingsNoResultTitle => 'Không thấy cài đặt phù hợp';

  @override
  String get settingsNoResultText =>
      'Thử từ khác, ví dụ “ngôn ngữ”, “gói”, “tối”.';

  @override
  String get settingsOpenHelp => 'Mở Trợ giúp';

  @override
  String get settingsThemeSystem => 'Theo hệ thống';

  @override
  String get settingsThemeLight => 'Sáng';

  @override
  String get settingsThemeDark => 'Tối';

  @override
  String get settingsVersion => '1.0.0';

  @override
  String get settingsA11yHead => 'Trợ năng';

  @override
  String get settingsA11yMotion => 'Giảm chuyển động';

  @override
  String get settingsA11yMotionHint =>
      'Tắt hoạt ảnh chuyển màn hình và hiệu ứng. Cộng với cài đặt của máy.';

  @override
  String get settingsA11yContrast => 'Tăng độ tương phản';

  @override
  String get settingsA11yContrastHint =>
      'Chữ phụ và đường viền rõ hơn. Cộng với cài đặt của máy.';

  @override
  String get settingsA11yBold => 'Chữ đậm';

  @override
  String get settingsA11yBoldHint =>
      'Làm đậm chữ cho dễ đọc. Cộng với cài đặt của máy.';

  @override
  String get settingsTextTitle => 'Cỡ chữ và trợ năng';

  @override
  String get settingsTextLead =>
      'Kéo để xem trước, nhả tay để áp dụng cho cả app. Cài đặt này nằm trên máy, dùng được cả khi ngoại tuyến.';

  @override
  String get settingsTextLabel => 'Cỡ chữ';

  @override
  String get settingsTextUseSystem => 'Theo hệ thống';

  @override
  String get settingsTextDefault => 'Chuẩn';

  @override
  String get settingsTextMax => 'Tối đa 200%';

  @override
  String get settingsTextSliderLabel => 'Cỡ chữ, phần trăm';

  @override
  String get settingsTextPreviewTitle => 'Xem trước một ghi chú';

  @override
  String get settingsTextTierSmall =>
      'Nhỏ hơn chuẩn — chữ gọn hơn, hiện được nhiều nội dung hơn.';

  @override
  String get settingsTextTierNormal => 'Gần cỡ chuẩn của app.';

  @override
  String get settingsTextTierLarge =>
      'Lớn — dễ đọc hơn, một số dòng sẽ xuống dòng.';

  @override
  String get settingsTextTierHuge =>
      'Rất lớn — nhiều màn sẽ xuống dòng và cuộn dài hơn.';

  @override
  String get settingsTextOffline =>
      'Ngoại tuyến — mọi cài đặt ở đây là cục bộ, vẫn dùng được';

  @override
  String get settingsTextPreviewNoteTitle => 'Họp kế hoạch quý 4';

  @override
  String get settingsTextPreviewBody =>
      'Mục tiêu: ra bản beta trước 15/12. 田中さん：オフラインでも使えることが最重要。';

  @override
  String get settingsTextPreviewTask => 'Chốt phạm vi bản beta cùng Linh';

  @override
  String get settingsTextPreviewTagA => 'kế-hoạch';

  @override
  String get settingsTextPreviewTagB => '設計';

  @override
  String get settingsTextPreviewSave => 'Lưu nháp';

  @override
  String get settingsTextPreviewShare => 'Chia sẻ';

  @override
  String get settingsUsageTitle => 'Quyền riêng tư';

  @override
  String get settingsUsageShare => 'Chia sẻ dữ liệu sử dụng ẩn danh';

  @override
  String get settingsUsageShareOn =>
      'Đang bật: chỉ gửi màn hình bạn mở, nút bạn chạm, mẫu máy và mã ẩn danh.';

  @override
  String get settingsUsageShareOff => 'Đang tắt: app không gửi gì cả.';

  @override
  String get settingsUsageCrash => 'Báo lỗi khi app gặp sự cố';

  @override
  String get settingsUsageCrashSub =>
      'Không chứa nội dung ghi chú. Cần bật chia sẻ dữ liệu.';

  @override
  String get settingsUsageHistory => 'Lịch sử lựa chọn';

  @override
  String get settingsUsageHistoryEmpty => 'Bạn chưa chọn lần nào.';

  @override
  String get settingsUsageMore => 'Tìm hiểu thêm';

  @override
  String get settingsUsagePolicy => 'Chính sách quyền riêng tư';

  @override
  String get settingsUsageFoot =>
      'Lựa chọn này áp dụng cho thiết bị, không cần đăng nhập. Ngoại tuyến vẫn đổi được và có hiệu lực ngay.';

  @override
  String settingsAboutName(String app) {
    return '$app';
  }

  @override
  String get settingsAboutVersion => 'Phiên bản';

  @override
  String get settingsWhatsNewTitle => 'Có gì mới';

  @override
  String get settingsWhatsNewCurrent => 'Bạn đang dùng';

  @override
  String get settingsNotifTitle => 'Thông báo';

  @override
  String get settingsNotifEvents => 'Sự kiện';

  @override
  String get settingsNotifCollab => 'Cộng tác';

  @override
  String get settingsNotifQuiet => 'Giờ yên lặng';

  @override
  String get settingsNotifInvited => 'Được mời vào sự kiện';

  @override
  String get settingsNotifInvitedSub =>
      'Tên sự kiện, giờ theo múi giờ của bạn, người mời';

  @override
  String get settingsNotifChanged => 'Sự kiện đổi giờ hoặc bị hủy';

  @override
  String get settingsNotifChangedSub => 'Giờ cũ → giờ mới, hoặc báo hủy';

  @override
  String get settingsNotifReminder => 'Lời nhắc trước sự kiện';

  @override
  String get settingsNotifReminderSub =>
      'Nhắc theo mốc bạn chọn, cả khi ngoại tuyến';

  @override
  String get settingsNotifMention => 'Được @nhắc đến';

  @override
  String get settingsNotifMentionSub => 'Mở thẳng đúng bình luận';

  @override
  String get settingsNotifTask => 'Được giao công việc';

  @override
  String get settingsNotifTaskSub => 'Người giao, nội dung và hạn';

  @override
  String get settingsNotifReply => 'Trả lời bình luận của bạn';

  @override
  String get settingsNotifReplySub => 'Gộp lại để không bị làm phiền';

  @override
  String get settingsNotifQuietTitle => 'Không âm thanh, không rung';

  @override
  String get settingsNotifQuietSub => 'Thông báo vẫn vào danh sách';

  @override
  String get settingsNotifQuietFrom => 'Từ';

  @override
  String get settingsNotifQuietTo => 'Đến';

  @override
  String get settingsNotifFoot =>
      'Lựa chọn lưu trên máy này. Khi nối tài khoản, cài đặt sẽ áp dụng cho mọi thiết bị của bạn.';

  @override
  String get settingsNotifPermOn => 'Đang bật trên máy này';

  @override
  String get settingsNotifPermOnSub => 'Bạn quản lý từng loại bên dưới.';

  @override
  String get settingsNotifPermOff => 'Thông báo đang tắt trên máy này';

  @override
  String get settingsNotifPermOffSub =>
      'App chưa đẩy được thông báo lên màn hình. Bạn vẫn thấy chúng trong danh sách.';

  @override
  String get settingsNotifPermUnknown => 'Chưa cấp quyền thông báo';

  @override
  String get settingsNotifPermHow => 'Xem cách bật lại';

  @override
  String get settingsNotifPermEnable => 'Bật thông báo';

  @override
  String get settingsNotifPermGuide => 'Hướng dẫn 3 bước';

  @override
  String get settingsNotifPermUnavailable =>
      'Thông báo hệ điều hành chưa khả dụng ở bản này. Lời nhắc vẫn được ghi trong app.';

  @override
  String get settingsSyncLead =>
      'Quyết định khi nào app gửi và nhận thay đổi. Dù chọn gì, thay đổi của bạn luôn được giữ trên máy cho tới khi gửi được: không bao giờ mất.';

  @override
  String get settingsSyncWhen => 'Khi nào đồng bộ';

  @override
  String get settingsSyncWifiOnly => 'Chỉ đồng bộ qua Wi-Fi';

  @override
  String get settingsSyncWifiOnlySub =>
      'Trên mạng di động, giữ lại mọi thay đổi và chờ Wi-Fi.';

  @override
  String get settingsSyncLowData => 'Tiết kiệm dữ liệu di động';

  @override
  String get settingsSyncLowDataSub =>
      'Gửi chữ ngay; ảnh và tệp lớn chờ Wi-Fi.';

  @override
  String get settingsSyncPause => 'Tạm dừng 1 giờ';

  @override
  String get settingsSyncPauseHint =>
      'Cần yên tĩnh một lúc, ví dụ đang họp qua điện thoại? Thay đổi vẫn được giữ.';

  @override
  String get settingsSyncPausedTitle => 'Đang tạm dừng đồng bộ';

  @override
  String get settingsSyncPausedSub =>
      'Thay đổi vẫn được giữ trên máy và sẽ gửi khi tiếp tục.';

  @override
  String get settingsSyncResume => 'Tiếp tục ngay';

  @override
  String get settingsSyncRules => 'Quy tắc đang áp dụng';

  @override
  String get settingsSyncNetWifi => 'Wi-Fi';

  @override
  String get settingsSyncNetCellular => 'Mạng di động';

  @override
  String get settingsSyncNetNone => 'Không có mạng';

  @override
  String get settingsSyncRuleWifi => 'Gửi và nhận mọi thứ ngay.';

  @override
  String get settingsSyncRuleCellularNormal =>
      'Gửi và nhận bình thường (tốn dữ liệu di động).';

  @override
  String get settingsSyncRuleCellularLow =>
      'Tiết kiệm dữ liệu: gửi chữ ngay; ảnh và tệp lớn chờ Wi-Fi.';

  @override
  String get settingsSyncRuleCellularWifiOnly =>
      'Chỉ Wi-Fi đang bật: giữ lại mọi thay đổi, chờ Wi-Fi.';

  @override
  String get settingsSyncRuleNone => 'Giữ lại trên máy, tự gửi khi có mạng.';

  @override
  String get settingsSyncRelated => 'Liên quan';

  @override
  String get settingsSyncCenter => 'Trung tâm đồng bộ';

  @override
  String get settingsCalTitle => 'Cài đặt lịch';

  @override
  String get settingsCalNewEvents => 'Sự kiện mới';

  @override
  String get settingsCalDuration => 'Thời lượng mặc định';

  @override
  String get settingsCalDurationHint =>
      'Dùng khi tạo nhanh một sự kiện mà bạn chưa chọn giờ kết thúc.';

  @override
  String get settingsCalWork => 'Giờ làm việc';

  @override
  String get settingsCalWorkHint => 'Lịch Ngày và Tuần tô nền khung giờ này.';

  @override
  String get settingsCalWorkFrom => 'Từ';

  @override
  String get settingsCalWorkTo => 'Đến';

  @override
  String get settingsCalWorkStartEarlier => 'Bắt đầu sớm hơn 30 phút';

  @override
  String get settingsCalWorkStartLater => 'Bắt đầu muộn hơn 30 phút';

  @override
  String get settingsCalWorkEndEarlier => 'Kết thúc sớm hơn 30 phút';

  @override
  String get settingsCalWorkEndLater => 'Kết thúc muộn hơn 30 phút';

  @override
  String get settingsCalDisplay => 'Hiển thị';

  @override
  String get settingsCalWeekNum => 'Hiện số tuần';

  @override
  String get settingsCalWeekNumHint =>
      'Thêm cột số tuần (theo ISO) bên trái lịch tháng.';

  @override
  String get settingsStorageTitle => 'Dung lượng trên máy';

  @override
  String get settingsStorageTotal => 'Cơ sở dữ liệu trên máy này';

  @override
  String get settingsStorageKinds => 'Loại dữ liệu';

  @override
  String get settingsStorageNotes => 'Ghi chú';

  @override
  String get settingsStorageTrashed => 'Ghi chú trong thùng rác';

  @override
  String get settingsStorageEvents => 'Sự kiện';

  @override
  String get settingsStorageTasks => 'Việc';

  @override
  String get settingsStoragePending => 'Thay đổi chưa đồng bộ';

  @override
  String get settingsStorageNoCache =>
      'Ảnh, tệp đính kèm và bộ nhớ đệm chưa có ở bản này nên chưa có gì để xóa.';

  @override
  String get settingsStorageError => 'Chưa đọc được dung lượng. Thử lại sau.';

  @override
  String get settingsStorageRetry => 'Thử lại';

  @override
  String get settingsAccountTitle => 'Tài khoản và đăng nhập';

  @override
  String get settingsAccountSignedOut => 'Bạn chưa đăng nhập.';

  @override
  String get settingsAccountViaGoogle => 'Đăng nhập bằng Google';

  @override
  String get settingsAccountViaApple => 'Đăng nhập bằng Apple';

  @override
  String get settingsAccountLocal => 'Tài khoản trên máy này';

  @override
  String get settingsAccountNoPassword =>
      'Tài khoản đăng nhập qua Google hoặc Apple nên không có mật khẩu riêng để đổi.';

  @override
  String get settingsRegionTitle => 'Ngôn ngữ và khu vực';

  @override
  String get settingsRegionLanguage => 'Ngôn ngữ giao diện';

  @override
  String get settingsRegionFirstDay => 'Tuần bắt đầu từ';

  @override
  String get settingsRegionAuto => 'Theo ngôn ngữ';

  @override
  String get settingsRegionMonday => 'Thứ Hai';

  @override
  String get settingsRegionSunday => 'Chủ Nhật';

  @override
  String get settingsRegionSaturday => 'Thứ Bảy';

  @override
  String get settingsRegionTimeFormat => 'Định dạng giờ';

  @override
  String get settingsRegionTime24 => '24 giờ';

  @override
  String get settingsRegionTime12 => '12 giờ';

  @override
  String get settingsRegionExample => 'Ví dụ:';

  @override
  String get settingsRegionNote =>
      'Áp dụng cho mọi màn lịch (tháng, tuần, ngày). Sự kiện vẫn lưu theo múi giờ gốc; đổi cài đặt này không đổi giờ của sự kiện nào.';

  @override
  String get settingsLockTitle => 'Khóa ứng dụng';

  @override
  String get settingsLockSwitch => 'Khóa ứng dụng';

  @override
  String get settingsLockSwitchSub =>
      'Hỏi Face ID, vân tay hoặc mật mã máy khi mở app.';

  @override
  String get settingsLockWhen => 'Khóa lại sau';

  @override
  String get settingsLockAuthFailed =>
      'Xác thực chưa thành công. Khóa ứng dụng chưa được đổi.';

  @override
  String get settingsLockUnavailable =>
      'Khóa ứng dụng chưa khả dụng trên bản này.';

  @override
  String get settingsLockLimitsTitle => 'Hãy biết giới hạn';

  @override
  String get settingsAppearanceTitle => 'Giao diện';

  @override
  String get settingsAppearanceLead =>
      'Chạm một thẻ để đổi ngay. Lựa chọn được giữ khi mở lại app.';

  @override
  String get settingsAppearanceOffline =>
      'Ngoại tuyến — đổi giao diện vẫn áp dụng ngay';

  @override
  String get settingsStatusTitle => 'Thông tin không chỉ dựa vào màu';

  @override
  String get settingsStatusSynced => 'Đã đồng bộ';

  @override
  String get settingsStatusOffline => 'Ngoại tuyến';

  @override
  String get settingsStatusError => 'Lỗi đồng bộ';

  @override
  String get settingsStatusSyncing => 'Đang đồng bộ';

  @override
  String get settingsStatusNote =>
      'Cả giao diện sáng và tối đều đạt độ tương phản chữ ≥ 4,5:1; trạng thái luôn có biểu tượng và chữ đi kèm.';

  @override
  String get settingsSystemLanguage => 'Theo ngôn ngữ của máy';

  @override
  String get settingsReachTitle => 'Vùng với tới của ngón cái';

  @override
  String get settingsReachHandHead => '1 · Bạn cầm máy bằng tay nào?';

  @override
  String get settingsReachHandLead =>
      'Cầm máy như lúc bạn dùng bình thường, chỉ dùng ngón cái. Đổi tay sẽ đo lại từ đầu.';

  @override
  String get settingsReachRight => 'Tay phải';

  @override
  String get settingsReachLeft => 'Tay trái';

  @override
  String get settingsReachTapHead => '2 · Chạm các điểm xa nhất';

  @override
  String get settingsReachCanvasLabel =>
      'Khung điện thoại vẽ đúng tỉ lệ để chạm các điểm xa nhất';

  @override
  String get settingsReachUndo => 'Bỏ chạm cuối';

  @override
  String get settingsReachRedo => 'Làm lại';

  @override
  String get settingsReachSave => 'Xong, lưu kết quả';

  @override
  String get settingsReachSample => 'Không muốn đo? Dùng cỡ tay trung bình';

  @override
  String get settingsReachPrivacy =>
      'Kết quả đo chỉ lưu trên máy này, không gửi đi và không đồng bộ sang máy khác.';

  @override
  String get settingsReachHintTitle => 'Chạm ít nhất 3 điểm để xem kết quả';

  @override
  String get settingsReachHintText =>
      'Chạm ở các hướng khác nhau: sát mép, giữa, và xa lên trên.';

  @override
  String get settingsReachResultHead => '3 · Kết quả';

  @override
  String get settingsReachSavedHint =>
      'Đang dùng kết quả đã lưu. Chạm lại để đo mới.';

  @override
  String get settingsReachZoneHead => 'Điều khiển chính của app';

  @override
  String get settingsReachToolbar => 'Thanh công cụ';

  @override
  String get settingsReachFab => 'Nút +';

  @override
  String get settingsReachNav => 'Thanh điều hướng';

  @override
  String get settingsReachStudio => 'Tinh chỉnh trong Studio';

  @override
  String get settingsReachReset => 'Dùng mặc định (xóa kết quả đo)';

  @override
  String get editSimImeTitle => 'Thử gõ tiếng Việt và tiếng Nhật';

  @override
  String get editSimImeOffline => 'Ngoại tuyến — gõ vẫn đúng như khi có mạng';

  @override
  String get editSimImeLead =>
      'Bật Telex/VNI hoặc 日本語 trên bàn phím máy, chạm vào ô và gõ như bình thường. Chữ đang soạn có gạch chân; nhật ký bên dưới ghi lại từng thay đổi của bộ gõ.';

  @override
  String get editSimImeFieldLabel => 'Ô thử gõ';

  @override
  String get editSimImeHint => 'Gõ thử ở đây';

  @override
  String get editSimImeViewerOnly =>
      'Bạn chỉ có quyền xem nên ô này không mở bàn phím, giống như trong ghi chú.';

  @override
  String get editSimImeInsert => 'Linh gõ chen vào trước';

  @override
  String get editSimImeInsertText => 'Linh: ';

  @override
  String get editSimImeClear => 'Xóa nhật ký';

  @override
  String get editSimImeLogHead => 'Nhật ký bộ gõ';

  @override
  String get editSimImeLogEmpty => 'Chưa có sự kiện nào. Gõ thử để xem.';

  @override
  String get editSimImeDone => 'Soạn xong, chữ đã chốt';

  @override
  String get editSimImeDeferred =>
      'Hoãn sửa của Linh vì đụng vào vùng đang soạn';

  @override
  String get editSimImeApplied =>
      'Linh chèn chữ phía trước, vùng đang soạn giữ nguyên';

  @override
  String get editSimImeNote =>
      'Khi đồng đội sửa ngay trước hoặc sau đoạn bạn đang soạn, đoạn gạch chân vẫn nguyên vị trí và không bị cắt hay chèn lẫn. Khi đang soạn, app không tự định dạng, không lưu tự động và không tách bước hoàn tác.';

  @override
  String get editSimMergeTitle => 'Thử sửa ngoại tuyến rồi gộp';

  @override
  String get editSimMergeOffline =>
      'Ngoại tuyến — thay đổi lưu trên máy, gộp khi có mạng';

  @override
  String get editSimMergeLead =>
      'Chọn một tình huống: bạn và Linh cùng sửa ghi chú khi mất mạng, rồi có mạng lại và app gộp theo từng khối, không mất chữ của bên nào.';

  @override
  String get editSimMergeBaseHead => 'Bản gốc lúc mất mạng';

  @override
  String get editSimMergeScenarioDiff => 'Sửa hai khối khác nhau';

  @override
  String get editSimMergeScenarioSame => 'Sửa cùng một khối';

  @override
  String get editSimMergeMineHead => 'Máy của bạn';

  @override
  String get editSimMergeTheirsHead => 'Máy của Linh';

  @override
  String get editSimMergeQueue => 'Hàng đợi: 1 thay đổi chờ gộp';

  @override
  String get editSimMergeOnline => 'Có mạng — gộp';

  @override
  String get editSimMergeConflictHead => 'Cả hai sửa cùng một chỗ';

  @override
  String get editSimMergeConflictText =>
      'Chọn giữ bản nào cho khối này; chọn \"Giữ cả hai\" thì không mất chữ nào.';

  @override
  String get editSimMergeKeepMine => 'Giữ của tôi';

  @override
  String get editSimMergeKeepTheirs => 'Giữ của Linh';

  @override
  String get editSimMergeKeepBoth => 'Giữ cả hai';

  @override
  String get editSimMergeApply => 'Hoàn tất gộp';

  @override
  String get editSimMergedHead => 'Bản đã gộp — không mất chữ nào';

  @override
  String get editSimMergeAgain => 'Thử lại từ đầu';

  @override
  String get editSimMergeIdle => 'Chọn một tình huống ở trên để bắt đầu.';

  @override
  String get editSimBlockMine => 'Của bạn';

  @override
  String get editSimBlockTheirs => 'Của Linh';

  @override
  String settingsTextSourceSystem(int p) {
    return 'Đang theo cỡ chữ của máy ($p%).';
  }

  @override
  String settingsTextSourceCustom(int p) {
    return 'Cỡ riêng, thay cỡ chữ của máy (máy đang đặt $p%).';
  }

  @override
  String get settingsUsageOn => 'bật';

  @override
  String get settingsUsageOff => 'tắt';

  @override
  String settingsUsageHistoryLine(String when, String share, String crash) {
    return '$when · chia sẻ $share · báo lỗi $crash';
  }

  @override
  String settingsCalMinutes(int m) {
    return '$m phút';
  }

  @override
  String settingsCalHours(int h) {
    return '$h giờ';
  }

  @override
  String settingsCalHoursMinutes(int h, int m) {
    return '$h giờ $m phút';
  }

  @override
  String get settingsLockLimit1 =>
      'Chỉ che app trên máy này, không mã hóa dữ liệu.';

  @override
  String get settingsLockLimit2 =>
      'Không thay cho khóa màn hình của điện thoại — hãy giữ cả hai.';

  @override
  String get settingsLockLimit3 =>
      'Mỗi máy có lựa chọn riêng; máy khác của bạn không bị ảnh hưởng.';

  @override
  String get settingsLockLimit4 => 'Vào màn hình đa nhiệm, nội dung được che.';

  @override
  String settingsReachReach(int dp, String cm) {
    return 'Tầm với của bạn: khoảng $dp dp (≈ $cm cm)';
  }

  @override
  String get settingsReachZoneGreen => 'xanh (dễ)';

  @override
  String get settingsReachZoneYellow => 'vàng (hơi vươn)';

  @override
  String get settingsReachZoneRed => 'đỏ (khó)';

  @override
  String editSimImeComposing(int a, int b) {
    return 'Đang soạn [$a–$b]';
  }

  @override
  String get editSimMergedAutoNone => 'Không cần gộp tự động.';

  @override
  String editSimMergedAuto(int n) {
    return 'Đã tự gộp $n khối chỉ một bên sửa.';
  }

  @override
  String settingsAboutReport(
    String name,
    String label,
    String build,
    String platform,
  ) {
    return '$name $label\nBản dựng: $build\nNền tảng: $platform';
  }

  @override
  String get settingsMoreOfflineTitle => 'Dùng khi không có mạng';

  @override
  String get settingsMoreOfflineLead =>
      'Khi đồng bộ, app tải về máy toàn bộ ghi chú, sự kiện và việc của mọi không gian bạn tham gia. Phần đã tải đọc và sửa được khi không có mạng; có mạng lại thì thay đổi tự gửi đi.';

  @override
  String get settingsMoreOfflineWait =>
      'Ngoại tuyến — việc tải xuống sẽ chờ đến khi có mạng.';

  @override
  String get settingsMoreOfflineStorage => 'Xem dữ liệu đã tải';

  @override
  String get settingsMoreOfflineStorageSub =>
      'Dung lượng và số bản ghi trên máy';

  @override
  String get settingsMoreLayoutTitle => 'Bố cục và xoay màn hình';

  @override
  String get settingsMoreLayoutLead =>
      'App tự đổi bố cục theo bề rộng cửa sổ (đơn vị dp), không theo loại máy.';

  @override
  String get settingsMoreLayoutNow => 'Cửa sổ thật của bạn lúc này';

  @override
  String get settingsMoreLayoutSizesHead => 'Ba cỡ bố cục';

  @override
  String get settingsMoreRotateHead => 'Xoay màn hình không mất việc đang làm';

  @override
  String get settingsMoreDemoField => 'Gõ thử rồi xoay máy';

  @override
  String get settingsMoreDemoDialog => 'Mở hộp thoại';

  @override
  String get settingsMoreDemoDialogTitle => 'Hộp thoại thử';

  @override
  String get settingsMoreDemoDialogText =>
      'Hộp thoại này vẫn ở đây sau khi bạn xoay màn hình.';

  @override
  String get settingsMoreClose => 'Đóng';

  @override
  String get settingsMoreNavHead => 'Thanh điều hướng';

  @override
  String get settingsMoreNavLead =>
      'Chọn 3 hay 4 mục ở thanh dưới (thanh bên trên máy bảng).';

  @override
  String get settingsMoreNavHint =>
      '4 mục thêm Thông báo cạnh Ghi chú, Lịch, Cài đặt.';

  @override
  String get settingsMoreScopesTitle => 'Phạm vi cài đặt';

  @override
  String get settingsMoreScopesLead =>
      'Mỗi cài đặt chỉ có hiệu lực ở một phạm vi: Tài khoản, Máy này hoặc Không gian làm việc.';

  @override
  String get settingsMoreScopesOffline =>
      'Ngoại tuyến — cài đặt Máy này đổi được; cài đặt Tài khoản và Không gian sẽ đồng bộ khi có mạng.';

  @override
  String get settingsMoreChangedHead => 'Mọi cài đặt đã đổi khác mặc định';

  @override
  String get settingsMoreChangedNone => 'Chưa có gì đổi khác mặc định';

  @override
  String get settingsMoreChangedNoneSub =>
      'Mặc định đã được chọn để hợp với đa số người dùng.';

  @override
  String get settingsMoreResetDevice => 'Đặt lại cài đặt Máy này';

  @override
  String get settingsMorePrecedence =>
      'Khi quy tắc của không gian và cài đặt của bạn xung đột (ví dụ ghi chú hằng ngày), quy tắc của không gian được ưu tiên và có chú thích.';

  @override
  String settingsMoreMonths(int n) {
    return '$n tháng';
  }

  @override
  String get settingsMoreRangeCompact => 'dưới 600dp';

  @override
  String get settingsMoreRangeMedium => '600–839dp';

  @override
  String get settingsMoreRangeExpanded => '≥ 840dp';

  @override
  String get settingsMoreRotatePoint1 =>
      'Hộp thoại đang mở vẫn ở đó sau khi xoay.';

  @override
  String get settingsMoreRotatePoint2 =>
      'Vị trí con trỏ và chữ đang gõ được giữ nguyên.';

  @override
  String get settingsMoreRotatePoint3 =>
      'Chữ đang soạn bằng bộ gõ tiếng Việt/Nhật không mất, không lặp.';

  @override
  String get settingsMoreRotatePoint4 =>
      'Vị trí cuộn được giữ nguyên. Máy khóa xoay thì app theo hệ điều hành.';

  @override
  String settingsMoreNavChoice(int n) {
    return '$n mục';
  }

  @override
  String get settingsMoreScopeAccount => 'Tài khoản của bạn';

  @override
  String get settingsMoreScopeDevice => 'Máy này';

  @override
  String get settingsMoreScopeWorkspaceOpen => 'Không gian đang mở';

  @override
  String settingsMoreScopeWorkspaceNamed(String name) {
    return 'Không gian: $name';
  }

  @override
  String get settingsMoreScopeSubAccount => 'Theo bạn trên mọi máy';

  @override
  String get settingsMoreScopeSubDevice => 'Chỉ trên máy đang cầm';

  @override
  String get settingsMoreScopeSubWorkspace =>
      'Cho mọi thành viên của không gian này';

  @override
  String get settingsMoreLabelLanguage => 'Ngôn ngữ';

  @override
  String get settingsMoreLabelDarkTheme => 'Giao diện tối';

  @override
  String get settingsMoreLabelTrashDays => 'Giữ thùng rác (ngày)';

  @override
  String get settingsMoreLabelNavItems => 'Số mục thanh điều hướng';

  @override
  String get settingsMoreLabelOfflineMonths => 'Tháng lịch giữ sẵn';

  @override
  String get settingsMoreLabelOfflineWorkspaces => 'Không gian giữ sẵn';

  @override
  String get settingsMoreOn => 'Bật';

  @override
  String get settingsMoreOff => 'Tắt';

  @override
  String get settingsCatGroupAccountTitle => 'Tài khoản';

  @override
  String get settingsCatGroupAccountDesc => 'Hồ sơ, đăng nhập, bảo mật';

  @override
  String get settingsCatItemProfileTitle => 'Hồ sơ';

  @override
  String get settingsCatItemProfileDesc => 'Tên, ảnh đại diện, ngôn ngữ';

  @override
  String get settingsCatItemAccountTitle => 'Tài khoản và đăng nhập';

  @override
  String get settingsCatItemAccountDesc =>
      'Đăng nhập đã liên kết, bảo mật tài khoản';

  @override
  String get settingsCatItemApplockTitle => 'Khóa ứng dụng';

  @override
  String get settingsCatItemApplockDesc => 'Hỏi xác thực khi mở app';

  @override
  String get settingsCatItemDevicesTitle => 'Thiết bị đã đăng nhập';

  @override
  String get settingsCatItemDevicesDesc => 'Đăng xuất từ xa, máy lạ';

  @override
  String get settingsCatItemSecurityTitle => 'Bảo mật';

  @override
  String get settingsCatItemSecurityDesc => 'Khóa ứng dụng, đăng nhập máy mới';

  @override
  String get settingsCatGroupWsTitle => 'Không gian làm việc';

  @override
  String get settingsCatGroupWsDesc =>
      'Quản trị, thành viên, vai trò, xuất dữ liệu';

  @override
  String get settingsCatItemWsSettingsTitle => 'Cài đặt của không gian';

  @override
  String get settingsCatItemWsSettingsDesc => 'Tên, màu, chuyển quyền';

  @override
  String get settingsCatItemMembersTitle => 'Thành viên';

  @override
  String get settingsCatItemImportTitle => 'Nhập ghi chú';

  @override
  String get settingsCatItemImportDesc => 'Từ tệp Markdown hoặc JSON đã xuất';

  @override
  String get importTitle => 'Nhập ghi chú';

  @override
  String get importLead =>
      'Chọn gói zip xuất từ ứng dụng, một tệp Markdown (.md) hoặc tệp du-lieu.json. Ghi chú nhập vào là ghi chú mới, không ghi đè ghi chú đang có.';

  @override
  String get importPick => 'Chọn tệp';

  @override
  String get importViewOnly =>
      'Bạn chỉ có quyền xem nên không nhập được ghi chú.';

  @override
  String importCount(int count) {
    return '$count ghi chú sẽ được nhập';
  }

  @override
  String importMore(int count) {
    return '… và $count ghi chú nữa';
  }

  @override
  String get importSkipHead => 'KHÔNG ĐƯỢC NHẬP';

  @override
  String importSkipTrashed(int count) {
    return '$count ghi chú trong thùng rác';
  }

  @override
  String importSkipLocked(int count) {
    return '$count ghi chú đã khóa (tệp không chứa nội dung)';
  }

  @override
  String importSkipTooLarge(int count) {
    return '$count ghi chú quá lớn (hơn 900 KB)';
  }

  @override
  String importSkipBlocks(int count) {
    return '$count khối nội dung không đọc được';
  }

  @override
  String importSkipImages(int count) {
    return '$count hình ảnh';
  }

  @override
  String importAlso(int events, int tasks, int templates) {
    return '$events sự kiện, $tasks việc, $templates mẫu sẽ được nhập';
  }

  @override
  String get importConfirmItems => 'Nhập';

  @override
  String get importErrTooManyItems =>
      'Tệp có quá nhiều sự kiện, việc hoặc mẫu nên chưa nhập được.';

  @override
  String importNewFolders(int count) {
    return '$count thư mục mới sẽ được tạo';
  }

  @override
  String get importCancel => 'Hủy';

  @override
  String importConfirm(int count) {
    return 'Nhập $count ghi chú';
  }

  @override
  String importSkipItems(int count) {
    return '$count sự kiện, việc hoặc mẫu không dùng được';
  }

  @override
  String importDoneItems(int notes, int events, int tasks, int templates) {
    return 'Đã nhập $notes ghi chú, $events sự kiện, $tasks việc, $templates mẫu';
  }

  @override
  String importDone(int count) {
    return 'Đã nhập $count ghi chú';
  }

  @override
  String get importUndo => 'Hoàn tác';

  @override
  String get importUndoneAll =>
      'Đã hoàn tác lượt nhập: mọi thứ vừa nhập đã xóa. Tệp gốc của bạn vẫn còn.';

  @override
  String importUndoneTrash(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Đã hoàn tác lượt nhập: $count ghi chú vào thùng rác, phần còn lại đã xóa.',
    );
    return '$_temp0';
  }

  @override
  String get importErrTooLarge =>
      'Tệp quá lớn nên không nhập được (tối đa 50 MB, gói zip tối đa 100 MB sau khi giải nén).';

  @override
  String importErrTooMany(int max) {
    return 'Tệp có hơn $max ghi chú nên chưa nhập được. Hãy tách thành nhiều tệp.';
  }

  @override
  String get importErrType =>
      'Chỉ nhập được tệp .zip, .md, .markdown hoặc .json.';

  @override
  String get importErrBroken =>
      'Không đọc được tệp này (bị hỏng hoặc không phải tệp do ứng dụng xuất). Chưa có gì được tạo.';

  @override
  String get importErrEncrypted =>
      'Gói zip có mật khẩu nên không đọc được. Chưa có gì được tạo.';

  @override
  String get importErrEmpty => 'Tệp không có ghi chú nào để nhập.';

  @override
  String get importErrFailed =>
      'Chưa nhập được. Chưa có gì được tạo; hãy thử lại.';

  @override
  String get settingsCatItemExportTitle => 'Xuất dữ liệu';

  @override
  String get settingsCatItemExportDesc => 'Chỉ Chủ sở hữu';

  @override
  String get settingsCatItemWsLeaveTitle => 'Rời không gian';

  @override
  String get settingsCatItemWsDeleteTitle => 'Xóa không gian';

  @override
  String get settingsCatGroupNotifTitle => 'Thông báo';

  @override
  String get settingsCatGroupNotifDesc => 'Theo từng loại, lời nhắc';

  @override
  String get settingsCatItemNotifTitle => 'Thông báo';

  @override
  String get settingsCatItemNotifDesc => 'Theo từng loại, lời nhắc';

  @override
  String get settingsCatGroupLookTitle => 'Giao diện và ngôn ngữ';

  @override
  String get settingsCatGroupLookDesc =>
      'Ngôn ngữ, sáng/tối, cỡ chữ, định dạng ngày giờ';

  @override
  String get settingsCatItemLangTitle => 'Ngôn ngữ';

  @override
  String get settingsCatItemThemeTitle => 'Giao diện';

  @override
  String get settingsCatItemTextTitle => 'Cỡ chữ và trợ năng';

  @override
  String get settingsCatItemNotesTitle => 'Ghi chú';

  @override
  String get settingsCatItemNotesDesc =>
      'Cỡ chữ soạn thảo, checklist, chính tả';

  @override
  String get settingsCatItemGesturesTitle => 'Cử chỉ và phản hồi';

  @override
  String get settingsCatItemGesturesDesc => 'Vuốt, nhấn giữ, rung, âm thanh';

  @override
  String get settingsCatItemShortcutsTitle => 'Phím tắt iPad';

  @override
  String get settingsCatItemShortcutsDesc => 'Dành cho bàn phím rời';

  @override
  String get settingsCatItemStudioTitle => 'Studio giao diện';

  @override
  String get settingsCatItemStudioDesc => 'Màu nhấn, mật độ, bo góc, vùng chạm';

  @override
  String get settingsCatItemReachTitle => 'Vùng với tới của ngón cái';

  @override
  String get settingsCatItemReachDesc => 'Đo bàn tay để đặt nút trong tầm với';

  @override
  String get settingsCatItemQuickTitle => 'Cài đặt nhanh';

  @override
  String get settingsCatItemQuickDesc => 'Bật/tắt nhanh các mục hay dùng';

  @override
  String get settingsCatItemSetupTitle => 'Tùy chỉnh lần đầu';

  @override
  String get settingsCatItemSetupDesc => 'Ngôn ngữ, giao diện, cỡ chữ';

  @override
  String get settingsCatItemRegionTitle => 'Ngôn ngữ và khu vực';

  @override
  String get settingsCatItemLayoutTitle => 'Bố cục và xoay màn hình';

  @override
  String get settingsCatItemLayoutDesc =>
      'Cỡ cửa sổ, thanh điều hướng 3 hay 4 mục';

  @override
  String get settingsCatItemScopesTitle => 'Phạm vi cài đặt';

  @override
  String get settingsCatItemScopesDesc => 'Tài khoản, Máy này hay Không gian';

  @override
  String get settingsCatGroupCalendarTitle => 'Lịch';

  @override
  String get settingsCatGroupCalendarDesc => 'Kiểu xem, thời lượng, lời nhắc';

  @override
  String get settingsCatItemCalTitle => 'Cài đặt lịch';

  @override
  String get settingsCatItemCalDesc =>
      'Kiểu xem, thời lượng, lời nhắc, giờ làm việc';

  @override
  String get settingsCatItemGcalTitle => 'Lịch Google';

  @override
  String get settingsCatItemGcalDesc => 'Chỉ mình bạn thấy';

  @override
  String get settingsCatGroupDataTitle => 'Dữ liệu và ngoại tuyến';

  @override
  String get settingsCatGroupDataDesc =>
      'Dung lượng, dùng ngoại tuyến, chỉ Wi-Fi, trạng thái đồng bộ';

  @override
  String get settingsCatItemStorageTitle => 'Dung lượng trên máy';

  @override
  String get settingsCatItemStorageDesc => 'Dữ liệu đã lưu trên máy';

  @override
  String get settingsCatItemOfflineTitle => 'Dùng khi không có mạng';

  @override
  String get settingsCatItemOfflineDesc => 'Dữ liệu nào có sẵn trên máy';

  @override
  String get settingsCatItemSyncTitle => 'Đồng bộ và tiết kiệm dữ liệu';

  @override
  String get settingsCatItemSyncDesc => 'Chỉ Wi-Fi, tiết kiệm dữ liệu di động';

  @override
  String get settingsCatItemOfflineActionsTitle => 'Cần mạng hay không?';

  @override
  String get settingsCatItemOfflineActionsDesc =>
      'Thao tác nào làm được khi ngoại tuyến';

  @override
  String get settingsCatItemLogTitle => 'Nhật ký cài đặt';

  @override
  String get settingsCatItemLogDesc => 'Đã đổi gì, lúc nào, hoàn tác';

  @override
  String get settingsCatItemSyncStatusTitle => 'Trạng thái đồng bộ';

  @override
  String get settingsCatItemSyncStatusDesc => 'Hàng đợi, xung đột';

  @override
  String get settingsCatGroupPlanTitle => 'Gói';

  @override
  String get settingsCatGroupPlanDesc =>
      'Gói hiện tại, giới hạn, nâng cấp, khôi phục';

  @override
  String get settingsCatItemPlanTitle => 'Gói';

  @override
  String get settingsCatItemPlanDesc => 'Miễn phí';

  @override
  String get settingsCatGroupPrivacyTitle => 'Quyền riêng tư';

  @override
  String get settingsCatGroupPrivacyDesc =>
      'Đồng ý đo lường, chính sách, xem lại giới thiệu';

  @override
  String get settingsCatItemPrivacyTitle => 'Quyền riêng tư';

  @override
  String get settingsCatItemPrivacyDesc =>
      'Chia sẻ dữ liệu sử dụng, báo lỗi, chính sách';

  @override
  String get settingsCatItemUsageTitle => 'Chia sẻ dữ liệu sử dụng';

  @override
  String get settingsCatItemLegalTitle => 'Chính sách và điều khoản';

  @override
  String get settingsCatGroupHelpTitle => 'Hỗ trợ';

  @override
  String get settingsCatGroupHelpDesc =>
      'Trợ giúp, phiên bản app, điều khoản, có gì mới';

  @override
  String get settingsCatItemHelpTitle => 'Trợ giúp';

  @override
  String get settingsCatItemHelpDesc => 'Câu hỏi thường gặp';

  @override
  String get settingsCatItemImeLabTitle => 'Thử gõ tiếng Việt và tiếng Nhật';

  @override
  String get settingsCatItemImeLabDesc => 'Kiểm tra bộ gõ khi soạn ghi chú';

  @override
  String get settingsCatItemMergeLabTitle => 'Thử sửa ngoại tuyến rồi gộp';

  @override
  String get settingsCatItemMergeLabDesc =>
      'Hai người sửa khi mất mạng, gộp khi có mạng';

  @override
  String get settingsCatItemDayDoneTitle => 'Thử hoàn thành công việc';

  @override
  String get settingsCatItemDayDoneDesc =>
      'Tick ở lịch và ghi chú, nơi kia theo ngay';

  @override
  String get settingsCatItemAboutTitle => 'Về ứng dụng và phiên bản';

  @override
  String get settingsCatItemWhatsnewTitle => 'Có gì mới';

  @override
  String get settingsCatItemWhatsnewDesc => 'Ghi chú phát hành';

  @override
  String get settingsCatItemReportTitle => 'Báo cáo nội dung lạm dụng';

  @override
  String get settingsMoreValueSystem => 'Theo máy';

  @override
  String get settingsM2LogTitle => 'Nhật ký cài đặt';

  @override
  String get settingsM2LogOffline =>
      'Ngoại tuyến — hoàn tác cài đặt Máy này dùng được; thay đổi Tài khoản và Không gian sẽ đồng bộ khi có mạng';

  @override
  String get settingsM2LogEmptyTitle => 'Chưa có thay đổi nào';

  @override
  String get settingsM2LogEmptyText =>
      'Khi bạn đổi một cài đặt, nó hiện ở đây: đã đổi gì, lúc nào, từ giá trị nào — và bạn hoàn tác được.';

  @override
  String get settingsM2LogLead =>
      'Mọi thay đổi cài đặt của bạn, mới nhất ở trên. Chạm một dòng để quay về mốc đó.';

  @override
  String get settingsM2LogPrivacy =>
      'Nhật ký chỉ lưu tên cài đặt, giờ và giá trị cũ/mới của cài đặt an toàn — không có nội dung ghi chú.';

  @override
  String get settingsM2LogHidden => 'Giá trị không được ghi';

  @override
  String get settingsM2LogRevert => 'Quay về mốc này';

  @override
  String get settingsM2LogRevertNo =>
      'Dòng này không lưu giá trị nên không hoàn tác được';

  @override
  String get settingsM2LogRevertNet => 'Cần có mạng để hoàn tác cài đặt này';

  @override
  String get settingsM2LogClose => 'Đóng';

  @override
  String get settingsM2LogReset => 'Đặt lại về mặc định';

  @override
  String get settingsM2LogResetSub =>
      'Xác nhận hai bước, hoàn tác được ngay sau đó. Dữ liệu của bạn không bị đụng tới.';

  @override
  String get settingsM2LogResetNot => 'KHÔNG bị đặt lại';

  @override
  String get settingsM2LogResetContinue => 'Tiếp tục';

  @override
  String get settingsM2LogResetStep2 =>
      'Bước cuối. Sau khi đặt lại, bạn vẫn hoàn tác được ngay bằng nút ở dưới.';

  @override
  String get settingsM2LogResetNow => 'Đặt lại ngay';

  @override
  String get settingsM2Cancel => 'Hủy';

  @override
  String get settingsM2LogResetDone => 'Đã đặt lại mọi cài đặt về mặc định';

  @override
  String get settingsM2Undo => 'Hoàn tác';

  @override
  String get settingsM2QuickTitle => 'Cài đặt nhanh';

  @override
  String get settingsM2QuickLead =>
      'Chạm để bật/tắt · nhấn giữ một ô để mở trang chi tiết. Chấm màu = khác mặc định. Chỉ áp dụng cho máy này.';

  @override
  String get settingsM2QuickProposal =>
      'Đề xuất CS-14 — chờ chủ dự án duyệt ở G1 (GQ-33)';

  @override
  String get settingsM2QuickReset => 'Đặt lại về mặc định';

  @override
  String get settingsM2QuickTheme => 'Giao diện tối';

  @override
  String get settingsM2QuickLowData => 'Tiết kiệm dữ liệu';

  @override
  String get settingsM2QuickBigText => 'Chữ lớn';

  @override
  String get settingsM2QuickHaptics => 'Rung phản hồi';

  @override
  String get settingsM2On => 'Bật';

  @override
  String get settingsM2Off => 'Tắt';

  @override
  String get settingsM2QuickBigTextOn => 'Bật · 130%';

  @override
  String get settingsM2QuickBigTextOff => 'Theo hệ thống';

  @override
  String get settingsM2QuickDetail => 'Mở trang chi tiết';

  @override
  String get settingsM2QuickChanged => 'khác mặc định';

  @override
  String get settingsM2SetupTitle => 'Tùy chỉnh lần đầu';

  @override
  String get setupOfferTitle => 'Tùy chỉnh nhanh cho bạn';

  @override
  String get setupOfferText =>
      'Chọn ngôn ngữ, giao diện và cỡ chữ trong ba bước ngắn. Bạn có thể đổi lại bất cứ lúc nào trong Cài đặt.';

  @override
  String get setupOfferStart => 'Thiết lập ngay';

  @override
  String get setupOfferLater => 'Để sau';

  @override
  String get settingsM2SetupProposal =>
      'Đề xuất CS-14 — chờ chủ dự án duyệt ở G1 (GQ-33)';

  @override
  String get settingsM2SetupSkipAll => 'Bỏ qua tất cả';

  @override
  String get settingsM2SetupSkipStep => 'Bỏ qua bước này';

  @override
  String get settingsM2SetupBack => 'Quay lại';

  @override
  String get settingsM2SetupNext => 'Tiếp tục';

  @override
  String get settingsM2SetupFinish => 'Xem tóm tắt';

  @override
  String get settingsM2SetupDone => 'Xong';

  @override
  String get settingsM2SetupRestart => 'Làm lại từ đầu';

  @override
  String get settingsM2SetupSummaryTitle => 'Mọi thứ đã sẵn sàng';

  @override
  String get settingsM2SetupSummaryText =>
      'Bạn đổi lại được bất cứ lúc nào trong Cài đặt.';

  @override
  String get settingsM2ThemeSystem => 'Theo hệ thống';

  @override
  String get settingsM2ThemeLight => 'Sáng';

  @override
  String get settingsM2ThemeDark => 'Tối';

  @override
  String get settingsM2TextSystem => 'Theo hệ thống';

  @override
  String get settingsM2StudioTitle => 'Studio giao diện';

  @override
  String get settingsM2StudioOffline =>
      'Ngoại tuyến — màu nhấn sẽ đồng bộ sang máy khác khi có mạng; phần còn lại chỉ ở máy này nên vẫn đổi được';

  @override
  String get settingsM2StudioPreview => 'Xem trước sống';

  @override
  String get settingsM2StudioPreviewTitle => 'Họp kế hoạch quý 4';

  @override
  String get settingsM2StudioPreviewText =>
      'Mục tiêu: ra bản beta trước 15/12.';

  @override
  String get settingsM2StudioPresets => 'Bộ chủ đề đặt sẵn';

  @override
  String get settingsM2StudioPresetsHint =>
      'Một chạm đổi cả bộ: màu nhấn, mật độ, bo góc. Chưa ưng thì Hoàn tác.';

  @override
  String get settingsM2StudioAccent => 'Màu nhấn';

  @override
  String get settingsM2StudioAccentDefault => 'Mặc định';

  @override
  String get settingsM2StudioAccentNote =>
      'Chỉ chọn trong bảng màu của app, không nhập màu tùy ý.';

  @override
  String get settingsM2StudioDensity => 'Mật độ';

  @override
  String get settingsM2StudioRadius => 'Độ bo góc';

  @override
  String get settingsM2StudioTouch => 'Vùng chạm tối thiểu';

  @override
  String get settingsM2StudioHand => 'Cầm một tay';

  @override
  String get settingsM2StudioLeftHand => 'Tay thuận — nút + nằm cùng bên';

  @override
  String get settingsM2StudioLeftHandHint => 'Bật nếu bạn thuận tay trái.';

  @override
  String get settingsM2StudioScope =>
      'Màu nhấn theo tài khoản; các mục còn lại chỉ ở máy này. Mọi thay đổi có trong Nhật ký cài đặt.';

  @override
  String get settingsM2StudioApplyNote =>
      'Hiện chỉ xem trước; áp dụng cho cả app ở bước sau.';

  @override
  String get settingsM2StudioReset => 'Đặt lại Studio';

  @override
  String get settingsSecDevicesTitle => 'Thiết bị đã đăng nhập';

  @override
  String get settingsSecDevicesLead =>
      'Những máy đang đăng nhập tài khoản của bạn. Không nhận ra máy nào? Đăng xuất nó ngay — thông báo của tài khoản sẽ ngừng gửi tới máy đó.';

  @override
  String get settingsSecDevicesOffline =>
      'Ngoại tuyến — đang xem danh sách đã lưu. Đăng xuất máy khác cần mạng.';

  @override
  String get settingsSecDevicesUnavailable =>
      'Danh sách thiết bị chưa khả dụng ở bản này.';

  @override
  String get settingsSecDevicesFailed =>
      'Chưa tải được danh sách thiết bị. Thử lại sau.';

  @override
  String get settingsSecDevicesRetry => 'Thử lại';

  @override
  String get settingsSecThisDevice => 'Máy này';

  @override
  String get settingsSecOtherDevices => 'Máy khác';

  @override
  String get settingsSecCurrentBadge => 'Đang dùng';

  @override
  String get settingsSecNoOthers => 'Không có máy nào khác đang đăng nhập.';

  @override
  String get settingsSecNoOthersSub =>
      'Tài khoản của bạn chỉ đang dùng trên máy này.';

  @override
  String get settingsSecSignOut => 'Đăng xuất';

  @override
  String get settingsSecSignOutAll => 'Đăng xuất tất cả máy khác';

  @override
  String get settingsSecConfirmNo => 'Hủy';

  @override
  String get settingsSecConfirmYes => 'Đăng xuất';

  @override
  String get settingsSecConfirmOneText =>
      'Máy đó sẽ ngừng nhận thông báo và không mở được ghi chú, lịch của bạn. Dữ liệu vẫn an toàn trên máy chủ. Đăng nhập lại trên máy đó là dùng được.';

  @override
  String get settingsSecConfirmAllTitle => 'Đăng xuất tất cả máy khác?';

  @override
  String get settingsSecConfirmAllText =>
      'Mọi máy khác sẽ bị đăng xuất. Thay đổi chưa đồng bộ trên các máy đó có thể không gửi được.';

  @override
  String get settingsSecSignedOutOne => 'Đã đăng xuất máy đó.';

  @override
  String get settingsSecSignedOutAll => 'Đã đăng xuất các máy khác.';

  @override
  String get settingsSecNeedsNetwork => 'Cần có mạng để đăng xuất máy khác.';

  @override
  String get settingsSecSignOutFailed => 'Chưa đăng xuất được. Thử lại nhé.';

  @override
  String get settingsSecWhyHead => 'Điều gì xảy ra khi đăng xuất từ xa';

  @override
  String get settingsSecPlaceNote =>
      'Địa điểm chỉ là ước tính từ địa chỉ mạng, không phải vị trí chính xác.';

  @override
  String get settingsSecSecurityTitle => 'Bảo mật';

  @override
  String get settingsSecHeroOnTitle => 'Ứng dụng đang được khóa';

  @override
  String get settingsSecHeroOnText =>
      'Ai cầm máy mở khóa của bạn cũng phải xác thực mới đọc được ghi chú.';

  @override
  String get settingsSecHeroOffTitle => 'Ứng dụng chưa có khóa';

  @override
  String get settingsSecHeroOffText =>
      'Ai cầm máy đang mở khóa của bạn đều mở được app và đọc ghi chú.';

  @override
  String get settingsSecLockUnavailable =>
      'Khóa ứng dụng chưa khả dụng ở bản này.';

  @override
  String get settingsSecLockHead => 'Khóa ứng dụng';

  @override
  String get settingsSecLockRow => 'Khóa ứng dụng';

  @override
  String get settingsSecLockRowOn => 'Đang bật';

  @override
  String get settingsSecLockRowOff => 'Đang tắt';

  @override
  String get settingsSecLockWhen => 'Khóa lại sau';

  @override
  String get settingsSecLimits =>
      'Khóa chỉ che app trên máy này. Nó không mã hóa dữ liệu và không thay khóa màn hình của điện thoại.';

  @override
  String get settingsSecAccountHead => 'Tài khoản';

  @override
  String get settingsSecNewDeviceTitle => 'Đăng nhập trên máy mới';

  @override
  String get settingsSecNewDeviceBadge => 'Luôn bật';

  @override
  String get settingsSecNewDeviceText =>
      'Máy chưa từng đăng nhập phải xác minh qua Google hoặc Apple. Bạn sẽ thấy nó trong danh sách thiết bị và có thể đăng xuất từ xa.';

  @override
  String get settingsSecNewDeviceTextNoList =>
      'Máy chưa từng đăng nhập phải xác minh qua Google hoặc Apple.';

  @override
  String get settingsSecNewDeviceFixed =>
      'Không tắt được — đây là nền tảng của bảo mật tài khoản.';

  @override
  String get settingsSecDevicesRow => 'Thiết bị đã đăng nhập';

  @override
  String get settingsSecDevicesRowSub => 'Xem và đăng xuất máy lạ';

  @override
  String get settingsSecReportTitle => 'Báo cáo nội dung lạm dụng';

  @override
  String get settingsSecReportOffline =>
      'Ngoại tuyến — cần có mạng để gửi báo cáo.';

  @override
  String get settingsSecReportUnavailable => 'Báo cáo chưa khả dụng ở bản này.';

  @override
  String get settingsSecReportError =>
      'Chưa gửi được báo cáo. Nội dung bạn nhập vẫn còn, thử lại nhé.';

  @override
  String get settingsSecReportLead =>
      'Cho hỗ trợ biết nội dung hoặc người dùng nào đang gây hại. Chỉ mã nội dung và mã không gian được đính kèm — không kèm tiêu đề hay nội dung.';

  @override
  String get settingsSecKindNote => 'Ghi chú';

  @override
  String get settingsSecKindComment => 'Bình luận';

  @override
  String get settingsSecKindMember => 'Thành viên';

  @override
  String get settingsSecCodeLabel => 'Mã nội dung';

  @override
  String get settingsSecCodeHint => 'Dán mã nội dung cần báo cáo';

  @override
  String get settingsSecContextHead => 'Nội dung được báo cáo';

  @override
  String get settingsSecReasonHead => 'Lý do';

  @override
  String get settingsSecNoteLabel =>
      'Ghi chú thêm (không bắt buộc, bắt buộc với \"Lý do khác\")';

  @override
  String get settingsSecNoteHint => 'Điều gì đang xảy ra?';

  @override
  String get settingsSecAnonymous => 'Người bị báo cáo không biết ai đã gửi.';

  @override
  String get settingsSecSend => 'Gửi tới hỗ trợ';

  @override
  String get settingsSecSending => 'Đang gửi tới hỗ trợ…';

  @override
  String get settingsSecDoneTitle => 'Đã gửi tới hỗ trợ';

  @override
  String get settingsSecDoneText =>
      'Chúng tôi đã nhận báo cáo của bạn. Hỗ trợ sẽ xem xét và xử lý; bạn không cần làm gì thêm.';

  @override
  String get settingsSecDoneCode => 'Mã báo cáo';

  @override
  String get settingsSecAnother => 'Gửi báo cáo khác';

  @override
  String get settingsM2LogResetKeep1 =>
      'Ghi chú, sự kiện, bình luận và tệp đính kèm của bạn';

  @override
  String get settingsM2LogResetKeep2 =>
      'Tài khoản đăng nhập, hồ sơ và các máy đã đăng nhập';

  @override
  String get settingsM2LogResetKeep3 => 'Thành viên, vai trò và gói đăng ký';

  @override
  String get settingsM2LogResetKeep4 =>
      'Quyền thông báo và cài đặt của hệ điều hành';

  @override
  String get settingsM2LogScopeDevice => 'Máy này';

  @override
  String get settingsM2LogScopeAccount => 'Tài khoản';

  @override
  String get settingsM2LogScopeWorkspace => 'Không gian';

  @override
  String get settingsM2StepLanguage => 'Chọn ngôn ngữ';

  @override
  String get settingsM2StepTheme => 'Chọn giao diện';

  @override
  String get settingsM2StepTextSize => 'Chọn cỡ chữ';

  @override
  String settingsM2SetupStepOf(int i, int n) {
    return 'Bước $i/$n';
  }

  @override
  String get settingsM2PresetFocus => 'Tập trung';

  @override
  String get settingsM2PresetAiry => 'Thoáng';

  @override
  String get settingsM2PresetDefault => 'Mặc định';

  @override
  String settingsM2AccentName(int n) {
    return 'Màu $n';
  }

  @override
  String get settingsM2DensityCompact => 'Gọn';

  @override
  String get settingsM2DensityComfortable => 'Vừa';

  @override
  String get settingsM2DensitySpacious => 'Thoáng';

  @override
  String get settingsM2CornersSharp => 'Vuông';

  @override
  String get settingsM2CornersSoft => 'Mềm';

  @override
  String get settingsM2CornersRound => 'Tròn';

  @override
  String settingsSecSignOutLabel(String name) {
    return 'Đăng xuất $name';
  }

  @override
  String get settingsSecLastActiveNow => 'Vừa dùng';

  @override
  String settingsSecLastActiveMinutes(int n) {
    return 'Dùng $n phút trước';
  }

  @override
  String settingsSecLastActiveHours(int n) {
    return 'Dùng $n giờ trước';
  }

  @override
  String settingsSecLastActiveDays(int n) {
    return 'Dùng $n ngày trước';
  }

  @override
  String get settingsSecPlatformApple => 'iPhone/iPad';

  @override
  String get settingsSecPlatformAndroid => 'Android';

  @override
  String get settingsSecPlatformWeb => 'Trình duyệt';

  @override
  String settingsSecConfirmOneTitle(String name) {
    return 'Đăng xuất $name?';
  }

  @override
  String get settingsSecWhy1 =>
      'Máy đó ngừng nhận thông báo của tài khoản bạn.';

  @override
  String get settingsSecWhy2 =>
      'Ghi chú và lịch của bạn không còn mở được trên máy đó. Dữ liệu vẫn an toàn trên máy chủ.';

  @override
  String get settingsSecWhy3 =>
      'Thay đổi chưa đồng bộ trên máy đó có thể không gửi được.';

  @override
  String get settingsSecWhy4 =>
      'Đăng xuất nhầm cũng không sao: đăng nhập lại trên máy đó là được.';

  @override
  String get settingsSecReason1Title => 'Spam hoặc quảng cáo';

  @override
  String get settingsSecReason1Desc => 'Liên kết lừa đảo, tin rác lặp lại';

  @override
  String get settingsSecReason2Title => 'Quấy rối hoặc lăng mạ';

  @override
  String get settingsSecReason2Desc => 'Đe dọa, xúc phạm một người hoặc nhóm';

  @override
  String get settingsSecReason3Title => 'Nội dung không phù hợp';

  @override
  String get settingsSecReason3Desc => 'Bạo lực, khiêu dâm, nội dung gây hại';

  @override
  String get settingsSecReason4Title => 'Lộ thông tin cá nhân';

  @override
  String get settingsSecReason4Desc =>
      'Số điện thoại, địa chỉ, giấy tờ của người khác';

  @override
  String get settingsSecReason5Title => 'Lý do khác';

  @override
  String get settingsSecReason5Desc => 'Mô tả ngắn ở ô ghi chú bên dưới';

  @override
  String get settingsPrefsReset => 'Đặt lại nhóm này';

  @override
  String get settingsPrefsNotesTitle => 'Ghi chú';

  @override
  String get settingsPrefsNotesLead =>
      'Cách trình soạn thảo hoạt động. Lưu theo tài khoản, đổi ngoại tuyến vẫn được.';

  @override
  String get settingsPrefsNotesTryHead => 'Thử ngay';

  @override
  String get settingsPrefsNotesTryHint => 'Gõ [] hoặc [x] ở đầu dòng để thử';

  @override
  String get settingsPrefsNotesTryFallback =>
      '[] Gửi báo giá\n[x] Đặt phòng họp\nGhi chú thường';

  @override
  String get settingsPrefsNotesSizeHead => 'Cỡ chữ trong trình soạn thảo';

  @override
  String get settingsPrefsNotesSizeNote =>
      'Chỉ đổi chữ trong ghi chú. Cỡ chữ cả app chỉnh ở Cỡ chữ và trợ năng.';

  @override
  String get settingsPrefsNotesLineHead => 'Giãn dòng';

  @override
  String get settingsPrefsNotesAutoChecklist => 'Gõ [] tự thành checklist';

  @override
  String get settingsPrefsNotesAutoChecklistHint =>
      'Dòng bắt đầu bằng [] hoặc [x] thành việc cần làm.';

  @override
  String get settingsPrefsNotesSpell => 'Kiểm tra chính tả';

  @override
  String get settingsPrefsNotesSpellHint => 'Gạch chân từ sai khi bạn gõ.';

  @override
  String get settingsPrefsNotesOpenLast => 'Mở lại ghi chú đang sửa dở';

  @override
  String get settingsPrefsNotesOpenLastHint =>
      'Khi vào app, quay lại đúng ghi chú bạn đang sửa.';

  @override
  String get settingsPrefsNotesFolderHead => 'Thư mục mặc định cho ghi chú mới';

  @override
  String get settingsPrefsNotesFolderNone => 'Không có';

  @override
  String get settingsPrefsGestTitle => 'Cử chỉ và phản hồi';

  @override
  String get settingsPrefsGestLead =>
      'Cử chỉ là tùy chọn trợ giúp, không phải cách duy nhất: mọi việc vẫn làm được bằng menu. Chỉ lưu trên máy này.';

  @override
  String get settingsPrefsGestViewerNote =>
      'Bạn đang là Người xem hoặc Người bình luận: cử chỉ Xóa và Chuyển thư mục bị khóa vì đây là ghi chú chung. Ghim vẫn dùng được và chỉ lưu riêng cho bạn.';

  @override
  String get settingsPrefsGestSwipeLeft => 'Vuốt trái trên ghi chú';

  @override
  String get settingsPrefsGestSwipeRight => 'Vuốt phải trên ghi chú';

  @override
  String get settingsPrefsGestLong => 'Nhấn giữ một ghi chú';

  @override
  String get settingsPrefsGestFab => 'Nút + chạm một lần';

  @override
  String get settingsPrefsGestUndo => 'Xóa luôn có Hoàn tác — không tắt được.';

  @override
  String get settingsPrefsGestFeedbackHead => 'Rung và âm thanh';

  @override
  String get settingsPrefsGestHaptics => 'Rung phản hồi';

  @override
  String get settingsPrefsGestHapticsHint =>
      'Rung nhẹ khi vuốt chạm ngưỡng, khi xong việc và khi xóa.';

  @override
  String get settingsPrefsGestHapticsTry => 'Thử rung';

  @override
  String get settingsPrefsGestSounds => 'Âm thanh thao tác';

  @override
  String get settingsPrefsGestSoundsHint =>
      'Tiếng “tích” rất nhỏ khi vuốt, xong và xóa. Tôn trọng chế độ im lặng của máy.';

  @override
  String get settingsPrefsGestLocked => 'Bị khóa theo vai trò';

  @override
  String get settingsPrefsGestReset => 'Đặt lại cử chỉ về mặc định';

  @override
  String get settingsPrefsKeysTitle => 'Phím tắt iPad';

  @override
  String get settingsPrefsKeysLead =>
      'Dành cho iPad có bàn phím rời. Giữ phím ⌘ trong app để hệ điều hành hiện danh sách này bằng ngôn ngữ đang chọn.';

  @override
  String get settingsPrefsKeysTryHead => 'Thử phím tắt';

  @override
  String get settingsPrefsKeysTryHint =>
      'Nhấn tổ hợp phím trên bàn phím (⌘ hoặc Ctrl), hoặc chạm bàn phím ảo bên dưới.';

  @override
  String get settingsPrefsKeysNeedMeta => 'Cần giữ ⌘ cùng phím này';

  @override
  String get settingsPrefsKeysNone => 'Chưa có phím tắt này';

  @override
  String get settingsPrefsKeysNoPerm =>
      'Không có gì chạy: bạn chỉ có quyền xem hoặc bình luận';

  @override
  String get settingsPrefsKeysOffline =>
      'Ngoại tuyến — phím tắt vẫn chạy với mọi thao tác hỗ trợ ngoại tuyến';

  @override
  String get settingsPrefsExportTitle => 'Xuất dữ liệu';

  @override
  String get settingsPrefsExportNoPermTitle =>
      'Chỉ Chủ sở hữu mới xuất được dữ liệu';

  @override
  String get settingsPrefsExportBack => 'Quay lại Cài đặt';

  @override
  String get settingsPrefsExportIncludeHead => 'Bao gồm';

  @override
  String get settingsPrefsExportNotes => 'Ghi chú';

  @override
  String get settingsPrefsExportEvents => 'Sự kiện';

  @override
  String get settingsPrefsExportAttach =>
      'Bình luận và tệp đính kèm chưa đưa vào bản xuất này';

  @override
  String get settingsPrefsExportFormatHead => 'Định dạng';

  @override
  String get settingsPrefsExportReadable => 'Dễ đọc (khuyên dùng)';

  @override
  String get settingsPrefsExportReadableHint =>
      'Ghi chú dạng Markdown, lịch dạng .ics — mở được bằng mọi app.';

  @override
  String get settingsPrefsExportJson => 'Dữ liệu thô (JSON)';

  @override
  String get settingsPrefsExportJsonHint =>
      'Dành cho người muốn chuyển sang dịch vụ khác.';

  @override
  String get settingsPrefsExportBoth => 'Cả hai';

  @override
  String get settingsPrefsExportBothHint => 'Tệp lớn hơn.';

  @override
  String get settingsPrefsExportLocked =>
      'Ghi chú đang khóa và ẩn xem trước sẽ không được đưa nội dung vào tệp.';

  @override
  String get settingsPrefsExportLog =>
      'Bạn chỉ nhận dữ liệu của không gian bạn làm chủ.';

  @override
  String get settingsPrefsExportCreate => 'Tạo tệp xuất';

  @override
  String get settingsPrefsExportOffline =>
      'Ngoại tuyến — cần có mạng để tạo tệp xuất';

  @override
  String get settingsPrefsExportRunning => 'Đang tạo tệp…';

  @override
  String get settingsPrefsExportDoneTitle => 'Tệp xuất đã sẵn sàng';

  @override
  String get settingsPrefsExportShare => 'Lưu hoặc chia sẻ';

  @override
  String get settingsPrefsExportAgain => 'Xuất lại';

  @override
  String get settingsPrefsExportKeep =>
      'Tệp chỉ nằm trên máy bạn. Hãy cất ở nơi an toàn: trong đó có nội dung của cả team.';

  @override
  String get settingsPrefsExportError =>
      'Tạo tệp bị gián đoạn. Chưa có dữ liệu nào bị đổi, hãy thử lại.';

  @override
  String get settingsPrefsExportRetry => 'Thử lại';

  @override
  String get settingsPrefsExportShared => 'Đã lưu hoặc chia sẻ tệp';

  @override
  String get settingsPrefsExportNotShared => 'Chưa lưu tệp';

  @override
  String get settingsPrefsExportUnavailable =>
      'Chưa chia sẻ được tệp ở bản này.';

  @override
  String get settingsPrefsExportNothing => 'Hãy chọn ít nhất một mục để xuất';

  @override
  String get settingsPrefsLineCompact => 'Gọn';

  @override
  String get settingsPrefsLineComfortable => 'Vừa';

  @override
  String get settingsPrefsLineSpacious => 'Thoáng';

  @override
  String get settingsPrefsSwipeTrash => 'Xóa';

  @override
  String get settingsPrefsSwipePin => 'Ghim / bỏ ghim';

  @override
  String get settingsPrefsSwipeMove => 'Chuyển thư mục';

  @override
  String get settingsPrefsSwipeNone => 'Giữ nguyên';

  @override
  String get settingsPrefsLongSelect => 'Chọn nhiều';

  @override
  String get settingsPrefsLongMenu => 'Mở menu';

  @override
  String get settingsPrefsLongPreview => 'Xem nhanh';

  @override
  String get settingsPrefsFabNote => 'Ghi chú mới';

  @override
  String get settingsPrefsFabChecklist => 'Danh sách việc';

  @override
  String get settingsPrefsFabEvent => 'Sự kiện mới';

  @override
  String get settingsPrefsFabQuick => 'Ghi nhanh';

  @override
  String get settingsPrefsGroupNotes => 'Ghi chú';

  @override
  String get settingsPrefsGroupCalendar => 'Lịch';

  @override
  String get settingsPrefsGroupEditing => 'Khi soạn ghi chú';

  @override
  String get settingsPrefsGroupGeneral => 'Chung';

  @override
  String get settingsPrefsShortcutNameNew => 'Tạo ghi chú';

  @override
  String get settingsPrefsShortcutResultNew => 'Đã tạo ghi chú mới';

  @override
  String get settingsPrefsShortcutNameQuick => 'Ghi chú nhanh';

  @override
  String get settingsPrefsShortcutResultQuick => 'Mở ghi chú nhanh';

  @override
  String get settingsPrefsShortcutNameSearch => 'Tìm kiếm';

  @override
  String get settingsPrefsShortcutResultSearch => 'Mở tìm kiếm';

  @override
  String get settingsPrefsShortcutNameToday => 'Tới hôm nay';

  @override
  String get settingsPrefsShortcutResultToday => 'Về hôm nay';

  @override
  String get settingsPrefsShortcutNamePrev => 'Ngày hoặc tuần trước';

  @override
  String get settingsPrefsShortcutResultPrev => 'Lùi một ngày hoặc tuần';

  @override
  String get settingsPrefsShortcutNameNext => 'Ngày hoặc tuần sau';

  @override
  String get settingsPrefsShortcutResultNext => 'Tiến một ngày hoặc tuần';

  @override
  String get settingsPrefsShortcutNameViewDay => 'Xem theo ngày';

  @override
  String get settingsPrefsShortcutResultViewDay => 'Chuyển sang xem theo ngày';

  @override
  String get settingsPrefsShortcutNameViewWeek => 'Xem theo tuần';

  @override
  String get settingsPrefsShortcutResultViewWeek => 'Chuyển sang xem theo tuần';

  @override
  String get settingsPrefsShortcutNameViewMonth => 'Xem theo tháng';

  @override
  String get settingsPrefsShortcutResultViewMonth =>
      'Chuyển sang xem theo tháng';

  @override
  String get settingsPrefsShortcutNameNewEvent => 'Tạo sự kiện';

  @override
  String get settingsPrefsShortcutResultNewEvent => 'Mở tạo sự kiện';

  @override
  String get settingsPrefsShortcutNameBold => 'Chữ đậm';

  @override
  String get settingsPrefsShortcutResultBold => 'Đã bật chữ đậm';

  @override
  String get settingsPrefsShortcutNameItalic => 'Chữ nghiêng';

  @override
  String get settingsPrefsShortcutResultItalic => 'Đã bật chữ nghiêng';

  @override
  String get settingsPrefsShortcutNameUnderline => 'Gạch chân';

  @override
  String get settingsPrefsShortcutResultUnderline => 'Đã bật gạch chân';

  @override
  String get settingsPrefsShortcutNameUndo => 'Hoàn tác';

  @override
  String get settingsPrefsShortcutResultUndo => 'Đã hoàn tác';

  @override
  String get settingsPrefsShortcutNameRedo => 'Làm lại';

  @override
  String get settingsPrefsShortcutResultRedo => 'Đã làm lại';

  @override
  String get settingsPrefsShortcutNameSettings => 'Mở Cài đặt';

  @override
  String get settingsPrefsShortcutResultSettings => 'Mở Cài đặt';

  @override
  String get settingsPrefsShortcutNameBack => 'Quay lại';

  @override
  String get settingsPrefsShortcutResultBack => 'Quay lại màn trước';

  @override
  String settingsPrefsExportNoPermText(String ws) {
    return 'Bạn không phải Chủ sở hữu của $ws nên không có lệnh Xuất dữ liệu.';
  }

  @override
  String settingsPrefsExportLead(String ws) {
    return 'Tải về toàn bộ dữ liệu của $ws ở dạng đọc được, để có bản của riêng bạn hoặc để rời đi khi cần.';
  }

  @override
  String get settingsPrefsExportWorkspaceFallback => 'Không gian';

  @override
  String get releaseNote010Item1 =>
      'Lịch ngày, tuần, tháng và danh sách; sự kiện lặp lại, kéo trên lưới để tạo hoặc dời giờ.';

  @override
  String get releaseNote010Item2 =>
      'Ghi chú có định dạng chữ, bảng và danh sách việc có hạn.';

  @override
  String get releaseNote010Item3 =>
      'Sắp xếp bằng thư mục, thẻ và ghim; tìm được cả khi gõ không dấu; có thùng rác.';

  @override
  String get releaseNote010Item4 =>
      'Nhận thông báo nhắc sự kiện và việc ngay trên máy.';

  @override
  String get releaseNote010Item5 =>
      'Khóa ứng dụng hoặc từng ghi chú, và xuất ghi chú ra tệp.';

  @override
  String get releaseNote010Item6 =>
      'Dùng được khi không có mạng: dữ liệu lưu ngay trên máy.';

  @override
  String get releaseNote010Item7 =>
      'Có tiếng Việt, tiếng Anh, tiếng Nhật; giao diện sáng, tối và chữ lớn.';

  @override
  String get settingsLockTimeoutImmediately => 'Ngay lập tức';

  @override
  String get settingsLockTimeoutOneMinute => 'Sau 1 phút';

  @override
  String get settingsLockTimeoutFiveMinutes => 'Sau 5 phút';

  @override
  String get settingsLockTimeoutFifteenMinutes => 'Sau 15 phút';

  @override
  String get wsAdminBack => 'Quay lại';

  @override
  String get wsAdminNeedNet => 'Cần có mạng để thực hiện thao tác này';

  @override
  String get wsAdminUnavailable => 'Tính năng này chưa khả dụng ở bản này';

  @override
  String get wsAdminCancel => 'Hủy';

  @override
  String get wsAdminSettingsTitle => 'Cài đặt không gian làm việc';

  @override
  String get wsAdminOfflineSettings => 'Ngoại tuyến — chưa thể đổi tên hay màu';

  @override
  String get wsAdminNameLabel => 'Tên không gian làm việc';

  @override
  String get wsAdminColorLabel => 'Màu';

  @override
  String get wsAdminOnlyAdminEdits =>
      'Chỉ Chủ sở hữu và Quản trị viên đổi được tên và màu.';

  @override
  String get wsAdminSave => 'Lưu thay đổi';

  @override
  String get wsAdminSaved => 'Đã lưu';

  @override
  String get wsAdminPeople => 'Mọi người';

  @override
  String get wsAdminMembers => 'Thành viên';

  @override
  String get wsAdminInviteLinks => 'Liên kết mời';

  @override
  String get wsAdminInviteLinksSub => 'Hạn dùng, thu hồi';

  @override
  String get wsAdminRolesRow => 'Vai trò và quyền';

  @override
  String get wsAdminRolesSub => 'Ai làm được gì';

  @override
  String get wsAdminData => 'Dữ liệu';

  @override
  String get wsAdminExport => 'Xuất dữ liệu';

  @override
  String get wsAdminExportSub => 'Tải bản sao ghi chú';

  @override
  String get wsAdminLeaveMemberSub => 'Rời khỏi không gian này';

  @override
  String get wsAdminOwnership => 'Quyền sở hữu';

  @override
  String get wsAdminTransfer => 'Chuyển quyền chủ sở hữu';

  @override
  String get wsAdminTransferSub => 'Bạn trở thành Quản trị viên';

  @override
  String get wsAdminLeave => 'Rời khỏi';

  @override
  String get wsAdminLeaveSub => 'Cần chuyển quyền trước';

  @override
  String get wsAdminDeleteWs => 'Xóa không gian làm việc';

  @override
  String get wsAdminDeleteSub => 'Cần gõ tên để xác nhận';

  @override
  String get wsAdminNoOwnerRows =>
      'Bạn không có mục chuyển quyền hay xóa vì chỉ Chủ sở hữu mới có.';

  @override
  String get wsAdminNoOwnerTitle => 'Không gian này đang gặp lỗi quyền sở hữu';

  @override
  String get wsAdminNoOwnerText =>
      'Không tìm thấy chủ sở hữu của không gian này. Đây là lỗi bất thường, không phải trạng thái bình thường của app. Bạn vẫn xem được nội dung theo quyền hiện có. Hãy liên hệ hỗ trợ để được khôi phục; app không cho phép tự nhận quyền chủ sở hữu.';

  @override
  String get wsAdminContactSupport => 'Liên hệ hỗ trợ';

  @override
  String get wsAdminViewMembersReadOnly => 'Xem thành viên (chỉ đọc)';

  @override
  String get wsAdminSwitchWs => 'Chuyển không gian làm việc';

  @override
  String get wsAdminLoadErrorTitle => 'Chưa tải được không gian';

  @override
  String get wsAdminRolesTitle => 'Vai trò và quyền';

  @override
  String get wsAdminRolesIntro =>
      'Chạm một vai trò để xem họ làm được gì. Vai trò cao có đủ quyền của vai trò thấp.';

  @override
  String get wsAdminYes => 'Có';

  @override
  String get wsAdminConditional => 'Có điều kiện';

  @override
  String get wsAdminNo => 'Không';

  @override
  String get wsAdminLegend => 'Có · Có điều kiện (chạm dòng để xem) · Không';

  @override
  String get wsAdminMemberTitle => 'Thành viên';

  @override
  String get wsAdminRoleSection => 'Vai trò';

  @override
  String get wsAdminChangeRole => 'Đổi vai trò';

  @override
  String get wsAdminDangerZone => 'Vùng cần cẩn thận';

  @override
  String get wsAdminKeepNotes => 'Ghi chú họ đã tạo vẫn ở lại cho team.';

  @override
  String get wsAdminRemoveMember => 'Xóa thành viên';

  @override
  String get wsAdminMine => 'Của bạn';

  @override
  String get wsAdminUndo => 'Hoàn tác';

  @override
  String get wsAdminOfflineMember =>
      'Cần có mạng — đổi vai trò và xóa là thay đổi quyền';

  @override
  String get wsAdminMemberGone =>
      'Thành viên này không còn trong không gian làm việc';

  @override
  String get wsAdminLastOwnerCannot =>
      'Chủ sở hữu không xóa được qua đây. Dùng “Chuyển quyền chủ sở hữu”.';

  @override
  String get wsAdminYouCannotChangeSelf =>
      'Bạn không thể đổi vai trò của chính mình';

  @override
  String get wsAdminSwitcherTitle => 'Chuyển không gian làm việc';

  @override
  String get wsAdminSwitcherOffline =>
      'Ngoại tuyến — chỉ mở được mục đã tải trước';

  @override
  String get wsAdminSingle =>
      'Bạn mới ở một nơi. Tạo thêm hoặc tham gia bằng lời mời.';

  @override
  String get wsAdminCreate => 'Tạo mới';

  @override
  String get wsAdminHaveInvite => 'Có lời mời';

  @override
  String get wsAdminCurrent => 'Đang mở';

  @override
  String get membersPageTitle => 'Thành viên';

  @override
  String get membersPageBack => 'Quay lại';

  @override
  String get membersPageRolesTooltip => 'Vai trò và quyền';

  @override
  String get membersPageOfflineBanner =>
      'Ngoại tuyến — đây là bản đã tải gần nhất, có thể đã cũ';

  @override
  String get membersPageSearchHint => 'Tìm tên hoặc email';

  @override
  String get membersPageSearchHintName => 'Tìm tên';

  @override
  String get membersPageAll => 'Tất cả';

  @override
  String get membersPagePending => 'Đang chờ phản hồi';

  @override
  String get membersPageMe => 'Bạn';

  @override
  String get membersPageInvite => 'Mời';

  @override
  String get membersPageNeedNet => 'Cần có mạng để thực hiện thao tác này';

  @override
  String get membersPageNoResultTitle => 'Không tìm thấy ai';

  @override
  String get membersPageNoResultText => 'Thử tên khác hoặc bỏ lọc vai trò.';

  @override
  String get membersPageAloneTitle => 'Mới có mình bạn';

  @override
  String get membersPageAloneSoloText =>
      'Không gian này chỉ dành cho bạn. Để làm việc cùng người khác, hãy dùng không gian chung (cần đăng nhập).';

  @override
  String get membersPageAloneText => 'Mời đồng đội để cùng xem và sửa ghi chú.';

  @override
  String get membersPageErrorTitle => 'Chưa tải được thành viên';

  @override
  String get membersPageRetry => 'Thử lại';

  @override
  String get membersPageLoading => 'Đang tải thành viên';

  @override
  String get membersPageCancel => 'Hủy';

  @override
  String get membersPageSaveRole => 'Lưu vai trò';

  @override
  String get membersPageUndo => 'Hoàn tác';

  @override
  String get membersPageLockOwner =>
      'Chỉ chuyển được bằng “Chuyển quyền chủ sở hữu”';

  @override
  String get membersPageLockAdmin => 'Chỉ Chủ sở hữu mới cấp Quản trị viên';

  @override
  String get membersPageCapView => 'Xem';

  @override
  String get membersPageCapComment => 'Bình luận';

  @override
  String get membersPageCapEdit => 'Sửa nội dung';

  @override
  String get membersPageCapManage => 'Quản lý thành viên';

  @override
  String get sheetCancel => 'Hủy';

  @override
  String get sheetClose => 'Đóng';

  @override
  String get sheetDone => 'Xong';

  @override
  String get sheetAssignTitle => 'Giao việc';

  @override
  String get sheetAssignTo => 'Giao cho';

  @override
  String get sheetAssignNone => 'Chưa giao';

  @override
  String get sheetAssignDue => 'Hạn (hiện trên lịch)';

  @override
  String get sheetAssignToday => 'Hôm nay';

  @override
  String get sheetAssignTomorrow => 'Ngày mai';

  @override
  String get sheetAssignNextWeek => 'Tuần sau';

  @override
  String get sheetAssignTime => 'Đặt giờ';

  @override
  String get sheetRemindTitle => 'Nhắc việc';

  @override
  String get sheetRemindNone => 'Không nhắc';

  @override
  String get sheetRemindAtDue => 'Đúng hạn';

  @override
  String get sheetRemind15 => 'Trước 15 phút';

  @override
  String get sheetRemind60 => 'Trước 1 giờ';

  @override
  String get sheetRemindNote =>
      'Việc có hạn tự hiện trong Việc đến hạn của Lịch. Việc chỉ có ngày nhắc lúc 09:00.';

  @override
  String get sheetAssignLocked =>
      'Bạn chỉ có quyền xem hoặc bình luận nên không đổi được người được giao, hạn hay trạng thái.';

  @override
  String wsAdminRemoveTitle(String name) {
    return 'Xóa $name khỏi không gian?';
  }

  @override
  String wsAdminRemoveText(String name) {
    return '$name sẽ không còn xem được không gian này. Ghi chú họ đã tạo vẫn ở lại cho team.';
  }

  @override
  String wsAdminRemoved(String name) {
    return 'Đã xóa $name';
  }

  @override
  String wsAdminUnread(int n) {
    return '$n chưa đọc';
  }

  @override
  String get wsAdminUnreadMore => '99+ chưa đọc';

  @override
  String wsAdminRemovedFrom(String name) {
    return 'Bạn đã bị gỡ khỏi “$name”';
  }

  @override
  String wsAdminRoleOf(String name) {
    return 'Vai trò của $name';
  }

  @override
  String get wsAdminErrForbidden => 'Bạn không có quyền thực hiện thao tác này';

  @override
  String get wsAdminErrEmptyName => 'Hãy nhập tên không gian';

  @override
  String wsAdminErrNameTooLong(int max) {
    return 'Tên dài quá $max ký tự';
  }

  @override
  String get wsAdminErrNotFound => 'Không tìm thấy không gian này';

  @override
  String get wsAdminErrRemoved => 'Bạn đã bị gỡ khỏi không gian này';

  @override
  String get wsAdminErrOwnerMustTransfer =>
      'Hãy chuyển quyền Chủ sở hữu cho người khác trước khi rời';

  @override
  String get wsAdminErrOnlyMember =>
      'Bạn là thành viên duy nhất. Muốn bỏ không gian này, hãy xóa nó';

  @override
  String get wsAdminErrNotMember =>
      'Bạn không còn là thành viên của không gian này';

  @override
  String get wsAdminErrNameMismatch =>
      'Tên bạn gõ chưa khớp với tên không gian';

  @override
  String get wsAdminErrInvalidTarget =>
      'Người nhận phải đang là thành viên khác của không gian này';

  @override
  String get wsAdminErrUndoExpired => 'Đã quá hạn hoàn tác';

  @override
  String get wsAdminErrPendingDeletion =>
      'Không gian đang chờ xóa. Hãy hoàn tác việc xóa trước';

  @override
  String get wsAdminErrRecentLogin =>
      'Vì an toàn, cần xác minh lại đăng nhập trước khi làm việc này';

  @override
  String get wsAdminErrLimit => 'Đã đạt giới hạn của gói miễn phí';

  @override
  String get errWorkspacePendingDeletion =>
      'Không gian đang chờ xóa nên chưa đổi thành viên được.';

  @override
  String get wsAdminCreateTitle => 'Tạo không gian chung';

  @override
  String get wsAdminCreateName => 'Tên không gian';

  @override
  String get membersPageNoName => 'Chưa đặt tên';

  @override
  String membersPageCount(int n) {
    return 'Thành viên · $n';
  }

  @override
  String membersPageRoleFor(String name) {
    return 'Vai trò của $name';
  }

  @override
  String membersPageChangeRoleOf(String name) {
    return 'Đổi vai trò của $name';
  }

  @override
  String membersPageRoleChanged(String name, String role) {
    return 'Đã đổi $name thành $role';
  }

  @override
  String membersPageViewerWarn(String name) {
    return 'Nếu đang mở ghi chú, $name sẽ chuyển sang chỉ đọc nhưng không mất chữ đã gõ.';
  }

  @override
  String get membersPageSentNow => 'Gửi vừa xong';

  @override
  String membersPageSentMinutes(int n) {
    return 'Gửi $n phút trước';
  }

  @override
  String membersPageSentHours(int n) {
    return 'Gửi $n giờ trước';
  }

  @override
  String get membersPageSentYesterday => 'Gửi hôm qua';

  @override
  String membersPageSentDays(int n) {
    return 'Gửi $n ngày trước';
  }

  @override
  String get trashPurge => 'Xóa vĩnh viễn';

  @override
  String get trashCancel => 'Hủy';

  @override
  String get trashUndo => 'Hoàn tác';

  @override
  String trashPurgeTitle(String title) {
    return 'Xóa vĩnh viễn “$title”?';
  }

  @override
  String get trashPurgeText => 'Không thể khôi phục sau khi xóa.';

  @override
  String trashEmptyConfirmTitle(int n) {
    return 'Dọn thùng rác ($n)?';
  }

  @override
  String get trashEmptyConfirmText =>
      'Toàn bộ ghi chú trong thùng rác sẽ bị xóa vĩnh viễn, không thể khôi phục.';

  @override
  String get trashErrorTitle => 'Chưa tải được thùng rác';

  @override
  String get trashErrorText => 'Thử lại khi có mạng.';

  @override
  String get trashRetry => 'Thử lại';

  @override
  String get trashEmptyTitle => 'Thùng rác trống';

  @override
  String get trashEmptyText =>
      'Ghi chú bạn xóa sẽ nằm ở đây 30 ngày trước khi mất hẳn.';

  @override
  String get trashEmptyAction => 'Về danh sách ghi chú';

  @override
  String get trashEmptyAll => 'Dọn thùng rác';

  @override
  String trashEmptyAllCount(int n) {
    return 'Dọn thùng rác ($n)';
  }

  @override
  String get trashBack => 'Quay lại';

  @override
  String get trashTitle => 'Thùng rác';

  @override
  String get trashRestoreAll => 'Khôi phục tất cả';

  @override
  String get trashOffline =>
      'Ngoại tuyến — khôi phục được; xóa vĩnh viễn cần mạng';

  @override
  String get trashRetention => 'Ghi chú ở đây được giữ 30 ngày rồi tự xóa hẳn.';

  @override
  String get trashViewOnly =>
      'Bạn chỉ có quyền xem: đọc được nhưng không khôi phục hay xóa.';

  @override
  String get trashExpiresTomorrow => 'Hết hạn ngày mai';

  @override
  String trashDaysLeft(int n) {
    return 'Còn $n ngày';
  }

  @override
  String trashDeletedBy(String name, String when) {
    return '$name đã xóa · $when';
  }

  @override
  String get trashToday => 'hôm nay';

  @override
  String trashDaysAgo(int n) {
    return '$n ngày trước';
  }

  @override
  String get trashFolderGone => ' · Thư mục cũ (đã xóa)';

  @override
  String get trashRestore => 'Khôi phục';

  @override
  String trashRestoredMany(int n) {
    return 'Đã khôi phục $n ghi chú';
  }

  @override
  String trashRestoredOne(String where, String gone) {
    return 'Đã khôi phục về $where$gone cùng lịch sử phiên bản';
  }

  @override
  String get trashRestoredMain => 'danh sách chính';

  @override
  String get trashRestoredGone => ' (thư mục cũ đã mất)';

  @override
  String get searchNoPermTitle => 'Bạn chưa có quyền tìm kiếm';

  @override
  String get searchNoPermText =>
      'Quản trị viên chưa cho phép vai trò của bạn tìm trong không gian này.';

  @override
  String get searchErrorTitle => 'Chưa tìm được lúc này';

  @override
  String get searchErrorText =>
      'Dữ liệu đã lưu trên máy vẫn dùng được. Thử lại khi có mạng.';

  @override
  String get searchRetry => 'Thử lại';

  @override
  String get searchEventsEmptyTitle => 'Tìm sự kiện';

  @override
  String get searchEventsEmptyText =>
      'Gõ tên sự kiện hoặc địa điểm để tìm trong lịch của không gian này.';

  @override
  String get searchEventsNoResultText =>
      'Thử từ khóa khác hoặc bỏ dấu. Chỉ tìm trong các sự kiện đã tải về máy.';

  @override
  String searchNoResultTitle(String q) {
    return 'Không có kết quả cho “$q”';
  }

  @override
  String get searchEmptyAllTitle => 'Chưa có ghi chú nào';

  @override
  String get searchEmptyAllText => 'Thử bỏ bộ lọc thư mục hoặc thẻ.';

  @override
  String get searchNoResultText =>
      'Thử từ khóa khác, bỏ dấu hoặc bỏ bớt bộ lọc.';

  @override
  String get searchAllNotes => 'TẤT CẢ GHI CHÚ';

  @override
  String searchResultCount(int n) {
    return '$n KẾT QUẢ';
  }

  @override
  String get searchBack => 'Quay lại';

  @override
  String get searchTitle => 'Tìm kiếm';

  @override
  String get searchHint => 'Tìm ghi chú và sự kiện…';

  @override
  String get searchClearQuery => 'Xóa từ khóa';

  @override
  String get searchOffline =>
      'Ngoại tuyến — tìm trong ghi chú và sự kiện đã lưu trên máy này';

  @override
  String get searchTabNotes => 'Ghi chú';

  @override
  String get searchTabEvents => 'Sự kiện';

  @override
  String get searchFilterAll => 'Tất cả';

  @override
  String get searchFilterCalendar => 'Chỉ lịch';

  @override
  String get searchRecent => 'TÌM GẦN ĐÂY';

  @override
  String get searchClearHistory => 'Xóa lịch sử tìm';

  @override
  String get searchClear => 'Xóa';

  @override
  String get searchTryNow => 'THỬ NGAY';

  @override
  String get searchTry0Query => 'hop nhom';

  @override
  String get searchTry0Hint => 'Không dấu vẫn ra “Họp nhóm”';

  @override
  String get searchTry1Query => 'họp nhóm';

  @override
  String get searchTry1Hint => 'Có dấu cũng khớp bản viết không dấu';

  @override
  String get searchTry2Query => '議事録';

  @override
  String get searchTry2Hint => 'Tiếng Nhật: khớp chuỗi con';

  @override
  String get searchTry3Query => 'ke hoach 15/12';

  @override
  String get searchTry3Hint => 'Nhiều từ: ghi chú chứa đủ cả hai';

  @override
  String searchPrivacyScope(String workspace) {
    return 'Chỉ tìm trong ghi chú bạn có quyền xem ở $workspace.';
  }

  @override
  String searchRecentRemove(String q) {
    return 'Xóa “$q” khỏi lịch sử tìm';
  }

  @override
  String get searchFoldedMatch => ' · đã bỏ dấu';

  @override
  String tagsCreated(String name) {
    return 'Đã tạo thẻ #$name';
  }

  @override
  String get tagsPickColor => 'Chọn màu';

  @override
  String tagsMerged(String from, String into) {
    return 'Đã gộp #$from vào #$into';
  }

  @override
  String tagsDeleted(String name) {
    return 'Đã xóa thẻ #$name';
  }

  @override
  String get tagsSaved => 'Đã lưu thẻ';

  @override
  String get tagsErrorTitle => 'Chưa tải được thẻ';

  @override
  String get tagsErrorText => 'Thử lại khi có mạng.';

  @override
  String get tagsRetry => 'Thử lại';

  @override
  String get tagsEmptyTitle => 'Chưa có thẻ nào';

  @override
  String get tagsEmptyText =>
      'Gõ tên vào ô phía trên để tạo thẻ đầu tiên, rồi gắn vào ghi chú.';

  @override
  String get tagsNoMatchTitle => 'Không có thẻ khớp';

  @override
  String get tagsNoMatchCreate => 'Chạm nút phía trên để tạo thẻ mới.';

  @override
  String get tagsNoMatchOther => 'Thử từ khóa khác.';

  @override
  String get tagsBack => 'Quay lại';

  @override
  String get tagsTitle => 'Thẻ';

  @override
  String get tagsOffline => 'Ngoại tuyến — thay đổi thẻ sẽ đồng bộ khi có mạng';

  @override
  String get tagsSearchHint => 'Tìm hoặc tạo thẻ…';

  @override
  String tagsCreateTag(String q) {
    return 'Tạo thẻ #$q';
  }

  @override
  String get tagsViewOnlyNote =>
      'Bạn xem và lọc theo thẻ được, nhưng không thêm hay bỏ thẻ.';

  @override
  String get tagsViewList => 'Dạng danh sách';

  @override
  String get tagsViewCloud => 'Dạng đám mây';

  @override
  String tagsCountLabel(String name, int count) {
    return '#$name, $count ghi chú';
  }

  @override
  String tagsEditLabel(String name) {
    return 'Sửa thẻ #$name';
  }

  @override
  String tagsMore(int n) {
    return '… và $n ghi chú khác';
  }

  @override
  String tagsFilterBy(String name) {
    return 'Lọc danh sách theo #$name';
  }

  @override
  String get tagsCloudHint =>
      'Thẻ càng dùng nhiều càng lớn. Chạm để lọc danh sách.';

  @override
  String get tagsEditTitle => 'Sửa thẻ';

  @override
  String get tagsNameLabel => 'Tên thẻ';

  @override
  String tagsMergeInto(String from, String into) {
    return 'Gộp #$from vào #$into';
  }

  @override
  String get tagsColorLabel => 'Màu';

  @override
  String tagsColorN(int n) {
    return 'Màu $n';
  }

  @override
  String get tagsPreview => 'Xem trước';

  @override
  String get tagsDeleteTag => 'Xóa thẻ';

  @override
  String get tagsSave => 'Lưu';

  @override
  String tagsMergeTitle(String from, String into) {
    return 'Gộp #$from vào #$into?';
  }

  @override
  String tagsMergeText(int count, String from, String into) {
    return '$count ghi chú của #$from sẽ chuyển sang #$into, rồi thẻ #$from bị xóa.';
  }

  @override
  String get tagsMergeAction => 'Gộp thẻ';

  @override
  String get tagsCancel => 'Hủy';

  @override
  String tagsDeleteTitle(String name) {
    return 'Xóa thẻ #$name?';
  }

  @override
  String tagsDeleteText(int count) {
    return 'Thẻ sẽ được gỡ khỏi $count ghi chú. Ghi chú vẫn còn nguyên.';
  }

  @override
  String foldersCreated(String name) {
    return 'Đã tạo thư mục “$name”';
  }

  @override
  String get foldersSaved => 'Đã lưu thư mục';

  @override
  String get foldersAtTop => 'Đã ở vị trí đầu';

  @override
  String get foldersAtBottom => 'Đã ở vị trí cuối';

  @override
  String get foldersReordered => 'Đã đổi thứ tự thư mục';

  @override
  String get foldersUndo => 'Hoàn tác';

  @override
  String foldersDeleted(String name) {
    return 'Đã xóa thư mục “$name”';
  }

  @override
  String get foldersErrorTitle => 'Chưa tải được thư mục';

  @override
  String get foldersErrorText => 'Thử lại khi có mạng.';

  @override
  String get foldersRetry => 'Thử lại';

  @override
  String get foldersSectionDefault => 'Mặc định';

  @override
  String get foldersAllNotes => 'Tất cả ghi chú';

  @override
  String get foldersNoFolder => 'Không thư mục';

  @override
  String get foldersSectionWorkspace => 'Thư mục của không gian';

  @override
  String get foldersEmptyTitle => 'Chưa có thư mục nào';

  @override
  String get foldersEmptyText =>
      'Gom ghi chú theo chủ đề hoặc khách hàng để cả team dễ tìm.';

  @override
  String get foldersEmptyTextSolo =>
      'Gom ghi chú theo chủ đề hoặc khách hàng để dễ tìm.';

  @override
  String get foldersCreateFirst => 'Tạo thư mục đầu tiên';

  @override
  String get foldersEmptyViewOnly =>
      'Bạn chỉ có quyền xem nên chưa thể tạo thư mục.';

  @override
  String get foldersReorderHint =>
      'Giữ và kéo tay cầm ở cuối dòng để sắp xếp lại.';

  @override
  String get foldersPermNote =>
      'Một cấp thư mục. Thư mục không có quyền riêng: quyền theo vai trò của bạn trong không gian.';

  @override
  String get foldersBack => 'Quay lại';

  @override
  String get foldersTitle => 'Thư mục';

  @override
  String get foldersCreateLabel => 'Tạo thư mục';

  @override
  String get foldersOffline =>
      'Ngoại tuyến — thay đổi thư mục sẽ đồng bộ khi có mạng';

  @override
  String get foldersViewOnlyNote => 'Bạn chỉ có quyền xem thư mục.';

  @override
  String foldersNoteCount(int count) {
    return '$count ghi chú';
  }

  @override
  String foldersActionsLabel(String name) {
    return 'Thao tác thư mục $name';
  }

  @override
  String get foldersActRename => 'Đổi tên và màu';

  @override
  String get foldersActUp => 'Đưa lên';

  @override
  String get foldersActDown => 'Đưa xuống';

  @override
  String get foldersActDelete => 'Xóa thư mục';

  @override
  String get foldersFormNew => 'Thư mục mới';

  @override
  String get foldersFormEdit => 'Sửa thư mục';

  @override
  String get foldersNameLabel => 'Tên thư mục';

  @override
  String get foldersNameHint => 'Ví dụ: Khách hàng Nhật';

  @override
  String get foldersColorLabel => 'Màu';

  @override
  String foldersColorN(int n) {
    return 'Màu $n';
  }

  @override
  String get foldersCancel => 'Hủy';

  @override
  String get foldersSave => 'Lưu';

  @override
  String foldersDeleteTitle(String name) {
    return 'Xóa thư mục “$name”?';
  }

  @override
  String foldersDeleteText(int count) {
    return 'Thư mục có $count ghi chú. Bạn muốn xử lý ghi chú bên trong thế nào?';
  }

  @override
  String get foldersOptMoveOut => 'Chuyển ra ngoài';

  @override
  String get foldersOptMoveOutSub => 'Ghi chú vẫn còn, ở mục “Không thư mục”.';

  @override
  String get foldersOptTrash => 'Chuyển vào thùng rác';

  @override
  String get foldersOptTrashSub => 'Giữ 30 ngày rồi tự xóa hẳn.';

  @override
  String get seriesTitle => 'Các lần họp';

  @override
  String get seriesMeetTitle => 'Các lần họp của chuỗi';

  @override
  String get seriesBack => 'Quay lại';

  @override
  String get seriesOfflineBanner =>
      'Ngoại tuyến — tạo ghi chú cho một lần vẫn được, sẽ đồng bộ sau';

  @override
  String get seriesLoadError => 'Chưa tải được chuỗi họp';

  @override
  String get seriesRetry => 'Thử lại';

  @override
  String get seriesEmpty => 'Chuỗi này chưa có lần họp nào';

  @override
  String get seriesNotInEvent => 'Ghi chú này không thuộc sự kiện nào';

  @override
  String get seriesRule => 'Mỗi lần họp một ghi chú riêng';

  @override
  String get seriesRuleText =>
      'Việc chưa xong của lần trước được mang sang khi tạo ghi chú cho lần sau.';

  @override
  String get seriesHeld => 'Đã họp';

  @override
  String get seriesUpcoming => 'Sắp tới';

  @override
  String get seriesLive => 'Đang họp';

  @override
  String get seriesThisNote => 'Ghi chú này';

  @override
  String get seriesOpenNote => 'Mở ghi chú';

  @override
  String get seriesCreateNote => 'Tạo ghi chú';

  @override
  String get seriesPrepareNote => 'Chuẩn bị tờ họp';

  @override
  String get seriesNoNote => 'Chưa có ghi chú';

  @override
  String get seriesCreating => 'Đang tạo…';

  @override
  String get seriesCreateFailed => 'Chưa tạo được ghi chú. Thử lại sau.';

  @override
  String get seriesAllDay => 'Cả ngày';

  @override
  String get seriesPrevTitle => 'So với lần họp trước';

  @override
  String get seriesPrevBack => 'Quay lại ghi chú';

  @override
  String get seriesTabThis => 'Lần này';

  @override
  String get seriesTabPrev => 'Lần trước';

  @override
  String get seriesPrevNoOccurrence =>
      'Ghi chú này không thuộc một lần họp cụ thể nên không có lần trước để so.';

  @override
  String get seriesPrevNone => 'Chưa có ghi chú của lần họp trước';

  @override
  String get seriesPrevNoneText =>
      'Khi lần trước có ghi chú, bạn sẽ thấy nó ở đây và mang được việc chưa xong sang.';

  @override
  String get seriesPrevOffline => 'Cần mạng để tải ghi chú lần trước';

  @override
  String get seriesPrevOfflineText =>
      'Ghi chú lần trước chưa có trên máy. Kết nối mạng rồi thử lại.';

  @override
  String get seriesPrevError => 'Chưa mở được ghi chú lần trước';

  @override
  String get seriesPrevEmptyNote => 'Ghi chú này còn trống';

  @override
  String get seriesCarryNothing => 'Không có việc chưa xong để mang sang';

  @override
  String get seriesViewOnly =>
      'Bạn chỉ có quyền xem nên chưa mang việc sang được.';

  @override
  String get seriesAllSeries => 'Các lần họp';

  @override
  String get seriesDeletedTitle => 'Sự kiện đã bị xóa — ghi chú vẫn còn';

  @override
  String get seriesDeletedText =>
      'Ghi chú này không mất. Gắn lại vào một sự kiện khác hoặc giữ làm ghi chú độc lập.';

  @override
  String get seriesAttach => 'Gắn vào sự kiện khác';

  @override
  String get seriesKeep => 'Giữ làm ghi chú độc lập';

  @override
  String get seriesDeletedViewOnly =>
      'Bạn chỉ có quyền xem nên chưa thể gắn lại hay đổi ghi chú.';

  @override
  String get seriesPickTitle => 'Chọn sự kiện';

  @override
  String get seriesPickNoMatch => 'Không có sự kiện khớp tên này.';

  @override
  String get seriesPickSearch => 'Tìm theo tên sự kiện';

  @override
  String get seriesPickEmpty => 'Không có sự kiện nào chưa có ghi chú.';

  @override
  String get seriesKept => 'Đã chuyển thành ghi chú độc lập';

  @override
  String get seriesAttached => 'Đã gắn ghi chú vào sự kiện';

  @override
  String get seriesActionFailed => 'Chưa thực hiện được. Thử lại sau.';

  @override
  String get notifFlowClose => 'Đóng';

  @override
  String get notifFlowPrimerTitle => 'Để bạn không lỡ cuộc họp';

  @override
  String notifFlowPrimerLead(String app) {
    return '$app chỉ nhắn khi có việc thật sự cần bạn: lời nhắc sự kiện, việc được giao và bình luận nhắc đến bạn. Bạn tắt được bất cứ lúc nào.';
  }

  @override
  String get notifFlowPrimerBadge1 => 'Chỉ 3 loại';

  @override
  String get notifFlowPrimerBadge2 => 'Không quảng cáo';

  @override
  String get notifFlowPrimerBadge3 => 'Tắt từng loại';

  @override
  String get notifFlowPrimerFoot =>
      'Từ chối cũng không sao — mọi tính năng vẫn dùng được, bạn bật lại ở Cài đặt.';

  @override
  String get notifFlowPrimerYes => 'Bật thông báo';

  @override
  String get notifFlowPrimerLater => 'Để sau';

  @override
  String get notifFlowDeniedTitle => 'Thông báo đang tắt';

  @override
  String get notifFlowDeniedSub => 'Bật lại trong 3 bước';

  @override
  String get notifFlowDeniedLead =>
      'Bạn vẫn dùng đủ mọi tính năng. Lời nhắc vẫn được ghi trong app, chỉ là máy sẽ không đẩy lên màn hình.';

  @override
  String get notifFlowDeniedStep1 => 'Mở Cài đặt của máy';

  @override
  String notifFlowDeniedStep2(String app) {
    return 'Chọn $app › Thông báo';
  }

  @override
  String get notifFlowDeniedStep3 => 'Bật \"Cho phép thông báo\"';

  @override
  String get notifFlowDeniedNote =>
      'Tên các mục có thể khác chút tùy phiên bản hệ điều hành.';

  @override
  String get notifFlowDeniedOpen => 'Mở Cài đặt';

  @override
  String get notifFlowDeniedStillOff =>
      'Thông báo vẫn đang tắt. Hãy bật rồi quay lại app.';

  @override
  String get notifFlowPreviewHint =>
      'Chạm một dòng để xem thử thông báo trông thế nào';

  @override
  String get notifFlowPreviewEvent => 'Lời nhắc sự kiện';

  @override
  String get notifFlowPreviewTask => 'Việc được giao';

  @override
  String get notifFlowPreviewComment => 'Bình luận mới';

  @override
  String get notifFlowPreviewEventTitle =>
      'Họp tuần sản phẩm bắt đầu sau 10 phút';

  @override
  String get notifFlowPreviewEventBody => 'Phòng Hà Nội · 09:00';

  @override
  String get notifFlowPreviewTaskTitle =>
      'Linh giao cho bạn: Gửi báo giá cho Kuma';

  @override
  String get notifFlowPreviewTaskBody => 'Hạn thứ Sáu';

  @override
  String get notifFlowPreviewCommentTitle =>
      'Minh nhắc đến bạn trong \"Họp ngân sách\"';

  @override
  String get notifFlowPreviewCommentBody =>
      '\"Bạn xem giúp mục chi phí quảng cáo nhé\"';

  @override
  String notifFlowPreviewApp(String app) {
    return '$app · bây giờ';
  }

  @override
  String notifFlowOsTitle(String app) {
    return '\"$app\" muốn gửi thông báo cho bạn';
  }

  @override
  String get notifFlowOsBody =>
      'Thông báo có thể gồm cảnh báo, âm thanh và nhãn biểu tượng. Bạn chỉnh được trong Cài đặt.';

  @override
  String get notifFlowOsAllow => 'Cho phép';

  @override
  String get notifFlowOsDeny => 'Không cho phép';

  @override
  String get notifFlowOsNote =>
      'Đây là hộp thoại của hệ điều hành mô phỏng — bản thật do máy hiển thị, app không sửa được chữ.';

  @override
  String get connectivityOfflineBanner =>
      'Ngoại tuyến — thay đổi sẽ đồng bộ khi có mạng';

  @override
  String get connectivityUpdatingBanner => 'Đã có mạng — đang cập nhật…';

  @override
  String get connectivityDetails => 'Chi tiết';

  @override
  String get connectivityNeedText =>
      'Bạn đang ngoại tuyến nên thao tác này chưa được thực hiện và chưa được ghi nhận. Kết nối mạng rồi thử lại.';

  @override
  String get connectivityUnderstood => 'Đã hiểu';

  @override
  String get connectivityRetry => 'Thử lại';

  @override
  String get connectivityNoDataTitle => 'Chưa có dữ liệu trên máy, cần mạng';

  @override
  String get connectivityNoDataText =>
      'Phần này chưa từng được tải về máy. Trang trống ở đây không có nghĩa là không có gì.';

  @override
  String get connectivityNoDataAction => 'Thử khi có mạng';

  @override
  String get connectivityFirstLaunchTitle =>
      'Lần đầu mở: chưa có dữ liệu trên máy';

  @override
  String get connectivityFirstLaunchCaption => 'Đang tải dữ liệu lần đầu…';

  @override
  String get loadPhaseUpdating => 'Đang cập nhật dữ liệu…';

  @override
  String get loadPhaseCachedOffline => 'Đang dùng dữ liệu đã lưu trên máy';

  @override
  String get loadPhaseDone => 'Đã tải xong';

  @override
  String get connectivityFirstLaunchText =>
      'Cần tải về một lần. Lần sau dữ liệu đã lưu hiện ngay, mạng cập nhật sau.';

  @override
  String get connectivityHelpTitle => 'Cần mạng hay không?';

  @override
  String get connectivityHelpIntro =>
      'Chạm thử từng dòng để xem app báo gì. Thao tác cần mạng sẽ không bị ghi nhận như đã làm.';

  @override
  String get connectivityHelpOnline =>
      'Có mạng — mọi thao tác chạy bình thường';

  @override
  String get connectivityHelpOffline => 'Ngoại tuyến — chạm thử các thao tác';

  @override
  String get connectivityNeedNet => 'Cần mạng';

  @override
  String get connectivityDoNow => 'Làm được ngay, đồng bộ sau';

  @override
  String get connectivityBadgeNeed => 'Cần mạng';

  @override
  String get connectivityBadgeNow => 'Ngay lập tức';

  @override
  String get connectivityPermFirst =>
      'Nếu bạn thiếu quyền, app báo về quyền trước, không báo về mạng.';

  @override
  String get connectivityResultNow =>
      'Làm được ngay. Thay đổi lưu trên máy và đồng bộ khi có mạng.';

  @override
  String get connectivityResultOnline =>
      'Có mạng nên thao tác này chạy bình thường.';

  @override
  String get wsDangerBack => 'Quay lại';

  @override
  String get wsDangerOffline =>
      'Cần có mạng — chưa có gì thay đổi, mọi thứ giữ nguyên.';

  @override
  String get wsDangerForbidden => 'Chỉ Chủ sở hữu mới dùng được mục này.';

  @override
  String get wsDangerTransferTitle => 'Chuyển quyền chủ sở hữu';

  @override
  String get wsDangerTransferLead =>
      'Chọn thành viên sẽ trở thành Chủ sở hữu mới. Bạn sẽ trở thành Quản trị viên.';

  @override
  String get wsDangerTransferEmpty => 'Chưa có thành viên nào khác';

  @override
  String get wsDangerTransferEmptyText =>
      'Hãy mời ai đó vào không gian trước khi chuyển quyền.';

  @override
  String get wsDangerInviteCta => 'Mời thành viên';

  @override
  String get wsDangerConfirmTitle => 'Xác nhận chuyển quyền';

  @override
  String get wsDangerChangesHead => 'Điều gì sẽ thay đổi';

  @override
  String get wsDangerYouBecomeAdmin => 'Bạn trở thành Quản trị viên';

  @override
  String get wsDangerIrreversible =>
      'Sau khi chuyển, bạn không tự lấy lại được. Chỉ Chủ sở hữu mới có thể chuyển quyền lại.';

  @override
  String get wsDangerHold => 'Giữ để chuyển quyền';

  @override
  String get wsDangerHolding => 'Tiếp tục giữ…';

  @override
  String get wsDangerHoldHint =>
      'Giữ khoảng 1,5 giây (hoặc giữ phím Enter). Thả sớm sẽ hủy.';

  @override
  String get wsDangerPickOther => 'Chọn người khác';

  @override
  String get wsDangerToSettings => 'Về cài đặt';

  @override
  String get wsDangerInvalidTarget =>
      'Người này không còn là thành viên khác của không gian. Hãy chọn người khác.';

  @override
  String get wsDangerDeleteTitle => 'Xóa không gian làm việc';

  @override
  String get wsDangerWhatHappens => 'Điều gì sẽ xảy ra';

  @override
  String get wsDangerJustLeave => 'Chỉ muốn rời đi?';

  @override
  String get wsDangerJustLeaveText =>
      'Chuyển quyền chủ sở hữu để team vẫn còn dữ liệu.';

  @override
  String get wsDangerTransferCta => 'Chuyển quyền';

  @override
  String get wsDangerTypeName => 'Gõ đúng tên để xác nhận';

  @override
  String get wsDangerTypeNameHint => 'Phân biệt hoa thường.';

  @override
  String get wsDangerDeleteForever => 'Xóa không gian';

  @override
  String get wsDangerDeleteHold => 'Giữ để xóa không gian';

  @override
  String wsDangerConfirmDeleteTitle(String name) {
    return 'Xóa “$name”?';
  }

  @override
  String get wsDangerConfirmDeleteText =>
      'Không gian sẽ bị xóa. Bạn còn 7 ngày để hoàn tác.';

  @override
  String get wsDangerUndo => 'Hoàn tác';

  @override
  String get wsDangerSwitchOther => 'Chọn không gian khác';

  @override
  String get wsDangerUndone => 'Đã hoàn tác. Không gian vẫn còn nguyên.';

  @override
  String get wsDangerLeaveTitle => 'Rời không gian làm việc';

  @override
  String get wsDangerBlockedTitle => 'Chủ sở hữu chưa thể rời ngay';

  @override
  String get wsDangerBlockedTransfer => 'Chuyển quyền cho thành viên khác';

  @override
  String get wsDangerBlockedTransferSub =>
      'Khuyên dùng — team vẫn giữ dữ liệu, bạn trở thành Quản trị viên rồi rời.';

  @override
  String get wsDangerBlockedDelete => 'Xóa không gian làm việc';

  @override
  String get wsDangerBlockedDeleteSub =>
      'Toàn bộ ghi chú, lịch, thành viên bị xóa.';

  @override
  String get wsDangerBlockedOnly =>
      'Bạn là thành viên duy nhất nên chỉ có thể xóa không gian này.';

  @override
  String get wsDangerWhenLeave => 'Khi bạn rời';

  @override
  String get wsDangerWipeLocal => 'Xóa dữ liệu đã tải trên máy này';

  @override
  String get wsDangerWipeLocalSub => 'Thay đổi chưa đồng bộ cũng sẽ mất.';

  @override
  String get wsDangerUnderstand => 'Tôi hiểu và muốn rời';

  @override
  String get wsDangerStay => 'Ở lại';

  @override
  String get wsDangerLeave => 'Rời khỏi';

  @override
  String get wsDangerLeft => 'Đã rời không gian';

  @override
  String get wsDangerNotMember =>
      'Bạn không còn là thành viên của không gian này.';

  @override
  String seriesSummary(int held, int upcoming) {
    return '$held lần đã họp · $upcoming lần sắp tới';
  }

  @override
  String seriesOrdinal(int n) {
    return 'Lần $n';
  }

  @override
  String seriesCarry(int n) {
    return 'Mang $n việc chưa xong sang lần này';
  }

  @override
  String seriesCarried(int n) {
    return 'Đã mang $n việc sang lần này';
  }

  @override
  String connectivityNeedTitle(String verb) {
    return 'Cần mạng để $verb';
  }

  @override
  String connectivityNeedRole(String role) {
    return 'Cần quyền $role trở lên';
  }

  @override
  String wsDangerBecomesOwner(String name) {
    return '$name trở thành Chủ sở hữu';
  }

  @override
  String wsDangerTransferred(String name) {
    return 'Đã chuyển quyền cho $name';
  }

  @override
  String wsDangerMembersCount(int n) {
    return '$n thành viên';
  }

  @override
  String wsDangerDeletedTitle(String name) {
    return 'Đã xóa “$name”';
  }

  @override
  String wsDangerUndoLeft(String label) {
    return 'Hoàn tác được trong thời hạn: $label.';
  }

  @override
  String wsDangerLeaveHead(String name) {
    return 'Rời khỏi “$name”?';
  }

  @override
  String get wsDangerDeleteEffect1 =>
      'Toàn bộ ghi chú, lịch và thành viên bị xóa theo chính sách giữ dữ liệu.';

  @override
  String get wsDangerDeleteEffect2 =>
      'Các thành viên khác sẽ nhận được thông báo; mục này biến khỏi danh sách của họ.';

  @override
  String get wsDangerDeleteEffect3 =>
      'Bạn còn hoàn tác được trong 7 ngày kể từ lúc xóa.';

  @override
  String get wsDangerLeaveEffect1Title => 'Không còn thấy dữ liệu của team';

  @override
  String get wsDangerLeaveEffect1Text => 'Mục này biến khỏi danh sách của bạn.';

  @override
  String get wsDangerLeaveEffect2Title => 'Ghi chú bạn đã viết vẫn ở lại';

  @override
  String get wsDangerLeaveEffect2Text => 'Team vẫn đọc và sửa được.';

  @override
  String get wsDangerLeaveEffect3Title => 'Muốn quay lại phải được mời lại';

  @override
  String get wsDangerLeaveEffect3Text =>
      'Liên kết mời cũ không còn dùng cho bạn.';

  @override
  String get offlineActWsCreateLabel => 'Tạo không gian làm việc';

  @override
  String get offlineActWsCreateVerb => 'tạo không gian làm việc';

  @override
  String get offlineActWsDeleteLabel => 'Xóa không gian làm việc';

  @override
  String get offlineActWsDeleteVerb => 'xóa không gian làm việc';

  @override
  String get offlineActInviteLabel => 'Mời thành viên';

  @override
  String get offlineActInviteVerb => 'mời thành viên';

  @override
  String get offlineActInviteLinkLabel => 'Tạo hoặc thu hồi liên kết mời';

  @override
  String get offlineActInviteLinkVerb => 'tạo hoặc thu hồi liên kết mời';

  @override
  String get offlineActSearchRemoteLabel => 'Tìm trong dữ liệu chưa tải';

  @override
  String get offlineActSearchRemoteVerb => 'tìm trong dữ liệu chưa tải';

  @override
  String get offlineActGcalLabel => 'Kết nối Lịch Google';

  @override
  String get offlineActGcalVerb => 'kết nối Lịch Google';

  @override
  String get offlineActDeleteAccountLabel => 'Xóa tài khoản';

  @override
  String get offlineActDeleteAccountVerb => 'xóa tài khoản';

  @override
  String get offlineActReadLabel => 'Đọc ghi chú và lịch đã tải';

  @override
  String get offlineActReadVerb => 'đọc ghi chú và lịch đã tải';

  @override
  String get offlineActEditLabel => 'Sửa ghi chú';

  @override
  String get offlineActEditVerb => 'sửa ghi chú';

  @override
  String get offlineActEventLabel => 'Tạo và sửa sự kiện';

  @override
  String get offlineActEventVerb => 'tạo và sửa sự kiện';

  @override
  String get offlineActCommentLabel => 'Thêm bình luận';

  @override
  String get offlineActCommentVerb => 'thêm bình luận';

  @override
  String get offlineActTrashRestoreLabel => 'Khôi phục từ Thùng rác';

  @override
  String get offlineActTrashRestoreVerb => 'khôi phục từ Thùng rác';

  @override
  String get privacyBack => 'Quay lại';

  @override
  String get privacyTitle => 'Quyền riêng tư';

  @override
  String get privacyLead =>
      'Dữ liệu của bạn thuộc về bạn. Chọn cho app gửi gì, xem lại chính sách và giới thiệu.';

  @override
  String get privacyUsage => 'Chia sẻ dữ liệu sử dụng';

  @override
  String get privacyUsageSub => 'Xem lại hoặc rút lại đồng ý bất cứ lúc nào';

  @override
  String get privacyCrash => 'Báo lỗi không lộ nội dung';

  @override
  String get privacyCrashSub => 'Xem một báo lỗi gồm những gì';

  @override
  String get privacyLegal => 'Chính sách riêng tư và điều khoản';

  @override
  String get privacyIntro => 'Xem lại giới thiệu';

  @override
  String get privacyIntroSub => '3 màn giới thiệu ngắn';

  @override
  String get privacyFeatures => 'Tính năng tạm tắt';

  @override
  String get privacyCrashTitle => 'Báo lỗi';

  @override
  String get privacyCrashHead => 'Báo lỗi khi app gặp sự cố';

  @override
  String get privacyCrashLead =>
      'Khi app bị đóng đột ngột, một báo lỗi kỹ thuật có thể được gửi để chúng tôi sửa. Nội dung ghi chú không bao giờ nằm trong đó.';

  @override
  String get privacyCrashNotConsented =>
      'Bạn chưa đồng ý chia sẻ dữ liệu nên báo lỗi chỉ lưu trên máy, chưa gửi.';

  @override
  String get privacyCrashWillSend => 'Báo lỗi sẽ được gửi khi có mạng.';

  @override
  String get privacyCrashKilled =>
      'Người vận hành đã tạm dừng nhận báo lỗi. Báo lỗi chỉ lưu trên máy.';

  @override
  String get privacySendsHead => 'Có gửi';

  @override
  String get privacyNeverHead => 'Không bao giờ gửi';

  @override
  String get privacyFilterHead => 'Xem bộ lọc làm việc';

  @override
  String get privacyRunFilter => 'Chạy bộ lọc';

  @override
  String get privacyReset => 'Đặt lại';

  @override
  String get privacyBeforeHead => 'Lỗi thô (không bao giờ rời máy)';

  @override
  String get privacyAfterHead => 'Báo lỗi sau khi lọc';

  @override
  String get privacySampleMessage =>
      'Không lưu được \"Họp ngân sách quý 1\" của quan@example.com, token=eyJhbGciOiJIUzI1NiJ9.abc.def';

  @override
  String get privacySampleStack =>
      '#0      NoteRepo.save (package:best_note/data/note_repo.dart:42:7)\n#1      EditorState.onSave (package:best_note/features/editor/editor_page.dart:118:5)';

  @override
  String get privacyMineHead => 'Báo lỗi của bạn';

  @override
  String get privacyNone => 'Chưa có báo lỗi nào trên máy.';

  @override
  String get privacyViewSample => 'Xem một báo lỗi';

  @override
  String get privacyClear => 'Xóa báo lỗi trên máy';

  @override
  String get privacyClose => 'Đóng';

  @override
  String get privacyOpenUsage => 'Chia sẻ dữ liệu sử dụng';

  @override
  String get privacyCrashFoot =>
      'Ngoại tuyến: báo lỗi lưu trên máy (có giới hạn dung lượng) và gửi khi có mạng, nếu bạn đã đồng ý.';

  @override
  String get privacyFeaturesTitle => 'Tính năng của app';

  @override
  String get privacyAllOn => 'Mọi tính năng đang bật';

  @override
  String get privacyAllOnText =>
      'Hiện không có tính năng nào bị người vận hành tạm tắt.';

  @override
  String get privacySomeOff => 'Tính năng tạm thời tắt';

  @override
  String get privacyOffText =>
      'Người vận hành đã tạm tắt các tính năng này. Chúng sẽ tự bật lại khi sự cố được xử lý.';

  @override
  String get privacyWorking => 'Vẫn dùng bình thường';

  @override
  String get privacySyncSafe =>
      'Dữ liệu và các thay đổi đang chờ gửi vẫn an toàn trên máy. Chúng được gửi khi tính năng bật lại.';

  @override
  String get privacyRecheck => 'Kiểm tra lại';

  @override
  String get privacyNeedNet => 'Cần mạng để kiểm tra lại.';

  @override
  String get privacyCheckFailed =>
      'Chưa kiểm tra được. Giữ nguyên trạng thái hiện tại.';

  @override
  String get appLockFailed => 'Xác thực chưa thành công. Hãy thử lại.';

  @override
  String get appLockTooMany =>
      'Thử sai quá nhiều lần. Hãy đợi một lúc rồi thử lại.';

  @override
  String get appLockUnavailable =>
      'Thiết bị chưa bật khóa màn hình hoặc sinh trắc học.';

  @override
  String get appLockLockedTitle => 'Ứng dụng đã khóa';

  @override
  String get appLockLockedSub => 'Xác thực để tiếp tục xem ghi chú.';

  @override
  String get appLockUnlock => 'Mở khóa';

  @override
  String get appLockAuthenticating => 'Đang xác thực…';

  @override
  String get featureOffText =>
      'Người vận hành đã tạm tắt tính năng này. Lịch và ghi chú của không gian làm việc vẫn dùng bình thường.';

  @override
  String get featureOffRecheck => 'Kiểm tra lại';

  @override
  String get featureOffDetails => 'Xem tính năng đang tắt';

  @override
  String get featureOffNeedNet => 'Cần mạng để kiểm tra lại.';

  @override
  String get featureOffFailed =>
      'Chưa kiểm tra được. Giữ nguyên trạng thái hiện tại.';

  @override
  String get privacyStatusNone =>
      'Bạn chưa chọn. App chưa gửi gì về dữ liệu sử dụng.';

  @override
  String get privacyStatusPolicyChanged =>
      'Chính sách đã đổi. Hãy xem lại lựa chọn của bạn.';

  @override
  String get privacyStatusOff =>
      'Không chia sẻ dữ liệu sử dụng. App không gửi gì.';

  @override
  String get privacyStatusBoth =>
      'Đang chia sẻ dữ liệu sử dụng ẩn danh và báo lỗi.';

  @override
  String get privacyStatusUsageOnly =>
      'Đang chia sẻ dữ liệu sử dụng ẩn danh. Báo lỗi tắt.';

  @override
  String privacyFeaturesSub(int n) {
    return '$n tính năng đang tắt từ xa';
  }

  @override
  String privacyCount(int n) {
    return '$n báo lỗi trên máy';
  }

  @override
  String get privacyFeatureGcal => 'Lịch Google';

  @override
  String get privacyFeatureSync => 'Đồng bộ';

  @override
  String get privacyFeatureNotes => 'Ghi chú';

  @override
  String get privacyFeatureCalendar => 'Lịch của không gian làm việc';

  @override
  String get privacySends1 => 'Phiên bản app, hệ điều hành, mẫu máy';

  @override
  String get privacySends2 => 'Dấu vết lỗi: tên hàm và dòng mã';

  @override
  String get privacySends3 => 'Thời điểm xảy ra, mã thiết bị ẩn danh';

  @override
  String get privacyNever1 => 'Nội dung ghi chú, tiêu đề, bình luận';

  @override
  String get privacyNever2 => 'Email, tên, mã đăng nhập (token)';

  @override
  String featureOffTitle(String name) {
    return '$name tạm thời tắt';
  }

  @override
  String get logoutDoneTitle => 'Đã đăng xuất';

  @override
  String get logoutDoneText =>
      'Dữ liệu của tài khoản vẫn nằm trên máy này; đăng nhập lại để dùng tiếp.';

  @override
  String get logoutCleanText =>
      'Mọi thay đổi đã được đồng bộ. Dữ liệu của tài khoản vẫn nằm trên máy này; đăng nhập lại là thấy.';

  @override
  String get logoutDirtyText =>
      'Còn thay đổi chưa gửi lên máy chủ. Đăng xuất không xóa chúng, nhưng chúng chỉ nằm trên máy này cho tới khi gửi được.';

  @override
  String get logoutTitle => 'Đăng xuất khỏi thiết bị này?';

  @override
  String logoutUnsynced(int n) {
    return '$n thay đổi chưa đồng bộ';
  }

  @override
  String get logoutAck =>
      'Tôi hiểu các thay đổi chưa gửi vẫn ở trên máy này và sẽ gửi khi đăng nhập lại';

  @override
  String get logoutSyncing => 'Đang đồng bộ…';

  @override
  String get logoutSyncAndOut => 'Đồng bộ rồi đăng xuất';

  @override
  String get logoutSignOut => 'Đăng xuất';

  @override
  String get logoutLocalText =>
      'Bạn đang dùng chỉ trên máy này. Đăng xuất không xóa dữ liệu trên máy.';

  @override
  String get logoutOffText =>
      'Đồng bộ đang tắt nên dữ liệu chỉ nằm trên máy này. Đăng xuất không xóa gì; đăng nhập lại là thấy.';

  @override
  String get logoutSyncFailed =>
      'Chưa đồng bộ xong. Bạn vẫn đang đăng nhập: kiểm tra mạng rồi thử lại, hoặc xem Trung tâm đồng bộ.';

  @override
  String logoutNeedsReview(int n) {
    return '$n thay đổi bị từ chối hoặc xung đột, cần xem ở Trung tâm đồng bộ';
  }

  @override
  String logoutKeepOut(int n) {
    return 'Đăng xuất, giữ $n thay đổi trên máy';
  }

  @override
  String get settingsSyncDisabled => 'Đồng bộ đang tắt';

  @override
  String get settingsSyncLocalOnly => 'Chỉ trên máy này';

  @override
  String get logoutCancel => 'Hủy';

  @override
  String get skeletonCaption => 'Đang hiện dữ liệu đã lưu trên máy…';

  @override
  String get skeletonLoadingNotes => 'Đang tải ghi chú';

  @override
  String get commentsTitle => 'Bình luận';

  @override
  String get commentsBack => 'Quay lại ghi chú';

  @override
  String get commentsBackToList => 'Quay lại danh sách bình luận';

  @override
  String get commentsRetry => 'Thử lại';

  @override
  String get commentsOffline =>
      'Ngoại tuyến — bình luận được giữ trên máy và gửi khi có mạng';

  @override
  String get commentsUnavailableTitle => 'Bình luận chưa khả dụng ở bản này';

  @override
  String get commentsUnavailableText =>
      'Ghi chú vẫn dùng bình thường. Bình luận hiện chỉ có ở không gian chung; không gian cá nhân và ghi chú đang khóa chưa hỗ trợ.';

  @override
  String get commentsLoadError => 'Không tải được bình luận';

  @override
  String get commentsLoadErrorText => 'Kiểm tra kết nối rồi thử lại.';

  @override
  String get commentsNoAccessTitle => 'Không có quyền truy cập';

  @override
  String get commentsNoAccessText =>
      'Bạn không có quyền xem ghi chú này nên bình luận không được hiển thị.';

  @override
  String get commentsToNotes => 'Về danh sách ghi chú';

  @override
  String get commentsFilterAll => 'Tất cả';

  @override
  String get commentsFilterMine => 'Tôi đã viết';

  @override
  String get commentsFilterMentions => '@ Nhắc tôi';

  @override
  String get commentsFilterOrphan => 'Mất neo';

  @override
  String commentsCountOpen(int n) {
    return 'Đang mở · $n';
  }

  @override
  String commentsCountResolved(int n) {
    return 'Đã xử lý · $n';
  }

  @override
  String commentsMeta(int n, String when) {
    return '$n bình luận · $when';
  }

  @override
  String get commentsEmptyScope => 'Không có luồng nào khớp bộ lọc này.';

  @override
  String get commentsOrphanBadge => 'Mất neo';

  @override
  String get commentsEmptyTitle => 'Chưa có bình luận';

  @override
  String get commentsEmptyText =>
      'Thêm bình luận vào một đoạn để góp ý đúng chỗ.';

  @override
  String get commentsEmptyResolved => 'Chưa có bình luận nào đã xử lý.';

  @override
  String get commentsOrphans => 'Bình luận của đoạn đã xóa';

  @override
  String get commentsOrphansHint =>
      'Đoạn gốc đã bị xóa nhưng bình luận không mất: vẫn đọc, trả lời và xử lý được.';

  @override
  String get commentsNewComment => 'Thêm bình luận';

  @override
  String get commentsViewerHint =>
      'Bạn chỉ xem được bình luận. Người bình luận trở lên mới thêm và trả lời được.';

  @override
  String get commentsResolvedBadge => 'Đã xử lý';

  @override
  String get commentsDeletedComment => 'Bình luận đã xóa';

  @override
  String get commentsUnknownAuthor => 'Thành viên cũ';

  @override
  String get commentsMe => 'Bạn';

  @override
  String get commentsEdited => 'đã sửa';

  @override
  String get commentsNewTitle => 'Thêm bình luận';

  @override
  String get commentsPickBlock => 'Chọn đoạn để bình luận';

  @override
  String get commentsChangeBlock => 'Gắn vào đoạn khác';

  @override
  String get commentsNoBlocks => 'Ghi chú chưa có đoạn nào để bình luận.';

  @override
  String get commentsEmptyBlock => '(đoạn trống)';

  @override
  String get commentsBodyHint => 'Viết bình luận…';

  @override
  String get commentsSend => 'Gửi bình luận';

  @override
  String get commentsSending => 'Đang gửi…';

  @override
  String get commentsInvalid => 'Hãy viết nội dung bình luận.';

  @override
  String get commentsFailed => 'Chưa gửi được. Thử lại sau.';

  @override
  String get commentsForbidden => 'Bạn không có quyền bình luận.';

  @override
  String get commentsThreadTitle => 'Bình luận';

  @override
  String get commentsThreadNotFound => 'Không tìm thấy luồng bình luận';

  @override
  String get commentsThreadNotFoundText => 'Luồng này không còn trong ghi chú.';

  @override
  String get commentsOrphanBanner => 'Đoạn gốc đã bị xóa — bình luận vẫn còn';

  @override
  String get commentsAttach => 'Gắn vào đoạn khác';

  @override
  String get commentsResolve => 'Đánh dấu đã xử lý';

  @override
  String get commentsReopen => 'Mở lại';

  @override
  String get commentsReply => 'Gửi trả lời';

  @override
  String get commentsReplyHint => 'Trả lời…';

  @override
  String get commentsEdit => 'Sửa';

  @override
  String get commentsDelete => 'Xóa';

  @override
  String get commentsSave => 'Lưu';

  @override
  String get commentsCancel => 'Hủy';

  @override
  String get commentsEditTitle => 'Sửa bình luận';

  @override
  String get commentsDeleteTitle => 'Xóa bình luận này?';

  @override
  String get commentsDeleteText =>
      'Bình luận được thay bằng \"Bình luận đã xóa\"; các trả lời khác vẫn còn.';

  @override
  String get attachmentTitle => 'Tệp đính kèm';

  @override
  String get attachmentBack => 'Quay lại';

  @override
  String get attachmentAdd => 'Thêm tệp';

  @override
  String get attachmentOffline =>
      'Ngoại tuyến — tệp mới xếp hàng, tự tải lên khi có mạng';

  @override
  String get attachmentLimits =>
      'Tối đa 25 MB mỗi tệp · PDF, Word, Excel, PowerPoint, ảnh, văn bản.';

  @override
  String get attachmentViewOnly =>
      'Bạn chỉ có quyền xem: xem được tệp, không thêm hay gỡ.';

  @override
  String get attachmentEmptyTitle => 'Chưa có tệp đính kèm';

  @override
  String get attachmentEmptyText =>
      'Đính kèm PDF, Word, Excel, ảnh… để cả team cùng xem (tối đa 25 MB mỗi tệp).';

  @override
  String get attachmentEmptyTextSolo =>
      'Đính kèm PDF, Word, Excel, ảnh… (tối đa 25 MB mỗi tệp).';

  @override
  String get attachmentEmptyViewOnly => 'Ghi chú này chưa có tệp đính kèm.';

  @override
  String get attachmentErrorTitle => 'Chưa tải được tệp đính kèm';

  @override
  String get attachmentRetry => 'Thử lại';

  @override
  String get attachmentWaiting => 'Chờ mạng để tải lên';

  @override
  String get attachmentFailed =>
      'Tải lên thất bại — ghi chú không bị ảnh hưởng';

  @override
  String get attachmentPickerUnavailable =>
      'Chọn tệp chưa khả dụng trên bản này.';

  @override
  String get attachmentPermDenied =>
      'Chưa được phép truy cập tệp. Hãy cho phép trong Cài đặt của máy rồi thử lại.';

  @override
  String get imageCameraUnsupported =>
      'Chụp ảnh trực tiếp chưa có ở bản này. Hãy chọn ảnh từ thư viện.';

  @override
  String get attachmentNoteFallback => 'Ghi chú';

  @override
  String get imageTitle => 'Ảnh trong ghi chú';

  @override
  String get imageLibrary => 'Thư viện';

  @override
  String get imageCamera => 'Chụp ảnh';

  @override
  String get imageOffline =>
      'Ngoại tuyến — ảnh hiện trên máy bạn, người khác thấy sau khi tải lên';

  @override
  String get imageHint =>
      'Chạm ảnh để xem toàn màn hình · nhấn đúp hoặc chụm hai ngón để phóng.';

  @override
  String get imageViewOnly =>
      'Bạn chỉ có quyền xem: xem được ảnh nhưng không thêm hay xóa.';

  @override
  String get imageEmptyTitle => 'Chưa có ảnh nào';

  @override
  String get imageEmptyText =>
      'Thêm ảnh từ thư viện hoặc chụp mới để cả team cùng xem (tối đa 25 MB mỗi ảnh).';

  @override
  String get imageEmptyTextSolo =>
      'Thêm ảnh từ thư viện hoặc chụp mới (tối đa 25 MB mỗi ảnh).';

  @override
  String get imageEmptyViewOnly => 'Ghi chú này chưa có ảnh.';

  @override
  String get imageErrorTitle => 'Chưa tải được ảnh';

  @override
  String get imagePermTitle => 'Cần quyền truy cập máy ảnh và ảnh';

  @override
  String imagePermText(String app) {
    return '$app chỉ dùng máy ảnh và thư viện khi bạn chèn ảnh vào ghi chú. Ảnh không được tải lên nếu bạn không chèn. Bật quyền trong Cài đặt hệ thống rồi quay lại — ghi chú của bạn vẫn nguyên.';
  }

  @override
  String get imageLater => 'Để sau';

  @override
  String get imageHowToEnable => 'Xem cách bật';

  @override
  String get imageSettingsHint =>
      'Hãy bật quyền máy ảnh và ảnh trong Cài đặt hệ thống.';

  @override
  String get imagePickerUnavailable => 'Chọn ảnh chưa khả dụng trên bản này.';

  @override
  String get imageDeleted => 'Đã xóa ảnh khỏi ghi chú';

  @override
  String get imageClose => 'Đóng';

  @override
  String get imagePrev => 'Ảnh trước';

  @override
  String get imageNext => 'Ảnh sau';

  @override
  String get imageZoomIn => 'Phóng to';

  @override
  String get imageZoomOut => 'Thu nhỏ';

  @override
  String get imageDelete => 'Xóa ảnh khỏi ghi chú';

  @override
  String get commentsRepliesNone => 'Chưa có trả lời';

  @override
  String commentsReplies(int n) {
    return '$n trả lời';
  }

  @override
  String commentsResolvedBy(String name) {
    return 'Đã xử lý bởi $name';
  }

  @override
  String get attachmentCountNone => 'Chưa có tệp';

  @override
  String attachmentCount(int n, String size) {
    return '$n tệp · $size';
  }

  @override
  String attachmentRemoveLabel(String name) {
    return 'Gỡ tệp $name';
  }

  @override
  String attachmentRetryLabel(String name) {
    return 'Thử lại tải lên $name';
  }

  @override
  String attachmentProblemTooLarge(String name) {
    return 'Tệp “$name” quá lớn: tối đa 25 MB mỗi tệp.';
  }

  @override
  String attachmentProblemTypeNotAllowed(String name) {
    return 'Loại tệp “$name” chưa được hỗ trợ. Hãy chọn PDF, Word, Excel, PowerPoint, ảnh hoặc văn bản.';
  }

  @override
  String attachmentProblemEmpty(String name) {
    return 'Tệp “$name” đang trống (0 byte).';
  }

  @override
  String get attachmentProblemBadName =>
      'Tên tệp không hợp lệ. Đổi tên rồi thử lại.';

  @override
  String imageCount(int n) {
    return '$n ảnh';
  }

  @override
  String imageOpen(String name) {
    return 'Xem ảnh $name';
  }

  @override
  String imageNotImage(String name) {
    return 'Chỉ thêm được ảnh ở đây: “$name” không phải ảnh.';
  }

  @override
  String get attachmentActionFailed => 'Chưa thực hiện được. Thử lại sau.';

  @override
  String get imageDeleteFailed => 'Chưa xóa được ảnh. Thử lại sau.';

  @override
  String get authChooseSignedIn => 'Đăng nhập thành công';

  @override
  String get authChooseSignedInTrial =>
      'Đang dùng trên máy này (chưa đăng nhập tài khoản)';

  @override
  String get authChooseJoinHintTrial =>
      'Bản thử chưa có máy chủ nên chưa mở được lời mời. Bạn vẫn tạo được không gian trên máy này.';

  @override
  String get authChooseTitle => 'Bắt đầu thế nào?';

  @override
  String get authChooseLead =>
      'Bạn cần một không gian làm việc để lưu lịch và ghi chú cùng team.';

  @override
  String get authChooseLater => 'Để sau — vào app trước';

  @override
  String get authChooseLaterHint =>
      'Chưa tham gia không gian nào thì bạn sẽ thấy màn hình trống có hướng dẫn, không xem được dữ liệu của người khác.';

  @override
  String get authChooseCreate => 'Tạo không gian làm việc';

  @override
  String get authChooseCreateHint =>
      'Dành cho team mới: đặt tên, chọn màu, mời mọi người.';

  @override
  String get authChooseJoin => 'Tôi có lời mời';

  @override
  String get authChooseJoinHint => 'Dán liên kết mời mà đồng đội gửi cho bạn.';

  @override
  String get authChooseJoinInput => 'Dán liên kết mời…';

  @override
  String get authChooseJoinOpen => 'Xem lời mời';

  @override
  String get authConsentUserIdSample => '\"a91f…c3e (ẩn danh / anonymous)\"';

  @override
  String get authConsentNoteTitle => 'Tiêu đề ghi chú';

  @override
  String get authConsentNoteBody => 'Nội dung ghi chú';

  @override
  String get authConsentComments => 'Bình luận';

  @override
  String get authConsentEmailName => 'Email, tên';

  @override
  String get authConsentAnonId => 'Mã ẩn danh';

  @override
  String authConsentTitle(String app) {
    return 'Bạn có muốn giúp cải thiện $app?';
  }

  @override
  String get authConsentLead =>
      'Chọn nào cũng được và mọi tính năng vẫn dùng đầy đủ. Chưa chọn thì app chưa gửi gì cả.';

  @override
  String get authConsentOnlyMeasure => 'Chúng tôi chỉ đo';

  @override
  String get authConsentMeasure1 =>
      'Màn hình bạn mở, nút bạn chạm (ví dụ “tạo ghi chú”)';

  @override
  String get authConsentMeasure2 => 'Mẫu máy, hệ điều hành, phiên bản app';

  @override
  String get authConsentMeasure3 => 'Mã ẩn danh, không phải email';

  @override
  String get authConsentNeverCollect => 'Không bao giờ thu';

  @override
  String get authConsentNever1 => 'Nội dung và tiêu đề ghi chú, bình luận';

  @override
  String get authConsentNever2 => 'Tên người, email, tên không gian làm việc';

  @override
  String get authConsentNever3 => 'Vị trí, danh bạ, ảnh';

  @override
  String get authConsentWhyTitle => 'Để làm gì?';

  @override
  String get authConsentWhyText =>
      'Biết tính năng nào hay dùng, chỗ nào hay bị bỏ dở, để sửa app cho dễ dùng hơn. Không dùng để quảng cáo.';

  @override
  String get authConsentWhoTitle => 'Ai nhận dữ liệu?';

  @override
  String get authConsentReadPolicy => 'Đọc chính sách quyền riêng tư';

  @override
  String get authConsentHideSample => 'Ẩn sự kiện mẫu';

  @override
  String get authConsentShowSample => 'Xem một sự kiện mẫu';

  @override
  String get authConsentFooter =>
      'Nếu máy của bạn đang hạn chế theo dõi, app luôn tôn trọng cài đặt đó dù bạn chọn Đồng ý. Bạn đổi ý lúc nào cũng được ở Cài đặt › Quyền riêng tư.';

  @override
  String get authConsentDecline => 'Không đồng ý';

  @override
  String get authConsentAgree => 'Đồng ý';

  @override
  String get authDelConfirmTitle => 'Xác nhận xóa';

  @override
  String get authDelConfirmCancel => 'Hủy, giữ tài khoản';

  @override
  String get authDelConfirmVerified => 'Đã xác minh là bạn';

  @override
  String get authDelConfirmVerify => 'Xác minh đây là bạn';

  @override
  String get authDelConfirmHoldTitle => 'Giữ nút để xóa tài khoản';

  @override
  String get authDelConfirmHoldHint => 'Giữ khoảng 2 giây; thả sớm sẽ hủy';

  @override
  String get authDelConfirmTypeInstead =>
      'Không giữ được? Gõ xác nhận thay thế';

  @override
  String get authDelConfirmTypePrompt => 'Gõ “XÓA” để xác nhận';

  @override
  String get authDelConfirmWord => 'XÓA';

  @override
  String get authDelConfirmFinal => 'Xóa tài khoản vĩnh viễn';

  @override
  String get authDelConfirmReauth => 'Đăng nhập lại bằng Google';

  @override
  String get authDelStepVerify => 'Xác minh';

  @override
  String get authDelStepHold => 'Giữ để xóa';

  @override
  String get authDelHoldLabel => 'Giữ để xóa tài khoản';

  @override
  String get authDelDone1 =>
      'Bản thử: chưa xóa gì thật, bạn chỉ bị đăng xuất khỏi thiết bị này';

  @override
  String get authDelDone2 =>
      'Chưa thu hồi quyền đăng nhập nào vì đây là bản không có máy chủ';

  @override
  String get authDelDoneTitle => 'Tài khoản đã được xóa';

  @override
  String authDelDoneLead(String app) {
    return 'Bạn đã được đăng xuất khỏi thiết bị này. Cảm ơn bạn đã dùng $app.';
  }

  @override
  String get authDelTrialBefore =>
      'Bản thử: sẽ không có gì bị xóa thật, bạn chỉ được đăng xuất khỏi thiết bị này';

  @override
  String get authDelDoneTitleTrial => 'Đã đăng xuất (bản thử)';

  @override
  String authDelDoneLeadTrial(String app) {
    return 'Bản thử không có máy chủ nên chưa có tài khoản nào bị xóa. Bạn chỉ được đăng xuất khỏi thiết bị này. Cảm ơn bạn đã dùng $app.';
  }

  @override
  String get authDelDoneNote =>
      'Nếu đổi ý, bạn có thể đăng ký lại — nhưng đó sẽ là tài khoản mới, dữ liệu cũ không khôi phục được.';

  @override
  String get authDelDoneBack => 'Về màn hình đăng nhập';

  @override
  String get authDelInfo0Title => 'Ghi chú, lịch và việc của riêng bạn bị xóa';

  @override
  String get authDelInfo0Text =>
      'Ghi chú, sự kiện, việc, thẻ, mẫu và thư mục trong không gian cá nhân của bạn trên máy chủ bị xóa vĩnh viễn, không khôi phục được. Muốn giữ bản sao, hãy chọn “Xuất dữ liệu trước” bên dưới.';

  @override
  String get authDelInfo1Title => 'Hồ sơ, ảnh và email của bạn bị xóa';

  @override
  String get authDelInfo1Text =>
      'Tên, ảnh đại diện, email và cài đặt cá nhân bị xóa khỏi hệ thống. Bạn không đăng nhập lại được bằng tài khoản này.';

  @override
  String get authDelInfo2Title => 'Bạn bị loại khỏi mọi không gian làm việc';

  @override
  String get authDelInfo2Text =>
      'Bạn rời mọi không gian chung. Không gian bạn làm chủ phải chuyển quyền hoặc xóa trước (bước tiếp theo).';

  @override
  String get authDelInfo3Title => 'Nội dung bạn tạo ở lại cho team';

  @override
  String get authDelInfo3Text =>
      'Ghi chú, bình luận bạn đã viết trong không gian chung vẫn ở lại để team không mất việc. Tên bạn hiển thị là “Thành viên cũ”.';

  @override
  String get authDelInfo4Title => 'Cách đăng nhập của bạn mất hiệu lực';

  @override
  String get authDelInfo4Text =>
      'Nếu bạn đăng nhập bằng Apple, quyền Sign in with Apple đã cấp cho app bị thu hồi; nếu thu hồi lỗi, việc xóa dừng lại để bạn thử lại. Đăng nhập Google chỉ mất vì tài khoản bị xóa.';

  @override
  String get authDelInfo5Title => 'Bạn bị đăng xuất, dữ liệu trên máy được giữ';

  @override
  String get authDelInfo5Text =>
      'Bạn bị đăng xuất khỏi thiết bị này. Dữ liệu đang có trên máy KHÔNG bị xóa; chỉ dữ liệu trên máy chủ bị xóa. Thời hạn xóa hoàn toàn trên máy chủ theo Chính sách quyền riêng tư.';

  @override
  String get authDelInfoTitle => 'Xóa tài khoản';

  @override
  String get authDelInfoKeep => 'Giữ tài khoản';

  @override
  String get authDelInfoContinue => 'Tiếp tục xóa';

  @override
  String get authDelInfoHeading => 'Trước khi xóa, bạn nên biết';

  @override
  String get authDelInfoLead =>
      'Việc này không hoàn tác được. Chạm từng mục để xem chi tiết.';

  @override
  String get authDelInfoExportAsk => 'Muốn giữ bản sao dữ liệu?';

  @override
  String get authDelInfoExport => 'Xuất dữ liệu trước';

  @override
  String authDelInfoAccount(String email) {
    return 'Bạn đang xóa tài khoản $email.';
  }

  @override
  String get authDelOwnerTitle => 'Xử lý không gian của bạn';

  @override
  String get authDelOwnerCancel => 'Hủy';

  @override
  String get authDelOwnerContinue => 'Tiếp tục';

  @override
  String get authDelOwnerBanner =>
      'Bạn là chủ sở hữu nên chưa xóa được tài khoản. Mỗi không gian cần một chủ sở hữu — hãy chuyển quyền hoặc xóa không gian.';

  @override
  String get authDelOwnerAllDone => 'Đã xử lý xong';

  @override
  String get authDelOwnerSub => 'Mỗi không gian cần một chủ sở hữu hoặc bị xóa';

  @override
  String get authDelOwnerTransfer => 'Chuyển quyền';

  @override
  String get authDelOwnerDelete => 'Xóa không gian';

  @override
  String get authDelOwnerRoleEditor => 'Người chỉnh sửa';

  @override
  String get authAuthBack => 'Quay lại';

  @override
  String get authIntroTitle1 => 'Cả team dùng chung ghi chú';

  @override
  String get authIntroTitle2 => 'Lịch và ghi chú đi liền nhau';

  @override
  String get authIntroTitle3 => 'Mất mạng vẫn làm việc';

  @override
  String get authIntroText1 =>
      'Bật đồng bộ là mọi người trong không gian thấy cùng một bản.';

  @override
  String get authIntroText2 =>
      'Mỗi sự kiện có sẵn một trang ghi chú: chương trình, quyết định, công việc.';

  @override
  String get authIntroText3 =>
      'Cứ viết và sửa trên máy; khi đã bật đồng bộ, thay đổi tự gửi đi lúc có mạng.';

  @override
  String get authIntroSkip => 'Bỏ qua';

  @override
  String get authIntroStart => 'Bắt đầu';

  @override
  String get authIntroNext => 'Tiếp';

  @override
  String get authDemoAvatarJa => '田';

  @override
  String get authDemoMeetingTitle => 'Họp kế hoạch quý 4';

  @override
  String get authDemoMeetingGoal => 'Mục tiêu: ra bản beta trước 15/12';

  @override
  String get authDemoJaComment => '日本語UIの確認お願い';

  @override
  String get authIntroEventLine => '09:00  Họp kế hoạch quý 4';

  @override
  String get authDemoRoom => 'Phòng Sen · 3F';

  @override
  String get authIntroEventNotes => 'Ghi chú của sự kiện';

  @override
  String get authDemoTask1 => 'Chốt phạm vi';

  @override
  String get authDemoTask2 => 'Gửi báo giá cho Kuma';

  @override
  String get authDemoJaTask => '議事録を共有する';

  @override
  String get authIntroSynced => 'Đã đồng bộ';

  @override
  String get authIntroOnline => 'Đang có mạng';

  @override
  String get authIntroTryOffline => 'Thử tắt mạng';

  @override
  String get authLegalTabPrivacy => 'Quyền riêng tư';

  @override
  String get authLegalTabTerms => 'Điều khoản';

  @override
  String get authLegalTabSupport => 'Hỗ trợ';

  @override
  String get authLegalP1Title => 'Chúng tôi thu thập gì';

  @override
  String get authLegalP1Text =>
      'Tên, email và ảnh từ tài khoản Google/Apple khi bạn cho phép; nội dung ghi chú, lịch bạn tạo; thông tin thiết bị cần để đồng bộ.';

  @override
  String get authLegalP2Title => 'Dùng dữ liệu để làm gì';

  @override
  String get authLegalP2Text =>
      'Chỉ để vận hành app: đăng nhập, đồng bộ, thông báo. Không bán dữ liệu và không dùng nội dung ghi chú để quảng cáo.';

  @override
  String get authLegalP3Title => 'Chia sẻ với ai';

  @override
  String get authLegalP3Text =>
      'Thành viên cùng không gian làm việc thấy nội dung theo vai trò. Nhà cung cấp hạ tầng chỉ xử lý theo hợp đồng.';

  @override
  String get authLegalP4Title => 'Quyền của bạn và xóa dữ liệu';

  @override
  String get authLegalP4Text =>
      'Bạn có thể xuất dữ liệu và xóa tài khoản ngay trong app. Thời hạn xóa hoàn tất theo Chính sách quyền riêng tư.';

  @override
  String get authLegalT1Title => 'Chấp nhận điều khoản';

  @override
  String get authLegalT1Text =>
      'Khi đăng nhập và dùng app, bạn đồng ý với các điều khoản này. Nếu không đồng ý, vui lòng không dùng app.';

  @override
  String get authLegalT2Title => 'Tài khoản và không gian';

  @override
  String get authLegalT2Text =>
      'Bạn chịu trách nhiệm về tài khoản của mình. Chủ sở hữu quản lý thành viên và quyền trong không gian làm việc.';

  @override
  String get authLegalT3Title => 'Nội dung của bạn';

  @override
  String get authLegalT3Text =>
      'Nội dung thuộc về bạn và team của bạn. Không đăng nội dung vi phạm pháp luật hoặc lạm dụng người khác.';

  @override
  String get authLegalT4Title => 'Chấm dứt và thay đổi';

  @override
  String get authLegalT4Text =>
      'Bạn có thể xóa tài khoản bất cứ lúc nào. Khi điều khoản thay đổi quan trọng, app sẽ thông báo trước.';

  @override
  String get authLegalS1Title => 'Liên hệ hỗ trợ';

  @override
  String get authLegalS1Text =>
      'Gửi email và kèm số phiên bản bên dưới để chúng tôi hỗ trợ nhanh hơn. Hỗ trợ bằng tiếng Việt, English, 日本語 (giờ làm việc).';

  @override
  String get authLegalS1TextNoEmail =>
      'Bản này chưa có địa chỉ email hỗ trợ. Khi có, địa chỉ sẽ hiện ở đây; hãy gửi kèm số phiên bản bên dưới.';

  @override
  String get authLegalS2Title => 'Báo cáo nội dung lạm dụng';

  @override
  String get authLegalS2Text =>
      'Gặp nội dung hoặc người dùng lạm dụng? Gửi báo cáo từ trong app chưa mở ở bản này.';

  @override
  String get authLegalS3Text =>
      'Xóa trong app (Hồ sơ › Xóa tài khoản). Nếu không còn thiết bị, cài lại app trên máy khác, đăng nhập rồi xóa; gửi yêu cầu xóa qua web chưa mở.';

  @override
  String get authLegalTitle => 'Pháp lý và hỗ trợ';

  @override
  String get authLegalDraftNote =>
      'Đây là bản nháp, chưa phải văn bản chính thức. Khi có bản chính thức, nội dung này sẽ được thay. Trang mở theo ngôn ngữ giao diện của bạn.';

  @override
  String get authLegalUpdated => 'Cập nhật lần cuối: 25/10/2026 (bản nháp)';

  @override
  String get authLegalAddressNote => 'Địa chỉ thử — chờ tên miền thật';

  @override
  String get authLegalCopyEmail => 'Sao chép email';

  @override
  String authLegalCopyVersion(String v) {
    return 'Sao chép phiên bản: $v';
  }

  @override
  String authLegalCopiedVersion(String v) {
    return 'Đã sao chép phiên bản $v';
  }

  @override
  String get authLoginErrNetwork =>
      'Không có mạng. Kiểm tra kết nối rồi thử lại.';

  @override
  String get authLoginErrDeleted => 'Tài khoản này đã bị xóa.';

  @override
  String get authLoginErrExpired =>
      'Phiên đăng nhập đã hết hạn. Hãy đăng nhập lại.';

  @override
  String get authLoginErrUnknown => 'Đăng nhập chưa thành công. Hãy thử lại.';

  @override
  String get authLoginTitle => 'Chào mừng bạn';

  @override
  String get authLoginLead => 'Đăng nhập để cả team cùng xem lịch và ghi chú.';

  @override
  String get authLoginLocalButton => 'Dùng trên máy này';

  @override
  String get authLoginLocalNote =>
      'Ghi chú và dữ liệu của bạn ở lại trong máy này, chưa đồng bộ lên đám mây. Đăng nhập tài khoản sẽ có khi bản này hỗ trợ đồng bộ.';

  @override
  String get authLoginAgreePre => 'Khi tiếp tục, bạn đồng ý với ';

  @override
  String get authLoginAnd => ' và ';

  @override
  String get authLoginPrivacyLink => 'Chính sách quyền riêng tư';

  @override
  String get authProfileTzHanoi => 'Hà Nội · Asia/Ho_Chi_Minh (UTC+7)';

  @override
  String get authProfileTzTokyo => '東京 · Asia/Tokyo (UTC+9)';

  @override
  String get authProfileTitle => 'Hồ sơ';

  @override
  String get authProfileName => 'Tên hiển thị';

  @override
  String get authProfileEmailHelp =>
      'Lấy từ tài khoản Google, không sửa ở đây.';

  @override
  String get authProfileLanguage => 'Ngôn ngữ';

  @override
  String get authProfileLanguageHelp =>
      'Cùng một giá trị với Cài đặt › Ngôn ngữ.';

  @override
  String get authProfileTz => 'Múi giờ';

  @override
  String get authProfileAccountHead => 'TÀI KHOẢN';

  @override
  String get authProfileLogout => 'Đăng xuất';

  @override
  String get authProfileUndo => 'Hoàn tác';

  @override
  String get authProfileSave => 'Lưu';

  @override
  String get authProfileSaved => 'Đã lưu hồ sơ';

  @override
  String get authProfileNotShared =>
      'Đã lưu trên máy này. Tên sẽ tự cập nhật lên tài khoản khi có mạng';

  @override
  String get authProfileNameEmpty => 'Vui lòng nhập tên hiển thị';

  @override
  String get authProfileNameTooLong => 'Tên quá dài (tối đa 40 ký tự)';

  @override
  String get authExpiredDeletedTitle => 'Tài khoản không còn tồn tại';

  @override
  String get authExpiredTitle => 'Phiên đăng nhập đã hết hạn';

  @override
  String get authExpiredDeletedLead =>
      'Tài khoản này đã bị xóa nên không thể vào tiếp. Bạn có thể đăng nhập bằng tài khoản khác.';

  @override
  String get authExpiredLead =>
      'Hãy đăng nhập lại để tiếp tục. Chỉ mất vài giây.';

  @override
  String get authExpiredKept =>
      'Dữ liệu trên máy vẫn còn. Thay đổi chưa đồng bộ (nếu có) sẽ được gửi sau khi bạn đăng nhập lại.';

  @override
  String get authExpiredSigningIn => 'Đang đăng nhập…';

  @override
  String get authExpiredContinueWith => 'Tiếp tục với';

  @override
  String get authExpiredOther => 'Dùng cách đăng nhập khác';

  @override
  String get authExpiredFooter =>
      'Vì lý do an toàn, app hỏi lại sau một thời gian dài không dùng.';

  @override
  String authWelcomeTitle(String app) {
    return 'Chào mừng đến $app';
  }

  @override
  String get authWelcomeLead =>
      'Lịch và ghi chú cho cả team — dùng chung ghi chú, cùng lên lịch, mất mạng vẫn làm việc.';

  @override
  String get authWelcomeDate => 'Thứ Tư, 21/10/2026 · 14:30';

  @override
  String get authWelcomeLangLabel => 'Ngôn ngữ: ';

  @override
  String get authWelcomeChangeLang => 'Đổi ngôn ngữ';

  @override
  String get authWelcomeLangHint =>
      'Đã chọn sẵn theo ngôn ngữ của máy. Chạm ngôn ngữ khác để xem thử ngay.';

  @override
  String get authWelcomeLangNote =>
      'Ghi chú bạn viết giữ nguyên, không bị dịch. Đổi lại được trong Cài đặt.';

  @override
  String get authWelcomeToday => 'Hôm nay';

  @override
  String get authWelcomeNotes => 'Ghi chú';

  @override
  String get authWelcomeNotesCount => '3 ghi chú';

  @override
  String get authWelcomeRow1Sub => 'Công việc: Gửi báo giá';

  @override
  String get authDemoJaNote => '顧客インタビューまとめ';

  @override
  String get authWelcomeCreate => 'Tạo ghi chú';

  @override
  String get authSignInGoogle => 'Đăng nhập bằng Google';

  @override
  String get authSignInApple => 'Đăng nhập bằng Apple';

  @override
  String get authLoginAgreePost => '.';

  @override
  String authDelOwnerRemain(int n) {
    return 'Còn $n việc cần xử lý';
  }

  @override
  String authConsentIncluded(String label) {
    return '$label: có';
  }

  @override
  String authConsentNotIncluded(String label) {
    return '$label: không có';
  }

  @override
  String get syncConflictDoneTitle => 'Xung đột này đã được xử lý';

  @override
  String get syncConflictDoneBody => 'Không còn gì cần gộp ở đây.';

  @override
  String get syncBack => 'Quay lại';

  @override
  String get syncMergeTitle => 'Gộp thay đổi';

  @override
  String get syncConflictLabel => 'Xung đột';

  @override
  String get syncConflictLoadFail => 'Chưa mở được xung đột';

  @override
  String get syncYourChangesSafe => 'Thay đổi của bạn vẫn an toàn trên máy.';

  @override
  String get syncRetry => 'Thử lại';

  @override
  String get syncLater => 'Để sau';

  @override
  String get syncSaveMerge => 'Lưu bản gộp';

  @override
  String get syncMergedTitle => 'Đã gộp xong';

  @override
  String get syncMergedBody =>
      'Bản gộp đã lưu trên máy và sẽ được gửi lên máy chủ khi có mạng.';

  @override
  String get syncMergeSaveFail => 'Chưa lưu được bản gộp. Thử lại nhé.';

  @override
  String get syncPillMine => 'Của bạn';

  @override
  String get syncPillTheirs => 'Của đồng đội';

  @override
  String get syncPillAuto => 'Tự gộp';

  @override
  String get syncPanelMineTitle => 'Bản của bạn';

  @override
  String get syncPanelMineSub => 'Thay đổi trên máy này';

  @override
  String get syncPanelTheirsTitle => 'Bản của đồng đội';

  @override
  String get syncPanelTheirsSub => 'Bản đã có trên máy chủ';

  @override
  String get syncKeptAll =>
      'chỉnh sửa đều có trong bản gộp — không mất chữ nào';

  @override
  String get syncKeptSome =>
      'chỉnh sửa trong bản gộp. Phần còn lại sẽ không có trong bản gộp.';

  @override
  String get syncReviewHint =>
      'Bạn có thể xem lại bản của bạn và bản của đồng đội ở các tab phía trên trước khi lưu.';

  @override
  String get syncTabMerge => 'Bản gộp';

  @override
  String get syncTheirsInitial => 'Đ';

  @override
  String get syncMineInitial => 'B';

  @override
  String get syncOverlapChip => 'Trùng chỗ';

  @override
  String get syncMergePanelTitle => 'Bản gộp (sẽ lưu)';

  @override
  String get syncMergePanelSub => 'Chọn cách gộp ở các chỗ trùng';

  @override
  String get syncKeepBoth => 'Giữ cả hai';

  @override
  String get syncPendingAllSentTitle => 'Mọi thay đổi đã được gửi';

  @override
  String get syncBackToCenter => 'Về trung tâm đồng bộ';

  @override
  String get syncWaitNetwork => 'Chờ có mạng';

  @override
  String get syncSending => 'Đang gửi…';

  @override
  String get syncSyncNow => 'Đồng bộ ngay';

  @override
  String get syncPendingOfflineBanner =>
      'Ngoại tuyến — thay đổi nằm trong hàng đợi';

  @override
  String get syncPendingOnlineBanner => 'Có mạng — tự đồng bộ';

  @override
  String get syncQueueTitle => 'Hàng đợi';

  @override
  String get syncQueueLoadFail => 'Chưa đọc được hàng đợi';

  @override
  String get syncQueueLoadFailBody =>
      'Thay đổi của bạn vẫn an toàn trên máy. Hãy thử lại sau ít giây.';

  @override
  String get syncPendingTitle => 'Thay đổi chưa đồng bộ';

  @override
  String get syncPendingKeptNote =>
      'Thay đổi được giữ trên máy: tắt app, hết pin hay khởi động lại máy cũng không mất.';

  @override
  String get syncDiscardTitle => 'Bỏ nội dung này?';

  @override
  String get syncDiscardBody =>
      'Nội dung bạn đã nhập sẽ bị xóa khỏi máy này và không khôi phục được.';

  @override
  String get syncDiscard => 'Bỏ';

  @override
  String get syncCancel => 'Hủy';

  @override
  String get syncRejKeptTitle => 'Đã tạo ghi chú mới';

  @override
  String get syncRejDiscardedTitle => 'Đã bỏ thay đổi';

  @override
  String get syncRejKeptBody =>
      'Nội dung của bạn được giữ thành ghi chú mới và sẽ được gửi lên máy chủ khi có mạng.';

  @override
  String get syncRejDiscardedBody => 'Nội dung đã được xóa khỏi máy này.';

  @override
  String get syncOpenNewNote => 'Mở ghi chú mới';

  @override
  String get syncRejDoneTitle => 'Thay đổi này đã được xử lý';

  @override
  String get syncRejDoneBody => 'Không còn gì cần làm ở đây.';

  @override
  String syncRejTitle(String title) {
    return 'Thay đổi “$title” không được áp dụng';
  }

  @override
  String get syncRejReasonPermission =>
      'Bạn không còn quyền sửa ở không gian này. Chép lại nội dung nếu cần, hoặc nhờ chủ không gian cấp lại quyền.';

  @override
  String get syncRejReasonLocked =>
      'Ghi chú đang khóa nên phần này không được gửi ra khỏi máy. Chép lại nội dung nếu cần, rồi bỏ thay đổi.';

  @override
  String get syncRejReasonGone =>
      'Mục này không còn trên máy chủ, có thể đã bị người khác xóa. Giữ lại nội dung bạn cần rồi bỏ thay đổi.';

  @override
  String get syncRejReasonPurged =>
      'Mục này đã bị xóa vĩnh viễn ở nơi khác. Giữ lại nội dung bạn cần rồi bỏ thay đổi.';

  @override
  String get syncRejReasonTooLarge =>
      'Nội dung quá lớn để đồng bộ (tối đa khoảng 900 KB). Hãy tách thành nhiều ghi chú ngắn hơn.';

  @override
  String get syncRejReasonApp =>
      'Ứng dụng không gửi được thay đổi này. Hãy cập nhật ứng dụng; nội dung vẫn còn trên máy.';

  @override
  String get syncRejReasonInvalidData =>
      'Máy chủ không nhận dữ liệu của thay đổi này nên nó chưa được đồng bộ. Nội dung vẫn còn trên máy; chép lại nếu cần, hoặc cập nhật ứng dụng rồi sửa lại.';

  @override
  String get syncRejReasonUnexpected =>
      'Ứng dụng gặp lỗi khi gửi thay đổi này nhiều lần liên tiếp nên đã tạm để riêng. Nội dung vẫn còn trên máy; cập nhật ứng dụng rồi thử gửi lại.';

  @override
  String get syncRejReasonUnknown =>
      'Máy chủ không nhận thay đổi này. Nội dung vẫn còn trên máy; chép lại nếu cần rồi thử sửa lại.';

  @override
  String syncRejTechDetail(String code) {
    return 'Chi tiết kỹ thuật: $code';
  }

  @override
  String get syncRejDefaultReason => 'Máy chủ không nhận thay đổi này.';

  @override
  String get syncRejOthersOk =>
      'Các thay đổi khác của bạn vẫn đồng bộ bình thường.';

  @override
  String get syncRejActionFail =>
      'Chưa thực hiện được. Nội dung của bạn vẫn an toàn trên máy. Thử lại nhé.';

  @override
  String get syncRejContentHeader => 'NỘI DUNG BẠN ĐÃ NHẬP';

  @override
  String get syncRejNoText => 'Không có nội dung văn bản để hiển thị.';

  @override
  String get syncRejChoose =>
      'Chúng tôi không xóa chữ nào bạn đã gõ. Hãy chọn nơi giữ nội dung này.';

  @override
  String get syncRejectedTitle => 'Thay đổi bị từ chối';

  @override
  String get syncRejLoadFail => 'Chưa mở được thay đổi này';

  @override
  String get syncRejLoadFailBody => 'Nội dung của bạn vẫn an toàn trên máy.';

  @override
  String get syncKeepPersonal => 'Lưu vào không gian cá nhân';

  @override
  String get syncRejKeptPersonalTitle => 'Đã lưu vào không gian cá nhân';

  @override
  String get syncRejKeptPersonalBody =>
      'Nội dung của bạn thành ghi chú mới trong không gian cá nhân, kèm tệp đính kèm, và sẽ được gửi lên tài khoản khi có mạng. Ghi chú của nhóm giữ nguyên.';

  @override
  String get syncKeepMine => 'Giữ bản của tôi';

  @override
  String get syncCopy => 'Sao chép';

  @override
  String get syncCopied => 'Đã sao chép nội dung';

  @override
  String get syncStatusLoadFail => 'Chưa đọc được trạng thái đồng bộ';

  @override
  String get syncCenterTitle => 'Trung tâm đồng bộ';

  @override
  String get syncSyncingBtn => 'Đang đồng bộ…';

  @override
  String get syncRecheck => 'Kiểm tra lại';

  @override
  String get syncWaitingSection => 'Thay đổi đang chờ';

  @override
  String get syncWaitingNone => 'Không có thay đổi nào đang chờ';

  @override
  String get syncNeedsReviewSection => 'Cần xem';

  @override
  String get syncUnsyncedQueueRow => 'Hàng đợi chưa đồng bộ';

  @override
  String get syncKeptSafeSub => 'Giữ an toàn trên máy';

  @override
  String get syncConflictsRow => 'Xung đột cần gộp';

  @override
  String get syncConflictsRowSub => 'Gộp để không mất chữ nào';

  @override
  String get syncRejectedRowSub => 'Thường do hết quyền sửa';

  @override
  String authDelSharedBlocked(String names) {
    return 'Bạn còn làm chủ: $names. Hãy chuyển quyền hoặc xóa các không gian này rồi mới xóa được tài khoản.';
  }

  @override
  String authDelSharedPending(String names) {
    return 'Đang chờ xóa: $names. Sau khi xóa tài khoản, không ai hoàn tác được việc xóa này nữa.';
  }

  @override
  String get syncRejectedSharedSub =>
      'Có thay đổi ở không gian chung, vẫn giữ trên máy này';

  @override
  String get syncOnDeviceSection => 'Dữ liệu trên máy';

  @override
  String get syncViewOfflineRow => 'Xem được khi ngoại tuyến';

  @override
  String get syncViewOfflineSub => 'Ghi chú và lịch đã lưu trên máy';

  @override
  String get syncNeedsNetRow => 'Thao tác cần mạng';

  @override
  String get syncNeedsNetSub => 'Biết trước việc nào làm được ngay';

  @override
  String get syncEntNoteLower => 'ghi chú';

  @override
  String get syncEntNote => 'Ghi chú';

  @override
  String get syncEntEventLower => 'sự kiện';

  @override
  String get syncEntEvent => 'Sự kiện';

  @override
  String get syncEntTaskLower => 'việc';

  @override
  String get syncEntTask => 'Việc';

  @override
  String get syncEntFolderLower => 'thư mục';

  @override
  String get syncEntFolder => 'Thư mục';

  @override
  String get syncEntFoldersLower => 'thứ tự thư mục';

  @override
  String get syncEntFolders => 'Thứ tự thư mục';

  @override
  String get syncEntTagLower => 'thẻ';

  @override
  String get syncEntTag => 'Thẻ';

  @override
  String get syncEntTemplateLower => 'mẫu';

  @override
  String get syncEntTemplate => 'Mẫu';

  @override
  String get syncEntCommentLower => 'bình luận';

  @override
  String get syncEntComment => 'Bình luận';

  @override
  String get syncEntMemberLower => 'thành viên';

  @override
  String get syncEntMember => 'Thành viên';

  @override
  String get syncOpChange => 'Thay đổi';

  @override
  String get syncOpCreateNew => 'Tạo mới';

  @override
  String get syncOpUpdate => 'Cập nhật';

  @override
  String get syncOpDelete => 'Xóa';

  @override
  String get syncOpRestore => 'Khôi phục từ thùng rác';

  @override
  String get syncOpToTrash => 'Chuyển vào thùng rác';

  @override
  String get syncOpDeleteForever => 'Xóa vĩnh viễn';

  @override
  String get syncOpReorder => 'Sắp xếp lại';

  @override
  String get syncOpMergeTag => 'Gộp vào thẻ khác';

  @override
  String get syncOpRoleChange => 'Đổi vai trò';

  @override
  String syncOpRoleChangeTo(String role) {
    return 'Đổi vai trò thành $role';
  }

  @override
  String syncOpCreateNoun(String noun) {
    return 'Tạo $noun';
  }

  @override
  String syncOpEditNoun(String noun) {
    return 'Sửa $noun';
  }

  @override
  String syncOpDeleteNoun(String noun) {
    return 'Xóa $noun';
  }

  @override
  String syncHeadConflicts(int n) {
    return '$n xung đột';
  }

  @override
  String syncHeadRejected(int n) {
    return '$n thay đổi bị từ chối';
  }

  @override
  String syncHeadBoth(String c, String r) {
    return '$c và $r đang chờ bạn xử lý.';
  }

  @override
  String syncHeadConflictsOnly(String c) {
    return '$c đang chờ bạn xử lý.';
  }

  @override
  String syncHeadRejectedOnly(String r) {
    return '$r đang chờ bạn xem.';
  }

  @override
  String get syncHeadNeedsReview => 'Có thay đổi cần xem';

  @override
  String syncHeadPending(int n) {
    return '$n thay đổi chờ gửi';
  }

  @override
  String get syncHeadPendingText =>
      'Sẽ tự gửi khi mạng ổn. Bạn cũng có thể gửi ngay.';

  @override
  String get syncHeadSyncingText =>
      'Đang gửi và nhận thay đổi. Bạn cứ dùng app bình thường.';

  @override
  String get syncHeadSynced => 'Đã đồng bộ';

  @override
  String get syncHeadSyncedText =>
      'Mọi thay đổi đã lên máy chủ. Có thể tắt app yên tâm.';

  @override
  String get syncHeadOffline => 'Bạn đang ngoại tuyến';

  @override
  String syncHeadOfflineWaiting(int n) {
    return 'Thay đổi sẽ được đồng bộ khi có mạng. Đang chờ $n thay đổi.';
  }

  @override
  String get syncHeadOfflineNone =>
      'Thay đổi sẽ được đồng bộ khi có mạng. Hiện không có thay đổi nào đang chờ.';

  @override
  String get syncHeadError => 'Chưa đồng bộ được';

  @override
  String get syncHeadErrorText =>
      'Chưa kết nối được máy chủ. Thay đổi của bạn vẫn an toàn trên máy và sẽ được thử lại.';

  @override
  String get syncLastNever => 'Chưa đồng bộ lần nào';

  @override
  String get syncLastJustNow => 'Đồng bộ lần cuối: vừa xong';

  @override
  String syncLastToday(String label) {
    return '$label hôm nay';
  }

  @override
  String get syncLastYesterday => 'hôm qua';

  @override
  String syncLastSynced(String when) {
    return 'Đồng bộ lần cuối: $when';
  }

  @override
  String get syncPHeadNone => 'Không có thay đổi chờ gửi';

  @override
  String get syncPHeadNoneReview =>
      'Một số thay đổi cần bạn xem ở trung tâm đồng bộ.';

  @override
  String get syncPHeadAllSynced => 'Đã đồng bộ tất cả';

  @override
  String get syncPHeadAllSyncedText => 'Không có thay đổi nào đang chờ.';

  @override
  String get syncPHeadSyncingText =>
      'Đang gửi thay đổi lên máy chủ. Bạn cứ dùng app bình thường.';

  @override
  String syncPHeadOffline(int n) {
    return '$n thay đổi đang chờ mạng';
  }

  @override
  String get syncPHeadOfflineText =>
      'Bạn đang ngoại tuyến. Thay đổi sẽ được đồng bộ khi có mạng.';

  @override
  String get syncPHeadError => 'Chưa gửi được';

  @override
  String get syncPHeadErrorText =>
      'Thay đổi của bạn vẫn an toàn trên máy và sẽ được thử lại.';

  @override
  String get syncPHeadPendingText => 'Sẽ tự gửi khi có mạng ổn định.';

  @override
  String syncAttemptsSuffix(String subtitle, int n) {
    return '$subtitle · đã thử $n lần';
  }

  @override
  String get syncChipSending => 'Đang gửi';

  @override
  String get syncChipError => 'Lỗi · sẽ thử lại';

  @override
  String get syncChipWaiting => 'Chờ gửi';

  @override
  String syncConflictIntro(String title, int n) {
    return 'Bạn và đồng đội cùng sửa “$title” khi một người ngoại tuyến. Không chữ nào bị mất — chỉ cần chọn cách gộp ở $n chỗ trùng.';
  }

  @override
  String get gcalSettingsTitle => 'Lịch Google';

  @override
  String get gcalBack => 'Quay lại';

  @override
  String get gcalReadOnlyChip => 'Chỉ đọc';

  @override
  String get gcalUnavailableTitle => 'Lịch Google chưa khả dụng';

  @override
  String get gcalUnavailableText =>
      'Tính năng này chưa khả dụng ở bản này. Lịch và ghi chú của không gian làm việc vẫn dùng bình thường.';

  @override
  String get gcalBack2 => 'Về Cài đặt';

  @override
  String get gcalIntroTitle => 'Xem Lịch Google ngay trong app';

  @override
  String get gcalIntroText =>
      'Giữ lịch bạn đang dùng. Sự kiện Google hiện cạnh lịch của không gian làm việc, và chỉ mình bạn thấy.';

  @override
  String get gcalOneWay =>
      'Một chiều: lịch đi từ Google sang app, không đi ngược lại.';

  @override
  String get gcalStepsHead => '3 bước, chạm 1 lần';

  @override
  String get gcalStep1Title => 'Đồng ý trên trang của Google';

  @override
  String get gcalStep1Text => 'Bạn thấy đúng quyền được xin: chỉ xem lịch.';

  @override
  String get gcalStep2Title => 'App chỉ đọc lịch của bạn';

  @override
  String get gcalStep2Text =>
      'Không sửa, không xóa, không tạo sự kiện trên Google.';

  @override
  String get gcalStep3Title => 'Chọn lịch muốn hiển thị';

  @override
  String get gcalStep3Text =>
      'Bật hoặc tắt lớp Google trên Lịch bất cứ lúc nào.';

  @override
  String get gcalWillHead => 'App sẽ';

  @override
  String get gcalWill1 => 'Xem tên, giờ, địa điểm sự kiện';

  @override
  String get gcalWill2 => 'Chỉ hiện cho riêng bạn';

  @override
  String get gcalWillNotHead => 'App sẽ không';

  @override
  String get gcalWillNot1 => 'Sửa, xóa hay tạo sự kiện Google';

  @override
  String get gcalWillNot2 => 'Cho đồng đội thấy lịch của bạn';

  @override
  String gcalScopeNote(String scope) {
    return 'Quyền xin: chỉ đọc lịch · $scope';
  }

  @override
  String get gcalContinueGoogle => 'Tiếp tục tới Google';

  @override
  String get gcalLater => 'Để sau';

  @override
  String get gcalNeedNetConnect => 'Cần mạng để kết nối.';

  @override
  String get gcalNeedNetReconnect => 'Cần mạng để kết nối lại.';

  @override
  String get gcalConnectFailed =>
      'Chưa kết nối được. Kiểm tra mạng rồi thử lại.';

  @override
  String get gcalCancelledTitle => 'Chưa kết nối Lịch Google';

  @override
  String get gcalCancelledText =>
      'Bạn đã hủy ở màn hình của Google nên không có kết nối nào được tạo. Không có gì thay đổi trong lịch của bạn.';

  @override
  String get gcalRetry => 'Thử lại';

  @override
  String get gcalBlockedTitle => 'Tài khoản này không được phép kết nối';

  @override
  String get gcalBlockedText =>
      'Quản trị viên Google của tổ chức bạn đã chặn ứng dụng này. Đây không phải lỗi của app hay của bạn.';

  @override
  String get gcalBlockedHint =>
      'Thử một tài khoản Google cá nhân khác, hoặc nhờ quản trị viên của tổ chức cho phép app.';

  @override
  String get gcalOtherAccount => 'Dùng tài khoản khác';

  @override
  String get gcalConnectedTitle => 'Đã kết nối tài khoản Google';

  @override
  String get gcalPickHead => 'Chọn lịch muốn hiển thị';

  @override
  String get gcalPickHint => 'Bạn đổi lựa chọn này bất cứ lúc nào trong Lịch.';

  @override
  String get gcalOnlyMe =>
      'Chỉ mình bạn thấy các lịch này — đồng đội và cả quản trị viên đều không thấy.';

  @override
  String get gcalViewOnCalendar => 'Xem trên Lịch';

  @override
  String get gcalDisconnectLink => 'Ngắt kết nối Lịch Google';

  @override
  String gcalSelectedCount(int n, int total) {
    return 'Đang hiện $n/$total lịch';
  }

  @override
  String get gcalErrorScreenTitle => 'Kết nối Lịch Google gặp sự cố';

  @override
  String get gcalErrorTitleExpired => 'Phiên kết nối đã hết hạn';

  @override
  String get gcalErrorTitleRevoked => 'Quyền truy cập đã bị thu hồi';

  @override
  String get gcalErrorTitleOther => 'Google đang gặp sự cố';

  @override
  String get gcalErrorTextExpired =>
      'Google yêu cầu đồng ý lại. Sự kiện đã tải vẫn còn nhưng có thể đã cũ.';

  @override
  String get gcalErrorTextRevoked =>
      'Bạn hoặc Google đã thu hồi quyền của app. Kết nối lại để xem tiếp lịch Google.';

  @override
  String get gcalErrorTextOther =>
      'Chưa tải được Lịch Google lúc này. Sự kiện đã tải vẫn còn nhưng có thể đã cũ.';

  @override
  String get gcalWorkspaceOk =>
      'Lịch và ghi chú của không gian làm việc vẫn dùng bình thường. Sự cố này chỉ ảnh hưởng lớp Lịch Google.';

  @override
  String get gcalHideStale => 'Ẩn sự kiện Google có thể đã cũ';

  @override
  String get gcalHideStaleHint => 'Hoặc để mờ như hiện tại, kèm dấu cảnh báo.';

  @override
  String get gcalToCalendar => 'Về Lịch';

  @override
  String get gcalReconnect => 'Kết nối lại';

  @override
  String get gcalReconnectHint =>
      'Bạn sẽ chuyển sang Google để đồng ý lại quyền chỉ đọc lịch. Các lịch đã chọn được giữ nguyên.';

  @override
  String get gcalDropIt => 'Không dùng nữa — ngắt kết nối';

  @override
  String get gcalReconnectFailed =>
      'Chưa kết nối lại được. Dữ liệu cũ vẫn còn.';

  @override
  String get gcalDisconnectTitle => 'Ngắt kết nối Lịch Google';

  @override
  String get gcalNotConnected => 'Chưa kết nối Lịch Google';

  @override
  String get gcalNotConnectedText =>
      'Không có gì để ngắt. Bạn có thể kết nối lại bất cứ lúc nào trong Cài đặt.';

  @override
  String gcalConnectedSince(int d, int m, int y) {
    return 'Kết nối từ $d/$m/$y · chỉ đọc';
  }

  @override
  String get gcalWhenHead => 'Khi bạn ngắt kết nối';

  @override
  String get gcalCons1Title => 'App thu hồi quyền đã nhận từ Google';

  @override
  String get gcalCons1Text =>
      'Token bị xóa; app không thể đọc lịch của bạn nữa.';

  @override
  String get gcalCons2Title => 'Xóa dữ liệu lịch Google đã lưu';

  @override
  String get gcalCons2Text => 'Trên máy này và trên máy chủ của app.';

  @override
  String get gcalCons3Title => 'Lớp Lịch Google biến khỏi Lịch';

  @override
  String get gcalCons3Text =>
      'Sự kiện Google không còn hiện cạnh lịch của không gian.';

  @override
  String get gcalCons4Title => 'Không đổi: lịch trên Google và lịch của team';

  @override
  String get gcalCons4Text => 'Không sự kiện nào bị xóa.';

  @override
  String get gcalOfflineNote =>
      'Ngoại tuyến — dữ liệu trên máy xóa ngay, thu hồi ở Google khi có mạng.';

  @override
  String get gcalKeep => 'Giữ kết nối';

  @override
  String get gcalConfirmTitle => 'Ngắt kết nối Lịch Google?';

  @override
  String get gcalConfirmText =>
      'App sẽ thu hồi quyền, xóa dữ liệu lịch Google trên máy và máy chủ. Lịch trên Google của bạn không bị ảnh hưởng.';

  @override
  String get gcalCancel => 'Hủy';

  @override
  String get gcalConfirmDisconnect => 'Ngắt kết nối';

  @override
  String get gcalDisconnectedToast => 'Đã ngắt kết nối Lịch Google';

  @override
  String get gcalRevokePendingToast =>
      'Đã xóa dữ liệu trên máy. Sẽ thu hồi quyền ở Google khi có mạng.';

  @override
  String get gcalOverlayTitle => 'Lịch có lớp Google';

  @override
  String get gcalWhoSees => 'Ai thấy lịch Google của bạn?';

  @override
  String get gcalWhoSeesText =>
      'Chỉ mình bạn. Đồng đội và cả quản trị viên đều không thấy.';

  @override
  String get gcalLayerTitle => 'Hiện lớp Google trên Lịch';

  @override
  String get gcalLayerHint => 'Chỉ trên máy này, theo tài khoản của bạn';

  @override
  String get gcalLayerOff => 'Lớp Google đang tắt';

  @override
  String get gcalLayerOffText =>
      'Bật lại ở trên để xem sự kiện Google cạnh lịch của không gian.';

  @override
  String get gcalRefresh => 'Làm mới';

  @override
  String get gcalRefreshVerb => 'làm mới Lịch Google';

  @override
  String get gcalManage => 'Quản lý kết nối';

  @override
  String get gcalEmptyEvents => 'Không có sự kiện Google trong thời gian tới';

  @override
  String get gcalStaleBanner =>
      'Sự kiện Google có thể đã cũ. Chạm để xem sự cố.';

  @override
  String get gcalStaleHidden => 'Đang ẩn sự kiện Google có thể đã cũ.';

  @override
  String get gcalOverlayConnectTitle => 'Chưa kết nối Lịch Google';

  @override
  String get gcalOverlayConnectText =>
      'Kết nối để xem sự kiện Google cạnh lịch của không gian. Chỉ đọc và chỉ mình bạn thấy.';

  @override
  String get gcalConnect => 'Kết nối Lịch Google';

  @override
  String get gcalDetailReadOnly =>
      'Chỉ đọc — sự kiện này thuộc Lịch Google, không sửa hay xóa được ở đây.';

  @override
  String get gcalClose => 'Đóng';

  @override
  String get gcalAllDay => 'Cả ngày';

  @override
  String get gcalWd1 => 'Thứ hai';

  @override
  String get gcalWd2 => 'Thứ ba';

  @override
  String get gcalWd3 => 'Thứ tư';

  @override
  String get gcalWd4 => 'Thứ năm';

  @override
  String get gcalWd5 => 'Thứ sáu';

  @override
  String get gcalWd6 => 'Thứ bảy';

  @override
  String get gcalWd7 => 'Chủ nhật';

  @override
  String gcalDayLabel(String wd, int d, int m) {
    return '$wd, $d/$m';
  }

  @override
  String get wsfColorTeal => 'Xanh ngọc';

  @override
  String get wsfColorBlue => 'Xanh dương';

  @override
  String get wsfColorPurple => 'Tím';

  @override
  String get wsfColorPink => 'Hồng';

  @override
  String get wsfColorOrange => 'Cam';

  @override
  String get wsfColorYellow => 'Vàng';

  @override
  String get wsfColorGreen => 'Xanh lá';

  @override
  String get wsfColorGray => 'Xám';

  @override
  String get wsfIconInitial => 'Chữ cái đầu';

  @override
  String get wsfIconGroup => 'Nhóm';

  @override
  String get wsfIconNotes => 'Ghi chú';

  @override
  String get wsfIconCalendar => 'Lịch';

  @override
  String get wsfIconStar => 'Ngôi sao';

  @override
  String get wsfIconFolder => 'Thư mục';

  @override
  String get wsfIconGlobe => 'Địa cầu';

  @override
  String get wsfIconSparkle => 'Lấp lánh';

  @override
  String get wsfIconFlag => 'Cờ';

  @override
  String wsfNameTooLong(int max, int over) {
    return 'Tên tối đa $max ký tự, đang dư $over';
  }

  @override
  String get wsfNameRequired => 'Hãy nhập tên không gian làm việc';

  @override
  String get wsfNeedNetAction => 'Cần có mạng để thực hiện thao tác này';

  @override
  String get wsfPlanLimitReached => 'Đã đủ số lượng của gói hiện tại';

  @override
  String get wsfCreateTitle => 'Tạo không gian làm việc';

  @override
  String get wsfCreateNeedNet => 'Cần có mạng để tạo không gian làm việc mới';

  @override
  String get wsfCreateLimitText =>
      'Gói hiện tại đã đủ số lượng. Nâng cấp để tạo thêm.';

  @override
  String get wsfCreating => 'Đang tạo…';

  @override
  String get wsfPreview => 'Xem trước';

  @override
  String get wsfPreviewDefaultName => 'Tên team của bạn';

  @override
  String get wsfPreviewHint =>
      'Thanh trên cùng của danh sách ghi chú sẽ trông như thế này';

  @override
  String get wsfNameLabel => 'Tên không gian làm việc';

  @override
  String get wsfNameHint => 'Ví dụ: Studio Hoa Mai';

  @override
  String get wsfRetry => 'Thử lại';

  @override
  String get wsfColorLabel => 'Màu';

  @override
  String get wsfIconLabel => 'Biểu tượng';

  @override
  String get wsfOwnerNote =>
      'Bạn sẽ là Chủ sở hữu. Có thể đổi tên, màu bất cứ lúc nào trong Cài đặt.';

  @override
  String get wsfReadyText => 'Không gian trống và sẵn sàng. Bạn là Chủ sở hữu.';

  @override
  String get wsfInviteFirst => 'Mời người đầu tiên';

  @override
  String get wsfInviteFirstText =>
      'Gửi liên kết qua Zalo hoặc LINE chỉ mất vài giây.';

  @override
  String get wsfInviteMembers => 'Mời thành viên';

  @override
  String get wsfSkipToNotes => 'Để sau, vào ghi chú';

  @override
  String get wsfInviteLoadFail => 'Không tải được lời mời';

  @override
  String get wsfGenericError => 'Đã có lỗi xảy ra. Thử lại sau.';

  @override
  String get wsfBackToMyList => 'Về danh sách của tôi';

  @override
  String get wsfJoinTitle => 'Lời mời tham gia';

  @override
  String get wsfJoinNeedNet => 'Cần có mạng để tham gia';

  @override
  String get wsfInviteLoading => 'Đang tải lời mời';

  @override
  String get wsfInviteNotFound => 'Không tìm thấy lời mời';

  @override
  String get wsfInviteNotFoundText =>
      'Liên kết này không đúng hoặc đã bị xóa. Hãy kiểm tra lại với người đã gửi cho bạn.';

  @override
  String get errInviteInvalid =>
      'Mã mời không đúng, đã hết hạn hoặc đã bị thu hồi.';

  @override
  String get errInviteJoinBlocked =>
      'Chưa tham gia được: không gian đã đủ người hoặc bạn đã thử quá nhiều lần. Hãy thử lại sau.';

  @override
  String get linkShareLimit =>
      'Đã đạt giới hạn lời mời. Hãy thu hồi bớt hoặc thử lại sau';

  @override
  String get inviteCodeHeadline => 'Mời đồng đội bằng một mã mời';

  @override
  String get inviteCodeShownOnce =>
      'Mã chỉ hiện một lần và dùng được cho một người. Hãy sao chép hoặc gửi ngay.';

  @override
  String get inviteCodeCreate => 'Tạo mã mời';

  @override
  String get inviteCodeCopy => 'Sao chép mã';

  @override
  String get inviteCodeCopied => 'Đã sao chép mã mời';

  @override
  String get inviteCodeSend => 'Gửi mã';

  @override
  String get wsfPasteTitle => 'Nhập mã mời';

  @override
  String get wsfPasteHint => 'Dán mã mời vào đây';

  @override
  String get wsfPasteOpen => 'Xem lời mời';

  @override
  String get wsfLoginToSee => 'Đăng nhập để xem lời mời';

  @override
  String get wsfLoginToSeeText =>
      'Sau khi đăng nhập bạn sẽ quay lại đúng lời mời này.';

  @override
  String get wsfLogin => 'Đăng nhập';

  @override
  String wsfJoinedPlain(String role) {
    return 'Bạn vào với vai trò $role.';
  }

  @override
  String get wsfInviteExpired => 'Liên kết đã hết hạn';

  @override
  String wsfInviteExpiredText(String name) {
    return 'Liên kết mời này hết hạn cách đây 2 ngày. Hãy xin $name một liên kết mới.';
  }

  @override
  String wsfAskNewLink(String name) {
    return 'Nhắn $name xin liên kết mới';
  }

  @override
  String get wsfInviteRevoked => 'Liên kết không còn hiệu lực';

  @override
  String get wsfInviteRevokedText =>
      'Quản trị viên đã thu hồi liên kết này. Bạn chưa thể tham gia bằng nó.';

  @override
  String wsfAskNewInvite(String name) {
    return 'Nhắn $name xin lời mời mới';
  }

  @override
  String wsfAlreadyMember(String name) {
    return 'Bạn đã ở trong $name';
  }

  @override
  String wsfAlreadyMemberText(String role) {
    return 'Vai trò hiện tại của bạn: $role. Không cần dùng lời mời này nữa.';
  }

  @override
  String get wsfOpenNotes => 'Mở ghi chú';

  @override
  String get wsfWrongAccount => 'Lời mời này dành cho tài khoản khác';

  @override
  String wsfWrongAccountText(String sent, String current) {
    return 'Lời mời gửi tới $sent, còn bạn đang đăng nhập bằng $current. Hãy đăng nhập đúng tài khoản.';
  }

  @override
  String get wsfSwitchAccount => 'Đổi tài khoản';

  @override
  String get wsfContinueGoogle => 'Tiếp tục với Google';

  @override
  String get wsfContinueApple => 'Tiếp tục với Apple';

  @override
  String get wsfAfterLogin => 'Đăng nhập xong, bạn quay lại đúng lời mời này.';

  @override
  String wsfSlideToJoinName(String name) {
    return 'Trượt để tham gia $name';
  }

  @override
  String get wsfSlideAltHint => 'Có thể chạm vào nút tròn thay vì trượt.';

  @override
  String get wsfStepSignIn => '1 · Đăng nhập';

  @override
  String wsfWelcomeTo(String name) {
    return 'Chào mừng đến $name!';
  }

  @override
  String wsfJoinedText(String role, String inviter) {
    return 'Bạn là $role. $inviter đã được báo là bạn vào.';
  }

  @override
  String wsfInvitedYou(String inviter) {
    return '$inviter đã mời bạn';
  }

  @override
  String wsfMemberCount(int n) {
    return '$n thành viên';
  }

  @override
  String get wsfJoinAsRole => 'BẠN SẼ THAM GIA VỚI VAI TRÒ';

  @override
  String get wsfLinkValid6 => 'Liên kết còn hiệu lực 6 ngày';

  @override
  String get wsfSlideOrTap => 'Trượt hoặc chạm để tham gia';

  @override
  String get wsfClose => 'Đóng';

  @override
  String get wsfBack => 'Quay lại';

  @override
  String get wsfRoleDescOwner =>
      'Quản lý mọi thứ: thành viên, gói, xóa không gian làm việc, chuyển quyền.';

  @override
  String get wsfRoleDescAdmin =>
      'Quản lý thành viên và cài đặt chung; không xóa được không gian làm việc.';

  @override
  String get wsfRoleDescEditor =>
      'Tạo, sửa, xóa ghi chú, sự kiện và công việc.';

  @override
  String get wsfRoleDescCommenter =>
      'Đọc mọi thứ và bình luận; không sửa nội dung.';

  @override
  String get wsfRoleDescViewer => 'Chỉ đọc.';

  @override
  String get wsfAbilityCommenterYes1 => 'Đọc mọi thứ và bình luận';

  @override
  String get wsfAbilityCommenterNo1 => 'Sửa nội dung';

  @override
  String get wsfAbilityViewerYes1 => 'Đọc ghi chú và lịch';

  @override
  String get wsfAbilityViewerNo1 => 'Bình luận hoặc sửa';

  @override
  String get wsfAbilityEditYes1 => 'Xem và sửa mọi ghi chú';

  @override
  String get wsfAbilityEditYes2 => 'Tạo sự kiện lịch, giao việc';

  @override
  String get wsfAbilityEditNo1 => 'Mời hay xóa thành viên';

  @override
  String get edVerChip => 'Lịch sử';

  @override
  String get edVerBack => 'Quay lại';

  @override
  String get edVerRetry => 'Thử lại';

  @override
  String get edVerListTitle => 'Lịch sử phiên bản';

  @override
  String get edVerLoadError => 'Không tải được lịch sử phiên bản';

  @override
  String get edVerLoadErrorText =>
      'Kiểm tra kết nối rồi thử lại. Ở bản này lịch sử có thể chưa khả dụng.';

  @override
  String get edVerCurrent => 'Bản hiện tại';

  @override
  String get edVerFirst => 'Bản đầu tiên';

  @override
  String get edVerNoChange => 'Không đổi nội dung';

  @override
  String get edVerViewOnlyNote =>
      'Người xem và người bình luận chỉ xem, so sánh được; không khôi phục.';

  @override
  String get edVerUnknownAuthor => 'Thành viên cũ';

  @override
  String get edVerViewTitle => 'Phiên bản';

  @override
  String get edVerTabContent => 'Nội dung';

  @override
  String get edVerTabDiff => 'So với hiện tại';

  @override
  String get edVerOldBanner =>
      'Bạn đang xem bản cũ — chỉ đọc, ghi chú hiện tại không bị đổi.';

  @override
  String get edVerCurrentBanner => 'Đây là bản hiện tại của ghi chú.';

  @override
  String get edVerViewerNote =>
      'Bạn chỉ xem được bản này, không có nút khôi phục.';

  @override
  String get edVerRestore => 'Khôi phục bản này';

  @override
  String get edVerNotFoundTitle => 'Không tìm thấy phiên bản';

  @override
  String get edVerNotFoundText => 'Phiên bản này không còn trong lịch sử.';

  @override
  String get edVerToHistory => 'Về lịch sử';

  @override
  String get edVerUntitled => 'Ghi chú không tên';

  @override
  String get edVerEmptyBlock => '(trống)';

  @override
  String get edVerTableBlock => 'Bảng';

  @override
  String get edVerDiffNone => 'Không khác bản hiện tại.';

  @override
  String get edVerDiffTitleChanged => 'Tiêu đề đã đổi';

  @override
  String get edVerKindChanged => 'đổi kiểu';

  @override
  String get edVerDoneChanged => 'đổi trạng thái';

  @override
  String get edVerReordered => 'Thứ tự khối đã đổi.';

  @override
  String get edVerRestoreTitle => 'Khôi phục phiên bản';

  @override
  String get edVerRestoreHeadline => 'Khôi phục = tạo một bản mới.';

  @override
  String get edVerRestoreSafe =>
      'Bản hiện tại không bị xóa và lịch sử vẫn nguyên vẹn.';

  @override
  String get edVerCardCurrent => 'Bản hiện tại';

  @override
  String get edVerCardSource => 'Bản sẽ khôi phục';

  @override
  String get edVerCardNew => 'Bản mới · bạn khôi phục';

  @override
  String get edVerNeedsNetwork =>
      'Cần mạng để khôi phục. Bạn đang ngoại tuyến nên nút bị khóa tạm thời.';

  @override
  String get edVerAlreadyCurrent =>
      'Đây đã là bản hiện tại nên không cần khôi phục.';

  @override
  String get edVerForbidden =>
      'Chỉ người chỉnh sửa trở lên mới khôi phục được. Bạn vẫn xem và so sánh được các bản.';

  @override
  String get edVerCancel => 'Hủy';

  @override
  String get edVerConfirm => 'Khôi phục';

  @override
  String get edVerBusy => 'Đang khôi phục…';

  @override
  String get edVerClose => 'Đóng';

  @override
  String get edVerFailed => 'Chưa khôi phục được. Thử lại sau.';

  @override
  String get edVerDoneTitle => 'Đã khôi phục';

  @override
  String get edVerToNote => 'Về ghi chú';

  @override
  String get edVerSeeHistory => 'Xem lịch sử';

  @override
  String get edVerCompareChip => 'So sánh';

  @override
  String get edVerInfo =>
      'Phiên bản được lưu tự động theo mốc thời gian, ghi tên những người đã sửa. Chạm một bản để xem.';

  @override
  String get edVerFilterAll => 'Tất cả';

  @override
  String get edVerFilterNamed => 'Bản đặt tên';

  @override
  String get edVerNamedEmpty =>
      'Chưa có bản nào được đặt tên. Mở một bản rồi chạm “Đặt tên”.';

  @override
  String get edVerMenuOptions => 'Tùy chọn phiên bản';

  @override
  String get edVerMenuView => 'Xem phiên bản này';

  @override
  String get edVerMenuCompare => 'So sánh với bản hiện tại';

  @override
  String get edVerScrubChip => 'Dòng thời gian';

  @override
  String get edVerNotNamed => 'Chưa đặt tên';

  @override
  String get edVerNameAdd => 'Đặt tên';

  @override
  String get edVerNameEdit => 'Sửa tên';

  @override
  String get edVerNameTitleNew => 'Đặt tên phiên bản';

  @override
  String get edVerNameTitleEdit => 'Sửa tên phiên bản';

  @override
  String get edVerNameTitleView => 'Tên phiên bản';

  @override
  String get edVerNameHint => 'Tên (tối đa 40 ký tự)';

  @override
  String get edVerNameSuggest => 'Gợi ý';

  @override
  String get edVerNameSave => 'Lưu tên';

  @override
  String get edVerNameBusy => 'Đang lưu…';

  @override
  String get edVerNameRemove => 'Xóa tên';

  @override
  String get edVerNameHelp => 'Đặt tên không đổi nội dung của phiên bản.';

  @override
  String get edVerNameViewerNote =>
      'Bạn thấy được tên phiên bản nhưng chỉ người chỉnh sửa trở lên mới đặt, sửa hoặc xóa được.';

  @override
  String get edVerNameNeedsNetwork =>
      'Cần mạng để đặt tên. Bạn đang ngoại tuyến.';

  @override
  String get edVerNameFailed => 'Chưa lưu được tên. Thử lại sau.';

  @override
  String get edVerNameForbidden =>
      'Chỉ người chỉnh sửa trở lên mới đặt được tên.';

  @override
  String get edVerCompareTitle => 'So sánh hai phiên bản';

  @override
  String get edVerCompareModeUnified => 'Hợp nhất theo dòng';

  @override
  String get edVerCompareModeColumns => 'Hai cột';

  @override
  String get edVerCompareFrom => 'Từ (cũ)';

  @override
  String get edVerCompareTo => 'Đến (mới)';

  @override
  String get edVerComparePick => 'Chọn phiên bản';

  @override
  String get edVerCompareSame => 'Không có khác biệt';

  @override
  String get edVerCompareSameText => 'Hai phiên bản giống hệt nhau.';

  @override
  String get edVerCompareBefore => 'Trước';

  @override
  String get edVerCompareAfter => 'Sau';

  @override
  String get edVerCompareNeedTwo => 'Cần ít nhất hai phiên bản để so sánh.';

  @override
  String get edVerScrubTitle => 'Dòng thời gian';

  @override
  String get edVerScrubHint => 'Kéo để xem ghi chú ở từng thời điểm';

  @override
  String get edVerScrubOpen => 'Xem chi tiết bản này';

  @override
  String get edVerScrubSingle => 'Ghi chú mới có một phiên bản.';

  @override
  String get edVerScrubSliderLabel => 'Chọn phiên bản theo thời gian';

  @override
  String get edVerNameSuggestions1 => 'Bản gửi khách';

  @override
  String get edVerNameSuggestions2 => 'Trước khi họp';

  @override
  String get edVerNameSuggestions3 => 'Bản chốt';

  @override
  String get edVerNameSuggestions4 => '最終版';

  @override
  String get edVerNameSuggestions5 => '共有用';

  @override
  String edVerRestoredFrom(String when) {
    return 'Khôi phục từ $when';
  }

  @override
  String get edVerSummaryTitle => 'đổi tiêu đề';

  @override
  String edVerSummaryAdded(int n) {
    return 'thêm $n';
  }

  @override
  String edVerSummaryRemoved(int n) {
    return 'xóa $n';
  }

  @override
  String edVerSummaryChanged(int n) {
    return 'sửa $n';
  }

  @override
  String get edVerSummarySep => ', ';

  @override
  String edVerRowLabel(String when, String author, String summary) {
    return '$when, $author, $summary';
  }

  @override
  String edVerRowLabelCurrent(String when, String author, String summary) {
    return 'Bản hiện tại, $when, $author, $summary';
  }

  @override
  String edVerDiffSummary(int a, int r, int c) {
    return 'So với bản hiện tại: thêm $a, xóa $r, sửa $c';
  }

  @override
  String edVerBlockAdded(String text) {
    return 'Thêm: $text';
  }

  @override
  String edVerBlockRemoved(String text) {
    return 'Xóa: $text';
  }

  @override
  String edVerDoneHeadline(String when) {
    return 'Đã tạo bản mới từ $when';
  }

  @override
  String edVerDoneText(String when) {
    return 'Bản trước khi khôi phục ($when) vẫn nằm trong lịch sử. Khôi phục nhầm? Mở lịch sử và khôi phục lại bản đó.';
  }

  @override
  String edVerCompareSummary(int a, int r, int c) {
    return '+$a thêm · −$r xóa · ~$c sửa';
  }

  @override
  String edVerScrubPosition(int i, int n) {
    return 'Bản $i/$n';
  }

  @override
  String edVerScrubDeltaFirst(int d) {
    return 'Bản đầu tiên · $d khối';
  }

  @override
  String edVerScrubDelta(int d) {
    return '$d khối thay đổi';
  }

  @override
  String get edFmtTouchBlockFirst => 'Chạm vào một khối trước';

  @override
  String get edFmtStyleButton => 'Kiểu chữ và tô sáng';

  @override
  String get edInlineBold => 'Chữ đậm';

  @override
  String get edInlineItalic => 'Chữ nghiêng';

  @override
  String get edInlineUnderline => 'Gạch chân';

  @override
  String get edInlineSelectFirst => 'Chọn chữ trước khi định dạng';

  @override
  String get edFmtStyleTitle => 'Kiểu chữ và tô sáng';

  @override
  String get edFmtStyleHint =>
      'Chọn kiểu và màu tô cho khối đang chọn (tô cả khối).';

  @override
  String get edFmtStyleSection => 'Kiểu chữ (áp dụng cho khối đang chọn)';

  @override
  String get edFmtHighlightSection => 'Màu tô sáng';

  @override
  String get edFmtStyleHeading => 'Tiêu đề';

  @override
  String get edFmtStyleSubheading => 'Tiêu đề phụ';

  @override
  String get edFmtStyleBody => 'Nội dung';

  @override
  String get edFmtStyleMono => 'Monospace';

  @override
  String get edFmtNoHighlight => 'Bỏ tô sáng';

  @override
  String get edFmtClose => 'Xong';

  @override
  String get edFmtTableButton => 'Chèn bảng';

  @override
  String get edFmtAddRow => 'Hàng';

  @override
  String get edFmtAddCol => 'Cột';

  @override
  String get edFmtDelRow => 'Xóa hàng';

  @override
  String get edFmtDelCol => 'Xóa cột';

  @override
  String get edFmtAddRowLabel => 'Thêm hàng sau hàng đang chọn';

  @override
  String get edFmtAddColLabel => 'Thêm cột sau cột đang chọn';

  @override
  String get edFmtOptions => 'Tùy chọn bảng';

  @override
  String get edFmtHeaderRow => 'Hàng đầu là tiêu đề';

  @override
  String get edFmtDeleteTable => 'Xóa bảng';

  @override
  String get edFmtTableHint =>
      'Chạm một ô để sửa. Hàng và cột mới chèn sau ô đang chọn. Tối đa 6 cột và 20 hàng.';

  @override
  String get edFmtMaxRows => 'Tối đa 20 hàng';

  @override
  String get edFmtMaxCols => 'Tối đa 6 cột';

  @override
  String get edFmtMinRows => 'Bảng cần ít nhất 1 hàng';

  @override
  String get edFmtMinCols => 'Bảng cần ít nhất 1 cột';

  @override
  String get edFmtHighlightNames1 => 'Vàng';

  @override
  String get edFmtHighlightNames2 => 'Xanh lá';

  @override
  String get edFmtHighlightNames3 => 'Xanh dương';

  @override
  String get edFmtHighlightNames4 => 'Đỏ';

  @override
  String get edFmtHighlightNames5 => 'Cam';

  @override
  String edFmtHighlightLabel(String color) {
    return 'Tô màu $color';
  }

  @override
  String edFmtSize(int rows, int cols) {
    return '$rows hàng × $cols cột';
  }

  @override
  String edFmtCellLabel(int row, int col) {
    return 'Hàng $row, cột $col';
  }

  @override
  String edFmtTableLabel(int rows, int cols) {
    return 'Bảng $rows hàng $cols cột';
  }

  @override
  String get edDueTitle => 'Checklist có hạn';

  @override
  String get edDueBack => 'Quay lại ghi chú';

  @override
  String get edDueChip => 'Việc có hạn';

  @override
  String get edDueLoadError => 'Không mở được ghi chú';

  @override
  String get edDueRetry => 'Thử lại';

  @override
  String get edDueEmptyTitle => 'Chưa có việc cần làm';

  @override
  String get edDueEmptyText =>
      'Thêm khối \"Việc cần làm\" trong ghi chú rồi quay lại đây để đặt hạn và nhắc.';

  @override
  String get edDueInfo =>
      'Việc có hạn tự xuất hiện trong Việc đến hạn của Lịch và nhắc theo giờ bạn chọn.';

  @override
  String get edDueNoDue => 'Chưa đặt hạn';

  @override
  String get edDueUntitled => 'Việc chưa có nội dung';

  @override
  String get edDueViewOnly =>
      'Bạn chỉ có quyền xem hoặc bình luận nên không đặt được hạn.';

  @override
  String get edDueViewOnlyToast =>
      'Chỉ người chỉnh sửa trở lên mới đặt được hạn.';

  @override
  String get edDueFailed => 'Chưa đặt được hạn. Thử lại sau.';

  @override
  String get edDueSaved => 'Đã lưu hạn';

  @override
  String get edDueGateTitle => 'Chưa bật thông báo';

  @override
  String get edDueGateText =>
      'Có việc đã đặt nhắc nhưng thông báo đang tắt nên lời nhắc chưa được gửi.';

  @override
  String get edDueGateAction => 'Bật thông báo';

  @override
  String get edDueRemindUnavailable =>
      'Lời nhắc chưa khả dụng ở bản này. Hạn vẫn hiện trên Lịch.';

  @override
  String get edDueStateDone => 'đã xong';

  @override
  String get edDueStateOverdue => 'quá hạn';

  @override
  String get edDueStateToday => 'hôm nay';

  @override
  String get edDueStateUpcoming => 'sắp tới';

  @override
  String get edDueStateNone => 'chưa đặt hạn';

  @override
  String edDueChipCount(int n) {
    return 'Việc có hạn · $n';
  }

  @override
  String edDueTotal(int n) {
    return '$n việc';
  }

  @override
  String edDueToday(int n) {
    return '$n hôm nay';
  }

  @override
  String edDueOverdue(int n) {
    return '$n quá hạn';
  }

  @override
  String edDueDone(int n) {
    return '$n đã xong';
  }

  @override
  String get edDueRemindOnTime => 'nhắc đúng hạn';

  @override
  String get edDueRemindHour => 'nhắc trước 1 giờ';

  @override
  String edDueRemindMinutes(int m) {
    return 'nhắc trước $m phút';
  }

  @override
  String edDueRowLabel(String title, String due, String state) {
    return '$title, hạn $due, $state';
  }

  @override
  String edDueRowLabelRemind(
    String title,
    String due,
    String state,
    String remind,
  ) {
    return '$title, hạn $due, $state, $remind';
  }

  @override
  String get edExpChip => 'Xuất';

  @override
  String get edExpBack => 'Quay lại';

  @override
  String get edExpTitle => 'Xuất ghi chú';

  @override
  String get edExpLoadError => 'Không mở được ghi chú';

  @override
  String get edExpRetry => 'Thử lại';

  @override
  String get edExpFormat => 'Định dạng';

  @override
  String get edExpMarkdown => 'Markdown';

  @override
  String get edExpText => 'Văn bản';

  @override
  String get edExpPdf => 'PDF';

  @override
  String get edExpPdfUnavailable =>
      'PDF chưa khả dụng ở bản này (chưa có bộ tạo PDF). Dùng Markdown hoặc Văn bản.';

  @override
  String get edExpOfflineOk => 'Tạo ngay trên máy, dùng được khi ngoại tuyến.';

  @override
  String get edExpNotIncluded =>
      'Bình luận và tệp đính kèm chưa được đưa vào tệp xuất.';

  @override
  String get edExpCreate => 'Tạo tệp';

  @override
  String get edExpCreating => 'Đang tạo tệp…';

  @override
  String get edExpDone => 'Đã tạo tệp';

  @override
  String get edExpShare => 'Chia sẻ';

  @override
  String get edExpShareUnavailable => 'Chia sẻ tệp chưa khả dụng ở bản này.';

  @override
  String get edExpShared => 'Đã chuyển tệp tới hộp thoại chia sẻ';

  @override
  String get edExpShareFailed => 'Chưa chia sẻ được tệp.';

  @override
  String get edExpAgain => 'Xuất lại với tùy chọn khác';

  @override
  String get edExpPreviewTitle => 'Xem trước';

  @override
  String get edExpUntitled => 'Ghi chú không tên';

  @override
  String get edMeetTitle => 'Chế độ họp';

  @override
  String get edMeetBack => 'Quay lại';

  @override
  String get edMeetFinish => 'Kết thúc';

  @override
  String get edMeetOffline => 'Ngoại tuyến — ghi nhanh vẫn lưu trên máy';

  @override
  String get edMeetViewerNotice =>
      'Bạn xem được đồng hồ họp; ghi quyết định và việc cần quyền chỉnh sửa.';

  @override
  String get edMeetDecision => 'Ghi quyết định';

  @override
  String get edMeetAddTask => 'Thêm việc';

  @override
  String get edMeetNext => 'Mục tiếp theo';

  @override
  String get edMeetFinishMeeting => 'Kết thúc buổi họp';

  @override
  String get edMeetPause => 'Tạm dừng';

  @override
  String get edMeetResume => 'Tiếp tục';

  @override
  String get edMeetPaused => 'Đang tạm dừng';

  @override
  String get edMeetDecisionTitle => 'Ghi quyết định';

  @override
  String get edMeetDecisionHint => 'Quyết định là gì?';

  @override
  String get edMeetDecisionField => 'Nội dung quyết định';

  @override
  String get edMeetRecord => 'Ghi lại';

  @override
  String get edMeetCancel => 'Hủy';

  @override
  String get edMeetTaskTitle => 'Thêm việc';

  @override
  String get edMeetTaskHint => 'Việc cần làm';

  @override
  String get edMeetTaskField => 'Nội dung việc';

  @override
  String get edMeetAssignTo => 'Giao cho';

  @override
  String get edMeetNobody => 'Chưa giao';

  @override
  String get edMeetDue => 'Hạn';

  @override
  String get edMeetNoDue => 'Không hạn';

  @override
  String get edMeetToday => 'Hôm nay';

  @override
  String get edMeetTomorrow => 'Ngày mai';

  @override
  String get edMeetInAWeek => '7 ngày nữa';

  @override
  String get edMeetSummaryTitle => 'Tóm tắt buổi họp';

  @override
  String get edMeetShare => 'Chia sẻ';

  @override
  String get edMeetSaveToNote => 'Lưu vào ghi chú';

  @override
  String get edMeetSavedToNote => 'Đã lưu vào ghi chú';

  @override
  String get edMeetDone => 'Xong';

  @override
  String get edMeetExitTitle => 'Thoát chế độ họp?';

  @override
  String get edMeetExitBody =>
      'Quyết định và việc đã ghi vẫn nằm trong ghi chú.';

  @override
  String get edMeetStay => 'Ở lại';

  @override
  String get edMeetLeave => 'Thoát';

  @override
  String get edMeetLoadError => 'Không mở được ghi chú họp';

  @override
  String get edMeetRetry => 'Thử lại';

  @override
  String get edMeetCopied => 'Đã sao chép tóm tắt';

  @override
  String get edMeetDecisionSaved => 'Đã ghi quyết định';

  @override
  String get edMeetTaskSaved => 'Đã thêm việc';

  @override
  String get edMeetAgenda => 'Chương trình';

  @override
  String get edMeetToEventTitle => 'Chữ thành sự kiện';

  @override
  String get edMeetToEventOffline =>
      'Ngoại tuyến — sự kiện lưu trên máy, đồng bộ khi có mạng';

  @override
  String get edMeetToEventHint =>
      'Chạm vào cụm được gạch chấm để tạo sự kiện. Chỉ phân tích trên máy bạn.';

  @override
  String get edMeetToEventViewer =>
      'Chỉ người có quyền chỉnh sửa mới tạo được sự kiện.';

  @override
  String get edMeetNoMatch => 'Không thấy ngày giờ nào trong ghi chú này.';

  @override
  String get edMeetFound => 'Ngày giờ tìm thấy';

  @override
  String get edMeetSheetTitle => 'Tạo sự kiện từ ghi chú?';

  @override
  String get edMeetEventName => 'Tên sự kiện';

  @override
  String get edMeetDuration => 'Thời lượng';

  @override
  String get edMeetColor => 'Màu';

  @override
  String get edMeetSkip => 'Bỏ qua';

  @override
  String get edMeetCreate => 'Tạo sự kiện';

  @override
  String get edMeetAskTime => 'Giờ nào?';

  @override
  String get edMeetNoTimeNote =>
      'Chưa có giờ trong chữ nên đặt 09:00; bạn sửa được sau.';

  @override
  String get edMeetView => 'Xem';

  @override
  String get edMeetSavedOffline => 'Đã lưu trên máy, sẽ đồng bộ khi có mạng';

  @override
  String get edMeetEmptyName => 'Hãy đặt tên cho sự kiện';

  @override
  String edMeetItemOf(int i, int n) {
    return 'Mục $i/$n';
  }

  @override
  String edMeetPlanned(int minutes) {
    return 'Kế hoạch $minutes phút';
  }

  @override
  String edMeetOver(String clock) {
    return 'Quá giờ $clock';
  }

  @override
  String edMeetCounts(int d, int t) {
    return 'Đã ghi $d quyết định · $t việc';
  }

  @override
  String edMeetAssigneeChip(String name) {
    return 'Giao cho $name';
  }

  @override
  String edMeetCreatedEvent(String title) {
    return 'Đã tạo sự kiện “$title”';
  }

  @override
  String edMeetHitLabel(String text) {
    return 'Tạo sự kiện từ “$text”';
  }

  @override
  String get edMeetMinutes1h => '1 giờ';

  @override
  String edMeetMinutesHours(int h) {
    return '$h giờ';
  }

  @override
  String edMeetMinutesMin(int m) {
    return '$m phút';
  }

  @override
  String get edEvnBadge => 'Từ sự kiện · tự cập nhật';

  @override
  String get edEvnOpenEvent => 'Mở sự kiện';

  @override
  String get edEvnWhoCanView => 'Ai xem và sửa';

  @override
  String get edEvnSeries => 'Ghi chú chung của cả chuỗi';

  @override
  String get edEvnAccessTitle => 'Ai xem và sửa';

  @override
  String get edEvnAccessBack => 'Quay lại ghi chú';

  @override
  String get edEvnAccessIntro =>
      'Quyền xem và sửa theo vai trò trong không gian làm việc, không theo danh sách người được mời vào sự kiện.';

  @override
  String get edEvnAccessNote =>
      'Người được mời vào sự kiện chỉ nhận thông báo; việc mời không đổi quyền của họ với ghi chú này.';

  @override
  String get edEvnAccessNotMember =>
      'Người ngoài không gian làm việc không xem được ghi chú này, dù được mời vào sự kiện.';

  @override
  String get edEvnMe => 'Bạn';

  @override
  String get edEvnInEvent => 'Có trong sự kiện';

  @override
  String get edEvnCanView => 'Xem';

  @override
  String get edEvnCanComment => 'Bình luận';

  @override
  String get edEvnCanEdit => 'Sửa';

  @override
  String get edEvnLoadError => 'Không tải được danh sách thành viên';

  @override
  String get edEvnRetry => 'Thử lại';

  @override
  String get edEvnNoMembers => 'Chưa có thành viên nào.';

  @override
  String get edEvnNone => 'Không có quyền nào';

  @override
  String get edEvnOfflineTitle => 'Chưa có dữ liệu của ghi chú này';

  @override
  String get edEvnOfflineText =>
      'Ghi chú này chưa được tải về máy và đang ngoại tuyến nên chưa mở được. Đây không phải ghi chú trống — nội dung vẫn an toàn trên máy chủ.';

  @override
  String get edEvnOfflineAction => 'Thử tải lại';

  @override
  String get edEvnOfflineBack => 'Về danh sách ghi chú';

  @override
  String edEvnOrdinal(int n) {
    return 'Lần $n của chuỗi';
  }

  @override
  String get edEvnAttendeesNone => 'Chưa mời ai';

  @override
  String edEvnAttendees(int n) {
    return '$n người được mời';
  }

  @override
  String edEvnRowLabel(String name, String role, String perms) {
    return '$name, $role: $perms';
  }

  @override
  String get edLockChip => 'Khóa';

  @override
  String get edLockChipOn => 'Đã khóa';

  @override
  String get edLockBack => 'Quay lại';

  @override
  String get edLockTitle => 'Khóa ghi chú';

  @override
  String get edLockSwitchLabel => 'Khóa ghi chú này';

  @override
  String get edLockSwitchSub => 'Chỉ ghi chú này, không ảnh hưởng ghi chú khác';

  @override
  String get edLockHideLabel => 'Ẩn xem trước ở danh sách';

  @override
  String get edLockHideSub =>
      'Cũng ẩn khỏi kết quả tìm kiếm (tiêu đề vẫn hiện)';

  @override
  String get edLockRelockLabel => 'Khóa lại sau';

  @override
  String get edLockInfoOff => 'Bật để yêu cầu xác thực mỗi khi mở ghi chú này.';

  @override
  String get edLockInfoOn =>
      'Mở bằng Face ID/vân tay hoặc mã của thiết bị. Nội dung được che khi app vào nền, nên màn hình đa nhiệm không lộ ghi chú. Cài đặt chỉ áp dụng trên máy này.';

  @override
  String get edLockUnavailable =>
      'Khóa ghi chú chưa khả dụng ở bản này (chưa nối xác thực của thiết bị).';

  @override
  String get edLockOffTitle => 'Tắt khóa ghi chú này?';

  @override
  String get edLockOffText =>
      'Ghi chú sẽ lại hiện xem trước trong danh sách và tìm kiếm.';

  @override
  String get edLockKeep => 'Giữ khóa';

  @override
  String get edLockTurnOff => 'Tắt khóa';

  @override
  String get edLockLockedTitle => 'Ghi chú đã khóa';

  @override
  String get edLockLockedText => 'Xác thực để xem nội dung.';

  @override
  String get edLockUnlock => 'Mở bằng sinh trắc học';

  @override
  String get edLockAuthenticating => 'Đang xác thực…';

  @override
  String get edLockFailed => 'Chưa nhận ra. Hãy thử lại.';

  @override
  String get edLockTooMany => 'Sai quá 3 lần. Thử lại sau 30 giây.';

  @override
  String get edLockUnavailableAuth =>
      'Thiết bị chưa bật xác thực nên chưa mở được ghi chú này.';

  @override
  String get edViewBack => 'Quay lại ghi chú';

  @override
  String get edViewLoadError => 'Không mở được ghi chú';

  @override
  String get edViewRetry => 'Thử lại';

  @override
  String get edViewFindChip => 'Tìm trong ghi chú';

  @override
  String get edViewFindHint => 'Tìm trong ghi chú';

  @override
  String get edViewNone => 'Không có';

  @override
  String get edViewPrev => 'Kết quả trước';

  @override
  String get edViewNext => 'Kết quả sau';

  @override
  String get edViewMatchCase => 'Phân biệt hoa/thường';

  @override
  String get edViewClear => 'Xóa từ khóa';

  @override
  String get edViewFindEmptyDoc => 'Ghi chú này chưa có nội dung để tìm.';

  @override
  String get edViewCollapseChip => 'Gập/mở mục';

  @override
  String get edViewCollapseTitle => 'Gập/mở mục';

  @override
  String get edViewExpandAll => 'Mở tất cả';

  @override
  String get edViewCollapseAll => 'Gập tất cả';

  @override
  String get edViewCollapseNote =>
      'Trạng thái gập được nhớ riêng trên máy bạn, không ảnh hưởng người khác trong ghi chú chung.';

  @override
  String get edViewNoSectionsTitle => 'Chưa có mục nào để gập';

  @override
  String get edViewNoSectionsText =>
      'Thêm tiêu đề mục trong ghi chú để gập/mở từng phần.';

  @override
  String edViewCountLabel(int i, int total) {
    return 'Kết quả $i trên $total';
  }

  @override
  String edViewHidden(int n) {
    return '$n dòng ẩn';
  }

  @override
  String edViewCollapseSection(String title) {
    return 'Gập mục $title';
  }

  @override
  String edViewExpandSection(String title) {
    return 'Mở mục $title';
  }

  @override
  String get edLinksTitle => 'Liên kết giữa ghi chú';

  @override
  String get edLinksChip => 'Liên kết';

  @override
  String get edLinksBack => 'Quay lại ghi chú';

  @override
  String get edLinksLoadError => 'Không tải được liên kết';

  @override
  String get edLinksRetry => 'Thử lại';

  @override
  String get edLinksOutTitle => 'Liên kết trong ghi chú này';

  @override
  String get edLinksOutEmpty =>
      'Ghi chú này chưa liên kết tới ghi chú nào. Thêm bằng nút bên dưới hoặc gõ [[Tên ghi chú]].';

  @override
  String get edLinksGone => 'Ghi chú không còn (đã xóa hoặc đổi tên)';

  @override
  String get edLinksAdd => 'Thêm liên kết';

  @override
  String get edLinksPickTitle => 'Chọn ghi chú để liên kết';

  @override
  String get edLinksPickEmpty => 'Chưa có ghi chú nào khác để liên kết.';

  @override
  String get edLinksAdded => 'Đã thêm liên kết vào cuối ghi chú';

  @override
  String get edLinksAddFailed => 'Chưa thêm được liên kết. Thử lại sau.';

  @override
  String get edLinksViewOnly =>
      'Bạn chỉ có quyền xem hoặc bình luận nên không thêm được liên kết.';

  @override
  String get edLinksHint =>
      'Gõ [[Tên ghi chú]] trong ghi chú để liên kết. Ghi chú được nhắc sẽ hiện mục \"Được nhắc ở\".';

  @override
  String get edLinksBackEmpty => 'Chưa có ghi chú nào nhắc tới ghi chú này.';

  @override
  String edLinksBackTitle(int n) {
    return 'Được nhắc ở $n';
  }

  @override
  String edLinksOpen(String title) {
    return 'Mở ghi chú $title';
  }

  @override
  String edLinksGoneLabel(String title) {
    return 'Liên kết tới $title: ghi chú không còn';
  }

  @override
  String edLinksBackLabel(String title, String snippet) {
    return 'Được nhắc ở $title: $snippet';
  }

  @override
  String get edPresMe => 'Bạn';

  @override
  String get edPresTyping => 'Đang gõ';

  @override
  String get edPresViewing => 'Đang xem';

  @override
  String get edPresBarFew =>
      'Ảnh của họ hiện ở đầu ghi chú. Khi họ thoát, ảnh tự biến mất.';

  @override
  String get edPresOffline =>
      'Bạn đang ngoại tuyến nên app không hiện người đang xem và cũng không báo lỗi. Bạn vẫn đọc và sửa bình thường; mọi thay đổi gộp khi có mạng.';

  @override
  String get edPresUnavailableTitle => 'Chưa xem được người đang mở ghi chú';

  @override
  String get edPresUnavailableText =>
      'Tính năng này chưa khả dụng ở bản này. Bạn vẫn đọc và sửa ghi chú bình thường.';

  @override
  String get edPresLockedTitle => 'Ghi chú đang khóa';

  @override
  String get edPresLockedText => 'Mở khóa ghi chú để xem ai đang mở nó.';

  @override
  String get edPresBarHint => 'Chạm để xem đủ tên';

  @override
  String edPresTitle(int total) {
    return 'Đang xem · $total';
  }

  @override
  String edPresBarMany(int n) {
    return 'Thanh ghi chú chỉ đủ chỗ cho vài ảnh — số “+$n” là người còn lại. Danh sách dưới đây có đủ tên.';
  }

  @override
  String get edEdChipViewer => 'Chỉ xem';

  @override
  String get edEdChipCommenter => 'Chỉ bình luận';

  @override
  String get edEdBannerViewer =>
      'Chỉ xem: bạn đọc được nhưng không sửa được ghi chú này.';

  @override
  String get edEdBannerCommenter =>
      'Bạn đọc và bình luận được, chưa sửa được nội dung.';

  @override
  String get edEdCheckBlocked =>
      'Bạn chỉ có quyền xem nên không đổi được ô này';

  @override
  String get edEdRejectedTitle => 'Thay đổi của bạn bị từ chối';

  @override
  String get edEdRejectedText =>
      'Quyền của bạn bị hạ xuống lúc đang ngoại tuyến. Bản nháp vẫn giữ trên máy để bạn sao chép.';

  @override
  String get edEdDraftCaption => 'Bản nháp trên máy';

  @override
  String get edEdCopyDraft => 'Sao chép bản nháp';

  @override
  String get edEdDraftCopied => 'Đã sao chép bản nháp';

  @override
  String get edEdRejectedDetails => 'Chi tiết bị từ chối';

  @override
  String get edEdOutline => 'Mục lục';

  @override
  String get edEdOutlineClose => 'Đóng';

  @override
  String get edEdToTop => 'Lên đầu ghi chú';

  @override
  String get edEdToBottom => 'Xuống cuối ghi chú';

  @override
  String edEdSectionNow(String title) {
    return 'Đang ở mục $title';
  }

  @override
  String edEdWords(int n) {
    return '$n từ';
  }

  @override
  String edEdReadMinutes(int m) {
    return '~$m phút đọc';
  }

  @override
  String edEdOutlineItem(String title) {
    return 'Đến mục $title';
  }

  @override
  String edEdAttachmentsChip(int n) {
    return 'Tệp đính kèm · $n';
  }

  @override
  String edEdImagesChip(int n) {
    return 'Ảnh · $n';
  }

  @override
  String get edEdCommentsChipEmpty => 'Bình luận';

  @override
  String edEdCommentsChip(int n) {
    return 'Bình luận · $n';
  }

  @override
  String edEdBlockComments(int n) {
    return 'Đoạn có $n bình luận';
  }

  @override
  String edEdCommentsUnresolved(int n) {
    return 'Bình luận, $n chưa xử lý';
  }

  @override
  String get edPageSaveBeforeAssign => 'Hãy lưu ghi chú trước khi giao việc.';

  @override
  String get edPageTodo => 'Việc cần làm';

  @override
  String get edPageNoAccessTitle => 'Bạn không có quyền xem ghi chú này';

  @override
  String get edPageNoAccessText =>
      'Hãy nhờ chủ sở hữu hoặc quản trị viên của không gian làm việc mời bạn vào.';

  @override
  String get edPageToNotesList => 'Về danh sách ghi chú';

  @override
  String get edPageOpenFailTitle => 'Chưa mở được ghi chú';

  @override
  String get edPageOpenFailText =>
      'Có thể do mạng yếu. Bản đã lưu trên máy không bị mất. Thử lại khi có mạng.';

  @override
  String get edPageRetry => 'Thử lại';

  @override
  String get edPageTitleHint => 'Tiêu đề';

  @override
  String get edPageNewNote => 'Ghi chú mới';

  @override
  String get edPageOfflineBanner =>
      'Ngoại tuyến — bạn vẫn sửa được, thay đổi gộp khi có mạng';

  @override
  String get edPageTapBlockFirst => 'Chạm vào một khối trước';

  @override
  String get edPageBackToList => 'Quay lại danh sách ghi chú';

  @override
  String get edPageSaved => 'Đã lưu';

  @override
  String get edPageSaving => 'Đang lưu…';

  @override
  String get edPageSavedLocal => 'Đã lưu trên máy';

  @override
  String get edPageSaveFailed => 'Chưa lưu được · Thử lại';

  @override
  String get edPageNewVersionPick => 'Có bản mới · Chọn';

  @override
  String edPageSaveStatus(String label) {
    return 'Trạng thái lưu: $label';
  }

  @override
  String get edPageRetrySave => 'Thử lưu lại';

  @override
  String get edPagePickVersionToKeep => 'Chọn bản giữ lại';

  @override
  String edPageTasksProgress(int done, int total) {
    return '$done/$total việc';
  }

  @override
  String get edPageHeadingHint => 'Tiêu đề mục';

  @override
  String get edPageSubheadingHint => 'Tiêu đề phụ';

  @override
  String get edPageMonoHint => 'Mã hoặc chữ đơn cách';

  @override
  String get edPageBodyHint => 'Viết gì đó…';

  @override
  String get edPageUncheckTask => 'Bỏ tích việc';

  @override
  String get edPageCheckTask => 'Tích hoàn thành việc';

  @override
  String get edPageAssignTask => 'Giao việc';

  @override
  String get edPageParagraph => 'Đoạn văn';

  @override
  String get edPageAddBlock => 'Thêm khối';

  @override
  String get edPageMoveUp => 'Đưa khối lên';

  @override
  String get edPageMoveDown => 'Đưa khối xuống';

  @override
  String get edMoreChip => 'Thêm';

  @override
  String get edMoreTitle => 'Thao tác khác';

  @override
  String get edPageDeleteBlock => 'Xóa khối';

  @override
  String get edPageEditedElsewhere => 'Ghi chú đã được sửa ở nơi khác';

  @override
  String get edPageNotSaved => 'Chưa lưu được';

  @override
  String get edPageLeaveConflictText =>
      'Thay đổi của bạn chưa được lưu. Thoát bây giờ sẽ bỏ chúng.';

  @override
  String get edPageLeaveFailText =>
      'Thay đổi gần nhất chưa lưu được. Thoát bây giờ sẽ mất phần chưa lưu.';

  @override
  String get edPageStay => 'Ở lại';

  @override
  String get edPageLeaveDiscard => 'Thoát và bỏ';

  @override
  String edPageRemoteTitleAsk(String remoteTitle) {
    return 'Bản mới có tiêu đề “$remoteTitle”. Bạn muốn giữ bản nào?';
  }

  @override
  String get edPageKeepMine => 'Giữ bản của tôi';

  @override
  String get edPageUseNew => 'Dùng bản mới';

  @override
  String get edPageLater => 'Để sau';

  @override
  String get navNotes => 'Ghi chú';

  @override
  String get navCalendar => 'Lịch';

  @override
  String get navNotifications => 'Thông báo';

  @override
  String get navSettings => 'Cài đặt';

  @override
  String get wsfPermView => 'Xem ghi chú, lịch và việc';

  @override
  String get wsfPermComment => 'Bình luận';

  @override
  String get wsfPermEdit => 'Tạo, sửa, xóa ghi chú, sự kiện và việc';

  @override
  String get wsfPermInfo => 'Đổi tên và màu không gian';

  @override
  String get wsfPermManage => 'Mời và đổi vai trò thành viên';

  @override
  String get wsfPermTransfer => 'Chuyển quyền chủ sở hữu';

  @override
  String get wsfPermDelete => 'Xóa không gian làm việc';

  @override
  String get wsfPermManageNote =>
      'Quản trị viên chỉ đổi được vai trò Người chỉnh sửa, Người bình luận, Người xem; không đụng tới Chủ sở hữu hay Quản trị viên khác.';

  @override
  String get errTaskBlockMissing => 'Không tìm thấy khối việc trong ghi chú.';

  @override
  String get errTaskBlockOnly => 'Chỉ giao việc cho khối việc cần làm.';

  @override
  String get errTaskNeedsText => 'Hãy nhập nội dung việc trước khi giao.';

  @override
  String get errAssigneeGone =>
      'Người được giao không còn trong không gian làm việc.';

  @override
  String get errOnePeriodType => 'Chỉ chọn một kiểu hạn.';

  @override
  String get errDueNeedsTz => 'Hạn có giờ cần múi giờ.';

  @override
  String get errPickDue => 'Hãy chọn hạn cho việc.';

  @override
  String get errNoPermMeetingNote =>
      'Bạn không có quyền tạo ghi chú cho cuộc họp';

  @override
  String get errItemDeletedElsewhere =>
      'Mục này đã bị xóa ở máy khác. Chưa lưu gì.';

  @override
  String get errEventNotFoundDeleted =>
      'Không tìm thấy sự kiện (có thể đã bị xóa).';

  @override
  String get errOccurrenceHasNote => 'Lần họp này đã có ghi chú.';

  @override
  String get errNoteSaveRetryOnline =>
      'Không lưu được ghi chú. Thử lại khi có mạng.';

  @override
  String get errNoteLinkFailed => 'Không gắn được ghi chú vào cuộc họp.';

  @override
  String get errNoPermAttachNote => 'Bạn không có quyền gắn ghi chú';

  @override
  String get errNoPermDetachNote => 'Bạn không có quyền gỡ ghi chú';

  @override
  String get errEventNotFound => 'Không tìm thấy sự kiện.';

  @override
  String get errEventHasNote => 'Sự kiện này đã có ghi chú.';

  @override
  String get errNoPermCreateEvent => 'Bạn không có quyền tạo sự kiện';

  @override
  String get errNoPermEditEvent => 'Bạn không có quyền sửa sự kiện';

  @override
  String get errNoPermDeleteEvent => 'Bạn không có quyền xóa sự kiện';

  @override
  String get errNoPermRestoreEvent => 'Bạn không có quyền khôi phục sự kiện';

  @override
  String get errEndAfterStart => 'Giờ kết thúc phải sau giờ bắt đầu.';

  @override
  String get errCalendarNotLoaded =>
      'Lịch chưa tải xong, thử lại sau giây lát.';

  @override
  String get errEventSaveFailed =>
      'Không lưu được sự kiện. Kiểm tra mạng rồi thử lại.';

  @override
  String get errEventDeleteFailed =>
      'Không xóa được sự kiện. Kiểm tra mạng rồi thử lại.';

  @override
  String get errEventRestoreFailed =>
      'Không khôi phục được sự kiện. Kiểm tra mạng rồi thử lại.';

  @override
  String get errNoPermMeetingNotes => 'Bạn không có quyền ghi chú cho cuộc họp';

  @override
  String get errWriteOneLine => 'Hãy ghi ít nhất một dòng';

  @override
  String get errNoPermEditNote => 'Bạn không có quyền sửa ghi chú này';

  @override
  String get errNoPermEditTemplate => 'Bạn không có quyền sửa mẫu';

  @override
  String get errOnlyTeamTemplates => 'Chỉ sửa được mẫu của team';

  @override
  String get errActionFailed =>
      'Không thực hiện được. Kiểm tra mạng rồi thử lại.';

  @override
  String get errCannotShareNote => 'Không chia sẻ được ghi chú này';

  @override
  String get errPublicLinkOnPerm =>
      'Chỉ Chủ sở hữu hoặc Quản trị viên mới bật được liên kết công khai';

  @override
  String get errPublicLinkOnNet => 'Cần mạng để bật liên kết công khai';

  @override
  String get errPublicLinkOffPerm =>
      'Chỉ Chủ sở hữu hoặc Quản trị viên mới tắt được liên kết công khai';

  @override
  String get errLinkCreateNet => 'Cần mạng để tạo liên kết';

  @override
  String get errPublicLinkOffNet => 'Cần mạng để tắt liên kết công khai';

  @override
  String get errNoPermEditFolder => 'Bạn không có quyền sửa thư mục';

  @override
  String get errNoPermEditTag => 'Bạn không có quyền sửa thẻ';

  @override
  String get errTagMergeFailed => 'Không gộp được thẻ này';

  @override
  String get errNoPermEditTask => 'Bạn không có quyền sửa việc';

  @override
  String get errTasksNotLoaded =>
      'Danh sách việc chưa tải xong, thử lại sau giây lát.';

  @override
  String get errTaskSaveFailed =>
      'Không lưu được việc. Kiểm tra mạng rồi thử lại.';

  @override
  String get errNoPermAssignTask => 'Bạn không có quyền giao việc';

  @override
  String get errTaskNotFoundDeleted =>
      'Không tìm thấy việc (có thể đã bị xóa).';

  @override
  String get errNoPermWriteMeeting => 'Bạn không có quyền ghi vào ghi chú họp';

  @override
  String get errNoteEditedElsewhereRetry =>
      'Ghi chú vừa được sửa ở nơi khác. Hãy thử lại.';

  @override
  String get errSaveRetryOnline => 'Không lưu được. Thử lại khi có mạng.';

  @override
  String get errDeleteForeverNet => 'Cần có mạng để xóa vĩnh viễn';

  @override
  String get errUndoFailed => 'Không hoàn tác được. Kiểm tra mạng rồi thử lại.';

  @override
  String get errMemberGone =>
      'Thành viên này không còn trong không gian làm việc';

  @override
  String get errCannotChangeOwnRole =>
      'Bạn không thể đổi vai trò của chính mình';

  @override
  String get errNoPermSetRole => 'Bạn không có quyền đặt vai trò này';

  @override
  String get errRoleChangeFailed =>
      'Không đổi được vai trò. Kiểm tra mạng rồi thử lại.';

  @override
  String get errNoPermRemoveMember => 'Bạn không có quyền xóa thành viên này';

  @override
  String get errMemberRemoveFailed =>
      'Không xóa được thành viên. Kiểm tra mạng rồi thử lại.';

  @override
  String get errAttachViewOnly =>
      'Bạn chỉ có quyền xem nên không thêm hay gỡ tệp được';

  @override
  String get errTaskEditedElsewhere => 'Việc đã được sửa ở nơi khác';

  @override
  String get errNoteEditedElsewhere => 'Ghi chú đã được sửa ở nơi khác';

  @override
  String get errEventEditedElsewhere => 'Sự kiện đã được sửa ở nơi khác';

  @override
  String get errEventNotFoundElsewhere =>
      'Không tìm thấy sự kiện (có thể đã bị xóa ở nơi khác).';

  @override
  String get errNoteNotFoundDeleted =>
      'Không tìm thấy ghi chú (có thể đã bị xóa).';

  @override
  String get errNoteNotFoundElsewhere =>
      'Không tìm thấy ghi chú (có thể đã bị xóa ở nơi khác).';

  @override
  String get errTaskNotFoundElsewhere =>
      'Không tìm thấy việc (có thể đã bị xóa ở nơi khác).';

  @override
  String get errAgendaNeedsItem => 'Chương trình họp cần ít nhất một mục';

  @override
  String get errConflictNoLonger => 'Xung đột này không còn cần xử lý.';

  @override
  String get errServerUnreachable => 'Không kết nối được máy chủ';

  @override
  String get errFeatureUnavailable => 'Tính năng này chưa khả dụng ở bản này.';

  @override
  String get errNotRejectedAnymore => 'Thay đổi này không còn bị từ chối.';

  @override
  String get errCalendarLoadFail => 'Chưa tải được lịch. Thử lại khi có mạng.';

  @override
  String get errNoPermViewCalendar =>
      'Bạn chưa có quyền xem lịch của không gian này';

  @override
  String get errTemplatesLoadFail => 'Chưa tải được mẫu. Thử lại khi có mạng.';

  @override
  String get errTagsLoadFail => 'Chưa tải được thẻ. Thử lại khi có mạng.';

  @override
  String get errMembersLoadFail =>
      'Chưa tải được danh sách thành viên. Thử lại khi có mạng.';

  @override
  String get errTrashLoadFail =>
      'Chưa tải được thùng rác. Thử lại khi có mạng.';

  @override
  String get errFoldersLoadFail =>
      'Chưa tải được thư mục. Thử lại khi có mạng.';

  @override
  String get errInviteLoadFail =>
      'Không tải được lời mời. Kiểm tra mạng rồi thử lại.';

  @override
  String get errWorkspaceCreateFail =>
      'Không tạo được không gian. Kiểm tra mạng rồi thử lại.';

  @override
  String get errLocalDataOk =>
      'Dữ liệu đã lưu trên máy vẫn dùng được. Thử lại khi có mạng.';

  @override
  String get errWeakNetLocalSafe =>
      'Có thể do mạng yếu. Bản đã lưu trên máy không bị mất. Thử lại khi có mạng.';

  @override
  String get errNoPermViewNote => 'Bạn không có quyền xem ghi chú này';

  @override
  String get errSaveFailed => 'Không lưu được';

  @override
  String get errShareStateLoadFail =>
      'Chưa tải được trạng thái chia sẻ. Thử lại khi có mạng.';

  @override
  String errRoleChangedElsewhere(String name, String role) {
    return 'Vai trò của $name vừa được đổi thành $role';
  }

  @override
  String get repCustom => 'Lặp theo luật tùy chỉnh';

  @override
  String get repNone => 'Không lặp';

  @override
  String repEveryNDays(int n) {
    return 'Mỗi $n ngày';
  }

  @override
  String get repEveryDay => 'Mỗi ngày';

  @override
  String get repWeekdays => 'Các ngày trong tuần';

  @override
  String repEveryNWeeks(int n, String names) {
    return 'Mỗi $n tuần vào $names';
  }

  @override
  String repEveryWeek(String names) {
    return 'Mỗi $names';
  }

  @override
  String repEveryNMonths(int n, int day) {
    return 'Mỗi $n tháng vào ngày $day';
  }

  @override
  String repEveryMonth(int day) {
    return 'Mỗi tháng vào ngày $day';
  }

  @override
  String repUntil(String date) {
    return ', đến $date';
  }

  @override
  String repCount(int n) {
    return ', $n lần';
  }

  @override
  String get repListSep => ', ';

  @override
  String get wsfDangerHoldHint => 'Giữ để xác nhận';

  @override
  String get settingsMoreLabelNotesFolder => 'Thư mục mặc định cho ghi chú mới';

  @override
  String get settingsMoreLabelNotesFontScale => 'Cỡ chữ trình soạn thảo';

  @override
  String get settingsMoreLabelNotesLineHeight => 'Giãn dòng';

  @override
  String get settingsMoreLabelNotesAutoChecklist => 'Gõ [] thành checklist';

  @override
  String get settingsMoreLabelNotesSpell => 'Kiểm tra chính tả';

  @override
  String get settingsMoreLabelNotesOpenLast => 'Mở lại ghi chú đang sửa dở';

  @override
  String get settingsMoreLabelGestSwipeL => 'Vuốt trái trên ghi chú';

  @override
  String get settingsMoreLabelGestSwipeR => 'Vuốt phải trên ghi chú';

  @override
  String get settingsMoreLabelGestLong => 'Nhấn giữ một ghi chú';

  @override
  String get settingsMoreLabelGestFab => 'Nút + chạm một lần';

  @override
  String get settingsMoreLabelFbHaptics => 'Rung phản hồi';

  @override
  String get settingsMoreLabelFbSounds => 'Âm thanh thao tác';

  @override
  String get settingsMoreLabelLookAccent => 'Màu nhấn';

  @override
  String get settingsMoreLabelLookDensity => 'Mật độ';

  @override
  String get settingsMoreLabelLookRadius => 'Độ bo góc';

  @override
  String get settingsMoreLabelLookTouch => 'Vùng chạm tối thiểu';

  @override
  String get settingsMoreLabelLookHand => 'Tay thuận';

  @override
  String get settingsMoreLabelLookReach => 'Tầm với của ngón cái';

  @override
  String get settingsMoreLabelLookOnehand => 'Chế độ một tay';

  @override
  String get settingsMoreLabelSetupDone => 'Tùy chỉnh lần đầu';

  @override
  String get settingsMoreLabelSetupOffered => 'Đã gợi ý tùy chỉnh lần đầu';

  @override
  String get settingsMoreLabelWeekDragHint =>
      'Đã xem gợi ý kéo để tạo (lịch tuần)';

  @override
  String get settingsMoreLabelNotesFabHint => 'Đã xem gợi ý giữ nút + chọn mẫu';

  @override
  String get smartDefaultTodo => 'Việc cần làm';

  @override
  String get smartDefaultWeek => 'Mới sửa tuần này';

  @override
  String get noteTimeWd1 => 'T2';

  @override
  String get noteTimeWd2 => 'T3';

  @override
  String get noteTimeWd3 => 'T4';

  @override
  String get noteTimeWd4 => 'T5';

  @override
  String get noteTimeWd5 => 'T6';

  @override
  String get noteTimeWd6 => 'T7';

  @override
  String get noteTimeWd7 => 'CN';

  @override
  String settingsLogDays(int n) {
    return '$n ngày';
  }

  @override
  String get tplMeetName => 'Họp';

  @override
  String get tplMeetDesc =>
      'Thời gian, người dự, chương trình, quyết định và công việc.';

  @override
  String get tplMeetTitle => 'Họp: [Chủ đề]';

  @override
  String get tplMeetTime => 'Thời gian';

  @override
  String get tplMeetTimeBody => '[Ngày] · [Giờ] · [Phòng]';

  @override
  String get tplMeetAttendees => 'Người tham dự';

  @override
  String get tplMeetAttendeesBody => '[@người tham dự]';

  @override
  String get tplMeetAgenda => 'Chương trình';

  @override
  String get tplMeetAgenda1 => '1. Cập nhật tiến độ';

  @override
  String get tplMeetAgenda2 => '2. Vấn đề cần quyết';

  @override
  String get tplMeetDecisions => 'Quyết định';

  @override
  String get tplDash => '—';

  @override
  String get tplMeetTasks => 'Công việc';

  @override
  String get tplMeetTaskBody => '[Việc] — @người — hạn';

  @override
  String get tplRetroName => 'Retro';

  @override
  String get tplRetroDesc =>
      'Nhìn lại sprint: điều tốt, điều cần cải thiện, hành động.';

  @override
  String get tplRetroTitle => 'Retro sprint [số]';

  @override
  String get tplRetroGood => 'Tốt';

  @override
  String get tplBullet => '• ';

  @override
  String get tplRetroImprove => 'Cần cải thiện';

  @override
  String get tplRetroTry => 'Thử nghiệm';

  @override
  String get tplRetroActions => 'Hành động';

  @override
  String get tplRetroActionBody => '[Hành động] — @người';

  @override
  String get tplTodoName => 'Danh sách công việc';

  @override
  String get tplTodoDesc => 'Danh sách ô tích gọn cho một ngày hoặc một tuần.';

  @override
  String get tplTodoTitle => 'Công việc tuần này';

  @override
  String get tplTodoPriority => 'Ưu tiên';

  @override
  String get tplTodoFirst => '[Việc quan trọng nhất]';

  @override
  String get tplTodoSecond => '[Việc thứ hai]';

  @override
  String get tplTodoOther => 'Khác';

  @override
  String get tplMinName => 'Biên bản họp';

  @override
  String get tplMinDesc => 'Biên bản chuẩn song ngữ Việt–Nhật: 議事録.';

  @override
  String get tplMinTitle => '議事録 / Biên bản';

  @override
  String get tplMinWhen => '日時 · Thời gian';

  @override
  String get tplMinDateBody => '[2026/__/__] [__:__]';

  @override
  String get tplMinWho => '出席者 · Người dự';

  @override
  String get tplMinWhoBody => '[Tên những người có mặt]';

  @override
  String get tplMinTopics => '議題 · Nội dung';

  @override
  String get tplMinNum => '1. ';

  @override
  String get tplMinDecisions => '決定事項 · Quyết định';

  @override
  String get tplMinNext => '次回 · Lần họp sau';

  @override
  String get tplMinNextBody => '[日付]';

  @override
  String get lockRelockImmediately => 'Ngay';

  @override
  String get lockRelockOneMinute => '1 phút';

  @override
  String get lockRelockFiveMinutes => '5 phút';

  @override
  String get errRuleOnlyOwnerTransfer =>
      'Chỉ Chủ sở hữu mới chuyển được quyền sở hữu.';

  @override
  String get errRuleAlreadyOwner =>
      'Bạn đang là Chủ sở hữu rồi. Hãy chọn một thành viên khác.';

  @override
  String get errRuleRecipientNotMember =>
      'Người nhận phải đang là thành viên của không gian này.';

  @override
  String get errRuleYouNotMember =>
      'Bạn không còn là thành viên của không gian này.';

  @override
  String get errRuleOnlyMemberDelete =>
      'Bạn là thành viên duy nhất. Muốn bỏ không gian này, hãy xóa nó.';

  @override
  String get errRuleOwnerMustTransfer =>
      'Hãy chuyển quyền Chủ sở hữu cho người khác trước khi rời.';

  @override
  String get errRulePersonGone => 'Người này không còn trong không gian.';

  @override
  String get errRuleUseLeaveInstead =>
      'Muốn tự rời, hãy dùng \"Rời không gian\".';

  @override
  String get errRuleNoPermRemove => 'Bạn không có quyền xóa thành viên.';

  @override
  String get errRuleNoPermRemoveThis =>
      'Bạn không có quyền xóa thành viên này.';

  @override
  String get errRuleOnlyOwnerDelete =>
      'Chỉ Chủ sở hữu mới xóa được không gian làm việc.';

  @override
  String get errRuleNameMismatch => 'Tên bạn gõ chưa khớp với tên không gian.';

  @override
  String get errEventTitleEmpty => 'Nhập tên sự kiện trước khi lưu.';

  @override
  String get errTaskTitleEmpty => 'Nhập tên việc trước khi thêm.';

  @override
  String get errTagNameEmpty => 'Hãy nhập tên thẻ';

  @override
  String get errFolderNameEmpty => 'Hãy nhập tên thư mục';

  @override
  String get errTemplateNameEmpty => 'Hãy nhập tên mẫu';

  @override
  String get errTagTaken => 'Đã có thẻ này';

  @override
  String get errFolderNameTaken => 'Đã có thư mục tên này';

  @override
  String get errTemplateNameTaken => 'Đã có mẫu tên này';

  @override
  String wsUndoLeftDays(int n) {
    return 'còn $n ngày';
  }

  @override
  String wsUndoLeftHours(int n) {
    return 'còn $n giờ';
  }

  @override
  String wsUndoLeftMinutes(int n) {
    return 'còn $n phút';
  }

  @override
  String get wsUndoLeftSoon => 'sắp hết hạn';

  @override
  String authReasonUnlockApp(String app) {
    return 'Mở khóa $app';
  }

  @override
  String get authReasonEnableLock => 'Bật khóa ứng dụng';

  @override
  String get authReasonDisableLock => 'Tắt khóa ứng dụng';

  @override
  String get authReasonOpenNote => 'Mở ghi chú đã khóa';

  @override
  String errEventLocationTooLong(int max) {
    return 'Địa điểm tối đa $max ký tự.';
  }

  @override
  String get errNoteLinkSaveFailed => 'Không lưu được liên kết ghi chú';

  @override
  String routeNotFound(String uri) {
    return 'Không tìm thấy: $uri';
  }

  @override
  String get syncRejFallbackTitle => 'Thay đổi';

  @override
  String presenceLabelOne(String names) {
    return 'Đang xem: $names';
  }

  @override
  String presenceLabelMore(String names, int extra) {
    return 'Đang xem: $names và $extra người khác';
  }

  @override
  String get calQuickRepeatDaily => 'Lặp lại hằng ngày';

  @override
  String get calQuickRepeatWeekly => 'Lặp lại hằng tuần';

  @override
  String get calQuickRepeatMonthly => 'Lặp lại hằng tháng';

  @override
  String get calQuickRepeatYearly => 'Lặp lại hằng năm';

  @override
  String get storedCopyWord => 'bản sao';

  @override
  String get storedTeamTemplateDesc => 'Mẫu của team.';

  @override
  String get storedSmartFolderFallback => 'Thư mục thông minh';

  @override
  String get crashBlockTitle => 'Có lỗi xảy ra';

  @override
  String get crashBlockText =>
      'Màn này gặp sự cố nên không hiển thị được. Hãy thử lại, hoặc quay về Ghi chú.';

  @override
  String get crashBlockRetry => 'Thử lại';

  @override
  String get crashBlockHome => 'Về Ghi chú';

  @override
  String get exportEstimateLabel => 'Dung lượng ước tính';

  @override
  String get exportEstimateNone => 'Chưa chọn gì';

  @override
  String unreadBadgeLabel(int count) {
    return '$count chưa đọc';
  }

  @override
  String unreadElsewhereLabel(int count) {
    return '$count chưa đọc ở không gian khác';
  }

  @override
  String get errExportWriteFailed =>
      'Không tạo được tệp để chia sẻ. Hãy kiểm tra dung lượng trống rồi thử lại.';

  @override
  String get wsDefaultName => 'Không gian của tôi';

  @override
  String get authChooseLocalUser => 'Người dùng trên máy này';

  @override
  String get authProfileEmailLocal =>
      'Dữ liệu nằm trên máy này, chưa gắn với tài khoản nào.';

  @override
  String get settingsCalOpenWith => 'Khi mở lịch';

  @override
  String get settingsCalView => 'Kiểu xem mặc định';

  @override
  String get settingsCalViewHint =>
      'Lịch mở ở kiểu này lần đầu mỗi lần vào app; vẫn đổi nhanh được trong lịch.';

  @override
  String get settingsCalViewMonth => 'Tháng';

  @override
  String get settingsCalViewWeek => 'Tuần';

  @override
  String get settingsCalViewDay => 'Ngày';

  @override
  String get settingsCalViewList => 'Danh sách';

  @override
  String get authLoginEmailLabel => 'Email';

  @override
  String get authLoginPasswordLabel => 'Mật khẩu';

  @override
  String get authLoginSubmitIn => 'Đăng nhập';

  @override
  String get authLoginSubmitUp => 'Tạo tài khoản';

  @override
  String get authLoginToggleToUp => 'Chưa có tài khoản? Đăng ký';

  @override
  String get authLoginToggleToIn => 'Đã có tài khoản? Đăng nhập';

  @override
  String get authLoginForgot => 'Quên mật khẩu?';

  @override
  String get authLoginResetSent =>
      'Nếu email này có tài khoản, chúng tôi đã gửi thư đặt lại mật khẩu. Hãy kiểm tra hộp thư.';

  @override
  String get authLoginErrEmail => 'Email chưa đúng định dạng.';

  @override
  String get authLoginErrPasswordShort => 'Mật khẩu cần ít nhất 6 ký tự.';

  @override
  String get authLoginErrWrong => 'Email hoặc mật khẩu chưa đúng.';

  @override
  String get authLoginErrEmailInUse =>
      'Email này đã có tài khoản. Hãy đăng nhập.';

  @override
  String get authLoginErrWeak => 'Mật khẩu quá yếu. Hãy dùng ít nhất 6 ký tự.';

  @override
  String get authLoginErrTooMany =>
      'Thử quá nhiều lần. Hãy đợi một lúc rồi thử lại.';

  @override
  String get authLoginErrDisabled => 'Tài khoản này đã bị khóa.';

  @override
  String get settingsAccountViaEmail => 'Đăng nhập bằng email';

  @override
  String get syncHeadDisabled => 'Chưa bật đồng bộ';

  @override
  String get syncHeadDisabledText =>
      'Ghi chú, lịch và việc của bạn đang được lưu an toàn trên máy này. Bật đồng bộ để dùng trên nhiều máy.';

  @override
  String get syncHeadDisabledAccountText =>
      'Đồng bộ cần đăng nhập bằng tài khoản. Hiện bạn đang dùng bản lưu trên máy này.';

  @override
  String get syncHeadDisabledConsentText =>
      'Cần đồng ý các điều khoản trước khi đồng bộ.';

  @override
  String get syncHeadDisabledNoServerText =>
      'Chưa kết nối được máy chủ nên chưa đồng bộ được. Dữ liệu vẫn an toàn trên máy.';

  @override
  String get syncEnableBtn => 'Bật đồng bộ';

  @override
  String get syncChipDisabled => 'Chưa bật đồng bộ';

  @override
  String get syncAccountTitle => 'Đồng bộ lên tài khoản';

  @override
  String get syncAccountSubOn =>
      'Đang đồng bộ ghi chú, lịch và việc với tài khoản của bạn';

  @override
  String get syncAccountSubOff => 'Đang tắt: dữ liệu chỉ ở trên máy này';

  @override
  String get syncAccountNeedAccount =>
      'Cần đăng nhập bằng tài khoản email để dùng';

  @override
  String get syncAccountNeedConsent => 'Cần đồng ý các điều khoản trước';

  @override
  String get syncAccountNoServer => 'Chưa kết nối được máy chủ';

  @override
  String get syncOptInTitle => 'Đồng bộ lên tài khoản của bạn?';

  @override
  String get syncOptInText =>
      'Nếu bật, ghi chú, lịch và việc của bạn được lưu thêm trên máy chủ Google Cloud (Firebase, Đài Loan), gắn với tài khoản của bạn, để dùng trên nhiều máy. Ghi chú đang khóa không bao giờ rời khỏi máy này. Bạn có thể tắt bất cứ lúc nào trong Cài đặt › Đồng bộ.';

  @override
  String get syncOptInEnable => 'Bật đồng bộ';

  @override
  String get syncOptInLater => 'Để sau, chỉ lưu trên máy';

  @override
  String get syncLocalOnly => 'Chỉ ở máy này';

  @override
  String get syncLocalOnlyHint =>
      'Ghi chú đang khóa không được đồng bộ lên tài khoản.';

  @override
  String get syncHeadErrorPermissionText =>
      'Máy chủ chưa cho phép đồng bộ (cấu hình phía máy chủ chưa sẵn sàng). Thay đổi của bạn vẫn an toàn trên máy và sẽ được gửi khi máy chủ sẵn sàng.';

  @override
  String get authDelConfirmPasswordHint => 'Mật khẩu';

  @override
  String get authDelConfirmVerifyBtn => 'Xác minh mật khẩu';

  @override
  String get authDelRunning => 'Đang xóa dữ liệu của tài khoản trên máy chủ…';

  @override
  String get authDelErrCloudNetwork =>
      'Mất kết nối giữa chừng nên mới xóa được một phần. Nối lại mạng rồi chạm Thử lại để xóa tiếp. Mở app lần sau, việc xóa cũng tự tiếp tục.';

  @override
  String get authDelErrCloudPermission =>
      'Máy chủ từ chối thao tác xóa (cấu hình phía máy chủ chưa sẵn sàng). Chưa xóa gì thêm; dữ liệu trên máy vẫn nguyên.';

  @override
  String get authDelRetry => 'Thử lại';

  @override
  String get authDelDoneCloud1 =>
      'Dữ liệu của tài khoản đã được xóa khỏi máy chủ';

  @override
  String get authDelDoneCloud2 =>
      'Tài khoản đăng nhập đã bị xóa; không đăng nhập lại bằng tài khoản này được';

  @override
  String get authDelDoneCloud3 =>
      'Dữ liệu đang có trên máy này được giữ nguyên';

  @override
  String get syncErrorDetailLabel => 'Chi tiết kỹ thuật';

  @override
  String get syncHeadDisabledFirebaseText =>
      'Firebase chưa khởi tạo được nên chưa có tài khoản thật và chưa đồng bộ được. Dữ liệu vẫn an toàn trên máy.';

  @override
  String get dailyBannerTitle => 'Một ghi chú chung cho cả không gian';

  @override
  String get dailyBannerSub =>
      'Mỗi ngày chỉ có một ghi chú; ai trong không gian mở cũng vào cùng bản này.';

  @override
  String dailyGhostTitle(String dm) {
    return 'Chưa có ghi chú cho $dm';
  }

  @override
  String get dailyGhostText =>
      'Bắt đầu gõ hoặc chạm bên dưới để tạo. Cả team sẽ thấy cùng một ghi chú.';

  @override
  String get dailyGhostTextSolo => 'Bắt đầu gõ hoặc chạm bên dưới để tạo.';

  @override
  String get dailyGhostViewOnly =>
      'Bạn chỉ có quyền xem nên không tạo được ghi chú mới.';

  @override
  String get dailyCreate => 'Tạo ghi chú';

  @override
  String get dailyHint => 'Bắt đầu gõ…';

  @override
  String get dailyTemplateBtn => 'Chèn mẫu theo ngày';

  @override
  String get dailyTplGoals => 'Mục tiêu hôm nay';

  @override
  String get dailyTplDone => 'Đã làm';

  @override
  String get dailyTplBlockers => 'Vướng mắc';

  @override
  String get dailyTplTomorrow => 'Việc ngày mai';

  @override
  String get dailyTasksTitle => 'Việc từ ghi chú này';

  @override
  String get dailyTasksNone =>
      'Ngày này chưa có công việc nào gắn với ghi chú hằng ngày.';

  @override
  String get dailyToCalendar => 'Xem cả ngày trên lịch';

  @override
  String get dailySwipeHint => 'Vuốt ngang để đổi ngày';

  @override
  String get dailySaved => 'Đã lưu';

  @override
  String get dailySavedOffline => 'Đã lưu trên máy · chưa đồng bộ';

  @override
  String get dailySaveFailed => 'Chưa lưu được, thử lại sau';

  @override
  String get dailyEditorLabel => 'Nội dung ghi chú hằng ngày';

  @override
  String get localMigTitle => 'Đưa dữ liệu trên máy này vào tài khoản?';

  @override
  String get localMigText =>
      'Đây là dữ liệu bạn tạo khi chưa đăng nhập. Đưa vào tài khoản để dùng ở mọi thiết bị.';

  @override
  String localMigCounts(int notes, int tasks, int events) {
    return '$notes ghi chú · $tasks việc · $events sự kiện';
  }

  @override
  String get localMigKeepNote =>
      'Dù chọn gì, dữ liệu trên máy này không bị xóa. Ghi chú đã khóa vẫn chỉ ở máy này, không đồng bộ.';

  @override
  String get localMigDo => 'Đưa vào tài khoản';

  @override
  String get localMigLater => 'Để sau';

  @override
  String get localMigNever => 'Không đưa';

  @override
  String get localMigRunning => 'Đang đưa dữ liệu vào…';

  @override
  String localMigProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String get localMigDoneTitle => 'Đã đưa xong';

  @override
  String localMigDoneText(int notes, int tasks, int events) {
    return 'Đã đưa $notes ghi chú, $tasks việc, $events sự kiện vào tài khoản.';
  }

  @override
  String localMigLockedNote(int n) {
    return '$n ghi chú khóa vẫn chỉ ở máy này, không đồng bộ.';
  }

  @override
  String localMigBroken(int n) {
    return '$n mục không đọc được nên đã bỏ qua.';
  }

  @override
  String get localMigFailTitle => 'Chưa đưa xong';

  @override
  String get localMigFailText =>
      'Phần đã đưa được vẫn giữ nguyên. Bạn có thể thử lại ngay, hoặc app sẽ hỏi tiếp lần mở sau.';

  @override
  String get localMigRetry => 'Thử lại';

  @override
  String get localMigClose => 'Đóng';

  @override
  String get localDataTitle => 'Dữ liệu trên máy này';

  @override
  String get localDataLead =>
      'Những gì bạn tạo trước khi đăng nhập vẫn nằm trên máy này. Bạn có thể đưa vào tài khoản bất cứ lúc nào; không có gì bị xóa khỏi máy.';

  @override
  String get localDataNone =>
      'Máy này không có dữ liệu chưa đăng nhập, hoặc bạn chưa đăng nhập tài khoản thật nên chưa thể đưa vào.';

  @override
  String get localDataStateNever => 'Chưa đưa vào tài khoản';

  @override
  String get localDataStateDone => 'Đã đưa vào tài khoản';

  @override
  String get localDataStateInProgress => 'Đang đưa dở, chưa xong';

  @override
  String get localDataMove => 'Đưa vào tài khoản';

  @override
  String get localDataResume => 'Tiếp tục đưa';

  @override
  String localDataUndoInfo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days ngày',
    );
    return 'Bạn có thể hoàn tác trong $_temp0 nữa. Chỉ gỡ bản ghi do lần đưa tạo mà bạn chưa sửa.';
  }

  @override
  String get localDataUndo => 'Hoàn tác lần đưa';

  @override
  String get localDataUndoAskTitle => 'Gỡ những gì vừa đưa khỏi tài khoản?';

  @override
  String get localDataUndoAskText =>
      'Chỉ gỡ bản ghi do lần đưa tạo mà bạn chưa sửa. Bản gốc trên máy này không bị đụng tới và bạn có thể đưa lại sau.';

  @override
  String get localDataUndoConfirm => 'Hoàn tác';

  @override
  String get localDataUndoCancel => 'Giữ lại';

  @override
  String localDataUndoResult(int removed) {
    String _temp0 = intl.Intl.pluralLogic(
      removed,
      locale: localeName,
      other: '$removed bản ghi',
    );
    return 'Đã gỡ $_temp0 khỏi tài khoản.';
  }

  @override
  String localDataUndoKept(int kept) {
    String _temp0 = intl.Intl.pluralLogic(
      kept,
      locale: localeName,
      other: '$kept bản ghi',
    );
    return 'Giữ lại $_temp0 bạn đã sửa hoặc còn đang dùng.';
  }

  @override
  String get localMigPausedTitle => 'Tạm dừng';

  @override
  String get localMigPausedText =>
      'Hàng đợi gửi đang đầy hoặc đã chạm hạn mức. Những gì đã đưa được giữ nguyên; bấm Tiếp tục sau ít phút hoặc ngày mai.';

  @override
  String get localMigResume => 'Tiếp tục';

  @override
  String get settingsCatItemLocalDataTitle => 'Dữ liệu trên máy này';

  @override
  String get settingsCatItemLocalDataDesc =>
      'Đưa vào tài khoản, hoàn tác trong 7 ngày';

  @override
  String get authLoginOr => 'hoặc';

  @override
  String get authProviderUnavailableNotBuilt => 'Chưa khả dụng trong bản này';

  @override
  String get authProviderUnavailableNotConfigured =>
      'Chưa cấu hình cho bản này';

  @override
  String get authProviderUnavailablePlatform => 'Chưa hỗ trợ trên thiết bị này';

  @override
  String get authLoginErrNotConfigured =>
      'Cách đăng nhập này chưa được cấu hình. Hãy dùng email hoặc thử lại sau.';

  @override
  String get authLoginErrAccountExists =>
      'Email này đã có tài khoản đăng ký bằng cách khác. Hãy đăng nhập bằng cách đó trước, tài khoản sẽ được liên kết tự động.';

  @override
  String wsLostNotice(String name) {
    return 'Bạn không còn ở “$name” nên đã chuyển về không gian cá nhân';
  }

  @override
  String get wsLostNoticeUnknown =>
      'Bạn không còn ở không gian vừa mở nên đã chuyển về không gian cá nhân';

  @override
  String get reminderWorkspaceGone =>
      'Lời nhắc này thuộc một không gian bạn không còn ở nên không mở được';

  @override
  String get reminderWorkspaceUnreachable =>
      'Chưa mở được không gian của lời nhắc này. Kiểm tra mạng rồi thử lại.';

  @override
  String get authLoginErrRevoke =>
      'Không thu hồi được quyền đăng nhập Apple nên chưa xóa gì. Hãy thử lại.';

  @override
  String get authDelConfirmVerifyGoogle => 'Xác minh bằng Google';

  @override
  String get authDelConfirmVerifyApple => 'Xác minh bằng Apple';

  @override
  String get authDelAppleByHand =>
      'Bạn cũng đăng nhập bằng Apple. Máy này không gỡ được quyền đó: sau khi xóa, hãy vào Cài đặt trên thiết bị Apple, mở tên bạn, chọn Đăng nhập bằng Apple rồi gỡ ứng dụng này.';

  @override
  String get authDelAppleOtherDevice =>
      'Tài khoản này chỉ đăng nhập bằng Apple nên cần xác minh trên iPhone hoặc iPad. Hãy mở ứng dụng ở đó để xóa tài khoản.';

  @override
  String get authErrWrongAccount =>
      'Đây không phải tài khoản đang đăng nhập. Hãy chọn đúng tài khoản.';

  @override
  String get inviteLinkHint =>
      'Hoặc gửi liên kết: bấm vào là mở thẳng lời mời trong app (chỉ xem trước, chưa tham gia)';

  @override
  String get inviteLinkCopy => 'Sao chép liên kết';

  @override
  String get inviteLinkCopied => 'Đã sao chép liên kết';

  @override
  String get inviteLinkSend => 'Gửi liên kết';

  @override
  String inviteLinkShareText(String app) {
    return 'Lời mời vào không gian trong $app';
  }

  @override
  String get reauthTitle => 'Xác minh lại để tiếp tục';

  @override
  String get reauthText =>
      'Thao tác này cần bạn vừa đăng nhập. Xác minh xong, app làm tiếp ngay; bạn không bị đăng xuất.';

  @override
  String get reauthAppleOtherDevice =>
      'Tài khoản này chỉ đăng nhập bằng Apple nên cần xác minh trên iPhone hoặc iPad. Hãy làm thao tác này trên thiết bị đó.';

  @override
  String get authProfileEmailApple =>
      'Lấy từ tài khoản Apple (có thể là email ẩn do Apple tạo), không sửa ở đây.';

  @override
  String get authProfileEmailPassword =>
      'Email bạn dùng để đăng nhập, không sửa ở đây.';

  @override
  String get memberUnnamed => 'thành viên này';

  @override
  String get wsTransferTargetHead => 'Người nhận quyền chủ';

  @override
  String get wsTransferAmbiguous =>
      'Có nhiều thành viên chưa đặt tên nên không phân biệt được. Hãy nhờ người này đặt tên trong Hồ sơ trước.';

  @override
  String get authDelOwnerLoadFail =>
      'Chưa kiểm tra được không gian bạn đang làm chủ. Cần có mạng để tiếp tục.';

  @override
  String get offlineLocalOnly => 'Ngoại tuyến — thay đổi lưu trên máy này';

  @override
  String get savedLocalOnly => 'Đã lưu trên máy này.';

  @override
  String get settingsMoreOfflineLeadLocal =>
      'Ghi chú, sự kiện và việc của bạn nằm trên máy này nên đọc và sửa được khi không có mạng.';

  @override
  String get connectivityResultNowLocal =>
      'Làm được ngay. Thay đổi lưu trên máy này.';

  @override
  String get settingsSyncRuleNoneLocal => 'Giữ lại trên máy này.';

  @override
  String get shareSendFailed => 'Chưa gửi được. Bạn vẫn sao chép được.';

  @override
  String get findReplaceToggle => 'Thay thế';

  @override
  String get findReplaceHint => 'Thay bằng…';

  @override
  String get findReplaceOne => 'Thay';

  @override
  String get findReplaceAll => 'Thay tất cả';

  @override
  String findReplaced(int n) {
    return 'Đã thay $n chỗ';
  }

  @override
  String get findReplaceMarksHint => 'Khi thay thế, chữ phải khớp đúng dấu.';

  @override
  String get findReplaceFailed => 'Chưa thay được. Mở lại ghi chú rồi thử lại.';

  @override
  String trashDeletedAt(String when) {
    return 'Đã xóa · $when';
  }

  @override
  String get tplSaveTitle => 'Lưu thành mẫu';

  @override
  String get tplSaveName => 'Tên mẫu';

  @override
  String get tplSaveDropped =>
      'Không kèm tệp đính kèm, bình luận và người được giao.';

  @override
  String get tplSaveAction => 'Lưu mẫu';

  @override
  String get tplSavedFromNote => 'Đã lưu thành mẫu';

  @override
  String get tplSavedView => 'Xem mẫu';

  @override
  String get settingsCalReminder => 'Lời nhắc mặc định';

  @override
  String get settingsCalReminderHint =>
      'Chỉ áp cho sự kiện tạo mới. Vẫn sửa riêng từng sự kiện được.';

  @override
  String get settingsCalReminderTimed => 'Sự kiện có giờ';

  @override
  String get settingsCalReminderAllDay =>
      'Sự kiện cả ngày (nhắc theo mốc 9:00)';

  @override
  String get settingsCalReminderSameDay => '9:00 cùng ngày';

  @override
  String get wsfAskNewLinkPlain => 'Nhắn người mời xin liên kết mới';

  @override
  String get wsfAskNewInvitePlain => 'Nhắn người mời xin lời mời mới';

  @override
  String get wsfInviteExpiredTextPlain =>
      'Liên kết mời này đã hết hạn. Hãy xin người mời một liên kết mới.';

  @override
  String get wsfWrongAccountPlain =>
      'Lời mời này gửi tới một tài khoản khác. Hãy đăng nhập đúng tài khoản.';

  @override
  String get wsfAskShared => 'Đã chia sẻ lời nhắn';

  @override
  String get wsfAskShareText =>
      'Lời mời bạn gửi mình không còn dùng được. Bạn gửi giúp mình một lời mời mới nhé.';

  @override
  String get edGoneTrashed =>
      'Ghi chú này đang ở thùng rác. Chữ bạn vừa gõ chưa được lưu. Khôi phục để soạn tiếp.';

  @override
  String get edGoneTrashedClean =>
      'Ghi chú này đang ở thùng rác. Khôi phục để soạn tiếp.';

  @override
  String get edGoneTrashedView => 'Ghi chú này đang ở thùng rác.';

  @override
  String get edGonePurged =>
      'Ghi chú này đã bị xóa hẳn ở nơi khác. Giữ nội dung thành ghi chú mới để không mất.';

  @override
  String get edGonePurgedView => 'Ghi chú này đã bị xóa hẳn.';

  @override
  String get edGoneRestore => 'Khôi phục';

  @override
  String get edGoneKeep => 'Giữ thành ghi chú mới';

  @override
  String get edGoneClose => 'Đóng';

  @override
  String get edGoneFailed =>
      'Chưa làm được. Chữ vẫn còn trên màn hình, hãy thử lại.';

  @override
  String get syncHeadFirstDownload => 'Đang tải dữ liệu lần đầu';

  @override
  String get syncHeadFirstDownloadText =>
      'Ghi chú, lịch và việc đang được tải về máy này. Bạn cứ dùng app bình thường.';

  @override
  String get notifMarkRead => 'Đánh dấu đã đọc';

  @override
  String get prefsSaveFailed =>
      'Chưa lưu được cài đặt trên máy này. Lần mở ứng dụng sau có thể trở lại như cũ.';

  @override
  String get reminderScheduleFailed =>
      'Một số lời nhắc chưa đặt được trên máy này.';

  @override
  String get imagePanLeft => 'Xem phần bên trái';

  @override
  String get imagePanRight => 'Xem phần bên phải';

  @override
  String get imagePanUp => 'Xem phần phía trên';

  @override
  String get imagePanDown => 'Xem phần phía dưới';

  @override
  String wsLostNoticeUnsent(String name, int n) {
    return 'Bạn không còn ở “$name” nên đã chuyển về không gian cá nhân. $n thay đổi chưa gửi không được giữ lại.';
  }

  @override
  String wsLostNoticeUnknownUnsent(int n) {
    return 'Bạn không còn ở không gian vừa mở nên đã chuyển về không gian cá nhân. $n thay đổi chưa gửi không được giữ lại.';
  }

  @override
  String wsLostUnsentElsewhere(int n) {
    return 'Bạn không còn ở một không gian chung. $n thay đổi chưa gửi ở đó không được giữ lại.';
  }

  @override
  String get edSizeNear =>
      'Ghi chú sắp quá mức đồng bộ được (khoảng 900 KB). Hãy tách bớt sang ghi chú khác.';

  @override
  String get edSizeOver =>
      'Ghi chú quá lớn nên chưa đồng bộ được. Chữ vẫn còn đủ trên máy này; cắt bớt hoặc tách ghi chú để đồng bộ lại.';

  @override
  String get dbFailTitle => 'Chưa mở được dữ liệu trên máy';

  @override
  String get dbFailNewer =>
      'Dữ liệu này do bản app mới hơn tạo ra. Hãy cập nhật app. Dữ liệu vẫn còn nguyên.';

  @override
  String get dbFailCorrupt =>
      'Tệp dữ liệu bị hỏng nên chưa đọc được. App giữ nguyên tệp, không xóa. Đừng gỡ app vì gỡ là mất tệp này.';

  @override
  String get dbFailFull =>
      'Máy không còn đủ chỗ trống. Hãy giải phóng dung lượng rồi thử lại. Dữ liệu vẫn còn nguyên.';

  @override
  String get dbFailOther =>
      'Có lỗi khi mở dữ liệu. App giữ nguyên tệp, không xóa. Hãy thử lại.';

  @override
  String get dbFailRetry => 'Thử lại';

  @override
  String get edBlockNewer =>
      'Khối từ phiên bản app mới hơn, chỉ đọc. Cập nhật app để sửa.';

  @override
  String importProgress(int done, int total) {
    return 'Đang nhập $done/$total';
  }

  @override
  String get importStop => 'Dừng nhập';

  @override
  String get importStopped => 'Đã dừng. Chưa có gì được nhập.';

  @override
  String get settingsPrefsExportReimport =>
      'Muốn nhập lại vào app, chọn định dạng có dữ liệu JSON. Bản nhập lại không gồm bình luận, tệp đính kèm, lịch sử phiên bản, ghi chú trong thùng rác và ghi chú lớn hơn 900 KB. Khi đồng bộ, máy khác không nhận ghim và thấy ngày nhập.';

  @override
  String settingsPrefsExportTooBig(int mb) {
    return 'Bản này lớn hơn $mb MB nên app chưa nhập lại được. Hãy bỏ bớt phần dữ liệu.';
  }

  @override
  String get dbRescue => 'Lưu phần còn đọc được';

  @override
  String get dbRescueBusy => 'Đang đọc dữ liệu…';

  @override
  String dbRescueDone(int notes, int events, int tasks) {
    return 'Đã đóng gói $notes ghi chú, $events sự kiện, $tasks việc. Tệp đính kèm không có trong bản này.';
  }

  @override
  String dbRescueLost(int count) {
    return '$count mục không đọc được.';
  }

  @override
  String get dbRescueLostUnknown =>
      'Có phần không đọc được, không rõ bao nhiêu.';

  @override
  String dbRescuePartial(int count) {
    return '$count ghi chú chỉ lấy được một phần.';
  }

  @override
  String dbRescueLocked(int count) {
    return '$count mục của ghi chú đang khóa không được đưa vào.';
  }

  @override
  String get dbRescueNothing => 'Không đọc được mục nào từ tệp này.';

  @override
  String get dbRescueCancelled => 'Chưa lưu. Bấm lại để chọn nơi lưu.';

  @override
  String get dbRescueFail =>
      'Không tạo được tệp. Có thể máy không còn đủ chỗ trống.';

  @override
  String get dbFresh => 'Bắt đầu với dữ liệu trống';

  @override
  String get dbFreshConfirm =>
      'Tệp hỏng được đổi tên và giữ lại trên máy, app không xóa. App sẽ tạo tệp dữ liệu mới, trống.';

  @override
  String dbFreshUnsent(int count) {
    return '$count thay đổi chưa gửi sẽ không lên máy chủ.';
  }

  @override
  String get dbFreshUnsentUnknown =>
      'Không rõ còn bao nhiêu thay đổi chưa gửi. Chúng sẽ không lên máy chủ.';

  @override
  String dbFreshLocked(int count) {
    return '$count mục của ghi chú đang khóa không có trong tệp đã lưu và sẽ không hiện lại.';
  }

  @override
  String get dbFreshThenSync => 'Sau đó dữ liệu được tải lại từ máy chủ.';

  @override
  String get dbFreshThenImport =>
      'Sau đó app mở màn Nhập để bạn nhập lại tệp vừa lưu.';

  @override
  String get dbFreshYes => 'Tạo dữ liệu trống';

  @override
  String get dbFreshNo => 'Hủy';

  @override
  String get dbFreshFail =>
      'Chưa tạo được dữ liệu mới. Tệp cũ còn nguyên, hãy thử lại.';

  @override
  String get keptHead => 'Bản dữ liệu hỏng đang giữ lại';

  @override
  String get keptInfo =>
      'Những bản này còn nằm trên máy cho tới khi bạn xóa. App không tự xóa.';

  @override
  String get keptDelete => 'Xóa bản này';

  @override
  String get keptDeleteTitle => 'Xóa hẳn bản này?';

  @override
  String get keptDeleteText =>
      'Không lấy lại được. Nếu còn cần, hãy lưu phần còn đọc được trước.';

  @override
  String get keptDeleteYes => 'Xóa hẳn';

  @override
  String get keptDeleteNo => 'Giữ lại';

  @override
  String get keptDeleteFail =>
      'Chưa xóa được. Bản này còn trên máy, hãy thử lại.';

  @override
  String get keptMoving =>
      'Bản này đang chuyển dở. Mở lại app để làm nốt rồi mới xóa được.';

  @override
  String exportLimitNotes(int count, int max) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Có $countString ghi chú, quá mức $maxString mỗi lần nhập: tệp này sẽ không nhập lại được.';
  }

  @override
  String exportLimitEvents(int count, int max) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Có $countString sự kiện, quá mức $maxString mỗi lần nhập: tệp này sẽ không nhập lại được.';
  }

  @override
  String exportLimitTasks(int count, int max) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Có $countString việc, quá mức $maxString mỗi lần nhập: tệp này sẽ không nhập lại được.';
  }

  @override
  String exportLimitTemplates(int count, int max) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Có $countString mẫu, quá mức $maxString mỗi lần nhập: tệp này sẽ không nhập lại được.';
  }

  @override
  String exportLimitFiles(int count, int max) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Gói có $countString tệp, quá mức $maxString mỗi lần nhập: tệp này sẽ không nhập lại được.';
  }

  @override
  String exportLimitHuge(int count, int max) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return '$countString ghi chú lớn hơn $maxString KB sẽ bị bỏ qua khi nhập lại.';
  }

  @override
  String get exportLimitKeep => 'Bạn vẫn tạo được tệp để lưu giữ.';

  @override
  String exportLimitUnzipped(int count, int max) {
    return 'Dữ liệu trong tệp nặng $count MB khi giải nén, quá mức $max MB: tệp này sẽ không nhập lại được.';
  }

  @override
  String get dbWriteFailed => 'Chưa lưu được thay đổi vào máy. Hãy thử lại.';

  @override
  String get errDiskFull =>
      'Máy không còn đủ chỗ trống. Hãy giải phóng dung lượng rồi thử lại. Dữ liệu vẫn còn nguyên.';

  @override
  String syncQueueMore(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Còn $countString thay đổi nữa';
  }
}
