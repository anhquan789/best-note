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
  String get noteActLockedHint =>
      'Bạn chỉ có quyền xem nên Di chuyển, Gắn thẻ, Nhân đôi và Xóa bị khóa. Ghim vẫn dùng được.';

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
  String noteActSemanticsLocked(String label) {
    return '$label (bị khóa vì chỉ có quyền xem)';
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
  String get notesCreate => 'Tạo ghi chú';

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
  String get newNoteViewOnlyText =>
      'Vai trò hiện tại của bạn ở Studio Hoa Mai chưa cho tạo ghi chú. Nhờ Quản trị viên nâng quyền, hoặc chuyển sang không gian làm việc khác.';

  @override
  String get notesSwitchWorkspace => 'Chuyển không gian làm việc';

  @override
  String get notesSwitchSoon => 'Màn chuyển không gian sẽ có ở bước sau';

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
  String get notesSoon => 'Màn này sẽ có ở bước sau';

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
}
