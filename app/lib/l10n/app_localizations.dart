import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('vi'),
  ];

  /// No description provided for @settingsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get settingsTitle;

  /// No description provided for @commonBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get commonBack;

  /// No description provided for @settingsSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm cài đặt'**
  String get settingsSearchHint;

  /// No description provided for @aboutTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp và phiên bản'**
  String get aboutTitle;

  /// No description provided for @aboutVersion.
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản'**
  String get aboutVersion;

  /// No description provided for @aboutVersionLine.
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản {version}'**
  String aboutVersionLine(String version);

  /// No description provided for @aboutBuild.
  ///
  /// In vi, this message translates to:
  /// **'Bản dựng'**
  String get aboutBuild;

  /// No description provided for @aboutPlatform.
  ///
  /// In vi, this message translates to:
  /// **'Nền tảng'**
  String get aboutPlatform;

  /// No description provided for @aboutOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — liên kết web (trang hỗ trợ, chính sách) chưa mở được'**
  String get aboutOffline;

  /// No description provided for @aboutSupport.
  ///
  /// In vi, this message translates to:
  /// **'Hỗ trợ'**
  String get aboutSupport;

  /// No description provided for @aboutMail.
  ///
  /// In vi, this message translates to:
  /// **'Gửi email cho hỗ trợ'**
  String get aboutMail;

  /// No description provided for @aboutCopiedMail.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép địa chỉ email hỗ trợ'**
  String get aboutCopiedMail;

  /// No description provided for @aboutLangs.
  ///
  /// In vi, this message translates to:
  /// **'Hỗ trợ bằng'**
  String get aboutLangs;

  /// No description provided for @aboutLangsSub.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt · 日本語 · English'**
  String get aboutLangsSub;

  /// No description provided for @aboutInfoTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin để kèm khi báo lỗi'**
  String get aboutInfoTitle;

  /// No description provided for @aboutCopyInfo.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép thông tin'**
  String get aboutCopyInfo;

  /// No description provided for @aboutCopiedInfo.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép thông tin phiên bản'**
  String get aboutCopiedInfo;

  /// No description provided for @aboutLegal.
  ///
  /// In vi, this message translates to:
  /// **'Pháp lý'**
  String get aboutLegal;

  /// No description provided for @aboutPrivacy.
  ///
  /// In vi, this message translates to:
  /// **'Chính sách quyền riêng tư'**
  String get aboutPrivacy;

  /// No description provided for @aboutTerms.
  ///
  /// In vi, this message translates to:
  /// **'Điều khoản sử dụng'**
  String get aboutTerms;

  /// No description provided for @aboutCopyright.
  ///
  /// In vi, this message translates to:
  /// **'© 2026 {app}'**
  String aboutCopyright(String app);

  /// No description provided for @helpTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get helpTitle;

  /// No description provided for @helpFaq.
  ///
  /// In vi, this message translates to:
  /// **'Câu hỏi thường gặp'**
  String get helpFaq;

  /// No description provided for @faq1Q.
  ///
  /// In vi, this message translates to:
  /// **'App có dùng được khi không có mạng không?'**
  String get faq1Q;

  /// No description provided for @faq1A.
  ///
  /// In vi, this message translates to:
  /// **'Có. Ghi chú và lịch được lưu ngay trên máy nên bạn xem và sửa được mà không cần mạng.'**
  String get faq1A;

  /// No description provided for @faq2Q.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú đã xóa có lấy lại được không?'**
  String get faq2Q;

  /// No description provided for @faq2A.
  ///
  /// In vi, this message translates to:
  /// **'Có. Ghi chú nằm trong thùng rác một thời gian trước khi bị xóa hẳn; bạn khôi phục từ đó.'**
  String get faq2A;

  /// No description provided for @faq3Q.
  ///
  /// In vi, this message translates to:
  /// **'Tuần của tôi bắt đầu từ Chủ Nhật, đổi thế nào?'**
  String get faq3Q;

  /// No description provided for @faq3A.
  ///
  /// In vi, this message translates to:
  /// **'Vào Cài đặt › Ngôn ngữ và khu vực › Tuần bắt đầu từ, rồi chọn ngày bạn muốn.'**
  String get faq3A;

  /// No description provided for @faq4Q.
  ///
  /// In vi, this message translates to:
  /// **'Chữ trong app quá nhỏ, làm sao phóng to?'**
  String get faq4Q;

  /// No description provided for @faq4A.
  ///
  /// In vi, this message translates to:
  /// **'Vào Cài đặt › Cỡ chữ và trợ năng, rồi chọn cỡ chữ bạn muốn hoặc để app theo cỡ chữ của máy.'**
  String get faq4A;

  /// No description provided for @faq5Q.
  ///
  /// In vi, this message translates to:
  /// **'Làm sao đổi giữa giao diện sáng và tối?'**
  String get faq5Q;

  /// No description provided for @faq5A.
  ///
  /// In vi, this message translates to:
  /// **'Vào Cài đặt › Giao diện, rồi chọn Sáng, Tối hoặc Theo hệ thống.'**
  String get faq5A;

  /// No description provided for @languageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get languageTitle;

  /// No description provided for @languageLead.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngôn ngữ ưu tiên. Đổi ngay, không cần cài lại hay đăng nhập lại.'**
  String get languageLead;

  /// No description provided for @languageOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — đổi ngôn ngữ vẫn áp dụng ngay (chuỗi nằm sẵn trong app)'**
  String get languageOffline;

  /// No description provided for @languageSystem.
  ///
  /// In vi, this message translates to:
  /// **'Theo ngôn ngữ của máy'**
  String get languageSystem;

  /// No description provided for @languageNameVi.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt'**
  String get languageNameVi;

  /// No description provided for @languageNameEn.
  ///
  /// In vi, this message translates to:
  /// **'English'**
  String get languageNameEn;

  /// No description provided for @languageNameJa.
  ///
  /// In vi, this message translates to:
  /// **'日本語'**
  String get languageNameJa;

  /// No description provided for @languagePreview.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước'**
  String get languagePreview;

  /// No description provided for @languagePreviewKept.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung bạn viết giữ nguyên, không bị dịch'**
  String get languagePreviewKept;

  /// No description provided for @languageFormatLine.
  ///
  /// In vi, this message translates to:
  /// **'Ngày: {date} · Số: {number}'**
  String languageFormatLine(String date, String number);

  /// No description provided for @noteActPin.
  ///
  /// In vi, this message translates to:
  /// **'Ghim'**
  String get noteActPin;

  /// No description provided for @noteActUnpin.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ ghim'**
  String get noteActUnpin;

  /// No description provided for @noteActPinSub.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ bạn thấy ghim này'**
  String get noteActPinSub;

  /// No description provided for @noteActMoveFolder.
  ///
  /// In vi, this message translates to:
  /// **'Di chuyển vào thư mục'**
  String get noteActMoveFolder;

  /// No description provided for @noteActNoFolder.
  ///
  /// In vi, this message translates to:
  /// **'Không thư mục'**
  String get noteActNoFolder;

  /// No description provided for @noteActAddTags.
  ///
  /// In vi, this message translates to:
  /// **'Gắn thẻ'**
  String get noteActAddTags;

  /// No description provided for @noteActNoTags.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thẻ'**
  String get noteActNoTags;

  /// No description provided for @noteActLockedPreview.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú đã khóa'**
  String get noteActLockedPreview;

  /// No description provided for @noteActStyle.
  ///
  /// In vi, this message translates to:
  /// **'Màu và biểu tượng'**
  String get noteActStyle;

  /// No description provided for @noteActStyleSub.
  ///
  /// In vi, this message translates to:
  /// **'Hiện ở danh sách và thẻ ghi chú'**
  String get noteActStyleSub;

  /// No description provided for @noteActDuplicate.
  ///
  /// In vi, this message translates to:
  /// **'Nhân đôi'**
  String get noteActDuplicate;

  /// No description provided for @noteActDuplicateSub.
  ///
  /// In vi, this message translates to:
  /// **'Tạo bản sao để sửa riêng'**
  String get noteActDuplicateSub;

  /// No description provided for @noteActDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa'**
  String get noteActDelete;

  /// No description provided for @noteActDeleteSub.
  ///
  /// In vi, this message translates to:
  /// **'Vào thùng rác, hoàn tác được'**
  String get noteActDeleteSub;

  /// No description provided for @noteActViewOnlyHint.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem nên chỉ Ghim được. Di chuyển, Gắn thẻ, Nhân đôi và Xóa dành cho Người chỉnh sửa trở lên.'**
  String get noteActViewOnlyHint;

  /// No description provided for @noteActTagsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gắn thẻ'**
  String get noteActTagsTitle;

  /// No description provided for @noteActFolderTitle.
  ///
  /// In vi, this message translates to:
  /// **'Di chuyển vào thư mục'**
  String get noteActFolderTitle;

  /// No description provided for @noteActDone.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get noteActDone;

  /// No description provided for @noteActUndo.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get noteActUndo;

  /// No description provided for @noteActToastPinned.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghim — chỉ bạn thấy'**
  String get noteActToastPinned;

  /// No description provided for @noteActToastUnpinned.
  ///
  /// In vi, this message translates to:
  /// **'Đã bỏ ghim'**
  String get noteActToastUnpinned;

  /// No description provided for @noteActToastPinLimit.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghim đủ 5 ghi chú. Bỏ ghim một ghi chú để ghim thêm.'**
  String get noteActToastPinLimit;

  /// No description provided for @noteActToastOutOfFolder.
  ///
  /// In vi, this message translates to:
  /// **'Đã chuyển ra ngoài thư mục'**
  String get noteActToastOutOfFolder;

  /// No description provided for @noteActToastTags.
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật thẻ'**
  String get noteActToastTags;

  /// No description provided for @noteActToastDuplicated.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhân đôi ghi chú'**
  String get noteActToastDuplicated;

  /// No description provided for @noteActToastTrashed.
  ///
  /// In vi, this message translates to:
  /// **'Đã chuyển vào thùng rác'**
  String get noteActToastTrashed;

  /// No description provided for @noteActToastFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thực hiện được. Thử lại sau.'**
  String get noteActToastFailed;

  /// No description provided for @noteActLockedLabel.
  ///
  /// In vi, this message translates to:
  /// **'{title}, đã khóa'**
  String noteActLockedLabel(String title);

  /// No description provided for @noteActToastMoved.
  ///
  /// In vi, this message translates to:
  /// **'Đã chuyển vào “{folder}”'**
  String noteActToastMoved(String folder);

  /// No description provided for @noteActSemanticsMore.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác ghi chú: {title}'**
  String noteActSemanticsMore(String title);

  /// No description provided for @pinnedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghim và Gần đây'**
  String get pinnedTitle;

  /// No description provided for @pinnedBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get pinnedBack;

  /// No description provided for @pinnedPinned.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghim'**
  String get pinnedPinned;

  /// No description provided for @pinnedRecent.
  ///
  /// In vi, this message translates to:
  /// **'Mở gần đây'**
  String get pinnedRecent;

  /// No description provided for @pinnedAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả ghi chú'**
  String get pinnedAll;

  /// No description provided for @pinnedNonePinned.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghim ghi chú nào.'**
  String get pinnedNonePinned;

  /// No description provided for @pinnedHint.
  ///
  /// In vi, this message translates to:
  /// **'Chạm biểu tượng ghim trên thẻ để ghim hoặc bỏ ghim. Ghim tối đa 5 ghi chú.'**
  String get pinnedHint;

  /// No description provided for @pinnedEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ghi chú nào gần đây'**
  String get pinnedEmptyTitle;

  /// No description provided for @pinnedEmptyText.
  ///
  /// In vi, this message translates to:
  /// **'Các ghi chú bạn mở sẽ hiện ở đây để quay lại nhanh.'**
  String get pinnedEmptyText;

  /// No description provided for @pinnedEmptyAction.
  ///
  /// In vi, this message translates to:
  /// **'Về danh sách'**
  String get pinnedEmptyAction;

  /// No description provided for @pinnedToastPinned.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghim'**
  String get pinnedToastPinned;

  /// No description provided for @pinnedErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được ghi chú'**
  String get pinnedErrorTitle;

  /// No description provided for @pinnedRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get pinnedRetry;

  /// No description provided for @pinnedOpenLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mở ghi chú {title}'**
  String pinnedOpenLabel(String title);

  /// No description provided for @quickTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú nhanh'**
  String get quickTitle;

  /// No description provided for @quickClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get quickClose;

  /// No description provided for @quickCloseKept.
  ///
  /// In vi, this message translates to:
  /// **'Đã giữ nội dung cho lần sau'**
  String get quickCloseKept;

  /// No description provided for @quickExpand.
  ///
  /// In vi, this message translates to:
  /// **'Mở rộng'**
  String get quickExpand;

  /// No description provided for @quickOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — lưu trên máy, đồng bộ khi có mạng'**
  String get quickOffline;

  /// No description provided for @quickHint.
  ///
  /// In vi, this message translates to:
  /// **'Gõ ý tưởng, địa chỉ, lời nhắc…'**
  String get quickHint;

  /// No description provided for @quickField.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung ghi chú nhanh'**
  String get quickField;

  /// No description provided for @quickFolderChip.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú nhanh'**
  String get quickFolderChip;

  /// No description provided for @quickSaving.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu…'**
  String get quickSaving;

  /// No description provided for @quickSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu tự động'**
  String get quickSaved;

  /// No description provided for @quickTask.
  ///
  /// In vi, this message translates to:
  /// **'☐ Công việc'**
  String get quickTask;

  /// No description provided for @quickTime.
  ///
  /// In vi, this message translates to:
  /// **'Giờ'**
  String get quickTime;

  /// No description provided for @quickDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get quickDate;

  /// No description provided for @quickBullet.
  ///
  /// In vi, this message translates to:
  /// **'• Gạch đầu dòng'**
  String get quickBullet;

  /// No description provided for @quickClear.
  ///
  /// In vi, this message translates to:
  /// **'Xóa nội dung'**
  String get quickClear;

  /// No description provided for @quickCleared.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa nội dung'**
  String get quickCleared;

  /// No description provided for @quickSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get quickSave;

  /// No description provided for @quickSaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu được. Nội dung vẫn được giữ.'**
  String get quickSaveFailed;

  /// No description provided for @quickDoneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu'**
  String get quickDoneTitle;

  /// No description provided for @quickDoneToast.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu ghi chú nhanh'**
  String get quickDoneToast;

  /// No description provided for @quickSyncLater.
  ///
  /// In vi, this message translates to:
  /// **'Sẽ đồng bộ khi có mạng.'**
  String get quickSyncLater;

  /// No description provided for @quickAgain.
  ///
  /// In vi, this message translates to:
  /// **'Ghi thêm'**
  String get quickAgain;

  /// No description provided for @quickOpenNote.
  ///
  /// In vi, this message translates to:
  /// **'Mở ghi chú để sửa tiếp'**
  String get quickOpenNote;

  /// No description provided for @quickFinish.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get quickFinish;

  /// No description provided for @quickBlockedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không gian này chỉ cho xem'**
  String get quickBlockedTitle;

  /// No description provided for @quickBlockedText.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem nên chưa thể ghi nhanh. Hãy nhờ quản trị viên cấp quyền sửa.'**
  String get quickBlockedText;

  /// No description provided for @quickBackToList.
  ///
  /// In vi, this message translates to:
  /// **'Về danh sách'**
  String get quickBackToList;

  /// No description provided for @quickStats.
  ///
  /// In vi, this message translates to:
  /// **'{chars} ký tự · {words} từ'**
  String quickStats(int chars, int words);

  /// No description provided for @quickSavedIn.
  ///
  /// In vi, this message translates to:
  /// **'“{first}”'**
  String quickSavedIn(String first);

  /// No description provided for @noteStyleTitle.
  ///
  /// In vi, this message translates to:
  /// **'Màu và biểu tượng'**
  String get noteStyleTitle;

  /// No description provided for @noteStyleBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get noteStyleBack;

  /// No description provided for @noteStyleColorSection.
  ///
  /// In vi, this message translates to:
  /// **'Màu'**
  String get noteStyleColorSection;

  /// No description provided for @noteStyleIconSection.
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng'**
  String get noteStyleIconSection;

  /// No description provided for @noteStyleReset.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại'**
  String get noteStyleReset;

  /// No description provided for @noteStyleApply.
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng'**
  String get noteStyleApply;

  /// No description provided for @noteStyleHint.
  ///
  /// In vi, this message translates to:
  /// **'Màu và biểu tượng hiện ở danh sách và thẻ ghi chú. Màu hiển thị đúng ở giao diện sáng và tối.'**
  String get noteStyleHint;

  /// No description provided for @noteStyleApplied.
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật màu và biểu tượng'**
  String get noteStyleApplied;

  /// No description provided for @noteStyleFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được. Thử lại sau.'**
  String get noteStyleFailed;

  /// No description provided for @noteStyleNotFoundTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy ghi chú'**
  String get noteStyleNotFoundTitle;

  /// No description provided for @noteStyleNotFoundText.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú có thể đã bị xóa hoặc chuyển vào thùng rác.'**
  String get noteStyleNotFoundText;

  /// No description provided for @noteStyleLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được ghi chú'**
  String get noteStyleLoadError;

  /// No description provided for @noteStyleRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get noteStyleRetry;

  /// No description provided for @noteStyleNoPermission.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ người chỉnh sửa trở lên mới đổi được màu và biểu tượng.'**
  String get noteStyleNoPermission;

  /// No description provided for @noteViewsBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get noteViewsBack;

  /// No description provided for @noteViewsRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get noteViewsRetry;

  /// No description provided for @noteViewsErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được ghi chú'**
  String get noteViewsErrorTitle;

  /// No description provided for @noteViewsLocked.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú đã khóa'**
  String get noteViewsLocked;

  /// No description provided for @noteViewsGalleryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ thư viện'**
  String get noteViewsGalleryTitle;

  /// No description provided for @noteViewsListView.
  ///
  /// In vi, this message translates to:
  /// **'Dạng danh sách'**
  String get noteViewsListView;

  /// No description provided for @noteViewsGalleryView.
  ///
  /// In vi, this message translates to:
  /// **'Dạng thư viện'**
  String get noteViewsGalleryView;

  /// No description provided for @noteViewsSortLabel.
  ///
  /// In vi, this message translates to:
  /// **'Sắp xếp'**
  String get noteViewsSortLabel;

  /// No description provided for @noteViewsEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ghi chú nào'**
  String get noteViewsEmptyTitle;

  /// No description provided for @noteViewsEmptyText.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú bạn tạo sẽ hiện ở đây dưới dạng thẻ.'**
  String get noteViewsEmptyText;

  /// No description provided for @noteViewsSmartTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thư mục thông minh'**
  String get noteViewsSmartTitle;

  /// No description provided for @noteViewsSmartLead.
  ///
  /// In vi, this message translates to:
  /// **'Thư mục thông minh tự cập nhật theo điều kiện. Ghi chú không bị chuyển đi, chỉ được gom để xem.'**
  String get noteViewsSmartLead;

  /// No description provided for @noteViewsSmartNew.
  ///
  /// In vi, this message translates to:
  /// **'Tạo thư mục thông minh'**
  String get noteViewsSmartNew;

  /// No description provided for @noteViewsSmartEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thư mục thông minh'**
  String get noteViewsSmartEmptyTitle;

  /// No description provided for @noteViewsSmartEmptyText.
  ///
  /// In vi, this message translates to:
  /// **'Tạo thư mục để gom ghi chú theo thẻ, việc cần làm, ngày sửa…'**
  String get noteViewsSmartEmptyText;

  /// No description provided for @noteViewsSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thư mục thông minh mới'**
  String get noteViewsSheetTitle;

  /// No description provided for @noteViewsNameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên'**
  String get noteViewsNameLabel;

  /// No description provided for @noteViewsNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Việc cần làm'**
  String get noteViewsNameHint;

  /// No description provided for @noteViewsGatherHead.
  ///
  /// In vi, this message translates to:
  /// **'Gom các ghi chú thỏa'**
  String get noteViewsGatherHead;

  /// No description provided for @noteViewsModeAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả điều kiện'**
  String get noteViewsModeAll;

  /// No description provided for @noteViewsModeAny.
  ///
  /// In vi, this message translates to:
  /// **'Một trong các điều kiện'**
  String get noteViewsModeAny;

  /// No description provided for @noteViewsRulesHead.
  ///
  /// In vi, this message translates to:
  /// **'Điều kiện'**
  String get noteViewsRulesHead;

  /// No description provided for @noteViewsPickRule.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ít nhất một điều kiện'**
  String get noteViewsPickRule;

  /// No description provided for @noteViewsCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get noteViewsCancel;

  /// No description provided for @noteViewsCreate.
  ///
  /// In vi, this message translates to:
  /// **'Tạo thư mục'**
  String get noteViewsCreate;

  /// No description provided for @noteViewsDeleteText.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ xóa thư mục thông minh. Ghi chú vẫn còn nguyên.'**
  String get noteViewsDeleteText;

  /// No description provided for @noteViewsDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa'**
  String get noteViewsDelete;

  /// No description provided for @noteViewsResultEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ghi chú nào khớp'**
  String get noteViewsResultEmptyTitle;

  /// No description provided for @noteViewsResultEmptyText.
  ///
  /// In vi, this message translates to:
  /// **'Khi có ghi chú thỏa điều kiện, chúng sẽ hiện ở đây.'**
  String get noteViewsResultEmptyText;

  /// No description provided for @noteViewsMissingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy thư mục này'**
  String get noteViewsMissingTitle;

  /// No description provided for @noteViewsMissingText.
  ///
  /// In vi, this message translates to:
  /// **'Thư mục thông minh có thể đã bị xóa.'**
  String get noteViewsMissingText;

  /// No description provided for @noteViewsBackToList.
  ///
  /// In vi, this message translates to:
  /// **'Về danh sách'**
  String get noteViewsBackToList;

  /// No description provided for @noteViewsCreateFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tạo được thư mục. Hãy kiểm tra lại tên và điều kiện.'**
  String get noteViewsCreateFailed;

  /// No description provided for @noteViewsPinned.
  ///
  /// In vi, this message translates to:
  /// **'{title}, đã ghim'**
  String noteViewsPinned(String title);

  /// No description provided for @noteViewsMatches.
  ///
  /// In vi, this message translates to:
  /// **'{n} ghi chú khớp'**
  String noteViewsMatches(int n);

  /// No description provided for @noteViewsCreated.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo “{name}”'**
  String noteViewsCreated(String name);

  /// No description provided for @noteViewsDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa “{name}”?'**
  String noteViewsDeleteTitle(String name);

  /// No description provided for @noteViewsDeleteLabel.
  ///
  /// In vi, this message translates to:
  /// **'Xóa thư mục {name}'**
  String noteViewsDeleteLabel(String name);

  /// No description provided for @pinnedPinLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ghim {title}'**
  String pinnedPinLabel(String title);

  /// No description provided for @pinnedUnpinLabel.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ ghim {title}'**
  String pinnedUnpinLabel(String title);

  /// No description provided for @noteStyleColor0.
  ///
  /// In vi, this message translates to:
  /// **'Xanh dương'**
  String get noteStyleColor0;

  /// No description provided for @noteStyleColor1.
  ///
  /// In vi, this message translates to:
  /// **'Xanh lá'**
  String get noteStyleColor1;

  /// No description provided for @noteStyleColor2.
  ///
  /// In vi, this message translates to:
  /// **'Cam'**
  String get noteStyleColor2;

  /// No description provided for @noteStyleColor3.
  ///
  /// In vi, this message translates to:
  /// **'Hồng'**
  String get noteStyleColor3;

  /// No description provided for @noteStyleColor4.
  ///
  /// In vi, this message translates to:
  /// **'Tím'**
  String get noteStyleColor4;

  /// No description provided for @noteStyleColor5.
  ///
  /// In vi, this message translates to:
  /// **'Vàng'**
  String get noteStyleColor5;

  /// No description provided for @noteStyleColor6.
  ///
  /// In vi, this message translates to:
  /// **'Đỏ'**
  String get noteStyleColor6;

  /// No description provided for @noteStyleColor7.
  ///
  /// In vi, this message translates to:
  /// **'Xám'**
  String get noteStyleColor7;

  /// No description provided for @noteStyleColorLabel.
  ///
  /// In vi, this message translates to:
  /// **'Màu {name}'**
  String noteStyleColorLabel(String name);

  /// No description provided for @noteStyleIconNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get noteStyleIconNote;

  /// No description provided for @noteStyleIconStar.
  ///
  /// In vi, this message translates to:
  /// **'Ngôi sao'**
  String get noteStyleIconStar;

  /// No description provided for @noteStyleIconFolder.
  ///
  /// In vi, this message translates to:
  /// **'Thư mục'**
  String get noteStyleIconFolder;

  /// No description provided for @noteStyleIconTag.
  ///
  /// In vi, this message translates to:
  /// **'Thẻ'**
  String get noteStyleIconTag;

  /// No description provided for @noteStyleIconSparkle.
  ///
  /// In vi, this message translates to:
  /// **'Lấp lánh'**
  String get noteStyleIconSparkle;

  /// No description provided for @noteStyleIconCalendar.
  ///
  /// In vi, this message translates to:
  /// **'Lịch'**
  String get noteStyleIconCalendar;

  /// No description provided for @noteStyleIconChecklist.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách việc'**
  String get noteStyleIconChecklist;

  /// No description provided for @noteStyleIconFlag.
  ///
  /// In vi, this message translates to:
  /// **'Cờ'**
  String get noteStyleIconFlag;

  /// No description provided for @noteStyleIconMapPin.
  ///
  /// In vi, this message translates to:
  /// **'Địa điểm'**
  String get noteStyleIconMapPin;

  /// No description provided for @noteStyleIconMail.
  ///
  /// In vi, this message translates to:
  /// **'Thư'**
  String get noteStyleIconMail;

  /// No description provided for @noteStyleIconImage.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh'**
  String get noteStyleIconImage;

  /// No description provided for @noteStyleIconGlobe.
  ///
  /// In vi, this message translates to:
  /// **'Địa cầu'**
  String get noteStyleIconGlobe;

  /// No description provided for @noteStyleIconLabel.
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng {name}'**
  String noteStyleIconLabel(String name);

  /// No description provided for @noteViewsSortedBy.
  ///
  /// In vi, this message translates to:
  /// **'Sắp theo: {name}'**
  String noteViewsSortedBy(String name);

  /// No description provided for @noteViewsSortEdited.
  ///
  /// In vi, this message translates to:
  /// **'Ngày sửa'**
  String get noteViewsSortEdited;

  /// No description provided for @noteViewsSortName.
  ///
  /// In vi, this message translates to:
  /// **'Tên (A–Z)'**
  String get noteViewsSortName;

  /// No description provided for @noteViewsGroupToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get noteViewsGroupToday;

  /// No description provided for @noteViewsGroupWeek.
  ///
  /// In vi, this message translates to:
  /// **'7 ngày qua'**
  String get noteViewsGroupWeek;

  /// No description provided for @noteViewsGroupOlder.
  ///
  /// In vi, this message translates to:
  /// **'Cũ hơn'**
  String get noteViewsGroupOlder;

  /// No description provided for @noteViewsGroupAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get noteViewsGroupAll;

  /// No description provided for @noteViewsRuleTag.
  ///
  /// In vi, this message translates to:
  /// **'Thẻ'**
  String get noteViewsRuleTag;

  /// No description provided for @noteViewsRulePinned.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghim'**
  String get noteViewsRulePinned;

  /// No description provided for @noteViewsRuleChecklist.
  ///
  /// In vi, this message translates to:
  /// **'Có checklist'**
  String get noteViewsRuleChecklist;

  /// No description provided for @noteViewsRuleEditedWithin.
  ///
  /// In vi, this message translates to:
  /// **'Sửa trong {days} ngày'**
  String noteViewsRuleEditedWithin(int days);

  /// No description provided for @noteViewsRuleEditedBetween.
  ///
  /// In vi, this message translates to:
  /// **'Sửa từ {from} đến {to}'**
  String noteViewsRuleEditedBetween(String from, String to);

  /// No description provided for @notesLoadErrorText.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu đã lưu trên máy vẫn dùng được. Thử lại khi có mạng.'**
  String get notesLoadErrorText;

  /// No description provided for @notesRetrying.
  ///
  /// In vi, this message translates to:
  /// **'Đang thử lại…'**
  String get notesRetrying;

  /// No description provided for @notesEmptyText.
  ///
  /// In vi, this message translates to:
  /// **'Ghi lại ý tưởng, biên bản họp, danh sách việc — cả team cùng xem và sửa.'**
  String get notesEmptyText;

  /// No description provided for @notesEmptyTextSolo.
  ///
  /// In vi, this message translates to:
  /// **'Ghi lại ý tưởng, biên bản họp, danh sách việc.'**
  String get notesEmptyTextSolo;

  /// No description provided for @notesCreate.
  ///
  /// In vi, this message translates to:
  /// **'Tạo ghi chú'**
  String get notesCreate;

  /// No description provided for @notesFabHint.
  ///
  /// In vi, this message translates to:
  /// **'Giữ để chọn mẫu'**
  String get notesFabHint;

  /// No description provided for @notesFabHintClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng gợi ý'**
  String get notesFabHintClose;

  /// No description provided for @notesFabPickTemplate.
  ///
  /// In vi, this message translates to:
  /// **'Chọn mẫu'**
  String get notesFabPickTemplate;

  /// No description provided for @notesViewOnlyCreate.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem nên chưa thể tạo ghi chú.'**
  String get notesViewOnlyCreate;

  /// No description provided for @notesNoneInFilter.
  ///
  /// In vi, this message translates to:
  /// **'Không có ghi chú nào trong mục này.'**
  String get notesNoneInFilter;

  /// No description provided for @notesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get notesTitle;

  /// No description provided for @newNoteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú mới'**
  String get newNoteTitle;

  /// No description provided for @newNoteViewOnlyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem'**
  String get newNoteViewOnlyTitle;

  /// No description provided for @newNoteViewOnlyText.
  ///
  /// In vi, this message translates to:
  /// **'Vai trò hiện tại của bạn ở {name} chưa cho tạo ghi chú. Nhờ Quản trị viên nâng quyền, hoặc chuyển sang không gian làm việc khác.'**
  String newNoteViewOnlyText(String name);

  /// No description provided for @notesSwitchWorkspace.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển không gian làm việc'**
  String get notesSwitchWorkspace;

  /// No description provided for @newNoteSaveIn.
  ///
  /// In vi, this message translates to:
  /// **'Lưu vào'**
  String get newNoteSaveIn;

  /// No description provided for @newNoteStartFrom.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu từ'**
  String get newNoteStartFrom;

  /// No description provided for @newNoteBlank.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú trống'**
  String get newNoteBlank;

  /// No description provided for @newNoteBlankSub.
  ///
  /// In vi, this message translates to:
  /// **'Con trỏ nằm sẵn ở tiêu đề'**
  String get newNoteBlankSub;

  /// No description provided for @newNoteChecklist.
  ///
  /// In vi, this message translates to:
  /// **'Checklist'**
  String get newNoteChecklist;

  /// No description provided for @newNoteChecklistSub.
  ///
  /// In vi, this message translates to:
  /// **'Tích khi xong từng mục'**
  String get newNoteChecklistSub;

  /// No description provided for @newNoteQuickSub.
  ///
  /// In vi, this message translates to:
  /// **'Gõ ngay, một chạm để lưu'**
  String get newNoteQuickSub;

  /// No description provided for @newNoteFromTemplate.
  ///
  /// In vi, this message translates to:
  /// **'Từ mẫu'**
  String get newNoteFromTemplate;

  /// No description provided for @newNoteTemplateBadge.
  ///
  /// In vi, this message translates to:
  /// **'Mẫu'**
  String get newNoteTemplateBadge;

  /// No description provided for @newNoteTemplatesLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải mẫu'**
  String get newNoteTemplatesLoading;

  /// No description provided for @newNoteTemplatesError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được mẫu.'**
  String get newNoteTemplatesError;

  /// No description provided for @newNoteSeeAll.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả mẫu'**
  String get newNoteSeeAll;

  /// No description provided for @newNoteExitHint.
  ///
  /// In vi, this message translates to:
  /// **'Thoát khi chưa gõ gì thì ghi chú trống không được lưu.'**
  String get newNoteExitHint;

  /// No description provided for @newNoteOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — ghi chú lưu trên máy, đồng bộ khi có mạng'**
  String get newNoteOffline;

  /// No description provided for @tplSaveAs.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thành mẫu'**
  String get tplSaveAs;

  /// No description provided for @tplNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Họp 1-1 với khách'**
  String get tplNameHint;

  /// No description provided for @tplRenameTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đổi tên mẫu'**
  String get tplRenameTitle;

  /// No description provided for @tplRenamed.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi tên mẫu'**
  String get tplRenamed;

  /// No description provided for @tplLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được mẫu'**
  String get tplLoadError;

  /// No description provided for @tplLoadErrorText.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại khi có mạng.'**
  String get tplLoadErrorText;

  /// No description provided for @tplEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có mẫu nào'**
  String get tplEmptyTitle;

  /// No description provided for @tplEmptyText.
  ///
  /// In vi, this message translates to:
  /// **'Lưu một ghi chú hay dùng thành mẫu để cả không gian làm việc dùng lại.'**
  String get tplEmptyText;

  /// No description provided for @tplHint.
  ///
  /// In vi, this message translates to:
  /// **'Vuốt ngang để xem trước. Mẫu sinh ra ghi chú mới, bạn sửa tự do.'**
  String get tplHint;

  /// No description provided for @tplPrev.
  ///
  /// In vi, this message translates to:
  /// **'Mẫu trước'**
  String get tplPrev;

  /// No description provided for @tplNext.
  ///
  /// In vi, this message translates to:
  /// **'Mẫu sau'**
  String get tplNext;

  /// No description provided for @tplTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mẫu ghi chú'**
  String get tplTitle;

  /// No description provided for @tplOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — dùng được các mẫu đã tải'**
  String get tplOffline;

  /// No description provided for @tplUse.
  ///
  /// In vi, this message translates to:
  /// **'Dùng mẫu này'**
  String get tplUse;

  /// No description provided for @tplTeam.
  ///
  /// In vi, this message translates to:
  /// **'Mẫu của team'**
  String get tplTeam;

  /// No description provided for @tplBuiltin.
  ///
  /// In vi, this message translates to:
  /// **'Mẫu có sẵn'**
  String get tplBuiltin;

  /// No description provided for @tplRename.
  ///
  /// In vi, this message translates to:
  /// **'Đổi tên'**
  String get tplRename;

  /// No description provided for @tplDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa mẫu'**
  String get tplDelete;

  /// No description provided for @tplNameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên mẫu'**
  String get tplNameLabel;

  /// No description provided for @tplSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu mẫu'**
  String get tplSave;

  /// No description provided for @notesSearch.
  ///
  /// In vi, this message translates to:
  /// **'Tìm kiếm'**
  String get notesSearch;

  /// No description provided for @notesNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get notesNotifications;

  /// No description provided for @notesMore.
  ///
  /// In vi, this message translates to:
  /// **'Thêm'**
  String get notesMore;

  /// No description provided for @notesMenuFolders.
  ///
  /// In vi, this message translates to:
  /// **'Thư mục'**
  String get notesMenuFolders;

  /// No description provided for @notesMenuTrash.
  ///
  /// In vi, this message translates to:
  /// **'Thùng rác'**
  String get notesMenuTrash;

  /// No description provided for @notesMenuMembers.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên'**
  String get notesMenuMembers;

  /// No description provided for @notesOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến'**
  String get notesOffline;

  /// No description provided for @notesSynced.
  ///
  /// In vi, this message translates to:
  /// **'Đã đồng bộ'**
  String get notesSynced;

  /// No description provided for @notesGridView.
  ///
  /// In vi, this message translates to:
  /// **'Dạng lưới'**
  String get notesGridView;

  /// No description provided for @tplSaveNote.
  ///
  /// In vi, this message translates to:
  /// **'Mẫu mới lấy nội dung của mẫu “{name}” và dùng chung cho cả không gian làm việc.'**
  String tplSaveNote(String name);

  /// No description provided for @tplSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu mẫu “{name}”'**
  String tplSaved(String name);

  /// No description provided for @tplDeleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa mẫu “{name}”'**
  String tplDeleted(String name);

  /// No description provided for @tplActions.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác mẫu {name}'**
  String tplActions(String name);

  /// No description provided for @notesCount.
  ///
  /// In vi, this message translates to:
  /// **'{n} ghi chú'**
  String notesCount(int n);

  /// No description provided for @notesClearFilter.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ lọc #{label}'**
  String notesClearFilter(String label);

  /// No description provided for @calNoAccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa có quyền xem lịch'**
  String get calNoAccessTitle;

  /// No description provided for @calNoAccessText.
  ///
  /// In vi, this message translates to:
  /// **'Hãy nhờ chủ sở hữu hoặc quản trị viên của không gian làm việc cấp quyền.'**
  String get calNoAccessText;

  /// No description provided for @calErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được lịch'**
  String get calErrorTitle;

  /// No description provided for @calErrorFallback.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại khi có mạng.'**
  String get calErrorFallback;

  /// No description provided for @calRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get calRetry;

  /// No description provided for @calEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có sự kiện nào'**
  String get calEmptyTitle;

  /// No description provided for @calEmptyText.
  ///
  /// In vi, this message translates to:
  /// **'Tạo cuộc họp đầu tiên — cả team sẽ thấy trên lịch.'**
  String get calEmptyText;

  /// No description provided for @calEmptyTextSolo.
  ///
  /// In vi, this message translates to:
  /// **'Tạo cuộc họp đầu tiên để thấy trên lịch.'**
  String get calEmptyTextSolo;

  /// No description provided for @calCreateEvent.
  ///
  /// In vi, this message translates to:
  /// **'Tạo sự kiện'**
  String get calCreateEvent;

  /// No description provided for @calLoadEarlier.
  ///
  /// In vi, this message translates to:
  /// **'Tải các ngày trước'**
  String get calLoadEarlier;

  /// No description provided for @calBackToToday.
  ///
  /// In vi, this message translates to:
  /// **'Về hôm nay'**
  String get calBackToToday;

  /// No description provided for @calAllDay.
  ///
  /// In vi, this message translates to:
  /// **'Cả ngày'**
  String get calAllDay;

  /// No description provided for @calOfflineTail.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ hiện sự kiện đã tải trên máy · '**
  String get calOfflineTail;

  /// No description provided for @calQuickTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện mới'**
  String get calQuickTitle;

  /// No description provided for @calQuickOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — sự kiện lưu trên máy, đồng bộ khi có mạng'**
  String get calQuickOffline;

  /// No description provided for @calQuickLocked.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem lịch nên chưa thể tạo sự kiện.'**
  String get calQuickLocked;

  /// No description provided for @calQuickField.
  ///
  /// In vi, this message translates to:
  /// **'Gõ tự nhiên — app tự hiểu giờ và ngày'**
  String get calQuickField;

  /// No description provided for @calQuickHint.
  ///
  /// In vi, this message translates to:
  /// **'Họp 3pm mai'**
  String get calQuickHint;

  /// No description provided for @calQuickTry.
  ///
  /// In vi, this message translates to:
  /// **'Thử:'**
  String get calQuickTry;

  /// No description provided for @calQuickExample1.
  ///
  /// In vi, this message translates to:
  /// **'Họp 3pm mai'**
  String get calQuickExample1;

  /// No description provided for @calQuickExample2.
  ///
  /// In vi, this message translates to:
  /// **'明日15時 会議'**
  String get calQuickExample2;

  /// No description provided for @calQuickEndsAfter.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc sau'**
  String get calQuickEndsAfter;

  /// No description provided for @calQuickMore.
  ///
  /// In vi, this message translates to:
  /// **'Thêm chi tiết'**
  String get calQuickMore;

  /// No description provided for @calQuickSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get calQuickSave;

  /// No description provided for @calEventTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện'**
  String get calEventTitle;

  /// No description provided for @calEventOpenError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa mở được sự kiện'**
  String get calEventOpenError;

  /// No description provided for @calEventNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện này không còn nữa hoặc chưa tải về máy.'**
  String get calEventNotFound;

  /// No description provided for @calBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get calBack;

  /// No description provided for @calEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa'**
  String get calEdit;

  /// No description provided for @calDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa'**
  String get calDelete;

  /// No description provided for @calShare.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ sự kiện'**
  String get calShare;

  /// No description provided for @calMore.
  ///
  /// In vi, this message translates to:
  /// **'Thêm'**
  String get calMore;

  /// No description provided for @calDuplicated.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhân bản sự kiện'**
  String get calDuplicated;

  /// No description provided for @calDeleteEvent.
  ///
  /// In vi, this message translates to:
  /// **'Xóa sự kiện'**
  String get calDeleteEvent;

  /// No description provided for @calOfflineViewing.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — đang xem bản đã tải'**
  String get calOfflineViewing;

  /// No description provided for @calViewOnlyEvent.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ xem được sự kiện này — không có lệnh Sửa hoặc Xóa.'**
  String get calViewOnlyEvent;

  /// No description provided for @calNoNote.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện này chưa có ghi chú.'**
  String get calNoNote;

  /// No description provided for @calOpenNote.
  ///
  /// In vi, this message translates to:
  /// **'Mở ghi chú sự kiện'**
  String get calOpenNote;

  /// No description provided for @calYourTime.
  ///
  /// In vi, this message translates to:
  /// **'Giờ theo múi giờ của bạn · '**
  String get calYourTime;

  /// No description provided for @calOriginalZone.
  ///
  /// In vi, this message translates to:
  /// **'Múi giờ gốc: '**
  String get calOriginalZone;

  /// No description provided for @calEnded.
  ///
  /// In vi, this message translates to:
  /// **'Đã kết thúc'**
  String get calEnded;

  /// No description provided for @calDeleteViewOnly.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem nên không xóa được sự kiện.'**
  String get calDeleteViewOnly;

  /// No description provided for @calCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get calCancel;

  /// No description provided for @calUndo.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get calUndo;

  /// No description provided for @calEditTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sửa sự kiện'**
  String get calEditTitle;

  /// No description provided for @calClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get calClose;

  /// No description provided for @calEventName.
  ///
  /// In vi, this message translates to:
  /// **'Tên sự kiện'**
  String get calEventName;

  /// No description provided for @calAllDayLabel.
  ///
  /// In vi, this message translates to:
  /// **'Cả ngày'**
  String get calAllDayLabel;

  /// No description provided for @calDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get calDate;

  /// No description provided for @calStarts.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu'**
  String get calStarts;

  /// No description provided for @calEnds.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc'**
  String get calEnds;

  /// No description provided for @calEndAfterStart.
  ///
  /// In vi, this message translates to:
  /// **'Giờ kết thúc phải sau giờ bắt đầu.'**
  String get calEndAfterStart;

  /// No description provided for @calColor.
  ///
  /// In vi, this message translates to:
  /// **'Màu'**
  String get calColor;

  /// No description provided for @calDeleteKeepsNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú của sự kiện vẫn được giữ lại.'**
  String get calDeleteKeepsNote;

  /// No description provided for @calNoTitle.
  ///
  /// In vi, this message translates to:
  /// **'(Chưa đặt tên)'**
  String get calNoTitle;

  /// No description provided for @calRecreateEvent.
  ///
  /// In vi, this message translates to:
  /// **'Tạo lại thành sự kiện mới'**
  String get calRecreateEvent;

  /// No description provided for @calSaveEvent.
  ///
  /// In vi, this message translates to:
  /// **'Lưu sự kiện'**
  String get calSaveEvent;

  /// No description provided for @calSavedChanges.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu thay đổi'**
  String get calSavedChanges;

  /// No description provided for @calEditLocked.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem lịch nên các ô bên dưới bị khóa.'**
  String get calEditLocked;

  /// No description provided for @calDiscardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ thay đổi?'**
  String get calDiscardTitle;

  /// No description provided for @calDiscardText.
  ///
  /// In vi, this message translates to:
  /// **'Các thay đổi chưa lưu sẽ mất.'**
  String get calDiscardText;

  /// No description provided for @calKeepEditing.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục sửa'**
  String get calKeepEditing;

  /// No description provided for @calDiscard.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ thay đổi'**
  String get calDiscard;

  /// No description provided for @calConflictTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện đã được sửa ở nơi khác'**
  String get calConflictTitle;

  /// No description provided for @calKeepMine.
  ///
  /// In vi, this message translates to:
  /// **'Giữ bản của tôi'**
  String get calKeepMine;

  /// No description provided for @calUseRemote.
  ///
  /// In vi, this message translates to:
  /// **'Dùng bản mới'**
  String get calUseRemote;

  /// No description provided for @calLater.
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get calLater;

  /// No description provided for @calDeleteAnyway.
  ///
  /// In vi, this message translates to:
  /// **'Vẫn xóa'**
  String get calDeleteAnyway;

  /// No description provided for @calRepeatTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lặp lại'**
  String get calRepeatTitle;

  /// No description provided for @calRepeatNone.
  ///
  /// In vi, this message translates to:
  /// **'Không lặp'**
  String get calRepeatNone;

  /// No description provided for @calRepeatDaily.
  ///
  /// In vi, this message translates to:
  /// **'Hằng ngày'**
  String get calRepeatDaily;

  /// No description provided for @calRepeatWeekly.
  ///
  /// In vi, this message translates to:
  /// **'Hằng tuần'**
  String get calRepeatWeekly;

  /// No description provided for @calRepeatMonthly.
  ///
  /// In vi, this message translates to:
  /// **'Hằng tháng'**
  String get calRepeatMonthly;

  /// No description provided for @calRepeatCustom.
  ///
  /// In vi, this message translates to:
  /// **'Tùy chỉnh'**
  String get calRepeatCustom;

  /// No description provided for @calRepeatCustomHint.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi 2 tuần, thứ Hai và thứ Tư…'**
  String get calRepeatCustomHint;

  /// No description provided for @calRepeatEvery.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi'**
  String get calRepeatEvery;

  /// No description provided for @calRepeatUnitDay.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get calRepeatUnitDay;

  /// No description provided for @calRepeatUnitWeek.
  ///
  /// In vi, this message translates to:
  /// **'Tuần'**
  String get calRepeatUnitWeek;

  /// No description provided for @calRepeatUnitMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng'**
  String get calRepeatUnitMonth;

  /// No description provided for @calRepeatDecrease.
  ///
  /// In vi, this message translates to:
  /// **'Giảm'**
  String get calRepeatDecrease;

  /// No description provided for @calRepeatIncrease.
  ///
  /// In vi, this message translates to:
  /// **'Tăng'**
  String get calRepeatIncrease;

  /// No description provided for @calRepeatEnds.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc'**
  String get calRepeatEnds;

  /// No description provided for @calRepeatEndNever.
  ///
  /// In vi, this message translates to:
  /// **'Không bao giờ'**
  String get calRepeatEndNever;

  /// No description provided for @calRepeatEndDate.
  ///
  /// In vi, this message translates to:
  /// **'Đến ngày'**
  String get calRepeatEndDate;

  /// No description provided for @calRepeatEndCount.
  ///
  /// In vi, this message translates to:
  /// **'Sau số lần'**
  String get calRepeatEndCount;

  /// No description provided for @calRepeatEndDateField.
  ///
  /// In vi, this message translates to:
  /// **'Ngày kết thúc'**
  String get calRepeatEndDateField;

  /// No description provided for @calRepeatPlus1Month.
  ///
  /// In vi, this message translates to:
  /// **'+1 tháng'**
  String get calRepeatPlus1Month;

  /// No description provided for @calRepeatPlus3Months.
  ///
  /// In vi, this message translates to:
  /// **'+3 tháng'**
  String get calRepeatPlus3Months;

  /// No description provided for @calRepeatYearEnd.
  ///
  /// In vi, this message translates to:
  /// **'Hết năm'**
  String get calRepeatYearEnd;

  /// No description provided for @calRepeatTimes.
  ///
  /// In vi, this message translates to:
  /// **'lần'**
  String get calRepeatTimes;

  /// No description provided for @calRepeatNext.
  ///
  /// In vi, this message translates to:
  /// **'Các lần kế tiếp'**
  String get calRepeatNext;

  /// No description provided for @calRepeatDone.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get calRepeatDone;

  /// No description provided for @calRepeatLocked.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem nên không đổi được kiểu lặp.'**
  String get calRepeatLocked;

  /// No description provided for @calRepeatRawKept.
  ///
  /// In vi, this message translates to:
  /// **'Luật lặp này được giữ nguyên. Chọn một kiểu bên dưới để thay thế.'**
  String get calRepeatRawKept;

  /// No description provided for @calScopeEditTitle.
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng thay đổi cho…'**
  String get calScopeEditTitle;

  /// No description provided for @calScopeThis.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ sự kiện này'**
  String get calScopeThis;

  /// No description provided for @calScopeFuture.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện này và các lần sau'**
  String get calScopeFuture;

  /// No description provided for @calScopeAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả các lần'**
  String get calScopeAll;

  /// No description provided for @calScopeSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get calScopeSave;

  /// No description provided for @calDeleteRepeatTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa sự kiện lặp lại?'**
  String get calDeleteRepeatTitle;

  /// No description provided for @calLocationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Địa điểm'**
  String get calLocationTitle;

  /// No description provided for @calLocationHint.
  ///
  /// In vi, this message translates to:
  /// **'Phòng họp, địa chỉ hoặc liên kết họp'**
  String get calLocationHint;

  /// No description provided for @calLocationLocked.
  ///
  /// In vi, this message translates to:
  /// **'Bạn xem được địa điểm nhưng không sửa.'**
  String get calLocationLocked;

  /// No description provided for @calLocationNote.
  ///
  /// In vi, this message translates to:
  /// **'Địa điểm chỉ là chữ (chưa có bản đồ). App chưa mở được liên kết web, nên liên kết chỉ được lưu lại.'**
  String get calLocationNote;

  /// No description provided for @calLocationLink.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết họp trực tuyến'**
  String get calLocationLink;

  /// No description provided for @calClear.
  ///
  /// In vi, this message translates to:
  /// **'Xóa'**
  String get calClear;

  /// No description provided for @calInviteesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Người tham gia'**
  String get calInviteesTitle;

  /// No description provided for @calInviteesSearch.
  ///
  /// In vi, this message translates to:
  /// **'Tìm thành viên'**
  String get calInviteesSearch;

  /// No description provided for @calInviteesAll.
  ///
  /// In vi, this message translates to:
  /// **'Chọn tất cả'**
  String get calInviteesAll;

  /// No description provided for @calInviteesNone.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ chọn tất cả'**
  String get calInviteesNone;

  /// No description provided for @calInviteesEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy thành viên nào.'**
  String get calInviteesEmpty;

  /// No description provided for @calInviteesOrganizer.
  ///
  /// In vi, this message translates to:
  /// **'Người tổ chức'**
  String get calInviteesOrganizer;

  /// No description provided for @calInviteesLocked.
  ///
  /// In vi, this message translates to:
  /// **'Bạn xem được danh sách người tham gia nhưng không sửa.'**
  String get calInviteesLocked;

  /// No description provided for @calTzTitle.
  ///
  /// In vi, this message translates to:
  /// **'Múi giờ'**
  String get calTzTitle;

  /// No description provided for @calTzSearch.
  ///
  /// In vi, this message translates to:
  /// **'Tìm thành phố (Tokyo, 東京, Hà Nội…)'**
  String get calTzSearch;

  /// No description provided for @calTzEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy múi giờ nào.'**
  String get calTzEmpty;

  /// No description provided for @calTzYourTime.
  ///
  /// In vi, this message translates to:
  /// **'giờ của bạn'**
  String get calTzYourTime;

  /// No description provided for @calTzSame.
  ///
  /// In vi, this message translates to:
  /// **'Cùng giờ'**
  String get calTzSame;

  /// No description provided for @calTzDst.
  ///
  /// In vi, this message translates to:
  /// **'giờ mùa hè/đổi giờ'**
  String get calTzDst;

  /// No description provided for @calTzNextDay.
  ///
  /// In vi, this message translates to:
  /// **'hôm sau'**
  String get calTzNextDay;

  /// No description provided for @calTzPrevDay.
  ///
  /// In vi, this message translates to:
  /// **'hôm trước'**
  String get calTzPrevDay;

  /// No description provided for @calTzSameDay.
  ///
  /// In vi, this message translates to:
  /// **'cùng ngày'**
  String get calTzSameDay;

  /// No description provided for @calTzLocked.
  ///
  /// In vi, this message translates to:
  /// **'Bạn xem được múi giờ nhưng không sửa.'**
  String get calTzLocked;

  /// No description provided for @calTzStartAt.
  ///
  /// In vi, this message translates to:
  /// **'Giờ bắt đầu ở {zone}: {time}'**
  String calTzStartAt(String zone, String time);

  /// No description provided for @calTzRuleShifted.
  ///
  /// In vi, this message translates to:
  /// **'Ngày lặp trong tuần đã dời theo múi giờ mới.'**
  String get calTzRuleShifted;

  /// No description provided for @calTzOccurrencesMoved.
  ///
  /// In vi, this message translates to:
  /// **'Giờ mùa hè khác nhau nên một số lần lặp sẽ lệch giờ so với trước.'**
  String get calTzOccurrencesMoved;

  /// No description provided for @calEventLocation.
  ///
  /// In vi, this message translates to:
  /// **'Địa điểm'**
  String get calEventLocation;

  /// No description provided for @calEventAttendees.
  ///
  /// In vi, this message translates to:
  /// **'Người tham gia'**
  String get calEventAttendees;

  /// No description provided for @calEventTimeZone.
  ///
  /// In vi, this message translates to:
  /// **'Múi giờ'**
  String get calEventTimeZone;

  /// No description provided for @calNoneYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có'**
  String get calNoneYet;

  /// No description provided for @calNoInvitees.
  ///
  /// In vi, this message translates to:
  /// **'Chưa mời ai'**
  String get calNoInvitees;

  /// No description provided for @calReminderTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lời nhắc'**
  String get calReminderTitle;

  /// No description provided for @calReminderBefore.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc tôi trước'**
  String get calReminderBefore;

  /// No description provided for @calReminderAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm'**
  String get calReminderAdd;

  /// No description provided for @calReminderUnitMin.
  ///
  /// In vi, this message translates to:
  /// **'phút'**
  String get calReminderUnitMin;

  /// No description provided for @calReminderUnitHour.
  ///
  /// In vi, this message translates to:
  /// **'giờ'**
  String get calReminderUnitHour;

  /// No description provided for @calReminderUnitDay.
  ///
  /// In vi, this message translates to:
  /// **'ngày'**
  String get calReminderUnitDay;

  /// No description provided for @calReminderRemove.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ'**
  String get calReminderRemove;

  /// No description provided for @calReminderPreview.
  ///
  /// In vi, this message translates to:
  /// **'Sẽ nhắc lúc'**
  String get calReminderPreview;

  /// No description provided for @calReminderPast.
  ///
  /// In vi, this message translates to:
  /// **'Đã qua'**
  String get calReminderPast;

  /// No description provided for @calReminderLimit.
  ///
  /// In vi, this message translates to:
  /// **'Tối đa 5 lời nhắc cho mỗi sự kiện.'**
  String get calReminderLimit;

  /// No description provided for @calReminderLocked.
  ///
  /// In vi, this message translates to:
  /// **'Bạn xem được lời nhắc nhưng không sửa.'**
  String get calReminderLocked;

  /// No description provided for @calReminderFoot.
  ///
  /// In vi, this message translates to:
  /// **'Nếu sự kiện đổi giờ, lời nhắc dời theo. Nếu bị hủy, lời nhắc tự hủy.'**
  String get calReminderFoot;

  /// No description provided for @calEventReminders.
  ///
  /// In vi, this message translates to:
  /// **'Lời nhắc'**
  String get calEventReminders;

  /// No description provided for @calNoReminders.
  ///
  /// In vi, this message translates to:
  /// **'Không nhắc'**
  String get calNoReminders;

  /// No description provided for @calRemindersUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Chưa khả dụng'**
  String get calRemindersUnavailable;

  /// No description provided for @calCreateNote.
  ///
  /// In vi, this message translates to:
  /// **'Tạo ghi chú họp'**
  String get calCreateNote;

  /// No description provided for @calNoteCreating.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo…'**
  String get calNoteCreating;

  /// No description provided for @calOpenOccurrenceNote.
  ///
  /// In vi, this message translates to:
  /// **'Mở ghi chú buổi này'**
  String get calOpenOccurrenceNote;

  /// No description provided for @calCreateOccurrenceNote.
  ///
  /// In vi, this message translates to:
  /// **'Tạo ghi chú buổi này'**
  String get calCreateOccurrenceNote;

  /// No description provided for @calOpenPreviousNote.
  ///
  /// In vi, this message translates to:
  /// **'Mở ghi chú buổi trước'**
  String get calOpenPreviousNote;

  /// No description provided for @calOpenSeriesNote.
  ///
  /// In vi, this message translates to:
  /// **'Mở ghi chú cả chuỗi'**
  String get calOpenSeriesNote;

  /// No description provided for @calCreateSeriesNote.
  ///
  /// In vi, this message translates to:
  /// **'Tạo ghi chú cả chuỗi'**
  String get calCreateSeriesNote;

  /// No description provided for @calNoteCreateFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tạo được ghi chú. Kiểm tra mạng rồi thử lại.'**
  String get calNoteCreateFailed;

  /// No description provided for @calShownUpTo.
  ///
  /// In vi, this message translates to:
  /// **'Đã hiện đến {date}'**
  String calShownUpTo(String date);

  /// No description provided for @calEventLabel.
  ///
  /// In vi, this message translates to:
  /// **'{title}, {time}'**
  String calEventLabel(String title, String time);

  /// No description provided for @calTimeRange.
  ///
  /// In vi, this message translates to:
  /// **'{start} đến {end}'**
  String calTimeRange(String start, String end);

  /// No description provided for @calQuickSavedOffline.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu trên máy — sẽ đồng bộ khi có mạng'**
  String get calQuickSavedOffline;

  /// No description provided for @calQuickCreated.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo “{title}”'**
  String calQuickCreated(String title);

  /// No description provided for @calStartsIn.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu sau {d}'**
  String calStartsIn(String d);

  /// No description provided for @calRemaining.
  ///
  /// In vi, this message translates to:
  /// **'Đang diễn ra · còn {d}'**
  String calRemaining(String d);

  /// No description provided for @calDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa sự kiện?'**
  String get calDeleteTitle;

  /// No description provided for @calDeleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa “{title}”'**
  String calDeleted(String title);

  /// No description provided for @calDeleteNotifies.
  ///
  /// In vi, this message translates to:
  /// **'{n} người tham gia sẽ nhận thông báo hủy.'**
  String calDeleteNotifies(int n);

  /// No description provided for @calConflictText.
  ///
  /// In vi, this message translates to:
  /// **'Bản mới có tên “{remoteTitle}”. Bạn muốn giữ bản nào?'**
  String calConflictText(String remoteTitle);

  /// No description provided for @calDeleteConflict.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện vừa được sửa ở nơi khác (“{remoteTitle}”). Bạn vẫn muốn xóa bản mới này?'**
  String calDeleteConflict(String remoteTitle);

  /// No description provided for @calRepeatOnWeekday.
  ///
  /// In vi, this message translates to:
  /// **'Vào {dow}'**
  String calRepeatOnWeekday(String dow);

  /// No description provided for @calRepeatOnDay.
  ///
  /// In vi, this message translates to:
  /// **'Vào ngày {day} mỗi tháng'**
  String calRepeatOnDay(int day);

  /// No description provided for @calInviteeRemove.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ {name}'**
  String calInviteeRemove(String name);

  /// No description provided for @calPeopleCount.
  ///
  /// In vi, this message translates to:
  /// **'{n} người'**
  String calPeopleCount(int n);

  /// No description provided for @colorSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Màu sự kiện'**
  String get colorSheetTitle;

  /// No description provided for @colorSheetGroup.
  ///
  /// In vi, this message translates to:
  /// **'Màu'**
  String get colorSheetGroup;

  /// No description provided for @colorSheetLocked.
  ///
  /// In vi, this message translates to:
  /// **'Bạn thấy màu nhưng không đổi được.'**
  String get colorSheetLocked;

  /// No description provided for @colorSheetHint.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi màu có kèm tên và hình riêng, nên vẫn phân biệt được khi không nhìn rõ màu.'**
  String get colorSheetHint;

  /// No description provided for @colorSheetPreview.
  ///
  /// In vi, this message translates to:
  /// **'{range} · {name}'**
  String colorSheetPreview(String range, String name);

  /// No description provided for @dayToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get dayToday;

  /// No description provided for @dayPrevDay.
  ///
  /// In vi, this message translates to:
  /// **'Ngày trước'**
  String get dayPrevDay;

  /// No description provided for @dayNextDay.
  ///
  /// In vi, this message translates to:
  /// **'Ngày sau'**
  String get dayNextDay;

  /// No description provided for @dayMore.
  ///
  /// In vi, this message translates to:
  /// **'Thêm'**
  String get dayMore;

  /// No description provided for @dayMonthView.
  ///
  /// In vi, this message translates to:
  /// **'Xem theo tháng'**
  String get dayMonthView;

  /// No description provided for @dayListView.
  ///
  /// In vi, this message translates to:
  /// **'Dạng danh sách'**
  String get dayListView;

  /// No description provided for @dayBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get dayBack;

  /// No description provided for @dayAddToDay.
  ///
  /// In vi, this message translates to:
  /// **'Thêm vào ngày này'**
  String get dayAddToDay;

  /// No description provided for @dayNewEvent.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện mới'**
  String get dayNewEvent;

  /// No description provided for @dayNewTask.
  ///
  /// In vi, this message translates to:
  /// **'Việc có hạn'**
  String get dayNewTask;

  /// No description provided for @dayDailyNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú hằng ngày'**
  String get dayDailyNote;

  /// No description provided for @dayShared.
  ///
  /// In vi, this message translates to:
  /// **'chung'**
  String get dayShared;

  /// No description provided for @dayTasksDue.
  ///
  /// In vi, this message translates to:
  /// **'Việc đến hạn'**
  String get dayTasksDue;

  /// No description provided for @dayOverdue.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn'**
  String get dayOverdue;

  /// No description provided for @dayNoTasks.
  ///
  /// In vi, this message translates to:
  /// **'Không có công việc nào đến hạn ngày này.'**
  String get dayNoTasks;

  /// No description provided for @dayEvents.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện'**
  String get dayEvents;

  /// No description provided for @dayAllDay.
  ///
  /// In vi, this message translates to:
  /// **'Cả ngày'**
  String get dayAllDay;

  /// No description provided for @dayNoEvents.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có sự kiện nào trong ngày này.'**
  String get dayNoEvents;

  /// No description provided for @dayLive.
  ///
  /// In vi, this message translates to:
  /// **'Đang diễn ra'**
  String get dayLive;

  /// No description provided for @daySetTime.
  ///
  /// In vi, this message translates to:
  /// **'Đặt giờ'**
  String get daySetTime;

  /// No description provided for @daySetTimeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đặt giờ cho công việc'**
  String get daySetTimeTitle;

  /// No description provided for @dayRecreateTask.
  ///
  /// In vi, this message translates to:
  /// **'Tạo lại thành việc mới'**
  String get dayRecreateTask;

  /// No description provided for @dayOpenNote.
  ///
  /// In vi, this message translates to:
  /// **'Mở ghi chú'**
  String get dayOpenNote;

  /// No description provided for @dayTaskFromNote.
  ///
  /// In vi, this message translates to:
  /// **'Tên việc lấy từ ghi chú.'**
  String get dayTaskFromNote;

  /// No description provided for @dayTaskDeleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa việc'**
  String get dayTaskDeleted;

  /// No description provided for @dayDeleteTask.
  ///
  /// In vi, this message translates to:
  /// **'Xóa việc'**
  String get dayDeleteTask;

  /// No description provided for @daySaveTask.
  ///
  /// In vi, this message translates to:
  /// **'Lưu việc'**
  String get daySaveTask;

  /// No description provided for @dayTaskDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get dayTaskDate;

  /// No description provided for @dayTaskName.
  ///
  /// In vi, this message translates to:
  /// **'Tên việc'**
  String get dayTaskName;

  /// No description provided for @dayEditTaskTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sửa việc'**
  String get dayEditTaskTitle;

  /// No description provided for @dayTaskBlockGone.
  ///
  /// In vi, this message translates to:
  /// **'Dòng tạo ra việc này không còn trong ghi chú.'**
  String get dayTaskBlockGone;

  /// No description provided for @dayTaskNoteGone.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú của việc này không còn trên máy này.'**
  String get dayTaskNoteGone;

  /// No description provided for @dayOtherTime.
  ///
  /// In vi, this message translates to:
  /// **'Giờ khác'**
  String get dayOtherTime;

  /// No description provided for @dayRemoveTime.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ giờ (chỉ giữ ngày hạn)'**
  String get dayRemoveTime;

  /// No description provided for @dayAddTaskTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm việc có hạn'**
  String get dayAddTaskTitle;

  /// No description provided for @dayTaskHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Gửi báo giá'**
  String get dayTaskHint;

  /// No description provided for @dayAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm'**
  String get dayAdd;

  /// No description provided for @dayTasksFailedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được danh sách việc'**
  String get dayTasksFailedTitle;

  /// No description provided for @dayRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get dayRetry;

  /// No description provided for @daySaving.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu'**
  String get daySaving;

  /// No description provided for @dayDailyNoneReadOnly.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ghi chú cho {dm}'**
  String dayDailyNoneReadOnly(String dm);

  /// No description provided for @dayDailyNone.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có — chạm để viết ghi chú cho {dm}'**
  String dayDailyNone(String dm);

  /// No description provided for @dayOverdueMore.
  ///
  /// In vi, this message translates to:
  /// **'và {n} việc quá hạn khác'**
  String dayOverdueMore(int n);

  /// No description provided for @daySummary.
  ///
  /// In vi, this message translates to:
  /// **'{events} sự kiện · {open}/{total} việc còn lại'**
  String daySummary(int events, int open, int total);

  /// No description provided for @dayAddTaskFor.
  ///
  /// In vi, this message translates to:
  /// **'Hạn: {day}'**
  String dayAddTaskFor(String day);

  /// No description provided for @dayTaskDone.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn thành: {title}'**
  String dayTaskDone(String title);

  /// No description provided for @dayTaskOpen.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xong: {title}'**
  String dayTaskOpen(String title);

  /// No description provided for @meetFindTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tìm trong ghi chú họp'**
  String get meetFindTitle;

  /// No description provided for @meetFindBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get meetFindBack;

  /// No description provided for @meetFindOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — chỉ tìm trong ghi chú đã tải trên máy'**
  String get meetFindOffline;

  /// No description provided for @meetFindHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm nội dung họp, ví dụ: ngân sách'**
  String get meetFindHint;

  /// No description provided for @meetFindField.
  ///
  /// In vi, this message translates to:
  /// **'Tìm trong ghi chú họp'**
  String get meetFindField;

  /// No description provided for @meetFindClear.
  ///
  /// In vi, this message translates to:
  /// **'Xóa từ khóa'**
  String get meetFindClear;

  /// No description provided for @meetFindRecent.
  ///
  /// In vi, this message translates to:
  /// **'Tìm gần đây'**
  String get meetFindRecent;

  /// No description provided for @meetFindAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả ghi chú họp, mới nhất trước'**
  String get meetFindAll;

  /// No description provided for @meetFindEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không thấy cuộc họp nào'**
  String get meetFindEmptyTitle;

  /// No description provided for @meetFindEmptyText.
  ///
  /// In vi, this message translates to:
  /// **'Thử từ khóa khác hoặc nới bộ lọc. Chỉ tìm trong những cuộc họp đã có ghi chú.'**
  String get meetFindEmptyText;

  /// No description provided for @meetFindNoNotesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ghi chú họp nào'**
  String get meetFindNoNotesTitle;

  /// No description provided for @meetFindNoNotesText.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú gắn vào cuộc họp sẽ tìm được ở đây.'**
  String get meetFindNoNotesText;

  /// No description provided for @meetFindClearFilters.
  ///
  /// In vi, this message translates to:
  /// **'Xóa bộ lọc'**
  String get meetFindClearFilters;

  /// No description provided for @meetFindErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được ghi chú họp'**
  String get meetFindErrorTitle;

  /// No description provided for @meetFindRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get meetFindRetry;

  /// No description provided for @meetFindFilters.
  ///
  /// In vi, this message translates to:
  /// **'Bộ lọc'**
  String get meetFindFilters;

  /// No description provided for @meetFindFiltersGroup.
  ///
  /// In vi, this message translates to:
  /// **'Bộ lọc đang bật'**
  String get meetFindFiltersGroup;

  /// No description provided for @meetFindSheetDate.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian'**
  String get meetFindSheetDate;

  /// No description provided for @meetFindSheetPeople.
  ///
  /// In vi, this message translates to:
  /// **'Người tham dự'**
  String get meetFindSheetPeople;

  /// No description provided for @meetFindSheetTags.
  ///
  /// In vi, this message translates to:
  /// **'Thẻ / dự án'**
  String get meetFindSheetTags;

  /// No description provided for @meetFindSheetType.
  ///
  /// In vi, this message translates to:
  /// **'Loại họp'**
  String get meetFindSheetType;

  /// No description provided for @meetFindRecurringOnly.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ họp lặp'**
  String get meetFindRecurringOnly;

  /// No description provided for @meetFindRecurring.
  ///
  /// In vi, this message translates to:
  /// **'Họp lặp'**
  String get meetFindRecurring;

  /// No description provided for @meetFindClearSheet.
  ///
  /// In vi, this message translates to:
  /// **'Xóa lọc'**
  String get meetFindClearSheet;

  /// No description provided for @meetFindAnyTime.
  ///
  /// In vi, this message translates to:
  /// **'Mọi lúc'**
  String get meetFindAnyTime;

  /// No description provided for @meetFindDays7.
  ///
  /// In vi, this message translates to:
  /// **'7 ngày'**
  String get meetFindDays7;

  /// No description provided for @meetFindDays30.
  ///
  /// In vi, this message translates to:
  /// **'30 ngày'**
  String get meetFindDays30;

  /// No description provided for @meetFindLastWeek.
  ///
  /// In vi, this message translates to:
  /// **'Tuần trước'**
  String get meetFindLastWeek;

  /// No description provided for @meetFindNoPeople.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có người tham dự nào được ghi trong các cuộc họp này.'**
  String get meetFindNoPeople;

  /// No description provided for @meetFindNoTags.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thẻ nào ở các ghi chú họp.'**
  String get meetFindNoTags;

  /// No description provided for @meetFindFiltersWithCount.
  ///
  /// In vi, this message translates to:
  /// **'Bộ lọc · {n}'**
  String meetFindFiltersWithCount(int n);

  /// No description provided for @meetFindSummary.
  ///
  /// In vi, this message translates to:
  /// **'{n} cuộc họp có ghi chú khớp'**
  String meetFindSummary(int n);

  /// No description provided for @meetFindShow.
  ///
  /// In vi, this message translates to:
  /// **'Xem {n} cuộc họp'**
  String meetFindShow(int n);

  /// No description provided for @meetFindRemoveFilter.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ lọc {what}'**
  String meetFindRemoveFilter(String what);

  /// No description provided for @meetFindResultLabel.
  ///
  /// In vi, this message translates to:
  /// **'{title}, {when}'**
  String meetFindResultLabel(String title, String when);

  /// No description provided for @meetingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Họp và ghi chú'**
  String get meetingTitle;

  /// No description provided for @meetingBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get meetingBack;

  /// No description provided for @meetingOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — chỉ hiện ghi chú đã tải'**
  String get meetingOffline;

  /// No description provided for @meetingWeekGroup.
  ///
  /// In vi, this message translates to:
  /// **'Tuần này'**
  String get meetingWeekGroup;

  /// No description provided for @meetingFilterGroup.
  ///
  /// In vi, this message translates to:
  /// **'Lọc theo ghi chú'**
  String get meetingFilterGroup;

  /// No description provided for @meetingPreview.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước'**
  String get meetingPreview;

  /// No description provided for @meetingToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get meetingToday;

  /// No description provided for @meetingYesterday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm qua'**
  String get meetingYesterday;

  /// No description provided for @meetingTomorrow.
  ///
  /// In vi, this message translates to:
  /// **'Ngày mai'**
  String get meetingTomorrow;

  /// No description provided for @meetingNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get meetingNote;

  /// No description provided for @meetingNoNote.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi'**
  String get meetingNoNote;

  /// No description provided for @meetingQuick.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhanh'**
  String get meetingQuick;

  /// No description provided for @meetingLegendHas.
  ///
  /// In vi, this message translates to:
  /// **'Có ghi chú'**
  String get meetingLegendHas;

  /// No description provided for @meetingLegendMissed.
  ///
  /// In vi, this message translates to:
  /// **'Đã họp, chưa ghi'**
  String get meetingLegendMissed;

  /// No description provided for @meetingLegendUpcoming.
  ///
  /// In vi, this message translates to:
  /// **'Sắp tới'**
  String get meetingLegendUpcoming;

  /// No description provided for @meetingEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có cuộc họp nào'**
  String get meetingEmptyTitle;

  /// No description provided for @meetingNoMatch.
  ///
  /// In vi, this message translates to:
  /// **'Không có cuộc họp nào khớp'**
  String get meetingNoMatch;

  /// No description provided for @meetingNoMeetingThatDay.
  ///
  /// In vi, this message translates to:
  /// **'Ngày này chưa có cuộc họp'**
  String get meetingNoMeetingThatDay;

  /// No description provided for @meetingErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được lịch'**
  String get meetingErrorTitle;

  /// No description provided for @meetingRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get meetingRetry;

  /// No description provided for @meetingQuickTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhanh cho cuộc họp'**
  String get meetingQuickTitle;

  /// No description provided for @meetingQuickHint.
  ///
  /// In vi, this message translates to:
  /// **'Quyết định, việc cần làm, ý chính…'**
  String get meetingQuickHint;

  /// No description provided for @meetingQuickField.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung ghi nhanh'**
  String get meetingQuickField;

  /// No description provided for @meetingLater.
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get meetingLater;

  /// No description provided for @meetingSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu vào cuộc họp'**
  String get meetingSave;

  /// No description provided for @meetingSaving.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu…'**
  String get meetingSaving;

  /// No description provided for @meetingFindEntry.
  ///
  /// In vi, this message translates to:
  /// **'Tìm trong ghi chú họp'**
  String get meetingFindEntry;

  /// No description provided for @meetingTasksEntry.
  ///
  /// In vi, this message translates to:
  /// **'Việc từ cuộc họp'**
  String get meetingTasksEntry;

  /// No description provided for @meetingAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả {n}'**
  String meetingAll(int n);

  /// No description provided for @meetingWithNote.
  ///
  /// In vi, this message translates to:
  /// **'Có ghi chú {n}'**
  String meetingWithNote(int n);

  /// No description provided for @meetingWithoutNote.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ghi chú {n}'**
  String meetingWithoutNote(int n);

  /// No description provided for @meetingOpenTasks.
  ///
  /// In vi, this message translates to:
  /// **'{n} việc mở'**
  String meetingOpenTasks(int n);

  /// No description provided for @meetingSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu ghi chú cho “{title}”'**
  String meetingSaved(String title);

  /// No description provided for @meetTasksTitle.
  ///
  /// In vi, this message translates to:
  /// **'Việc từ cuộc họp'**
  String get meetTasksTitle;

  /// No description provided for @meetTasksBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get meetTasksBack;

  /// No description provided for @meetTasksOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — thay đổi lưu trên máy, đồng bộ khi có mạng'**
  String get meetTasksOffline;

  /// No description provided for @meetTasksByMeeting.
  ///
  /// In vi, this message translates to:
  /// **'Theo cuộc họp'**
  String get meetTasksByMeeting;

  /// No description provided for @meetTasksByDue.
  ///
  /// In vi, this message translates to:
  /// **'Theo hạn'**
  String get meetTasksByDue;

  /// No description provided for @meetTasksEveryone.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get meetTasksEveryone;

  /// No description provided for @meetTasksMine.
  ///
  /// In vi, this message translates to:
  /// **'Của tôi'**
  String get meetTasksMine;

  /// No description provided for @meetTasksPersonChip.
  ///
  /// In vi, this message translates to:
  /// **'{name} ({count})'**
  String meetTasksPersonChip(String name, int count);

  /// No description provided for @meetTasksPersonEmpty.
  ///
  /// In vi, this message translates to:
  /// **'{name} không có việc nào đang mở'**
  String meetTasksPersonEmpty(String name);

  /// No description provided for @meetTasksPersonEmptyText.
  ///
  /// In vi, this message translates to:
  /// **'Bật “Hiện việc đã xong” để xem các việc đã hoàn thành.'**
  String get meetTasksPersonEmptyText;

  /// No description provided for @meetTasksShowDone.
  ///
  /// In vi, this message translates to:
  /// **'Hiện việc đã xong'**
  String get meetTasksShowDone;

  /// No description provided for @meetTasksGroupLabel.
  ///
  /// In vi, this message translates to:
  /// **'Cách nhóm việc'**
  String get meetTasksGroupLabel;

  /// No description provided for @meetTasksWhoLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lọc theo người nhận'**
  String get meetTasksWhoLabel;

  /// No description provided for @meetTasksEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không còn việc từ họp'**
  String get meetTasksEmptyTitle;

  /// No description provided for @meetTasksEmptyText.
  ///
  /// In vi, this message translates to:
  /// **'Mọi việc phát sinh từ cuộc họp đã xong.'**
  String get meetTasksEmptyText;

  /// No description provided for @meetTasksNoneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có việc nào từ họp'**
  String get meetTasksNoneTitle;

  /// No description provided for @meetTasksNoneText.
  ///
  /// In vi, this message translates to:
  /// **'Việc trong ghi chú họp sẽ hiện ở đây.'**
  String get meetTasksNoneText;

  /// No description provided for @meetTasksErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được việc'**
  String get meetTasksErrorTitle;

  /// No description provided for @meetTasksRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get meetTasksRetry;

  /// No description provided for @meetTasksUndo.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get meetTasksUndo;

  /// No description provided for @meetTasksToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get meetTasksToday;

  /// No description provided for @meetTasksTomorrow.
  ///
  /// In vi, this message translates to:
  /// **'Ngày mai'**
  String get meetTasksTomorrow;

  /// No description provided for @meetTasksOverdue.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn'**
  String get meetTasksOverdue;

  /// No description provided for @meetTasksWeek.
  ///
  /// In vi, this message translates to:
  /// **'Trong tuần'**
  String get meetTasksWeek;

  /// No description provided for @meetTasksLater.
  ///
  /// In vi, this message translates to:
  /// **'Sau đó'**
  String get meetTasksLater;

  /// No description provided for @meetTasksDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã xong'**
  String get meetTasksDone;

  /// No description provided for @meetTasksReopened.
  ///
  /// In vi, this message translates to:
  /// **'Đã mở lại việc'**
  String get meetTasksReopened;

  /// No description provided for @meetTasksViewOnly.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem nên không đổi được trạng thái việc'**
  String get meetTasksViewOnly;

  /// No description provided for @meetTasksProgress.
  ///
  /// In vi, this message translates to:
  /// **'{done}/{total} việc xong'**
  String meetTasksProgress(int done, int total);

  /// No description provided for @meetTasksOverdueDays.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn {n} ngày'**
  String meetTasksOverdueDays(int n);

  /// No description provided for @meetTasksGroupCount.
  ///
  /// In vi, this message translates to:
  /// **'{label} · {n}'**
  String meetTasksGroupCount(String label, int n);

  /// No description provided for @meetTasksDoneToast.
  ///
  /// In vi, this message translates to:
  /// **'Đã xong · ghi chú họp “{title}” sẽ cập nhật khi bạn mở'**
  String meetTasksDoneToast(String title);

  /// No description provided for @meetTasksOpenMeeting.
  ///
  /// In vi, this message translates to:
  /// **'Mở ghi chú họp {title}'**
  String meetTasksOpenMeeting(String title);

  /// No description provided for @calOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch khi ngoại tuyến'**
  String get calOfflineTitle;

  /// No description provided for @calOfflineBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get calOfflineBack;

  /// No description provided for @calOfflineQueue.
  ///
  /// In vi, this message translates to:
  /// **'Hàng đợi đồng bộ'**
  String get calOfflineQueue;

  /// No description provided for @calOfflineDeletedFallback.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện đã xóa'**
  String get calOfflineDeletedFallback;

  /// No description provided for @calOfflineOfflineHint.
  ///
  /// In vi, this message translates to:
  /// **'Hiện ngay trên lịch của bạn, gửi lên khi có mạng.'**
  String get calOfflineOfflineHint;

  /// No description provided for @calOfflineSyncingHint.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cứ dùng lịch bình thường.'**
  String get calOfflineSyncingHint;

  /// No description provided for @calOfflineOkHint.
  ///
  /// In vi, this message translates to:
  /// **'Mọi thay đổi lịch đã được gửi.'**
  String get calOfflineOkHint;

  /// No description provided for @calOfflineEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không có thay đổi lịch nào đang chờ.'**
  String get calOfflineEmpty;

  /// No description provided for @calOfflineCreate.
  ///
  /// In vi, this message translates to:
  /// **'Tạo sự kiện (ngoại tuyến)'**
  String get calOfflineCreate;

  /// No description provided for @calOfflineWaitNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Chờ có mạng'**
  String get calOfflineWaitNetwork;

  /// No description provided for @calOfflineSending.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi…'**
  String get calOfflineSending;

  /// No description provided for @calOfflineSyncNow.
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ ngay'**
  String get calOfflineSyncNow;

  /// No description provided for @calOfflineViewOnly.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem nên không tạo được sự kiện khi ngoại tuyến.'**
  String get calOfflineViewOnly;

  /// No description provided for @calOfflineFoot.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi lưu trên máy, không mất khi tắt và mở lại app. Nếu người khác đã xóa sự kiện bạn sửa, app báo rõ và giữ nội dung của bạn.'**
  String get calOfflineFoot;

  /// No description provided for @calOfflineSyncing.
  ///
  /// In vi, this message translates to:
  /// **'Đang đồng bộ…'**
  String get calOfflineSyncing;

  /// No description provided for @calOfflineAllSynced.
  ///
  /// In vi, this message translates to:
  /// **'Đã đồng bộ xong'**
  String get calOfflineAllSynced;

  /// No description provided for @calOfflineOfflinePill.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến · {n} thay đổi chờ đồng bộ'**
  String calOfflineOfflinePill(int n);

  /// No description provided for @calOfflinePendingPill.
  ///
  /// In vi, this message translates to:
  /// **'{n} thay đổi chờ đồng bộ'**
  String calOfflinePendingPill(int n);

  /// No description provided for @timeSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn giờ'**
  String get timeSheetTitle;

  /// No description provided for @timeSheetStep.
  ///
  /// In vi, this message translates to:
  /// **'Bước 15 phút'**
  String get timeSheetStep;

  /// No description provided for @timeSheetHourGroup.
  ///
  /// In vi, this message translates to:
  /// **'Giờ và phút'**
  String get timeSheetHourGroup;

  /// No description provided for @timeSheetHour.
  ///
  /// In vi, this message translates to:
  /// **'Giờ'**
  String get timeSheetHour;

  /// No description provided for @timeSheetMinute.
  ///
  /// In vi, this message translates to:
  /// **'Phút'**
  String get timeSheetMinute;

  /// No description provided for @timeSheetEndsAfter.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc sau'**
  String get timeSheetEndsAfter;

  /// No description provided for @timeSheetDstGap.
  ///
  /// In vi, this message translates to:
  /// **'Giờ {picked} không có vào ngày này (đồng hồ nhảy giờ), sẽ lưu thành {actual}.'**
  String timeSheetDstGap(String picked, String actual);

  /// No description provided for @timeSheetAmbiguous.
  ///
  /// In vi, this message translates to:
  /// **'Giờ {picked} xảy ra hai lần vào ngày này (đồng hồ lùi), sẽ lưu theo lần đầu ({offset}).'**
  String timeSheetAmbiguous(String picked, String offset);

  /// No description provided for @taskDoneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn thành công việc'**
  String get taskDoneTitle;

  /// No description provided for @taskDoneOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — đánh dấu áp dụng trên máy, đồng bộ sau'**
  String get taskDoneOffline;

  /// No description provided for @taskDoneLead.
  ///
  /// In vi, this message translates to:
  /// **'Một công việc, hai nơi: tick ở lịch hoặc ở ghi chú đều được, nơi kia cập nhật ngay.'**
  String get taskDoneLead;

  /// No description provided for @taskDoneCalHead.
  ///
  /// In vi, this message translates to:
  /// **'Trên lịch · Việc đến hạn'**
  String get taskDoneCalHead;

  /// No description provided for @taskDoneNoteHead.
  ///
  /// In vi, this message translates to:
  /// **'Trong ghi chú sự kiện'**
  String get taskDoneNoteHead;

  /// No description provided for @taskDoneNoteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Việc cần làm'**
  String get taskDoneNoteTitle;

  /// No description provided for @taskDoneTaskTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi báo giá cho Kuma'**
  String get taskDoneTaskTitle;

  /// No description provided for @taskDoneTaskSub.
  ///
  /// In vi, this message translates to:
  /// **'09:30 · Họp kế hoạch quý 4'**
  String get taskDoneTaskSub;

  /// No description provided for @taskDoneOpen.
  ///
  /// In vi, this message translates to:
  /// **'Chưa hoàn thành'**
  String get taskDoneOpen;

  /// No description provided for @taskDoneAssignee.
  ///
  /// In vi, this message translates to:
  /// **'Người được giao: Linh Trần · mọi người có quyền sửa đều tick được'**
  String get taskDoneAssignee;

  /// No description provided for @taskDoneViewer.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem hoặc bình luận nên ô hoàn thành bị khóa. Người có quyền chỉnh sửa tick được, kể cả khi không phải người được giao.'**
  String get taskDoneViewer;

  /// No description provided for @taskDoneSaving.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu'**
  String get taskDoneSaving;

  /// No description provided for @taskDoneError.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được, đã hoàn tác. Kiểm tra mạng rồi thử lại.'**
  String get taskDoneError;

  /// No description provided for @taskDoneUndo.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get taskDoneUndo;

  /// No description provided for @taskDoneHistHead.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử gần đây'**
  String get taskDoneHistHead;

  /// No description provided for @taskDoneHistEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lịch sử — thử tick.'**
  String get taskDoneHistEmpty;

  /// No description provided for @taskDoneLabHead.
  ///
  /// In vi, this message translates to:
  /// **'Phòng thử'**
  String get taskDoneLabHead;

  /// No description provided for @taskDoneRemote.
  ///
  /// In vi, this message translates to:
  /// **'Hà tick ở máy khác'**
  String get taskDoneRemote;

  /// No description provided for @taskDoneFailNext.
  ///
  /// In vi, this message translates to:
  /// **'Lần lưu tới sẽ lỗi'**
  String get taskDoneFailNext;

  /// No description provided for @taskDoneReset.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại công việc'**
  String get taskDoneReset;

  /// No description provided for @taskDoneMe.
  ///
  /// In vi, this message translates to:
  /// **'Bạn'**
  String get taskDoneMe;

  /// No description provided for @taskDoneHa.
  ///
  /// In vi, this message translates to:
  /// **'Hà'**
  String get taskDoneHa;

  /// No description provided for @taskDoneDone.
  ///
  /// In vi, this message translates to:
  /// **'{by} hoàn thành lúc {at}'**
  String taskDoneDone(String by, String at);

  /// No description provided for @taskDoneHistDone.
  ///
  /// In vi, this message translates to:
  /// **'{n} hoàn thành lúc {at}'**
  String taskDoneHistDone(String n, String at);

  /// No description provided for @taskDoneHistUndone.
  ///
  /// In vi, this message translates to:
  /// **'{n} bỏ dấu lúc {at}'**
  String taskDoneHistUndone(String n, String at);

  /// No description provided for @calTzDiffHours.
  ///
  /// In vi, this message translates to:
  /// **'{sign}{hours}{minutes} giờ'**
  String calTzDiffHours(String sign, int hours, String minutes);

  /// No description provided for @calColor0.
  ///
  /// In vi, this message translates to:
  /// **'Xanh ngọc'**
  String get calColor0;

  /// No description provided for @calColor1.
  ///
  /// In vi, this message translates to:
  /// **'Xanh dương'**
  String get calColor1;

  /// No description provided for @calColor2.
  ///
  /// In vi, this message translates to:
  /// **'Tím'**
  String get calColor2;

  /// No description provided for @calColor3.
  ///
  /// In vi, this message translates to:
  /// **'Hồng'**
  String get calColor3;

  /// No description provided for @calColor4.
  ///
  /// In vi, this message translates to:
  /// **'Cam'**
  String get calColor4;

  /// No description provided for @calColor5.
  ///
  /// In vi, this message translates to:
  /// **'Vàng'**
  String get calColor5;

  /// No description provided for @calColor6.
  ///
  /// In vi, this message translates to:
  /// **'Xanh lá'**
  String get calColor6;

  /// No description provided for @calColor7.
  ///
  /// In vi, this message translates to:
  /// **'Xám'**
  String get calColor7;

  /// No description provided for @dayCheckedOn.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ đánh dấu hoàn thành'**
  String get dayCheckedOn;

  /// No description provided for @dayCheckedOff.
  ///
  /// In vi, this message translates to:
  /// **'Đánh dấu hoàn thành'**
  String get dayCheckedOff;

  /// No description provided for @meetTasksReopenLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mở lại việc {task}'**
  String meetTasksReopenLabel(String task);

  /// No description provided for @meetTasksTickLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đánh dấu xong việc {task}'**
  String meetTasksTickLabel(String task);

  /// No description provided for @calOfflineAll.
  ///
  /// In vi, this message translates to:
  /// **'Mọi sự kiện đã lưu trên máy này đều xem được khi ngoại tuyến.'**
  String get calOfflineAll;

  /// No description provided for @calOfflineCacheSameYear.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu đã tải trên máy: tháng {m1} – tháng {m2}/{year}. Ngoài khoảng này báo “chưa có dữ liệu”.'**
  String calOfflineCacheSameYear(int m1, int m2, int year);

  /// No description provided for @calOfflineCacheDiffYear.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu đã tải trên máy: tháng {m1}/{y1} – tháng {m2}/{y2}. Ngoài khoảng này báo “chưa có dữ liệu”.'**
  String calOfflineCacheDiffYear(int m1, int y1, int m2, int y2);

  /// No description provided for @calOfflineKindCreate.
  ///
  /// In vi, this message translates to:
  /// **'Tạo mới'**
  String get calOfflineKindCreate;

  /// No description provided for @calOfflineKindUpdate.
  ///
  /// In vi, this message translates to:
  /// **'Đã sửa'**
  String get calOfflineKindUpdate;

  /// No description provided for @calOfflineKindDelete.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa'**
  String get calOfflineKindDelete;

  /// No description provided for @calOfflineStateWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Chờ đồng bộ'**
  String get calOfflineStateWaiting;

  /// No description provided for @calOfflineStateConflict.
  ///
  /// In vi, this message translates to:
  /// **'Cần gộp'**
  String get calOfflineStateConflict;

  /// No description provided for @calOfflineStateRejected.
  ///
  /// In vi, this message translates to:
  /// **'Bị từ chối'**
  String get calOfflineStateRejected;

  /// No description provided for @calOfflineRejectedWith.
  ///
  /// In vi, this message translates to:
  /// **'Không áp dụng được: {error}. Nội dung bạn nhập vẫn được giữ để xem hoặc sao chép.'**
  String calOfflineRejectedWith(String error);

  /// No description provided for @calOfflineRejectedWithout.
  ///
  /// In vi, this message translates to:
  /// **'Không áp dụng được. Nội dung bạn nhập vẫn được giữ để xem hoặc sao chép.'**
  String get calOfflineRejectedWithout;

  /// No description provided for @timeSheetMinutes.
  ///
  /// In vi, this message translates to:
  /// **'{m} phút'**
  String timeSheetMinutes(int m);

  /// No description provided for @timeSheetHours.
  ///
  /// In vi, this message translates to:
  /// **'{h} giờ'**
  String timeSheetHours(int h);

  /// No description provided for @timeSheetHoursMinutes.
  ///
  /// In vi, this message translates to:
  /// **'{h} giờ {m} phút'**
  String timeSheetHoursMinutes(int h, int m);

  /// No description provided for @timeSheetSummary.
  ///
  /// In vi, this message translates to:
  /// **'Từ {from} đến {to} · {duration}'**
  String timeSheetSummary(String from, String to, String duration);

  /// No description provided for @calDayNotLoaded.
  ///
  /// In vi, this message translates to:
  /// **'Ngày này chưa được tải về máy. Cần mạng để xem.'**
  String get calDayNotLoaded;

  /// No description provided for @calDayEmptyHint.
  ///
  /// In vi, this message translates to:
  /// **'Ngày này còn trống — chạm một khung giờ hoặc nút + để tạo sự kiện.'**
  String get calDayEmptyHint;

  /// No description provided for @calMonthHint.
  ///
  /// In vi, this message translates to:
  /// **'Vuốt ngang để đổi tháng · chạm ngày để xem trước'**
  String get calMonthHint;

  /// No description provided for @calWeekNumber.
  ///
  /// In vi, this message translates to:
  /// **'Tuần {n}'**
  String calWeekNumber(int n);

  /// No description provided for @calRangeNotLoaded.
  ///
  /// In vi, this message translates to:
  /// **'Khoảng thời gian này chưa được tải về máy. Cần mạng để xem.'**
  String get calRangeNotLoaded;

  /// No description provided for @calNoEventsLabel.
  ///
  /// In vi, this message translates to:
  /// **'không có sự kiện'**
  String get calNoEventsLabel;

  /// No description provided for @calEventsCount.
  ///
  /// In vi, this message translates to:
  /// **'{n} sự kiện'**
  String calEventsCount(int n);

  /// No description provided for @calEventsAllDayCount.
  ///
  /// In vi, this message translates to:
  /// **'{n} cả ngày'**
  String calEventsAllDayCount(int n);

  /// No description provided for @calNoEvents.
  ///
  /// In vi, this message translates to:
  /// **'Không có sự kiện'**
  String get calNoEvents;

  /// No description provided for @calOpenDay.
  ///
  /// In vi, this message translates to:
  /// **'Mở ngày'**
  String get calOpenDay;

  /// No description provided for @calAddEvent.
  ///
  /// In vi, this message translates to:
  /// **'Thêm sự kiện'**
  String get calAddEvent;

  /// No description provided for @calNoDataDay.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu ngày này trên máy.'**
  String get calNoDataDay;

  /// No description provided for @calEmptyAdd.
  ///
  /// In vi, this message translates to:
  /// **'Lịch còn trống — chạm “Thêm” để tạo sự kiện đầu tiên.'**
  String get calEmptyAdd;

  /// No description provided for @calDayEmptyShort.
  ///
  /// In vi, this message translates to:
  /// **'Ngày này chưa có sự kiện.'**
  String get calDayEmptyShort;

  /// No description provided for @calWeekNotLoaded.
  ///
  /// In vi, this message translates to:
  /// **'Tuần này chưa được tải về máy. Cần mạng để xem.'**
  String get calWeekNotLoaded;

  /// No description provided for @calWeekEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Tuần này chưa có sự kiện — chạm nút + để tạo.'**
  String get calWeekEmpty;

  /// No description provided for @calWeekDragHint.
  ///
  /// In vi, this message translates to:
  /// **'Kéo trên lưới để tạo sự kiện. Giữ rồi kéo một sự kiện để dời giờ.'**
  String get calWeekDragHint;

  /// No description provided for @calWeekDragHintClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng gợi ý'**
  String get calWeekDragHintClose;

  /// No description provided for @calViewOnlyBadge.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ xem'**
  String get calViewOnlyBadge;

  /// No description provided for @calSearch.
  ///
  /// In vi, this message translates to:
  /// **'Tìm sự kiện'**
  String get calSearch;

  /// No description provided for @calOfflineViewable.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — xem được sự kiện đã tải'**
  String get calOfflineViewable;

  /// No description provided for @calDetails.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết'**
  String get calDetails;

  /// No description provided for @calPrevMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng trước'**
  String get calPrevMonth;

  /// No description provided for @calNextMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng sau'**
  String get calNextMonth;

  /// No description provided for @calViewDay.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get calViewDay;

  /// No description provided for @calViewWeek.
  ///
  /// In vi, this message translates to:
  /// **'Tuần'**
  String get calViewWeek;

  /// No description provided for @calViewMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng'**
  String get calViewMonth;

  /// No description provided for @calViewList.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách'**
  String get calViewList;

  /// No description provided for @calGoogle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch Google'**
  String get calGoogle;

  /// No description provided for @calOfflineView.
  ///
  /// In vi, this message translates to:
  /// **'Xem khi ngoại tuyến'**
  String get calOfflineView;

  /// No description provided for @calConflictUpdated.
  ///
  /// In vi, this message translates to:
  /// **'{message}. Đã cập nhật theo bản mới.'**
  String calConflictUpdated(String message);

  /// No description provided for @calDuplicate.
  ///
  /// In vi, this message translates to:
  /// **'Nhân bản'**
  String get calDuplicate;

  /// No description provided for @planBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get planBack;

  /// No description provided for @planFree.
  ///
  /// In vi, this message translates to:
  /// **'Miễn phí'**
  String get planFree;

  /// No description provided for @planTeam.
  ///
  /// In vi, this message translates to:
  /// **'Team'**
  String get planTeam;

  /// No description provided for @planG1.
  ///
  /// In vi, this message translates to:
  /// **'Chưa bán gói nào. Giới hạn hiển thị chỉ để minh họa.'**
  String get planG1;

  /// No description provided for @planCurrentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gói'**
  String get planCurrentTitle;

  /// No description provided for @planCurrentPlan.
  ///
  /// In vi, this message translates to:
  /// **'Gói hiện tại'**
  String get planCurrentPlan;

  /// No description provided for @planPlanLimits.
  ///
  /// In vi, this message translates to:
  /// **'Giới hạn gói'**
  String get planPlanLimits;

  /// No description provided for @planOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — đang hiện thông tin gói đã tải lần gần nhất, có thể chưa mới'**
  String get planOffline;

  /// No description provided for @planOverBanner.
  ///
  /// In vi, this message translates to:
  /// **'Team đang vượt giới hạn của gói Miễn phí (do hạ gói). Dữ liệu vẫn nguyên và đọc được; chỉ việc thêm mới bị chặn.'**
  String get planOverBanner;

  /// No description provided for @planNoUsage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ xem được tên gói của team. Mức đang dùng chỉ Chủ sở hữu và Quản trị viên thấy. Cần biết thêm thì hỏi họ.'**
  String get planNoUsage;

  /// No description provided for @planOwnerOnly.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ Chủ sở hữu mới mua hoặc quản lý gói. Bạn xem được giới hạn và mức dùng.'**
  String get planOwnerOnly;

  /// No description provided for @planUpgrade.
  ///
  /// In vi, this message translates to:
  /// **'Nâng cấp'**
  String get planUpgrade;

  /// No description provided for @planErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được thông tin gói'**
  String get planErrorTitle;

  /// No description provided for @planErrorText.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu trong app vẫn an toàn. Thử lại khi có mạng.'**
  String get planErrorText;

  /// No description provided for @planRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get planRetry;

  /// No description provided for @planUnavailableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gói chưa khả dụng'**
  String get planUnavailableTitle;

  /// No description provided for @planUnavailableText.
  ///
  /// In vi, this message translates to:
  /// **'Gói và thanh toán chưa khả dụng ở bản này. Dữ liệu của bạn không bị giới hạn.'**
  String get planUnavailableText;

  /// No description provided for @planTryInvite.
  ///
  /// In vi, this message translates to:
  /// **'Mời thêm một thành viên'**
  String get planTryInvite;

  /// No description provided for @planTryInviteHint.
  ///
  /// In vi, this message translates to:
  /// **'Thanh giới hạn đầy dần; chạm giới hạn thì app chặn và giải thích.'**
  String get planTryInviteHint;

  /// No description provided for @planRoomLeft.
  ///
  /// In vi, this message translates to:
  /// **'Còn chỗ để mời thêm'**
  String get planRoomLeft;

  /// No description provided for @planMeterOk.
  ///
  /// In vi, this message translates to:
  /// **'Còn thoải mái'**
  String get planMeterOk;

  /// No description provided for @planMeterNear.
  ///
  /// In vi, this message translates to:
  /// **'Sắp đạt giới hạn'**
  String get planMeterNear;

  /// No description provided for @planMeterFull.
  ///
  /// In vi, this message translates to:
  /// **'Đã đạt giới hạn — chặn thêm mới'**
  String get planMeterFull;

  /// No description provided for @planMembers.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên'**
  String get planMembers;

  /// No description provided for @planWorkspaces.
  ///
  /// In vi, this message translates to:
  /// **'Không gian làm việc'**
  String get planWorkspaces;

  /// No description provided for @planStorage.
  ///
  /// In vi, this message translates to:
  /// **'Dung lượng'**
  String get planStorage;

  /// No description provided for @planHistory.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử phiên bản'**
  String get planHistory;

  /// No description provided for @planUpgradeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nâng cấp gói'**
  String get planUpgradeTitle;

  /// No description provided for @planUpgradeOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — cần có mạng để nâng cấp'**
  String get planUpgradeOffline;

  /// No description provided for @planUpgradeOwnerOnly.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ Chủ sở hữu mới nâng cấp được. Hãy nhờ Chủ sở hữu nâng cấp gói giúp team.'**
  String get planUpgradeOwnerOnly;

  /// No description provided for @planBackToSettings.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại Cài đặt'**
  String get planBackToSettings;

  /// No description provided for @planUpgradeUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Bản này chưa bán gói nào và chưa có thanh toán.'**
  String get planUpgradeUnavailable;

  /// No description provided for @planUpgradeIntro.
  ///
  /// In vi, this message translates to:
  /// **'Một gói trả phí cho cả team. Giới hạn cao hơn; dữ liệu đã có không bao giờ bị khóa.'**
  String get planUpgradeIntro;

  /// No description provided for @planCompare.
  ///
  /// In vi, this message translates to:
  /// **'Bảng so sánh'**
  String get planCompare;

  /// No description provided for @planAlwaysFree.
  ///
  /// In vi, this message translates to:
  /// **'Đọc, xuất và khôi phục luôn miễn phí'**
  String get planAlwaysFree;

  /// No description provided for @planRecommended.
  ///
  /// In vi, this message translates to:
  /// **'Khuyên dùng'**
  String get planRecommended;

  /// No description provided for @planChooseTeam.
  ///
  /// In vi, this message translates to:
  /// **'Chọn gói Team'**
  String get planChooseTeam;

  /// No description provided for @planSwitched.
  ///
  /// In vi, this message translates to:
  /// **'Đã chuyển sang gói Team'**
  String get planSwitched;

  /// No description provided for @planPriceTbd.
  ///
  /// In vi, this message translates to:
  /// **'Giá chưa công bố'**
  String get planPriceTbd;

  /// No description provided for @planLimitOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — nội dung bạn tạo vẫn được giữ trên máy và đồng bộ khi có mạng'**
  String get planLimitOffline;

  /// No description provided for @planYourData.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu của bạn'**
  String get planYourData;

  /// No description provided for @planNoLoss.
  ///
  /// In vi, this message translates to:
  /// **'Không mất gì cả.'**
  String get planNoLoss;

  /// No description provided for @planStillThere.
  ///
  /// In vi, this message translates to:
  /// **'Mọi ghi chú, sự kiện, bình luận vẫn nguyên.'**
  String get planStillThere;

  /// No description provided for @planStillWorks.
  ///
  /// In vi, this message translates to:
  /// **'Vẫn đọc, sửa, bình luận và xuất dữ liệu như bình thường.'**
  String get planStillWorks;

  /// No description provided for @planYouCan.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể'**
  String get planYouCan;

  /// No description provided for @planUpgradeTeam.
  ///
  /// In vi, this message translates to:
  /// **'Nâng cấp gói Team'**
  String get planUpgradeTeam;

  /// No description provided for @planCleanup.
  ///
  /// In vi, this message translates to:
  /// **'Dọn bớt để có chỗ'**
  String get planCleanup;

  /// No description provided for @planAskOwner.
  ///
  /// In vi, this message translates to:
  /// **'Hãy nhờ Chủ sở hữu hoặc Quản trị viên'**
  String get planAskOwner;

  /// No description provided for @planCopyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép lời nhắn'**
  String get planCopyMessage;

  /// No description provided for @planCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép lời nhắn'**
  String get planCopied;

  /// No description provided for @planOwnerMessage.
  ///
  /// In vi, this message translates to:
  /// **'Team mình đã chạm giới hạn gói. Nhờ Chủ sở hữu nâng cấp gói giúp mình nhé.'**
  String get planOwnerMessage;

  /// No description provided for @planLimitOwnerOnly.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ Chủ sở hữu mới nâng cấp được. Bạn có thể dọn bớt hoặc nhờ Chủ sở hữu.'**
  String get planLimitOwnerOnly;

  /// No description provided for @notifTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get notifTitle;

  /// No description provided for @notifBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get notifBack;

  /// No description provided for @notifMarkAll.
  ///
  /// In vi, this message translates to:
  /// **'Đánh dấu tất cả đã đọc'**
  String get notifMarkAll;

  /// No description provided for @notifOffline.
  ///
  /// In vi, this message translates to:
  /// **'Đang xem thông báo đã tải. Thông báo mới sẽ đến khi có mạng.'**
  String get notifOffline;

  /// No description provided for @notifPushOff.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo đẩy đang tắt trên máy — bạn vẫn thấy chúng ở đây.'**
  String get notifPushOff;

  /// No description provided for @notifHowToEnable.
  ///
  /// In vi, this message translates to:
  /// **'Cách bật'**
  String get notifHowToEnable;

  /// No description provided for @notifErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được thông báo'**
  String get notifErrorTitle;

  /// No description provided for @notifErrorText.
  ///
  /// In vi, this message translates to:
  /// **'Các thông báo đã tải vẫn xem được. Thử lại khi có mạng.'**
  String get notifErrorText;

  /// No description provided for @notifUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Hộp thông báo chưa khả dụng ở bản này.'**
  String get notifUnavailable;

  /// No description provided for @notifRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get notifRetry;

  /// No description provided for @notifEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông báo nào'**
  String get notifEmptyTitle;

  /// No description provided for @notifEmptyText.
  ///
  /// In vi, this message translates to:
  /// **'Lời mời họp, đổi giờ, @nhắc đến và công việc được giao sẽ hiện ở đây.'**
  String get notifEmptyText;

  /// No description provided for @notifHint.
  ///
  /// In vi, this message translates to:
  /// **'Vuốt sang phải để đánh dấu đã đọc, hoặc chạm chấm xanh.'**
  String get notifHint;

  /// No description provided for @notifFilterAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get notifFilterAll;

  /// No description provided for @notifFilterUnread.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đọc · {n}'**
  String notifFilterUnread(int n);

  /// No description provided for @notifCaughtUpTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã đọc hết'**
  String get notifCaughtUpTitle;

  /// No description provided for @notifCaughtUpText.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo mới sẽ hiện ở đây.'**
  String get notifCaughtUpText;

  /// No description provided for @notifUnderstood.
  ///
  /// In vi, this message translates to:
  /// **'Đã hiểu'**
  String get notifUnderstood;

  /// No description provided for @notifLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải thông báo'**
  String get notifLoading;

  /// No description provided for @notifToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get notifToday;

  /// No description provided for @notifYesterday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm qua'**
  String get notifYesterday;

  /// No description provided for @notifEarlier.
  ///
  /// In vi, this message translates to:
  /// **'Trước đó'**
  String get notifEarlier;

  /// No description provided for @notifNew.
  ///
  /// In vi, this message translates to:
  /// **'Mới'**
  String get notifNew;

  /// No description provided for @notifNoAccess.
  ///
  /// In vi, this message translates to:
  /// **'Không có quyền'**
  String get notifNoAccess;

  /// No description provided for @shareShare.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ'**
  String get shareShare;

  /// No description provided for @shareSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ ghi chú'**
  String get shareSheetTitle;

  /// No description provided for @shareWhoCanOpen.
  ///
  /// In vi, this message translates to:
  /// **'Ai có thể mở'**
  String get shareWhoCanOpen;

  /// No description provided for @shareLink.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết'**
  String get shareLink;

  /// No description provided for @sharePublicOn.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết công khai đang bật'**
  String get sharePublicOn;

  /// No description provided for @sharePublicOnText.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ xem, không bình luận, không cần tài khoản. Tắt là ngừng dùng ngay.'**
  String get sharePublicOnText;

  /// No description provided for @sharePublicOption.
  ///
  /// In vi, this message translates to:
  /// **'Bất kỳ ai có liên kết'**
  String get sharePublicOption;

  /// No description provided for @sharePublicOptionText.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ xem, không cần tài khoản'**
  String get sharePublicOptionText;

  /// No description provided for @shareAdminOnly.
  ///
  /// In vi, this message translates to:
  /// **'Quản trị viên trở lên'**
  String get shareAdminOnly;

  /// No description provided for @shareWarnTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ai có liên kết đều xem được'**
  String get shareWarnTitle;

  /// No description provided for @shareWarnText.
  ///
  /// In vi, this message translates to:
  /// **'Kể cả người ngoài team và người không có tài khoản. Bạn tắt được bất cứ lúc nào, liên kết ngừng dùng ngay.'**
  String get shareWarnText;

  /// No description provided for @shareWarnYes.
  ///
  /// In vi, this message translates to:
  /// **'Bật liên kết công khai'**
  String get shareWarnYes;

  /// No description provided for @shareCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get shareCancel;

  /// No description provided for @shareNoExtra.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết không cấp thêm quyền'**
  String get shareNoExtra;

  /// No description provided for @shareCapView.
  ///
  /// In vi, this message translates to:
  /// **'Xem'**
  String get shareCapView;

  /// No description provided for @shareCapComment.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận'**
  String get shareCapComment;

  /// No description provided for @shareCapEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa'**
  String get shareCapEdit;

  /// No description provided for @shareRoleViewer.
  ///
  /// In vi, this message translates to:
  /// **'Người xem'**
  String get shareRoleViewer;

  /// No description provided for @shareRoleCommenter.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận'**
  String get shareRoleCommenter;

  /// No description provided for @shareRoleEditor.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa'**
  String get shareRoleEditor;

  /// No description provided for @shareAnatomy.
  ///
  /// In vi, this message translates to:
  /// **'Tên miền của app + mã ngẫu nhiên. Liên kết không chứa tiêu đề hay nội dung ghi chú.'**
  String get shareAnatomy;

  /// No description provided for @shareCopy.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép liên kết'**
  String get shareCopy;

  /// No description provided for @shareCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép'**
  String get shareCopied;

  /// No description provided for @shareCopiedToast.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép liên kết'**
  String get shareCopiedToast;

  /// No description provided for @shareSend.
  ///
  /// In vi, this message translates to:
  /// **'Gửi…'**
  String get shareSend;

  /// No description provided for @shareNoLinkYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có liên kết — cần mạng để tạo'**
  String get shareNoLinkYet;

  /// No description provided for @shareUnavailableText.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ bằng liên kết chưa khả dụng ở bản này.'**
  String get shareUnavailableText;

  /// No description provided for @shareOfflineNoLink.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — cần mạng để tạo liên kết cho ghi chú này.'**
  String get shareOfflineNoLink;

  /// No description provided for @shareOfflineHasLink.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — liên kết đã tạo sẵn vẫn chia sẻ được.'**
  String get shareOfflineHasLink;

  /// No description provided for @shareNeedNetPublic.
  ///
  /// In vi, this message translates to:
  /// **'Cần mạng để bật liên kết công khai'**
  String get shareNeedNetPublic;

  /// No description provided for @shareTrashTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú đang trong thùng rác'**
  String get shareTrashTitle;

  /// No description provided for @shareTrashText.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục ghi chú trước khi chia sẻ.'**
  String get shareTrashText;

  /// No description provided for @shareNoAccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền xem ghi chú này'**
  String get shareNoAccessTitle;

  /// No description provided for @shareNoAccessText.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ người xem được ghi chú mới chia sẻ được liên kết.'**
  String get shareNoAccessText;

  /// No description provided for @shareClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get shareClose;

  /// No description provided for @shareRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get shareRetry;

  /// No description provided for @shareLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải trạng thái chia sẻ'**
  String get shareLoading;

  /// No description provided for @shareMembersText.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi người mở với đúng vai trò của mình'**
  String get shareMembersText;

  /// No description provided for @linkShareCopy.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép'**
  String get linkShareCopy;

  /// No description provided for @linkShareCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép liên kết'**
  String get linkShareCopied;

  /// No description provided for @linkShareSend.
  ///
  /// In vi, this message translates to:
  /// **'Gửi…'**
  String get linkShareSend;

  /// No description provided for @linkShareSendLink.
  ///
  /// In vi, this message translates to:
  /// **'Gửi liên kết…'**
  String get linkShareSendLink;

  /// No description provided for @linkShareRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get linkShareRetry;

  /// No description provided for @linkShareBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get linkShareBack;

  /// No description provided for @linkShareUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ bằng liên kết chưa khả dụng ở bản này'**
  String get linkShareUnavailable;

  /// No description provided for @linkShareNeedNet.
  ///
  /// In vi, this message translates to:
  /// **'Cần mạng để tạo liên kết'**
  String get linkShareNeedNet;

  /// No description provided for @linkShareFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tạo được liên kết. Kiểm tra mạng rồi thử lại.'**
  String get linkShareFailed;

  /// No description provided for @linkShareLink.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết'**
  String get linkShareLink;

  /// No description provided for @linkSharePreviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước trong chat'**
  String get linkSharePreviewTitle;

  /// No description provided for @linkSharePreviewShow.
  ///
  /// In vi, this message translates to:
  /// **'Xem thẻ'**
  String get linkSharePreviewShow;

  /// No description provided for @linkSharePreviewNote.
  ///
  /// In vi, this message translates to:
  /// **'Trong chat chỉ hiện thẻ chung, không lộ giờ hay địa điểm.'**
  String get linkSharePreviewNote;

  /// No description provided for @linkSharePreviewWhatShows.
  ///
  /// In vi, this message translates to:
  /// **'Cái gì hiện, cái gì không'**
  String get linkSharePreviewWhatShows;

  /// No description provided for @linkSharePreviewExplain.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm chat có thể có người ngoài team. Thẻ chỉ mang thông tin chung — như nhau cho ghi chú, sự kiện và lời mời.'**
  String get linkSharePreviewExplain;

  /// No description provided for @linkShareShows.
  ///
  /// In vi, this message translates to:
  /// **'Hiện: tên app và tên miền'**
  String get linkShareShows;

  /// No description provided for @linkShareHides.
  ///
  /// In vi, this message translates to:
  /// **'Không hiện: tiêu đề, giờ, địa điểm, tên không gian, nội dung'**
  String get linkShareHides;

  /// No description provided for @linkShareZalo.
  ///
  /// In vi, this message translates to:
  /// **'Zalo'**
  String get linkShareZalo;

  /// No description provided for @linkShareLine.
  ///
  /// In vi, this message translates to:
  /// **'LINE'**
  String get linkShareLine;

  /// No description provided for @linkShareEventTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ sự kiện'**
  String get linkShareEventTitle;

  /// No description provided for @linkShareEventOpensThis.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết mở đúng lần họp này'**
  String get linkShareEventOpensThis;

  /// No description provided for @linkShareEventSeries.
  ///
  /// In vi, this message translates to:
  /// **'Chuỗi lặp hằng tuần — người nhận thấy đúng ngày được chia sẻ, không phải cả chuỗi.'**
  String get linkShareEventSeries;

  /// No description provided for @linkShareRecipientSees.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận sẽ thấy'**
  String get linkShareRecipientSees;

  /// No description provided for @linkShareOwnTimezone.
  ///
  /// In vi, this message translates to:
  /// **'Giờ theo múi giờ của từng người'**
  String get linkShareOwnTimezone;

  /// No description provided for @linkShareNeedLogin.
  ///
  /// In vi, this message translates to:
  /// **'Cần đăng nhập và là thành viên. Từ sự kiện, họ vào được ghi chú sự kiện theo quyền của mình.'**
  String get linkShareNeedLogin;

  /// No description provided for @linkShareInviteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi liên kết mời'**
  String get linkShareInviteTitle;

  /// No description provided for @linkShareOnlyAdmin.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ Chủ sở hữu và Quản trị viên mới gửi được liên kết mời'**
  String get linkShareOnlyAdmin;

  /// No description provided for @linkShareOnlyAdminHint.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể nhờ họ mời đồng đội, hoặc xem ai đang ở trong không gian.'**
  String get linkShareOnlyAdminHint;

  /// No description provided for @linkShareViewMembers.
  ///
  /// In vi, this message translates to:
  /// **'Xem thành viên'**
  String get linkShareViewMembers;

  /// No description provided for @linkShareInviteHeadline.
  ///
  /// In vi, this message translates to:
  /// **'Mời đồng đội vào bằng một liên kết'**
  String get linkShareInviteHeadline;

  /// No description provided for @linkShareRoleLabel.
  ///
  /// In vi, this message translates to:
  /// **'Vai trò khi vào'**
  String get linkShareRoleLabel;

  /// No description provided for @linkShareRoleNoAdmin.
  ///
  /// In vi, this message translates to:
  /// **'Quản trị viên chỉ cấp qua lời mời email hoặc đổi vai trò — không qua liên kết, vì liên kết có thể bị chuyển tiếp.'**
  String get linkShareRoleNoAdmin;

  /// No description provided for @linkShareRoleNoAdminCode.
  ///
  /// In vi, this message translates to:
  /// **'Quản trị viên được cấp bằng cách đổi vai trò sau khi người đó đã tham gia, không qua mã mời.'**
  String get linkShareRoleNoAdminCode;

  /// No description provided for @linkShareMessageNoNameCode.
  ///
  /// In vi, this message translates to:
  /// **'Lời nhắn không nêu tên không gian, để người nhận nhầm cũng không biết.'**
  String get linkShareMessageNoNameCode;

  /// No description provided for @linkShareTtlLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hạn dùng'**
  String get linkShareTtlLabel;

  /// No description provided for @linkShareTtlDay.
  ///
  /// In vi, this message translates to:
  /// **'24 giờ'**
  String get linkShareTtlDay;

  /// No description provided for @linkShareTtlWeek.
  ///
  /// In vi, this message translates to:
  /// **'7 ngày'**
  String get linkShareTtlWeek;

  /// No description provided for @linkShareTtlMonth.
  ///
  /// In vi, this message translates to:
  /// **'30 ngày'**
  String get linkShareTtlMonth;

  /// No description provided for @linkShareMessageLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lời nhắn gửi kèm'**
  String get linkShareMessageLabel;

  /// No description provided for @linkShareMessageHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Vào nhóm mình nhé'**
  String get linkShareMessageHint;

  /// No description provided for @linkShareMessageNoName.
  ///
  /// In vi, this message translates to:
  /// **'Lời nhắn không nêu tên không gian — thẻ xem trước trong chat cũng không lộ.'**
  String get linkShareMessageNoName;

  /// No description provided for @linkShareMessageLeaks.
  ///
  /// In vi, this message translates to:
  /// **'Lời nhắn đang nêu tên không gian. Hãy bỏ tên đi.'**
  String get linkShareMessageLeaks;

  /// No description provided for @linkShareForwardedHint.
  ///
  /// In vi, this message translates to:
  /// **'Nếu liên kết bị chuyển tiếp, hạn dùng và thu hồi giúp bạn kiểm soát.'**
  String get linkShareForwardedHint;

  /// No description provided for @linkShareManage.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý và thu hồi liên kết'**
  String get linkShareManage;

  /// No description provided for @linkShareNoLinks.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có liên kết nào'**
  String get linkShareNoLinks;

  /// No description provided for @linkShareRevoke.
  ///
  /// In vi, this message translates to:
  /// **'Thu hồi'**
  String get linkShareRevoke;

  /// No description provided for @linkShareRevoked.
  ///
  /// In vi, this message translates to:
  /// **'Đã thu hồi'**
  String get linkShareRevoked;

  /// No description provided for @linkShareWhatNonUsersSee.
  ///
  /// In vi, this message translates to:
  /// **'Người chưa cài app sẽ thấy gì?'**
  String get linkShareWhatNonUsersSee;

  /// No description provided for @linkShareCreateLink.
  ///
  /// In vi, this message translates to:
  /// **'Tạo liên kết'**
  String get linkShareCreateLink;

  /// No description provided for @linkShareShownOnce.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết chỉ hiện một lần. Hãy sao chép hoặc gửi ngay.'**
  String get linkShareShownOnce;

  /// No description provided for @inviteCodeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi mã mời'**
  String get inviteCodeTitle;

  /// No description provided for @inviteCodeManage.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý và thu hồi mã'**
  String get inviteCodeManage;

  /// No description provided for @linkShareForbidden.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền thực hiện thao tác này'**
  String get linkShareForbidden;

  /// No description provided for @linkShareOpenTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mở liên kết'**
  String get linkShareOpenTitle;

  /// No description provided for @linkShareOpenEvent.
  ///
  /// In vi, this message translates to:
  /// **'Mở sự kiện'**
  String get linkShareOpenEvent;

  /// No description provided for @linkShareViewInvite.
  ///
  /// In vi, this message translates to:
  /// **'Xem lời mời'**
  String get linkShareViewInvite;

  /// No description provided for @linkShareExpiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết đã hết hạn'**
  String get linkShareExpiredTitle;

  /// No description provided for @linkShareExpiredText.
  ///
  /// In vi, this message translates to:
  /// **'Nhờ người gửi cho bạn một liên kết mới.'**
  String get linkShareExpiredText;

  /// No description provided for @linkShareRevokedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết đã bị thu hồi'**
  String get linkShareRevokedTitle;

  /// No description provided for @linkShareRevokedText.
  ///
  /// In vi, this message translates to:
  /// **'Người gửi đã thu hồi liên kết này. Nhờ họ gửi liên kết mới.'**
  String get linkShareRevokedText;

  /// No description provided for @linkShareExhaustedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết đã hết lượt dùng'**
  String get linkShareExhaustedTitle;

  /// No description provided for @linkShareExhaustedText.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết này chỉ dùng được một số lần nhất định. Nhờ người gửi tạo liên kết mới.'**
  String get linkShareExhaustedText;

  /// No description provided for @linkShareNotFoundTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy liên kết'**
  String get linkShareNotFoundTitle;

  /// No description provided for @linkShareNotFoundText.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết có thể đã bị gõ sai. Kiểm tra lại với người gửi.'**
  String get linkShareNotFoundText;

  /// No description provided for @linkShareValidTitleEvent.
  ///
  /// In vi, this message translates to:
  /// **'Bạn được chia sẻ một sự kiện'**
  String get linkShareValidTitleEvent;

  /// No description provided for @linkShareValidTitleInvite.
  ///
  /// In vi, this message translates to:
  /// **'Bạn được mời vào một không gian'**
  String get linkShareValidTitleInvite;

  /// No description provided for @linkShareValidText.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập bằng tài khoản của bạn để xem. Nội dung chỉ hiện khi bạn là thành viên.'**
  String get linkShareValidText;

  /// No description provided for @linkShareLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở liên kết'**
  String get linkShareLoading;

  /// No description provided for @planLimitTitleMembers.
  ///
  /// In vi, this message translates to:
  /// **'Đã đạt giới hạn thành viên'**
  String get planLimitTitleMembers;

  /// No description provided for @planLimitTitleWorkspaces.
  ///
  /// In vi, this message translates to:
  /// **'Đã đạt giới hạn không gian'**
  String get planLimitTitleWorkspaces;

  /// No description provided for @planLimitTitleStorage.
  ///
  /// In vi, this message translates to:
  /// **'Đã đạt giới hạn dung lượng'**
  String get planLimitTitleStorage;

  /// No description provided for @planOverflow.
  ///
  /// In vi, this message translates to:
  /// **'{n} mục bạn tạo khi ngoại tuyến vượt giới hạn lúc đồng bộ. Chúng không mất: app giữ lại cho bạn. Dọn bớt hoặc nâng cấp rồi đồng bộ lại.'**
  String planOverflow(int n);

  /// No description provided for @planHistoryYears.
  ///
  /// In vi, this message translates to:
  /// **'giữ {n} năm gần nhất'**
  String planHistoryYears(int n);

  /// No description provided for @planHistoryDays.
  ///
  /// In vi, this message translates to:
  /// **'giữ {n} ngày gần nhất'**
  String planHistoryDays(int n);

  /// No description provided for @shareMembers.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên của {ws}'**
  String shareMembers(String ws);

  /// No description provided for @shareRoleHelp.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi người mở với đúng vai trò của mình trong {ws}. Thử xem từng vai trò thấy gì:'**
  String shareRoleHelp(String ws);

  /// No description provided for @planInviteMore.
  ///
  /// In vi, this message translates to:
  /// **'Mời thêm'**
  String get planInviteMore;

  /// No description provided for @planLimitPageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chạm giới hạn gói'**
  String get planLimitPageTitle;

  /// No description provided for @inboxLockedNoteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú này đang khóa'**
  String get inboxLockedNoteTitle;

  /// No description provided for @inboxLockedNoteBody.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung được ẩn khỏi thông báo để bảo vệ ghi chú. Mở khóa ghi chú để xem.'**
  String get inboxLockedNoteBody;

  /// No description provided for @inboxNoAccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không còn quyền xem mục này'**
  String get inboxNoAccessTitle;

  /// No description provided for @inboxNoAccessBody.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung đã được ẩn để bảo vệ không gian làm việc. Liên hệ quản trị viên nếu bạn cần xem lại.'**
  String get inboxNoAccessBody;

  /// No description provided for @reminderLockedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc việc trong ghi chú đã khóa'**
  String get reminderLockedTitle;

  /// No description provided for @reminderLeadStart.
  ///
  /// In vi, this message translates to:
  /// **'Khi bắt đầu'**
  String get reminderLeadStart;

  /// No description provided for @reminderLeadMinutes.
  ///
  /// In vi, this message translates to:
  /// **'{n} phút'**
  String reminderLeadMinutes(int n);

  /// No description provided for @reminderLeadHours.
  ///
  /// In vi, this message translates to:
  /// **'{n} giờ'**
  String reminderLeadHours(int n);

  /// No description provided for @reminderLeadDays.
  ///
  /// In vi, this message translates to:
  /// **'{n} ngày'**
  String reminderLeadDays(int n);

  /// No description provided for @reminderLeadWeeks.
  ///
  /// In vi, this message translates to:
  /// **'{n} tuần'**
  String reminderLeadWeeks(int n);

  /// No description provided for @roleNameOwner.
  ///
  /// In vi, this message translates to:
  /// **'Chủ sở hữu'**
  String get roleNameOwner;

  /// No description provided for @roleNameAdmin.
  ///
  /// In vi, this message translates to:
  /// **'Quản trị viên'**
  String get roleNameAdmin;

  /// No description provided for @roleNameEditor.
  ///
  /// In vi, this message translates to:
  /// **'Người chỉnh sửa'**
  String get roleNameEditor;

  /// No description provided for @roleNameCommenter.
  ///
  /// In vi, this message translates to:
  /// **'Người bình luận'**
  String get roleNameCommenter;

  /// No description provided for @roleNameViewer.
  ///
  /// In vi, this message translates to:
  /// **'Người xem'**
  String get roleNameViewer;

  /// No description provided for @settingsOfflineBanner.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — cài đặt trên máy vẫn dùng được, mục cần mạng sẽ báo rõ'**
  String get settingsOfflineBanner;

  /// No description provided for @settingsClearSearch.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tìm kiếm'**
  String get settingsClearSearch;

  /// No description provided for @settingsSignedOutTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa đăng nhập'**
  String get settingsSignedOutTitle;

  /// No description provided for @settingsSignedOutText.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ có Ngôn ngữ, Giao diện, Chính sách và Hỗ trợ. Đăng nhập để dùng đủ cài đặt.'**
  String get settingsSignedOutText;

  /// No description provided for @settingsSignIn.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get settingsSignIn;

  /// No description provided for @settingsQuick.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt nhanh'**
  String get settingsQuick;

  /// No description provided for @settingsQuickLargeText.
  ///
  /// In vi, this message translates to:
  /// **'Chữ lớn'**
  String get settingsQuickLargeText;

  /// No description provided for @settingsQuickDark.
  ///
  /// In vi, this message translates to:
  /// **'Tối'**
  String get settingsQuickDark;

  /// No description provided for @settingsQuickPlan.
  ///
  /// In vi, this message translates to:
  /// **'Gói'**
  String get settingsQuickPlan;

  /// No description provided for @settingsQuickExport.
  ///
  /// In vi, this message translates to:
  /// **'Xuất dữ liệu'**
  String get settingsQuickExport;

  /// No description provided for @settingsAllSettings.
  ///
  /// In vi, this message translates to:
  /// **'Mọi cài đặt'**
  String get settingsAllSettings;

  /// No description provided for @settingsSyncTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ'**
  String get settingsSyncTitle;

  /// No description provided for @settingsSyncOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến'**
  String get settingsSyncOffline;

  /// No description provided for @settingsSyncOfflinePending.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến · {n} chờ'**
  String settingsSyncOfflinePending(int n);

  /// No description provided for @settingsProfileWorkspace.
  ///
  /// In vi, this message translates to:
  /// **'Không gian làm việc'**
  String get settingsProfileWorkspace;

  /// No description provided for @settingsProfilePlan.
  ///
  /// In vi, this message translates to:
  /// **'Gói'**
  String get settingsProfilePlan;

  /// No description provided for @settingsProfileSwitch.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển không gian'**
  String get settingsProfileSwitch;

  /// No description provided for @settingsYourAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản của bạn'**
  String get settingsYourAccount;

  /// No description provided for @settingsSignOut.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất'**
  String get settingsSignOut;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tài khoản'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsNoResultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không thấy cài đặt phù hợp'**
  String get settingsNoResultTitle;

  /// No description provided for @settingsNoResultText.
  ///
  /// In vi, this message translates to:
  /// **'Thử từ khác, ví dụ “ngôn ngữ”, “gói”, “tối”.'**
  String get settingsNoResultText;

  /// No description provided for @settingsOpenHelp.
  ///
  /// In vi, this message translates to:
  /// **'Mở Trợ giúp'**
  String get settingsOpenHelp;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In vi, this message translates to:
  /// **'Theo hệ thống'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In vi, this message translates to:
  /// **'Sáng'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In vi, this message translates to:
  /// **'Tối'**
  String get settingsThemeDark;

  /// No description provided for @settingsVersion.
  ///
  /// In vi, this message translates to:
  /// **'1.0.0'**
  String get settingsVersion;

  /// No description provided for @settingsA11yHead.
  ///
  /// In vi, this message translates to:
  /// **'Trợ năng'**
  String get settingsA11yHead;

  /// No description provided for @settingsA11yMotion.
  ///
  /// In vi, this message translates to:
  /// **'Giảm chuyển động'**
  String get settingsA11yMotion;

  /// No description provided for @settingsA11yMotionHint.
  ///
  /// In vi, this message translates to:
  /// **'Tắt hoạt ảnh chuyển màn hình và hiệu ứng. Cộng với cài đặt của máy.'**
  String get settingsA11yMotionHint;

  /// No description provided for @settingsA11yContrast.
  ///
  /// In vi, this message translates to:
  /// **'Tăng độ tương phản'**
  String get settingsA11yContrast;

  /// No description provided for @settingsA11yContrastHint.
  ///
  /// In vi, this message translates to:
  /// **'Chữ phụ và đường viền rõ hơn. Cộng với cài đặt của máy.'**
  String get settingsA11yContrastHint;

  /// No description provided for @settingsA11yBold.
  ///
  /// In vi, this message translates to:
  /// **'Chữ đậm'**
  String get settingsA11yBold;

  /// No description provided for @settingsA11yBoldHint.
  ///
  /// In vi, this message translates to:
  /// **'Làm đậm chữ cho dễ đọc. Cộng với cài đặt của máy.'**
  String get settingsA11yBoldHint;

  /// No description provided for @settingsTextTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cỡ chữ và trợ năng'**
  String get settingsTextTitle;

  /// No description provided for @settingsTextLead.
  ///
  /// In vi, this message translates to:
  /// **'Kéo để xem trước, nhả tay để áp dụng cho cả app. Cài đặt này nằm trên máy, dùng được cả khi ngoại tuyến.'**
  String get settingsTextLead;

  /// No description provided for @settingsTextLabel.
  ///
  /// In vi, this message translates to:
  /// **'Cỡ chữ'**
  String get settingsTextLabel;

  /// No description provided for @settingsTextUseSystem.
  ///
  /// In vi, this message translates to:
  /// **'Theo hệ thống'**
  String get settingsTextUseSystem;

  /// No description provided for @settingsTextDefault.
  ///
  /// In vi, this message translates to:
  /// **'Chuẩn'**
  String get settingsTextDefault;

  /// No description provided for @settingsTextMax.
  ///
  /// In vi, this message translates to:
  /// **'Tối đa 200%'**
  String get settingsTextMax;

  /// No description provided for @settingsTextSliderLabel.
  ///
  /// In vi, this message translates to:
  /// **'Cỡ chữ, phần trăm'**
  String get settingsTextSliderLabel;

  /// No description provided for @settingsTextPreviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước một ghi chú'**
  String get settingsTextPreviewTitle;

  /// No description provided for @settingsTextTierSmall.
  ///
  /// In vi, this message translates to:
  /// **'Nhỏ hơn chuẩn — chữ gọn hơn, hiện được nhiều nội dung hơn.'**
  String get settingsTextTierSmall;

  /// No description provided for @settingsTextTierNormal.
  ///
  /// In vi, this message translates to:
  /// **'Gần cỡ chuẩn của app.'**
  String get settingsTextTierNormal;

  /// No description provided for @settingsTextTierLarge.
  ///
  /// In vi, this message translates to:
  /// **'Lớn — dễ đọc hơn, một số dòng sẽ xuống dòng.'**
  String get settingsTextTierLarge;

  /// No description provided for @settingsTextTierHuge.
  ///
  /// In vi, this message translates to:
  /// **'Rất lớn — nhiều màn sẽ xuống dòng và cuộn dài hơn.'**
  String get settingsTextTierHuge;

  /// No description provided for @settingsTextOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — mọi cài đặt ở đây là cục bộ, vẫn dùng được'**
  String get settingsTextOffline;

  /// No description provided for @settingsTextPreviewNoteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Họp kế hoạch quý 4'**
  String get settingsTextPreviewNoteTitle;

  /// No description provided for @settingsTextPreviewBody.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu: ra bản beta trước 15/12. 田中さん：オフラインでも使えることが最重要。'**
  String get settingsTextPreviewBody;

  /// No description provided for @settingsTextPreviewTask.
  ///
  /// In vi, this message translates to:
  /// **'Chốt phạm vi bản beta cùng Linh'**
  String get settingsTextPreviewTask;

  /// No description provided for @settingsTextPreviewTagA.
  ///
  /// In vi, this message translates to:
  /// **'kế-hoạch'**
  String get settingsTextPreviewTagA;

  /// No description provided for @settingsTextPreviewTagB.
  ///
  /// In vi, this message translates to:
  /// **'設計'**
  String get settingsTextPreviewTagB;

  /// No description provided for @settingsTextPreviewSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu nháp'**
  String get settingsTextPreviewSave;

  /// No description provided for @settingsTextPreviewShare.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ'**
  String get settingsTextPreviewShare;

  /// No description provided for @settingsUsageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền riêng tư'**
  String get settingsUsageTitle;

  /// No description provided for @settingsUsageShare.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ dữ liệu sử dụng ẩn danh'**
  String get settingsUsageShare;

  /// No description provided for @settingsUsageShareOn.
  ///
  /// In vi, this message translates to:
  /// **'Đang bật: chỉ gửi màn hình bạn mở, nút bạn chạm, mẫu máy và mã ẩn danh.'**
  String get settingsUsageShareOn;

  /// No description provided for @settingsUsageShareOff.
  ///
  /// In vi, this message translates to:
  /// **'Đang tắt: app không gửi gì cả.'**
  String get settingsUsageShareOff;

  /// No description provided for @settingsUsageCrash.
  ///
  /// In vi, this message translates to:
  /// **'Báo lỗi khi app gặp sự cố'**
  String get settingsUsageCrash;

  /// No description provided for @settingsUsageCrashSub.
  ///
  /// In vi, this message translates to:
  /// **'Không chứa nội dung ghi chú. Cần bật chia sẻ dữ liệu.'**
  String get settingsUsageCrashSub;

  /// No description provided for @settingsUsageHistory.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử lựa chọn'**
  String get settingsUsageHistory;

  /// No description provided for @settingsUsageHistoryEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa chọn lần nào.'**
  String get settingsUsageHistoryEmpty;

  /// No description provided for @settingsUsageMore.
  ///
  /// In vi, this message translates to:
  /// **'Tìm hiểu thêm'**
  String get settingsUsageMore;

  /// No description provided for @settingsUsagePolicy.
  ///
  /// In vi, this message translates to:
  /// **'Chính sách quyền riêng tư'**
  String get settingsUsagePolicy;

  /// No description provided for @settingsUsageFoot.
  ///
  /// In vi, this message translates to:
  /// **'Lựa chọn này áp dụng cho thiết bị, không cần đăng nhập. Ngoại tuyến vẫn đổi được và có hiệu lực ngay.'**
  String get settingsUsageFoot;

  /// No description provided for @settingsAboutName.
  ///
  /// In vi, this message translates to:
  /// **'{app}'**
  String settingsAboutName(String app);

  /// No description provided for @settingsAboutVersion.
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản'**
  String get settingsAboutVersion;

  /// No description provided for @settingsWhatsNewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Có gì mới'**
  String get settingsWhatsNewTitle;

  /// No description provided for @settingsWhatsNewCurrent.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang dùng'**
  String get settingsWhatsNewCurrent;

  /// No description provided for @settingsNotifTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get settingsNotifTitle;

  /// No description provided for @settingsNotifEvents.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện'**
  String get settingsNotifEvents;

  /// No description provided for @settingsNotifCollab.
  ///
  /// In vi, this message translates to:
  /// **'Cộng tác'**
  String get settingsNotifCollab;

  /// No description provided for @settingsNotifQuiet.
  ///
  /// In vi, this message translates to:
  /// **'Giờ yên lặng'**
  String get settingsNotifQuiet;

  /// No description provided for @settingsNotifInvited.
  ///
  /// In vi, this message translates to:
  /// **'Được mời vào sự kiện'**
  String get settingsNotifInvited;

  /// No description provided for @settingsNotifInvitedSub.
  ///
  /// In vi, this message translates to:
  /// **'Tên sự kiện, giờ theo múi giờ của bạn, người mời'**
  String get settingsNotifInvitedSub;

  /// No description provided for @settingsNotifChanged.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện đổi giờ hoặc bị hủy'**
  String get settingsNotifChanged;

  /// No description provided for @settingsNotifChangedSub.
  ///
  /// In vi, this message translates to:
  /// **'Giờ cũ → giờ mới, hoặc báo hủy'**
  String get settingsNotifChangedSub;

  /// No description provided for @settingsNotifReminder.
  ///
  /// In vi, this message translates to:
  /// **'Lời nhắc trước sự kiện'**
  String get settingsNotifReminder;

  /// No description provided for @settingsNotifReminderSub.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc theo mốc bạn chọn, cả khi ngoại tuyến'**
  String get settingsNotifReminderSub;

  /// No description provided for @settingsNotifMention.
  ///
  /// In vi, this message translates to:
  /// **'Được @nhắc đến'**
  String get settingsNotifMention;

  /// No description provided for @settingsNotifMentionSub.
  ///
  /// In vi, this message translates to:
  /// **'Mở thẳng đúng bình luận'**
  String get settingsNotifMentionSub;

  /// No description provided for @settingsNotifTask.
  ///
  /// In vi, this message translates to:
  /// **'Được giao công việc'**
  String get settingsNotifTask;

  /// No description provided for @settingsNotifTaskSub.
  ///
  /// In vi, this message translates to:
  /// **'Người giao, nội dung và hạn'**
  String get settingsNotifTaskSub;

  /// No description provided for @settingsNotifReply.
  ///
  /// In vi, this message translates to:
  /// **'Trả lời bình luận của bạn'**
  String get settingsNotifReply;

  /// No description provided for @settingsNotifReplySub.
  ///
  /// In vi, this message translates to:
  /// **'Gộp lại để không bị làm phiền'**
  String get settingsNotifReplySub;

  /// No description provided for @settingsNotifQuietTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không âm thanh, không rung'**
  String get settingsNotifQuietTitle;

  /// No description provided for @settingsNotifQuietSub.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo vẫn vào danh sách'**
  String get settingsNotifQuietSub;

  /// No description provided for @settingsNotifQuietFrom.
  ///
  /// In vi, this message translates to:
  /// **'Từ'**
  String get settingsNotifQuietFrom;

  /// No description provided for @settingsNotifQuietTo.
  ///
  /// In vi, this message translates to:
  /// **'Đến'**
  String get settingsNotifQuietTo;

  /// No description provided for @settingsNotifFoot.
  ///
  /// In vi, this message translates to:
  /// **'Lựa chọn lưu trên máy này. Khi nối tài khoản, cài đặt sẽ áp dụng cho mọi thiết bị của bạn.'**
  String get settingsNotifFoot;

  /// No description provided for @settingsNotifPermOn.
  ///
  /// In vi, this message translates to:
  /// **'Đang bật trên máy này'**
  String get settingsNotifPermOn;

  /// No description provided for @settingsNotifPermOnSub.
  ///
  /// In vi, this message translates to:
  /// **'Bạn quản lý từng loại bên dưới.'**
  String get settingsNotifPermOnSub;

  /// No description provided for @settingsNotifPermOff.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo đang tắt trên máy này'**
  String get settingsNotifPermOff;

  /// No description provided for @settingsNotifPermOffSub.
  ///
  /// In vi, this message translates to:
  /// **'App chưa đẩy được thông báo lên màn hình. Bạn vẫn thấy chúng trong danh sách.'**
  String get settingsNotifPermOffSub;

  /// No description provided for @settingsNotifPermUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Chưa cấp quyền thông báo'**
  String get settingsNotifPermUnknown;

  /// No description provided for @settingsNotifPermHow.
  ///
  /// In vi, this message translates to:
  /// **'Xem cách bật lại'**
  String get settingsNotifPermHow;

  /// No description provided for @settingsNotifPermEnable.
  ///
  /// In vi, this message translates to:
  /// **'Bật thông báo'**
  String get settingsNotifPermEnable;

  /// No description provided for @settingsNotifPermGuide.
  ///
  /// In vi, this message translates to:
  /// **'Hướng dẫn 3 bước'**
  String get settingsNotifPermGuide;

  /// No description provided for @settingsNotifPermUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo hệ điều hành chưa khả dụng ở bản này. Lời nhắc vẫn được ghi trong app.'**
  String get settingsNotifPermUnavailable;

  /// No description provided for @settingsSyncLead.
  ///
  /// In vi, this message translates to:
  /// **'Quyết định khi nào app gửi và nhận thay đổi. Dù chọn gì, thay đổi của bạn luôn được giữ trên máy cho tới khi gửi được: không bao giờ mất.'**
  String get settingsSyncLead;

  /// No description provided for @settingsSyncWhen.
  ///
  /// In vi, this message translates to:
  /// **'Khi nào đồng bộ'**
  String get settingsSyncWhen;

  /// No description provided for @settingsSyncWifiOnly.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đồng bộ qua Wi-Fi'**
  String get settingsSyncWifiOnly;

  /// No description provided for @settingsSyncWifiOnlySub.
  ///
  /// In vi, this message translates to:
  /// **'Trên mạng di động, giữ lại mọi thay đổi và chờ Wi-Fi.'**
  String get settingsSyncWifiOnlySub;

  /// No description provided for @settingsSyncLowData.
  ///
  /// In vi, this message translates to:
  /// **'Tiết kiệm dữ liệu di động'**
  String get settingsSyncLowData;

  /// No description provided for @settingsSyncLowDataSub.
  ///
  /// In vi, this message translates to:
  /// **'Gửi chữ ngay; ảnh và tệp lớn chờ Wi-Fi.'**
  String get settingsSyncLowDataSub;

  /// No description provided for @settingsSyncPause.
  ///
  /// In vi, this message translates to:
  /// **'Tạm dừng 1 giờ'**
  String get settingsSyncPause;

  /// No description provided for @settingsSyncPauseHint.
  ///
  /// In vi, this message translates to:
  /// **'Cần yên tĩnh một lúc, ví dụ đang họp qua điện thoại? Thay đổi vẫn được giữ.'**
  String get settingsSyncPauseHint;

  /// No description provided for @settingsSyncPausedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạm dừng đồng bộ'**
  String get settingsSyncPausedTitle;

  /// No description provided for @settingsSyncPausedSub.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi vẫn được giữ trên máy và sẽ gửi khi tiếp tục.'**
  String get settingsSyncPausedSub;

  /// No description provided for @settingsSyncResume.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục ngay'**
  String get settingsSyncResume;

  /// No description provided for @settingsSyncRules.
  ///
  /// In vi, this message translates to:
  /// **'Quy tắc đang áp dụng'**
  String get settingsSyncRules;

  /// No description provided for @settingsSyncNetWifi.
  ///
  /// In vi, this message translates to:
  /// **'Wi-Fi'**
  String get settingsSyncNetWifi;

  /// No description provided for @settingsSyncNetCellular.
  ///
  /// In vi, this message translates to:
  /// **'Mạng di động'**
  String get settingsSyncNetCellular;

  /// No description provided for @settingsSyncNetNone.
  ///
  /// In vi, this message translates to:
  /// **'Không có mạng'**
  String get settingsSyncNetNone;

  /// No description provided for @settingsSyncRuleWifi.
  ///
  /// In vi, this message translates to:
  /// **'Gửi và nhận mọi thứ ngay.'**
  String get settingsSyncRuleWifi;

  /// No description provided for @settingsSyncRuleCellularNormal.
  ///
  /// In vi, this message translates to:
  /// **'Gửi và nhận bình thường (tốn dữ liệu di động).'**
  String get settingsSyncRuleCellularNormal;

  /// No description provided for @settingsSyncRuleCellularLow.
  ///
  /// In vi, this message translates to:
  /// **'Tiết kiệm dữ liệu: gửi chữ ngay; ảnh và tệp lớn chờ Wi-Fi.'**
  String get settingsSyncRuleCellularLow;

  /// No description provided for @settingsSyncRuleCellularWifiOnly.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ Wi-Fi đang bật: giữ lại mọi thay đổi, chờ Wi-Fi.'**
  String get settingsSyncRuleCellularWifiOnly;

  /// No description provided for @settingsSyncRuleNone.
  ///
  /// In vi, this message translates to:
  /// **'Giữ lại trên máy, tự gửi khi có mạng.'**
  String get settingsSyncRuleNone;

  /// No description provided for @settingsSyncRelated.
  ///
  /// In vi, this message translates to:
  /// **'Liên quan'**
  String get settingsSyncRelated;

  /// No description provided for @settingsSyncCenter.
  ///
  /// In vi, this message translates to:
  /// **'Trung tâm đồng bộ'**
  String get settingsSyncCenter;

  /// No description provided for @settingsCalTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt lịch'**
  String get settingsCalTitle;

  /// No description provided for @settingsCalNewEvents.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện mới'**
  String get settingsCalNewEvents;

  /// No description provided for @settingsCalDuration.
  ///
  /// In vi, this message translates to:
  /// **'Thời lượng mặc định'**
  String get settingsCalDuration;

  /// No description provided for @settingsCalDurationHint.
  ///
  /// In vi, this message translates to:
  /// **'Dùng khi tạo nhanh một sự kiện mà bạn chưa chọn giờ kết thúc.'**
  String get settingsCalDurationHint;

  /// No description provided for @settingsCalWork.
  ///
  /// In vi, this message translates to:
  /// **'Giờ làm việc'**
  String get settingsCalWork;

  /// No description provided for @settingsCalWorkHint.
  ///
  /// In vi, this message translates to:
  /// **'Lịch Ngày và Tuần tô nền khung giờ này.'**
  String get settingsCalWorkHint;

  /// No description provided for @settingsCalWorkFrom.
  ///
  /// In vi, this message translates to:
  /// **'Từ'**
  String get settingsCalWorkFrom;

  /// No description provided for @settingsCalWorkTo.
  ///
  /// In vi, this message translates to:
  /// **'Đến'**
  String get settingsCalWorkTo;

  /// No description provided for @settingsCalWorkStartEarlier.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu sớm hơn 30 phút'**
  String get settingsCalWorkStartEarlier;

  /// No description provided for @settingsCalWorkStartLater.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu muộn hơn 30 phút'**
  String get settingsCalWorkStartLater;

  /// No description provided for @settingsCalWorkEndEarlier.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc sớm hơn 30 phút'**
  String get settingsCalWorkEndEarlier;

  /// No description provided for @settingsCalWorkEndLater.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc muộn hơn 30 phút'**
  String get settingsCalWorkEndLater;

  /// No description provided for @settingsCalDisplay.
  ///
  /// In vi, this message translates to:
  /// **'Hiển thị'**
  String get settingsCalDisplay;

  /// No description provided for @settingsCalWeekNum.
  ///
  /// In vi, this message translates to:
  /// **'Hiện số tuần'**
  String get settingsCalWeekNum;

  /// No description provided for @settingsCalWeekNumHint.
  ///
  /// In vi, this message translates to:
  /// **'Thêm cột số tuần (theo ISO) bên trái lịch tháng.'**
  String get settingsCalWeekNumHint;

  /// No description provided for @settingsStorageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dung lượng trên máy'**
  String get settingsStorageTitle;

  /// No description provided for @settingsStorageTotal.
  ///
  /// In vi, this message translates to:
  /// **'Cơ sở dữ liệu trên máy này'**
  String get settingsStorageTotal;

  /// No description provided for @settingsStorageKinds.
  ///
  /// In vi, this message translates to:
  /// **'Loại dữ liệu'**
  String get settingsStorageKinds;

  /// No description provided for @settingsStorageNotes.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get settingsStorageNotes;

  /// No description provided for @settingsStorageTrashed.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú trong thùng rác'**
  String get settingsStorageTrashed;

  /// No description provided for @settingsStorageEvents.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện'**
  String get settingsStorageEvents;

  /// No description provided for @settingsStorageTasks.
  ///
  /// In vi, this message translates to:
  /// **'Việc'**
  String get settingsStorageTasks;

  /// No description provided for @settingsStoragePending.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi chưa đồng bộ'**
  String get settingsStoragePending;

  /// No description provided for @settingsStorageNoCache.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh, tệp đính kèm và bộ nhớ đệm chưa có ở bản này nên chưa có gì để xóa.'**
  String get settingsStorageNoCache;

  /// No description provided for @settingsStorageError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đọc được dung lượng. Thử lại sau.'**
  String get settingsStorageError;

  /// No description provided for @settingsStorageRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get settingsStorageRetry;

  /// No description provided for @settingsAccountTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản và đăng nhập'**
  String get settingsAccountTitle;

  /// No description provided for @settingsAccountSignedOut.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa đăng nhập.'**
  String get settingsAccountSignedOut;

  /// No description provided for @settingsAccountViaGoogle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập bằng Google'**
  String get settingsAccountViaGoogle;

  /// No description provided for @settingsAccountViaApple.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập bằng Apple'**
  String get settingsAccountViaApple;

  /// No description provided for @settingsAccountLocal.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản trên máy này'**
  String get settingsAccountLocal;

  /// No description provided for @settingsAccountNoPassword.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản đăng nhập qua Google hoặc Apple nên không có mật khẩu riêng để đổi.'**
  String get settingsAccountNoPassword;

  /// No description provided for @settingsRegionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ và khu vực'**
  String get settingsRegionTitle;

  /// No description provided for @settingsRegionLanguage.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ giao diện'**
  String get settingsRegionLanguage;

  /// No description provided for @settingsRegionFirstDay.
  ///
  /// In vi, this message translates to:
  /// **'Tuần bắt đầu từ'**
  String get settingsRegionFirstDay;

  /// No description provided for @settingsRegionAuto.
  ///
  /// In vi, this message translates to:
  /// **'Theo ngôn ngữ'**
  String get settingsRegionAuto;

  /// No description provided for @settingsRegionMonday.
  ///
  /// In vi, this message translates to:
  /// **'Thứ Hai'**
  String get settingsRegionMonday;

  /// No description provided for @settingsRegionSunday.
  ///
  /// In vi, this message translates to:
  /// **'Chủ Nhật'**
  String get settingsRegionSunday;

  /// No description provided for @settingsRegionSaturday.
  ///
  /// In vi, this message translates to:
  /// **'Thứ Bảy'**
  String get settingsRegionSaturday;

  /// No description provided for @settingsRegionTimeFormat.
  ///
  /// In vi, this message translates to:
  /// **'Định dạng giờ'**
  String get settingsRegionTimeFormat;

  /// No description provided for @settingsRegionTime24.
  ///
  /// In vi, this message translates to:
  /// **'24 giờ'**
  String get settingsRegionTime24;

  /// No description provided for @settingsRegionTime12.
  ///
  /// In vi, this message translates to:
  /// **'12 giờ'**
  String get settingsRegionTime12;

  /// No description provided for @settingsRegionExample.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ:'**
  String get settingsRegionExample;

  /// No description provided for @settingsRegionNote.
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng cho mọi màn lịch (tháng, tuần, ngày). Sự kiện vẫn lưu theo múi giờ gốc; đổi cài đặt này không đổi giờ của sự kiện nào.'**
  String get settingsRegionNote;

  /// No description provided for @settingsLockTitle.
  ///
  /// In vi, this message translates to:
  /// **'Khóa ứng dụng'**
  String get settingsLockTitle;

  /// No description provided for @settingsLockSwitch.
  ///
  /// In vi, this message translates to:
  /// **'Khóa ứng dụng'**
  String get settingsLockSwitch;

  /// No description provided for @settingsLockSwitchSub.
  ///
  /// In vi, this message translates to:
  /// **'Hỏi Face ID, vân tay hoặc mật mã máy khi mở app.'**
  String get settingsLockSwitchSub;

  /// No description provided for @settingsLockWhen.
  ///
  /// In vi, this message translates to:
  /// **'Khóa lại sau'**
  String get settingsLockWhen;

  /// No description provided for @settingsLockAuthFailed.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực chưa thành công. Khóa ứng dụng chưa được đổi.'**
  String get settingsLockAuthFailed;

  /// No description provided for @settingsLockUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Khóa ứng dụng chưa khả dụng trên bản này.'**
  String get settingsLockUnavailable;

  /// No description provided for @settingsLockLimitsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hãy biết giới hạn'**
  String get settingsLockLimitsTitle;

  /// No description provided for @settingsAppearanceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giao diện'**
  String get settingsAppearanceTitle;

  /// No description provided for @settingsAppearanceLead.
  ///
  /// In vi, this message translates to:
  /// **'Chạm một thẻ để đổi ngay. Lựa chọn được giữ khi mở lại app.'**
  String get settingsAppearanceLead;

  /// No description provided for @settingsAppearanceOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — đổi giao diện vẫn áp dụng ngay'**
  String get settingsAppearanceOffline;

  /// No description provided for @settingsStatusTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin không chỉ dựa vào màu'**
  String get settingsStatusTitle;

  /// No description provided for @settingsStatusSynced.
  ///
  /// In vi, this message translates to:
  /// **'Đã đồng bộ'**
  String get settingsStatusSynced;

  /// No description provided for @settingsStatusOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến'**
  String get settingsStatusOffline;

  /// No description provided for @settingsStatusError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi đồng bộ'**
  String get settingsStatusError;

  /// No description provided for @settingsStatusSyncing.
  ///
  /// In vi, this message translates to:
  /// **'Đang đồng bộ'**
  String get settingsStatusSyncing;

  /// No description provided for @settingsStatusNote.
  ///
  /// In vi, this message translates to:
  /// **'Cả giao diện sáng và tối đều đạt độ tương phản chữ ≥ 4,5:1; trạng thái luôn có biểu tượng và chữ đi kèm.'**
  String get settingsStatusNote;

  /// No description provided for @settingsSystemLanguage.
  ///
  /// In vi, this message translates to:
  /// **'Theo ngôn ngữ của máy'**
  String get settingsSystemLanguage;

  /// No description provided for @settingsReachTitle.
  ///
  /// In vi, this message translates to:
  /// **'Vùng với tới của ngón cái'**
  String get settingsReachTitle;

  /// No description provided for @settingsReachHandHead.
  ///
  /// In vi, this message translates to:
  /// **'1 · Bạn cầm máy bằng tay nào?'**
  String get settingsReachHandHead;

  /// No description provided for @settingsReachHandLead.
  ///
  /// In vi, this message translates to:
  /// **'Cầm máy như lúc bạn dùng bình thường, chỉ dùng ngón cái. Đổi tay sẽ đo lại từ đầu.'**
  String get settingsReachHandLead;

  /// No description provided for @settingsReachRight.
  ///
  /// In vi, this message translates to:
  /// **'Tay phải'**
  String get settingsReachRight;

  /// No description provided for @settingsReachLeft.
  ///
  /// In vi, this message translates to:
  /// **'Tay trái'**
  String get settingsReachLeft;

  /// No description provided for @settingsReachTapHead.
  ///
  /// In vi, this message translates to:
  /// **'2 · Chạm các điểm xa nhất'**
  String get settingsReachTapHead;

  /// No description provided for @settingsReachCanvasLabel.
  ///
  /// In vi, this message translates to:
  /// **'Khung điện thoại vẽ đúng tỉ lệ để chạm các điểm xa nhất'**
  String get settingsReachCanvasLabel;

  /// No description provided for @settingsReachUndo.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ chạm cuối'**
  String get settingsReachUndo;

  /// No description provided for @settingsReachRedo.
  ///
  /// In vi, this message translates to:
  /// **'Làm lại'**
  String get settingsReachRedo;

  /// No description provided for @settingsReachSave.
  ///
  /// In vi, this message translates to:
  /// **'Xong, lưu kết quả'**
  String get settingsReachSave;

  /// No description provided for @settingsReachSample.
  ///
  /// In vi, this message translates to:
  /// **'Không muốn đo? Dùng cỡ tay trung bình'**
  String get settingsReachSample;

  /// No description provided for @settingsReachPrivacy.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả đo chỉ lưu trên máy này, không gửi đi và không đồng bộ sang máy khác.'**
  String get settingsReachPrivacy;

  /// No description provided for @settingsReachHintTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chạm ít nhất 3 điểm để xem kết quả'**
  String get settingsReachHintTitle;

  /// No description provided for @settingsReachHintText.
  ///
  /// In vi, this message translates to:
  /// **'Chạm ở các hướng khác nhau: sát mép, giữa, và xa lên trên.'**
  String get settingsReachHintText;

  /// No description provided for @settingsReachResultHead.
  ///
  /// In vi, this message translates to:
  /// **'3 · Kết quả'**
  String get settingsReachResultHead;

  /// No description provided for @settingsReachSavedHint.
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng kết quả đã lưu. Chạm lại để đo mới.'**
  String get settingsReachSavedHint;

  /// No description provided for @settingsReachZoneHead.
  ///
  /// In vi, this message translates to:
  /// **'Điều khiển chính của app'**
  String get settingsReachZoneHead;

  /// No description provided for @settingsReachToolbar.
  ///
  /// In vi, this message translates to:
  /// **'Thanh công cụ'**
  String get settingsReachToolbar;

  /// No description provided for @settingsReachFab.
  ///
  /// In vi, this message translates to:
  /// **'Nút +'**
  String get settingsReachFab;

  /// No description provided for @settingsReachNav.
  ///
  /// In vi, this message translates to:
  /// **'Thanh điều hướng'**
  String get settingsReachNav;

  /// No description provided for @settingsReachStudio.
  ///
  /// In vi, this message translates to:
  /// **'Tinh chỉnh trong Studio'**
  String get settingsReachStudio;

  /// No description provided for @settingsReachReset.
  ///
  /// In vi, this message translates to:
  /// **'Dùng mặc định (xóa kết quả đo)'**
  String get settingsReachReset;

  /// No description provided for @editSimImeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thử gõ tiếng Việt và tiếng Nhật'**
  String get editSimImeTitle;

  /// No description provided for @editSimImeOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — gõ vẫn đúng như khi có mạng'**
  String get editSimImeOffline;

  /// No description provided for @editSimImeLead.
  ///
  /// In vi, this message translates to:
  /// **'Bật Telex/VNI hoặc 日本語 trên bàn phím máy, chạm vào ô và gõ như bình thường. Chữ đang soạn có gạch chân; nhật ký bên dưới ghi lại từng thay đổi của bộ gõ.'**
  String get editSimImeLead;

  /// No description provided for @editSimImeFieldLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ô thử gõ'**
  String get editSimImeFieldLabel;

  /// No description provided for @editSimImeHint.
  ///
  /// In vi, this message translates to:
  /// **'Gõ thử ở đây'**
  String get editSimImeHint;

  /// No description provided for @editSimImeViewerOnly.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem nên ô này không mở bàn phím, giống như trong ghi chú.'**
  String get editSimImeViewerOnly;

  /// No description provided for @editSimImeInsert.
  ///
  /// In vi, this message translates to:
  /// **'Linh gõ chen vào trước'**
  String get editSimImeInsert;

  /// No description provided for @editSimImeInsertText.
  ///
  /// In vi, this message translates to:
  /// **'Linh: '**
  String get editSimImeInsertText;

  /// No description provided for @editSimImeClear.
  ///
  /// In vi, this message translates to:
  /// **'Xóa nhật ký'**
  String get editSimImeClear;

  /// No description provided for @editSimImeLogHead.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký bộ gõ'**
  String get editSimImeLogHead;

  /// No description provided for @editSimImeLogEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có sự kiện nào. Gõ thử để xem.'**
  String get editSimImeLogEmpty;

  /// No description provided for @editSimImeDone.
  ///
  /// In vi, this message translates to:
  /// **'Soạn xong, chữ đã chốt'**
  String get editSimImeDone;

  /// No description provided for @editSimImeDeferred.
  ///
  /// In vi, this message translates to:
  /// **'Hoãn sửa của Linh vì đụng vào vùng đang soạn'**
  String get editSimImeDeferred;

  /// No description provided for @editSimImeApplied.
  ///
  /// In vi, this message translates to:
  /// **'Linh chèn chữ phía trước, vùng đang soạn giữ nguyên'**
  String get editSimImeApplied;

  /// No description provided for @editSimImeNote.
  ///
  /// In vi, this message translates to:
  /// **'Khi đồng đội sửa ngay trước hoặc sau đoạn bạn đang soạn, đoạn gạch chân vẫn nguyên vị trí và không bị cắt hay chèn lẫn. Khi đang soạn, app không tự định dạng, không lưu tự động và không tách bước hoàn tác.'**
  String get editSimImeNote;

  /// No description provided for @editSimMergeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thử sửa ngoại tuyến rồi gộp'**
  String get editSimMergeTitle;

  /// No description provided for @editSimMergeOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — thay đổi lưu trên máy, gộp khi có mạng'**
  String get editSimMergeOffline;

  /// No description provided for @editSimMergeLead.
  ///
  /// In vi, this message translates to:
  /// **'Chọn một tình huống: bạn và Linh cùng sửa ghi chú khi mất mạng, rồi có mạng lại và app gộp theo từng khối, không mất chữ của bên nào.'**
  String get editSimMergeLead;

  /// No description provided for @editSimMergeBaseHead.
  ///
  /// In vi, this message translates to:
  /// **'Bản gốc lúc mất mạng'**
  String get editSimMergeBaseHead;

  /// No description provided for @editSimMergeScenarioDiff.
  ///
  /// In vi, this message translates to:
  /// **'Sửa hai khối khác nhau'**
  String get editSimMergeScenarioDiff;

  /// No description provided for @editSimMergeScenarioSame.
  ///
  /// In vi, this message translates to:
  /// **'Sửa cùng một khối'**
  String get editSimMergeScenarioSame;

  /// No description provided for @editSimMergeMineHead.
  ///
  /// In vi, this message translates to:
  /// **'Máy của bạn'**
  String get editSimMergeMineHead;

  /// No description provided for @editSimMergeTheirsHead.
  ///
  /// In vi, this message translates to:
  /// **'Máy của Linh'**
  String get editSimMergeTheirsHead;

  /// No description provided for @editSimMergeQueue.
  ///
  /// In vi, this message translates to:
  /// **'Hàng đợi: 1 thay đổi chờ gộp'**
  String get editSimMergeQueue;

  /// No description provided for @editSimMergeOnline.
  ///
  /// In vi, this message translates to:
  /// **'Có mạng — gộp'**
  String get editSimMergeOnline;

  /// No description provided for @editSimMergeConflictHead.
  ///
  /// In vi, this message translates to:
  /// **'Cả hai sửa cùng một chỗ'**
  String get editSimMergeConflictHead;

  /// No description provided for @editSimMergeConflictText.
  ///
  /// In vi, this message translates to:
  /// **'Chọn giữ bản nào cho khối này; chọn \"Giữ cả hai\" thì không mất chữ nào.'**
  String get editSimMergeConflictText;

  /// No description provided for @editSimMergeKeepMine.
  ///
  /// In vi, this message translates to:
  /// **'Giữ của tôi'**
  String get editSimMergeKeepMine;

  /// No description provided for @editSimMergeKeepTheirs.
  ///
  /// In vi, this message translates to:
  /// **'Giữ của Linh'**
  String get editSimMergeKeepTheirs;

  /// No description provided for @editSimMergeKeepBoth.
  ///
  /// In vi, this message translates to:
  /// **'Giữ cả hai'**
  String get editSimMergeKeepBoth;

  /// No description provided for @editSimMergeApply.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tất gộp'**
  String get editSimMergeApply;

  /// No description provided for @editSimMergedHead.
  ///
  /// In vi, this message translates to:
  /// **'Bản đã gộp — không mất chữ nào'**
  String get editSimMergedHead;

  /// No description provided for @editSimMergeAgain.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại từ đầu'**
  String get editSimMergeAgain;

  /// No description provided for @editSimMergeIdle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn một tình huống ở trên để bắt đầu.'**
  String get editSimMergeIdle;

  /// No description provided for @editSimBlockMine.
  ///
  /// In vi, this message translates to:
  /// **'Của bạn'**
  String get editSimBlockMine;

  /// No description provided for @editSimBlockTheirs.
  ///
  /// In vi, this message translates to:
  /// **'Của Linh'**
  String get editSimBlockTheirs;

  /// No description provided for @settingsTextSourceSystem.
  ///
  /// In vi, this message translates to:
  /// **'Đang theo cỡ chữ của máy ({p}%).'**
  String settingsTextSourceSystem(int p);

  /// No description provided for @settingsTextSourceCustom.
  ///
  /// In vi, this message translates to:
  /// **'Cỡ riêng, thay cỡ chữ của máy (máy đang đặt {p}%).'**
  String settingsTextSourceCustom(int p);

  /// No description provided for @settingsUsageOn.
  ///
  /// In vi, this message translates to:
  /// **'bật'**
  String get settingsUsageOn;

  /// No description provided for @settingsUsageOff.
  ///
  /// In vi, this message translates to:
  /// **'tắt'**
  String get settingsUsageOff;

  /// No description provided for @settingsUsageHistoryLine.
  ///
  /// In vi, this message translates to:
  /// **'{when} · chia sẻ {share} · báo lỗi {crash}'**
  String settingsUsageHistoryLine(String when, String share, String crash);

  /// No description provided for @settingsCalMinutes.
  ///
  /// In vi, this message translates to:
  /// **'{m} phút'**
  String settingsCalMinutes(int m);

  /// No description provided for @settingsCalHours.
  ///
  /// In vi, this message translates to:
  /// **'{h} giờ'**
  String settingsCalHours(int h);

  /// No description provided for @settingsCalHoursMinutes.
  ///
  /// In vi, this message translates to:
  /// **'{h} giờ {m} phút'**
  String settingsCalHoursMinutes(int h, int m);

  /// No description provided for @settingsLockLimit1.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ che app trên máy này, không mã hóa dữ liệu.'**
  String get settingsLockLimit1;

  /// No description provided for @settingsLockLimit2.
  ///
  /// In vi, this message translates to:
  /// **'Không thay cho khóa màn hình của điện thoại — hãy giữ cả hai.'**
  String get settingsLockLimit2;

  /// No description provided for @settingsLockLimit3.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi máy có lựa chọn riêng; máy khác của bạn không bị ảnh hưởng.'**
  String get settingsLockLimit3;

  /// No description provided for @settingsLockLimit4.
  ///
  /// In vi, this message translates to:
  /// **'Vào màn hình đa nhiệm, nội dung được che.'**
  String get settingsLockLimit4;

  /// No description provided for @settingsReachReach.
  ///
  /// In vi, this message translates to:
  /// **'Tầm với của bạn: khoảng {dp} dp (≈ {cm} cm)'**
  String settingsReachReach(int dp, String cm);

  /// No description provided for @settingsReachZoneGreen.
  ///
  /// In vi, this message translates to:
  /// **'xanh (dễ)'**
  String get settingsReachZoneGreen;

  /// No description provided for @settingsReachZoneYellow.
  ///
  /// In vi, this message translates to:
  /// **'vàng (hơi vươn)'**
  String get settingsReachZoneYellow;

  /// No description provided for @settingsReachZoneRed.
  ///
  /// In vi, this message translates to:
  /// **'đỏ (khó)'**
  String get settingsReachZoneRed;

  /// No description provided for @editSimImeComposing.
  ///
  /// In vi, this message translates to:
  /// **'Đang soạn [{a}–{b}]'**
  String editSimImeComposing(int a, int b);

  /// No description provided for @editSimMergedAutoNone.
  ///
  /// In vi, this message translates to:
  /// **'Không cần gộp tự động.'**
  String get editSimMergedAutoNone;

  /// No description provided for @editSimMergedAuto.
  ///
  /// In vi, this message translates to:
  /// **'Đã tự gộp {n} khối chỉ một bên sửa.'**
  String editSimMergedAuto(int n);

  /// No description provided for @settingsAboutReport.
  ///
  /// In vi, this message translates to:
  /// **'{name} {label}\nBản dựng: {build}\nNền tảng: {platform}'**
  String settingsAboutReport(
    String name,
    String label,
    String build,
    String platform,
  );

  /// No description provided for @settingsMoreOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dùng khi không có mạng'**
  String get settingsMoreOfflineTitle;

  /// No description provided for @settingsMoreOfflineLead.
  ///
  /// In vi, this message translates to:
  /// **'Khi đồng bộ, app tải về máy toàn bộ ghi chú, sự kiện và việc của mọi không gian bạn tham gia. Phần đã tải đọc và sửa được khi không có mạng; có mạng lại thì thay đổi tự gửi đi.'**
  String get settingsMoreOfflineLead;

  /// No description provided for @settingsMoreOfflineWait.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — việc tải xuống sẽ chờ đến khi có mạng.'**
  String get settingsMoreOfflineWait;

  /// No description provided for @settingsMoreOfflineStorage.
  ///
  /// In vi, this message translates to:
  /// **'Xem dữ liệu đã tải'**
  String get settingsMoreOfflineStorage;

  /// No description provided for @settingsMoreOfflineStorageSub.
  ///
  /// In vi, this message translates to:
  /// **'Dung lượng và số bản ghi trên máy'**
  String get settingsMoreOfflineStorageSub;

  /// No description provided for @settingsMoreLayoutTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bố cục và xoay màn hình'**
  String get settingsMoreLayoutTitle;

  /// No description provided for @settingsMoreLayoutLead.
  ///
  /// In vi, this message translates to:
  /// **'App tự đổi bố cục theo bề rộng cửa sổ (đơn vị dp), không theo loại máy.'**
  String get settingsMoreLayoutLead;

  /// No description provided for @settingsMoreLayoutNow.
  ///
  /// In vi, this message translates to:
  /// **'Cửa sổ thật của bạn lúc này'**
  String get settingsMoreLayoutNow;

  /// No description provided for @settingsMoreLayoutSizesHead.
  ///
  /// In vi, this message translates to:
  /// **'Ba cỡ bố cục'**
  String get settingsMoreLayoutSizesHead;

  /// No description provided for @settingsMoreRotateHead.
  ///
  /// In vi, this message translates to:
  /// **'Xoay màn hình không mất việc đang làm'**
  String get settingsMoreRotateHead;

  /// No description provided for @settingsMoreDemoField.
  ///
  /// In vi, this message translates to:
  /// **'Gõ thử rồi xoay máy'**
  String get settingsMoreDemoField;

  /// No description provided for @settingsMoreDemoDialog.
  ///
  /// In vi, this message translates to:
  /// **'Mở hộp thoại'**
  String get settingsMoreDemoDialog;

  /// No description provided for @settingsMoreDemoDialogTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hộp thoại thử'**
  String get settingsMoreDemoDialogTitle;

  /// No description provided for @settingsMoreDemoDialogText.
  ///
  /// In vi, this message translates to:
  /// **'Hộp thoại này vẫn ở đây sau khi bạn xoay màn hình.'**
  String get settingsMoreDemoDialogText;

  /// No description provided for @settingsMoreClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get settingsMoreClose;

  /// No description provided for @settingsMoreNavHead.
  ///
  /// In vi, this message translates to:
  /// **'Thanh điều hướng'**
  String get settingsMoreNavHead;

  /// No description provided for @settingsMoreNavLead.
  ///
  /// In vi, this message translates to:
  /// **'Chọn 3 hay 4 mục ở thanh dưới (thanh bên trên máy bảng).'**
  String get settingsMoreNavLead;

  /// No description provided for @settingsMoreNavHint.
  ///
  /// In vi, this message translates to:
  /// **'4 mục thêm Thông báo cạnh Ghi chú, Lịch, Cài đặt.'**
  String get settingsMoreNavHint;

  /// No description provided for @settingsMoreScopesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phạm vi cài đặt'**
  String get settingsMoreScopesTitle;

  /// No description provided for @settingsMoreScopesLead.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi cài đặt chỉ có hiệu lực ở một phạm vi: Tài khoản, Máy này hoặc Không gian làm việc.'**
  String get settingsMoreScopesLead;

  /// No description provided for @settingsMoreScopesOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — cài đặt Máy này đổi được; cài đặt Tài khoản và Không gian sẽ đồng bộ khi có mạng.'**
  String get settingsMoreScopesOffline;

  /// No description provided for @settingsMoreChangedHead.
  ///
  /// In vi, this message translates to:
  /// **'Mọi cài đặt đã đổi khác mặc định'**
  String get settingsMoreChangedHead;

  /// No description provided for @settingsMoreChangedNone.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có gì đổi khác mặc định'**
  String get settingsMoreChangedNone;

  /// No description provided for @settingsMoreChangedNoneSub.
  ///
  /// In vi, this message translates to:
  /// **'Mặc định đã được chọn để hợp với đa số người dùng.'**
  String get settingsMoreChangedNoneSub;

  /// No description provided for @settingsMoreResetDevice.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại cài đặt Máy này'**
  String get settingsMoreResetDevice;

  /// No description provided for @settingsMorePrecedence.
  ///
  /// In vi, this message translates to:
  /// **'Khi quy tắc của không gian và cài đặt của bạn xung đột (ví dụ ghi chú hằng ngày), quy tắc của không gian được ưu tiên và có chú thích.'**
  String get settingsMorePrecedence;

  /// No description provided for @settingsMoreMonths.
  ///
  /// In vi, this message translates to:
  /// **'{n} tháng'**
  String settingsMoreMonths(int n);

  /// No description provided for @settingsMoreRangeCompact.
  ///
  /// In vi, this message translates to:
  /// **'dưới 600dp'**
  String get settingsMoreRangeCompact;

  /// No description provided for @settingsMoreRangeMedium.
  ///
  /// In vi, this message translates to:
  /// **'600–839dp'**
  String get settingsMoreRangeMedium;

  /// No description provided for @settingsMoreRangeExpanded.
  ///
  /// In vi, this message translates to:
  /// **'≥ 840dp'**
  String get settingsMoreRangeExpanded;

  /// No description provided for @settingsMoreRotatePoint1.
  ///
  /// In vi, this message translates to:
  /// **'Hộp thoại đang mở vẫn ở đó sau khi xoay.'**
  String get settingsMoreRotatePoint1;

  /// No description provided for @settingsMoreRotatePoint2.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí con trỏ và chữ đang gõ được giữ nguyên.'**
  String get settingsMoreRotatePoint2;

  /// No description provided for @settingsMoreRotatePoint3.
  ///
  /// In vi, this message translates to:
  /// **'Chữ đang soạn bằng bộ gõ tiếng Việt/Nhật không mất, không lặp.'**
  String get settingsMoreRotatePoint3;

  /// No description provided for @settingsMoreRotatePoint4.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí cuộn được giữ nguyên. Máy khóa xoay thì app theo hệ điều hành.'**
  String get settingsMoreRotatePoint4;

  /// No description provided for @settingsMoreNavChoice.
  ///
  /// In vi, this message translates to:
  /// **'{n} mục'**
  String settingsMoreNavChoice(int n);

  /// No description provided for @settingsMoreScopeAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản của bạn'**
  String get settingsMoreScopeAccount;

  /// No description provided for @settingsMoreScopeDevice.
  ///
  /// In vi, this message translates to:
  /// **'Máy này'**
  String get settingsMoreScopeDevice;

  /// No description provided for @settingsMoreScopeWorkspaceOpen.
  ///
  /// In vi, this message translates to:
  /// **'Không gian đang mở'**
  String get settingsMoreScopeWorkspaceOpen;

  /// No description provided for @settingsMoreScopeWorkspaceNamed.
  ///
  /// In vi, this message translates to:
  /// **'Không gian: {name}'**
  String settingsMoreScopeWorkspaceNamed(String name);

  /// No description provided for @settingsMoreScopeSubAccount.
  ///
  /// In vi, this message translates to:
  /// **'Theo bạn trên mọi máy'**
  String get settingsMoreScopeSubAccount;

  /// No description provided for @settingsMoreScopeSubDevice.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ trên máy đang cầm'**
  String get settingsMoreScopeSubDevice;

  /// No description provided for @settingsMoreScopeSubWorkspace.
  ///
  /// In vi, this message translates to:
  /// **'Cho mọi thành viên của không gian này'**
  String get settingsMoreScopeSubWorkspace;

  /// No description provided for @settingsMoreLabelLanguage.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get settingsMoreLabelLanguage;

  /// No description provided for @settingsMoreLabelDarkTheme.
  ///
  /// In vi, this message translates to:
  /// **'Giao diện tối'**
  String get settingsMoreLabelDarkTheme;

  /// No description provided for @settingsMoreLabelTrashDays.
  ///
  /// In vi, this message translates to:
  /// **'Giữ thùng rác (ngày)'**
  String get settingsMoreLabelTrashDays;

  /// No description provided for @settingsMoreLabelNavItems.
  ///
  /// In vi, this message translates to:
  /// **'Số mục thanh điều hướng'**
  String get settingsMoreLabelNavItems;

  /// No description provided for @settingsMoreLabelOfflineMonths.
  ///
  /// In vi, this message translates to:
  /// **'Tháng lịch giữ sẵn'**
  String get settingsMoreLabelOfflineMonths;

  /// No description provided for @settingsMoreLabelOfflineWorkspaces.
  ///
  /// In vi, this message translates to:
  /// **'Không gian giữ sẵn'**
  String get settingsMoreLabelOfflineWorkspaces;

  /// No description provided for @settingsMoreOn.
  ///
  /// In vi, this message translates to:
  /// **'Bật'**
  String get settingsMoreOn;

  /// No description provided for @settingsMoreOff.
  ///
  /// In vi, this message translates to:
  /// **'Tắt'**
  String get settingsMoreOff;

  /// No description provided for @settingsCatGroupAccountTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get settingsCatGroupAccountTitle;

  /// No description provided for @settingsCatGroupAccountDesc.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ, đăng nhập, bảo mật'**
  String get settingsCatGroupAccountDesc;

  /// No description provided for @settingsCatItemProfileTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ'**
  String get settingsCatItemProfileTitle;

  /// No description provided for @settingsCatItemProfileDesc.
  ///
  /// In vi, this message translates to:
  /// **'Tên, ảnh đại diện, ngôn ngữ'**
  String get settingsCatItemProfileDesc;

  /// No description provided for @settingsCatItemAccountTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản và đăng nhập'**
  String get settingsCatItemAccountTitle;

  /// No description provided for @settingsCatItemAccountDesc.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập đã liên kết, bảo mật tài khoản'**
  String get settingsCatItemAccountDesc;

  /// No description provided for @settingsCatItemApplockTitle.
  ///
  /// In vi, this message translates to:
  /// **'Khóa ứng dụng'**
  String get settingsCatItemApplockTitle;

  /// No description provided for @settingsCatItemApplockDesc.
  ///
  /// In vi, this message translates to:
  /// **'Hỏi xác thực khi mở app'**
  String get settingsCatItemApplockDesc;

  /// No description provided for @settingsCatItemDevicesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị đã đăng nhập'**
  String get settingsCatItemDevicesTitle;

  /// No description provided for @settingsCatItemDevicesDesc.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất từ xa, máy lạ'**
  String get settingsCatItemDevicesDesc;

  /// No description provided for @settingsCatItemSecurityTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bảo mật'**
  String get settingsCatItemSecurityTitle;

  /// No description provided for @settingsCatItemSecurityDesc.
  ///
  /// In vi, this message translates to:
  /// **'Khóa ứng dụng, đăng nhập máy mới'**
  String get settingsCatItemSecurityDesc;

  /// No description provided for @settingsCatGroupWsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không gian làm việc'**
  String get settingsCatGroupWsTitle;

  /// No description provided for @settingsCatGroupWsDesc.
  ///
  /// In vi, this message translates to:
  /// **'Quản trị, thành viên, vai trò, xuất dữ liệu'**
  String get settingsCatGroupWsDesc;

  /// No description provided for @settingsCatItemWsSettingsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt của không gian'**
  String get settingsCatItemWsSettingsTitle;

  /// No description provided for @settingsCatItemWsSettingsDesc.
  ///
  /// In vi, this message translates to:
  /// **'Tên, màu, chuyển quyền'**
  String get settingsCatItemWsSettingsDesc;

  /// No description provided for @settingsCatItemMembersTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên'**
  String get settingsCatItemMembersTitle;

  /// No description provided for @settingsCatItemImportTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập ghi chú'**
  String get settingsCatItemImportTitle;

  /// No description provided for @settingsCatItemImportDesc.
  ///
  /// In vi, this message translates to:
  /// **'Từ tệp Markdown hoặc JSON đã xuất'**
  String get settingsCatItemImportDesc;

  /// No description provided for @importTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập ghi chú'**
  String get importTitle;

  /// No description provided for @importLead.
  ///
  /// In vi, this message translates to:
  /// **'Chọn gói zip xuất từ ứng dụng, một tệp Markdown (.md) hoặc tệp du-lieu.json. Ghi chú nhập vào là ghi chú mới, không ghi đè ghi chú đang có.'**
  String get importLead;

  /// No description provided for @importPick.
  ///
  /// In vi, this message translates to:
  /// **'Chọn tệp'**
  String get importPick;

  /// No description provided for @importViewOnly.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem nên không nhập được ghi chú.'**
  String get importViewOnly;

  /// No description provided for @importCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} ghi chú sẽ được nhập'**
  String importCount(int count);

  /// No description provided for @importMore.
  ///
  /// In vi, this message translates to:
  /// **'… và {count} ghi chú nữa'**
  String importMore(int count);

  /// No description provided for @importSkipHead.
  ///
  /// In vi, this message translates to:
  /// **'KHÔNG ĐƯỢC NHẬP'**
  String get importSkipHead;

  /// No description provided for @importSkipTrashed.
  ///
  /// In vi, this message translates to:
  /// **'{count} ghi chú trong thùng rác'**
  String importSkipTrashed(int count);

  /// No description provided for @importSkipLocked.
  ///
  /// In vi, this message translates to:
  /// **'{count} ghi chú đã khóa (tệp không chứa nội dung)'**
  String importSkipLocked(int count);

  /// No description provided for @importSkipTooLarge.
  ///
  /// In vi, this message translates to:
  /// **'{count} ghi chú quá lớn (hơn 900 KB)'**
  String importSkipTooLarge(int count);

  /// No description provided for @importSkipBlocks.
  ///
  /// In vi, this message translates to:
  /// **'{count} khối nội dung không đọc được'**
  String importSkipBlocks(int count);

  /// No description provided for @importSkipImages.
  ///
  /// In vi, this message translates to:
  /// **'{count} hình ảnh'**
  String importSkipImages(int count);

  /// No description provided for @importAlso.
  ///
  /// In vi, this message translates to:
  /// **'{events} sự kiện, {tasks} việc, {templates} mẫu sẽ được nhập'**
  String importAlso(int events, int tasks, int templates);

  /// No description provided for @importConfirmItems.
  ///
  /// In vi, this message translates to:
  /// **'Nhập'**
  String get importConfirmItems;

  /// No description provided for @importErrTooManyItems.
  ///
  /// In vi, this message translates to:
  /// **'Tệp có quá nhiều sự kiện, việc hoặc mẫu nên chưa nhập được.'**
  String get importErrTooManyItems;

  /// No description provided for @importNewFolders.
  ///
  /// In vi, this message translates to:
  /// **'{count} thư mục mới sẽ được tạo'**
  String importNewFolders(int count);

  /// No description provided for @importCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get importCancel;

  /// No description provided for @importConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Nhập {count} ghi chú'**
  String importConfirm(int count);

  /// No description provided for @importSkipItems.
  ///
  /// In vi, this message translates to:
  /// **'{count} sự kiện, việc hoặc mẫu không dùng được'**
  String importSkipItems(int count);

  /// No description provided for @importDoneItems.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhập {notes} ghi chú, {events} sự kiện, {tasks} việc, {templates} mẫu'**
  String importDoneItems(int notes, int events, int tasks, int templates);

  /// No description provided for @importDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhập {count} ghi chú'**
  String importDone(int count);

  /// No description provided for @importUndo.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get importUndo;

  /// No description provided for @importUndoneAll.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tác lượt nhập: mọi thứ vừa nhập đã xóa. Tệp gốc của bạn vẫn còn.'**
  String get importUndoneAll;

  /// No description provided for @importUndoneTrash.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, other{Đã hoàn tác lượt nhập: {count} ghi chú vào thùng rác, phần còn lại đã xóa.}}'**
  String importUndoneTrash(int count);

  /// No description provided for @importErrTooLarge.
  ///
  /// In vi, this message translates to:
  /// **'Tệp quá lớn nên không nhập được (tối đa 50 MB, gói zip tối đa 100 MB sau khi giải nén).'**
  String get importErrTooLarge;

  /// No description provided for @importErrTooMany.
  ///
  /// In vi, this message translates to:
  /// **'Tệp có hơn {max} ghi chú nên chưa nhập được. Hãy tách thành nhiều tệp.'**
  String importErrTooMany(int max);

  /// No description provided for @importErrType.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ nhập được tệp .zip, .md, .markdown hoặc .json.'**
  String get importErrType;

  /// No description provided for @importErrBroken.
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được tệp này (bị hỏng hoặc không phải tệp do ứng dụng xuất). Chưa có gì được tạo.'**
  String get importErrBroken;

  /// No description provided for @importErrEncrypted.
  ///
  /// In vi, this message translates to:
  /// **'Gói zip có mật khẩu nên không đọc được. Chưa có gì được tạo.'**
  String get importErrEncrypted;

  /// No description provided for @importErrEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Tệp không có ghi chú nào để nhập.'**
  String get importErrEmpty;

  /// No description provided for @importErrFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa nhập được. Chưa có gì được tạo; hãy thử lại.'**
  String get importErrFailed;

  /// No description provided for @settingsCatItemExportTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xuất dữ liệu'**
  String get settingsCatItemExportTitle;

  /// No description provided for @settingsCatItemExportDesc.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ Chủ sở hữu'**
  String get settingsCatItemExportDesc;

  /// No description provided for @settingsCatItemWsLeaveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Rời không gian'**
  String get settingsCatItemWsLeaveTitle;

  /// No description provided for @settingsCatItemWsDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa không gian'**
  String get settingsCatItemWsDeleteTitle;

  /// No description provided for @settingsCatGroupNotifTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get settingsCatGroupNotifTitle;

  /// No description provided for @settingsCatGroupNotifDesc.
  ///
  /// In vi, this message translates to:
  /// **'Theo từng loại, lời nhắc'**
  String get settingsCatGroupNotifDesc;

  /// No description provided for @settingsCatItemNotifTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get settingsCatItemNotifTitle;

  /// No description provided for @settingsCatItemNotifDesc.
  ///
  /// In vi, this message translates to:
  /// **'Theo từng loại, lời nhắc'**
  String get settingsCatItemNotifDesc;

  /// No description provided for @settingsCatGroupLookTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giao diện và ngôn ngữ'**
  String get settingsCatGroupLookTitle;

  /// No description provided for @settingsCatGroupLookDesc.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ, sáng/tối, cỡ chữ, định dạng ngày giờ'**
  String get settingsCatGroupLookDesc;

  /// No description provided for @settingsCatItemLangTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get settingsCatItemLangTitle;

  /// No description provided for @settingsCatItemThemeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giao diện'**
  String get settingsCatItemThemeTitle;

  /// No description provided for @settingsCatItemTextTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cỡ chữ và trợ năng'**
  String get settingsCatItemTextTitle;

  /// No description provided for @settingsCatItemNotesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get settingsCatItemNotesTitle;

  /// No description provided for @settingsCatItemNotesDesc.
  ///
  /// In vi, this message translates to:
  /// **'Cỡ chữ soạn thảo, checklist, chính tả'**
  String get settingsCatItemNotesDesc;

  /// No description provided for @settingsCatItemGesturesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cử chỉ và phản hồi'**
  String get settingsCatItemGesturesTitle;

  /// No description provided for @settingsCatItemGesturesDesc.
  ///
  /// In vi, this message translates to:
  /// **'Vuốt, nhấn giữ, rung, âm thanh'**
  String get settingsCatItemGesturesDesc;

  /// No description provided for @settingsCatItemShortcutsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phím tắt iPad'**
  String get settingsCatItemShortcutsTitle;

  /// No description provided for @settingsCatItemShortcutsDesc.
  ///
  /// In vi, this message translates to:
  /// **'Dành cho bàn phím rời'**
  String get settingsCatItemShortcutsDesc;

  /// No description provided for @settingsCatItemStudioTitle.
  ///
  /// In vi, this message translates to:
  /// **'Studio giao diện'**
  String get settingsCatItemStudioTitle;

  /// No description provided for @settingsCatItemStudioDesc.
  ///
  /// In vi, this message translates to:
  /// **'Màu nhấn, mật độ, bo góc, vùng chạm'**
  String get settingsCatItemStudioDesc;

  /// No description provided for @settingsCatItemReachTitle.
  ///
  /// In vi, this message translates to:
  /// **'Vùng với tới của ngón cái'**
  String get settingsCatItemReachTitle;

  /// No description provided for @settingsCatItemReachDesc.
  ///
  /// In vi, this message translates to:
  /// **'Đo bàn tay để đặt nút trong tầm với'**
  String get settingsCatItemReachDesc;

  /// No description provided for @settingsCatItemQuickTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt nhanh'**
  String get settingsCatItemQuickTitle;

  /// No description provided for @settingsCatItemQuickDesc.
  ///
  /// In vi, this message translates to:
  /// **'Bật/tắt nhanh các mục hay dùng'**
  String get settingsCatItemQuickDesc;

  /// No description provided for @settingsCatItemSetupTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tùy chỉnh lần đầu'**
  String get settingsCatItemSetupTitle;

  /// No description provided for @settingsCatItemSetupDesc.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ, giao diện, cỡ chữ'**
  String get settingsCatItemSetupDesc;

  /// No description provided for @settingsCatItemRegionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ và khu vực'**
  String get settingsCatItemRegionTitle;

  /// No description provided for @settingsCatItemLayoutTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bố cục và xoay màn hình'**
  String get settingsCatItemLayoutTitle;

  /// No description provided for @settingsCatItemLayoutDesc.
  ///
  /// In vi, this message translates to:
  /// **'Cỡ cửa sổ, thanh điều hướng 3 hay 4 mục'**
  String get settingsCatItemLayoutDesc;

  /// No description provided for @settingsCatItemScopesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phạm vi cài đặt'**
  String get settingsCatItemScopesTitle;

  /// No description provided for @settingsCatItemScopesDesc.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản, Máy này hay Không gian'**
  String get settingsCatItemScopesDesc;

  /// No description provided for @settingsCatGroupCalendarTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch'**
  String get settingsCatGroupCalendarTitle;

  /// No description provided for @settingsCatGroupCalendarDesc.
  ///
  /// In vi, this message translates to:
  /// **'Kiểu xem, thời lượng, lời nhắc'**
  String get settingsCatGroupCalendarDesc;

  /// No description provided for @settingsCatItemCalTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt lịch'**
  String get settingsCatItemCalTitle;

  /// No description provided for @settingsCatItemCalDesc.
  ///
  /// In vi, this message translates to:
  /// **'Kiểu xem, thời lượng, lời nhắc, giờ làm việc'**
  String get settingsCatItemCalDesc;

  /// No description provided for @settingsCatItemGcalTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch Google'**
  String get settingsCatItemGcalTitle;

  /// No description provided for @settingsCatItemGcalDesc.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ mình bạn thấy'**
  String get settingsCatItemGcalDesc;

  /// No description provided for @settingsCatGroupDataTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu và ngoại tuyến'**
  String get settingsCatGroupDataTitle;

  /// No description provided for @settingsCatGroupDataDesc.
  ///
  /// In vi, this message translates to:
  /// **'Dung lượng, dùng ngoại tuyến, chỉ Wi-Fi, trạng thái đồng bộ'**
  String get settingsCatGroupDataDesc;

  /// No description provided for @settingsCatItemStorageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dung lượng trên máy'**
  String get settingsCatItemStorageTitle;

  /// No description provided for @settingsCatItemStorageDesc.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu đã lưu trên máy'**
  String get settingsCatItemStorageDesc;

  /// No description provided for @settingsCatItemOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dùng khi không có mạng'**
  String get settingsCatItemOfflineTitle;

  /// No description provided for @settingsCatItemOfflineDesc.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu nào có sẵn trên máy'**
  String get settingsCatItemOfflineDesc;

  /// No description provided for @settingsCatItemSyncTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ và tiết kiệm dữ liệu'**
  String get settingsCatItemSyncTitle;

  /// No description provided for @settingsCatItemSyncDesc.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ Wi-Fi, tiết kiệm dữ liệu di động'**
  String get settingsCatItemSyncDesc;

  /// No description provided for @settingsCatItemOfflineActionsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cần mạng hay không?'**
  String get settingsCatItemOfflineActionsTitle;

  /// No description provided for @settingsCatItemOfflineActionsDesc.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác nào làm được khi ngoại tuyến'**
  String get settingsCatItemOfflineActionsDesc;

  /// No description provided for @settingsCatItemLogTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký cài đặt'**
  String get settingsCatItemLogTitle;

  /// No description provided for @settingsCatItemLogDesc.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi gì, lúc nào, hoàn tác'**
  String get settingsCatItemLogDesc;

  /// No description provided for @settingsCatItemSyncStatusTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái đồng bộ'**
  String get settingsCatItemSyncStatusTitle;

  /// No description provided for @settingsCatItemSyncStatusDesc.
  ///
  /// In vi, this message translates to:
  /// **'Hàng đợi, xung đột'**
  String get settingsCatItemSyncStatusDesc;

  /// No description provided for @settingsCatGroupPlanTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gói'**
  String get settingsCatGroupPlanTitle;

  /// No description provided for @settingsCatGroupPlanDesc.
  ///
  /// In vi, this message translates to:
  /// **'Gói hiện tại, giới hạn, nâng cấp, khôi phục'**
  String get settingsCatGroupPlanDesc;

  /// No description provided for @settingsCatItemPlanTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gói'**
  String get settingsCatItemPlanTitle;

  /// No description provided for @settingsCatItemPlanDesc.
  ///
  /// In vi, this message translates to:
  /// **'Miễn phí'**
  String get settingsCatItemPlanDesc;

  /// No description provided for @settingsCatGroupPrivacyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền riêng tư'**
  String get settingsCatGroupPrivacyTitle;

  /// No description provided for @settingsCatGroupPrivacyDesc.
  ///
  /// In vi, this message translates to:
  /// **'Đồng ý đo lường, chính sách, xem lại giới thiệu'**
  String get settingsCatGroupPrivacyDesc;

  /// No description provided for @settingsCatItemPrivacyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền riêng tư'**
  String get settingsCatItemPrivacyTitle;

  /// No description provided for @settingsCatItemPrivacyDesc.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ dữ liệu sử dụng, báo lỗi, chính sách'**
  String get settingsCatItemPrivacyDesc;

  /// No description provided for @settingsCatItemUsageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ dữ liệu sử dụng'**
  String get settingsCatItemUsageTitle;

  /// No description provided for @settingsCatItemLegalTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chính sách và điều khoản'**
  String get settingsCatItemLegalTitle;

  /// No description provided for @settingsCatGroupHelpTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hỗ trợ'**
  String get settingsCatGroupHelpTitle;

  /// No description provided for @settingsCatGroupHelpDesc.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp, phiên bản app, điều khoản, có gì mới'**
  String get settingsCatGroupHelpDesc;

  /// No description provided for @settingsCatItemHelpTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get settingsCatItemHelpTitle;

  /// No description provided for @settingsCatItemHelpDesc.
  ///
  /// In vi, this message translates to:
  /// **'Câu hỏi thường gặp'**
  String get settingsCatItemHelpDesc;

  /// No description provided for @settingsCatItemImeLabTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thử gõ tiếng Việt và tiếng Nhật'**
  String get settingsCatItemImeLabTitle;

  /// No description provided for @settingsCatItemImeLabDesc.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra bộ gõ khi soạn ghi chú'**
  String get settingsCatItemImeLabDesc;

  /// No description provided for @settingsCatItemMergeLabTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thử sửa ngoại tuyến rồi gộp'**
  String get settingsCatItemMergeLabTitle;

  /// No description provided for @settingsCatItemMergeLabDesc.
  ///
  /// In vi, this message translates to:
  /// **'Hai người sửa khi mất mạng, gộp khi có mạng'**
  String get settingsCatItemMergeLabDesc;

  /// No description provided for @settingsCatItemDayDoneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thử hoàn thành công việc'**
  String get settingsCatItemDayDoneTitle;

  /// No description provided for @settingsCatItemDayDoneDesc.
  ///
  /// In vi, this message translates to:
  /// **'Tick ở lịch và ghi chú, nơi kia theo ngay'**
  String get settingsCatItemDayDoneDesc;

  /// No description provided for @settingsCatItemAboutTitle.
  ///
  /// In vi, this message translates to:
  /// **'Về ứng dụng và phiên bản'**
  String get settingsCatItemAboutTitle;

  /// No description provided for @settingsCatItemWhatsnewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Có gì mới'**
  String get settingsCatItemWhatsnewTitle;

  /// No description provided for @settingsCatItemWhatsnewDesc.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú phát hành'**
  String get settingsCatItemWhatsnewDesc;

  /// No description provided for @settingsCatItemReportTitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo nội dung lạm dụng'**
  String get settingsCatItemReportTitle;

  /// No description provided for @settingsMoreValueSystem.
  ///
  /// In vi, this message translates to:
  /// **'Theo máy'**
  String get settingsMoreValueSystem;

  /// No description provided for @settingsM2LogTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký cài đặt'**
  String get settingsM2LogTitle;

  /// No description provided for @settingsM2LogOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — hoàn tác cài đặt Máy này dùng được; thay đổi Tài khoản và Không gian sẽ đồng bộ khi có mạng'**
  String get settingsM2LogOffline;

  /// No description provided for @settingsM2LogEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi nào'**
  String get settingsM2LogEmptyTitle;

  /// No description provided for @settingsM2LogEmptyText.
  ///
  /// In vi, this message translates to:
  /// **'Khi bạn đổi một cài đặt, nó hiện ở đây: đã đổi gì, lúc nào, từ giá trị nào — và bạn hoàn tác được.'**
  String get settingsM2LogEmptyText;

  /// No description provided for @settingsM2LogLead.
  ///
  /// In vi, this message translates to:
  /// **'Mọi thay đổi cài đặt của bạn, mới nhất ở trên. Chạm một dòng để quay về mốc đó.'**
  String get settingsM2LogLead;

  /// No description provided for @settingsM2LogPrivacy.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký chỉ lưu tên cài đặt, giờ và giá trị cũ/mới của cài đặt an toàn — không có nội dung ghi chú.'**
  String get settingsM2LogPrivacy;

  /// No description provided for @settingsM2LogHidden.
  ///
  /// In vi, this message translates to:
  /// **'Giá trị không được ghi'**
  String get settingsM2LogHidden;

  /// No description provided for @settingsM2LogRevert.
  ///
  /// In vi, this message translates to:
  /// **'Quay về mốc này'**
  String get settingsM2LogRevert;

  /// No description provided for @settingsM2LogRevertNo.
  ///
  /// In vi, this message translates to:
  /// **'Dòng này không lưu giá trị nên không hoàn tác được'**
  String get settingsM2LogRevertNo;

  /// No description provided for @settingsM2LogRevertNet.
  ///
  /// In vi, this message translates to:
  /// **'Cần có mạng để hoàn tác cài đặt này'**
  String get settingsM2LogRevertNet;

  /// No description provided for @settingsM2LogClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get settingsM2LogClose;

  /// No description provided for @settingsM2LogReset.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại về mặc định'**
  String get settingsM2LogReset;

  /// No description provided for @settingsM2LogResetSub.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận hai bước, hoàn tác được ngay sau đó. Dữ liệu của bạn không bị đụng tới.'**
  String get settingsM2LogResetSub;

  /// No description provided for @settingsM2LogResetNot.
  ///
  /// In vi, this message translates to:
  /// **'KHÔNG bị đặt lại'**
  String get settingsM2LogResetNot;

  /// No description provided for @settingsM2LogResetContinue.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get settingsM2LogResetContinue;

  /// No description provided for @settingsM2LogResetStep2.
  ///
  /// In vi, this message translates to:
  /// **'Bước cuối. Sau khi đặt lại, bạn vẫn hoàn tác được ngay bằng nút ở dưới.'**
  String get settingsM2LogResetStep2;

  /// No description provided for @settingsM2LogResetNow.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại ngay'**
  String get settingsM2LogResetNow;

  /// No description provided for @settingsM2Cancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get settingsM2Cancel;

  /// No description provided for @settingsM2LogResetDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã đặt lại mọi cài đặt về mặc định'**
  String get settingsM2LogResetDone;

  /// No description provided for @settingsM2Undo.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get settingsM2Undo;

  /// No description provided for @settingsM2QuickTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt nhanh'**
  String get settingsM2QuickTitle;

  /// No description provided for @settingsM2QuickLead.
  ///
  /// In vi, this message translates to:
  /// **'Chạm để bật/tắt · nhấn giữ một ô để mở trang chi tiết. Chấm màu = khác mặc định. Chỉ áp dụng cho máy này.'**
  String get settingsM2QuickLead;

  /// No description provided for @settingsM2QuickProposal.
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất CS-14 — chờ chủ dự án duyệt ở G1 (GQ-33)'**
  String get settingsM2QuickProposal;

  /// No description provided for @settingsM2QuickReset.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại về mặc định'**
  String get settingsM2QuickReset;

  /// No description provided for @settingsM2QuickTheme.
  ///
  /// In vi, this message translates to:
  /// **'Giao diện tối'**
  String get settingsM2QuickTheme;

  /// No description provided for @settingsM2QuickLowData.
  ///
  /// In vi, this message translates to:
  /// **'Tiết kiệm dữ liệu'**
  String get settingsM2QuickLowData;

  /// No description provided for @settingsM2QuickBigText.
  ///
  /// In vi, this message translates to:
  /// **'Chữ lớn'**
  String get settingsM2QuickBigText;

  /// No description provided for @settingsM2QuickHaptics.
  ///
  /// In vi, this message translates to:
  /// **'Rung phản hồi'**
  String get settingsM2QuickHaptics;

  /// No description provided for @settingsM2On.
  ///
  /// In vi, this message translates to:
  /// **'Bật'**
  String get settingsM2On;

  /// No description provided for @settingsM2Off.
  ///
  /// In vi, this message translates to:
  /// **'Tắt'**
  String get settingsM2Off;

  /// No description provided for @settingsM2QuickBigTextOn.
  ///
  /// In vi, this message translates to:
  /// **'Bật · 130%'**
  String get settingsM2QuickBigTextOn;

  /// No description provided for @settingsM2QuickBigTextOff.
  ///
  /// In vi, this message translates to:
  /// **'Theo hệ thống'**
  String get settingsM2QuickBigTextOff;

  /// No description provided for @settingsM2QuickDetail.
  ///
  /// In vi, this message translates to:
  /// **'Mở trang chi tiết'**
  String get settingsM2QuickDetail;

  /// No description provided for @settingsM2QuickChanged.
  ///
  /// In vi, this message translates to:
  /// **'khác mặc định'**
  String get settingsM2QuickChanged;

  /// No description provided for @settingsM2SetupTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tùy chỉnh lần đầu'**
  String get settingsM2SetupTitle;

  /// No description provided for @setupOfferTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tùy chỉnh nhanh cho bạn'**
  String get setupOfferTitle;

  /// No description provided for @setupOfferText.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngôn ngữ, giao diện và cỡ chữ trong ba bước ngắn. Bạn có thể đổi lại bất cứ lúc nào trong Cài đặt.'**
  String get setupOfferText;

  /// No description provided for @setupOfferStart.
  ///
  /// In vi, this message translates to:
  /// **'Thiết lập ngay'**
  String get setupOfferStart;

  /// No description provided for @setupOfferLater.
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get setupOfferLater;

  /// No description provided for @settingsM2SetupProposal.
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất CS-14 — chờ chủ dự án duyệt ở G1 (GQ-33)'**
  String get settingsM2SetupProposal;

  /// No description provided for @settingsM2SetupSkipAll.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua tất cả'**
  String get settingsM2SetupSkipAll;

  /// No description provided for @settingsM2SetupSkipStep.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua bước này'**
  String get settingsM2SetupSkipStep;

  /// No description provided for @settingsM2SetupBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get settingsM2SetupBack;

  /// No description provided for @settingsM2SetupNext.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get settingsM2SetupNext;

  /// No description provided for @settingsM2SetupFinish.
  ///
  /// In vi, this message translates to:
  /// **'Xem tóm tắt'**
  String get settingsM2SetupFinish;

  /// No description provided for @settingsM2SetupDone.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get settingsM2SetupDone;

  /// No description provided for @settingsM2SetupRestart.
  ///
  /// In vi, this message translates to:
  /// **'Làm lại từ đầu'**
  String get settingsM2SetupRestart;

  /// No description provided for @settingsM2SetupSummaryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mọi thứ đã sẵn sàng'**
  String get settingsM2SetupSummaryTitle;

  /// No description provided for @settingsM2SetupSummaryText.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đổi lại được bất cứ lúc nào trong Cài đặt.'**
  String get settingsM2SetupSummaryText;

  /// No description provided for @settingsM2ThemeSystem.
  ///
  /// In vi, this message translates to:
  /// **'Theo hệ thống'**
  String get settingsM2ThemeSystem;

  /// No description provided for @settingsM2ThemeLight.
  ///
  /// In vi, this message translates to:
  /// **'Sáng'**
  String get settingsM2ThemeLight;

  /// No description provided for @settingsM2ThemeDark.
  ///
  /// In vi, this message translates to:
  /// **'Tối'**
  String get settingsM2ThemeDark;

  /// No description provided for @settingsM2TextSystem.
  ///
  /// In vi, this message translates to:
  /// **'Theo hệ thống'**
  String get settingsM2TextSystem;

  /// No description provided for @settingsM2StudioTitle.
  ///
  /// In vi, this message translates to:
  /// **'Studio giao diện'**
  String get settingsM2StudioTitle;

  /// No description provided for @settingsM2StudioOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — màu nhấn sẽ đồng bộ sang máy khác khi có mạng; phần còn lại chỉ ở máy này nên vẫn đổi được'**
  String get settingsM2StudioOffline;

  /// No description provided for @settingsM2StudioPreview.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước sống'**
  String get settingsM2StudioPreview;

  /// No description provided for @settingsM2StudioPreviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Họp kế hoạch quý 4'**
  String get settingsM2StudioPreviewTitle;

  /// No description provided for @settingsM2StudioPreviewText.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu: ra bản beta trước 15/12.'**
  String get settingsM2StudioPreviewText;

  /// No description provided for @settingsM2StudioPresets.
  ///
  /// In vi, this message translates to:
  /// **'Bộ chủ đề đặt sẵn'**
  String get settingsM2StudioPresets;

  /// No description provided for @settingsM2StudioPresetsHint.
  ///
  /// In vi, this message translates to:
  /// **'Một chạm đổi cả bộ: màu nhấn, mật độ, bo góc. Chưa ưng thì Hoàn tác.'**
  String get settingsM2StudioPresetsHint;

  /// No description provided for @settingsM2StudioAccent.
  ///
  /// In vi, this message translates to:
  /// **'Màu nhấn'**
  String get settingsM2StudioAccent;

  /// No description provided for @settingsM2StudioAccentDefault.
  ///
  /// In vi, this message translates to:
  /// **'Mặc định'**
  String get settingsM2StudioAccentDefault;

  /// No description provided for @settingsM2StudioAccentNote.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ chọn trong bảng màu của app, không nhập màu tùy ý.'**
  String get settingsM2StudioAccentNote;

  /// No description provided for @settingsM2StudioDensity.
  ///
  /// In vi, this message translates to:
  /// **'Mật độ'**
  String get settingsM2StudioDensity;

  /// No description provided for @settingsM2StudioRadius.
  ///
  /// In vi, this message translates to:
  /// **'Độ bo góc'**
  String get settingsM2StudioRadius;

  /// No description provided for @settingsM2StudioTouch.
  ///
  /// In vi, this message translates to:
  /// **'Vùng chạm tối thiểu'**
  String get settingsM2StudioTouch;

  /// No description provided for @settingsM2StudioHand.
  ///
  /// In vi, this message translates to:
  /// **'Cầm một tay'**
  String get settingsM2StudioHand;

  /// No description provided for @settingsM2StudioLeftHand.
  ///
  /// In vi, this message translates to:
  /// **'Tay thuận — nút + nằm cùng bên'**
  String get settingsM2StudioLeftHand;

  /// No description provided for @settingsM2StudioLeftHandHint.
  ///
  /// In vi, this message translates to:
  /// **'Bật nếu bạn thuận tay trái.'**
  String get settingsM2StudioLeftHandHint;

  /// No description provided for @settingsM2StudioScope.
  ///
  /// In vi, this message translates to:
  /// **'Màu nhấn theo tài khoản; các mục còn lại chỉ ở máy này. Mọi thay đổi có trong Nhật ký cài đặt.'**
  String get settingsM2StudioScope;

  /// No description provided for @settingsM2StudioApplyNote.
  ///
  /// In vi, this message translates to:
  /// **'Hiện chỉ xem trước; áp dụng cho cả app ở bước sau.'**
  String get settingsM2StudioApplyNote;

  /// No description provided for @settingsM2StudioReset.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại Studio'**
  String get settingsM2StudioReset;

  /// No description provided for @settingsSecDevicesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị đã đăng nhập'**
  String get settingsSecDevicesTitle;

  /// No description provided for @settingsSecDevicesLead.
  ///
  /// In vi, this message translates to:
  /// **'Những máy đang đăng nhập tài khoản của bạn. Không nhận ra máy nào? Đăng xuất nó ngay — thông báo của tài khoản sẽ ngừng gửi tới máy đó.'**
  String get settingsSecDevicesLead;

  /// No description provided for @settingsSecDevicesOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — đang xem danh sách đã lưu. Đăng xuất máy khác cần mạng.'**
  String get settingsSecDevicesOffline;

  /// No description provided for @settingsSecDevicesUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách thiết bị chưa khả dụng ở bản này.'**
  String get settingsSecDevicesUnavailable;

  /// No description provided for @settingsSecDevicesFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được danh sách thiết bị. Thử lại sau.'**
  String get settingsSecDevicesFailed;

  /// No description provided for @settingsSecDevicesRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get settingsSecDevicesRetry;

  /// No description provided for @settingsSecThisDevice.
  ///
  /// In vi, this message translates to:
  /// **'Máy này'**
  String get settingsSecThisDevice;

  /// No description provided for @settingsSecOtherDevices.
  ///
  /// In vi, this message translates to:
  /// **'Máy khác'**
  String get settingsSecOtherDevices;

  /// No description provided for @settingsSecCurrentBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng'**
  String get settingsSecCurrentBadge;

  /// No description provided for @settingsSecNoOthers.
  ///
  /// In vi, this message translates to:
  /// **'Không có máy nào khác đang đăng nhập.'**
  String get settingsSecNoOthers;

  /// No description provided for @settingsSecNoOthersSub.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản của bạn chỉ đang dùng trên máy này.'**
  String get settingsSecNoOthersSub;

  /// No description provided for @settingsSecSignOut.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất'**
  String get settingsSecSignOut;

  /// No description provided for @settingsSecSignOutAll.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất tất cả máy khác'**
  String get settingsSecSignOutAll;

  /// No description provided for @settingsSecConfirmNo.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get settingsSecConfirmNo;

  /// No description provided for @settingsSecConfirmYes.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất'**
  String get settingsSecConfirmYes;

  /// No description provided for @settingsSecConfirmOneText.
  ///
  /// In vi, this message translates to:
  /// **'Máy đó sẽ ngừng nhận thông báo và không mở được ghi chú, lịch của bạn. Dữ liệu vẫn an toàn trên máy chủ. Đăng nhập lại trên máy đó là dùng được.'**
  String get settingsSecConfirmOneText;

  /// No description provided for @settingsSecConfirmAllTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất tất cả máy khác?'**
  String get settingsSecConfirmAllTitle;

  /// No description provided for @settingsSecConfirmAllText.
  ///
  /// In vi, this message translates to:
  /// **'Mọi máy khác sẽ bị đăng xuất. Thay đổi chưa đồng bộ trên các máy đó có thể không gửi được.'**
  String get settingsSecConfirmAllText;

  /// No description provided for @settingsSecSignedOutOne.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng xuất máy đó.'**
  String get settingsSecSignedOutOne;

  /// No description provided for @settingsSecSignedOutAll.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng xuất các máy khác.'**
  String get settingsSecSignedOutAll;

  /// No description provided for @settingsSecNeedsNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Cần có mạng để đăng xuất máy khác.'**
  String get settingsSecNeedsNetwork;

  /// No description provided for @settingsSecSignOutFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đăng xuất được. Thử lại nhé.'**
  String get settingsSecSignOutFailed;

  /// No description provided for @settingsSecWhyHead.
  ///
  /// In vi, this message translates to:
  /// **'Điều gì xảy ra khi đăng xuất từ xa'**
  String get settingsSecWhyHead;

  /// No description provided for @settingsSecPlaceNote.
  ///
  /// In vi, this message translates to:
  /// **'Địa điểm chỉ là ước tính từ địa chỉ mạng, không phải vị trí chính xác.'**
  String get settingsSecPlaceNote;

  /// No description provided for @settingsSecSecurityTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bảo mật'**
  String get settingsSecSecurityTitle;

  /// No description provided for @settingsSecHeroOnTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng đang được khóa'**
  String get settingsSecHeroOnTitle;

  /// No description provided for @settingsSecHeroOnText.
  ///
  /// In vi, this message translates to:
  /// **'Ai cầm máy mở khóa của bạn cũng phải xác thực mới đọc được ghi chú.'**
  String get settingsSecHeroOnText;

  /// No description provided for @settingsSecHeroOffTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng chưa có khóa'**
  String get settingsSecHeroOffTitle;

  /// No description provided for @settingsSecHeroOffText.
  ///
  /// In vi, this message translates to:
  /// **'Ai cầm máy đang mở khóa của bạn đều mở được app và đọc ghi chú.'**
  String get settingsSecHeroOffText;

  /// No description provided for @settingsSecLockUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Khóa ứng dụng chưa khả dụng ở bản này.'**
  String get settingsSecLockUnavailable;

  /// No description provided for @settingsSecLockHead.
  ///
  /// In vi, this message translates to:
  /// **'Khóa ứng dụng'**
  String get settingsSecLockHead;

  /// No description provided for @settingsSecLockRow.
  ///
  /// In vi, this message translates to:
  /// **'Khóa ứng dụng'**
  String get settingsSecLockRow;

  /// No description provided for @settingsSecLockRowOn.
  ///
  /// In vi, this message translates to:
  /// **'Đang bật'**
  String get settingsSecLockRowOn;

  /// No description provided for @settingsSecLockRowOff.
  ///
  /// In vi, this message translates to:
  /// **'Đang tắt'**
  String get settingsSecLockRowOff;

  /// No description provided for @settingsSecLockWhen.
  ///
  /// In vi, this message translates to:
  /// **'Khóa lại sau'**
  String get settingsSecLockWhen;

  /// No description provided for @settingsSecLimits.
  ///
  /// In vi, this message translates to:
  /// **'Khóa chỉ che app trên máy này. Nó không mã hóa dữ liệu và không thay khóa màn hình của điện thoại.'**
  String get settingsSecLimits;

  /// No description provided for @settingsSecAccountHead.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get settingsSecAccountHead;

  /// No description provided for @settingsSecNewDeviceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập trên máy mới'**
  String get settingsSecNewDeviceTitle;

  /// No description provided for @settingsSecNewDeviceBadge.
  ///
  /// In vi, this message translates to:
  /// **'Luôn bật'**
  String get settingsSecNewDeviceBadge;

  /// No description provided for @settingsSecNewDeviceText.
  ///
  /// In vi, this message translates to:
  /// **'Máy chưa từng đăng nhập phải xác minh qua Google hoặc Apple. Bạn sẽ thấy nó trong danh sách thiết bị và có thể đăng xuất từ xa.'**
  String get settingsSecNewDeviceText;

  /// No description provided for @settingsSecNewDeviceTextNoList.
  ///
  /// In vi, this message translates to:
  /// **'Máy chưa từng đăng nhập phải xác minh qua Google hoặc Apple.'**
  String get settingsSecNewDeviceTextNoList;

  /// No description provided for @settingsSecNewDeviceFixed.
  ///
  /// In vi, this message translates to:
  /// **'Không tắt được — đây là nền tảng của bảo mật tài khoản.'**
  String get settingsSecNewDeviceFixed;

  /// No description provided for @settingsSecDevicesRow.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị đã đăng nhập'**
  String get settingsSecDevicesRow;

  /// No description provided for @settingsSecDevicesRowSub.
  ///
  /// In vi, this message translates to:
  /// **'Xem và đăng xuất máy lạ'**
  String get settingsSecDevicesRowSub;

  /// No description provided for @settingsSecReportTitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo nội dung lạm dụng'**
  String get settingsSecReportTitle;

  /// No description provided for @settingsSecReportOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — cần có mạng để gửi báo cáo.'**
  String get settingsSecReportOffline;

  /// No description provided for @settingsSecReportUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo chưa khả dụng ở bản này.'**
  String get settingsSecReportUnavailable;

  /// No description provided for @settingsSecReportError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gửi được báo cáo. Nội dung bạn nhập vẫn còn, thử lại nhé.'**
  String get settingsSecReportError;

  /// No description provided for @settingsSecReportLead.
  ///
  /// In vi, this message translates to:
  /// **'Cho hỗ trợ biết nội dung hoặc người dùng nào đang gây hại. Chỉ mã nội dung và mã không gian được đính kèm — không kèm tiêu đề hay nội dung.'**
  String get settingsSecReportLead;

  /// No description provided for @settingsSecKindNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get settingsSecKindNote;

  /// No description provided for @settingsSecKindComment.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận'**
  String get settingsSecKindComment;

  /// No description provided for @settingsSecKindMember.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên'**
  String get settingsSecKindMember;

  /// No description provided for @settingsSecCodeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã nội dung'**
  String get settingsSecCodeLabel;

  /// No description provided for @settingsSecCodeHint.
  ///
  /// In vi, this message translates to:
  /// **'Dán mã nội dung cần báo cáo'**
  String get settingsSecCodeHint;

  /// No description provided for @settingsSecContextHead.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung được báo cáo'**
  String get settingsSecContextHead;

  /// No description provided for @settingsSecReasonHead.
  ///
  /// In vi, this message translates to:
  /// **'Lý do'**
  String get settingsSecReasonHead;

  /// No description provided for @settingsSecNoteLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú thêm (không bắt buộc, bắt buộc với \"Lý do khác\")'**
  String get settingsSecNoteLabel;

  /// No description provided for @settingsSecNoteHint.
  ///
  /// In vi, this message translates to:
  /// **'Điều gì đang xảy ra?'**
  String get settingsSecNoteHint;

  /// No description provided for @settingsSecAnonymous.
  ///
  /// In vi, this message translates to:
  /// **'Người bị báo cáo không biết ai đã gửi.'**
  String get settingsSecAnonymous;

  /// No description provided for @settingsSecSend.
  ///
  /// In vi, this message translates to:
  /// **'Gửi tới hỗ trợ'**
  String get settingsSecSend;

  /// No description provided for @settingsSecSending.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi tới hỗ trợ…'**
  String get settingsSecSending;

  /// No description provided for @settingsSecDoneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi tới hỗ trợ'**
  String get settingsSecDoneTitle;

  /// No description provided for @settingsSecDoneText.
  ///
  /// In vi, this message translates to:
  /// **'Chúng tôi đã nhận báo cáo của bạn. Hỗ trợ sẽ xem xét và xử lý; bạn không cần làm gì thêm.'**
  String get settingsSecDoneText;

  /// No description provided for @settingsSecDoneCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã báo cáo'**
  String get settingsSecDoneCode;

  /// No description provided for @settingsSecAnother.
  ///
  /// In vi, this message translates to:
  /// **'Gửi báo cáo khác'**
  String get settingsSecAnother;

  /// No description provided for @settingsM2LogResetKeep1.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú, sự kiện, bình luận và tệp đính kèm của bạn'**
  String get settingsM2LogResetKeep1;

  /// No description provided for @settingsM2LogResetKeep2.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản đăng nhập, hồ sơ và các máy đã đăng nhập'**
  String get settingsM2LogResetKeep2;

  /// No description provided for @settingsM2LogResetKeep3.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên, vai trò và gói đăng ký'**
  String get settingsM2LogResetKeep3;

  /// No description provided for @settingsM2LogResetKeep4.
  ///
  /// In vi, this message translates to:
  /// **'Quyền thông báo và cài đặt của hệ điều hành'**
  String get settingsM2LogResetKeep4;

  /// No description provided for @settingsM2LogScopeDevice.
  ///
  /// In vi, this message translates to:
  /// **'Máy này'**
  String get settingsM2LogScopeDevice;

  /// No description provided for @settingsM2LogScopeAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get settingsM2LogScopeAccount;

  /// No description provided for @settingsM2LogScopeWorkspace.
  ///
  /// In vi, this message translates to:
  /// **'Không gian'**
  String get settingsM2LogScopeWorkspace;

  /// No description provided for @settingsM2StepLanguage.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngôn ngữ'**
  String get settingsM2StepLanguage;

  /// No description provided for @settingsM2StepTheme.
  ///
  /// In vi, this message translates to:
  /// **'Chọn giao diện'**
  String get settingsM2StepTheme;

  /// No description provided for @settingsM2StepTextSize.
  ///
  /// In vi, this message translates to:
  /// **'Chọn cỡ chữ'**
  String get settingsM2StepTextSize;

  /// No description provided for @settingsM2SetupStepOf.
  ///
  /// In vi, this message translates to:
  /// **'Bước {i}/{n}'**
  String settingsM2SetupStepOf(int i, int n);

  /// No description provided for @settingsM2PresetFocus.
  ///
  /// In vi, this message translates to:
  /// **'Tập trung'**
  String get settingsM2PresetFocus;

  /// No description provided for @settingsM2PresetAiry.
  ///
  /// In vi, this message translates to:
  /// **'Thoáng'**
  String get settingsM2PresetAiry;

  /// No description provided for @settingsM2PresetDefault.
  ///
  /// In vi, this message translates to:
  /// **'Mặc định'**
  String get settingsM2PresetDefault;

  /// No description provided for @settingsM2AccentName.
  ///
  /// In vi, this message translates to:
  /// **'Màu {n}'**
  String settingsM2AccentName(int n);

  /// No description provided for @settingsM2DensityCompact.
  ///
  /// In vi, this message translates to:
  /// **'Gọn'**
  String get settingsM2DensityCompact;

  /// No description provided for @settingsM2DensityComfortable.
  ///
  /// In vi, this message translates to:
  /// **'Vừa'**
  String get settingsM2DensityComfortable;

  /// No description provided for @settingsM2DensitySpacious.
  ///
  /// In vi, this message translates to:
  /// **'Thoáng'**
  String get settingsM2DensitySpacious;

  /// No description provided for @settingsM2CornersSharp.
  ///
  /// In vi, this message translates to:
  /// **'Vuông'**
  String get settingsM2CornersSharp;

  /// No description provided for @settingsM2CornersSoft.
  ///
  /// In vi, this message translates to:
  /// **'Mềm'**
  String get settingsM2CornersSoft;

  /// No description provided for @settingsM2CornersRound.
  ///
  /// In vi, this message translates to:
  /// **'Tròn'**
  String get settingsM2CornersRound;

  /// No description provided for @settingsSecSignOutLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất {name}'**
  String settingsSecSignOutLabel(String name);

  /// No description provided for @settingsSecLastActiveNow.
  ///
  /// In vi, this message translates to:
  /// **'Vừa dùng'**
  String get settingsSecLastActiveNow;

  /// No description provided for @settingsSecLastActiveMinutes.
  ///
  /// In vi, this message translates to:
  /// **'Dùng {n} phút trước'**
  String settingsSecLastActiveMinutes(int n);

  /// No description provided for @settingsSecLastActiveHours.
  ///
  /// In vi, this message translates to:
  /// **'Dùng {n} giờ trước'**
  String settingsSecLastActiveHours(int n);

  /// No description provided for @settingsSecLastActiveDays.
  ///
  /// In vi, this message translates to:
  /// **'Dùng {n} ngày trước'**
  String settingsSecLastActiveDays(int n);

  /// No description provided for @settingsSecPlatformApple.
  ///
  /// In vi, this message translates to:
  /// **'iPhone/iPad'**
  String get settingsSecPlatformApple;

  /// No description provided for @settingsSecPlatformAndroid.
  ///
  /// In vi, this message translates to:
  /// **'Android'**
  String get settingsSecPlatformAndroid;

  /// No description provided for @settingsSecPlatformWeb.
  ///
  /// In vi, this message translates to:
  /// **'Trình duyệt'**
  String get settingsSecPlatformWeb;

  /// No description provided for @settingsSecConfirmOneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất {name}?'**
  String settingsSecConfirmOneTitle(String name);

  /// No description provided for @settingsSecWhy1.
  ///
  /// In vi, this message translates to:
  /// **'Máy đó ngừng nhận thông báo của tài khoản bạn.'**
  String get settingsSecWhy1;

  /// No description provided for @settingsSecWhy2.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú và lịch của bạn không còn mở được trên máy đó. Dữ liệu vẫn an toàn trên máy chủ.'**
  String get settingsSecWhy2;

  /// No description provided for @settingsSecWhy3.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi chưa đồng bộ trên máy đó có thể không gửi được.'**
  String get settingsSecWhy3;

  /// No description provided for @settingsSecWhy4.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất nhầm cũng không sao: đăng nhập lại trên máy đó là được.'**
  String get settingsSecWhy4;

  /// No description provided for @settingsSecReason1Title.
  ///
  /// In vi, this message translates to:
  /// **'Spam hoặc quảng cáo'**
  String get settingsSecReason1Title;

  /// No description provided for @settingsSecReason1Desc.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết lừa đảo, tin rác lặp lại'**
  String get settingsSecReason1Desc;

  /// No description provided for @settingsSecReason2Title.
  ///
  /// In vi, this message translates to:
  /// **'Quấy rối hoặc lăng mạ'**
  String get settingsSecReason2Title;

  /// No description provided for @settingsSecReason2Desc.
  ///
  /// In vi, this message translates to:
  /// **'Đe dọa, xúc phạm một người hoặc nhóm'**
  String get settingsSecReason2Desc;

  /// No description provided for @settingsSecReason3Title.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung không phù hợp'**
  String get settingsSecReason3Title;

  /// No description provided for @settingsSecReason3Desc.
  ///
  /// In vi, this message translates to:
  /// **'Bạo lực, khiêu dâm, nội dung gây hại'**
  String get settingsSecReason3Desc;

  /// No description provided for @settingsSecReason4Title.
  ///
  /// In vi, this message translates to:
  /// **'Lộ thông tin cá nhân'**
  String get settingsSecReason4Title;

  /// No description provided for @settingsSecReason4Desc.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại, địa chỉ, giấy tờ của người khác'**
  String get settingsSecReason4Desc;

  /// No description provided for @settingsSecReason5Title.
  ///
  /// In vi, this message translates to:
  /// **'Lý do khác'**
  String get settingsSecReason5Title;

  /// No description provided for @settingsSecReason5Desc.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả ngắn ở ô ghi chú bên dưới'**
  String get settingsSecReason5Desc;

  /// No description provided for @settingsPrefsReset.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại nhóm này'**
  String get settingsPrefsReset;

  /// No description provided for @settingsPrefsNotesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get settingsPrefsNotesTitle;

  /// No description provided for @settingsPrefsNotesLead.
  ///
  /// In vi, this message translates to:
  /// **'Cách trình soạn thảo hoạt động. Lưu theo tài khoản, đổi ngoại tuyến vẫn được.'**
  String get settingsPrefsNotesLead;

  /// No description provided for @settingsPrefsNotesTryHead.
  ///
  /// In vi, this message translates to:
  /// **'Thử ngay'**
  String get settingsPrefsNotesTryHead;

  /// No description provided for @settingsPrefsNotesTryHint.
  ///
  /// In vi, this message translates to:
  /// **'Gõ [] hoặc [x] ở đầu dòng để thử'**
  String get settingsPrefsNotesTryHint;

  /// No description provided for @settingsPrefsNotesTryFallback.
  ///
  /// In vi, this message translates to:
  /// **'[] Gửi báo giá\n[x] Đặt phòng họp\nGhi chú thường'**
  String get settingsPrefsNotesTryFallback;

  /// No description provided for @settingsPrefsNotesSizeHead.
  ///
  /// In vi, this message translates to:
  /// **'Cỡ chữ trong trình soạn thảo'**
  String get settingsPrefsNotesSizeHead;

  /// No description provided for @settingsPrefsNotesSizeNote.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đổi chữ trong ghi chú. Cỡ chữ cả app chỉnh ở Cỡ chữ và trợ năng.'**
  String get settingsPrefsNotesSizeNote;

  /// No description provided for @settingsPrefsNotesLineHead.
  ///
  /// In vi, this message translates to:
  /// **'Giãn dòng'**
  String get settingsPrefsNotesLineHead;

  /// No description provided for @settingsPrefsNotesAutoChecklist.
  ///
  /// In vi, this message translates to:
  /// **'Gõ [] tự thành checklist'**
  String get settingsPrefsNotesAutoChecklist;

  /// No description provided for @settingsPrefsNotesAutoChecklistHint.
  ///
  /// In vi, this message translates to:
  /// **'Dòng bắt đầu bằng [] hoặc [x] thành việc cần làm.'**
  String get settingsPrefsNotesAutoChecklistHint;

  /// No description provided for @settingsPrefsNotesSpell.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra chính tả'**
  String get settingsPrefsNotesSpell;

  /// No description provided for @settingsPrefsNotesSpellHint.
  ///
  /// In vi, this message translates to:
  /// **'Gạch chân từ sai khi bạn gõ.'**
  String get settingsPrefsNotesSpellHint;

  /// No description provided for @settingsPrefsNotesOpenLast.
  ///
  /// In vi, this message translates to:
  /// **'Mở lại ghi chú đang sửa dở'**
  String get settingsPrefsNotesOpenLast;

  /// No description provided for @settingsPrefsNotesOpenLastHint.
  ///
  /// In vi, this message translates to:
  /// **'Khi vào app, quay lại đúng ghi chú bạn đang sửa.'**
  String get settingsPrefsNotesOpenLastHint;

  /// No description provided for @settingsPrefsNotesFolderHead.
  ///
  /// In vi, this message translates to:
  /// **'Thư mục mặc định cho ghi chú mới'**
  String get settingsPrefsNotesFolderHead;

  /// No description provided for @settingsPrefsNotesFolderNone.
  ///
  /// In vi, this message translates to:
  /// **'Không có'**
  String get settingsPrefsNotesFolderNone;

  /// No description provided for @settingsPrefsGestTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cử chỉ và phản hồi'**
  String get settingsPrefsGestTitle;

  /// No description provided for @settingsPrefsGestLead.
  ///
  /// In vi, this message translates to:
  /// **'Cử chỉ là tùy chọn trợ giúp, không phải cách duy nhất: mọi việc vẫn làm được bằng menu. Chỉ lưu trên máy này.'**
  String get settingsPrefsGestLead;

  /// No description provided for @settingsPrefsGestViewerNote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang là Người xem hoặc Người bình luận: cử chỉ Xóa và Chuyển thư mục bị khóa vì đây là ghi chú chung. Ghim vẫn dùng được và chỉ lưu riêng cho bạn.'**
  String get settingsPrefsGestViewerNote;

  /// No description provided for @settingsPrefsGestSwipeLeft.
  ///
  /// In vi, this message translates to:
  /// **'Vuốt trái trên ghi chú'**
  String get settingsPrefsGestSwipeLeft;

  /// No description provided for @settingsPrefsGestSwipeRight.
  ///
  /// In vi, this message translates to:
  /// **'Vuốt phải trên ghi chú'**
  String get settingsPrefsGestSwipeRight;

  /// No description provided for @settingsPrefsGestLong.
  ///
  /// In vi, this message translates to:
  /// **'Nhấn giữ một ghi chú'**
  String get settingsPrefsGestLong;

  /// No description provided for @settingsPrefsGestFab.
  ///
  /// In vi, this message translates to:
  /// **'Nút + chạm một lần'**
  String get settingsPrefsGestFab;

  /// No description provided for @settingsPrefsGestUndo.
  ///
  /// In vi, this message translates to:
  /// **'Xóa luôn có Hoàn tác — không tắt được.'**
  String get settingsPrefsGestUndo;

  /// No description provided for @settingsPrefsGestFeedbackHead.
  ///
  /// In vi, this message translates to:
  /// **'Rung và âm thanh'**
  String get settingsPrefsGestFeedbackHead;

  /// No description provided for @settingsPrefsGestHaptics.
  ///
  /// In vi, this message translates to:
  /// **'Rung phản hồi'**
  String get settingsPrefsGestHaptics;

  /// No description provided for @settingsPrefsGestHapticsHint.
  ///
  /// In vi, this message translates to:
  /// **'Rung nhẹ khi vuốt chạm ngưỡng, khi xong việc và khi xóa.'**
  String get settingsPrefsGestHapticsHint;

  /// No description provided for @settingsPrefsGestHapticsTry.
  ///
  /// In vi, this message translates to:
  /// **'Thử rung'**
  String get settingsPrefsGestHapticsTry;

  /// No description provided for @settingsPrefsGestSounds.
  ///
  /// In vi, this message translates to:
  /// **'Âm thanh thao tác'**
  String get settingsPrefsGestSounds;

  /// No description provided for @settingsPrefsGestSoundsHint.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng “tích” rất nhỏ khi vuốt, xong và xóa. Tôn trọng chế độ im lặng của máy.'**
  String get settingsPrefsGestSoundsHint;

  /// No description provided for @settingsPrefsGestLocked.
  ///
  /// In vi, this message translates to:
  /// **'Bị khóa theo vai trò'**
  String get settingsPrefsGestLocked;

  /// No description provided for @settingsPrefsGestReset.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại cử chỉ về mặc định'**
  String get settingsPrefsGestReset;

  /// No description provided for @settingsPrefsKeysTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phím tắt iPad'**
  String get settingsPrefsKeysTitle;

  /// No description provided for @settingsPrefsKeysLead.
  ///
  /// In vi, this message translates to:
  /// **'Dành cho iPad có bàn phím rời. Giữ phím ⌘ trong app để hệ điều hành hiện danh sách này bằng ngôn ngữ đang chọn.'**
  String get settingsPrefsKeysLead;

  /// No description provided for @settingsPrefsKeysTryHead.
  ///
  /// In vi, this message translates to:
  /// **'Thử phím tắt'**
  String get settingsPrefsKeysTryHead;

  /// No description provided for @settingsPrefsKeysTryHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhấn tổ hợp phím trên bàn phím (⌘ hoặc Ctrl), hoặc chạm bàn phím ảo bên dưới.'**
  String get settingsPrefsKeysTryHint;

  /// No description provided for @settingsPrefsKeysNeedMeta.
  ///
  /// In vi, this message translates to:
  /// **'Cần giữ ⌘ cùng phím này'**
  String get settingsPrefsKeysNeedMeta;

  /// No description provided for @settingsPrefsKeysNone.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có phím tắt này'**
  String get settingsPrefsKeysNone;

  /// No description provided for @settingsPrefsKeysNoPerm.
  ///
  /// In vi, this message translates to:
  /// **'Không có gì chạy: bạn chỉ có quyền xem hoặc bình luận'**
  String get settingsPrefsKeysNoPerm;

  /// No description provided for @settingsPrefsKeysOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — phím tắt vẫn chạy với mọi thao tác hỗ trợ ngoại tuyến'**
  String get settingsPrefsKeysOffline;

  /// No description provided for @settingsPrefsExportTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xuất dữ liệu'**
  String get settingsPrefsExportTitle;

  /// No description provided for @settingsPrefsExportNoPermTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ Chủ sở hữu mới xuất được dữ liệu'**
  String get settingsPrefsExportNoPermTitle;

  /// No description provided for @settingsPrefsExportBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại Cài đặt'**
  String get settingsPrefsExportBack;

  /// No description provided for @settingsPrefsExportIncludeHead.
  ///
  /// In vi, this message translates to:
  /// **'Bao gồm'**
  String get settingsPrefsExportIncludeHead;

  /// No description provided for @settingsPrefsExportNotes.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get settingsPrefsExportNotes;

  /// No description provided for @settingsPrefsExportEvents.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện'**
  String get settingsPrefsExportEvents;

  /// No description provided for @settingsPrefsExportAttach.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận và tệp đính kèm chưa đưa vào bản xuất này'**
  String get settingsPrefsExportAttach;

  /// No description provided for @settingsPrefsExportFormatHead.
  ///
  /// In vi, this message translates to:
  /// **'Định dạng'**
  String get settingsPrefsExportFormatHead;

  /// No description provided for @settingsPrefsExportReadable.
  ///
  /// In vi, this message translates to:
  /// **'Dễ đọc (khuyên dùng)'**
  String get settingsPrefsExportReadable;

  /// No description provided for @settingsPrefsExportReadableHint.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú dạng Markdown, lịch dạng .ics — mở được bằng mọi app.'**
  String get settingsPrefsExportReadableHint;

  /// No description provided for @settingsPrefsExportJson.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu thô (JSON)'**
  String get settingsPrefsExportJson;

  /// No description provided for @settingsPrefsExportJsonHint.
  ///
  /// In vi, this message translates to:
  /// **'Dành cho người muốn chuyển sang dịch vụ khác.'**
  String get settingsPrefsExportJsonHint;

  /// No description provided for @settingsPrefsExportBoth.
  ///
  /// In vi, this message translates to:
  /// **'Cả hai'**
  String get settingsPrefsExportBoth;

  /// No description provided for @settingsPrefsExportBothHint.
  ///
  /// In vi, this message translates to:
  /// **'Tệp lớn hơn.'**
  String get settingsPrefsExportBothHint;

  /// No description provided for @settingsPrefsExportLocked.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú đang khóa và ẩn xem trước sẽ không được đưa nội dung vào tệp.'**
  String get settingsPrefsExportLocked;

  /// No description provided for @settingsPrefsExportLog.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ nhận dữ liệu của không gian bạn làm chủ.'**
  String get settingsPrefsExportLog;

  /// No description provided for @settingsPrefsExportCreate.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tệp xuất'**
  String get settingsPrefsExportCreate;

  /// No description provided for @settingsPrefsExportOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — cần có mạng để tạo tệp xuất'**
  String get settingsPrefsExportOffline;

  /// No description provided for @settingsPrefsExportRunning.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo tệp…'**
  String get settingsPrefsExportRunning;

  /// No description provided for @settingsPrefsExportDoneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tệp xuất đã sẵn sàng'**
  String get settingsPrefsExportDoneTitle;

  /// No description provided for @settingsPrefsExportShare.
  ///
  /// In vi, this message translates to:
  /// **'Lưu hoặc chia sẻ'**
  String get settingsPrefsExportShare;

  /// No description provided for @settingsPrefsExportAgain.
  ///
  /// In vi, this message translates to:
  /// **'Xuất lại'**
  String get settingsPrefsExportAgain;

  /// No description provided for @settingsPrefsExportKeep.
  ///
  /// In vi, this message translates to:
  /// **'Tệp chỉ nằm trên máy bạn. Hãy cất ở nơi an toàn: trong đó có nội dung của cả team.'**
  String get settingsPrefsExportKeep;

  /// No description provided for @settingsPrefsExportError.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tệp bị gián đoạn. Chưa có dữ liệu nào bị đổi, hãy thử lại.'**
  String get settingsPrefsExportError;

  /// No description provided for @settingsPrefsExportRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get settingsPrefsExportRetry;

  /// No description provided for @settingsPrefsExportShared.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu hoặc chia sẻ tệp'**
  String get settingsPrefsExportShared;

  /// No description provided for @settingsPrefsExportNotShared.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu tệp'**
  String get settingsPrefsExportNotShared;

  /// No description provided for @settingsPrefsExportUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chia sẻ được tệp ở bản này.'**
  String get settingsPrefsExportUnavailable;

  /// No description provided for @settingsPrefsExportNothing.
  ///
  /// In vi, this message translates to:
  /// **'Hãy chọn ít nhất một mục để xuất'**
  String get settingsPrefsExportNothing;

  /// No description provided for @settingsPrefsLineCompact.
  ///
  /// In vi, this message translates to:
  /// **'Gọn'**
  String get settingsPrefsLineCompact;

  /// No description provided for @settingsPrefsLineComfortable.
  ///
  /// In vi, this message translates to:
  /// **'Vừa'**
  String get settingsPrefsLineComfortable;

  /// No description provided for @settingsPrefsLineSpacious.
  ///
  /// In vi, this message translates to:
  /// **'Thoáng'**
  String get settingsPrefsLineSpacious;

  /// No description provided for @settingsPrefsSwipeTrash.
  ///
  /// In vi, this message translates to:
  /// **'Xóa'**
  String get settingsPrefsSwipeTrash;

  /// No description provided for @settingsPrefsSwipePin.
  ///
  /// In vi, this message translates to:
  /// **'Ghim / bỏ ghim'**
  String get settingsPrefsSwipePin;

  /// No description provided for @settingsPrefsSwipeMove.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển thư mục'**
  String get settingsPrefsSwipeMove;

  /// No description provided for @settingsPrefsSwipeNone.
  ///
  /// In vi, this message translates to:
  /// **'Giữ nguyên'**
  String get settingsPrefsSwipeNone;

  /// No description provided for @settingsPrefsLongSelect.
  ///
  /// In vi, this message translates to:
  /// **'Chọn nhiều'**
  String get settingsPrefsLongSelect;

  /// No description provided for @settingsPrefsLongMenu.
  ///
  /// In vi, this message translates to:
  /// **'Mở menu'**
  String get settingsPrefsLongMenu;

  /// No description provided for @settingsPrefsLongPreview.
  ///
  /// In vi, this message translates to:
  /// **'Xem nhanh'**
  String get settingsPrefsLongPreview;

  /// No description provided for @settingsPrefsFabNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú mới'**
  String get settingsPrefsFabNote;

  /// No description provided for @settingsPrefsFabChecklist.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách việc'**
  String get settingsPrefsFabChecklist;

  /// No description provided for @settingsPrefsFabEvent.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện mới'**
  String get settingsPrefsFabEvent;

  /// No description provided for @settingsPrefsFabQuick.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhanh'**
  String get settingsPrefsFabQuick;

  /// No description provided for @settingsPrefsGroupNotes.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get settingsPrefsGroupNotes;

  /// No description provided for @settingsPrefsGroupCalendar.
  ///
  /// In vi, this message translates to:
  /// **'Lịch'**
  String get settingsPrefsGroupCalendar;

  /// No description provided for @settingsPrefsGroupEditing.
  ///
  /// In vi, this message translates to:
  /// **'Khi soạn ghi chú'**
  String get settingsPrefsGroupEditing;

  /// No description provided for @settingsPrefsGroupGeneral.
  ///
  /// In vi, this message translates to:
  /// **'Chung'**
  String get settingsPrefsGroupGeneral;

  /// No description provided for @settingsPrefsShortcutNameNew.
  ///
  /// In vi, this message translates to:
  /// **'Tạo ghi chú'**
  String get settingsPrefsShortcutNameNew;

  /// No description provided for @settingsPrefsShortcutResultNew.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo ghi chú mới'**
  String get settingsPrefsShortcutResultNew;

  /// No description provided for @settingsPrefsShortcutNameQuick.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú nhanh'**
  String get settingsPrefsShortcutNameQuick;

  /// No description provided for @settingsPrefsShortcutResultQuick.
  ///
  /// In vi, this message translates to:
  /// **'Mở ghi chú nhanh'**
  String get settingsPrefsShortcutResultQuick;

  /// No description provided for @settingsPrefsShortcutNameSearch.
  ///
  /// In vi, this message translates to:
  /// **'Tìm kiếm'**
  String get settingsPrefsShortcutNameSearch;

  /// No description provided for @settingsPrefsShortcutResultSearch.
  ///
  /// In vi, this message translates to:
  /// **'Mở tìm kiếm'**
  String get settingsPrefsShortcutResultSearch;

  /// No description provided for @settingsPrefsShortcutNameToday.
  ///
  /// In vi, this message translates to:
  /// **'Tới hôm nay'**
  String get settingsPrefsShortcutNameToday;

  /// No description provided for @settingsPrefsShortcutResultToday.
  ///
  /// In vi, this message translates to:
  /// **'Về hôm nay'**
  String get settingsPrefsShortcutResultToday;

  /// No description provided for @settingsPrefsShortcutNamePrev.
  ///
  /// In vi, this message translates to:
  /// **'Ngày hoặc tuần trước'**
  String get settingsPrefsShortcutNamePrev;

  /// No description provided for @settingsPrefsShortcutResultPrev.
  ///
  /// In vi, this message translates to:
  /// **'Lùi một ngày hoặc tuần'**
  String get settingsPrefsShortcutResultPrev;

  /// No description provided for @settingsPrefsShortcutNameNext.
  ///
  /// In vi, this message translates to:
  /// **'Ngày hoặc tuần sau'**
  String get settingsPrefsShortcutNameNext;

  /// No description provided for @settingsPrefsShortcutResultNext.
  ///
  /// In vi, this message translates to:
  /// **'Tiến một ngày hoặc tuần'**
  String get settingsPrefsShortcutResultNext;

  /// No description provided for @settingsPrefsShortcutNameViewDay.
  ///
  /// In vi, this message translates to:
  /// **'Xem theo ngày'**
  String get settingsPrefsShortcutNameViewDay;

  /// No description provided for @settingsPrefsShortcutResultViewDay.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển sang xem theo ngày'**
  String get settingsPrefsShortcutResultViewDay;

  /// No description provided for @settingsPrefsShortcutNameViewWeek.
  ///
  /// In vi, this message translates to:
  /// **'Xem theo tuần'**
  String get settingsPrefsShortcutNameViewWeek;

  /// No description provided for @settingsPrefsShortcutResultViewWeek.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển sang xem theo tuần'**
  String get settingsPrefsShortcutResultViewWeek;

  /// No description provided for @settingsPrefsShortcutNameViewMonth.
  ///
  /// In vi, this message translates to:
  /// **'Xem theo tháng'**
  String get settingsPrefsShortcutNameViewMonth;

  /// No description provided for @settingsPrefsShortcutResultViewMonth.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển sang xem theo tháng'**
  String get settingsPrefsShortcutResultViewMonth;

  /// No description provided for @settingsPrefsShortcutNameNewEvent.
  ///
  /// In vi, this message translates to:
  /// **'Tạo sự kiện'**
  String get settingsPrefsShortcutNameNewEvent;

  /// No description provided for @settingsPrefsShortcutResultNewEvent.
  ///
  /// In vi, this message translates to:
  /// **'Mở tạo sự kiện'**
  String get settingsPrefsShortcutResultNewEvent;

  /// No description provided for @settingsPrefsShortcutNameBold.
  ///
  /// In vi, this message translates to:
  /// **'Chữ đậm'**
  String get settingsPrefsShortcutNameBold;

  /// No description provided for @settingsPrefsShortcutResultBold.
  ///
  /// In vi, this message translates to:
  /// **'Đã bật chữ đậm'**
  String get settingsPrefsShortcutResultBold;

  /// No description provided for @settingsPrefsShortcutNameItalic.
  ///
  /// In vi, this message translates to:
  /// **'Chữ nghiêng'**
  String get settingsPrefsShortcutNameItalic;

  /// No description provided for @settingsPrefsShortcutResultItalic.
  ///
  /// In vi, this message translates to:
  /// **'Đã bật chữ nghiêng'**
  String get settingsPrefsShortcutResultItalic;

  /// No description provided for @settingsPrefsShortcutNameUnderline.
  ///
  /// In vi, this message translates to:
  /// **'Gạch chân'**
  String get settingsPrefsShortcutNameUnderline;

  /// No description provided for @settingsPrefsShortcutResultUnderline.
  ///
  /// In vi, this message translates to:
  /// **'Đã bật gạch chân'**
  String get settingsPrefsShortcutResultUnderline;

  /// No description provided for @settingsPrefsShortcutNameUndo.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get settingsPrefsShortcutNameUndo;

  /// No description provided for @settingsPrefsShortcutResultUndo.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tác'**
  String get settingsPrefsShortcutResultUndo;

  /// No description provided for @settingsPrefsShortcutNameRedo.
  ///
  /// In vi, this message translates to:
  /// **'Làm lại'**
  String get settingsPrefsShortcutNameRedo;

  /// No description provided for @settingsPrefsShortcutResultRedo.
  ///
  /// In vi, this message translates to:
  /// **'Đã làm lại'**
  String get settingsPrefsShortcutResultRedo;

  /// No description provided for @settingsPrefsShortcutNameSettings.
  ///
  /// In vi, this message translates to:
  /// **'Mở Cài đặt'**
  String get settingsPrefsShortcutNameSettings;

  /// No description provided for @settingsPrefsShortcutResultSettings.
  ///
  /// In vi, this message translates to:
  /// **'Mở Cài đặt'**
  String get settingsPrefsShortcutResultSettings;

  /// No description provided for @settingsPrefsShortcutNameBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get settingsPrefsShortcutNameBack;

  /// No description provided for @settingsPrefsShortcutResultBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại màn trước'**
  String get settingsPrefsShortcutResultBack;

  /// No description provided for @settingsPrefsExportNoPermText.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không phải Chủ sở hữu của {ws} nên không có lệnh Xuất dữ liệu.'**
  String settingsPrefsExportNoPermText(String ws);

  /// No description provided for @settingsPrefsExportLead.
  ///
  /// In vi, this message translates to:
  /// **'Tải về toàn bộ dữ liệu của {ws} ở dạng đọc được, để có bản của riêng bạn hoặc để rời đi khi cần.'**
  String settingsPrefsExportLead(String ws);

  /// No description provided for @settingsPrefsExportWorkspaceFallback.
  ///
  /// In vi, this message translates to:
  /// **'Không gian'**
  String get settingsPrefsExportWorkspaceFallback;

  /// No description provided for @releaseNote010Item1.
  ///
  /// In vi, this message translates to:
  /// **'Lịch ngày, tuần, tháng và danh sách; sự kiện lặp lại, kéo trên lưới để tạo hoặc dời giờ.'**
  String get releaseNote010Item1;

  /// No description provided for @releaseNote010Item2.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú có định dạng chữ, bảng và danh sách việc có hạn.'**
  String get releaseNote010Item2;

  /// No description provided for @releaseNote010Item3.
  ///
  /// In vi, this message translates to:
  /// **'Sắp xếp bằng thư mục, thẻ và ghim; tìm được cả khi gõ không dấu; có thùng rác.'**
  String get releaseNote010Item3;

  /// No description provided for @releaseNote010Item4.
  ///
  /// In vi, this message translates to:
  /// **'Nhận thông báo nhắc sự kiện và việc ngay trên máy.'**
  String get releaseNote010Item4;

  /// No description provided for @releaseNote010Item5.
  ///
  /// In vi, this message translates to:
  /// **'Khóa ứng dụng hoặc từng ghi chú, và xuất ghi chú ra tệp.'**
  String get releaseNote010Item5;

  /// No description provided for @releaseNote010Item6.
  ///
  /// In vi, this message translates to:
  /// **'Dùng được khi không có mạng: dữ liệu lưu ngay trên máy.'**
  String get releaseNote010Item6;

  /// No description provided for @releaseNote010Item7.
  ///
  /// In vi, this message translates to:
  /// **'Có tiếng Việt, tiếng Anh, tiếng Nhật; giao diện sáng, tối và chữ lớn.'**
  String get releaseNote010Item7;

  /// No description provided for @settingsLockTimeoutImmediately.
  ///
  /// In vi, this message translates to:
  /// **'Ngay lập tức'**
  String get settingsLockTimeoutImmediately;

  /// No description provided for @settingsLockTimeoutOneMinute.
  ///
  /// In vi, this message translates to:
  /// **'Sau 1 phút'**
  String get settingsLockTimeoutOneMinute;

  /// No description provided for @settingsLockTimeoutFiveMinutes.
  ///
  /// In vi, this message translates to:
  /// **'Sau 5 phút'**
  String get settingsLockTimeoutFiveMinutes;

  /// No description provided for @settingsLockTimeoutFifteenMinutes.
  ///
  /// In vi, this message translates to:
  /// **'Sau 15 phút'**
  String get settingsLockTimeoutFifteenMinutes;

  /// No description provided for @wsAdminBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get wsAdminBack;

  /// No description provided for @wsAdminNeedNet.
  ///
  /// In vi, this message translates to:
  /// **'Cần có mạng để thực hiện thao tác này'**
  String get wsAdminNeedNet;

  /// No description provided for @wsAdminUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Tính năng này chưa khả dụng ở bản này'**
  String get wsAdminUnavailable;

  /// No description provided for @wsAdminCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get wsAdminCancel;

  /// No description provided for @wsAdminSettingsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt không gian làm việc'**
  String get wsAdminSettingsTitle;

  /// No description provided for @wsAdminOfflineSettings.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — chưa thể đổi tên hay màu'**
  String get wsAdminOfflineSettings;

  /// No description provided for @wsAdminNameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên không gian làm việc'**
  String get wsAdminNameLabel;

  /// No description provided for @wsAdminColorLabel.
  ///
  /// In vi, this message translates to:
  /// **'Màu'**
  String get wsAdminColorLabel;

  /// No description provided for @wsAdminOnlyAdminEdits.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ Chủ sở hữu và Quản trị viên đổi được tên và màu.'**
  String get wsAdminOnlyAdminEdits;

  /// No description provided for @wsAdminSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thay đổi'**
  String get wsAdminSave;

  /// No description provided for @wsAdminSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu'**
  String get wsAdminSaved;

  /// No description provided for @wsAdminPeople.
  ///
  /// In vi, this message translates to:
  /// **'Mọi người'**
  String get wsAdminPeople;

  /// No description provided for @wsAdminMembers.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên'**
  String get wsAdminMembers;

  /// No description provided for @wsAdminInviteLinks.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết mời'**
  String get wsAdminInviteLinks;

  /// No description provided for @wsAdminInviteLinksSub.
  ///
  /// In vi, this message translates to:
  /// **'Hạn dùng, thu hồi'**
  String get wsAdminInviteLinksSub;

  /// No description provided for @wsAdminRolesRow.
  ///
  /// In vi, this message translates to:
  /// **'Vai trò và quyền'**
  String get wsAdminRolesRow;

  /// No description provided for @wsAdminRolesSub.
  ///
  /// In vi, this message translates to:
  /// **'Ai làm được gì'**
  String get wsAdminRolesSub;

  /// No description provided for @wsAdminData.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu'**
  String get wsAdminData;

  /// No description provided for @wsAdminExport.
  ///
  /// In vi, this message translates to:
  /// **'Xuất dữ liệu'**
  String get wsAdminExport;

  /// No description provided for @wsAdminExportSub.
  ///
  /// In vi, this message translates to:
  /// **'Tải bản sao ghi chú'**
  String get wsAdminExportSub;

  /// No description provided for @wsAdminLeaveMemberSub.
  ///
  /// In vi, this message translates to:
  /// **'Rời khỏi không gian này'**
  String get wsAdminLeaveMemberSub;

  /// No description provided for @wsAdminOwnership.
  ///
  /// In vi, this message translates to:
  /// **'Quyền sở hữu'**
  String get wsAdminOwnership;

  /// No description provided for @wsAdminTransfer.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển quyền chủ sở hữu'**
  String get wsAdminTransfer;

  /// No description provided for @wsAdminTransferSub.
  ///
  /// In vi, this message translates to:
  /// **'Bạn trở thành Quản trị viên'**
  String get wsAdminTransferSub;

  /// No description provided for @wsAdminLeave.
  ///
  /// In vi, this message translates to:
  /// **'Rời khỏi'**
  String get wsAdminLeave;

  /// No description provided for @wsAdminLeaveSub.
  ///
  /// In vi, this message translates to:
  /// **'Cần chuyển quyền trước'**
  String get wsAdminLeaveSub;

  /// No description provided for @wsAdminDeleteWs.
  ///
  /// In vi, this message translates to:
  /// **'Xóa không gian làm việc'**
  String get wsAdminDeleteWs;

  /// No description provided for @wsAdminDeleteSub.
  ///
  /// In vi, this message translates to:
  /// **'Cần gõ tên để xác nhận'**
  String get wsAdminDeleteSub;

  /// No description provided for @wsAdminNoOwnerRows.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có mục chuyển quyền hay xóa vì chỉ Chủ sở hữu mới có.'**
  String get wsAdminNoOwnerRows;

  /// No description provided for @wsAdminNoOwnerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không gian này đang gặp lỗi quyền sở hữu'**
  String get wsAdminNoOwnerTitle;

  /// No description provided for @wsAdminNoOwnerText.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy chủ sở hữu của không gian này. Đây là lỗi bất thường, không phải trạng thái bình thường của app. Bạn vẫn xem được nội dung theo quyền hiện có. Hãy liên hệ hỗ trợ để được khôi phục; app không cho phép tự nhận quyền chủ sở hữu.'**
  String get wsAdminNoOwnerText;

  /// No description provided for @wsAdminContactSupport.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ hỗ trợ'**
  String get wsAdminContactSupport;

  /// No description provided for @wsAdminViewMembersReadOnly.
  ///
  /// In vi, this message translates to:
  /// **'Xem thành viên (chỉ đọc)'**
  String get wsAdminViewMembersReadOnly;

  /// No description provided for @wsAdminSwitchWs.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển không gian làm việc'**
  String get wsAdminSwitchWs;

  /// No description provided for @wsAdminLoadErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được không gian'**
  String get wsAdminLoadErrorTitle;

  /// No description provided for @wsAdminRolesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Vai trò và quyền'**
  String get wsAdminRolesTitle;

  /// No description provided for @wsAdminRolesIntro.
  ///
  /// In vi, this message translates to:
  /// **'Chạm một vai trò để xem họ làm được gì. Vai trò cao có đủ quyền của vai trò thấp.'**
  String get wsAdminRolesIntro;

  /// No description provided for @wsAdminYes.
  ///
  /// In vi, this message translates to:
  /// **'Có'**
  String get wsAdminYes;

  /// No description provided for @wsAdminConditional.
  ///
  /// In vi, this message translates to:
  /// **'Có điều kiện'**
  String get wsAdminConditional;

  /// No description provided for @wsAdminNo.
  ///
  /// In vi, this message translates to:
  /// **'Không'**
  String get wsAdminNo;

  /// No description provided for @wsAdminLegend.
  ///
  /// In vi, this message translates to:
  /// **'Có · Có điều kiện (chạm dòng để xem) · Không'**
  String get wsAdminLegend;

  /// No description provided for @wsAdminMemberTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên'**
  String get wsAdminMemberTitle;

  /// No description provided for @wsAdminRoleSection.
  ///
  /// In vi, this message translates to:
  /// **'Vai trò'**
  String get wsAdminRoleSection;

  /// No description provided for @wsAdminChangeRole.
  ///
  /// In vi, this message translates to:
  /// **'Đổi vai trò'**
  String get wsAdminChangeRole;

  /// No description provided for @wsAdminDangerZone.
  ///
  /// In vi, this message translates to:
  /// **'Vùng cần cẩn thận'**
  String get wsAdminDangerZone;

  /// No description provided for @wsAdminKeepNotes.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú họ đã tạo vẫn ở lại cho team.'**
  String get wsAdminKeepNotes;

  /// No description provided for @wsAdminRemoveMember.
  ///
  /// In vi, this message translates to:
  /// **'Xóa thành viên'**
  String get wsAdminRemoveMember;

  /// No description provided for @wsAdminMine.
  ///
  /// In vi, this message translates to:
  /// **'Của bạn'**
  String get wsAdminMine;

  /// No description provided for @wsAdminUndo.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get wsAdminUndo;

  /// No description provided for @wsAdminOfflineMember.
  ///
  /// In vi, this message translates to:
  /// **'Cần có mạng — đổi vai trò và xóa là thay đổi quyền'**
  String get wsAdminOfflineMember;

  /// No description provided for @wsAdminMemberGone.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên này không còn trong không gian làm việc'**
  String get wsAdminMemberGone;

  /// No description provided for @wsAdminLastOwnerCannot.
  ///
  /// In vi, this message translates to:
  /// **'Chủ sở hữu không xóa được qua đây. Dùng “Chuyển quyền chủ sở hữu”.'**
  String get wsAdminLastOwnerCannot;

  /// No description provided for @wsAdminYouCannotChangeSelf.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không thể đổi vai trò của chính mình'**
  String get wsAdminYouCannotChangeSelf;

  /// No description provided for @wsAdminSwitcherTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển không gian làm việc'**
  String get wsAdminSwitcherTitle;

  /// No description provided for @wsAdminSwitcherOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — chỉ mở được mục đã tải trước'**
  String get wsAdminSwitcherOffline;

  /// No description provided for @wsAdminSingle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn mới ở một nơi. Tạo thêm hoặc tham gia bằng lời mời.'**
  String get wsAdminSingle;

  /// No description provided for @wsAdminCreate.
  ///
  /// In vi, this message translates to:
  /// **'Tạo mới'**
  String get wsAdminCreate;

  /// No description provided for @wsAdminHaveInvite.
  ///
  /// In vi, this message translates to:
  /// **'Có lời mời'**
  String get wsAdminHaveInvite;

  /// No description provided for @wsAdminCurrent.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở'**
  String get wsAdminCurrent;

  /// No description provided for @membersPageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên'**
  String get membersPageTitle;

  /// No description provided for @membersPageBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get membersPageBack;

  /// No description provided for @membersPageRolesTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Vai trò và quyền'**
  String get membersPageRolesTooltip;

  /// No description provided for @membersPageOfflineBanner.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — đây là bản đã tải gần nhất, có thể đã cũ'**
  String get membersPageOfflineBanner;

  /// No description provided for @membersPageSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm tên hoặc email'**
  String get membersPageSearchHint;

  /// No description provided for @membersPageSearchHintName.
  ///
  /// In vi, this message translates to:
  /// **'Tìm tên'**
  String get membersPageSearchHintName;

  /// No description provided for @membersPageAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get membersPageAll;

  /// No description provided for @membersPagePending.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ phản hồi'**
  String get membersPagePending;

  /// No description provided for @membersPageMe.
  ///
  /// In vi, this message translates to:
  /// **'Bạn'**
  String get membersPageMe;

  /// No description provided for @membersPageInvite.
  ///
  /// In vi, this message translates to:
  /// **'Mời'**
  String get membersPageInvite;

  /// No description provided for @membersPageNeedNet.
  ///
  /// In vi, this message translates to:
  /// **'Cần có mạng để thực hiện thao tác này'**
  String get membersPageNeedNet;

  /// No description provided for @membersPageNoResultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy ai'**
  String get membersPageNoResultTitle;

  /// No description provided for @membersPageNoResultText.
  ///
  /// In vi, this message translates to:
  /// **'Thử tên khác hoặc bỏ lọc vai trò.'**
  String get membersPageNoResultText;

  /// No description provided for @membersPageAloneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mới có mình bạn'**
  String get membersPageAloneTitle;

  /// No description provided for @membersPageAloneSoloText.
  ///
  /// In vi, this message translates to:
  /// **'Không gian này chỉ dành cho bạn. Để làm việc cùng người khác, hãy dùng không gian chung (cần đăng nhập).'**
  String get membersPageAloneSoloText;

  /// No description provided for @membersPageAloneText.
  ///
  /// In vi, this message translates to:
  /// **'Mời đồng đội để cùng xem và sửa ghi chú.'**
  String get membersPageAloneText;

  /// No description provided for @membersPageErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được thành viên'**
  String get membersPageErrorTitle;

  /// No description provided for @membersPageRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get membersPageRetry;

  /// No description provided for @membersPageLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải thành viên'**
  String get membersPageLoading;

  /// No description provided for @membersPageCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get membersPageCancel;

  /// No description provided for @membersPageSaveRole.
  ///
  /// In vi, this message translates to:
  /// **'Lưu vai trò'**
  String get membersPageSaveRole;

  /// No description provided for @membersPageUndo.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get membersPageUndo;

  /// No description provided for @membersPageLockOwner.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ chuyển được bằng “Chuyển quyền chủ sở hữu”'**
  String get membersPageLockOwner;

  /// No description provided for @membersPageLockAdmin.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ Chủ sở hữu mới cấp Quản trị viên'**
  String get membersPageLockAdmin;

  /// No description provided for @membersPageCapView.
  ///
  /// In vi, this message translates to:
  /// **'Xem'**
  String get membersPageCapView;

  /// No description provided for @membersPageCapComment.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận'**
  String get membersPageCapComment;

  /// No description provided for @membersPageCapEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa nội dung'**
  String get membersPageCapEdit;

  /// No description provided for @membersPageCapManage.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý thành viên'**
  String get membersPageCapManage;

  /// No description provided for @sheetCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get sheetCancel;

  /// No description provided for @sheetClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get sheetClose;

  /// No description provided for @sheetDone.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get sheetDone;

  /// No description provided for @sheetAssignTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giao việc'**
  String get sheetAssignTitle;

  /// No description provided for @sheetAssignTo.
  ///
  /// In vi, this message translates to:
  /// **'Giao cho'**
  String get sheetAssignTo;

  /// No description provided for @sheetAssignNone.
  ///
  /// In vi, this message translates to:
  /// **'Chưa giao'**
  String get sheetAssignNone;

  /// No description provided for @sheetAssignDue.
  ///
  /// In vi, this message translates to:
  /// **'Hạn (hiện trên lịch)'**
  String get sheetAssignDue;

  /// No description provided for @sheetAssignToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get sheetAssignToday;

  /// No description provided for @sheetAssignTomorrow.
  ///
  /// In vi, this message translates to:
  /// **'Ngày mai'**
  String get sheetAssignTomorrow;

  /// No description provided for @sheetAssignNextWeek.
  ///
  /// In vi, this message translates to:
  /// **'Tuần sau'**
  String get sheetAssignNextWeek;

  /// No description provided for @sheetAssignTime.
  ///
  /// In vi, this message translates to:
  /// **'Đặt giờ'**
  String get sheetAssignTime;

  /// No description provided for @sheetRemindTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc việc'**
  String get sheetRemindTitle;

  /// No description provided for @sheetRemindNone.
  ///
  /// In vi, this message translates to:
  /// **'Không nhắc'**
  String get sheetRemindNone;

  /// No description provided for @sheetRemindAtDue.
  ///
  /// In vi, this message translates to:
  /// **'Đúng hạn'**
  String get sheetRemindAtDue;

  /// No description provided for @sheetRemind15.
  ///
  /// In vi, this message translates to:
  /// **'Trước 15 phút'**
  String get sheetRemind15;

  /// No description provided for @sheetRemind60.
  ///
  /// In vi, this message translates to:
  /// **'Trước 1 giờ'**
  String get sheetRemind60;

  /// No description provided for @sheetRemindNote.
  ///
  /// In vi, this message translates to:
  /// **'Việc có hạn tự hiện trong Việc đến hạn của Lịch. Việc chỉ có ngày nhắc lúc 09:00.'**
  String get sheetRemindNote;

  /// No description provided for @sheetAssignLocked.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem hoặc bình luận nên không đổi được người được giao, hạn hay trạng thái.'**
  String get sheetAssignLocked;

  /// No description provided for @wsAdminRemoveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa {name} khỏi không gian?'**
  String wsAdminRemoveTitle(String name);

  /// No description provided for @wsAdminRemoveText.
  ///
  /// In vi, this message translates to:
  /// **'{name} sẽ không còn xem được không gian này. Ghi chú họ đã tạo vẫn ở lại cho team.'**
  String wsAdminRemoveText(String name);

  /// No description provided for @wsAdminRemoved.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa {name}'**
  String wsAdminRemoved(String name);

  /// No description provided for @wsAdminUnread.
  ///
  /// In vi, this message translates to:
  /// **'{n} chưa đọc'**
  String wsAdminUnread(int n);

  /// No description provided for @wsAdminUnreadMore.
  ///
  /// In vi, this message translates to:
  /// **'99+ chưa đọc'**
  String get wsAdminUnreadMore;

  /// No description provided for @wsAdminRemovedFrom.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã bị gỡ khỏi “{name}”'**
  String wsAdminRemovedFrom(String name);

  /// No description provided for @wsAdminRoleOf.
  ///
  /// In vi, this message translates to:
  /// **'Vai trò của {name}'**
  String wsAdminRoleOf(String name);

  /// No description provided for @wsAdminErrForbidden.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền thực hiện thao tác này'**
  String get wsAdminErrForbidden;

  /// No description provided for @wsAdminErrEmptyName.
  ///
  /// In vi, this message translates to:
  /// **'Hãy nhập tên không gian'**
  String get wsAdminErrEmptyName;

  /// No description provided for @wsAdminErrNameTooLong.
  ///
  /// In vi, this message translates to:
  /// **'Tên dài quá {max} ký tự'**
  String wsAdminErrNameTooLong(int max);

  /// No description provided for @wsAdminErrNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy không gian này'**
  String get wsAdminErrNotFound;

  /// No description provided for @wsAdminErrRemoved.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã bị gỡ khỏi không gian này'**
  String get wsAdminErrRemoved;

  /// No description provided for @wsAdminErrOwnerMustTransfer.
  ///
  /// In vi, this message translates to:
  /// **'Hãy chuyển quyền Chủ sở hữu cho người khác trước khi rời'**
  String get wsAdminErrOwnerMustTransfer;

  /// No description provided for @wsAdminErrOnlyMember.
  ///
  /// In vi, this message translates to:
  /// **'Bạn là thành viên duy nhất. Muốn bỏ không gian này, hãy xóa nó'**
  String get wsAdminErrOnlyMember;

  /// No description provided for @wsAdminErrNotMember.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không còn là thành viên của không gian này'**
  String get wsAdminErrNotMember;

  /// No description provided for @wsAdminErrNameMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Tên bạn gõ chưa khớp với tên không gian'**
  String get wsAdminErrNameMismatch;

  /// No description provided for @wsAdminErrInvalidTarget.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận phải đang là thành viên khác của không gian này'**
  String get wsAdminErrInvalidTarget;

  /// No description provided for @wsAdminErrUndoExpired.
  ///
  /// In vi, this message translates to:
  /// **'Đã quá hạn hoàn tác'**
  String get wsAdminErrUndoExpired;

  /// No description provided for @wsAdminErrPendingDeletion.
  ///
  /// In vi, this message translates to:
  /// **'Không gian đang chờ xóa. Hãy hoàn tác việc xóa trước'**
  String get wsAdminErrPendingDeletion;

  /// No description provided for @wsAdminErrRecentLogin.
  ///
  /// In vi, this message translates to:
  /// **'Vì an toàn, cần xác minh lại đăng nhập trước khi làm việc này'**
  String get wsAdminErrRecentLogin;

  /// No description provided for @wsAdminErrLimit.
  ///
  /// In vi, this message translates to:
  /// **'Đã đạt giới hạn của gói miễn phí'**
  String get wsAdminErrLimit;

  /// No description provided for @errWorkspacePendingDeletion.
  ///
  /// In vi, this message translates to:
  /// **'Không gian đang chờ xóa nên chưa đổi thành viên được.'**
  String get errWorkspacePendingDeletion;

  /// No description provided for @wsAdminCreateTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo không gian chung'**
  String get wsAdminCreateTitle;

  /// No description provided for @wsAdminCreateName.
  ///
  /// In vi, this message translates to:
  /// **'Tên không gian'**
  String get wsAdminCreateName;

  /// No description provided for @membersPageNoName.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đặt tên'**
  String get membersPageNoName;

  /// No description provided for @membersPageCount.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên · {n}'**
  String membersPageCount(int n);

  /// No description provided for @membersPageRoleFor.
  ///
  /// In vi, this message translates to:
  /// **'Vai trò của {name}'**
  String membersPageRoleFor(String name);

  /// No description provided for @membersPageChangeRoleOf.
  ///
  /// In vi, this message translates to:
  /// **'Đổi vai trò của {name}'**
  String membersPageChangeRoleOf(String name);

  /// No description provided for @membersPageRoleChanged.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi {name} thành {role}'**
  String membersPageRoleChanged(String name, String role);

  /// No description provided for @membersPageViewerWarn.
  ///
  /// In vi, this message translates to:
  /// **'Nếu đang mở ghi chú, {name} sẽ chuyển sang chỉ đọc nhưng không mất chữ đã gõ.'**
  String membersPageViewerWarn(String name);

  /// No description provided for @membersPageSentNow.
  ///
  /// In vi, this message translates to:
  /// **'Gửi vừa xong'**
  String get membersPageSentNow;

  /// No description provided for @membersPageSentMinutes.
  ///
  /// In vi, this message translates to:
  /// **'Gửi {n} phút trước'**
  String membersPageSentMinutes(int n);

  /// No description provided for @membersPageSentHours.
  ///
  /// In vi, this message translates to:
  /// **'Gửi {n} giờ trước'**
  String membersPageSentHours(int n);

  /// No description provided for @membersPageSentYesterday.
  ///
  /// In vi, this message translates to:
  /// **'Gửi hôm qua'**
  String get membersPageSentYesterday;

  /// No description provided for @membersPageSentDays.
  ///
  /// In vi, this message translates to:
  /// **'Gửi {n} ngày trước'**
  String membersPageSentDays(int n);

  /// No description provided for @trashPurge.
  ///
  /// In vi, this message translates to:
  /// **'Xóa vĩnh viễn'**
  String get trashPurge;

  /// No description provided for @trashCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get trashCancel;

  /// No description provided for @trashUndo.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get trashUndo;

  /// No description provided for @trashPurgeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa vĩnh viễn “{title}”?'**
  String trashPurgeTitle(String title);

  /// No description provided for @trashPurgeText.
  ///
  /// In vi, this message translates to:
  /// **'Không thể khôi phục sau khi xóa.'**
  String get trashPurgeText;

  /// No description provided for @trashEmptyConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dọn thùng rác ({n})?'**
  String trashEmptyConfirmTitle(int n);

  /// No description provided for @trashEmptyConfirmText.
  ///
  /// In vi, this message translates to:
  /// **'Toàn bộ ghi chú trong thùng rác sẽ bị xóa vĩnh viễn, không thể khôi phục.'**
  String get trashEmptyConfirmText;

  /// No description provided for @trashErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được thùng rác'**
  String get trashErrorTitle;

  /// No description provided for @trashErrorText.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại khi có mạng.'**
  String get trashErrorText;

  /// No description provided for @trashRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get trashRetry;

  /// No description provided for @trashEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thùng rác trống'**
  String get trashEmptyTitle;

  /// No description provided for @trashEmptyText.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú bạn xóa sẽ nằm ở đây 30 ngày trước khi mất hẳn.'**
  String get trashEmptyText;

  /// No description provided for @trashEmptyAction.
  ///
  /// In vi, this message translates to:
  /// **'Về danh sách ghi chú'**
  String get trashEmptyAction;

  /// No description provided for @trashEmptyAll.
  ///
  /// In vi, this message translates to:
  /// **'Dọn thùng rác'**
  String get trashEmptyAll;

  /// No description provided for @trashEmptyAllCount.
  ///
  /// In vi, this message translates to:
  /// **'Dọn thùng rác ({n})'**
  String trashEmptyAllCount(int n);

  /// No description provided for @trashBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get trashBack;

  /// No description provided for @trashTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thùng rác'**
  String get trashTitle;

  /// No description provided for @trashRestoreAll.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục tất cả'**
  String get trashRestoreAll;

  /// No description provided for @trashOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — khôi phục được; xóa vĩnh viễn cần mạng'**
  String get trashOffline;

  /// No description provided for @trashRetention.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú ở đây được giữ 30 ngày rồi tự xóa hẳn.'**
  String get trashRetention;

  /// No description provided for @trashViewOnly.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem: đọc được nhưng không khôi phục hay xóa.'**
  String get trashViewOnly;

  /// No description provided for @trashExpiresTomorrow.
  ///
  /// In vi, this message translates to:
  /// **'Hết hạn ngày mai'**
  String get trashExpiresTomorrow;

  /// No description provided for @trashDaysLeft.
  ///
  /// In vi, this message translates to:
  /// **'Còn {n} ngày'**
  String trashDaysLeft(int n);

  /// No description provided for @trashDeletedBy.
  ///
  /// In vi, this message translates to:
  /// **'{name} đã xóa · {when}'**
  String trashDeletedBy(String name, String when);

  /// No description provided for @trashToday.
  ///
  /// In vi, this message translates to:
  /// **'hôm nay'**
  String get trashToday;

  /// No description provided for @trashDaysAgo.
  ///
  /// In vi, this message translates to:
  /// **'{n} ngày trước'**
  String trashDaysAgo(int n);

  /// No description provided for @trashFolderGone.
  ///
  /// In vi, this message translates to:
  /// **' · Thư mục cũ (đã xóa)'**
  String get trashFolderGone;

  /// No description provided for @trashRestore.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục'**
  String get trashRestore;

  /// No description provided for @trashRestoredMany.
  ///
  /// In vi, this message translates to:
  /// **'Đã khôi phục {n} ghi chú'**
  String trashRestoredMany(int n);

  /// No description provided for @trashRestoredOne.
  ///
  /// In vi, this message translates to:
  /// **'Đã khôi phục về {where}{gone} cùng lịch sử phiên bản'**
  String trashRestoredOne(String where, String gone);

  /// No description provided for @trashRestoredMain.
  ///
  /// In vi, this message translates to:
  /// **'danh sách chính'**
  String get trashRestoredMain;

  /// No description provided for @trashRestoredGone.
  ///
  /// In vi, this message translates to:
  /// **' (thư mục cũ đã mất)'**
  String get trashRestoredGone;

  /// No description provided for @searchNoPermTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa có quyền tìm kiếm'**
  String get searchNoPermTitle;

  /// No description provided for @searchNoPermText.
  ///
  /// In vi, this message translates to:
  /// **'Quản trị viên chưa cho phép vai trò của bạn tìm trong không gian này.'**
  String get searchNoPermText;

  /// No description provided for @searchErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tìm được lúc này'**
  String get searchErrorTitle;

  /// No description provided for @searchErrorText.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu đã lưu trên máy vẫn dùng được. Thử lại khi có mạng.'**
  String get searchErrorText;

  /// No description provided for @searchRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get searchRetry;

  /// No description provided for @searchEventsEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tìm sự kiện'**
  String get searchEventsEmptyTitle;

  /// No description provided for @searchEventsEmptyText.
  ///
  /// In vi, this message translates to:
  /// **'Gõ tên sự kiện hoặc địa điểm để tìm trong lịch của không gian này.'**
  String get searchEventsEmptyText;

  /// No description provided for @searchEventsNoResultText.
  ///
  /// In vi, this message translates to:
  /// **'Thử từ khóa khác hoặc bỏ dấu. Chỉ tìm trong các sự kiện đã tải về máy.'**
  String get searchEventsNoResultText;

  /// No description provided for @searchNoResultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có kết quả cho “{q}”'**
  String searchNoResultTitle(String q);

  /// No description provided for @searchEmptyAllTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ghi chú nào'**
  String get searchEmptyAllTitle;

  /// No description provided for @searchEmptyAllText.
  ///
  /// In vi, this message translates to:
  /// **'Thử bỏ bộ lọc thư mục hoặc thẻ.'**
  String get searchEmptyAllText;

  /// No description provided for @searchNoResultText.
  ///
  /// In vi, this message translates to:
  /// **'Thử từ khóa khác, bỏ dấu hoặc bỏ bớt bộ lọc.'**
  String get searchNoResultText;

  /// No description provided for @searchAllNotes.
  ///
  /// In vi, this message translates to:
  /// **'TẤT CẢ GHI CHÚ'**
  String get searchAllNotes;

  /// No description provided for @searchResultCount.
  ///
  /// In vi, this message translates to:
  /// **'{n} KẾT QUẢ'**
  String searchResultCount(int n);

  /// No description provided for @searchBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get searchBack;

  /// No description provided for @searchTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tìm kiếm'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm ghi chú và sự kiện…'**
  String get searchHint;

  /// No description provided for @searchClearQuery.
  ///
  /// In vi, this message translates to:
  /// **'Xóa từ khóa'**
  String get searchClearQuery;

  /// No description provided for @searchOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — tìm trong ghi chú và sự kiện đã lưu trên máy này'**
  String get searchOffline;

  /// No description provided for @searchTabNotes.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get searchTabNotes;

  /// No description provided for @searchTabEvents.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện'**
  String get searchTabEvents;

  /// No description provided for @searchFilterAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get searchFilterAll;

  /// No description provided for @searchFilterCalendar.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ lịch'**
  String get searchFilterCalendar;

  /// No description provided for @searchRecent.
  ///
  /// In vi, this message translates to:
  /// **'TÌM GẦN ĐÂY'**
  String get searchRecent;

  /// No description provided for @searchClearHistory.
  ///
  /// In vi, this message translates to:
  /// **'Xóa lịch sử tìm'**
  String get searchClearHistory;

  /// No description provided for @searchClear.
  ///
  /// In vi, this message translates to:
  /// **'Xóa'**
  String get searchClear;

  /// No description provided for @searchTryNow.
  ///
  /// In vi, this message translates to:
  /// **'THỬ NGAY'**
  String get searchTryNow;

  /// No description provided for @searchTry0Query.
  ///
  /// In vi, this message translates to:
  /// **'hop nhom'**
  String get searchTry0Query;

  /// No description provided for @searchTry0Hint.
  ///
  /// In vi, this message translates to:
  /// **'Không dấu vẫn ra “Họp nhóm”'**
  String get searchTry0Hint;

  /// No description provided for @searchTry1Query.
  ///
  /// In vi, this message translates to:
  /// **'họp nhóm'**
  String get searchTry1Query;

  /// No description provided for @searchTry1Hint.
  ///
  /// In vi, this message translates to:
  /// **'Có dấu cũng khớp bản viết không dấu'**
  String get searchTry1Hint;

  /// No description provided for @searchTry2Query.
  ///
  /// In vi, this message translates to:
  /// **'議事録'**
  String get searchTry2Query;

  /// No description provided for @searchTry2Hint.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Nhật: khớp chuỗi con'**
  String get searchTry2Hint;

  /// No description provided for @searchTry3Query.
  ///
  /// In vi, this message translates to:
  /// **'ke hoach 15/12'**
  String get searchTry3Query;

  /// No description provided for @searchTry3Hint.
  ///
  /// In vi, this message translates to:
  /// **'Nhiều từ: ghi chú chứa đủ cả hai'**
  String get searchTry3Hint;

  /// No description provided for @searchPrivacyScope.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ tìm trong ghi chú bạn có quyền xem ở {workspace}.'**
  String searchPrivacyScope(String workspace);

  /// No description provided for @searchRecentRemove.
  ///
  /// In vi, this message translates to:
  /// **'Xóa “{q}” khỏi lịch sử tìm'**
  String searchRecentRemove(String q);

  /// No description provided for @searchFoldedMatch.
  ///
  /// In vi, this message translates to:
  /// **' · đã bỏ dấu'**
  String get searchFoldedMatch;

  /// No description provided for @tagsCreated.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo thẻ #{name}'**
  String tagsCreated(String name);

  /// No description provided for @tagsPickColor.
  ///
  /// In vi, this message translates to:
  /// **'Chọn màu'**
  String get tagsPickColor;

  /// No description provided for @tagsMerged.
  ///
  /// In vi, this message translates to:
  /// **'Đã gộp #{from} vào #{into}'**
  String tagsMerged(String from, String into);

  /// No description provided for @tagsDeleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa thẻ #{name}'**
  String tagsDeleted(String name);

  /// No description provided for @tagsSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu thẻ'**
  String get tagsSaved;

  /// No description provided for @tagsErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được thẻ'**
  String get tagsErrorTitle;

  /// No description provided for @tagsErrorText.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại khi có mạng.'**
  String get tagsErrorText;

  /// No description provided for @tagsRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get tagsRetry;

  /// No description provided for @tagsEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thẻ nào'**
  String get tagsEmptyTitle;

  /// No description provided for @tagsEmptyText.
  ///
  /// In vi, this message translates to:
  /// **'Gõ tên vào ô phía trên để tạo thẻ đầu tiên, rồi gắn vào ghi chú.'**
  String get tagsEmptyText;

  /// No description provided for @tagsNoMatchTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có thẻ khớp'**
  String get tagsNoMatchTitle;

  /// No description provided for @tagsNoMatchCreate.
  ///
  /// In vi, this message translates to:
  /// **'Chạm nút phía trên để tạo thẻ mới.'**
  String get tagsNoMatchCreate;

  /// No description provided for @tagsNoMatchOther.
  ///
  /// In vi, this message translates to:
  /// **'Thử từ khóa khác.'**
  String get tagsNoMatchOther;

  /// No description provided for @tagsBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get tagsBack;

  /// No description provided for @tagsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thẻ'**
  String get tagsTitle;

  /// No description provided for @tagsOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — thay đổi thẻ sẽ đồng bộ khi có mạng'**
  String get tagsOffline;

  /// No description provided for @tagsSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm hoặc tạo thẻ…'**
  String get tagsSearchHint;

  /// No description provided for @tagsCreateTag.
  ///
  /// In vi, this message translates to:
  /// **'Tạo thẻ #{q}'**
  String tagsCreateTag(String q);

  /// No description provided for @tagsViewOnlyNote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn xem và lọc theo thẻ được, nhưng không thêm hay bỏ thẻ.'**
  String get tagsViewOnlyNote;

  /// No description provided for @tagsViewList.
  ///
  /// In vi, this message translates to:
  /// **'Dạng danh sách'**
  String get tagsViewList;

  /// No description provided for @tagsViewCloud.
  ///
  /// In vi, this message translates to:
  /// **'Dạng đám mây'**
  String get tagsViewCloud;

  /// No description provided for @tagsCountLabel.
  ///
  /// In vi, this message translates to:
  /// **'#{name}, {count} ghi chú'**
  String tagsCountLabel(String name, int count);

  /// No description provided for @tagsEditLabel.
  ///
  /// In vi, this message translates to:
  /// **'Sửa thẻ #{name}'**
  String tagsEditLabel(String name);

  /// No description provided for @tagsMore.
  ///
  /// In vi, this message translates to:
  /// **'… và {n} ghi chú khác'**
  String tagsMore(int n);

  /// No description provided for @tagsFilterBy.
  ///
  /// In vi, this message translates to:
  /// **'Lọc danh sách theo #{name}'**
  String tagsFilterBy(String name);

  /// No description provided for @tagsCloudHint.
  ///
  /// In vi, this message translates to:
  /// **'Thẻ càng dùng nhiều càng lớn. Chạm để lọc danh sách.'**
  String get tagsCloudHint;

  /// No description provided for @tagsEditTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sửa thẻ'**
  String get tagsEditTitle;

  /// No description provided for @tagsNameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên thẻ'**
  String get tagsNameLabel;

  /// No description provided for @tagsMergeInto.
  ///
  /// In vi, this message translates to:
  /// **'Gộp #{from} vào #{into}'**
  String tagsMergeInto(String from, String into);

  /// No description provided for @tagsColorLabel.
  ///
  /// In vi, this message translates to:
  /// **'Màu'**
  String get tagsColorLabel;

  /// No description provided for @tagsColorN.
  ///
  /// In vi, this message translates to:
  /// **'Màu {n}'**
  String tagsColorN(int n);

  /// No description provided for @tagsPreview.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước'**
  String get tagsPreview;

  /// No description provided for @tagsDeleteTag.
  ///
  /// In vi, this message translates to:
  /// **'Xóa thẻ'**
  String get tagsDeleteTag;

  /// No description provided for @tagsSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get tagsSave;

  /// No description provided for @tagsMergeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gộp #{from} vào #{into}?'**
  String tagsMergeTitle(String from, String into);

  /// No description provided for @tagsMergeText.
  ///
  /// In vi, this message translates to:
  /// **'{count} ghi chú của #{from} sẽ chuyển sang #{into}, rồi thẻ #{from} bị xóa.'**
  String tagsMergeText(int count, String from, String into);

  /// No description provided for @tagsMergeAction.
  ///
  /// In vi, this message translates to:
  /// **'Gộp thẻ'**
  String get tagsMergeAction;

  /// No description provided for @tagsCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get tagsCancel;

  /// No description provided for @tagsDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa thẻ #{name}?'**
  String tagsDeleteTitle(String name);

  /// No description provided for @tagsDeleteText.
  ///
  /// In vi, this message translates to:
  /// **'Thẻ sẽ được gỡ khỏi {count} ghi chú. Ghi chú vẫn còn nguyên.'**
  String tagsDeleteText(int count);

  /// No description provided for @foldersCreated.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo thư mục “{name}”'**
  String foldersCreated(String name);

  /// No description provided for @foldersSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu thư mục'**
  String get foldersSaved;

  /// No description provided for @foldersAtTop.
  ///
  /// In vi, this message translates to:
  /// **'Đã ở vị trí đầu'**
  String get foldersAtTop;

  /// No description provided for @foldersAtBottom.
  ///
  /// In vi, this message translates to:
  /// **'Đã ở vị trí cuối'**
  String get foldersAtBottom;

  /// No description provided for @foldersReordered.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi thứ tự thư mục'**
  String get foldersReordered;

  /// No description provided for @foldersUndo.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get foldersUndo;

  /// No description provided for @foldersDeleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa thư mục “{name}”'**
  String foldersDeleted(String name);

  /// No description provided for @foldersErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được thư mục'**
  String get foldersErrorTitle;

  /// No description provided for @foldersErrorText.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại khi có mạng.'**
  String get foldersErrorText;

  /// No description provided for @foldersRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get foldersRetry;

  /// No description provided for @foldersSectionDefault.
  ///
  /// In vi, this message translates to:
  /// **'Mặc định'**
  String get foldersSectionDefault;

  /// No description provided for @foldersAllNotes.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả ghi chú'**
  String get foldersAllNotes;

  /// No description provided for @foldersNoFolder.
  ///
  /// In vi, this message translates to:
  /// **'Không thư mục'**
  String get foldersNoFolder;

  /// No description provided for @foldersSectionWorkspace.
  ///
  /// In vi, this message translates to:
  /// **'Thư mục của không gian'**
  String get foldersSectionWorkspace;

  /// No description provided for @foldersEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thư mục nào'**
  String get foldersEmptyTitle;

  /// No description provided for @foldersEmptyText.
  ///
  /// In vi, this message translates to:
  /// **'Gom ghi chú theo chủ đề hoặc khách hàng để cả team dễ tìm.'**
  String get foldersEmptyText;

  /// No description provided for @foldersEmptyTextSolo.
  ///
  /// In vi, this message translates to:
  /// **'Gom ghi chú theo chủ đề hoặc khách hàng để dễ tìm.'**
  String get foldersEmptyTextSolo;

  /// No description provided for @foldersCreateFirst.
  ///
  /// In vi, this message translates to:
  /// **'Tạo thư mục đầu tiên'**
  String get foldersCreateFirst;

  /// No description provided for @foldersEmptyViewOnly.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem nên chưa thể tạo thư mục.'**
  String get foldersEmptyViewOnly;

  /// No description provided for @foldersReorderHint.
  ///
  /// In vi, this message translates to:
  /// **'Giữ và kéo tay cầm ở cuối dòng để sắp xếp lại.'**
  String get foldersReorderHint;

  /// No description provided for @foldersPermNote.
  ///
  /// In vi, this message translates to:
  /// **'Một cấp thư mục. Thư mục không có quyền riêng: quyền theo vai trò của bạn trong không gian.'**
  String get foldersPermNote;

  /// No description provided for @foldersBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get foldersBack;

  /// No description provided for @foldersTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thư mục'**
  String get foldersTitle;

  /// No description provided for @foldersCreateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tạo thư mục'**
  String get foldersCreateLabel;

  /// No description provided for @foldersOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — thay đổi thư mục sẽ đồng bộ khi có mạng'**
  String get foldersOffline;

  /// No description provided for @foldersViewOnlyNote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem thư mục.'**
  String get foldersViewOnlyNote;

  /// No description provided for @foldersNoteCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} ghi chú'**
  String foldersNoteCount(int count);

  /// No description provided for @foldersActionsLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác thư mục {name}'**
  String foldersActionsLabel(String name);

  /// No description provided for @foldersActRename.
  ///
  /// In vi, this message translates to:
  /// **'Đổi tên và màu'**
  String get foldersActRename;

  /// No description provided for @foldersActUp.
  ///
  /// In vi, this message translates to:
  /// **'Đưa lên'**
  String get foldersActUp;

  /// No description provided for @foldersActDown.
  ///
  /// In vi, this message translates to:
  /// **'Đưa xuống'**
  String get foldersActDown;

  /// No description provided for @foldersActDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa thư mục'**
  String get foldersActDelete;

  /// No description provided for @foldersFormNew.
  ///
  /// In vi, this message translates to:
  /// **'Thư mục mới'**
  String get foldersFormNew;

  /// No description provided for @foldersFormEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa thư mục'**
  String get foldersFormEdit;

  /// No description provided for @foldersNameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên thư mục'**
  String get foldersNameLabel;

  /// No description provided for @foldersNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Khách hàng Nhật'**
  String get foldersNameHint;

  /// No description provided for @foldersColorLabel.
  ///
  /// In vi, this message translates to:
  /// **'Màu'**
  String get foldersColorLabel;

  /// No description provided for @foldersColorN.
  ///
  /// In vi, this message translates to:
  /// **'Màu {n}'**
  String foldersColorN(int n);

  /// No description provided for @foldersCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get foldersCancel;

  /// No description provided for @foldersSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get foldersSave;

  /// No description provided for @foldersDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa thư mục “{name}”?'**
  String foldersDeleteTitle(String name);

  /// No description provided for @foldersDeleteText.
  ///
  /// In vi, this message translates to:
  /// **'Thư mục có {count} ghi chú. Bạn muốn xử lý ghi chú bên trong thế nào?'**
  String foldersDeleteText(int count);

  /// No description provided for @foldersOptMoveOut.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển ra ngoài'**
  String get foldersOptMoveOut;

  /// No description provided for @foldersOptMoveOutSub.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú vẫn còn, ở mục “Không thư mục”.'**
  String get foldersOptMoveOutSub;

  /// No description provided for @foldersOptTrash.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển vào thùng rác'**
  String get foldersOptTrash;

  /// No description provided for @foldersOptTrashSub.
  ///
  /// In vi, this message translates to:
  /// **'Giữ 30 ngày rồi tự xóa hẳn.'**
  String get foldersOptTrashSub;

  /// No description provided for @seriesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Các lần họp'**
  String get seriesTitle;

  /// No description provided for @seriesMeetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Các lần họp của chuỗi'**
  String get seriesMeetTitle;

  /// No description provided for @seriesBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get seriesBack;

  /// No description provided for @seriesOfflineBanner.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — tạo ghi chú cho một lần vẫn được, sẽ đồng bộ sau'**
  String get seriesOfflineBanner;

  /// No description provided for @seriesLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được chuỗi họp'**
  String get seriesLoadError;

  /// No description provided for @seriesRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get seriesRetry;

  /// No description provided for @seriesEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chuỗi này chưa có lần họp nào'**
  String get seriesEmpty;

  /// No description provided for @seriesNotInEvent.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú này không thuộc sự kiện nào'**
  String get seriesNotInEvent;

  /// No description provided for @seriesRule.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi lần họp một ghi chú riêng'**
  String get seriesRule;

  /// No description provided for @seriesRuleText.
  ///
  /// In vi, this message translates to:
  /// **'Việc chưa xong của lần trước được mang sang khi tạo ghi chú cho lần sau.'**
  String get seriesRuleText;

  /// No description provided for @seriesHeld.
  ///
  /// In vi, this message translates to:
  /// **'Đã họp'**
  String get seriesHeld;

  /// No description provided for @seriesUpcoming.
  ///
  /// In vi, this message translates to:
  /// **'Sắp tới'**
  String get seriesUpcoming;

  /// No description provided for @seriesLive.
  ///
  /// In vi, this message translates to:
  /// **'Đang họp'**
  String get seriesLive;

  /// No description provided for @seriesThisNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú này'**
  String get seriesThisNote;

  /// No description provided for @seriesOpenNote.
  ///
  /// In vi, this message translates to:
  /// **'Mở ghi chú'**
  String get seriesOpenNote;

  /// No description provided for @seriesCreateNote.
  ///
  /// In vi, this message translates to:
  /// **'Tạo ghi chú'**
  String get seriesCreateNote;

  /// No description provided for @seriesPrepareNote.
  ///
  /// In vi, this message translates to:
  /// **'Chuẩn bị tờ họp'**
  String get seriesPrepareNote;

  /// No description provided for @seriesNoNote.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ghi chú'**
  String get seriesNoNote;

  /// No description provided for @seriesCreating.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo…'**
  String get seriesCreating;

  /// No description provided for @seriesCreateFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tạo được ghi chú. Thử lại sau.'**
  String get seriesCreateFailed;

  /// No description provided for @seriesAllDay.
  ///
  /// In vi, this message translates to:
  /// **'Cả ngày'**
  String get seriesAllDay;

  /// No description provided for @seriesPrevTitle.
  ///
  /// In vi, this message translates to:
  /// **'So với lần họp trước'**
  String get seriesPrevTitle;

  /// No description provided for @seriesPrevBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại ghi chú'**
  String get seriesPrevBack;

  /// No description provided for @seriesTabThis.
  ///
  /// In vi, this message translates to:
  /// **'Lần này'**
  String get seriesTabThis;

  /// No description provided for @seriesTabPrev.
  ///
  /// In vi, this message translates to:
  /// **'Lần trước'**
  String get seriesTabPrev;

  /// No description provided for @seriesPrevNoOccurrence.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú này không thuộc một lần họp cụ thể nên không có lần trước để so.'**
  String get seriesPrevNoOccurrence;

  /// No description provided for @seriesPrevNone.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ghi chú của lần họp trước'**
  String get seriesPrevNone;

  /// No description provided for @seriesPrevNoneText.
  ///
  /// In vi, this message translates to:
  /// **'Khi lần trước có ghi chú, bạn sẽ thấy nó ở đây và mang được việc chưa xong sang.'**
  String get seriesPrevNoneText;

  /// No description provided for @seriesPrevOffline.
  ///
  /// In vi, this message translates to:
  /// **'Cần mạng để tải ghi chú lần trước'**
  String get seriesPrevOffline;

  /// No description provided for @seriesPrevOfflineText.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú lần trước chưa có trên máy. Kết nối mạng rồi thử lại.'**
  String get seriesPrevOfflineText;

  /// No description provided for @seriesPrevError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa mở được ghi chú lần trước'**
  String get seriesPrevError;

  /// No description provided for @seriesPrevEmptyNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú này còn trống'**
  String get seriesPrevEmptyNote;

  /// No description provided for @seriesCarryNothing.
  ///
  /// In vi, this message translates to:
  /// **'Không có việc chưa xong để mang sang'**
  String get seriesCarryNothing;

  /// No description provided for @seriesViewOnly.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem nên chưa mang việc sang được.'**
  String get seriesViewOnly;

  /// No description provided for @seriesAllSeries.
  ///
  /// In vi, this message translates to:
  /// **'Các lần họp'**
  String get seriesAllSeries;

  /// No description provided for @seriesDeletedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện đã bị xóa — ghi chú vẫn còn'**
  String get seriesDeletedTitle;

  /// No description provided for @seriesDeletedText.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú này không mất. Gắn lại vào một sự kiện khác hoặc giữ làm ghi chú độc lập.'**
  String get seriesDeletedText;

  /// No description provided for @seriesAttach.
  ///
  /// In vi, this message translates to:
  /// **'Gắn vào sự kiện khác'**
  String get seriesAttach;

  /// No description provided for @seriesKeep.
  ///
  /// In vi, this message translates to:
  /// **'Giữ làm ghi chú độc lập'**
  String get seriesKeep;

  /// No description provided for @seriesDeletedViewOnly.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem nên chưa thể gắn lại hay đổi ghi chú.'**
  String get seriesDeletedViewOnly;

  /// No description provided for @seriesPickTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn sự kiện'**
  String get seriesPickTitle;

  /// No description provided for @seriesPickNoMatch.
  ///
  /// In vi, this message translates to:
  /// **'Không có sự kiện khớp tên này.'**
  String get seriesPickNoMatch;

  /// No description provided for @seriesPickSearch.
  ///
  /// In vi, this message translates to:
  /// **'Tìm theo tên sự kiện'**
  String get seriesPickSearch;

  /// No description provided for @seriesPickEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không có sự kiện nào chưa có ghi chú.'**
  String get seriesPickEmpty;

  /// No description provided for @seriesKept.
  ///
  /// In vi, this message translates to:
  /// **'Đã chuyển thành ghi chú độc lập'**
  String get seriesKept;

  /// No description provided for @seriesAttached.
  ///
  /// In vi, this message translates to:
  /// **'Đã gắn ghi chú vào sự kiện'**
  String get seriesAttached;

  /// No description provided for @seriesActionFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thực hiện được. Thử lại sau.'**
  String get seriesActionFailed;

  /// No description provided for @notifFlowClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get notifFlowClose;

  /// No description provided for @notifFlowPrimerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Để bạn không lỡ cuộc họp'**
  String get notifFlowPrimerTitle;

  /// No description provided for @notifFlowPrimerLead.
  ///
  /// In vi, this message translates to:
  /// **'{app} chỉ nhắn khi có việc thật sự cần bạn: lời nhắc sự kiện, việc được giao và bình luận nhắc đến bạn. Bạn tắt được bất cứ lúc nào.'**
  String notifFlowPrimerLead(String app);

  /// No description provided for @notifFlowPrimerBadge1.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ 3 loại'**
  String get notifFlowPrimerBadge1;

  /// No description provided for @notifFlowPrimerBadge2.
  ///
  /// In vi, this message translates to:
  /// **'Không quảng cáo'**
  String get notifFlowPrimerBadge2;

  /// No description provided for @notifFlowPrimerBadge3.
  ///
  /// In vi, this message translates to:
  /// **'Tắt từng loại'**
  String get notifFlowPrimerBadge3;

  /// No description provided for @notifFlowPrimerFoot.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối cũng không sao — mọi tính năng vẫn dùng được, bạn bật lại ở Cài đặt.'**
  String get notifFlowPrimerFoot;

  /// No description provided for @notifFlowPrimerYes.
  ///
  /// In vi, this message translates to:
  /// **'Bật thông báo'**
  String get notifFlowPrimerYes;

  /// No description provided for @notifFlowPrimerLater.
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get notifFlowPrimerLater;

  /// No description provided for @notifFlowDeniedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo đang tắt'**
  String get notifFlowDeniedTitle;

  /// No description provided for @notifFlowDeniedSub.
  ///
  /// In vi, this message translates to:
  /// **'Bật lại trong 3 bước'**
  String get notifFlowDeniedSub;

  /// No description provided for @notifFlowDeniedLead.
  ///
  /// In vi, this message translates to:
  /// **'Bạn vẫn dùng đủ mọi tính năng. Lời nhắc vẫn được ghi trong app, chỉ là máy sẽ không đẩy lên màn hình.'**
  String get notifFlowDeniedLead;

  /// No description provided for @notifFlowDeniedStep1.
  ///
  /// In vi, this message translates to:
  /// **'Mở Cài đặt của máy'**
  String get notifFlowDeniedStep1;

  /// No description provided for @notifFlowDeniedStep2.
  ///
  /// In vi, this message translates to:
  /// **'Chọn {app} › Thông báo'**
  String notifFlowDeniedStep2(String app);

  /// No description provided for @notifFlowDeniedStep3.
  ///
  /// In vi, this message translates to:
  /// **'Bật \"Cho phép thông báo\"'**
  String get notifFlowDeniedStep3;

  /// No description provided for @notifFlowDeniedNote.
  ///
  /// In vi, this message translates to:
  /// **'Tên các mục có thể khác chút tùy phiên bản hệ điều hành.'**
  String get notifFlowDeniedNote;

  /// No description provided for @notifFlowDeniedOpen.
  ///
  /// In vi, this message translates to:
  /// **'Mở Cài đặt'**
  String get notifFlowDeniedOpen;

  /// No description provided for @notifFlowDeniedStillOff.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo vẫn đang tắt. Hãy bật rồi quay lại app.'**
  String get notifFlowDeniedStillOff;

  /// No description provided for @notifFlowPreviewHint.
  ///
  /// In vi, this message translates to:
  /// **'Chạm một dòng để xem thử thông báo trông thế nào'**
  String get notifFlowPreviewHint;

  /// No description provided for @notifFlowPreviewEvent.
  ///
  /// In vi, this message translates to:
  /// **'Lời nhắc sự kiện'**
  String get notifFlowPreviewEvent;

  /// No description provided for @notifFlowPreviewTask.
  ///
  /// In vi, this message translates to:
  /// **'Việc được giao'**
  String get notifFlowPreviewTask;

  /// No description provided for @notifFlowPreviewComment.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận mới'**
  String get notifFlowPreviewComment;

  /// No description provided for @notifFlowPreviewEventTitle.
  ///
  /// In vi, this message translates to:
  /// **'Họp tuần sản phẩm bắt đầu sau 10 phút'**
  String get notifFlowPreviewEventTitle;

  /// No description provided for @notifFlowPreviewEventBody.
  ///
  /// In vi, this message translates to:
  /// **'Phòng Hà Nội · 09:00'**
  String get notifFlowPreviewEventBody;

  /// No description provided for @notifFlowPreviewTaskTitle.
  ///
  /// In vi, this message translates to:
  /// **'Linh giao cho bạn: Gửi báo giá cho Kuma'**
  String get notifFlowPreviewTaskTitle;

  /// No description provided for @notifFlowPreviewTaskBody.
  ///
  /// In vi, this message translates to:
  /// **'Hạn thứ Sáu'**
  String get notifFlowPreviewTaskBody;

  /// No description provided for @notifFlowPreviewCommentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Minh nhắc đến bạn trong \"Họp ngân sách\"'**
  String get notifFlowPreviewCommentTitle;

  /// No description provided for @notifFlowPreviewCommentBody.
  ///
  /// In vi, this message translates to:
  /// **'\"Bạn xem giúp mục chi phí quảng cáo nhé\"'**
  String get notifFlowPreviewCommentBody;

  /// No description provided for @notifFlowPreviewApp.
  ///
  /// In vi, this message translates to:
  /// **'{app} · bây giờ'**
  String notifFlowPreviewApp(String app);

  /// No description provided for @notifFlowOsTitle.
  ///
  /// In vi, this message translates to:
  /// **'\"{app}\" muốn gửi thông báo cho bạn'**
  String notifFlowOsTitle(String app);

  /// No description provided for @notifFlowOsBody.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo có thể gồm cảnh báo, âm thanh và nhãn biểu tượng. Bạn chỉnh được trong Cài đặt.'**
  String get notifFlowOsBody;

  /// No description provided for @notifFlowOsAllow.
  ///
  /// In vi, this message translates to:
  /// **'Cho phép'**
  String get notifFlowOsAllow;

  /// No description provided for @notifFlowOsDeny.
  ///
  /// In vi, this message translates to:
  /// **'Không cho phép'**
  String get notifFlowOsDeny;

  /// No description provided for @notifFlowOsNote.
  ///
  /// In vi, this message translates to:
  /// **'Đây là hộp thoại của hệ điều hành mô phỏng — bản thật do máy hiển thị, app không sửa được chữ.'**
  String get notifFlowOsNote;

  /// No description provided for @connectivityOfflineBanner.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — thay đổi sẽ đồng bộ khi có mạng'**
  String get connectivityOfflineBanner;

  /// No description provided for @connectivityUpdatingBanner.
  ///
  /// In vi, this message translates to:
  /// **'Đã có mạng — đang cập nhật…'**
  String get connectivityUpdatingBanner;

  /// No description provided for @connectivityDetails.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết'**
  String get connectivityDetails;

  /// No description provided for @connectivityNeedText.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang ngoại tuyến nên thao tác này chưa được thực hiện và chưa được ghi nhận. Kết nối mạng rồi thử lại.'**
  String get connectivityNeedText;

  /// No description provided for @connectivityUnderstood.
  ///
  /// In vi, this message translates to:
  /// **'Đã hiểu'**
  String get connectivityUnderstood;

  /// No description provided for @connectivityRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get connectivityRetry;

  /// No description provided for @connectivityNoDataTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu trên máy, cần mạng'**
  String get connectivityNoDataTitle;

  /// No description provided for @connectivityNoDataText.
  ///
  /// In vi, this message translates to:
  /// **'Phần này chưa từng được tải về máy. Trang trống ở đây không có nghĩa là không có gì.'**
  String get connectivityNoDataText;

  /// No description provided for @connectivityNoDataAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử khi có mạng'**
  String get connectivityNoDataAction;

  /// No description provided for @connectivityFirstLaunchTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lần đầu mở: chưa có dữ liệu trên máy'**
  String get connectivityFirstLaunchTitle;

  /// No description provided for @connectivityFirstLaunchCaption.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải dữ liệu lần đầu…'**
  String get connectivityFirstLaunchCaption;

  /// No description provided for @loadPhaseUpdating.
  ///
  /// In vi, this message translates to:
  /// **'Đang cập nhật dữ liệu…'**
  String get loadPhaseUpdating;

  /// No description provided for @loadPhaseCachedOffline.
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng dữ liệu đã lưu trên máy'**
  String get loadPhaseCachedOffline;

  /// No description provided for @loadPhaseDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã tải xong'**
  String get loadPhaseDone;

  /// No description provided for @connectivityFirstLaunchText.
  ///
  /// In vi, this message translates to:
  /// **'Cần tải về một lần. Lần sau dữ liệu đã lưu hiện ngay, mạng cập nhật sau.'**
  String get connectivityFirstLaunchText;

  /// No description provided for @connectivityHelpTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cần mạng hay không?'**
  String get connectivityHelpTitle;

  /// No description provided for @connectivityHelpIntro.
  ///
  /// In vi, this message translates to:
  /// **'Chạm thử từng dòng để xem app báo gì. Thao tác cần mạng sẽ không bị ghi nhận như đã làm.'**
  String get connectivityHelpIntro;

  /// No description provided for @connectivityHelpOnline.
  ///
  /// In vi, this message translates to:
  /// **'Có mạng — mọi thao tác chạy bình thường'**
  String get connectivityHelpOnline;

  /// No description provided for @connectivityHelpOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — chạm thử các thao tác'**
  String get connectivityHelpOffline;

  /// No description provided for @connectivityNeedNet.
  ///
  /// In vi, this message translates to:
  /// **'Cần mạng'**
  String get connectivityNeedNet;

  /// No description provided for @connectivityDoNow.
  ///
  /// In vi, this message translates to:
  /// **'Làm được ngay, đồng bộ sau'**
  String get connectivityDoNow;

  /// No description provided for @connectivityBadgeNeed.
  ///
  /// In vi, this message translates to:
  /// **'Cần mạng'**
  String get connectivityBadgeNeed;

  /// No description provided for @connectivityBadgeNow.
  ///
  /// In vi, this message translates to:
  /// **'Ngay lập tức'**
  String get connectivityBadgeNow;

  /// No description provided for @connectivityPermFirst.
  ///
  /// In vi, this message translates to:
  /// **'Nếu bạn thiếu quyền, app báo về quyền trước, không báo về mạng.'**
  String get connectivityPermFirst;

  /// No description provided for @connectivityResultNow.
  ///
  /// In vi, this message translates to:
  /// **'Làm được ngay. Thay đổi lưu trên máy và đồng bộ khi có mạng.'**
  String get connectivityResultNow;

  /// No description provided for @connectivityResultOnline.
  ///
  /// In vi, this message translates to:
  /// **'Có mạng nên thao tác này chạy bình thường.'**
  String get connectivityResultOnline;

  /// No description provided for @wsDangerBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get wsDangerBack;

  /// No description provided for @wsDangerOffline.
  ///
  /// In vi, this message translates to:
  /// **'Cần có mạng — chưa có gì thay đổi, mọi thứ giữ nguyên.'**
  String get wsDangerOffline;

  /// No description provided for @wsDangerForbidden.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ Chủ sở hữu mới dùng được mục này.'**
  String get wsDangerForbidden;

  /// No description provided for @wsDangerTransferTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển quyền chủ sở hữu'**
  String get wsDangerTransferTitle;

  /// No description provided for @wsDangerTransferLead.
  ///
  /// In vi, this message translates to:
  /// **'Chọn thành viên sẽ trở thành Chủ sở hữu mới. Bạn sẽ trở thành Quản trị viên.'**
  String get wsDangerTransferLead;

  /// No description provided for @wsDangerTransferEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thành viên nào khác'**
  String get wsDangerTransferEmpty;

  /// No description provided for @wsDangerTransferEmptyText.
  ///
  /// In vi, this message translates to:
  /// **'Hãy mời ai đó vào không gian trước khi chuyển quyền.'**
  String get wsDangerTransferEmptyText;

  /// No description provided for @wsDangerInviteCta.
  ///
  /// In vi, this message translates to:
  /// **'Mời thành viên'**
  String get wsDangerInviteCta;

  /// No description provided for @wsDangerConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận chuyển quyền'**
  String get wsDangerConfirmTitle;

  /// No description provided for @wsDangerChangesHead.
  ///
  /// In vi, this message translates to:
  /// **'Điều gì sẽ thay đổi'**
  String get wsDangerChangesHead;

  /// No description provided for @wsDangerYouBecomeAdmin.
  ///
  /// In vi, this message translates to:
  /// **'Bạn trở thành Quản trị viên'**
  String get wsDangerYouBecomeAdmin;

  /// No description provided for @wsDangerIrreversible.
  ///
  /// In vi, this message translates to:
  /// **'Sau khi chuyển, bạn không tự lấy lại được. Chỉ Chủ sở hữu mới có thể chuyển quyền lại.'**
  String get wsDangerIrreversible;

  /// No description provided for @wsDangerHold.
  ///
  /// In vi, this message translates to:
  /// **'Giữ để chuyển quyền'**
  String get wsDangerHold;

  /// No description provided for @wsDangerHolding.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục giữ…'**
  String get wsDangerHolding;

  /// No description provided for @wsDangerHoldHint.
  ///
  /// In vi, this message translates to:
  /// **'Giữ khoảng 1,5 giây (hoặc giữ phím Enter). Thả sớm sẽ hủy.'**
  String get wsDangerHoldHint;

  /// No description provided for @wsDangerPickOther.
  ///
  /// In vi, this message translates to:
  /// **'Chọn người khác'**
  String get wsDangerPickOther;

  /// No description provided for @wsDangerToSettings.
  ///
  /// In vi, this message translates to:
  /// **'Về cài đặt'**
  String get wsDangerToSettings;

  /// No description provided for @wsDangerInvalidTarget.
  ///
  /// In vi, this message translates to:
  /// **'Người này không còn là thành viên khác của không gian. Hãy chọn người khác.'**
  String get wsDangerInvalidTarget;

  /// No description provided for @wsDangerDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa không gian làm việc'**
  String get wsDangerDeleteTitle;

  /// No description provided for @wsDangerWhatHappens.
  ///
  /// In vi, this message translates to:
  /// **'Điều gì sẽ xảy ra'**
  String get wsDangerWhatHappens;

  /// No description provided for @wsDangerJustLeave.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ muốn rời đi?'**
  String get wsDangerJustLeave;

  /// No description provided for @wsDangerJustLeaveText.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển quyền chủ sở hữu để team vẫn còn dữ liệu.'**
  String get wsDangerJustLeaveText;

  /// No description provided for @wsDangerTransferCta.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển quyền'**
  String get wsDangerTransferCta;

  /// No description provided for @wsDangerTypeName.
  ///
  /// In vi, this message translates to:
  /// **'Gõ đúng tên để xác nhận'**
  String get wsDangerTypeName;

  /// No description provided for @wsDangerTypeNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Phân biệt hoa thường.'**
  String get wsDangerTypeNameHint;

  /// No description provided for @wsDangerDeleteForever.
  ///
  /// In vi, this message translates to:
  /// **'Xóa không gian'**
  String get wsDangerDeleteForever;

  /// No description provided for @wsDangerDeleteHold.
  ///
  /// In vi, this message translates to:
  /// **'Giữ để xóa không gian'**
  String get wsDangerDeleteHold;

  /// No description provided for @wsDangerConfirmDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa “{name}”?'**
  String wsDangerConfirmDeleteTitle(String name);

  /// No description provided for @wsDangerConfirmDeleteText.
  ///
  /// In vi, this message translates to:
  /// **'Không gian sẽ bị xóa. Bạn còn 7 ngày để hoàn tác.'**
  String get wsDangerConfirmDeleteText;

  /// No description provided for @wsDangerUndo.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get wsDangerUndo;

  /// No description provided for @wsDangerSwitchOther.
  ///
  /// In vi, this message translates to:
  /// **'Chọn không gian khác'**
  String get wsDangerSwitchOther;

  /// No description provided for @wsDangerUndone.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tác. Không gian vẫn còn nguyên.'**
  String get wsDangerUndone;

  /// No description provided for @wsDangerLeaveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Rời không gian làm việc'**
  String get wsDangerLeaveTitle;

  /// No description provided for @wsDangerBlockedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chủ sở hữu chưa thể rời ngay'**
  String get wsDangerBlockedTitle;

  /// No description provided for @wsDangerBlockedTransfer.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển quyền cho thành viên khác'**
  String get wsDangerBlockedTransfer;

  /// No description provided for @wsDangerBlockedTransferSub.
  ///
  /// In vi, this message translates to:
  /// **'Khuyên dùng — team vẫn giữ dữ liệu, bạn trở thành Quản trị viên rồi rời.'**
  String get wsDangerBlockedTransferSub;

  /// No description provided for @wsDangerBlockedDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa không gian làm việc'**
  String get wsDangerBlockedDelete;

  /// No description provided for @wsDangerBlockedDeleteSub.
  ///
  /// In vi, this message translates to:
  /// **'Toàn bộ ghi chú, lịch, thành viên bị xóa.'**
  String get wsDangerBlockedDeleteSub;

  /// No description provided for @wsDangerBlockedOnly.
  ///
  /// In vi, this message translates to:
  /// **'Bạn là thành viên duy nhất nên chỉ có thể xóa không gian này.'**
  String get wsDangerBlockedOnly;

  /// No description provided for @wsDangerWhenLeave.
  ///
  /// In vi, this message translates to:
  /// **'Khi bạn rời'**
  String get wsDangerWhenLeave;

  /// No description provided for @wsDangerWipeLocal.
  ///
  /// In vi, this message translates to:
  /// **'Xóa dữ liệu đã tải trên máy này'**
  String get wsDangerWipeLocal;

  /// No description provided for @wsDangerWipeLocalSub.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi chưa đồng bộ cũng sẽ mất.'**
  String get wsDangerWipeLocalSub;

  /// No description provided for @wsDangerUnderstand.
  ///
  /// In vi, this message translates to:
  /// **'Tôi hiểu và muốn rời'**
  String get wsDangerUnderstand;

  /// No description provided for @wsDangerStay.
  ///
  /// In vi, this message translates to:
  /// **'Ở lại'**
  String get wsDangerStay;

  /// No description provided for @wsDangerLeave.
  ///
  /// In vi, this message translates to:
  /// **'Rời khỏi'**
  String get wsDangerLeave;

  /// No description provided for @wsDangerLeft.
  ///
  /// In vi, this message translates to:
  /// **'Đã rời không gian'**
  String get wsDangerLeft;

  /// No description provided for @wsDangerNotMember.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không còn là thành viên của không gian này.'**
  String get wsDangerNotMember;

  /// No description provided for @seriesSummary.
  ///
  /// In vi, this message translates to:
  /// **'{held} lần đã họp · {upcoming} lần sắp tới'**
  String seriesSummary(int held, int upcoming);

  /// No description provided for @seriesOrdinal.
  ///
  /// In vi, this message translates to:
  /// **'Lần {n}'**
  String seriesOrdinal(int n);

  /// No description provided for @seriesCarry.
  ///
  /// In vi, this message translates to:
  /// **'Mang {n} việc chưa xong sang lần này'**
  String seriesCarry(int n);

  /// No description provided for @seriesCarried.
  ///
  /// In vi, this message translates to:
  /// **'Đã mang {n} việc sang lần này'**
  String seriesCarried(int n);

  /// No description provided for @connectivityNeedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cần mạng để {verb}'**
  String connectivityNeedTitle(String verb);

  /// No description provided for @connectivityNeedRole.
  ///
  /// In vi, this message translates to:
  /// **'Cần quyền {role} trở lên'**
  String connectivityNeedRole(String role);

  /// No description provided for @wsDangerBecomesOwner.
  ///
  /// In vi, this message translates to:
  /// **'{name} trở thành Chủ sở hữu'**
  String wsDangerBecomesOwner(String name);

  /// No description provided for @wsDangerTransferred.
  ///
  /// In vi, this message translates to:
  /// **'Đã chuyển quyền cho {name}'**
  String wsDangerTransferred(String name);

  /// No description provided for @wsDangerMembersCount.
  ///
  /// In vi, this message translates to:
  /// **'{n} thành viên'**
  String wsDangerMembersCount(int n);

  /// No description provided for @wsDangerDeletedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa “{name}”'**
  String wsDangerDeletedTitle(String name);

  /// No description provided for @wsDangerUndoLeft.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác được trong thời hạn: {label}.'**
  String wsDangerUndoLeft(String label);

  /// No description provided for @wsDangerLeaveHead.
  ///
  /// In vi, this message translates to:
  /// **'Rời khỏi “{name}”?'**
  String wsDangerLeaveHead(String name);

  /// No description provided for @wsDangerDeleteEffect1.
  ///
  /// In vi, this message translates to:
  /// **'Toàn bộ ghi chú, lịch và thành viên bị xóa theo chính sách giữ dữ liệu.'**
  String get wsDangerDeleteEffect1;

  /// No description provided for @wsDangerDeleteEffect2.
  ///
  /// In vi, this message translates to:
  /// **'Các thành viên khác sẽ nhận được thông báo; mục này biến khỏi danh sách của họ.'**
  String get wsDangerDeleteEffect2;

  /// No description provided for @wsDangerDeleteEffect3.
  ///
  /// In vi, this message translates to:
  /// **'Bạn còn hoàn tác được trong 7 ngày kể từ lúc xóa.'**
  String get wsDangerDeleteEffect3;

  /// No description provided for @wsDangerLeaveEffect1Title.
  ///
  /// In vi, this message translates to:
  /// **'Không còn thấy dữ liệu của team'**
  String get wsDangerLeaveEffect1Title;

  /// No description provided for @wsDangerLeaveEffect1Text.
  ///
  /// In vi, this message translates to:
  /// **'Mục này biến khỏi danh sách của bạn.'**
  String get wsDangerLeaveEffect1Text;

  /// No description provided for @wsDangerLeaveEffect2Title.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú bạn đã viết vẫn ở lại'**
  String get wsDangerLeaveEffect2Title;

  /// No description provided for @wsDangerLeaveEffect2Text.
  ///
  /// In vi, this message translates to:
  /// **'Team vẫn đọc và sửa được.'**
  String get wsDangerLeaveEffect2Text;

  /// No description provided for @wsDangerLeaveEffect3Title.
  ///
  /// In vi, this message translates to:
  /// **'Muốn quay lại phải được mời lại'**
  String get wsDangerLeaveEffect3Title;

  /// No description provided for @wsDangerLeaveEffect3Text.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết mời cũ không còn dùng cho bạn.'**
  String get wsDangerLeaveEffect3Text;

  /// No description provided for @offlineActWsCreateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tạo không gian làm việc'**
  String get offlineActWsCreateLabel;

  /// No description provided for @offlineActWsCreateVerb.
  ///
  /// In vi, this message translates to:
  /// **'tạo không gian làm việc'**
  String get offlineActWsCreateVerb;

  /// No description provided for @offlineActWsDeleteLabel.
  ///
  /// In vi, this message translates to:
  /// **'Xóa không gian làm việc'**
  String get offlineActWsDeleteLabel;

  /// No description provided for @offlineActWsDeleteVerb.
  ///
  /// In vi, this message translates to:
  /// **'xóa không gian làm việc'**
  String get offlineActWsDeleteVerb;

  /// No description provided for @offlineActInviteLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mời thành viên'**
  String get offlineActInviteLabel;

  /// No description provided for @offlineActInviteVerb.
  ///
  /// In vi, this message translates to:
  /// **'mời thành viên'**
  String get offlineActInviteVerb;

  /// No description provided for @offlineActInviteLinkLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tạo hoặc thu hồi liên kết mời'**
  String get offlineActInviteLinkLabel;

  /// No description provided for @offlineActInviteLinkVerb.
  ///
  /// In vi, this message translates to:
  /// **'tạo hoặc thu hồi liên kết mời'**
  String get offlineActInviteLinkVerb;

  /// No description provided for @offlineActSearchRemoteLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tìm trong dữ liệu chưa tải'**
  String get offlineActSearchRemoteLabel;

  /// No description provided for @offlineActSearchRemoteVerb.
  ///
  /// In vi, this message translates to:
  /// **'tìm trong dữ liệu chưa tải'**
  String get offlineActSearchRemoteVerb;

  /// No description provided for @offlineActGcalLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối Lịch Google'**
  String get offlineActGcalLabel;

  /// No description provided for @offlineActGcalVerb.
  ///
  /// In vi, this message translates to:
  /// **'kết nối Lịch Google'**
  String get offlineActGcalVerb;

  /// No description provided for @offlineActDeleteAccountLabel.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tài khoản'**
  String get offlineActDeleteAccountLabel;

  /// No description provided for @offlineActDeleteAccountVerb.
  ///
  /// In vi, this message translates to:
  /// **'xóa tài khoản'**
  String get offlineActDeleteAccountVerb;

  /// No description provided for @offlineActReadLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đọc ghi chú và lịch đã tải'**
  String get offlineActReadLabel;

  /// No description provided for @offlineActReadVerb.
  ///
  /// In vi, this message translates to:
  /// **'đọc ghi chú và lịch đã tải'**
  String get offlineActReadVerb;

  /// No description provided for @offlineActEditLabel.
  ///
  /// In vi, this message translates to:
  /// **'Sửa ghi chú'**
  String get offlineActEditLabel;

  /// No description provided for @offlineActEditVerb.
  ///
  /// In vi, this message translates to:
  /// **'sửa ghi chú'**
  String get offlineActEditVerb;

  /// No description provided for @offlineActEventLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tạo và sửa sự kiện'**
  String get offlineActEventLabel;

  /// No description provided for @offlineActEventVerb.
  ///
  /// In vi, this message translates to:
  /// **'tạo và sửa sự kiện'**
  String get offlineActEventVerb;

  /// No description provided for @offlineActCommentLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thêm bình luận'**
  String get offlineActCommentLabel;

  /// No description provided for @offlineActCommentVerb.
  ///
  /// In vi, this message translates to:
  /// **'thêm bình luận'**
  String get offlineActCommentVerb;

  /// No description provided for @offlineActTrashRestoreLabel.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục từ Thùng rác'**
  String get offlineActTrashRestoreLabel;

  /// No description provided for @offlineActTrashRestoreVerb.
  ///
  /// In vi, this message translates to:
  /// **'khôi phục từ Thùng rác'**
  String get offlineActTrashRestoreVerb;

  /// No description provided for @privacyBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get privacyBack;

  /// No description provided for @privacyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền riêng tư'**
  String get privacyTitle;

  /// No description provided for @privacyLead.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu của bạn thuộc về bạn. Chọn cho app gửi gì, xem lại chính sách và giới thiệu.'**
  String get privacyLead;

  /// No description provided for @privacyUsage.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ dữ liệu sử dụng'**
  String get privacyUsage;

  /// No description provided for @privacyUsageSub.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại hoặc rút lại đồng ý bất cứ lúc nào'**
  String get privacyUsageSub;

  /// No description provided for @privacyCrash.
  ///
  /// In vi, this message translates to:
  /// **'Báo lỗi không lộ nội dung'**
  String get privacyCrash;

  /// No description provided for @privacyCrashSub.
  ///
  /// In vi, this message translates to:
  /// **'Xem một báo lỗi gồm những gì'**
  String get privacyCrashSub;

  /// No description provided for @privacyLegal.
  ///
  /// In vi, this message translates to:
  /// **'Chính sách riêng tư và điều khoản'**
  String get privacyLegal;

  /// No description provided for @privacyIntro.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại giới thiệu'**
  String get privacyIntro;

  /// No description provided for @privacyIntroSub.
  ///
  /// In vi, this message translates to:
  /// **'3 màn giới thiệu ngắn'**
  String get privacyIntroSub;

  /// No description provided for @privacyFeatures.
  ///
  /// In vi, this message translates to:
  /// **'Tính năng tạm tắt'**
  String get privacyFeatures;

  /// No description provided for @privacyCrashTitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo lỗi'**
  String get privacyCrashTitle;

  /// No description provided for @privacyCrashHead.
  ///
  /// In vi, this message translates to:
  /// **'Báo lỗi khi app gặp sự cố'**
  String get privacyCrashHead;

  /// No description provided for @privacyCrashLead.
  ///
  /// In vi, this message translates to:
  /// **'Khi app bị đóng đột ngột, một báo lỗi kỹ thuật có thể được gửi để chúng tôi sửa. Nội dung ghi chú không bao giờ nằm trong đó.'**
  String get privacyCrashLead;

  /// No description provided for @privacyCrashNotConsented.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa đồng ý chia sẻ dữ liệu nên báo lỗi chỉ lưu trên máy, chưa gửi.'**
  String get privacyCrashNotConsented;

  /// No description provided for @privacyCrashWillSend.
  ///
  /// In vi, this message translates to:
  /// **'Báo lỗi sẽ được gửi khi có mạng.'**
  String get privacyCrashWillSend;

  /// No description provided for @privacyCrashKilled.
  ///
  /// In vi, this message translates to:
  /// **'Người vận hành đã tạm dừng nhận báo lỗi. Báo lỗi chỉ lưu trên máy.'**
  String get privacyCrashKilled;

  /// No description provided for @privacySendsHead.
  ///
  /// In vi, this message translates to:
  /// **'Có gửi'**
  String get privacySendsHead;

  /// No description provided for @privacyNeverHead.
  ///
  /// In vi, this message translates to:
  /// **'Không bao giờ gửi'**
  String get privacyNeverHead;

  /// No description provided for @privacyFilterHead.
  ///
  /// In vi, this message translates to:
  /// **'Xem bộ lọc làm việc'**
  String get privacyFilterHead;

  /// No description provided for @privacyRunFilter.
  ///
  /// In vi, this message translates to:
  /// **'Chạy bộ lọc'**
  String get privacyRunFilter;

  /// No description provided for @privacyReset.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại'**
  String get privacyReset;

  /// No description provided for @privacyBeforeHead.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi thô (không bao giờ rời máy)'**
  String get privacyBeforeHead;

  /// No description provided for @privacyAfterHead.
  ///
  /// In vi, this message translates to:
  /// **'Báo lỗi sau khi lọc'**
  String get privacyAfterHead;

  /// No description provided for @privacySampleMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được \"Họp ngân sách quý 1\" của quan@example.com, token=eyJhbGciOiJIUzI1NiJ9.abc.def'**
  String get privacySampleMessage;

  /// No description provided for @privacySampleStack.
  ///
  /// In vi, this message translates to:
  /// **'#0      NoteRepo.save (package:best_note/data/note_repo.dart:42:7)\n#1      EditorState.onSave (package:best_note/features/editor/editor_page.dart:118:5)'**
  String get privacySampleStack;

  /// No description provided for @privacyMineHead.
  ///
  /// In vi, this message translates to:
  /// **'Báo lỗi của bạn'**
  String get privacyMineHead;

  /// No description provided for @privacyNone.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có báo lỗi nào trên máy.'**
  String get privacyNone;

  /// No description provided for @privacyViewSample.
  ///
  /// In vi, this message translates to:
  /// **'Xem một báo lỗi'**
  String get privacyViewSample;

  /// No description provided for @privacyClear.
  ///
  /// In vi, this message translates to:
  /// **'Xóa báo lỗi trên máy'**
  String get privacyClear;

  /// No description provided for @privacyClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get privacyClose;

  /// No description provided for @privacyOpenUsage.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ dữ liệu sử dụng'**
  String get privacyOpenUsage;

  /// No description provided for @privacyCrashFoot.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến: báo lỗi lưu trên máy (có giới hạn dung lượng) và gửi khi có mạng, nếu bạn đã đồng ý.'**
  String get privacyCrashFoot;

  /// No description provided for @privacyFeaturesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tính năng của app'**
  String get privacyFeaturesTitle;

  /// No description provided for @privacyAllOn.
  ///
  /// In vi, this message translates to:
  /// **'Mọi tính năng đang bật'**
  String get privacyAllOn;

  /// No description provided for @privacyAllOnText.
  ///
  /// In vi, this message translates to:
  /// **'Hiện không có tính năng nào bị người vận hành tạm tắt.'**
  String get privacyAllOnText;

  /// No description provided for @privacySomeOff.
  ///
  /// In vi, this message translates to:
  /// **'Tính năng tạm thời tắt'**
  String get privacySomeOff;

  /// No description provided for @privacyOffText.
  ///
  /// In vi, this message translates to:
  /// **'Người vận hành đã tạm tắt các tính năng này. Chúng sẽ tự bật lại khi sự cố được xử lý.'**
  String get privacyOffText;

  /// No description provided for @privacyWorking.
  ///
  /// In vi, this message translates to:
  /// **'Vẫn dùng bình thường'**
  String get privacyWorking;

  /// No description provided for @privacySyncSafe.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu và các thay đổi đang chờ gửi vẫn an toàn trên máy. Chúng được gửi khi tính năng bật lại.'**
  String get privacySyncSafe;

  /// No description provided for @privacyRecheck.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra lại'**
  String get privacyRecheck;

  /// No description provided for @privacyNeedNet.
  ///
  /// In vi, this message translates to:
  /// **'Cần mạng để kiểm tra lại.'**
  String get privacyNeedNet;

  /// No description provided for @privacyCheckFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kiểm tra được. Giữ nguyên trạng thái hiện tại.'**
  String get privacyCheckFailed;

  /// No description provided for @appLockFailed.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực chưa thành công. Hãy thử lại.'**
  String get appLockFailed;

  /// No description provided for @appLockTooMany.
  ///
  /// In vi, this message translates to:
  /// **'Thử sai quá nhiều lần. Hãy đợi một lúc rồi thử lại.'**
  String get appLockTooMany;

  /// No description provided for @appLockUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị chưa bật khóa màn hình hoặc sinh trắc học.'**
  String get appLockUnavailable;

  /// No description provided for @appLockLockedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng đã khóa'**
  String get appLockLockedTitle;

  /// No description provided for @appLockLockedSub.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực để tiếp tục xem ghi chú.'**
  String get appLockLockedSub;

  /// No description provided for @appLockUnlock.
  ///
  /// In vi, this message translates to:
  /// **'Mở khóa'**
  String get appLockUnlock;

  /// No description provided for @appLockAuthenticating.
  ///
  /// In vi, this message translates to:
  /// **'Đang xác thực…'**
  String get appLockAuthenticating;

  /// No description provided for @featureOffText.
  ///
  /// In vi, this message translates to:
  /// **'Người vận hành đã tạm tắt tính năng này. Lịch và ghi chú của không gian làm việc vẫn dùng bình thường.'**
  String get featureOffText;

  /// No description provided for @featureOffRecheck.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra lại'**
  String get featureOffRecheck;

  /// No description provided for @featureOffDetails.
  ///
  /// In vi, this message translates to:
  /// **'Xem tính năng đang tắt'**
  String get featureOffDetails;

  /// No description provided for @featureOffNeedNet.
  ///
  /// In vi, this message translates to:
  /// **'Cần mạng để kiểm tra lại.'**
  String get featureOffNeedNet;

  /// No description provided for @featureOffFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kiểm tra được. Giữ nguyên trạng thái hiện tại.'**
  String get featureOffFailed;

  /// No description provided for @privacyStatusNone.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa chọn. App chưa gửi gì về dữ liệu sử dụng.'**
  String get privacyStatusNone;

  /// No description provided for @privacyStatusPolicyChanged.
  ///
  /// In vi, this message translates to:
  /// **'Chính sách đã đổi. Hãy xem lại lựa chọn của bạn.'**
  String get privacyStatusPolicyChanged;

  /// No description provided for @privacyStatusOff.
  ///
  /// In vi, this message translates to:
  /// **'Không chia sẻ dữ liệu sử dụng. App không gửi gì.'**
  String get privacyStatusOff;

  /// No description provided for @privacyStatusBoth.
  ///
  /// In vi, this message translates to:
  /// **'Đang chia sẻ dữ liệu sử dụng ẩn danh và báo lỗi.'**
  String get privacyStatusBoth;

  /// No description provided for @privacyStatusUsageOnly.
  ///
  /// In vi, this message translates to:
  /// **'Đang chia sẻ dữ liệu sử dụng ẩn danh. Báo lỗi tắt.'**
  String get privacyStatusUsageOnly;

  /// No description provided for @privacyFeaturesSub.
  ///
  /// In vi, this message translates to:
  /// **'{n} tính năng đang tắt từ xa'**
  String privacyFeaturesSub(int n);

  /// No description provided for @privacyCount.
  ///
  /// In vi, this message translates to:
  /// **'{n} báo lỗi trên máy'**
  String privacyCount(int n);

  /// No description provided for @privacyFeatureGcal.
  ///
  /// In vi, this message translates to:
  /// **'Lịch Google'**
  String get privacyFeatureGcal;

  /// No description provided for @privacyFeatureSync.
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ'**
  String get privacyFeatureSync;

  /// No description provided for @privacyFeatureNotes.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get privacyFeatureNotes;

  /// No description provided for @privacyFeatureCalendar.
  ///
  /// In vi, this message translates to:
  /// **'Lịch của không gian làm việc'**
  String get privacyFeatureCalendar;

  /// No description provided for @privacySends1.
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản app, hệ điều hành, mẫu máy'**
  String get privacySends1;

  /// No description provided for @privacySends2.
  ///
  /// In vi, this message translates to:
  /// **'Dấu vết lỗi: tên hàm và dòng mã'**
  String get privacySends2;

  /// No description provided for @privacySends3.
  ///
  /// In vi, this message translates to:
  /// **'Thời điểm xảy ra, mã thiết bị ẩn danh'**
  String get privacySends3;

  /// No description provided for @privacyNever1.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung ghi chú, tiêu đề, bình luận'**
  String get privacyNever1;

  /// No description provided for @privacyNever2.
  ///
  /// In vi, this message translates to:
  /// **'Email, tên, mã đăng nhập (token)'**
  String get privacyNever2;

  /// No description provided for @featureOffTitle.
  ///
  /// In vi, this message translates to:
  /// **'{name} tạm thời tắt'**
  String featureOffTitle(String name);

  /// No description provided for @logoutDoneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng xuất'**
  String get logoutDoneTitle;

  /// No description provided for @logoutDoneText.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu của tài khoản vẫn nằm trên máy này; đăng nhập lại để dùng tiếp.'**
  String get logoutDoneText;

  /// No description provided for @logoutCleanText.
  ///
  /// In vi, this message translates to:
  /// **'Mọi thay đổi đã được đồng bộ. Dữ liệu của tài khoản vẫn nằm trên máy này; đăng nhập lại là thấy.'**
  String get logoutCleanText;

  /// No description provided for @logoutDirtyText.
  ///
  /// In vi, this message translates to:
  /// **'Còn thay đổi chưa gửi lên máy chủ. Đăng xuất không xóa chúng, nhưng chúng chỉ nằm trên máy này cho tới khi gửi được.'**
  String get logoutDirtyText;

  /// No description provided for @logoutTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất khỏi thiết bị này?'**
  String get logoutTitle;

  /// No description provided for @logoutUnsynced.
  ///
  /// In vi, this message translates to:
  /// **'{n} thay đổi chưa đồng bộ'**
  String logoutUnsynced(int n);

  /// No description provided for @logoutAck.
  ///
  /// In vi, this message translates to:
  /// **'Tôi hiểu các thay đổi chưa gửi vẫn ở trên máy này và sẽ gửi khi đăng nhập lại'**
  String get logoutAck;

  /// No description provided for @logoutSyncing.
  ///
  /// In vi, this message translates to:
  /// **'Đang đồng bộ…'**
  String get logoutSyncing;

  /// No description provided for @logoutSyncAndOut.
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ rồi đăng xuất'**
  String get logoutSyncAndOut;

  /// No description provided for @logoutSignOut.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất'**
  String get logoutSignOut;

  /// No description provided for @logoutLocalText.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang dùng chỉ trên máy này. Đăng xuất không xóa dữ liệu trên máy.'**
  String get logoutLocalText;

  /// No description provided for @logoutOffText.
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ đang tắt nên dữ liệu chỉ nằm trên máy này. Đăng xuất không xóa gì; đăng nhập lại là thấy.'**
  String get logoutOffText;

  /// No description provided for @logoutSyncFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đồng bộ xong. Bạn vẫn đang đăng nhập: kiểm tra mạng rồi thử lại, hoặc xem Trung tâm đồng bộ.'**
  String get logoutSyncFailed;

  /// No description provided for @logoutNeedsReview.
  ///
  /// In vi, this message translates to:
  /// **'{n} thay đổi bị từ chối hoặc xung đột, cần xem ở Trung tâm đồng bộ'**
  String logoutNeedsReview(int n);

  /// No description provided for @logoutKeepOut.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất, giữ {n} thay đổi trên máy'**
  String logoutKeepOut(int n);

  /// No description provided for @settingsSyncDisabled.
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ đang tắt'**
  String get settingsSyncDisabled;

  /// No description provided for @settingsSyncLocalOnly.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ trên máy này'**
  String get settingsSyncLocalOnly;

  /// No description provided for @logoutCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get logoutCancel;

  /// No description provided for @skeletonCaption.
  ///
  /// In vi, this message translates to:
  /// **'Đang hiện dữ liệu đã lưu trên máy…'**
  String get skeletonCaption;

  /// No description provided for @skeletonLoadingNotes.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải ghi chú'**
  String get skeletonLoadingNotes;

  /// No description provided for @commentsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận'**
  String get commentsTitle;

  /// No description provided for @commentsBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại ghi chú'**
  String get commentsBack;

  /// No description provided for @commentsBackToList.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại danh sách bình luận'**
  String get commentsBackToList;

  /// No description provided for @commentsRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get commentsRetry;

  /// No description provided for @commentsOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — bình luận được giữ trên máy và gửi khi có mạng'**
  String get commentsOffline;

  /// No description provided for @commentsUnavailableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận chưa khả dụng ở bản này'**
  String get commentsUnavailableTitle;

  /// No description provided for @commentsUnavailableText.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú vẫn dùng bình thường. Bình luận hiện chỉ có ở không gian chung; không gian cá nhân và ghi chú đang khóa chưa hỗ trợ.'**
  String get commentsUnavailableText;

  /// No description provided for @commentsLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được bình luận'**
  String get commentsLoadError;

  /// No description provided for @commentsLoadErrorText.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra kết nối rồi thử lại.'**
  String get commentsLoadErrorText;

  /// No description provided for @commentsNoAccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có quyền truy cập'**
  String get commentsNoAccessTitle;

  /// No description provided for @commentsNoAccessText.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền xem ghi chú này nên bình luận không được hiển thị.'**
  String get commentsNoAccessText;

  /// No description provided for @commentsToNotes.
  ///
  /// In vi, this message translates to:
  /// **'Về danh sách ghi chú'**
  String get commentsToNotes;

  /// No description provided for @commentsFilterAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get commentsFilterAll;

  /// No description provided for @commentsFilterMine.
  ///
  /// In vi, this message translates to:
  /// **'Tôi đã viết'**
  String get commentsFilterMine;

  /// No description provided for @commentsFilterMentions.
  ///
  /// In vi, this message translates to:
  /// **'@ Nhắc tôi'**
  String get commentsFilterMentions;

  /// No description provided for @commentsFilterOrphan.
  ///
  /// In vi, this message translates to:
  /// **'Mất neo'**
  String get commentsFilterOrphan;

  /// No description provided for @commentsCountOpen.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở · {n}'**
  String commentsCountOpen(int n);

  /// No description provided for @commentsCountResolved.
  ///
  /// In vi, this message translates to:
  /// **'Đã xử lý · {n}'**
  String commentsCountResolved(int n);

  /// No description provided for @commentsMeta.
  ///
  /// In vi, this message translates to:
  /// **'{n} bình luận · {when}'**
  String commentsMeta(int n, String when);

  /// No description provided for @commentsEmptyScope.
  ///
  /// In vi, this message translates to:
  /// **'Không có luồng nào khớp bộ lọc này.'**
  String get commentsEmptyScope;

  /// No description provided for @commentsOrphanBadge.
  ///
  /// In vi, this message translates to:
  /// **'Mất neo'**
  String get commentsOrphanBadge;

  /// No description provided for @commentsEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bình luận'**
  String get commentsEmptyTitle;

  /// No description provided for @commentsEmptyText.
  ///
  /// In vi, this message translates to:
  /// **'Thêm bình luận vào một đoạn để góp ý đúng chỗ.'**
  String get commentsEmptyText;

  /// No description provided for @commentsEmptyResolved.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bình luận nào đã xử lý.'**
  String get commentsEmptyResolved;

  /// No description provided for @commentsOrphans.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận của đoạn đã xóa'**
  String get commentsOrphans;

  /// No description provided for @commentsOrphansHint.
  ///
  /// In vi, this message translates to:
  /// **'Đoạn gốc đã bị xóa nhưng bình luận không mất: vẫn đọc, trả lời và xử lý được.'**
  String get commentsOrphansHint;

  /// No description provided for @commentsNewComment.
  ///
  /// In vi, this message translates to:
  /// **'Thêm bình luận'**
  String get commentsNewComment;

  /// No description provided for @commentsViewerHint.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ xem được bình luận. Người bình luận trở lên mới thêm và trả lời được.'**
  String get commentsViewerHint;

  /// No description provided for @commentsResolvedBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đã xử lý'**
  String get commentsResolvedBadge;

  /// No description provided for @commentsDeletedComment.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận đã xóa'**
  String get commentsDeletedComment;

  /// No description provided for @commentsUnknownAuthor.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên cũ'**
  String get commentsUnknownAuthor;

  /// No description provided for @commentsMe.
  ///
  /// In vi, this message translates to:
  /// **'Bạn'**
  String get commentsMe;

  /// No description provided for @commentsEdited.
  ///
  /// In vi, this message translates to:
  /// **'đã sửa'**
  String get commentsEdited;

  /// No description provided for @commentsNewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm bình luận'**
  String get commentsNewTitle;

  /// No description provided for @commentsPickBlock.
  ///
  /// In vi, this message translates to:
  /// **'Chọn đoạn để bình luận'**
  String get commentsPickBlock;

  /// No description provided for @commentsChangeBlock.
  ///
  /// In vi, this message translates to:
  /// **'Gắn vào đoạn khác'**
  String get commentsChangeBlock;

  /// No description provided for @commentsNoBlocks.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú chưa có đoạn nào để bình luận.'**
  String get commentsNoBlocks;

  /// No description provided for @commentsEmptyBlock.
  ///
  /// In vi, this message translates to:
  /// **'(đoạn trống)'**
  String get commentsEmptyBlock;

  /// No description provided for @commentsBodyHint.
  ///
  /// In vi, this message translates to:
  /// **'Viết bình luận…'**
  String get commentsBodyHint;

  /// No description provided for @commentsSend.
  ///
  /// In vi, this message translates to:
  /// **'Gửi bình luận'**
  String get commentsSend;

  /// No description provided for @commentsSending.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi…'**
  String get commentsSending;

  /// No description provided for @commentsInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Hãy viết nội dung bình luận.'**
  String get commentsInvalid;

  /// No description provided for @commentsFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gửi được. Thử lại sau.'**
  String get commentsFailed;

  /// No description provided for @commentsForbidden.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền bình luận.'**
  String get commentsForbidden;

  /// No description provided for @commentsThreadTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận'**
  String get commentsThreadTitle;

  /// No description provided for @commentsThreadNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy luồng bình luận'**
  String get commentsThreadNotFound;

  /// No description provided for @commentsThreadNotFoundText.
  ///
  /// In vi, this message translates to:
  /// **'Luồng này không còn trong ghi chú.'**
  String get commentsThreadNotFoundText;

  /// No description provided for @commentsOrphanBanner.
  ///
  /// In vi, this message translates to:
  /// **'Đoạn gốc đã bị xóa — bình luận vẫn còn'**
  String get commentsOrphanBanner;

  /// No description provided for @commentsAttach.
  ///
  /// In vi, this message translates to:
  /// **'Gắn vào đoạn khác'**
  String get commentsAttach;

  /// No description provided for @commentsResolve.
  ///
  /// In vi, this message translates to:
  /// **'Đánh dấu đã xử lý'**
  String get commentsResolve;

  /// No description provided for @commentsReopen.
  ///
  /// In vi, this message translates to:
  /// **'Mở lại'**
  String get commentsReopen;

  /// No description provided for @commentsReply.
  ///
  /// In vi, this message translates to:
  /// **'Gửi trả lời'**
  String get commentsReply;

  /// No description provided for @commentsReplyHint.
  ///
  /// In vi, this message translates to:
  /// **'Trả lời…'**
  String get commentsReplyHint;

  /// No description provided for @commentsEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa'**
  String get commentsEdit;

  /// No description provided for @commentsDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa'**
  String get commentsDelete;

  /// No description provided for @commentsSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get commentsSave;

  /// No description provided for @commentsCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get commentsCancel;

  /// No description provided for @commentsEditTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sửa bình luận'**
  String get commentsEditTitle;

  /// No description provided for @commentsDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa bình luận này?'**
  String get commentsDeleteTitle;

  /// No description provided for @commentsDeleteText.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận được thay bằng \"Bình luận đã xóa\"; các trả lời khác vẫn còn.'**
  String get commentsDeleteText;

  /// No description provided for @attachmentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tệp đính kèm'**
  String get attachmentTitle;

  /// No description provided for @attachmentBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get attachmentBack;

  /// No description provided for @attachmentAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm tệp'**
  String get attachmentAdd;

  /// No description provided for @attachmentOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — tệp mới xếp hàng, tự tải lên khi có mạng'**
  String get attachmentOffline;

  /// No description provided for @attachmentLimits.
  ///
  /// In vi, this message translates to:
  /// **'Tối đa 25 MB mỗi tệp · PDF, Word, Excel, PowerPoint, ảnh, văn bản.'**
  String get attachmentLimits;

  /// No description provided for @attachmentViewOnly.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem: xem được tệp, không thêm hay gỡ.'**
  String get attachmentViewOnly;

  /// No description provided for @attachmentEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tệp đính kèm'**
  String get attachmentEmptyTitle;

  /// No description provided for @attachmentEmptyText.
  ///
  /// In vi, this message translates to:
  /// **'Đính kèm PDF, Word, Excel, ảnh… để cả team cùng xem (tối đa 25 MB mỗi tệp).'**
  String get attachmentEmptyText;

  /// No description provided for @attachmentEmptyTextSolo.
  ///
  /// In vi, this message translates to:
  /// **'Đính kèm PDF, Word, Excel, ảnh… (tối đa 25 MB mỗi tệp).'**
  String get attachmentEmptyTextSolo;

  /// No description provided for @attachmentEmptyViewOnly.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú này chưa có tệp đính kèm.'**
  String get attachmentEmptyViewOnly;

  /// No description provided for @attachmentErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được tệp đính kèm'**
  String get attachmentErrorTitle;

  /// No description provided for @attachmentRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get attachmentRetry;

  /// No description provided for @attachmentWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Chờ mạng để tải lên'**
  String get attachmentWaiting;

  /// No description provided for @attachmentFailed.
  ///
  /// In vi, this message translates to:
  /// **'Tải lên thất bại — ghi chú không bị ảnh hưởng'**
  String get attachmentFailed;

  /// No description provided for @attachmentPickerUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Chọn tệp chưa khả dụng trên bản này.'**
  String get attachmentPickerUnavailable;

  /// No description provided for @attachmentPermDenied.
  ///
  /// In vi, this message translates to:
  /// **'Chưa được phép truy cập tệp. Hãy cho phép trong Cài đặt của máy rồi thử lại.'**
  String get attachmentPermDenied;

  /// No description provided for @imageCameraUnsupported.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh trực tiếp chưa có ở bản này. Hãy chọn ảnh từ thư viện.'**
  String get imageCameraUnsupported;

  /// No description provided for @attachmentNoteFallback.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get attachmentNoteFallback;

  /// No description provided for @imageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh trong ghi chú'**
  String get imageTitle;

  /// No description provided for @imageLibrary.
  ///
  /// In vi, this message translates to:
  /// **'Thư viện'**
  String get imageLibrary;

  /// No description provided for @imageCamera.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh'**
  String get imageCamera;

  /// No description provided for @imageOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — ảnh hiện trên máy bạn, người khác thấy sau khi tải lên'**
  String get imageOffline;

  /// No description provided for @imageHint.
  ///
  /// In vi, this message translates to:
  /// **'Chạm ảnh để xem toàn màn hình · nhấn đúp hoặc chụm hai ngón để phóng.'**
  String get imageHint;

  /// No description provided for @imageViewOnly.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem: xem được ảnh nhưng không thêm hay xóa.'**
  String get imageViewOnly;

  /// No description provided for @imageEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ảnh nào'**
  String get imageEmptyTitle;

  /// No description provided for @imageEmptyText.
  ///
  /// In vi, this message translates to:
  /// **'Thêm ảnh từ thư viện hoặc chụp mới để cả team cùng xem (tối đa 25 MB mỗi ảnh).'**
  String get imageEmptyText;

  /// No description provided for @imageEmptyTextSolo.
  ///
  /// In vi, this message translates to:
  /// **'Thêm ảnh từ thư viện hoặc chụp mới (tối đa 25 MB mỗi ảnh).'**
  String get imageEmptyTextSolo;

  /// No description provided for @imageEmptyViewOnly.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú này chưa có ảnh.'**
  String get imageEmptyViewOnly;

  /// No description provided for @imageErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được ảnh'**
  String get imageErrorTitle;

  /// No description provided for @imagePermTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cần quyền truy cập máy ảnh và ảnh'**
  String get imagePermTitle;

  /// No description provided for @imagePermText.
  ///
  /// In vi, this message translates to:
  /// **'{app} chỉ dùng máy ảnh và thư viện khi bạn chèn ảnh vào ghi chú. Ảnh không được tải lên nếu bạn không chèn. Bật quyền trong Cài đặt hệ thống rồi quay lại — ghi chú của bạn vẫn nguyên.'**
  String imagePermText(String app);

  /// No description provided for @imageLater.
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get imageLater;

  /// No description provided for @imageHowToEnable.
  ///
  /// In vi, this message translates to:
  /// **'Xem cách bật'**
  String get imageHowToEnable;

  /// No description provided for @imageSettingsHint.
  ///
  /// In vi, this message translates to:
  /// **'Hãy bật quyền máy ảnh và ảnh trong Cài đặt hệ thống.'**
  String get imageSettingsHint;

  /// No description provided for @imagePickerUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh chưa khả dụng trên bản này.'**
  String get imagePickerUnavailable;

  /// No description provided for @imageDeleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa ảnh khỏi ghi chú'**
  String get imageDeleted;

  /// No description provided for @imageClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get imageClose;

  /// No description provided for @imagePrev.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh trước'**
  String get imagePrev;

  /// No description provided for @imageNext.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh sau'**
  String get imageNext;

  /// No description provided for @imageZoomIn.
  ///
  /// In vi, this message translates to:
  /// **'Phóng to'**
  String get imageZoomIn;

  /// No description provided for @imageZoomOut.
  ///
  /// In vi, this message translates to:
  /// **'Thu nhỏ'**
  String get imageZoomOut;

  /// No description provided for @imageDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa ảnh khỏi ghi chú'**
  String get imageDelete;

  /// No description provided for @commentsRepliesNone.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có trả lời'**
  String get commentsRepliesNone;

  /// No description provided for @commentsReplies.
  ///
  /// In vi, this message translates to:
  /// **'{n} trả lời'**
  String commentsReplies(int n);

  /// No description provided for @commentsResolvedBy.
  ///
  /// In vi, this message translates to:
  /// **'Đã xử lý bởi {name}'**
  String commentsResolvedBy(String name);

  /// No description provided for @attachmentCountNone.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tệp'**
  String get attachmentCountNone;

  /// No description provided for @attachmentCount.
  ///
  /// In vi, this message translates to:
  /// **'{n} tệp · {size}'**
  String attachmentCount(int n, String size);

  /// No description provided for @attachmentRemoveLabel.
  ///
  /// In vi, this message translates to:
  /// **'Gỡ tệp {name}'**
  String attachmentRemoveLabel(String name);

  /// No description provided for @attachmentRetryLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại tải lên {name}'**
  String attachmentRetryLabel(String name);

  /// No description provided for @attachmentProblemTooLarge.
  ///
  /// In vi, this message translates to:
  /// **'Tệp “{name}” quá lớn: tối đa 25 MB mỗi tệp.'**
  String attachmentProblemTooLarge(String name);

  /// No description provided for @attachmentProblemTypeNotAllowed.
  ///
  /// In vi, this message translates to:
  /// **'Loại tệp “{name}” chưa được hỗ trợ. Hãy chọn PDF, Word, Excel, PowerPoint, ảnh hoặc văn bản.'**
  String attachmentProblemTypeNotAllowed(String name);

  /// No description provided for @attachmentProblemEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Tệp “{name}” đang trống (0 byte).'**
  String attachmentProblemEmpty(String name);

  /// No description provided for @attachmentProblemBadName.
  ///
  /// In vi, this message translates to:
  /// **'Tên tệp không hợp lệ. Đổi tên rồi thử lại.'**
  String get attachmentProblemBadName;

  /// No description provided for @imageCount.
  ///
  /// In vi, this message translates to:
  /// **'{n} ảnh'**
  String imageCount(int n);

  /// No description provided for @imageOpen.
  ///
  /// In vi, this message translates to:
  /// **'Xem ảnh {name}'**
  String imageOpen(String name);

  /// No description provided for @imageNotImage.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ thêm được ảnh ở đây: “{name}” không phải ảnh.'**
  String imageNotImage(String name);

  /// No description provided for @attachmentActionFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thực hiện được. Thử lại sau.'**
  String get attachmentActionFailed;

  /// No description provided for @imageDeleteFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xóa được ảnh. Thử lại sau.'**
  String get imageDeleteFailed;

  /// No description provided for @authChooseSignedIn.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập thành công'**
  String get authChooseSignedIn;

  /// No description provided for @authChooseSignedInTrial.
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng trên máy này (chưa đăng nhập tài khoản)'**
  String get authChooseSignedInTrial;

  /// No description provided for @authChooseJoinHintTrial.
  ///
  /// In vi, this message translates to:
  /// **'Bản thử chưa có máy chủ nên chưa mở được lời mời. Bạn vẫn tạo được không gian trên máy này.'**
  String get authChooseJoinHintTrial;

  /// No description provided for @authChooseTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu thế nào?'**
  String get authChooseTitle;

  /// No description provided for @authChooseLead.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cần một không gian làm việc để lưu lịch và ghi chú cùng team.'**
  String get authChooseLead;

  /// No description provided for @authChooseLater.
  ///
  /// In vi, this message translates to:
  /// **'Để sau — vào app trước'**
  String get authChooseLater;

  /// No description provided for @authChooseLaterHint.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tham gia không gian nào thì bạn sẽ thấy màn hình trống có hướng dẫn, không xem được dữ liệu của người khác.'**
  String get authChooseLaterHint;

  /// No description provided for @authChooseCreate.
  ///
  /// In vi, this message translates to:
  /// **'Tạo không gian làm việc'**
  String get authChooseCreate;

  /// No description provided for @authChooseCreateHint.
  ///
  /// In vi, this message translates to:
  /// **'Dành cho team mới: đặt tên, chọn màu, mời mọi người.'**
  String get authChooseCreateHint;

  /// No description provided for @authChooseJoin.
  ///
  /// In vi, this message translates to:
  /// **'Tôi có lời mời'**
  String get authChooseJoin;

  /// No description provided for @authChooseJoinHint.
  ///
  /// In vi, this message translates to:
  /// **'Dán liên kết mời mà đồng đội gửi cho bạn.'**
  String get authChooseJoinHint;

  /// No description provided for @authChooseJoinInput.
  ///
  /// In vi, this message translates to:
  /// **'Dán liên kết mời…'**
  String get authChooseJoinInput;

  /// No description provided for @authChooseJoinOpen.
  ///
  /// In vi, this message translates to:
  /// **'Xem lời mời'**
  String get authChooseJoinOpen;

  /// No description provided for @authConsentUserIdSample.
  ///
  /// In vi, this message translates to:
  /// **'\"a91f…c3e (ẩn danh / anonymous)\"'**
  String get authConsentUserIdSample;

  /// No description provided for @authConsentNoteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề ghi chú'**
  String get authConsentNoteTitle;

  /// No description provided for @authConsentNoteBody.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung ghi chú'**
  String get authConsentNoteBody;

  /// No description provided for @authConsentComments.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận'**
  String get authConsentComments;

  /// No description provided for @authConsentEmailName.
  ///
  /// In vi, this message translates to:
  /// **'Email, tên'**
  String get authConsentEmailName;

  /// No description provided for @authConsentAnonId.
  ///
  /// In vi, this message translates to:
  /// **'Mã ẩn danh'**
  String get authConsentAnonId;

  /// No description provided for @authConsentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có muốn giúp cải thiện {app}?'**
  String authConsentTitle(String app);

  /// No description provided for @authConsentLead.
  ///
  /// In vi, this message translates to:
  /// **'Chọn nào cũng được và mọi tính năng vẫn dùng đầy đủ. Chưa chọn thì app chưa gửi gì cả.'**
  String get authConsentLead;

  /// No description provided for @authConsentOnlyMeasure.
  ///
  /// In vi, this message translates to:
  /// **'Chúng tôi chỉ đo'**
  String get authConsentOnlyMeasure;

  /// No description provided for @authConsentMeasure1.
  ///
  /// In vi, this message translates to:
  /// **'Màn hình bạn mở, nút bạn chạm (ví dụ “tạo ghi chú”)'**
  String get authConsentMeasure1;

  /// No description provided for @authConsentMeasure2.
  ///
  /// In vi, this message translates to:
  /// **'Mẫu máy, hệ điều hành, phiên bản app'**
  String get authConsentMeasure2;

  /// No description provided for @authConsentMeasure3.
  ///
  /// In vi, this message translates to:
  /// **'Mã ẩn danh, không phải email'**
  String get authConsentMeasure3;

  /// No description provided for @authConsentNeverCollect.
  ///
  /// In vi, this message translates to:
  /// **'Không bao giờ thu'**
  String get authConsentNeverCollect;

  /// No description provided for @authConsentNever1.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung và tiêu đề ghi chú, bình luận'**
  String get authConsentNever1;

  /// No description provided for @authConsentNever2.
  ///
  /// In vi, this message translates to:
  /// **'Tên người, email, tên không gian làm việc'**
  String get authConsentNever2;

  /// No description provided for @authConsentNever3.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí, danh bạ, ảnh'**
  String get authConsentNever3;

  /// No description provided for @authConsentWhyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Để làm gì?'**
  String get authConsentWhyTitle;

  /// No description provided for @authConsentWhyText.
  ///
  /// In vi, this message translates to:
  /// **'Biết tính năng nào hay dùng, chỗ nào hay bị bỏ dở, để sửa app cho dễ dùng hơn. Không dùng để quảng cáo.'**
  String get authConsentWhyText;

  /// No description provided for @authConsentWhoTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ai nhận dữ liệu?'**
  String get authConsentWhoTitle;

  /// No description provided for @authConsentReadPolicy.
  ///
  /// In vi, this message translates to:
  /// **'Đọc chính sách quyền riêng tư'**
  String get authConsentReadPolicy;

  /// No description provided for @authConsentHideSample.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn sự kiện mẫu'**
  String get authConsentHideSample;

  /// No description provided for @authConsentShowSample.
  ///
  /// In vi, this message translates to:
  /// **'Xem một sự kiện mẫu'**
  String get authConsentShowSample;

  /// No description provided for @authConsentFooter.
  ///
  /// In vi, this message translates to:
  /// **'Nếu máy của bạn đang hạn chế theo dõi, app luôn tôn trọng cài đặt đó dù bạn chọn Đồng ý. Bạn đổi ý lúc nào cũng được ở Cài đặt › Quyền riêng tư.'**
  String get authConsentFooter;

  /// No description provided for @authConsentDecline.
  ///
  /// In vi, this message translates to:
  /// **'Không đồng ý'**
  String get authConsentDecline;

  /// No description provided for @authConsentAgree.
  ///
  /// In vi, this message translates to:
  /// **'Đồng ý'**
  String get authConsentAgree;

  /// No description provided for @authDelConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận xóa'**
  String get authDelConfirmTitle;

  /// No description provided for @authDelConfirmCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy, giữ tài khoản'**
  String get authDelConfirmCancel;

  /// No description provided for @authDelConfirmVerified.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác minh là bạn'**
  String get authDelConfirmVerified;

  /// No description provided for @authDelConfirmVerify.
  ///
  /// In vi, this message translates to:
  /// **'Xác minh đây là bạn'**
  String get authDelConfirmVerify;

  /// No description provided for @authDelConfirmHoldTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giữ nút để xóa tài khoản'**
  String get authDelConfirmHoldTitle;

  /// No description provided for @authDelConfirmHoldHint.
  ///
  /// In vi, this message translates to:
  /// **'Giữ khoảng 2 giây; thả sớm sẽ hủy'**
  String get authDelConfirmHoldHint;

  /// No description provided for @authDelConfirmTypeInstead.
  ///
  /// In vi, this message translates to:
  /// **'Không giữ được? Gõ xác nhận thay thế'**
  String get authDelConfirmTypeInstead;

  /// No description provided for @authDelConfirmTypePrompt.
  ///
  /// In vi, this message translates to:
  /// **'Gõ “XÓA” để xác nhận'**
  String get authDelConfirmTypePrompt;

  /// No description provided for @authDelConfirmWord.
  ///
  /// In vi, this message translates to:
  /// **'XÓA'**
  String get authDelConfirmWord;

  /// No description provided for @authDelConfirmFinal.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tài khoản vĩnh viễn'**
  String get authDelConfirmFinal;

  /// No description provided for @authDelConfirmReauth.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại bằng Google'**
  String get authDelConfirmReauth;

  /// No description provided for @authDelStepVerify.
  ///
  /// In vi, this message translates to:
  /// **'Xác minh'**
  String get authDelStepVerify;

  /// No description provided for @authDelStepHold.
  ///
  /// In vi, this message translates to:
  /// **'Giữ để xóa'**
  String get authDelStepHold;

  /// No description provided for @authDelHoldLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giữ để xóa tài khoản'**
  String get authDelHoldLabel;

  /// No description provided for @authDelDone1.
  ///
  /// In vi, this message translates to:
  /// **'Bản thử: chưa xóa gì thật, bạn chỉ bị đăng xuất khỏi thiết bị này'**
  String get authDelDone1;

  /// No description provided for @authDelDone2.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thu hồi quyền đăng nhập nào vì đây là bản không có máy chủ'**
  String get authDelDone2;

  /// No description provided for @authDelDoneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản đã được xóa'**
  String get authDelDoneTitle;

  /// No description provided for @authDelDoneLead.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã được đăng xuất khỏi thiết bị này. Cảm ơn bạn đã dùng {app}.'**
  String authDelDoneLead(String app);

  /// No description provided for @authDelTrialBefore.
  ///
  /// In vi, this message translates to:
  /// **'Bản thử: sẽ không có gì bị xóa thật, bạn chỉ được đăng xuất khỏi thiết bị này'**
  String get authDelTrialBefore;

  /// No description provided for @authDelDoneTitleTrial.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng xuất (bản thử)'**
  String get authDelDoneTitleTrial;

  /// No description provided for @authDelDoneLeadTrial.
  ///
  /// In vi, this message translates to:
  /// **'Bản thử không có máy chủ nên chưa có tài khoản nào bị xóa. Bạn chỉ được đăng xuất khỏi thiết bị này. Cảm ơn bạn đã dùng {app}.'**
  String authDelDoneLeadTrial(String app);

  /// No description provided for @authDelDoneNote.
  ///
  /// In vi, this message translates to:
  /// **'Nếu đổi ý, bạn có thể đăng ký lại — nhưng đó sẽ là tài khoản mới, dữ liệu cũ không khôi phục được.'**
  String get authDelDoneNote;

  /// No description provided for @authDelDoneBack.
  ///
  /// In vi, this message translates to:
  /// **'Về màn hình đăng nhập'**
  String get authDelDoneBack;

  /// No description provided for @authDelInfo0Title.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú, lịch và việc của riêng bạn bị xóa'**
  String get authDelInfo0Title;

  /// No description provided for @authDelInfo0Text.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú, sự kiện, việc, thẻ, mẫu và thư mục trong không gian cá nhân của bạn trên máy chủ bị xóa vĩnh viễn, không khôi phục được. Muốn giữ bản sao, hãy chọn “Xuất dữ liệu trước” bên dưới.'**
  String get authDelInfo0Text;

  /// No description provided for @authDelInfo1Title.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ, ảnh và email của bạn bị xóa'**
  String get authDelInfo1Title;

  /// No description provided for @authDelInfo1Text.
  ///
  /// In vi, this message translates to:
  /// **'Tên, ảnh đại diện, email và cài đặt cá nhân bị xóa khỏi hệ thống. Bạn không đăng nhập lại được bằng tài khoản này.'**
  String get authDelInfo1Text;

  /// No description provided for @authDelInfo2Title.
  ///
  /// In vi, this message translates to:
  /// **'Bạn bị loại khỏi mọi không gian làm việc'**
  String get authDelInfo2Title;

  /// No description provided for @authDelInfo2Text.
  ///
  /// In vi, this message translates to:
  /// **'Bạn rời mọi không gian chung. Không gian bạn làm chủ phải chuyển quyền hoặc xóa trước (bước tiếp theo).'**
  String get authDelInfo2Text;

  /// No description provided for @authDelInfo3Title.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung bạn tạo ở lại cho team'**
  String get authDelInfo3Title;

  /// No description provided for @authDelInfo3Text.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú, bình luận bạn đã viết trong không gian chung vẫn ở lại để team không mất việc. Tên bạn hiển thị là “Thành viên cũ”.'**
  String get authDelInfo3Text;

  /// No description provided for @authDelInfo4Title.
  ///
  /// In vi, this message translates to:
  /// **'Cách đăng nhập của bạn mất hiệu lực'**
  String get authDelInfo4Title;

  /// No description provided for @authDelInfo4Text.
  ///
  /// In vi, this message translates to:
  /// **'Nếu bạn đăng nhập bằng Apple, quyền Sign in with Apple đã cấp cho app bị thu hồi; nếu thu hồi lỗi, việc xóa dừng lại để bạn thử lại. Đăng nhập Google chỉ mất vì tài khoản bị xóa.'**
  String get authDelInfo4Text;

  /// No description provided for @authDelInfo5Title.
  ///
  /// In vi, this message translates to:
  /// **'Bạn bị đăng xuất, dữ liệu trên máy được giữ'**
  String get authDelInfo5Title;

  /// No description provided for @authDelInfo5Text.
  ///
  /// In vi, this message translates to:
  /// **'Bạn bị đăng xuất khỏi thiết bị này. Dữ liệu đang có trên máy KHÔNG bị xóa; chỉ dữ liệu trên máy chủ bị xóa. Thời hạn xóa hoàn toàn trên máy chủ theo Chính sách quyền riêng tư.'**
  String get authDelInfo5Text;

  /// No description provided for @authDelInfoTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tài khoản'**
  String get authDelInfoTitle;

  /// No description provided for @authDelInfoKeep.
  ///
  /// In vi, this message translates to:
  /// **'Giữ tài khoản'**
  String get authDelInfoKeep;

  /// No description provided for @authDelInfoContinue.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục xóa'**
  String get authDelInfoContinue;

  /// No description provided for @authDelInfoHeading.
  ///
  /// In vi, this message translates to:
  /// **'Trước khi xóa, bạn nên biết'**
  String get authDelInfoHeading;

  /// No description provided for @authDelInfoLead.
  ///
  /// In vi, this message translates to:
  /// **'Việc này không hoàn tác được. Chạm từng mục để xem chi tiết.'**
  String get authDelInfoLead;

  /// No description provided for @authDelInfoExportAsk.
  ///
  /// In vi, this message translates to:
  /// **'Muốn giữ bản sao dữ liệu?'**
  String get authDelInfoExportAsk;

  /// No description provided for @authDelInfoExport.
  ///
  /// In vi, this message translates to:
  /// **'Xuất dữ liệu trước'**
  String get authDelInfoExport;

  /// No description provided for @authDelInfoAccount.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang xóa tài khoản {email}.'**
  String authDelInfoAccount(String email);

  /// No description provided for @authDelOwnerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xử lý không gian của bạn'**
  String get authDelOwnerTitle;

  /// No description provided for @authDelOwnerCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get authDelOwnerCancel;

  /// No description provided for @authDelOwnerContinue.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get authDelOwnerContinue;

  /// No description provided for @authDelOwnerBanner.
  ///
  /// In vi, this message translates to:
  /// **'Bạn là chủ sở hữu nên chưa xóa được tài khoản. Mỗi không gian cần một chủ sở hữu — hãy chuyển quyền hoặc xóa không gian.'**
  String get authDelOwnerBanner;

  /// No description provided for @authDelOwnerAllDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã xử lý xong'**
  String get authDelOwnerAllDone;

  /// No description provided for @authDelOwnerSub.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi không gian cần một chủ sở hữu hoặc bị xóa'**
  String get authDelOwnerSub;

  /// No description provided for @authDelOwnerTransfer.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển quyền'**
  String get authDelOwnerTransfer;

  /// No description provided for @authDelOwnerDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa không gian'**
  String get authDelOwnerDelete;

  /// No description provided for @authDelOwnerRoleEditor.
  ///
  /// In vi, this message translates to:
  /// **'Người chỉnh sửa'**
  String get authDelOwnerRoleEditor;

  /// No description provided for @authAuthBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get authAuthBack;

  /// No description provided for @authIntroTitle1.
  ///
  /// In vi, this message translates to:
  /// **'Cả team dùng chung ghi chú'**
  String get authIntroTitle1;

  /// No description provided for @authIntroTitle2.
  ///
  /// In vi, this message translates to:
  /// **'Lịch và ghi chú đi liền nhau'**
  String get authIntroTitle2;

  /// No description provided for @authIntroTitle3.
  ///
  /// In vi, this message translates to:
  /// **'Mất mạng vẫn làm việc'**
  String get authIntroTitle3;

  /// No description provided for @authIntroText1.
  ///
  /// In vi, this message translates to:
  /// **'Bật đồng bộ là mọi người trong không gian thấy cùng một bản.'**
  String get authIntroText1;

  /// No description provided for @authIntroText2.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi sự kiện có sẵn một trang ghi chú: chương trình, quyết định, công việc.'**
  String get authIntroText2;

  /// No description provided for @authIntroText3.
  ///
  /// In vi, this message translates to:
  /// **'Cứ viết và sửa trên máy; khi đã bật đồng bộ, thay đổi tự gửi đi lúc có mạng.'**
  String get authIntroText3;

  /// No description provided for @authIntroSkip.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua'**
  String get authIntroSkip;

  /// No description provided for @authIntroStart.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu'**
  String get authIntroStart;

  /// No description provided for @authIntroNext.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp'**
  String get authIntroNext;

  /// No description provided for @authDemoAvatarJa.
  ///
  /// In vi, this message translates to:
  /// **'田'**
  String get authDemoAvatarJa;

  /// No description provided for @authDemoMeetingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Họp kế hoạch quý 4'**
  String get authDemoMeetingTitle;

  /// No description provided for @authDemoMeetingGoal.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu: ra bản beta trước 15/12'**
  String get authDemoMeetingGoal;

  /// No description provided for @authDemoJaComment.
  ///
  /// In vi, this message translates to:
  /// **'日本語UIの確認お願い'**
  String get authDemoJaComment;

  /// No description provided for @authIntroEventLine.
  ///
  /// In vi, this message translates to:
  /// **'09:00  Họp kế hoạch quý 4'**
  String get authIntroEventLine;

  /// No description provided for @authDemoRoom.
  ///
  /// In vi, this message translates to:
  /// **'Phòng Sen · 3F'**
  String get authDemoRoom;

  /// No description provided for @authIntroEventNotes.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú của sự kiện'**
  String get authIntroEventNotes;

  /// No description provided for @authDemoTask1.
  ///
  /// In vi, this message translates to:
  /// **'Chốt phạm vi'**
  String get authDemoTask1;

  /// No description provided for @authDemoTask2.
  ///
  /// In vi, this message translates to:
  /// **'Gửi báo giá cho Kuma'**
  String get authDemoTask2;

  /// No description provided for @authDemoJaTask.
  ///
  /// In vi, this message translates to:
  /// **'議事録を共有する'**
  String get authDemoJaTask;

  /// No description provided for @authIntroSynced.
  ///
  /// In vi, this message translates to:
  /// **'Đã đồng bộ'**
  String get authIntroSynced;

  /// No description provided for @authIntroOnline.
  ///
  /// In vi, this message translates to:
  /// **'Đang có mạng'**
  String get authIntroOnline;

  /// No description provided for @authIntroTryOffline.
  ///
  /// In vi, this message translates to:
  /// **'Thử tắt mạng'**
  String get authIntroTryOffline;

  /// No description provided for @authLegalTabPrivacy.
  ///
  /// In vi, this message translates to:
  /// **'Quyền riêng tư'**
  String get authLegalTabPrivacy;

  /// No description provided for @authLegalTabTerms.
  ///
  /// In vi, this message translates to:
  /// **'Điều khoản'**
  String get authLegalTabTerms;

  /// No description provided for @authLegalTabSupport.
  ///
  /// In vi, this message translates to:
  /// **'Hỗ trợ'**
  String get authLegalTabSupport;

  /// No description provided for @authLegalP1Title.
  ///
  /// In vi, this message translates to:
  /// **'Chúng tôi thu thập gì'**
  String get authLegalP1Title;

  /// No description provided for @authLegalP1Text.
  ///
  /// In vi, this message translates to:
  /// **'Tên, email và ảnh từ tài khoản Google/Apple khi bạn cho phép; nội dung ghi chú, lịch bạn tạo; thông tin thiết bị cần để đồng bộ.'**
  String get authLegalP1Text;

  /// No description provided for @authLegalP2Title.
  ///
  /// In vi, this message translates to:
  /// **'Dùng dữ liệu để làm gì'**
  String get authLegalP2Title;

  /// No description provided for @authLegalP2Text.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ để vận hành app: đăng nhập, đồng bộ, thông báo. Không bán dữ liệu và không dùng nội dung ghi chú để quảng cáo.'**
  String get authLegalP2Text;

  /// No description provided for @authLegalP3Title.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ với ai'**
  String get authLegalP3Title;

  /// No description provided for @authLegalP3Text.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên cùng không gian làm việc thấy nội dung theo vai trò. Nhà cung cấp hạ tầng chỉ xử lý theo hợp đồng.'**
  String get authLegalP3Text;

  /// No description provided for @authLegalP4Title.
  ///
  /// In vi, this message translates to:
  /// **'Quyền của bạn và xóa dữ liệu'**
  String get authLegalP4Title;

  /// No description provided for @authLegalP4Text.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể xuất dữ liệu và xóa tài khoản ngay trong app. Thời hạn xóa hoàn tất theo Chính sách quyền riêng tư.'**
  String get authLegalP4Text;

  /// No description provided for @authLegalT1Title.
  ///
  /// In vi, this message translates to:
  /// **'Chấp nhận điều khoản'**
  String get authLegalT1Title;

  /// No description provided for @authLegalT1Text.
  ///
  /// In vi, this message translates to:
  /// **'Khi đăng nhập và dùng app, bạn đồng ý với các điều khoản này. Nếu không đồng ý, vui lòng không dùng app.'**
  String get authLegalT1Text;

  /// No description provided for @authLegalT2Title.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản và không gian'**
  String get authLegalT2Title;

  /// No description provided for @authLegalT2Text.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chịu trách nhiệm về tài khoản của mình. Chủ sở hữu quản lý thành viên và quyền trong không gian làm việc.'**
  String get authLegalT2Text;

  /// No description provided for @authLegalT3Title.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung của bạn'**
  String get authLegalT3Title;

  /// No description provided for @authLegalT3Text.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung thuộc về bạn và team của bạn. Không đăng nội dung vi phạm pháp luật hoặc lạm dụng người khác.'**
  String get authLegalT3Text;

  /// No description provided for @authLegalT4Title.
  ///
  /// In vi, this message translates to:
  /// **'Chấm dứt và thay đổi'**
  String get authLegalT4Title;

  /// No description provided for @authLegalT4Text.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể xóa tài khoản bất cứ lúc nào. Khi điều khoản thay đổi quan trọng, app sẽ thông báo trước.'**
  String get authLegalT4Text;

  /// No description provided for @authLegalS1Title.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ hỗ trợ'**
  String get authLegalS1Title;

  /// No description provided for @authLegalS1Text.
  ///
  /// In vi, this message translates to:
  /// **'Gửi email và kèm số phiên bản bên dưới để chúng tôi hỗ trợ nhanh hơn. Hỗ trợ bằng tiếng Việt, English, 日本語 (giờ làm việc).'**
  String get authLegalS1Text;

  /// No description provided for @authLegalS1TextNoEmail.
  ///
  /// In vi, this message translates to:
  /// **'Bản này chưa có địa chỉ email hỗ trợ. Khi có, địa chỉ sẽ hiện ở đây; hãy gửi kèm số phiên bản bên dưới.'**
  String get authLegalS1TextNoEmail;

  /// No description provided for @authLegalS2Title.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo nội dung lạm dụng'**
  String get authLegalS2Title;

  /// No description provided for @authLegalS2Text.
  ///
  /// In vi, this message translates to:
  /// **'Gặp nội dung hoặc người dùng lạm dụng? Gửi báo cáo từ trong app chưa mở ở bản này.'**
  String get authLegalS2Text;

  /// No description provided for @authLegalS3Text.
  ///
  /// In vi, this message translates to:
  /// **'Xóa trong app (Hồ sơ › Xóa tài khoản). Nếu không còn thiết bị, cài lại app trên máy khác, đăng nhập rồi xóa; gửi yêu cầu xóa qua web chưa mở.'**
  String get authLegalS3Text;

  /// No description provided for @authLegalTitle.
  ///
  /// In vi, this message translates to:
  /// **'Pháp lý và hỗ trợ'**
  String get authLegalTitle;

  /// No description provided for @authLegalDraftNote.
  ///
  /// In vi, this message translates to:
  /// **'Đây là bản nháp, chưa phải văn bản chính thức. Khi có bản chính thức, nội dung này sẽ được thay. Trang mở theo ngôn ngữ giao diện của bạn.'**
  String get authLegalDraftNote;

  /// No description provided for @authLegalUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật lần cuối: 25/10/2026 (bản nháp)'**
  String get authLegalUpdated;

  /// No description provided for @authLegalAddressNote.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ thử — chờ tên miền thật'**
  String get authLegalAddressNote;

  /// No description provided for @authLegalCopyEmail.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép email'**
  String get authLegalCopyEmail;

  /// No description provided for @authLegalCopyVersion.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép phiên bản: {v}'**
  String authLegalCopyVersion(String v);

  /// No description provided for @authLegalCopiedVersion.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép phiên bản {v}'**
  String authLegalCopiedVersion(String v);

  /// No description provided for @authLoginErrNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Không có mạng. Kiểm tra kết nối rồi thử lại.'**
  String get authLoginErrNetwork;

  /// No description provided for @authLoginErrDeleted.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản này đã bị xóa.'**
  String get authLoginErrDeleted;

  /// No description provided for @authLoginErrExpired.
  ///
  /// In vi, this message translates to:
  /// **'Phiên đăng nhập đã hết hạn. Hãy đăng nhập lại.'**
  String get authLoginErrExpired;

  /// No description provided for @authLoginErrUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập chưa thành công. Hãy thử lại.'**
  String get authLoginErrUnknown;

  /// No description provided for @authLoginTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chào mừng bạn'**
  String get authLoginTitle;

  /// No description provided for @authLoginLead.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập để cả team cùng xem lịch và ghi chú.'**
  String get authLoginLead;

  /// No description provided for @authLoginLocalButton.
  ///
  /// In vi, this message translates to:
  /// **'Dùng trên máy này'**
  String get authLoginLocalButton;

  /// No description provided for @authLoginLocalNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú và dữ liệu của bạn ở lại trong máy này, chưa đồng bộ lên đám mây. Đăng nhập tài khoản sẽ có khi bản này hỗ trợ đồng bộ.'**
  String get authLoginLocalNote;

  /// No description provided for @authLoginAgreePre.
  ///
  /// In vi, this message translates to:
  /// **'Khi tiếp tục, bạn đồng ý với '**
  String get authLoginAgreePre;

  /// No description provided for @authLoginAnd.
  ///
  /// In vi, this message translates to:
  /// **' và '**
  String get authLoginAnd;

  /// No description provided for @authLoginPrivacyLink.
  ///
  /// In vi, this message translates to:
  /// **'Chính sách quyền riêng tư'**
  String get authLoginPrivacyLink;

  /// No description provided for @authProfileTzHanoi.
  ///
  /// In vi, this message translates to:
  /// **'Hà Nội · Asia/Ho_Chi_Minh (UTC+7)'**
  String get authProfileTzHanoi;

  /// No description provided for @authProfileTzTokyo.
  ///
  /// In vi, this message translates to:
  /// **'東京 · Asia/Tokyo (UTC+9)'**
  String get authProfileTzTokyo;

  /// No description provided for @authProfileTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ'**
  String get authProfileTitle;

  /// No description provided for @authProfileName.
  ///
  /// In vi, this message translates to:
  /// **'Tên hiển thị'**
  String get authProfileName;

  /// No description provided for @authProfileEmailHelp.
  ///
  /// In vi, this message translates to:
  /// **'Lấy từ tài khoản Google, không sửa ở đây.'**
  String get authProfileEmailHelp;

  /// No description provided for @authProfileLanguage.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get authProfileLanguage;

  /// No description provided for @authProfileLanguageHelp.
  ///
  /// In vi, this message translates to:
  /// **'Cùng một giá trị với Cài đặt › Ngôn ngữ.'**
  String get authProfileLanguageHelp;

  /// No description provided for @authProfileTz.
  ///
  /// In vi, this message translates to:
  /// **'Múi giờ'**
  String get authProfileTz;

  /// No description provided for @authProfileAccountHead.
  ///
  /// In vi, this message translates to:
  /// **'TÀI KHOẢN'**
  String get authProfileAccountHead;

  /// No description provided for @authProfileLogout.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất'**
  String get authProfileLogout;

  /// No description provided for @authProfileUndo.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get authProfileUndo;

  /// No description provided for @authProfileSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get authProfileSave;

  /// No description provided for @authProfileSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu hồ sơ'**
  String get authProfileSaved;

  /// No description provided for @authProfileNotShared.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu trên máy này. Tên sẽ tự cập nhật lên tài khoản khi có mạng'**
  String get authProfileNotShared;

  /// No description provided for @authProfileNameEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tên hiển thị'**
  String get authProfileNameEmpty;

  /// No description provided for @authProfileNameTooLong.
  ///
  /// In vi, this message translates to:
  /// **'Tên quá dài (tối đa 40 ký tự)'**
  String get authProfileNameTooLong;

  /// No description provided for @authExpiredDeletedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản không còn tồn tại'**
  String get authExpiredDeletedTitle;

  /// No description provided for @authExpiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phiên đăng nhập đã hết hạn'**
  String get authExpiredTitle;

  /// No description provided for @authExpiredDeletedLead.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản này đã bị xóa nên không thể vào tiếp. Bạn có thể đăng nhập bằng tài khoản khác.'**
  String get authExpiredDeletedLead;

  /// No description provided for @authExpiredLead.
  ///
  /// In vi, this message translates to:
  /// **'Hãy đăng nhập lại để tiếp tục. Chỉ mất vài giây.'**
  String get authExpiredLead;

  /// No description provided for @authExpiredKept.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu trên máy vẫn còn. Thay đổi chưa đồng bộ (nếu có) sẽ được gửi sau khi bạn đăng nhập lại.'**
  String get authExpiredKept;

  /// No description provided for @authExpiredSigningIn.
  ///
  /// In vi, this message translates to:
  /// **'Đang đăng nhập…'**
  String get authExpiredSigningIn;

  /// No description provided for @authExpiredContinueWith.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục với'**
  String get authExpiredContinueWith;

  /// No description provided for @authExpiredOther.
  ///
  /// In vi, this message translates to:
  /// **'Dùng cách đăng nhập khác'**
  String get authExpiredOther;

  /// No description provided for @authExpiredFooter.
  ///
  /// In vi, this message translates to:
  /// **'Vì lý do an toàn, app hỏi lại sau một thời gian dài không dùng.'**
  String get authExpiredFooter;

  /// No description provided for @authWelcomeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chào mừng đến {app}'**
  String authWelcomeTitle(String app);

  /// No description provided for @authWelcomeLead.
  ///
  /// In vi, this message translates to:
  /// **'Lịch và ghi chú cho cả team — dùng chung ghi chú, cùng lên lịch, mất mạng vẫn làm việc.'**
  String get authWelcomeLead;

  /// No description provided for @authWelcomeDate.
  ///
  /// In vi, this message translates to:
  /// **'Thứ Tư, 21/10/2026 · 14:30'**
  String get authWelcomeDate;

  /// No description provided for @authWelcomeLangLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ: '**
  String get authWelcomeLangLabel;

  /// No description provided for @authWelcomeChangeLang.
  ///
  /// In vi, this message translates to:
  /// **'Đổi ngôn ngữ'**
  String get authWelcomeChangeLang;

  /// No description provided for @authWelcomeLangHint.
  ///
  /// In vi, this message translates to:
  /// **'Đã chọn sẵn theo ngôn ngữ của máy. Chạm ngôn ngữ khác để xem thử ngay.'**
  String get authWelcomeLangHint;

  /// No description provided for @authWelcomeLangNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú bạn viết giữ nguyên, không bị dịch. Đổi lại được trong Cài đặt.'**
  String get authWelcomeLangNote;

  /// No description provided for @authWelcomeToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get authWelcomeToday;

  /// No description provided for @authWelcomeNotes.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get authWelcomeNotes;

  /// No description provided for @authWelcomeNotesCount.
  ///
  /// In vi, this message translates to:
  /// **'3 ghi chú'**
  String get authWelcomeNotesCount;

  /// No description provided for @authWelcomeRow1Sub.
  ///
  /// In vi, this message translates to:
  /// **'Công việc: Gửi báo giá'**
  String get authWelcomeRow1Sub;

  /// No description provided for @authDemoJaNote.
  ///
  /// In vi, this message translates to:
  /// **'顧客インタビューまとめ'**
  String get authDemoJaNote;

  /// No description provided for @authWelcomeCreate.
  ///
  /// In vi, this message translates to:
  /// **'Tạo ghi chú'**
  String get authWelcomeCreate;

  /// No description provided for @authSignInGoogle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập bằng Google'**
  String get authSignInGoogle;

  /// No description provided for @authSignInApple.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập bằng Apple'**
  String get authSignInApple;

  /// No description provided for @authLoginAgreePost.
  ///
  /// In vi, this message translates to:
  /// **'.'**
  String get authLoginAgreePost;

  /// No description provided for @authDelOwnerRemain.
  ///
  /// In vi, this message translates to:
  /// **'Còn {n} việc cần xử lý'**
  String authDelOwnerRemain(int n);

  /// No description provided for @authConsentIncluded.
  ///
  /// In vi, this message translates to:
  /// **'{label}: có'**
  String authConsentIncluded(String label);

  /// No description provided for @authConsentNotIncluded.
  ///
  /// In vi, this message translates to:
  /// **'{label}: không có'**
  String authConsentNotIncluded(String label);

  /// No description provided for @syncConflictDoneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xung đột này đã được xử lý'**
  String get syncConflictDoneTitle;

  /// No description provided for @syncConflictDoneBody.
  ///
  /// In vi, this message translates to:
  /// **'Không còn gì cần gộp ở đây.'**
  String get syncConflictDoneBody;

  /// No description provided for @syncBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get syncBack;

  /// No description provided for @syncMergeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gộp thay đổi'**
  String get syncMergeTitle;

  /// No description provided for @syncConflictLabel.
  ///
  /// In vi, this message translates to:
  /// **'Xung đột'**
  String get syncConflictLabel;

  /// No description provided for @syncConflictLoadFail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa mở được xung đột'**
  String get syncConflictLoadFail;

  /// No description provided for @syncYourChangesSafe.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi của bạn vẫn an toàn trên máy.'**
  String get syncYourChangesSafe;

  /// No description provided for @syncRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get syncRetry;

  /// No description provided for @syncLater.
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get syncLater;

  /// No description provided for @syncSaveMerge.
  ///
  /// In vi, this message translates to:
  /// **'Lưu bản gộp'**
  String get syncSaveMerge;

  /// No description provided for @syncMergedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã gộp xong'**
  String get syncMergedTitle;

  /// No description provided for @syncMergedBody.
  ///
  /// In vi, this message translates to:
  /// **'Bản gộp đã lưu trên máy và sẽ được gửi lên máy chủ khi có mạng.'**
  String get syncMergedBody;

  /// No description provided for @syncMergeSaveFail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu được bản gộp. Thử lại nhé.'**
  String get syncMergeSaveFail;

  /// No description provided for @syncPillMine.
  ///
  /// In vi, this message translates to:
  /// **'Của bạn'**
  String get syncPillMine;

  /// No description provided for @syncPillTheirs.
  ///
  /// In vi, this message translates to:
  /// **'Của đồng đội'**
  String get syncPillTheirs;

  /// No description provided for @syncPillAuto.
  ///
  /// In vi, this message translates to:
  /// **'Tự gộp'**
  String get syncPillAuto;

  /// No description provided for @syncPanelMineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bản của bạn'**
  String get syncPanelMineTitle;

  /// No description provided for @syncPanelMineSub.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi trên máy này'**
  String get syncPanelMineSub;

  /// No description provided for @syncPanelTheirsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bản của đồng đội'**
  String get syncPanelTheirsTitle;

  /// No description provided for @syncPanelTheirsSub.
  ///
  /// In vi, this message translates to:
  /// **'Bản đã có trên máy chủ'**
  String get syncPanelTheirsSub;

  /// No description provided for @syncKeptAll.
  ///
  /// In vi, this message translates to:
  /// **'chỉnh sửa đều có trong bản gộp — không mất chữ nào'**
  String get syncKeptAll;

  /// No description provided for @syncKeptSome.
  ///
  /// In vi, this message translates to:
  /// **'chỉnh sửa trong bản gộp. Phần còn lại sẽ không có trong bản gộp.'**
  String get syncKeptSome;

  /// No description provided for @syncReviewHint.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể xem lại bản của bạn và bản của đồng đội ở các tab phía trên trước khi lưu.'**
  String get syncReviewHint;

  /// No description provided for @syncTabMerge.
  ///
  /// In vi, this message translates to:
  /// **'Bản gộp'**
  String get syncTabMerge;

  /// No description provided for @syncTheirsInitial.
  ///
  /// In vi, this message translates to:
  /// **'Đ'**
  String get syncTheirsInitial;

  /// No description provided for @syncMineInitial.
  ///
  /// In vi, this message translates to:
  /// **'B'**
  String get syncMineInitial;

  /// No description provided for @syncOverlapChip.
  ///
  /// In vi, this message translates to:
  /// **'Trùng chỗ'**
  String get syncOverlapChip;

  /// No description provided for @syncMergePanelTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bản gộp (sẽ lưu)'**
  String get syncMergePanelTitle;

  /// No description provided for @syncMergePanelSub.
  ///
  /// In vi, this message translates to:
  /// **'Chọn cách gộp ở các chỗ trùng'**
  String get syncMergePanelSub;

  /// No description provided for @syncKeepBoth.
  ///
  /// In vi, this message translates to:
  /// **'Giữ cả hai'**
  String get syncKeepBoth;

  /// No description provided for @syncPendingAllSentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mọi thay đổi đã được gửi'**
  String get syncPendingAllSentTitle;

  /// No description provided for @syncBackToCenter.
  ///
  /// In vi, this message translates to:
  /// **'Về trung tâm đồng bộ'**
  String get syncBackToCenter;

  /// No description provided for @syncWaitNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Chờ có mạng'**
  String get syncWaitNetwork;

  /// No description provided for @syncSending.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi…'**
  String get syncSending;

  /// No description provided for @syncSyncNow.
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ ngay'**
  String get syncSyncNow;

  /// No description provided for @syncPendingOfflineBanner.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — thay đổi nằm trong hàng đợi'**
  String get syncPendingOfflineBanner;

  /// No description provided for @syncPendingOnlineBanner.
  ///
  /// In vi, this message translates to:
  /// **'Có mạng — tự đồng bộ'**
  String get syncPendingOnlineBanner;

  /// No description provided for @syncQueueTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hàng đợi'**
  String get syncQueueTitle;

  /// No description provided for @syncQueueLoadFail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đọc được hàng đợi'**
  String get syncQueueLoadFail;

  /// No description provided for @syncQueueLoadFailBody.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi của bạn vẫn an toàn trên máy. Hãy thử lại sau ít giây.'**
  String get syncQueueLoadFailBody;

  /// No description provided for @syncPendingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi chưa đồng bộ'**
  String get syncPendingTitle;

  /// No description provided for @syncPendingKeptNote.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi được giữ trên máy: tắt app, hết pin hay khởi động lại máy cũng không mất.'**
  String get syncPendingKeptNote;

  /// No description provided for @syncDiscardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ nội dung này?'**
  String get syncDiscardTitle;

  /// No description provided for @syncDiscardBody.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung bạn đã nhập sẽ bị xóa khỏi máy này và không khôi phục được.'**
  String get syncDiscardBody;

  /// No description provided for @syncDiscard.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ'**
  String get syncDiscard;

  /// No description provided for @syncCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get syncCancel;

  /// No description provided for @syncRejKeptTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo ghi chú mới'**
  String get syncRejKeptTitle;

  /// No description provided for @syncRejDiscardedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã bỏ thay đổi'**
  String get syncRejDiscardedTitle;

  /// No description provided for @syncRejKeptBody.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung của bạn được giữ thành ghi chú mới và sẽ được gửi lên máy chủ khi có mạng.'**
  String get syncRejKeptBody;

  /// No description provided for @syncRejDiscardedBody.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung đã được xóa khỏi máy này.'**
  String get syncRejDiscardedBody;

  /// No description provided for @syncOpenNewNote.
  ///
  /// In vi, this message translates to:
  /// **'Mở ghi chú mới'**
  String get syncOpenNewNote;

  /// No description provided for @syncRejDoneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi này đã được xử lý'**
  String get syncRejDoneTitle;

  /// No description provided for @syncRejDoneBody.
  ///
  /// In vi, this message translates to:
  /// **'Không còn gì cần làm ở đây.'**
  String get syncRejDoneBody;

  /// No description provided for @syncRejTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi “{title}” không được áp dụng'**
  String syncRejTitle(String title);

  /// No description provided for @syncRejReasonPermission.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không còn quyền sửa ở không gian này. Chép lại nội dung nếu cần, hoặc nhờ chủ không gian cấp lại quyền.'**
  String get syncRejReasonPermission;

  /// No description provided for @syncRejReasonLocked.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú đang khóa nên phần này không được gửi ra khỏi máy. Chép lại nội dung nếu cần, rồi bỏ thay đổi.'**
  String get syncRejReasonLocked;

  /// No description provided for @syncRejReasonGone.
  ///
  /// In vi, this message translates to:
  /// **'Mục này không còn trên máy chủ, có thể đã bị người khác xóa. Giữ lại nội dung bạn cần rồi bỏ thay đổi.'**
  String get syncRejReasonGone;

  /// No description provided for @syncRejReasonPurged.
  ///
  /// In vi, this message translates to:
  /// **'Mục này đã bị xóa vĩnh viễn ở nơi khác. Giữ lại nội dung bạn cần rồi bỏ thay đổi.'**
  String get syncRejReasonPurged;

  /// No description provided for @syncRejReasonTooLarge.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung quá lớn để đồng bộ (tối đa khoảng 900 KB). Hãy tách thành nhiều ghi chú ngắn hơn.'**
  String get syncRejReasonTooLarge;

  /// No description provided for @syncRejReasonApp.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng không gửi được thay đổi này. Hãy cập nhật ứng dụng; nội dung vẫn còn trên máy.'**
  String get syncRejReasonApp;

  /// No description provided for @syncRejReasonInvalidData.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ không nhận dữ liệu của thay đổi này nên nó chưa được đồng bộ. Nội dung vẫn còn trên máy; chép lại nếu cần, hoặc cập nhật ứng dụng rồi sửa lại.'**
  String get syncRejReasonInvalidData;

  /// No description provided for @syncRejReasonUnexpected.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng gặp lỗi khi gửi thay đổi này nhiều lần liên tiếp nên đã tạm để riêng. Nội dung vẫn còn trên máy; cập nhật ứng dụng rồi thử gửi lại.'**
  String get syncRejReasonUnexpected;

  /// No description provided for @syncRejReasonUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ không nhận thay đổi này. Nội dung vẫn còn trên máy; chép lại nếu cần rồi thử sửa lại.'**
  String get syncRejReasonUnknown;

  /// No description provided for @syncRejTechDetail.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết kỹ thuật: {code}'**
  String syncRejTechDetail(String code);

  /// No description provided for @syncRejDefaultReason.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ không nhận thay đổi này.'**
  String get syncRejDefaultReason;

  /// No description provided for @syncRejOthersOk.
  ///
  /// In vi, this message translates to:
  /// **'Các thay đổi khác của bạn vẫn đồng bộ bình thường.'**
  String get syncRejOthersOk;

  /// No description provided for @syncRejActionFail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thực hiện được. Nội dung của bạn vẫn an toàn trên máy. Thử lại nhé.'**
  String get syncRejActionFail;

  /// No description provided for @syncRejContentHeader.
  ///
  /// In vi, this message translates to:
  /// **'NỘI DUNG BẠN ĐÃ NHẬP'**
  String get syncRejContentHeader;

  /// No description provided for @syncRejNoText.
  ///
  /// In vi, this message translates to:
  /// **'Không có nội dung văn bản để hiển thị.'**
  String get syncRejNoText;

  /// No description provided for @syncRejChoose.
  ///
  /// In vi, this message translates to:
  /// **'Chúng tôi không xóa chữ nào bạn đã gõ. Hãy chọn nơi giữ nội dung này.'**
  String get syncRejChoose;

  /// No description provided for @syncRejectedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi bị từ chối'**
  String get syncRejectedTitle;

  /// No description provided for @syncRejLoadFail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa mở được thay đổi này'**
  String get syncRejLoadFail;

  /// No description provided for @syncRejLoadFailBody.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung của bạn vẫn an toàn trên máy.'**
  String get syncRejLoadFailBody;

  /// No description provided for @syncKeepPersonal.
  ///
  /// In vi, this message translates to:
  /// **'Lưu vào không gian cá nhân'**
  String get syncKeepPersonal;

  /// No description provided for @syncRejKeptPersonalTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu vào không gian cá nhân'**
  String get syncRejKeptPersonalTitle;

  /// No description provided for @syncRejKeptPersonalBody.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung của bạn thành ghi chú mới trong không gian cá nhân, kèm tệp đính kèm, và sẽ được gửi lên tài khoản khi có mạng. Ghi chú của nhóm giữ nguyên.'**
  String get syncRejKeptPersonalBody;

  /// No description provided for @syncKeepMine.
  ///
  /// In vi, this message translates to:
  /// **'Giữ bản của tôi'**
  String get syncKeepMine;

  /// No description provided for @syncCopy.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép'**
  String get syncCopy;

  /// No description provided for @syncCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép nội dung'**
  String get syncCopied;

  /// No description provided for @syncStatusLoadFail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đọc được trạng thái đồng bộ'**
  String get syncStatusLoadFail;

  /// No description provided for @syncCenterTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trung tâm đồng bộ'**
  String get syncCenterTitle;

  /// No description provided for @syncSyncingBtn.
  ///
  /// In vi, this message translates to:
  /// **'Đang đồng bộ…'**
  String get syncSyncingBtn;

  /// No description provided for @syncRecheck.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra lại'**
  String get syncRecheck;

  /// No description provided for @syncWaitingSection.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi đang chờ'**
  String get syncWaitingSection;

  /// No description provided for @syncWaitingNone.
  ///
  /// In vi, this message translates to:
  /// **'Không có thay đổi nào đang chờ'**
  String get syncWaitingNone;

  /// No description provided for @syncNeedsReviewSection.
  ///
  /// In vi, this message translates to:
  /// **'Cần xem'**
  String get syncNeedsReviewSection;

  /// No description provided for @syncUnsyncedQueueRow.
  ///
  /// In vi, this message translates to:
  /// **'Hàng đợi chưa đồng bộ'**
  String get syncUnsyncedQueueRow;

  /// No description provided for @syncKeptSafeSub.
  ///
  /// In vi, this message translates to:
  /// **'Giữ an toàn trên máy'**
  String get syncKeptSafeSub;

  /// No description provided for @syncConflictsRow.
  ///
  /// In vi, this message translates to:
  /// **'Xung đột cần gộp'**
  String get syncConflictsRow;

  /// No description provided for @syncConflictsRowSub.
  ///
  /// In vi, this message translates to:
  /// **'Gộp để không mất chữ nào'**
  String get syncConflictsRowSub;

  /// No description provided for @syncRejectedRowSub.
  ///
  /// In vi, this message translates to:
  /// **'Thường do hết quyền sửa'**
  String get syncRejectedRowSub;

  /// No description provided for @authDelSharedBlocked.
  ///
  /// In vi, this message translates to:
  /// **'Bạn còn làm chủ: {names}. Hãy chuyển quyền hoặc xóa các không gian này rồi mới xóa được tài khoản.'**
  String authDelSharedBlocked(String names);

  /// No description provided for @authDelSharedPending.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ xóa: {names}. Sau khi xóa tài khoản, không ai hoàn tác được việc xóa này nữa.'**
  String authDelSharedPending(String names);

  /// No description provided for @syncRejectedSharedSub.
  ///
  /// In vi, this message translates to:
  /// **'Có thay đổi ở không gian chung, vẫn giữ trên máy này'**
  String get syncRejectedSharedSub;

  /// No description provided for @syncOnDeviceSection.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu trên máy'**
  String get syncOnDeviceSection;

  /// No description provided for @syncViewOfflineRow.
  ///
  /// In vi, this message translates to:
  /// **'Xem được khi ngoại tuyến'**
  String get syncViewOfflineRow;

  /// No description provided for @syncViewOfflineSub.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú và lịch đã lưu trên máy'**
  String get syncViewOfflineSub;

  /// No description provided for @syncNeedsNetRow.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác cần mạng'**
  String get syncNeedsNetRow;

  /// No description provided for @syncNeedsNetSub.
  ///
  /// In vi, this message translates to:
  /// **'Biết trước việc nào làm được ngay'**
  String get syncNeedsNetSub;

  /// No description provided for @syncEntNoteLower.
  ///
  /// In vi, this message translates to:
  /// **'ghi chú'**
  String get syncEntNoteLower;

  /// No description provided for @syncEntNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get syncEntNote;

  /// No description provided for @syncEntEventLower.
  ///
  /// In vi, this message translates to:
  /// **'sự kiện'**
  String get syncEntEventLower;

  /// No description provided for @syncEntEvent.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện'**
  String get syncEntEvent;

  /// No description provided for @syncEntTaskLower.
  ///
  /// In vi, this message translates to:
  /// **'việc'**
  String get syncEntTaskLower;

  /// No description provided for @syncEntTask.
  ///
  /// In vi, this message translates to:
  /// **'Việc'**
  String get syncEntTask;

  /// No description provided for @syncEntFolderLower.
  ///
  /// In vi, this message translates to:
  /// **'thư mục'**
  String get syncEntFolderLower;

  /// No description provided for @syncEntFolder.
  ///
  /// In vi, this message translates to:
  /// **'Thư mục'**
  String get syncEntFolder;

  /// No description provided for @syncEntFoldersLower.
  ///
  /// In vi, this message translates to:
  /// **'thứ tự thư mục'**
  String get syncEntFoldersLower;

  /// No description provided for @syncEntFolders.
  ///
  /// In vi, this message translates to:
  /// **'Thứ tự thư mục'**
  String get syncEntFolders;

  /// No description provided for @syncEntTagLower.
  ///
  /// In vi, this message translates to:
  /// **'thẻ'**
  String get syncEntTagLower;

  /// No description provided for @syncEntTag.
  ///
  /// In vi, this message translates to:
  /// **'Thẻ'**
  String get syncEntTag;

  /// No description provided for @syncEntTemplateLower.
  ///
  /// In vi, this message translates to:
  /// **'mẫu'**
  String get syncEntTemplateLower;

  /// No description provided for @syncEntTemplate.
  ///
  /// In vi, this message translates to:
  /// **'Mẫu'**
  String get syncEntTemplate;

  /// No description provided for @syncEntCommentLower.
  ///
  /// In vi, this message translates to:
  /// **'bình luận'**
  String get syncEntCommentLower;

  /// No description provided for @syncEntComment.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận'**
  String get syncEntComment;

  /// No description provided for @syncEntMemberLower.
  ///
  /// In vi, this message translates to:
  /// **'thành viên'**
  String get syncEntMemberLower;

  /// No description provided for @syncEntMember.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên'**
  String get syncEntMember;

  /// No description provided for @syncOpChange.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi'**
  String get syncOpChange;

  /// No description provided for @syncOpCreateNew.
  ///
  /// In vi, this message translates to:
  /// **'Tạo mới'**
  String get syncOpCreateNew;

  /// No description provided for @syncOpUpdate.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật'**
  String get syncOpUpdate;

  /// No description provided for @syncOpDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa'**
  String get syncOpDelete;

  /// No description provided for @syncOpRestore.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục từ thùng rác'**
  String get syncOpRestore;

  /// No description provided for @syncOpToTrash.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển vào thùng rác'**
  String get syncOpToTrash;

  /// No description provided for @syncOpDeleteForever.
  ///
  /// In vi, this message translates to:
  /// **'Xóa vĩnh viễn'**
  String get syncOpDeleteForever;

  /// No description provided for @syncOpReorder.
  ///
  /// In vi, this message translates to:
  /// **'Sắp xếp lại'**
  String get syncOpReorder;

  /// No description provided for @syncOpMergeTag.
  ///
  /// In vi, this message translates to:
  /// **'Gộp vào thẻ khác'**
  String get syncOpMergeTag;

  /// No description provided for @syncOpRoleChange.
  ///
  /// In vi, this message translates to:
  /// **'Đổi vai trò'**
  String get syncOpRoleChange;

  /// No description provided for @syncOpRoleChangeTo.
  ///
  /// In vi, this message translates to:
  /// **'Đổi vai trò thành {role}'**
  String syncOpRoleChangeTo(String role);

  /// No description provided for @syncOpCreateNoun.
  ///
  /// In vi, this message translates to:
  /// **'Tạo {noun}'**
  String syncOpCreateNoun(String noun);

  /// No description provided for @syncOpEditNoun.
  ///
  /// In vi, this message translates to:
  /// **'Sửa {noun}'**
  String syncOpEditNoun(String noun);

  /// No description provided for @syncOpDeleteNoun.
  ///
  /// In vi, this message translates to:
  /// **'Xóa {noun}'**
  String syncOpDeleteNoun(String noun);

  /// No description provided for @syncHeadConflicts.
  ///
  /// In vi, this message translates to:
  /// **'{n} xung đột'**
  String syncHeadConflicts(int n);

  /// No description provided for @syncHeadRejected.
  ///
  /// In vi, this message translates to:
  /// **'{n} thay đổi bị từ chối'**
  String syncHeadRejected(int n);

  /// No description provided for @syncHeadBoth.
  ///
  /// In vi, this message translates to:
  /// **'{c} và {r} đang chờ bạn xử lý.'**
  String syncHeadBoth(String c, String r);

  /// No description provided for @syncHeadConflictsOnly.
  ///
  /// In vi, this message translates to:
  /// **'{c} đang chờ bạn xử lý.'**
  String syncHeadConflictsOnly(String c);

  /// No description provided for @syncHeadRejectedOnly.
  ///
  /// In vi, this message translates to:
  /// **'{r} đang chờ bạn xem.'**
  String syncHeadRejectedOnly(String r);

  /// No description provided for @syncHeadNeedsReview.
  ///
  /// In vi, this message translates to:
  /// **'Có thay đổi cần xem'**
  String get syncHeadNeedsReview;

  /// No description provided for @syncHeadPending.
  ///
  /// In vi, this message translates to:
  /// **'{n} thay đổi chờ gửi'**
  String syncHeadPending(int n);

  /// No description provided for @syncHeadPendingText.
  ///
  /// In vi, this message translates to:
  /// **'Sẽ tự gửi khi mạng ổn. Bạn cũng có thể gửi ngay.'**
  String get syncHeadPendingText;

  /// No description provided for @syncHeadSyncingText.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi và nhận thay đổi. Bạn cứ dùng app bình thường.'**
  String get syncHeadSyncingText;

  /// No description provided for @syncHeadSynced.
  ///
  /// In vi, this message translates to:
  /// **'Đã đồng bộ'**
  String get syncHeadSynced;

  /// No description provided for @syncHeadSyncedText.
  ///
  /// In vi, this message translates to:
  /// **'Mọi thay đổi đã lên máy chủ. Có thể tắt app yên tâm.'**
  String get syncHeadSyncedText;

  /// No description provided for @syncHeadOffline.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang ngoại tuyến'**
  String get syncHeadOffline;

  /// No description provided for @syncHeadOfflineWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi sẽ được đồng bộ khi có mạng. Đang chờ {n} thay đổi.'**
  String syncHeadOfflineWaiting(int n);

  /// No description provided for @syncHeadOfflineNone.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi sẽ được đồng bộ khi có mạng. Hiện không có thay đổi nào đang chờ.'**
  String get syncHeadOfflineNone;

  /// No description provided for @syncHeadError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đồng bộ được'**
  String get syncHeadError;

  /// No description provided for @syncHeadErrorText.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kết nối được máy chủ. Thay đổi của bạn vẫn an toàn trên máy và sẽ được thử lại.'**
  String get syncHeadErrorText;

  /// No description provided for @syncLastNever.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đồng bộ lần nào'**
  String get syncLastNever;

  /// No description provided for @syncLastJustNow.
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ lần cuối: vừa xong'**
  String get syncLastJustNow;

  /// No description provided for @syncLastToday.
  ///
  /// In vi, this message translates to:
  /// **'{label} hôm nay'**
  String syncLastToday(String label);

  /// No description provided for @syncLastYesterday.
  ///
  /// In vi, this message translates to:
  /// **'hôm qua'**
  String get syncLastYesterday;

  /// No description provided for @syncLastSynced.
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ lần cuối: {when}'**
  String syncLastSynced(String when);

  /// No description provided for @syncPHeadNone.
  ///
  /// In vi, this message translates to:
  /// **'Không có thay đổi chờ gửi'**
  String get syncPHeadNone;

  /// No description provided for @syncPHeadNoneReview.
  ///
  /// In vi, this message translates to:
  /// **'Một số thay đổi cần bạn xem ở trung tâm đồng bộ.'**
  String get syncPHeadNoneReview;

  /// No description provided for @syncPHeadAllSynced.
  ///
  /// In vi, this message translates to:
  /// **'Đã đồng bộ tất cả'**
  String get syncPHeadAllSynced;

  /// No description provided for @syncPHeadAllSyncedText.
  ///
  /// In vi, this message translates to:
  /// **'Không có thay đổi nào đang chờ.'**
  String get syncPHeadAllSyncedText;

  /// No description provided for @syncPHeadSyncingText.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi thay đổi lên máy chủ. Bạn cứ dùng app bình thường.'**
  String get syncPHeadSyncingText;

  /// No description provided for @syncPHeadOffline.
  ///
  /// In vi, this message translates to:
  /// **'{n} thay đổi đang chờ mạng'**
  String syncPHeadOffline(int n);

  /// No description provided for @syncPHeadOfflineText.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang ngoại tuyến. Thay đổi sẽ được đồng bộ khi có mạng.'**
  String get syncPHeadOfflineText;

  /// No description provided for @syncPHeadError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gửi được'**
  String get syncPHeadError;

  /// No description provided for @syncPHeadErrorText.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi của bạn vẫn an toàn trên máy và sẽ được thử lại.'**
  String get syncPHeadErrorText;

  /// No description provided for @syncPHeadPendingText.
  ///
  /// In vi, this message translates to:
  /// **'Sẽ tự gửi khi có mạng ổn định.'**
  String get syncPHeadPendingText;

  /// No description provided for @syncAttemptsSuffix.
  ///
  /// In vi, this message translates to:
  /// **'{subtitle} · đã thử {n} lần'**
  String syncAttemptsSuffix(String subtitle, int n);

  /// No description provided for @syncChipSending.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi'**
  String get syncChipSending;

  /// No description provided for @syncChipError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi · sẽ thử lại'**
  String get syncChipError;

  /// No description provided for @syncChipWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Chờ gửi'**
  String get syncChipWaiting;

  /// No description provided for @syncConflictIntro.
  ///
  /// In vi, this message translates to:
  /// **'Bạn và đồng đội cùng sửa “{title}” khi một người ngoại tuyến. Không chữ nào bị mất — chỉ cần chọn cách gộp ở {n} chỗ trùng.'**
  String syncConflictIntro(String title, int n);

  /// No description provided for @gcalSettingsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch Google'**
  String get gcalSettingsTitle;

  /// No description provided for @gcalBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get gcalBack;

  /// No description provided for @gcalReadOnlyChip.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đọc'**
  String get gcalReadOnlyChip;

  /// No description provided for @gcalUnavailableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch Google chưa khả dụng'**
  String get gcalUnavailableTitle;

  /// No description provided for @gcalUnavailableText.
  ///
  /// In vi, this message translates to:
  /// **'Tính năng này chưa khả dụng ở bản này. Lịch và ghi chú của không gian làm việc vẫn dùng bình thường.'**
  String get gcalUnavailableText;

  /// No description provided for @gcalBack2.
  ///
  /// In vi, this message translates to:
  /// **'Về Cài đặt'**
  String get gcalBack2;

  /// No description provided for @gcalIntroTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xem Lịch Google ngay trong app'**
  String get gcalIntroTitle;

  /// No description provided for @gcalIntroText.
  ///
  /// In vi, this message translates to:
  /// **'Giữ lịch bạn đang dùng. Sự kiện Google hiện cạnh lịch của không gian làm việc, và chỉ mình bạn thấy.'**
  String get gcalIntroText;

  /// No description provided for @gcalOneWay.
  ///
  /// In vi, this message translates to:
  /// **'Một chiều: lịch đi từ Google sang app, không đi ngược lại.'**
  String get gcalOneWay;

  /// No description provided for @gcalStepsHead.
  ///
  /// In vi, this message translates to:
  /// **'3 bước, chạm 1 lần'**
  String get gcalStepsHead;

  /// No description provided for @gcalStep1Title.
  ///
  /// In vi, this message translates to:
  /// **'Đồng ý trên trang của Google'**
  String get gcalStep1Title;

  /// No description provided for @gcalStep1Text.
  ///
  /// In vi, this message translates to:
  /// **'Bạn thấy đúng quyền được xin: chỉ xem lịch.'**
  String get gcalStep1Text;

  /// No description provided for @gcalStep2Title.
  ///
  /// In vi, this message translates to:
  /// **'App chỉ đọc lịch của bạn'**
  String get gcalStep2Title;

  /// No description provided for @gcalStep2Text.
  ///
  /// In vi, this message translates to:
  /// **'Không sửa, không xóa, không tạo sự kiện trên Google.'**
  String get gcalStep2Text;

  /// No description provided for @gcalStep3Title.
  ///
  /// In vi, this message translates to:
  /// **'Chọn lịch muốn hiển thị'**
  String get gcalStep3Title;

  /// No description provided for @gcalStep3Text.
  ///
  /// In vi, this message translates to:
  /// **'Bật hoặc tắt lớp Google trên Lịch bất cứ lúc nào.'**
  String get gcalStep3Text;

  /// No description provided for @gcalWillHead.
  ///
  /// In vi, this message translates to:
  /// **'App sẽ'**
  String get gcalWillHead;

  /// No description provided for @gcalWill1.
  ///
  /// In vi, this message translates to:
  /// **'Xem tên, giờ, địa điểm sự kiện'**
  String get gcalWill1;

  /// No description provided for @gcalWill2.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ hiện cho riêng bạn'**
  String get gcalWill2;

  /// No description provided for @gcalWillNotHead.
  ///
  /// In vi, this message translates to:
  /// **'App sẽ không'**
  String get gcalWillNotHead;

  /// No description provided for @gcalWillNot1.
  ///
  /// In vi, this message translates to:
  /// **'Sửa, xóa hay tạo sự kiện Google'**
  String get gcalWillNot1;

  /// No description provided for @gcalWillNot2.
  ///
  /// In vi, this message translates to:
  /// **'Cho đồng đội thấy lịch của bạn'**
  String get gcalWillNot2;

  /// No description provided for @gcalScopeNote.
  ///
  /// In vi, this message translates to:
  /// **'Quyền xin: chỉ đọc lịch · {scope}'**
  String gcalScopeNote(String scope);

  /// No description provided for @gcalContinueGoogle.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục tới Google'**
  String get gcalContinueGoogle;

  /// No description provided for @gcalLater.
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get gcalLater;

  /// No description provided for @gcalNeedNetConnect.
  ///
  /// In vi, this message translates to:
  /// **'Cần mạng để kết nối.'**
  String get gcalNeedNetConnect;

  /// No description provided for @gcalNeedNetReconnect.
  ///
  /// In vi, this message translates to:
  /// **'Cần mạng để kết nối lại.'**
  String get gcalNeedNetReconnect;

  /// No description provided for @gcalConnectFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kết nối được. Kiểm tra mạng rồi thử lại.'**
  String get gcalConnectFailed;

  /// No description provided for @gcalCancelledTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kết nối Lịch Google'**
  String get gcalCancelledTitle;

  /// No description provided for @gcalCancelledText.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã hủy ở màn hình của Google nên không có kết nối nào được tạo. Không có gì thay đổi trong lịch của bạn.'**
  String get gcalCancelledText;

  /// No description provided for @gcalRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get gcalRetry;

  /// No description provided for @gcalBlockedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản này không được phép kết nối'**
  String get gcalBlockedTitle;

  /// No description provided for @gcalBlockedText.
  ///
  /// In vi, this message translates to:
  /// **'Quản trị viên Google của tổ chức bạn đã chặn ứng dụng này. Đây không phải lỗi của app hay của bạn.'**
  String get gcalBlockedText;

  /// No description provided for @gcalBlockedHint.
  ///
  /// In vi, this message translates to:
  /// **'Thử một tài khoản Google cá nhân khác, hoặc nhờ quản trị viên của tổ chức cho phép app.'**
  String get gcalBlockedHint;

  /// No description provided for @gcalOtherAccount.
  ///
  /// In vi, this message translates to:
  /// **'Dùng tài khoản khác'**
  String get gcalOtherAccount;

  /// No description provided for @gcalConnectedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã kết nối tài khoản Google'**
  String get gcalConnectedTitle;

  /// No description provided for @gcalPickHead.
  ///
  /// In vi, this message translates to:
  /// **'Chọn lịch muốn hiển thị'**
  String get gcalPickHead;

  /// No description provided for @gcalPickHint.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đổi lựa chọn này bất cứ lúc nào trong Lịch.'**
  String get gcalPickHint;

  /// No description provided for @gcalOnlyMe.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ mình bạn thấy các lịch này — đồng đội và cả quản trị viên đều không thấy.'**
  String get gcalOnlyMe;

  /// No description provided for @gcalViewOnCalendar.
  ///
  /// In vi, this message translates to:
  /// **'Xem trên Lịch'**
  String get gcalViewOnCalendar;

  /// No description provided for @gcalDisconnectLink.
  ///
  /// In vi, this message translates to:
  /// **'Ngắt kết nối Lịch Google'**
  String get gcalDisconnectLink;

  /// No description provided for @gcalSelectedCount.
  ///
  /// In vi, this message translates to:
  /// **'Đang hiện {n}/{total} lịch'**
  String gcalSelectedCount(int n, int total);

  /// No description provided for @gcalErrorScreenTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối Lịch Google gặp sự cố'**
  String get gcalErrorScreenTitle;

  /// No description provided for @gcalErrorTitleExpired.
  ///
  /// In vi, this message translates to:
  /// **'Phiên kết nối đã hết hạn'**
  String get gcalErrorTitleExpired;

  /// No description provided for @gcalErrorTitleRevoked.
  ///
  /// In vi, this message translates to:
  /// **'Quyền truy cập đã bị thu hồi'**
  String get gcalErrorTitleRevoked;

  /// No description provided for @gcalErrorTitleOther.
  ///
  /// In vi, this message translates to:
  /// **'Google đang gặp sự cố'**
  String get gcalErrorTitleOther;

  /// No description provided for @gcalErrorTextExpired.
  ///
  /// In vi, this message translates to:
  /// **'Google yêu cầu đồng ý lại. Sự kiện đã tải vẫn còn nhưng có thể đã cũ.'**
  String get gcalErrorTextExpired;

  /// No description provided for @gcalErrorTextRevoked.
  ///
  /// In vi, this message translates to:
  /// **'Bạn hoặc Google đã thu hồi quyền của app. Kết nối lại để xem tiếp lịch Google.'**
  String get gcalErrorTextRevoked;

  /// No description provided for @gcalErrorTextOther.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được Lịch Google lúc này. Sự kiện đã tải vẫn còn nhưng có thể đã cũ.'**
  String get gcalErrorTextOther;

  /// No description provided for @gcalWorkspaceOk.
  ///
  /// In vi, this message translates to:
  /// **'Lịch và ghi chú của không gian làm việc vẫn dùng bình thường. Sự cố này chỉ ảnh hưởng lớp Lịch Google.'**
  String get gcalWorkspaceOk;

  /// No description provided for @gcalHideStale.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn sự kiện Google có thể đã cũ'**
  String get gcalHideStale;

  /// No description provided for @gcalHideStaleHint.
  ///
  /// In vi, this message translates to:
  /// **'Hoặc để mờ như hiện tại, kèm dấu cảnh báo.'**
  String get gcalHideStaleHint;

  /// No description provided for @gcalToCalendar.
  ///
  /// In vi, this message translates to:
  /// **'Về Lịch'**
  String get gcalToCalendar;

  /// No description provided for @gcalReconnect.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối lại'**
  String get gcalReconnect;

  /// No description provided for @gcalReconnectHint.
  ///
  /// In vi, this message translates to:
  /// **'Bạn sẽ chuyển sang Google để đồng ý lại quyền chỉ đọc lịch. Các lịch đã chọn được giữ nguyên.'**
  String get gcalReconnectHint;

  /// No description provided for @gcalDropIt.
  ///
  /// In vi, this message translates to:
  /// **'Không dùng nữa — ngắt kết nối'**
  String get gcalDropIt;

  /// No description provided for @gcalReconnectFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kết nối lại được. Dữ liệu cũ vẫn còn.'**
  String get gcalReconnectFailed;

  /// No description provided for @gcalDisconnectTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngắt kết nối Lịch Google'**
  String get gcalDisconnectTitle;

  /// No description provided for @gcalNotConnected.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kết nối Lịch Google'**
  String get gcalNotConnected;

  /// No description provided for @gcalNotConnectedText.
  ///
  /// In vi, this message translates to:
  /// **'Không có gì để ngắt. Bạn có thể kết nối lại bất cứ lúc nào trong Cài đặt.'**
  String get gcalNotConnectedText;

  /// No description provided for @gcalConnectedSince.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối từ {d}/{m}/{y} · chỉ đọc'**
  String gcalConnectedSince(int d, int m, int y);

  /// No description provided for @gcalWhenHead.
  ///
  /// In vi, this message translates to:
  /// **'Khi bạn ngắt kết nối'**
  String get gcalWhenHead;

  /// No description provided for @gcalCons1Title.
  ///
  /// In vi, this message translates to:
  /// **'App thu hồi quyền đã nhận từ Google'**
  String get gcalCons1Title;

  /// No description provided for @gcalCons1Text.
  ///
  /// In vi, this message translates to:
  /// **'Token bị xóa; app không thể đọc lịch của bạn nữa.'**
  String get gcalCons1Text;

  /// No description provided for @gcalCons2Title.
  ///
  /// In vi, this message translates to:
  /// **'Xóa dữ liệu lịch Google đã lưu'**
  String get gcalCons2Title;

  /// No description provided for @gcalCons2Text.
  ///
  /// In vi, this message translates to:
  /// **'Trên máy này và trên máy chủ của app.'**
  String get gcalCons2Text;

  /// No description provided for @gcalCons3Title.
  ///
  /// In vi, this message translates to:
  /// **'Lớp Lịch Google biến khỏi Lịch'**
  String get gcalCons3Title;

  /// No description provided for @gcalCons3Text.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện Google không còn hiện cạnh lịch của không gian.'**
  String get gcalCons3Text;

  /// No description provided for @gcalCons4Title.
  ///
  /// In vi, this message translates to:
  /// **'Không đổi: lịch trên Google và lịch của team'**
  String get gcalCons4Title;

  /// No description provided for @gcalCons4Text.
  ///
  /// In vi, this message translates to:
  /// **'Không sự kiện nào bị xóa.'**
  String get gcalCons4Text;

  /// No description provided for @gcalOfflineNote.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — dữ liệu trên máy xóa ngay, thu hồi ở Google khi có mạng.'**
  String get gcalOfflineNote;

  /// No description provided for @gcalKeep.
  ///
  /// In vi, this message translates to:
  /// **'Giữ kết nối'**
  String get gcalKeep;

  /// No description provided for @gcalConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngắt kết nối Lịch Google?'**
  String get gcalConfirmTitle;

  /// No description provided for @gcalConfirmText.
  ///
  /// In vi, this message translates to:
  /// **'App sẽ thu hồi quyền, xóa dữ liệu lịch Google trên máy và máy chủ. Lịch trên Google của bạn không bị ảnh hưởng.'**
  String get gcalConfirmText;

  /// No description provided for @gcalCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get gcalCancel;

  /// No description provided for @gcalConfirmDisconnect.
  ///
  /// In vi, this message translates to:
  /// **'Ngắt kết nối'**
  String get gcalConfirmDisconnect;

  /// No description provided for @gcalDisconnectedToast.
  ///
  /// In vi, this message translates to:
  /// **'Đã ngắt kết nối Lịch Google'**
  String get gcalDisconnectedToast;

  /// No description provided for @gcalRevokePendingToast.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa dữ liệu trên máy. Sẽ thu hồi quyền ở Google khi có mạng.'**
  String get gcalRevokePendingToast;

  /// No description provided for @gcalOverlayTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch có lớp Google'**
  String get gcalOverlayTitle;

  /// No description provided for @gcalWhoSees.
  ///
  /// In vi, this message translates to:
  /// **'Ai thấy lịch Google của bạn?'**
  String get gcalWhoSees;

  /// No description provided for @gcalWhoSeesText.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ mình bạn. Đồng đội và cả quản trị viên đều không thấy.'**
  String get gcalWhoSeesText;

  /// No description provided for @gcalLayerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hiện lớp Google trên Lịch'**
  String get gcalLayerTitle;

  /// No description provided for @gcalLayerHint.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ trên máy này, theo tài khoản của bạn'**
  String get gcalLayerHint;

  /// No description provided for @gcalLayerOff.
  ///
  /// In vi, this message translates to:
  /// **'Lớp Google đang tắt'**
  String get gcalLayerOff;

  /// No description provided for @gcalLayerOffText.
  ///
  /// In vi, this message translates to:
  /// **'Bật lại ở trên để xem sự kiện Google cạnh lịch của không gian.'**
  String get gcalLayerOffText;

  /// No description provided for @gcalRefresh.
  ///
  /// In vi, this message translates to:
  /// **'Làm mới'**
  String get gcalRefresh;

  /// No description provided for @gcalRefreshVerb.
  ///
  /// In vi, this message translates to:
  /// **'làm mới Lịch Google'**
  String get gcalRefreshVerb;

  /// No description provided for @gcalManage.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý kết nối'**
  String get gcalManage;

  /// No description provided for @gcalEmptyEvents.
  ///
  /// In vi, this message translates to:
  /// **'Không có sự kiện Google trong thời gian tới'**
  String get gcalEmptyEvents;

  /// No description provided for @gcalStaleBanner.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện Google có thể đã cũ. Chạm để xem sự cố.'**
  String get gcalStaleBanner;

  /// No description provided for @gcalStaleHidden.
  ///
  /// In vi, this message translates to:
  /// **'Đang ẩn sự kiện Google có thể đã cũ.'**
  String get gcalStaleHidden;

  /// No description provided for @gcalOverlayConnectTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kết nối Lịch Google'**
  String get gcalOverlayConnectTitle;

  /// No description provided for @gcalOverlayConnectText.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối để xem sự kiện Google cạnh lịch của không gian. Chỉ đọc và chỉ mình bạn thấy.'**
  String get gcalOverlayConnectText;

  /// No description provided for @gcalConnect.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối Lịch Google'**
  String get gcalConnect;

  /// No description provided for @gcalDetailReadOnly.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đọc — sự kiện này thuộc Lịch Google, không sửa hay xóa được ở đây.'**
  String get gcalDetailReadOnly;

  /// No description provided for @gcalClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get gcalClose;

  /// No description provided for @gcalAllDay.
  ///
  /// In vi, this message translates to:
  /// **'Cả ngày'**
  String get gcalAllDay;

  /// No description provided for @gcalWd1.
  ///
  /// In vi, this message translates to:
  /// **'Thứ hai'**
  String get gcalWd1;

  /// No description provided for @gcalWd2.
  ///
  /// In vi, this message translates to:
  /// **'Thứ ba'**
  String get gcalWd2;

  /// No description provided for @gcalWd3.
  ///
  /// In vi, this message translates to:
  /// **'Thứ tư'**
  String get gcalWd3;

  /// No description provided for @gcalWd4.
  ///
  /// In vi, this message translates to:
  /// **'Thứ năm'**
  String get gcalWd4;

  /// No description provided for @gcalWd5.
  ///
  /// In vi, this message translates to:
  /// **'Thứ sáu'**
  String get gcalWd5;

  /// No description provided for @gcalWd6.
  ///
  /// In vi, this message translates to:
  /// **'Thứ bảy'**
  String get gcalWd6;

  /// No description provided for @gcalWd7.
  ///
  /// In vi, this message translates to:
  /// **'Chủ nhật'**
  String get gcalWd7;

  /// No description provided for @gcalDayLabel.
  ///
  /// In vi, this message translates to:
  /// **'{wd}, {d}/{m}'**
  String gcalDayLabel(String wd, int d, int m);

  /// No description provided for @wsfColorTeal.
  ///
  /// In vi, this message translates to:
  /// **'Xanh ngọc'**
  String get wsfColorTeal;

  /// No description provided for @wsfColorBlue.
  ///
  /// In vi, this message translates to:
  /// **'Xanh dương'**
  String get wsfColorBlue;

  /// No description provided for @wsfColorPurple.
  ///
  /// In vi, this message translates to:
  /// **'Tím'**
  String get wsfColorPurple;

  /// No description provided for @wsfColorPink.
  ///
  /// In vi, this message translates to:
  /// **'Hồng'**
  String get wsfColorPink;

  /// No description provided for @wsfColorOrange.
  ///
  /// In vi, this message translates to:
  /// **'Cam'**
  String get wsfColorOrange;

  /// No description provided for @wsfColorYellow.
  ///
  /// In vi, this message translates to:
  /// **'Vàng'**
  String get wsfColorYellow;

  /// No description provided for @wsfColorGreen.
  ///
  /// In vi, this message translates to:
  /// **'Xanh lá'**
  String get wsfColorGreen;

  /// No description provided for @wsfColorGray.
  ///
  /// In vi, this message translates to:
  /// **'Xám'**
  String get wsfColorGray;

  /// No description provided for @wsfIconInitial.
  ///
  /// In vi, this message translates to:
  /// **'Chữ cái đầu'**
  String get wsfIconInitial;

  /// No description provided for @wsfIconGroup.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm'**
  String get wsfIconGroup;

  /// No description provided for @wsfIconNotes.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get wsfIconNotes;

  /// No description provided for @wsfIconCalendar.
  ///
  /// In vi, this message translates to:
  /// **'Lịch'**
  String get wsfIconCalendar;

  /// No description provided for @wsfIconStar.
  ///
  /// In vi, this message translates to:
  /// **'Ngôi sao'**
  String get wsfIconStar;

  /// No description provided for @wsfIconFolder.
  ///
  /// In vi, this message translates to:
  /// **'Thư mục'**
  String get wsfIconFolder;

  /// No description provided for @wsfIconGlobe.
  ///
  /// In vi, this message translates to:
  /// **'Địa cầu'**
  String get wsfIconGlobe;

  /// No description provided for @wsfIconSparkle.
  ///
  /// In vi, this message translates to:
  /// **'Lấp lánh'**
  String get wsfIconSparkle;

  /// No description provided for @wsfIconFlag.
  ///
  /// In vi, this message translates to:
  /// **'Cờ'**
  String get wsfIconFlag;

  /// No description provided for @wsfNameTooLong.
  ///
  /// In vi, this message translates to:
  /// **'Tên tối đa {max} ký tự, đang dư {over}'**
  String wsfNameTooLong(int max, int over);

  /// No description provided for @wsfNameRequired.
  ///
  /// In vi, this message translates to:
  /// **'Hãy nhập tên không gian làm việc'**
  String get wsfNameRequired;

  /// No description provided for @wsfNeedNetAction.
  ///
  /// In vi, this message translates to:
  /// **'Cần có mạng để thực hiện thao tác này'**
  String get wsfNeedNetAction;

  /// No description provided for @wsfPlanLimitReached.
  ///
  /// In vi, this message translates to:
  /// **'Đã đủ số lượng của gói hiện tại'**
  String get wsfPlanLimitReached;

  /// No description provided for @wsfCreateTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo không gian làm việc'**
  String get wsfCreateTitle;

  /// No description provided for @wsfCreateNeedNet.
  ///
  /// In vi, this message translates to:
  /// **'Cần có mạng để tạo không gian làm việc mới'**
  String get wsfCreateNeedNet;

  /// No description provided for @wsfCreateLimitText.
  ///
  /// In vi, this message translates to:
  /// **'Gói hiện tại đã đủ số lượng. Nâng cấp để tạo thêm.'**
  String get wsfCreateLimitText;

  /// No description provided for @wsfCreating.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo…'**
  String get wsfCreating;

  /// No description provided for @wsfPreview.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước'**
  String get wsfPreview;

  /// No description provided for @wsfPreviewDefaultName.
  ///
  /// In vi, this message translates to:
  /// **'Tên team của bạn'**
  String get wsfPreviewDefaultName;

  /// No description provided for @wsfPreviewHint.
  ///
  /// In vi, this message translates to:
  /// **'Thanh trên cùng của danh sách ghi chú sẽ trông như thế này'**
  String get wsfPreviewHint;

  /// No description provided for @wsfNameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên không gian làm việc'**
  String get wsfNameLabel;

  /// No description provided for @wsfNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Studio Hoa Mai'**
  String get wsfNameHint;

  /// No description provided for @wsfRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get wsfRetry;

  /// No description provided for @wsfColorLabel.
  ///
  /// In vi, this message translates to:
  /// **'Màu'**
  String get wsfColorLabel;

  /// No description provided for @wsfIconLabel.
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng'**
  String get wsfIconLabel;

  /// No description provided for @wsfOwnerNote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn sẽ là Chủ sở hữu. Có thể đổi tên, màu bất cứ lúc nào trong Cài đặt.'**
  String get wsfOwnerNote;

  /// No description provided for @wsfReadyText.
  ///
  /// In vi, this message translates to:
  /// **'Không gian trống và sẵn sàng. Bạn là Chủ sở hữu.'**
  String get wsfReadyText;

  /// No description provided for @wsfInviteFirst.
  ///
  /// In vi, this message translates to:
  /// **'Mời người đầu tiên'**
  String get wsfInviteFirst;

  /// No description provided for @wsfInviteFirstText.
  ///
  /// In vi, this message translates to:
  /// **'Gửi liên kết qua Zalo hoặc LINE chỉ mất vài giây.'**
  String get wsfInviteFirstText;

  /// No description provided for @wsfInviteMembers.
  ///
  /// In vi, this message translates to:
  /// **'Mời thành viên'**
  String get wsfInviteMembers;

  /// No description provided for @wsfSkipToNotes.
  ///
  /// In vi, this message translates to:
  /// **'Để sau, vào ghi chú'**
  String get wsfSkipToNotes;

  /// No description provided for @wsfInviteLoadFail.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được lời mời'**
  String get wsfInviteLoadFail;

  /// No description provided for @wsfGenericError.
  ///
  /// In vi, this message translates to:
  /// **'Đã có lỗi xảy ra. Thử lại sau.'**
  String get wsfGenericError;

  /// No description provided for @wsfBackToMyList.
  ///
  /// In vi, this message translates to:
  /// **'Về danh sách của tôi'**
  String get wsfBackToMyList;

  /// No description provided for @wsfJoinTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lời mời tham gia'**
  String get wsfJoinTitle;

  /// No description provided for @wsfJoinNeedNet.
  ///
  /// In vi, this message translates to:
  /// **'Cần có mạng để tham gia'**
  String get wsfJoinNeedNet;

  /// No description provided for @wsfInviteLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải lời mời'**
  String get wsfInviteLoading;

  /// No description provided for @wsfInviteNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy lời mời'**
  String get wsfInviteNotFound;

  /// No description provided for @wsfInviteNotFoundText.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết này không đúng hoặc đã bị xóa. Hãy kiểm tra lại với người đã gửi cho bạn.'**
  String get wsfInviteNotFoundText;

  /// No description provided for @errInviteInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Mã mời không đúng, đã hết hạn hoặc đã bị thu hồi.'**
  String get errInviteInvalid;

  /// No description provided for @errInviteJoinBlocked.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tham gia được: không gian đã đủ người hoặc bạn đã thử quá nhiều lần. Hãy thử lại sau.'**
  String get errInviteJoinBlocked;

  /// No description provided for @linkShareLimit.
  ///
  /// In vi, this message translates to:
  /// **'Đã đạt giới hạn lời mời. Hãy thu hồi bớt hoặc thử lại sau'**
  String get linkShareLimit;

  /// No description provided for @inviteCodeHeadline.
  ///
  /// In vi, this message translates to:
  /// **'Mời đồng đội bằng một mã mời'**
  String get inviteCodeHeadline;

  /// No description provided for @inviteCodeShownOnce.
  ///
  /// In vi, this message translates to:
  /// **'Mã chỉ hiện một lần và dùng được cho một người. Hãy sao chép hoặc gửi ngay.'**
  String get inviteCodeShownOnce;

  /// No description provided for @inviteCodeCreate.
  ///
  /// In vi, this message translates to:
  /// **'Tạo mã mời'**
  String get inviteCodeCreate;

  /// No description provided for @inviteCodeCopy.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép mã'**
  String get inviteCodeCopy;

  /// No description provided for @inviteCodeCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép mã mời'**
  String get inviteCodeCopied;

  /// No description provided for @inviteCodeSend.
  ///
  /// In vi, this message translates to:
  /// **'Gửi mã'**
  String get inviteCodeSend;

  /// No description provided for @wsfPasteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã mời'**
  String get wsfPasteTitle;

  /// No description provided for @wsfPasteHint.
  ///
  /// In vi, this message translates to:
  /// **'Dán mã mời vào đây'**
  String get wsfPasteHint;

  /// No description provided for @wsfPasteOpen.
  ///
  /// In vi, this message translates to:
  /// **'Xem lời mời'**
  String get wsfPasteOpen;

  /// No description provided for @wsfLoginToSee.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập để xem lời mời'**
  String get wsfLoginToSee;

  /// No description provided for @wsfLoginToSeeText.
  ///
  /// In vi, this message translates to:
  /// **'Sau khi đăng nhập bạn sẽ quay lại đúng lời mời này.'**
  String get wsfLoginToSeeText;

  /// No description provided for @wsfLogin.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get wsfLogin;

  /// No description provided for @wsfJoinedPlain.
  ///
  /// In vi, this message translates to:
  /// **'Bạn vào với vai trò {role}.'**
  String wsfJoinedPlain(String role);

  /// No description provided for @wsfInviteExpired.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết đã hết hạn'**
  String get wsfInviteExpired;

  /// No description provided for @wsfInviteExpiredText.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết mời này hết hạn cách đây 2 ngày. Hãy xin {name} một liên kết mới.'**
  String wsfInviteExpiredText(String name);

  /// No description provided for @wsfAskNewLink.
  ///
  /// In vi, this message translates to:
  /// **'Nhắn {name} xin liên kết mới'**
  String wsfAskNewLink(String name);

  /// No description provided for @wsfInviteRevoked.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết không còn hiệu lực'**
  String get wsfInviteRevoked;

  /// No description provided for @wsfInviteRevokedText.
  ///
  /// In vi, this message translates to:
  /// **'Quản trị viên đã thu hồi liên kết này. Bạn chưa thể tham gia bằng nó.'**
  String get wsfInviteRevokedText;

  /// No description provided for @wsfAskNewInvite.
  ///
  /// In vi, this message translates to:
  /// **'Nhắn {name} xin lời mời mới'**
  String wsfAskNewInvite(String name);

  /// No description provided for @wsfAlreadyMember.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã ở trong {name}'**
  String wsfAlreadyMember(String name);

  /// No description provided for @wsfAlreadyMemberText.
  ///
  /// In vi, this message translates to:
  /// **'Vai trò hiện tại của bạn: {role}. Không cần dùng lời mời này nữa.'**
  String wsfAlreadyMemberText(String role);

  /// No description provided for @wsfOpenNotes.
  ///
  /// In vi, this message translates to:
  /// **'Mở ghi chú'**
  String get wsfOpenNotes;

  /// No description provided for @wsfWrongAccount.
  ///
  /// In vi, this message translates to:
  /// **'Lời mời này dành cho tài khoản khác'**
  String get wsfWrongAccount;

  /// No description provided for @wsfWrongAccountText.
  ///
  /// In vi, this message translates to:
  /// **'Lời mời gửi tới {sent}, còn bạn đang đăng nhập bằng {current}. Hãy đăng nhập đúng tài khoản.'**
  String wsfWrongAccountText(String sent, String current);

  /// No description provided for @wsfSwitchAccount.
  ///
  /// In vi, this message translates to:
  /// **'Đổi tài khoản'**
  String get wsfSwitchAccount;

  /// No description provided for @wsfContinueGoogle.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục với Google'**
  String get wsfContinueGoogle;

  /// No description provided for @wsfContinueApple.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục với Apple'**
  String get wsfContinueApple;

  /// No description provided for @wsfAfterLogin.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập xong, bạn quay lại đúng lời mời này.'**
  String get wsfAfterLogin;

  /// No description provided for @wsfSlideToJoinName.
  ///
  /// In vi, this message translates to:
  /// **'Trượt để tham gia {name}'**
  String wsfSlideToJoinName(String name);

  /// No description provided for @wsfSlideAltHint.
  ///
  /// In vi, this message translates to:
  /// **'Có thể chạm vào nút tròn thay vì trượt.'**
  String get wsfSlideAltHint;

  /// No description provided for @wsfStepSignIn.
  ///
  /// In vi, this message translates to:
  /// **'1 · Đăng nhập'**
  String get wsfStepSignIn;

  /// No description provided for @wsfWelcomeTo.
  ///
  /// In vi, this message translates to:
  /// **'Chào mừng đến {name}!'**
  String wsfWelcomeTo(String name);

  /// No description provided for @wsfJoinedText.
  ///
  /// In vi, this message translates to:
  /// **'Bạn là {role}. {inviter} đã được báo là bạn vào.'**
  String wsfJoinedText(String role, String inviter);

  /// No description provided for @wsfInvitedYou.
  ///
  /// In vi, this message translates to:
  /// **'{inviter} đã mời bạn'**
  String wsfInvitedYou(String inviter);

  /// No description provided for @wsfMemberCount.
  ///
  /// In vi, this message translates to:
  /// **'{n} thành viên'**
  String wsfMemberCount(int n);

  /// No description provided for @wsfJoinAsRole.
  ///
  /// In vi, this message translates to:
  /// **'BẠN SẼ THAM GIA VỚI VAI TRÒ'**
  String get wsfJoinAsRole;

  /// No description provided for @wsfLinkValid6.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết còn hiệu lực 6 ngày'**
  String get wsfLinkValid6;

  /// No description provided for @wsfSlideOrTap.
  ///
  /// In vi, this message translates to:
  /// **'Trượt hoặc chạm để tham gia'**
  String get wsfSlideOrTap;

  /// No description provided for @wsfClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get wsfClose;

  /// No description provided for @wsfBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get wsfBack;

  /// No description provided for @wsfRoleDescOwner.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý mọi thứ: thành viên, gói, xóa không gian làm việc, chuyển quyền.'**
  String get wsfRoleDescOwner;

  /// No description provided for @wsfRoleDescAdmin.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý thành viên và cài đặt chung; không xóa được không gian làm việc.'**
  String get wsfRoleDescAdmin;

  /// No description provided for @wsfRoleDescEditor.
  ///
  /// In vi, this message translates to:
  /// **'Tạo, sửa, xóa ghi chú, sự kiện và công việc.'**
  String get wsfRoleDescEditor;

  /// No description provided for @wsfRoleDescCommenter.
  ///
  /// In vi, this message translates to:
  /// **'Đọc mọi thứ và bình luận; không sửa nội dung.'**
  String get wsfRoleDescCommenter;

  /// No description provided for @wsfRoleDescViewer.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đọc.'**
  String get wsfRoleDescViewer;

  /// No description provided for @wsfAbilityCommenterYes1.
  ///
  /// In vi, this message translates to:
  /// **'Đọc mọi thứ và bình luận'**
  String get wsfAbilityCommenterYes1;

  /// No description provided for @wsfAbilityCommenterNo1.
  ///
  /// In vi, this message translates to:
  /// **'Sửa nội dung'**
  String get wsfAbilityCommenterNo1;

  /// No description provided for @wsfAbilityViewerYes1.
  ///
  /// In vi, this message translates to:
  /// **'Đọc ghi chú và lịch'**
  String get wsfAbilityViewerYes1;

  /// No description provided for @wsfAbilityViewerNo1.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận hoặc sửa'**
  String get wsfAbilityViewerNo1;

  /// No description provided for @wsfAbilityEditYes1.
  ///
  /// In vi, this message translates to:
  /// **'Xem và sửa mọi ghi chú'**
  String get wsfAbilityEditYes1;

  /// No description provided for @wsfAbilityEditYes2.
  ///
  /// In vi, this message translates to:
  /// **'Tạo sự kiện lịch, giao việc'**
  String get wsfAbilityEditYes2;

  /// No description provided for @wsfAbilityEditNo1.
  ///
  /// In vi, this message translates to:
  /// **'Mời hay xóa thành viên'**
  String get wsfAbilityEditNo1;

  /// No description provided for @edVerChip.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử'**
  String get edVerChip;

  /// No description provided for @edVerBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get edVerBack;

  /// No description provided for @edVerRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get edVerRetry;

  /// No description provided for @edVerListTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử phiên bản'**
  String get edVerListTitle;

  /// No description provided for @edVerLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được lịch sử phiên bản'**
  String get edVerLoadError;

  /// No description provided for @edVerLoadErrorText.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra kết nối rồi thử lại. Ở bản này lịch sử có thể chưa khả dụng.'**
  String get edVerLoadErrorText;

  /// No description provided for @edVerCurrent.
  ///
  /// In vi, this message translates to:
  /// **'Bản hiện tại'**
  String get edVerCurrent;

  /// No description provided for @edVerFirst.
  ///
  /// In vi, this message translates to:
  /// **'Bản đầu tiên'**
  String get edVerFirst;

  /// No description provided for @edVerNoChange.
  ///
  /// In vi, this message translates to:
  /// **'Không đổi nội dung'**
  String get edVerNoChange;

  /// No description provided for @edVerViewOnlyNote.
  ///
  /// In vi, this message translates to:
  /// **'Người xem và người bình luận chỉ xem, so sánh được; không khôi phục.'**
  String get edVerViewOnlyNote;

  /// No description provided for @edVerUnknownAuthor.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên cũ'**
  String get edVerUnknownAuthor;

  /// No description provided for @edVerViewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản'**
  String get edVerViewTitle;

  /// No description provided for @edVerTabContent.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung'**
  String get edVerTabContent;

  /// No description provided for @edVerTabDiff.
  ///
  /// In vi, this message translates to:
  /// **'So với hiện tại'**
  String get edVerTabDiff;

  /// No description provided for @edVerOldBanner.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang xem bản cũ — chỉ đọc, ghi chú hiện tại không bị đổi.'**
  String get edVerOldBanner;

  /// No description provided for @edVerCurrentBanner.
  ///
  /// In vi, this message translates to:
  /// **'Đây là bản hiện tại của ghi chú.'**
  String get edVerCurrentBanner;

  /// No description provided for @edVerViewerNote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ xem được bản này, không có nút khôi phục.'**
  String get edVerViewerNote;

  /// No description provided for @edVerRestore.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục bản này'**
  String get edVerRestore;

  /// No description provided for @edVerNotFoundTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy phiên bản'**
  String get edVerNotFoundTitle;

  /// No description provided for @edVerNotFoundText.
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản này không còn trong lịch sử.'**
  String get edVerNotFoundText;

  /// No description provided for @edVerToHistory.
  ///
  /// In vi, this message translates to:
  /// **'Về lịch sử'**
  String get edVerToHistory;

  /// No description provided for @edVerUntitled.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú không tên'**
  String get edVerUntitled;

  /// No description provided for @edVerEmptyBlock.
  ///
  /// In vi, this message translates to:
  /// **'(trống)'**
  String get edVerEmptyBlock;

  /// No description provided for @edVerTableBlock.
  ///
  /// In vi, this message translates to:
  /// **'Bảng'**
  String get edVerTableBlock;

  /// No description provided for @edVerDiffNone.
  ///
  /// In vi, this message translates to:
  /// **'Không khác bản hiện tại.'**
  String get edVerDiffNone;

  /// No description provided for @edVerDiffTitleChanged.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề đã đổi'**
  String get edVerDiffTitleChanged;

  /// No description provided for @edVerKindChanged.
  ///
  /// In vi, this message translates to:
  /// **'đổi kiểu'**
  String get edVerKindChanged;

  /// No description provided for @edVerDoneChanged.
  ///
  /// In vi, this message translates to:
  /// **'đổi trạng thái'**
  String get edVerDoneChanged;

  /// No description provided for @edVerReordered.
  ///
  /// In vi, this message translates to:
  /// **'Thứ tự khối đã đổi.'**
  String get edVerReordered;

  /// No description provided for @edVerRestoreTitle.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục phiên bản'**
  String get edVerRestoreTitle;

  /// No description provided for @edVerRestoreHeadline.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục = tạo một bản mới.'**
  String get edVerRestoreHeadline;

  /// No description provided for @edVerRestoreSafe.
  ///
  /// In vi, this message translates to:
  /// **'Bản hiện tại không bị xóa và lịch sử vẫn nguyên vẹn.'**
  String get edVerRestoreSafe;

  /// No description provided for @edVerCardCurrent.
  ///
  /// In vi, this message translates to:
  /// **'Bản hiện tại'**
  String get edVerCardCurrent;

  /// No description provided for @edVerCardSource.
  ///
  /// In vi, this message translates to:
  /// **'Bản sẽ khôi phục'**
  String get edVerCardSource;

  /// No description provided for @edVerCardNew.
  ///
  /// In vi, this message translates to:
  /// **'Bản mới · bạn khôi phục'**
  String get edVerCardNew;

  /// No description provided for @edVerNeedsNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Cần mạng để khôi phục. Bạn đang ngoại tuyến nên nút bị khóa tạm thời.'**
  String get edVerNeedsNetwork;

  /// No description provided for @edVerAlreadyCurrent.
  ///
  /// In vi, this message translates to:
  /// **'Đây đã là bản hiện tại nên không cần khôi phục.'**
  String get edVerAlreadyCurrent;

  /// No description provided for @edVerForbidden.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ người chỉnh sửa trở lên mới khôi phục được. Bạn vẫn xem và so sánh được các bản.'**
  String get edVerForbidden;

  /// No description provided for @edVerCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get edVerCancel;

  /// No description provided for @edVerConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục'**
  String get edVerConfirm;

  /// No description provided for @edVerBusy.
  ///
  /// In vi, this message translates to:
  /// **'Đang khôi phục…'**
  String get edVerBusy;

  /// No description provided for @edVerClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get edVerClose;

  /// No description provided for @edVerFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa khôi phục được. Thử lại sau.'**
  String get edVerFailed;

  /// No description provided for @edVerDoneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã khôi phục'**
  String get edVerDoneTitle;

  /// No description provided for @edVerToNote.
  ///
  /// In vi, this message translates to:
  /// **'Về ghi chú'**
  String get edVerToNote;

  /// No description provided for @edVerSeeHistory.
  ///
  /// In vi, this message translates to:
  /// **'Xem lịch sử'**
  String get edVerSeeHistory;

  /// No description provided for @edVerCompareChip.
  ///
  /// In vi, this message translates to:
  /// **'So sánh'**
  String get edVerCompareChip;

  /// No description provided for @edVerInfo.
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản được lưu tự động theo mốc thời gian, ghi tên những người đã sửa. Chạm một bản để xem.'**
  String get edVerInfo;

  /// No description provided for @edVerFilterAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get edVerFilterAll;

  /// No description provided for @edVerFilterNamed.
  ///
  /// In vi, this message translates to:
  /// **'Bản đặt tên'**
  String get edVerFilterNamed;

  /// No description provided for @edVerNamedEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bản nào được đặt tên. Mở một bản rồi chạm “Đặt tên”.'**
  String get edVerNamedEmpty;

  /// No description provided for @edVerMenuOptions.
  ///
  /// In vi, this message translates to:
  /// **'Tùy chọn phiên bản'**
  String get edVerMenuOptions;

  /// No description provided for @edVerMenuView.
  ///
  /// In vi, this message translates to:
  /// **'Xem phiên bản này'**
  String get edVerMenuView;

  /// No description provided for @edVerMenuCompare.
  ///
  /// In vi, this message translates to:
  /// **'So sánh với bản hiện tại'**
  String get edVerMenuCompare;

  /// No description provided for @edVerScrubChip.
  ///
  /// In vi, this message translates to:
  /// **'Dòng thời gian'**
  String get edVerScrubChip;

  /// No description provided for @edVerNotNamed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đặt tên'**
  String get edVerNotNamed;

  /// No description provided for @edVerNameAdd.
  ///
  /// In vi, this message translates to:
  /// **'Đặt tên'**
  String get edVerNameAdd;

  /// No description provided for @edVerNameEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa tên'**
  String get edVerNameEdit;

  /// No description provided for @edVerNameTitleNew.
  ///
  /// In vi, this message translates to:
  /// **'Đặt tên phiên bản'**
  String get edVerNameTitleNew;

  /// No description provided for @edVerNameTitleEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa tên phiên bản'**
  String get edVerNameTitleEdit;

  /// No description provided for @edVerNameTitleView.
  ///
  /// In vi, this message translates to:
  /// **'Tên phiên bản'**
  String get edVerNameTitleView;

  /// No description provided for @edVerNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Tên (tối đa 40 ký tự)'**
  String get edVerNameHint;

  /// No description provided for @edVerNameSuggest.
  ///
  /// In vi, this message translates to:
  /// **'Gợi ý'**
  String get edVerNameSuggest;

  /// No description provided for @edVerNameSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu tên'**
  String get edVerNameSave;

  /// No description provided for @edVerNameBusy.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu…'**
  String get edVerNameBusy;

  /// No description provided for @edVerNameRemove.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tên'**
  String get edVerNameRemove;

  /// No description provided for @edVerNameHelp.
  ///
  /// In vi, this message translates to:
  /// **'Đặt tên không đổi nội dung của phiên bản.'**
  String get edVerNameHelp;

  /// No description provided for @edVerNameViewerNote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn thấy được tên phiên bản nhưng chỉ người chỉnh sửa trở lên mới đặt, sửa hoặc xóa được.'**
  String get edVerNameViewerNote;

  /// No description provided for @edVerNameNeedsNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Cần mạng để đặt tên. Bạn đang ngoại tuyến.'**
  String get edVerNameNeedsNetwork;

  /// No description provided for @edVerNameFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu được tên. Thử lại sau.'**
  String get edVerNameFailed;

  /// No description provided for @edVerNameForbidden.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ người chỉnh sửa trở lên mới đặt được tên.'**
  String get edVerNameForbidden;

  /// No description provided for @edVerCompareTitle.
  ///
  /// In vi, this message translates to:
  /// **'So sánh hai phiên bản'**
  String get edVerCompareTitle;

  /// No description provided for @edVerCompareModeUnified.
  ///
  /// In vi, this message translates to:
  /// **'Hợp nhất theo dòng'**
  String get edVerCompareModeUnified;

  /// No description provided for @edVerCompareModeColumns.
  ///
  /// In vi, this message translates to:
  /// **'Hai cột'**
  String get edVerCompareModeColumns;

  /// No description provided for @edVerCompareFrom.
  ///
  /// In vi, this message translates to:
  /// **'Từ (cũ)'**
  String get edVerCompareFrom;

  /// No description provided for @edVerCompareTo.
  ///
  /// In vi, this message translates to:
  /// **'Đến (mới)'**
  String get edVerCompareTo;

  /// No description provided for @edVerComparePick.
  ///
  /// In vi, this message translates to:
  /// **'Chọn phiên bản'**
  String get edVerComparePick;

  /// No description provided for @edVerCompareSame.
  ///
  /// In vi, this message translates to:
  /// **'Không có khác biệt'**
  String get edVerCompareSame;

  /// No description provided for @edVerCompareSameText.
  ///
  /// In vi, this message translates to:
  /// **'Hai phiên bản giống hệt nhau.'**
  String get edVerCompareSameText;

  /// No description provided for @edVerCompareBefore.
  ///
  /// In vi, this message translates to:
  /// **'Trước'**
  String get edVerCompareBefore;

  /// No description provided for @edVerCompareAfter.
  ///
  /// In vi, this message translates to:
  /// **'Sau'**
  String get edVerCompareAfter;

  /// No description provided for @edVerCompareNeedTwo.
  ///
  /// In vi, this message translates to:
  /// **'Cần ít nhất hai phiên bản để so sánh.'**
  String get edVerCompareNeedTwo;

  /// No description provided for @edVerScrubTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dòng thời gian'**
  String get edVerScrubTitle;

  /// No description provided for @edVerScrubHint.
  ///
  /// In vi, this message translates to:
  /// **'Kéo để xem ghi chú ở từng thời điểm'**
  String get edVerScrubHint;

  /// No description provided for @edVerScrubOpen.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết bản này'**
  String get edVerScrubOpen;

  /// No description provided for @edVerScrubSingle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú mới có một phiên bản.'**
  String get edVerScrubSingle;

  /// No description provided for @edVerScrubSliderLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chọn phiên bản theo thời gian'**
  String get edVerScrubSliderLabel;

  /// No description provided for @edVerNameSuggestions1.
  ///
  /// In vi, this message translates to:
  /// **'Bản gửi khách'**
  String get edVerNameSuggestions1;

  /// No description provided for @edVerNameSuggestions2.
  ///
  /// In vi, this message translates to:
  /// **'Trước khi họp'**
  String get edVerNameSuggestions2;

  /// No description provided for @edVerNameSuggestions3.
  ///
  /// In vi, this message translates to:
  /// **'Bản chốt'**
  String get edVerNameSuggestions3;

  /// No description provided for @edVerNameSuggestions4.
  ///
  /// In vi, this message translates to:
  /// **'最終版'**
  String get edVerNameSuggestions4;

  /// No description provided for @edVerNameSuggestions5.
  ///
  /// In vi, this message translates to:
  /// **'共有用'**
  String get edVerNameSuggestions5;

  /// No description provided for @edVerRestoredFrom.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục từ {when}'**
  String edVerRestoredFrom(String when);

  /// No description provided for @edVerSummaryTitle.
  ///
  /// In vi, this message translates to:
  /// **'đổi tiêu đề'**
  String get edVerSummaryTitle;

  /// No description provided for @edVerSummaryAdded.
  ///
  /// In vi, this message translates to:
  /// **'thêm {n}'**
  String edVerSummaryAdded(int n);

  /// No description provided for @edVerSummaryRemoved.
  ///
  /// In vi, this message translates to:
  /// **'xóa {n}'**
  String edVerSummaryRemoved(int n);

  /// No description provided for @edVerSummaryChanged.
  ///
  /// In vi, this message translates to:
  /// **'sửa {n}'**
  String edVerSummaryChanged(int n);

  /// No description provided for @edVerSummarySep.
  ///
  /// In vi, this message translates to:
  /// **', '**
  String get edVerSummarySep;

  /// No description provided for @edVerRowLabel.
  ///
  /// In vi, this message translates to:
  /// **'{when}, {author}, {summary}'**
  String edVerRowLabel(String when, String author, String summary);

  /// No description provided for @edVerRowLabelCurrent.
  ///
  /// In vi, this message translates to:
  /// **'Bản hiện tại, {when}, {author}, {summary}'**
  String edVerRowLabelCurrent(String when, String author, String summary);

  /// No description provided for @edVerDiffSummary.
  ///
  /// In vi, this message translates to:
  /// **'So với bản hiện tại: thêm {a}, xóa {r}, sửa {c}'**
  String edVerDiffSummary(int a, int r, int c);

  /// No description provided for @edVerBlockAdded.
  ///
  /// In vi, this message translates to:
  /// **'Thêm: {text}'**
  String edVerBlockAdded(String text);

  /// No description provided for @edVerBlockRemoved.
  ///
  /// In vi, this message translates to:
  /// **'Xóa: {text}'**
  String edVerBlockRemoved(String text);

  /// No description provided for @edVerDoneHeadline.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo bản mới từ {when}'**
  String edVerDoneHeadline(String when);

  /// No description provided for @edVerDoneText.
  ///
  /// In vi, this message translates to:
  /// **'Bản trước khi khôi phục ({when}) vẫn nằm trong lịch sử. Khôi phục nhầm? Mở lịch sử và khôi phục lại bản đó.'**
  String edVerDoneText(String when);

  /// No description provided for @edVerCompareSummary.
  ///
  /// In vi, this message translates to:
  /// **'+{a} thêm · −{r} xóa · ~{c} sửa'**
  String edVerCompareSummary(int a, int r, int c);

  /// No description provided for @edVerScrubPosition.
  ///
  /// In vi, this message translates to:
  /// **'Bản {i}/{n}'**
  String edVerScrubPosition(int i, int n);

  /// No description provided for @edVerScrubDeltaFirst.
  ///
  /// In vi, this message translates to:
  /// **'Bản đầu tiên · {d} khối'**
  String edVerScrubDeltaFirst(int d);

  /// No description provided for @edVerScrubDelta.
  ///
  /// In vi, this message translates to:
  /// **'{d} khối thay đổi'**
  String edVerScrubDelta(int d);

  /// No description provided for @edFmtTouchBlockFirst.
  ///
  /// In vi, this message translates to:
  /// **'Chạm vào một khối trước'**
  String get edFmtTouchBlockFirst;

  /// No description provided for @edFmtStyleButton.
  ///
  /// In vi, this message translates to:
  /// **'Kiểu chữ và tô sáng'**
  String get edFmtStyleButton;

  /// No description provided for @edInlineBold.
  ///
  /// In vi, this message translates to:
  /// **'Chữ đậm'**
  String get edInlineBold;

  /// No description provided for @edInlineItalic.
  ///
  /// In vi, this message translates to:
  /// **'Chữ nghiêng'**
  String get edInlineItalic;

  /// No description provided for @edInlineUnderline.
  ///
  /// In vi, this message translates to:
  /// **'Gạch chân'**
  String get edInlineUnderline;

  /// No description provided for @edInlineSelectFirst.
  ///
  /// In vi, this message translates to:
  /// **'Chọn chữ trước khi định dạng'**
  String get edInlineSelectFirst;

  /// No description provided for @edFmtStyleTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểu chữ và tô sáng'**
  String get edFmtStyleTitle;

  /// No description provided for @edFmtStyleHint.
  ///
  /// In vi, this message translates to:
  /// **'Chọn kiểu và màu tô cho khối đang chọn (tô cả khối).'**
  String get edFmtStyleHint;

  /// No description provided for @edFmtStyleSection.
  ///
  /// In vi, this message translates to:
  /// **'Kiểu chữ (áp dụng cho khối đang chọn)'**
  String get edFmtStyleSection;

  /// No description provided for @edFmtHighlightSection.
  ///
  /// In vi, this message translates to:
  /// **'Màu tô sáng'**
  String get edFmtHighlightSection;

  /// No description provided for @edFmtStyleHeading.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề'**
  String get edFmtStyleHeading;

  /// No description provided for @edFmtStyleSubheading.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề phụ'**
  String get edFmtStyleSubheading;

  /// No description provided for @edFmtStyleBody.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung'**
  String get edFmtStyleBody;

  /// No description provided for @edFmtStyleMono.
  ///
  /// In vi, this message translates to:
  /// **'Monospace'**
  String get edFmtStyleMono;

  /// No description provided for @edFmtNoHighlight.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ tô sáng'**
  String get edFmtNoHighlight;

  /// No description provided for @edFmtClose.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get edFmtClose;

  /// No description provided for @edFmtTableButton.
  ///
  /// In vi, this message translates to:
  /// **'Chèn bảng'**
  String get edFmtTableButton;

  /// No description provided for @edFmtAddRow.
  ///
  /// In vi, this message translates to:
  /// **'Hàng'**
  String get edFmtAddRow;

  /// No description provided for @edFmtAddCol.
  ///
  /// In vi, this message translates to:
  /// **'Cột'**
  String get edFmtAddCol;

  /// No description provided for @edFmtDelRow.
  ///
  /// In vi, this message translates to:
  /// **'Xóa hàng'**
  String get edFmtDelRow;

  /// No description provided for @edFmtDelCol.
  ///
  /// In vi, this message translates to:
  /// **'Xóa cột'**
  String get edFmtDelCol;

  /// No description provided for @edFmtAddRowLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thêm hàng sau hàng đang chọn'**
  String get edFmtAddRowLabel;

  /// No description provided for @edFmtAddColLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thêm cột sau cột đang chọn'**
  String get edFmtAddColLabel;

  /// No description provided for @edFmtOptions.
  ///
  /// In vi, this message translates to:
  /// **'Tùy chọn bảng'**
  String get edFmtOptions;

  /// No description provided for @edFmtHeaderRow.
  ///
  /// In vi, this message translates to:
  /// **'Hàng đầu là tiêu đề'**
  String get edFmtHeaderRow;

  /// No description provided for @edFmtDeleteTable.
  ///
  /// In vi, this message translates to:
  /// **'Xóa bảng'**
  String get edFmtDeleteTable;

  /// No description provided for @edFmtTableHint.
  ///
  /// In vi, this message translates to:
  /// **'Chạm một ô để sửa. Hàng và cột mới chèn sau ô đang chọn. Tối đa 6 cột và 20 hàng.'**
  String get edFmtTableHint;

  /// No description provided for @edFmtMaxRows.
  ///
  /// In vi, this message translates to:
  /// **'Tối đa 20 hàng'**
  String get edFmtMaxRows;

  /// No description provided for @edFmtMaxCols.
  ///
  /// In vi, this message translates to:
  /// **'Tối đa 6 cột'**
  String get edFmtMaxCols;

  /// No description provided for @edFmtMinRows.
  ///
  /// In vi, this message translates to:
  /// **'Bảng cần ít nhất 1 hàng'**
  String get edFmtMinRows;

  /// No description provided for @edFmtMinCols.
  ///
  /// In vi, this message translates to:
  /// **'Bảng cần ít nhất 1 cột'**
  String get edFmtMinCols;

  /// No description provided for @edFmtHighlightNames1.
  ///
  /// In vi, this message translates to:
  /// **'Vàng'**
  String get edFmtHighlightNames1;

  /// No description provided for @edFmtHighlightNames2.
  ///
  /// In vi, this message translates to:
  /// **'Xanh lá'**
  String get edFmtHighlightNames2;

  /// No description provided for @edFmtHighlightNames3.
  ///
  /// In vi, this message translates to:
  /// **'Xanh dương'**
  String get edFmtHighlightNames3;

  /// No description provided for @edFmtHighlightNames4.
  ///
  /// In vi, this message translates to:
  /// **'Đỏ'**
  String get edFmtHighlightNames4;

  /// No description provided for @edFmtHighlightNames5.
  ///
  /// In vi, this message translates to:
  /// **'Cam'**
  String get edFmtHighlightNames5;

  /// No description provided for @edFmtHighlightLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tô màu {color}'**
  String edFmtHighlightLabel(String color);

  /// No description provided for @edFmtSize.
  ///
  /// In vi, this message translates to:
  /// **'{rows} hàng × {cols} cột'**
  String edFmtSize(int rows, int cols);

  /// No description provided for @edFmtCellLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hàng {row}, cột {col}'**
  String edFmtCellLabel(int row, int col);

  /// No description provided for @edFmtTableLabel.
  ///
  /// In vi, this message translates to:
  /// **'Bảng {rows} hàng {cols} cột'**
  String edFmtTableLabel(int rows, int cols);

  /// No description provided for @edDueTitle.
  ///
  /// In vi, this message translates to:
  /// **'Checklist có hạn'**
  String get edDueTitle;

  /// No description provided for @edDueBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại ghi chú'**
  String get edDueBack;

  /// No description provided for @edDueChip.
  ///
  /// In vi, this message translates to:
  /// **'Việc có hạn'**
  String get edDueChip;

  /// No description provided for @edDueLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được ghi chú'**
  String get edDueLoadError;

  /// No description provided for @edDueRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get edDueRetry;

  /// No description provided for @edDueEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có việc cần làm'**
  String get edDueEmptyTitle;

  /// No description provided for @edDueEmptyText.
  ///
  /// In vi, this message translates to:
  /// **'Thêm khối \"Việc cần làm\" trong ghi chú rồi quay lại đây để đặt hạn và nhắc.'**
  String get edDueEmptyText;

  /// No description provided for @edDueInfo.
  ///
  /// In vi, this message translates to:
  /// **'Việc có hạn tự xuất hiện trong Việc đến hạn của Lịch và nhắc theo giờ bạn chọn.'**
  String get edDueInfo;

  /// No description provided for @edDueNoDue.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đặt hạn'**
  String get edDueNoDue;

  /// No description provided for @edDueUntitled.
  ///
  /// In vi, this message translates to:
  /// **'Việc chưa có nội dung'**
  String get edDueUntitled;

  /// No description provided for @edDueViewOnly.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem hoặc bình luận nên không đặt được hạn.'**
  String get edDueViewOnly;

  /// No description provided for @edDueViewOnlyToast.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ người chỉnh sửa trở lên mới đặt được hạn.'**
  String get edDueViewOnlyToast;

  /// No description provided for @edDueFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đặt được hạn. Thử lại sau.'**
  String get edDueFailed;

  /// No description provided for @edDueSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu hạn'**
  String get edDueSaved;

  /// No description provided for @edDueGateTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa bật thông báo'**
  String get edDueGateTitle;

  /// No description provided for @edDueGateText.
  ///
  /// In vi, this message translates to:
  /// **'Có việc đã đặt nhắc nhưng thông báo đang tắt nên lời nhắc chưa được gửi.'**
  String get edDueGateText;

  /// No description provided for @edDueGateAction.
  ///
  /// In vi, this message translates to:
  /// **'Bật thông báo'**
  String get edDueGateAction;

  /// No description provided for @edDueRemindUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Lời nhắc chưa khả dụng ở bản này. Hạn vẫn hiện trên Lịch.'**
  String get edDueRemindUnavailable;

  /// No description provided for @edDueStateDone.
  ///
  /// In vi, this message translates to:
  /// **'đã xong'**
  String get edDueStateDone;

  /// No description provided for @edDueStateOverdue.
  ///
  /// In vi, this message translates to:
  /// **'quá hạn'**
  String get edDueStateOverdue;

  /// No description provided for @edDueStateToday.
  ///
  /// In vi, this message translates to:
  /// **'hôm nay'**
  String get edDueStateToday;

  /// No description provided for @edDueStateUpcoming.
  ///
  /// In vi, this message translates to:
  /// **'sắp tới'**
  String get edDueStateUpcoming;

  /// No description provided for @edDueStateNone.
  ///
  /// In vi, this message translates to:
  /// **'chưa đặt hạn'**
  String get edDueStateNone;

  /// No description provided for @edDueChipCount.
  ///
  /// In vi, this message translates to:
  /// **'Việc có hạn · {n}'**
  String edDueChipCount(int n);

  /// No description provided for @edDueTotal.
  ///
  /// In vi, this message translates to:
  /// **'{n} việc'**
  String edDueTotal(int n);

  /// No description provided for @edDueToday.
  ///
  /// In vi, this message translates to:
  /// **'{n} hôm nay'**
  String edDueToday(int n);

  /// No description provided for @edDueOverdue.
  ///
  /// In vi, this message translates to:
  /// **'{n} quá hạn'**
  String edDueOverdue(int n);

  /// No description provided for @edDueDone.
  ///
  /// In vi, this message translates to:
  /// **'{n} đã xong'**
  String edDueDone(int n);

  /// No description provided for @edDueRemindOnTime.
  ///
  /// In vi, this message translates to:
  /// **'nhắc đúng hạn'**
  String get edDueRemindOnTime;

  /// No description provided for @edDueRemindHour.
  ///
  /// In vi, this message translates to:
  /// **'nhắc trước 1 giờ'**
  String get edDueRemindHour;

  /// No description provided for @edDueRemindMinutes.
  ///
  /// In vi, this message translates to:
  /// **'nhắc trước {m} phút'**
  String edDueRemindMinutes(int m);

  /// No description provided for @edDueRowLabel.
  ///
  /// In vi, this message translates to:
  /// **'{title}, hạn {due}, {state}'**
  String edDueRowLabel(String title, String due, String state);

  /// No description provided for @edDueRowLabelRemind.
  ///
  /// In vi, this message translates to:
  /// **'{title}, hạn {due}, {state}, {remind}'**
  String edDueRowLabelRemind(
    String title,
    String due,
    String state,
    String remind,
  );

  /// No description provided for @edExpChip.
  ///
  /// In vi, this message translates to:
  /// **'Xuất'**
  String get edExpChip;

  /// No description provided for @edExpBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get edExpBack;

  /// No description provided for @edExpTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xuất ghi chú'**
  String get edExpTitle;

  /// No description provided for @edExpLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được ghi chú'**
  String get edExpLoadError;

  /// No description provided for @edExpRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get edExpRetry;

  /// No description provided for @edExpFormat.
  ///
  /// In vi, this message translates to:
  /// **'Định dạng'**
  String get edExpFormat;

  /// No description provided for @edExpMarkdown.
  ///
  /// In vi, this message translates to:
  /// **'Markdown'**
  String get edExpMarkdown;

  /// No description provided for @edExpText.
  ///
  /// In vi, this message translates to:
  /// **'Văn bản'**
  String get edExpText;

  /// No description provided for @edExpPdf.
  ///
  /// In vi, this message translates to:
  /// **'PDF'**
  String get edExpPdf;

  /// No description provided for @edExpPdfUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'PDF chưa khả dụng ở bản này (chưa có bộ tạo PDF). Dùng Markdown hoặc Văn bản.'**
  String get edExpPdfUnavailable;

  /// No description provided for @edExpOfflineOk.
  ///
  /// In vi, this message translates to:
  /// **'Tạo ngay trên máy, dùng được khi ngoại tuyến.'**
  String get edExpOfflineOk;

  /// No description provided for @edExpNotIncluded.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận và tệp đính kèm chưa được đưa vào tệp xuất.'**
  String get edExpNotIncluded;

  /// No description provided for @edExpCreate.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tệp'**
  String get edExpCreate;

  /// No description provided for @edExpCreating.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo tệp…'**
  String get edExpCreating;

  /// No description provided for @edExpDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo tệp'**
  String get edExpDone;

  /// No description provided for @edExpShare.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ'**
  String get edExpShare;

  /// No description provided for @edExpShareUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ tệp chưa khả dụng ở bản này.'**
  String get edExpShareUnavailable;

  /// No description provided for @edExpShared.
  ///
  /// In vi, this message translates to:
  /// **'Đã chuyển tệp tới hộp thoại chia sẻ'**
  String get edExpShared;

  /// No description provided for @edExpShareFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chia sẻ được tệp.'**
  String get edExpShareFailed;

  /// No description provided for @edExpAgain.
  ///
  /// In vi, this message translates to:
  /// **'Xuất lại với tùy chọn khác'**
  String get edExpAgain;

  /// No description provided for @edExpPreviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước'**
  String get edExpPreviewTitle;

  /// No description provided for @edExpUntitled.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú không tên'**
  String get edExpUntitled;

  /// No description provided for @edMeetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ họp'**
  String get edMeetTitle;

  /// No description provided for @edMeetBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get edMeetBack;

  /// No description provided for @edMeetFinish.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc'**
  String get edMeetFinish;

  /// No description provided for @edMeetOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — ghi nhanh vẫn lưu trên máy'**
  String get edMeetOffline;

  /// No description provided for @edMeetViewerNotice.
  ///
  /// In vi, this message translates to:
  /// **'Bạn xem được đồng hồ họp; ghi quyết định và việc cần quyền chỉnh sửa.'**
  String get edMeetViewerNotice;

  /// No description provided for @edMeetDecision.
  ///
  /// In vi, this message translates to:
  /// **'Ghi quyết định'**
  String get edMeetDecision;

  /// No description provided for @edMeetAddTask.
  ///
  /// In vi, this message translates to:
  /// **'Thêm việc'**
  String get edMeetAddTask;

  /// No description provided for @edMeetNext.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiếp theo'**
  String get edMeetNext;

  /// No description provided for @edMeetFinishMeeting.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc buổi họp'**
  String get edMeetFinishMeeting;

  /// No description provided for @edMeetPause.
  ///
  /// In vi, this message translates to:
  /// **'Tạm dừng'**
  String get edMeetPause;

  /// No description provided for @edMeetResume.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get edMeetResume;

  /// No description provided for @edMeetPaused.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạm dừng'**
  String get edMeetPaused;

  /// No description provided for @edMeetDecisionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi quyết định'**
  String get edMeetDecisionTitle;

  /// No description provided for @edMeetDecisionHint.
  ///
  /// In vi, this message translates to:
  /// **'Quyết định là gì?'**
  String get edMeetDecisionHint;

  /// No description provided for @edMeetDecisionField.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung quyết định'**
  String get edMeetDecisionField;

  /// No description provided for @edMeetRecord.
  ///
  /// In vi, this message translates to:
  /// **'Ghi lại'**
  String get edMeetRecord;

  /// No description provided for @edMeetCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get edMeetCancel;

  /// No description provided for @edMeetTaskTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm việc'**
  String get edMeetTaskTitle;

  /// No description provided for @edMeetTaskHint.
  ///
  /// In vi, this message translates to:
  /// **'Việc cần làm'**
  String get edMeetTaskHint;

  /// No description provided for @edMeetTaskField.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung việc'**
  String get edMeetTaskField;

  /// No description provided for @edMeetAssignTo.
  ///
  /// In vi, this message translates to:
  /// **'Giao cho'**
  String get edMeetAssignTo;

  /// No description provided for @edMeetNobody.
  ///
  /// In vi, this message translates to:
  /// **'Chưa giao'**
  String get edMeetNobody;

  /// No description provided for @edMeetDue.
  ///
  /// In vi, this message translates to:
  /// **'Hạn'**
  String get edMeetDue;

  /// No description provided for @edMeetNoDue.
  ///
  /// In vi, this message translates to:
  /// **'Không hạn'**
  String get edMeetNoDue;

  /// No description provided for @edMeetToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get edMeetToday;

  /// No description provided for @edMeetTomorrow.
  ///
  /// In vi, this message translates to:
  /// **'Ngày mai'**
  String get edMeetTomorrow;

  /// No description provided for @edMeetInAWeek.
  ///
  /// In vi, this message translates to:
  /// **'7 ngày nữa'**
  String get edMeetInAWeek;

  /// No description provided for @edMeetSummaryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tóm tắt buổi họp'**
  String get edMeetSummaryTitle;

  /// No description provided for @edMeetShare.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ'**
  String get edMeetShare;

  /// No description provided for @edMeetSaveToNote.
  ///
  /// In vi, this message translates to:
  /// **'Lưu vào ghi chú'**
  String get edMeetSaveToNote;

  /// No description provided for @edMeetSavedToNote.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu vào ghi chú'**
  String get edMeetSavedToNote;

  /// No description provided for @edMeetDone.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get edMeetDone;

  /// No description provided for @edMeetExitTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thoát chế độ họp?'**
  String get edMeetExitTitle;

  /// No description provided for @edMeetExitBody.
  ///
  /// In vi, this message translates to:
  /// **'Quyết định và việc đã ghi vẫn nằm trong ghi chú.'**
  String get edMeetExitBody;

  /// No description provided for @edMeetStay.
  ///
  /// In vi, this message translates to:
  /// **'Ở lại'**
  String get edMeetStay;

  /// No description provided for @edMeetLeave.
  ///
  /// In vi, this message translates to:
  /// **'Thoát'**
  String get edMeetLeave;

  /// No description provided for @edMeetLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được ghi chú họp'**
  String get edMeetLoadError;

  /// No description provided for @edMeetRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get edMeetRetry;

  /// No description provided for @edMeetCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép tóm tắt'**
  String get edMeetCopied;

  /// No description provided for @edMeetDecisionSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi quyết định'**
  String get edMeetDecisionSaved;

  /// No description provided for @edMeetTaskSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm việc'**
  String get edMeetTaskSaved;

  /// No description provided for @edMeetAgenda.
  ///
  /// In vi, this message translates to:
  /// **'Chương trình'**
  String get edMeetAgenda;

  /// No description provided for @edMeetToEventTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chữ thành sự kiện'**
  String get edMeetToEventTitle;

  /// No description provided for @edMeetToEventOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — sự kiện lưu trên máy, đồng bộ khi có mạng'**
  String get edMeetToEventOffline;

  /// No description provided for @edMeetToEventHint.
  ///
  /// In vi, this message translates to:
  /// **'Chạm vào cụm được gạch chấm để tạo sự kiện. Chỉ phân tích trên máy bạn.'**
  String get edMeetToEventHint;

  /// No description provided for @edMeetToEventViewer.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ người có quyền chỉnh sửa mới tạo được sự kiện.'**
  String get edMeetToEventViewer;

  /// No description provided for @edMeetNoMatch.
  ///
  /// In vi, this message translates to:
  /// **'Không thấy ngày giờ nào trong ghi chú này.'**
  String get edMeetNoMatch;

  /// No description provided for @edMeetFound.
  ///
  /// In vi, this message translates to:
  /// **'Ngày giờ tìm thấy'**
  String get edMeetFound;

  /// No description provided for @edMeetSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo sự kiện từ ghi chú?'**
  String get edMeetSheetTitle;

  /// No description provided for @edMeetEventName.
  ///
  /// In vi, this message translates to:
  /// **'Tên sự kiện'**
  String get edMeetEventName;

  /// No description provided for @edMeetDuration.
  ///
  /// In vi, this message translates to:
  /// **'Thời lượng'**
  String get edMeetDuration;

  /// No description provided for @edMeetColor.
  ///
  /// In vi, this message translates to:
  /// **'Màu'**
  String get edMeetColor;

  /// No description provided for @edMeetSkip.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua'**
  String get edMeetSkip;

  /// No description provided for @edMeetCreate.
  ///
  /// In vi, this message translates to:
  /// **'Tạo sự kiện'**
  String get edMeetCreate;

  /// No description provided for @edMeetAskTime.
  ///
  /// In vi, this message translates to:
  /// **'Giờ nào?'**
  String get edMeetAskTime;

  /// No description provided for @edMeetNoTimeNote.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giờ trong chữ nên đặt 09:00; bạn sửa được sau.'**
  String get edMeetNoTimeNote;

  /// No description provided for @edMeetView.
  ///
  /// In vi, this message translates to:
  /// **'Xem'**
  String get edMeetView;

  /// No description provided for @edMeetSavedOffline.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu trên máy, sẽ đồng bộ khi có mạng'**
  String get edMeetSavedOffline;

  /// No description provided for @edMeetEmptyName.
  ///
  /// In vi, this message translates to:
  /// **'Hãy đặt tên cho sự kiện'**
  String get edMeetEmptyName;

  /// No description provided for @edMeetItemOf.
  ///
  /// In vi, this message translates to:
  /// **'Mục {i}/{n}'**
  String edMeetItemOf(int i, int n);

  /// No description provided for @edMeetPlanned.
  ///
  /// In vi, this message translates to:
  /// **'Kế hoạch {minutes} phút'**
  String edMeetPlanned(int minutes);

  /// No description provided for @edMeetOver.
  ///
  /// In vi, this message translates to:
  /// **'Quá giờ {clock}'**
  String edMeetOver(String clock);

  /// No description provided for @edMeetCounts.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi {d} quyết định · {t} việc'**
  String edMeetCounts(int d, int t);

  /// No description provided for @edMeetAssigneeChip.
  ///
  /// In vi, this message translates to:
  /// **'Giao cho {name}'**
  String edMeetAssigneeChip(String name);

  /// No description provided for @edMeetCreatedEvent.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo sự kiện “{title}”'**
  String edMeetCreatedEvent(String title);

  /// No description provided for @edMeetHitLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tạo sự kiện từ “{text}”'**
  String edMeetHitLabel(String text);

  /// No description provided for @edMeetMinutes1h.
  ///
  /// In vi, this message translates to:
  /// **'1 giờ'**
  String get edMeetMinutes1h;

  /// No description provided for @edMeetMinutesHours.
  ///
  /// In vi, this message translates to:
  /// **'{h} giờ'**
  String edMeetMinutesHours(int h);

  /// No description provided for @edMeetMinutesMin.
  ///
  /// In vi, this message translates to:
  /// **'{m} phút'**
  String edMeetMinutesMin(int m);

  /// No description provided for @edEvnBadge.
  ///
  /// In vi, this message translates to:
  /// **'Từ sự kiện · tự cập nhật'**
  String get edEvnBadge;

  /// No description provided for @edEvnOpenEvent.
  ///
  /// In vi, this message translates to:
  /// **'Mở sự kiện'**
  String get edEvnOpenEvent;

  /// No description provided for @edEvnWhoCanView.
  ///
  /// In vi, this message translates to:
  /// **'Ai xem và sửa'**
  String get edEvnWhoCanView;

  /// No description provided for @edEvnSeries.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú chung của cả chuỗi'**
  String get edEvnSeries;

  /// No description provided for @edEvnAccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ai xem và sửa'**
  String get edEvnAccessTitle;

  /// No description provided for @edEvnAccessBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại ghi chú'**
  String get edEvnAccessBack;

  /// No description provided for @edEvnAccessIntro.
  ///
  /// In vi, this message translates to:
  /// **'Quyền xem và sửa theo vai trò trong không gian làm việc, không theo danh sách người được mời vào sự kiện.'**
  String get edEvnAccessIntro;

  /// No description provided for @edEvnAccessNote.
  ///
  /// In vi, this message translates to:
  /// **'Người được mời vào sự kiện chỉ nhận thông báo; việc mời không đổi quyền của họ với ghi chú này.'**
  String get edEvnAccessNote;

  /// No description provided for @edEvnAccessNotMember.
  ///
  /// In vi, this message translates to:
  /// **'Người ngoài không gian làm việc không xem được ghi chú này, dù được mời vào sự kiện.'**
  String get edEvnAccessNotMember;

  /// No description provided for @edEvnMe.
  ///
  /// In vi, this message translates to:
  /// **'Bạn'**
  String get edEvnMe;

  /// No description provided for @edEvnInEvent.
  ///
  /// In vi, this message translates to:
  /// **'Có trong sự kiện'**
  String get edEvnInEvent;

  /// No description provided for @edEvnCanView.
  ///
  /// In vi, this message translates to:
  /// **'Xem'**
  String get edEvnCanView;

  /// No description provided for @edEvnCanComment.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận'**
  String get edEvnCanComment;

  /// No description provided for @edEvnCanEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa'**
  String get edEvnCanEdit;

  /// No description provided for @edEvnLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được danh sách thành viên'**
  String get edEvnLoadError;

  /// No description provided for @edEvnRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get edEvnRetry;

  /// No description provided for @edEvnNoMembers.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thành viên nào.'**
  String get edEvnNoMembers;

  /// No description provided for @edEvnNone.
  ///
  /// In vi, this message translates to:
  /// **'Không có quyền nào'**
  String get edEvnNone;

  /// No description provided for @edEvnOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu của ghi chú này'**
  String get edEvnOfflineTitle;

  /// No description provided for @edEvnOfflineText.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú này chưa được tải về máy và đang ngoại tuyến nên chưa mở được. Đây không phải ghi chú trống — nội dung vẫn an toàn trên máy chủ.'**
  String get edEvnOfflineText;

  /// No description provided for @edEvnOfflineAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử tải lại'**
  String get edEvnOfflineAction;

  /// No description provided for @edEvnOfflineBack.
  ///
  /// In vi, this message translates to:
  /// **'Về danh sách ghi chú'**
  String get edEvnOfflineBack;

  /// No description provided for @edEvnOrdinal.
  ///
  /// In vi, this message translates to:
  /// **'Lần {n} của chuỗi'**
  String edEvnOrdinal(int n);

  /// No description provided for @edEvnAttendeesNone.
  ///
  /// In vi, this message translates to:
  /// **'Chưa mời ai'**
  String get edEvnAttendeesNone;

  /// No description provided for @edEvnAttendees.
  ///
  /// In vi, this message translates to:
  /// **'{n} người được mời'**
  String edEvnAttendees(int n);

  /// No description provided for @edEvnRowLabel.
  ///
  /// In vi, this message translates to:
  /// **'{name}, {role}: {perms}'**
  String edEvnRowLabel(String name, String role, String perms);

  /// No description provided for @edLockChip.
  ///
  /// In vi, this message translates to:
  /// **'Khóa'**
  String get edLockChip;

  /// No description provided for @edLockChipOn.
  ///
  /// In vi, this message translates to:
  /// **'Đã khóa'**
  String get edLockChipOn;

  /// No description provided for @edLockBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get edLockBack;

  /// No description provided for @edLockTitle.
  ///
  /// In vi, this message translates to:
  /// **'Khóa ghi chú'**
  String get edLockTitle;

  /// No description provided for @edLockSwitchLabel.
  ///
  /// In vi, this message translates to:
  /// **'Khóa ghi chú này'**
  String get edLockSwitchLabel;

  /// No description provided for @edLockSwitchSub.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ ghi chú này, không ảnh hưởng ghi chú khác'**
  String get edLockSwitchSub;

  /// No description provided for @edLockHideLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn xem trước ở danh sách'**
  String get edLockHideLabel;

  /// No description provided for @edLockHideSub.
  ///
  /// In vi, this message translates to:
  /// **'Cũng ẩn khỏi kết quả tìm kiếm (tiêu đề vẫn hiện)'**
  String get edLockHideSub;

  /// No description provided for @edLockRelockLabel.
  ///
  /// In vi, this message translates to:
  /// **'Khóa lại sau'**
  String get edLockRelockLabel;

  /// No description provided for @edLockInfoOff.
  ///
  /// In vi, this message translates to:
  /// **'Bật để yêu cầu xác thực mỗi khi mở ghi chú này.'**
  String get edLockInfoOff;

  /// No description provided for @edLockInfoOn.
  ///
  /// In vi, this message translates to:
  /// **'Mở bằng Face ID/vân tay hoặc mã của thiết bị. Nội dung được che khi app vào nền, nên màn hình đa nhiệm không lộ ghi chú. Cài đặt chỉ áp dụng trên máy này.'**
  String get edLockInfoOn;

  /// No description provided for @edLockUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Khóa ghi chú chưa khả dụng ở bản này (chưa nối xác thực của thiết bị).'**
  String get edLockUnavailable;

  /// No description provided for @edLockOffTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tắt khóa ghi chú này?'**
  String get edLockOffTitle;

  /// No description provided for @edLockOffText.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú sẽ lại hiện xem trước trong danh sách và tìm kiếm.'**
  String get edLockOffText;

  /// No description provided for @edLockKeep.
  ///
  /// In vi, this message translates to:
  /// **'Giữ khóa'**
  String get edLockKeep;

  /// No description provided for @edLockTurnOff.
  ///
  /// In vi, this message translates to:
  /// **'Tắt khóa'**
  String get edLockTurnOff;

  /// No description provided for @edLockLockedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú đã khóa'**
  String get edLockLockedTitle;

  /// No description provided for @edLockLockedText.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực để xem nội dung.'**
  String get edLockLockedText;

  /// No description provided for @edLockUnlock.
  ///
  /// In vi, this message translates to:
  /// **'Mở bằng sinh trắc học'**
  String get edLockUnlock;

  /// No description provided for @edLockAuthenticating.
  ///
  /// In vi, this message translates to:
  /// **'Đang xác thực…'**
  String get edLockAuthenticating;

  /// No description provided for @edLockFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa nhận ra. Hãy thử lại.'**
  String get edLockFailed;

  /// No description provided for @edLockTooMany.
  ///
  /// In vi, this message translates to:
  /// **'Sai quá 3 lần. Thử lại sau 30 giây.'**
  String get edLockTooMany;

  /// No description provided for @edLockUnavailableAuth.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị chưa bật xác thực nên chưa mở được ghi chú này.'**
  String get edLockUnavailableAuth;

  /// No description provided for @edViewBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại ghi chú'**
  String get edViewBack;

  /// No description provided for @edViewLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được ghi chú'**
  String get edViewLoadError;

  /// No description provided for @edViewRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get edViewRetry;

  /// No description provided for @edViewFindChip.
  ///
  /// In vi, this message translates to:
  /// **'Tìm trong ghi chú'**
  String get edViewFindChip;

  /// No description provided for @edViewFindHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm trong ghi chú'**
  String get edViewFindHint;

  /// No description provided for @edViewNone.
  ///
  /// In vi, this message translates to:
  /// **'Không có'**
  String get edViewNone;

  /// No description provided for @edViewPrev.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả trước'**
  String get edViewPrev;

  /// No description provided for @edViewNext.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả sau'**
  String get edViewNext;

  /// No description provided for @edViewMatchCase.
  ///
  /// In vi, this message translates to:
  /// **'Phân biệt hoa/thường'**
  String get edViewMatchCase;

  /// No description provided for @edViewClear.
  ///
  /// In vi, this message translates to:
  /// **'Xóa từ khóa'**
  String get edViewClear;

  /// No description provided for @edViewFindEmptyDoc.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú này chưa có nội dung để tìm.'**
  String get edViewFindEmptyDoc;

  /// No description provided for @edViewCollapseChip.
  ///
  /// In vi, this message translates to:
  /// **'Gập/mở mục'**
  String get edViewCollapseChip;

  /// No description provided for @edViewCollapseTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gập/mở mục'**
  String get edViewCollapseTitle;

  /// No description provided for @edViewExpandAll.
  ///
  /// In vi, this message translates to:
  /// **'Mở tất cả'**
  String get edViewExpandAll;

  /// No description provided for @edViewCollapseAll.
  ///
  /// In vi, this message translates to:
  /// **'Gập tất cả'**
  String get edViewCollapseAll;

  /// No description provided for @edViewCollapseNote.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái gập được nhớ riêng trên máy bạn, không ảnh hưởng người khác trong ghi chú chung.'**
  String get edViewCollapseNote;

  /// No description provided for @edViewNoSectionsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có mục nào để gập'**
  String get edViewNoSectionsTitle;

  /// No description provided for @edViewNoSectionsText.
  ///
  /// In vi, this message translates to:
  /// **'Thêm tiêu đề mục trong ghi chú để gập/mở từng phần.'**
  String get edViewNoSectionsText;

  /// No description provided for @edViewCountLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả {i} trên {total}'**
  String edViewCountLabel(int i, int total);

  /// No description provided for @edViewHidden.
  ///
  /// In vi, this message translates to:
  /// **'{n} dòng ẩn'**
  String edViewHidden(int n);

  /// No description provided for @edViewCollapseSection.
  ///
  /// In vi, this message translates to:
  /// **'Gập mục {title}'**
  String edViewCollapseSection(String title);

  /// No description provided for @edViewExpandSection.
  ///
  /// In vi, this message translates to:
  /// **'Mở mục {title}'**
  String edViewExpandSection(String title);

  /// No description provided for @edLinksTitle.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết giữa ghi chú'**
  String get edLinksTitle;

  /// No description provided for @edLinksChip.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết'**
  String get edLinksChip;

  /// No description provided for @edLinksBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại ghi chú'**
  String get edLinksBack;

  /// No description provided for @edLinksLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được liên kết'**
  String get edLinksLoadError;

  /// No description provided for @edLinksRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get edLinksRetry;

  /// No description provided for @edLinksOutTitle.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết trong ghi chú này'**
  String get edLinksOutTitle;

  /// No description provided for @edLinksOutEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú này chưa liên kết tới ghi chú nào. Thêm bằng nút bên dưới hoặc gõ [[Tên ghi chú]].'**
  String get edLinksOutEmpty;

  /// No description provided for @edLinksGone.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú không còn (đã xóa hoặc đổi tên)'**
  String get edLinksGone;

  /// No description provided for @edLinksAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm liên kết'**
  String get edLinksAdd;

  /// No description provided for @edLinksPickTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ghi chú để liên kết'**
  String get edLinksPickTitle;

  /// No description provided for @edLinksPickEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ghi chú nào khác để liên kết.'**
  String get edLinksPickEmpty;

  /// No description provided for @edLinksAdded.
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm liên kết vào cuối ghi chú'**
  String get edLinksAdded;

  /// No description provided for @edLinksAddFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thêm được liên kết. Thử lại sau.'**
  String get edLinksAddFailed;

  /// No description provided for @edLinksViewOnly.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem hoặc bình luận nên không thêm được liên kết.'**
  String get edLinksViewOnly;

  /// No description provided for @edLinksHint.
  ///
  /// In vi, this message translates to:
  /// **'Gõ [[Tên ghi chú]] trong ghi chú để liên kết. Ghi chú được nhắc sẽ hiện mục \"Được nhắc ở\".'**
  String get edLinksHint;

  /// No description provided for @edLinksBackEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ghi chú nào nhắc tới ghi chú này.'**
  String get edLinksBackEmpty;

  /// No description provided for @edLinksBackTitle.
  ///
  /// In vi, this message translates to:
  /// **'Được nhắc ở {n}'**
  String edLinksBackTitle(int n);

  /// No description provided for @edLinksOpen.
  ///
  /// In vi, this message translates to:
  /// **'Mở ghi chú {title}'**
  String edLinksOpen(String title);

  /// No description provided for @edLinksGoneLabel.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết tới {title}: ghi chú không còn'**
  String edLinksGoneLabel(String title);

  /// No description provided for @edLinksBackLabel.
  ///
  /// In vi, this message translates to:
  /// **'Được nhắc ở {title}: {snippet}'**
  String edLinksBackLabel(String title, String snippet);

  /// No description provided for @edPresMe.
  ///
  /// In vi, this message translates to:
  /// **'Bạn'**
  String get edPresMe;

  /// No description provided for @edPresTyping.
  ///
  /// In vi, this message translates to:
  /// **'Đang gõ'**
  String get edPresTyping;

  /// No description provided for @edPresViewing.
  ///
  /// In vi, this message translates to:
  /// **'Đang xem'**
  String get edPresViewing;

  /// No description provided for @edPresBarFew.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh của họ hiện ở đầu ghi chú. Khi họ thoát, ảnh tự biến mất.'**
  String get edPresBarFew;

  /// No description provided for @edPresOffline.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang ngoại tuyến nên app không hiện người đang xem và cũng không báo lỗi. Bạn vẫn đọc và sửa bình thường; mọi thay đổi gộp khi có mạng.'**
  String get edPresOffline;

  /// No description provided for @edPresUnavailableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xem được người đang mở ghi chú'**
  String get edPresUnavailableTitle;

  /// No description provided for @edPresUnavailableText.
  ///
  /// In vi, this message translates to:
  /// **'Tính năng này chưa khả dụng ở bản này. Bạn vẫn đọc và sửa ghi chú bình thường.'**
  String get edPresUnavailableText;

  /// No description provided for @edPresLockedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú đang khóa'**
  String get edPresLockedTitle;

  /// No description provided for @edPresLockedText.
  ///
  /// In vi, this message translates to:
  /// **'Mở khóa ghi chú để xem ai đang mở nó.'**
  String get edPresLockedText;

  /// No description provided for @edPresBarHint.
  ///
  /// In vi, this message translates to:
  /// **'Chạm để xem đủ tên'**
  String get edPresBarHint;

  /// No description provided for @edPresTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang xem · {total}'**
  String edPresTitle(int total);

  /// No description provided for @edPresBarMany.
  ///
  /// In vi, this message translates to:
  /// **'Thanh ghi chú chỉ đủ chỗ cho vài ảnh — số “+{n}” là người còn lại. Danh sách dưới đây có đủ tên.'**
  String edPresBarMany(int n);

  /// No description provided for @edEdChipViewer.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ xem'**
  String get edEdChipViewer;

  /// No description provided for @edEdChipCommenter.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ bình luận'**
  String get edEdChipCommenter;

  /// No description provided for @edEdBannerViewer.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ xem: bạn đọc được nhưng không sửa được ghi chú này.'**
  String get edEdBannerViewer;

  /// No description provided for @edEdBannerCommenter.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đọc và bình luận được, chưa sửa được nội dung.'**
  String get edEdBannerCommenter;

  /// No description provided for @edEdCheckBlocked.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem nên không đổi được ô này'**
  String get edEdCheckBlocked;

  /// No description provided for @edEdRejectedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi của bạn bị từ chối'**
  String get edEdRejectedTitle;

  /// No description provided for @edEdRejectedText.
  ///
  /// In vi, this message translates to:
  /// **'Quyền của bạn bị hạ xuống lúc đang ngoại tuyến. Bản nháp vẫn giữ trên máy để bạn sao chép.'**
  String get edEdRejectedText;

  /// No description provided for @edEdDraftCaption.
  ///
  /// In vi, this message translates to:
  /// **'Bản nháp trên máy'**
  String get edEdDraftCaption;

  /// No description provided for @edEdCopyDraft.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép bản nháp'**
  String get edEdCopyDraft;

  /// No description provided for @edEdDraftCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép bản nháp'**
  String get edEdDraftCopied;

  /// No description provided for @edEdRejectedDetails.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết bị từ chối'**
  String get edEdRejectedDetails;

  /// No description provided for @edEdOutline.
  ///
  /// In vi, this message translates to:
  /// **'Mục lục'**
  String get edEdOutline;

  /// No description provided for @edEdOutlineClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get edEdOutlineClose;

  /// No description provided for @edEdToTop.
  ///
  /// In vi, this message translates to:
  /// **'Lên đầu ghi chú'**
  String get edEdToTop;

  /// No description provided for @edEdToBottom.
  ///
  /// In vi, this message translates to:
  /// **'Xuống cuối ghi chú'**
  String get edEdToBottom;

  /// No description provided for @edEdSectionNow.
  ///
  /// In vi, this message translates to:
  /// **'Đang ở mục {title}'**
  String edEdSectionNow(String title);

  /// No description provided for @edEdWords.
  ///
  /// In vi, this message translates to:
  /// **'{n} từ'**
  String edEdWords(int n);

  /// No description provided for @edEdReadMinutes.
  ///
  /// In vi, this message translates to:
  /// **'~{m} phút đọc'**
  String edEdReadMinutes(int m);

  /// No description provided for @edEdOutlineItem.
  ///
  /// In vi, this message translates to:
  /// **'Đến mục {title}'**
  String edEdOutlineItem(String title);

  /// No description provided for @edEdAttachmentsChip.
  ///
  /// In vi, this message translates to:
  /// **'Tệp đính kèm · {n}'**
  String edEdAttachmentsChip(int n);

  /// No description provided for @edEdImagesChip.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh · {n}'**
  String edEdImagesChip(int n);

  /// No description provided for @edEdCommentsChipEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận'**
  String get edEdCommentsChipEmpty;

  /// No description provided for @edEdCommentsChip.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận · {n}'**
  String edEdCommentsChip(int n);

  /// No description provided for @edEdBlockComments.
  ///
  /// In vi, this message translates to:
  /// **'Đoạn có {n} bình luận'**
  String edEdBlockComments(int n);

  /// No description provided for @edEdCommentsUnresolved.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận, {n} chưa xử lý'**
  String edEdCommentsUnresolved(int n);

  /// No description provided for @edPageSaveBeforeAssign.
  ///
  /// In vi, this message translates to:
  /// **'Hãy lưu ghi chú trước khi giao việc.'**
  String get edPageSaveBeforeAssign;

  /// No description provided for @edPageTodo.
  ///
  /// In vi, this message translates to:
  /// **'Việc cần làm'**
  String get edPageTodo;

  /// No description provided for @edPageNoAccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền xem ghi chú này'**
  String get edPageNoAccessTitle;

  /// No description provided for @edPageNoAccessText.
  ///
  /// In vi, this message translates to:
  /// **'Hãy nhờ chủ sở hữu hoặc quản trị viên của không gian làm việc mời bạn vào.'**
  String get edPageNoAccessText;

  /// No description provided for @edPageToNotesList.
  ///
  /// In vi, this message translates to:
  /// **'Về danh sách ghi chú'**
  String get edPageToNotesList;

  /// No description provided for @edPageOpenFailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa mở được ghi chú'**
  String get edPageOpenFailTitle;

  /// No description provided for @edPageOpenFailText.
  ///
  /// In vi, this message translates to:
  /// **'Có thể do mạng yếu. Bản đã lưu trên máy không bị mất. Thử lại khi có mạng.'**
  String get edPageOpenFailText;

  /// No description provided for @edPageRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get edPageRetry;

  /// No description provided for @edPageTitleHint.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề'**
  String get edPageTitleHint;

  /// No description provided for @edPageNewNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú mới'**
  String get edPageNewNote;

  /// No description provided for @edPageOfflineBanner.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — bạn vẫn sửa được, thay đổi gộp khi có mạng'**
  String get edPageOfflineBanner;

  /// No description provided for @edPageTapBlockFirst.
  ///
  /// In vi, this message translates to:
  /// **'Chạm vào một khối trước'**
  String get edPageTapBlockFirst;

  /// No description provided for @edPageBackToList.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại danh sách ghi chú'**
  String get edPageBackToList;

  /// No description provided for @edPageSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu'**
  String get edPageSaved;

  /// No description provided for @edPageSaving.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu…'**
  String get edPageSaving;

  /// No description provided for @edPageSavedLocal.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu trên máy'**
  String get edPageSavedLocal;

  /// No description provided for @edPageSaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu được · Thử lại'**
  String get edPageSaveFailed;

  /// No description provided for @edPageNewVersionPick.
  ///
  /// In vi, this message translates to:
  /// **'Có bản mới · Chọn'**
  String get edPageNewVersionPick;

  /// No description provided for @edPageSaveStatus.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái lưu: {label}'**
  String edPageSaveStatus(String label);

  /// No description provided for @edPageRetrySave.
  ///
  /// In vi, this message translates to:
  /// **'Thử lưu lại'**
  String get edPageRetrySave;

  /// No description provided for @edPagePickVersionToKeep.
  ///
  /// In vi, this message translates to:
  /// **'Chọn bản giữ lại'**
  String get edPagePickVersionToKeep;

  /// No description provided for @edPageTasksProgress.
  ///
  /// In vi, this message translates to:
  /// **'{done}/{total} việc'**
  String edPageTasksProgress(int done, int total);

  /// No description provided for @edPageHeadingHint.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề mục'**
  String get edPageHeadingHint;

  /// No description provided for @edPageSubheadingHint.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề phụ'**
  String get edPageSubheadingHint;

  /// No description provided for @edPageMonoHint.
  ///
  /// In vi, this message translates to:
  /// **'Mã hoặc chữ đơn cách'**
  String get edPageMonoHint;

  /// No description provided for @edPageBodyHint.
  ///
  /// In vi, this message translates to:
  /// **'Viết gì đó…'**
  String get edPageBodyHint;

  /// No description provided for @edPageUncheckTask.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ tích việc'**
  String get edPageUncheckTask;

  /// No description provided for @edPageCheckTask.
  ///
  /// In vi, this message translates to:
  /// **'Tích hoàn thành việc'**
  String get edPageCheckTask;

  /// No description provided for @edPageAssignTask.
  ///
  /// In vi, this message translates to:
  /// **'Giao việc'**
  String get edPageAssignTask;

  /// No description provided for @edPageParagraph.
  ///
  /// In vi, this message translates to:
  /// **'Đoạn văn'**
  String get edPageParagraph;

  /// No description provided for @edPageAddBlock.
  ///
  /// In vi, this message translates to:
  /// **'Thêm khối'**
  String get edPageAddBlock;

  /// No description provided for @edPageMoveUp.
  ///
  /// In vi, this message translates to:
  /// **'Đưa khối lên'**
  String get edPageMoveUp;

  /// No description provided for @edPageMoveDown.
  ///
  /// In vi, this message translates to:
  /// **'Đưa khối xuống'**
  String get edPageMoveDown;

  /// No description provided for @edMoreChip.
  ///
  /// In vi, this message translates to:
  /// **'Thêm'**
  String get edMoreChip;

  /// No description provided for @edMoreTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác khác'**
  String get edMoreTitle;

  /// No description provided for @edPageDeleteBlock.
  ///
  /// In vi, this message translates to:
  /// **'Xóa khối'**
  String get edPageDeleteBlock;

  /// No description provided for @edPageEditedElsewhere.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú đã được sửa ở nơi khác'**
  String get edPageEditedElsewhere;

  /// No description provided for @edPageNotSaved.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu được'**
  String get edPageNotSaved;

  /// No description provided for @edPageLeaveConflictText.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi của bạn chưa được lưu. Thoát bây giờ sẽ bỏ chúng.'**
  String get edPageLeaveConflictText;

  /// No description provided for @edPageLeaveFailText.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi gần nhất chưa lưu được. Thoát bây giờ sẽ mất phần chưa lưu.'**
  String get edPageLeaveFailText;

  /// No description provided for @edPageStay.
  ///
  /// In vi, this message translates to:
  /// **'Ở lại'**
  String get edPageStay;

  /// No description provided for @edPageLeaveDiscard.
  ///
  /// In vi, this message translates to:
  /// **'Thoát và bỏ'**
  String get edPageLeaveDiscard;

  /// No description provided for @edPageRemoteTitleAsk.
  ///
  /// In vi, this message translates to:
  /// **'Bản mới có tiêu đề “{remoteTitle}”. Bạn muốn giữ bản nào?'**
  String edPageRemoteTitleAsk(String remoteTitle);

  /// No description provided for @edPageKeepMine.
  ///
  /// In vi, this message translates to:
  /// **'Giữ bản của tôi'**
  String get edPageKeepMine;

  /// No description provided for @edPageUseNew.
  ///
  /// In vi, this message translates to:
  /// **'Dùng bản mới'**
  String get edPageUseNew;

  /// No description provided for @edPageLater.
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get edPageLater;

  /// No description provided for @navNotes.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get navNotes;

  /// No description provided for @navCalendar.
  ///
  /// In vi, this message translates to:
  /// **'Lịch'**
  String get navCalendar;

  /// No description provided for @navNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get navNotifications;

  /// No description provided for @navSettings.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get navSettings;

  /// No description provided for @wsfPermView.
  ///
  /// In vi, this message translates to:
  /// **'Xem ghi chú, lịch và việc'**
  String get wsfPermView;

  /// No description provided for @wsfPermComment.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận'**
  String get wsfPermComment;

  /// No description provided for @wsfPermEdit.
  ///
  /// In vi, this message translates to:
  /// **'Tạo, sửa, xóa ghi chú, sự kiện và việc'**
  String get wsfPermEdit;

  /// No description provided for @wsfPermInfo.
  ///
  /// In vi, this message translates to:
  /// **'Đổi tên và màu không gian'**
  String get wsfPermInfo;

  /// No description provided for @wsfPermManage.
  ///
  /// In vi, this message translates to:
  /// **'Mời và đổi vai trò thành viên'**
  String get wsfPermManage;

  /// No description provided for @wsfPermTransfer.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển quyền chủ sở hữu'**
  String get wsfPermTransfer;

  /// No description provided for @wsfPermDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa không gian làm việc'**
  String get wsfPermDelete;

  /// No description provided for @wsfPermManageNote.
  ///
  /// In vi, this message translates to:
  /// **'Quản trị viên chỉ đổi được vai trò Người chỉnh sửa, Người bình luận, Người xem; không đụng tới Chủ sở hữu hay Quản trị viên khác.'**
  String get wsfPermManageNote;

  /// No description provided for @errTaskBlockMissing.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy khối việc trong ghi chú.'**
  String get errTaskBlockMissing;

  /// No description provided for @errTaskBlockOnly.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ giao việc cho khối việc cần làm.'**
  String get errTaskBlockOnly;

  /// No description provided for @errTaskNeedsText.
  ///
  /// In vi, this message translates to:
  /// **'Hãy nhập nội dung việc trước khi giao.'**
  String get errTaskNeedsText;

  /// No description provided for @errAssigneeGone.
  ///
  /// In vi, this message translates to:
  /// **'Người được giao không còn trong không gian làm việc.'**
  String get errAssigneeGone;

  /// No description provided for @errOnePeriodType.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ chọn một kiểu hạn.'**
  String get errOnePeriodType;

  /// No description provided for @errDueNeedsTz.
  ///
  /// In vi, this message translates to:
  /// **'Hạn có giờ cần múi giờ.'**
  String get errDueNeedsTz;

  /// No description provided for @errPickDue.
  ///
  /// In vi, this message translates to:
  /// **'Hãy chọn hạn cho việc.'**
  String get errPickDue;

  /// No description provided for @errNoPermMeetingNote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền tạo ghi chú cho cuộc họp'**
  String get errNoPermMeetingNote;

  /// No description provided for @errItemDeletedElsewhere.
  ///
  /// In vi, this message translates to:
  /// **'Mục này đã bị xóa ở máy khác. Chưa lưu gì.'**
  String get errItemDeletedElsewhere;

  /// No description provided for @errEventNotFoundDeleted.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy sự kiện (có thể đã bị xóa).'**
  String get errEventNotFoundDeleted;

  /// No description provided for @errOccurrenceHasNote.
  ///
  /// In vi, this message translates to:
  /// **'Lần họp này đã có ghi chú.'**
  String get errOccurrenceHasNote;

  /// No description provided for @errNoteSaveRetryOnline.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được ghi chú. Thử lại khi có mạng.'**
  String get errNoteSaveRetryOnline;

  /// No description provided for @errNoteLinkFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không gắn được ghi chú vào cuộc họp.'**
  String get errNoteLinkFailed;

  /// No description provided for @errNoPermAttachNote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền gắn ghi chú'**
  String get errNoPermAttachNote;

  /// No description provided for @errNoPermDetachNote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền gỡ ghi chú'**
  String get errNoPermDetachNote;

  /// No description provided for @errEventNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy sự kiện.'**
  String get errEventNotFound;

  /// No description provided for @errEventHasNote.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện này đã có ghi chú.'**
  String get errEventHasNote;

  /// No description provided for @errNoPermCreateEvent.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền tạo sự kiện'**
  String get errNoPermCreateEvent;

  /// No description provided for @errNoPermEditEvent.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền sửa sự kiện'**
  String get errNoPermEditEvent;

  /// No description provided for @errNoPermDeleteEvent.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền xóa sự kiện'**
  String get errNoPermDeleteEvent;

  /// No description provided for @errNoPermRestoreEvent.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền khôi phục sự kiện'**
  String get errNoPermRestoreEvent;

  /// No description provided for @errEndAfterStart.
  ///
  /// In vi, this message translates to:
  /// **'Giờ kết thúc phải sau giờ bắt đầu.'**
  String get errEndAfterStart;

  /// No description provided for @errCalendarNotLoaded.
  ///
  /// In vi, this message translates to:
  /// **'Lịch chưa tải xong, thử lại sau giây lát.'**
  String get errCalendarNotLoaded;

  /// No description provided for @errEventSaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được sự kiện. Kiểm tra mạng rồi thử lại.'**
  String get errEventSaveFailed;

  /// No description provided for @errEventDeleteFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không xóa được sự kiện. Kiểm tra mạng rồi thử lại.'**
  String get errEventDeleteFailed;

  /// No description provided for @errEventRestoreFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không khôi phục được sự kiện. Kiểm tra mạng rồi thử lại.'**
  String get errEventRestoreFailed;

  /// No description provided for @errNoPermMeetingNotes.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền ghi chú cho cuộc họp'**
  String get errNoPermMeetingNotes;

  /// No description provided for @errWriteOneLine.
  ///
  /// In vi, this message translates to:
  /// **'Hãy ghi ít nhất một dòng'**
  String get errWriteOneLine;

  /// No description provided for @errNoPermEditNote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền sửa ghi chú này'**
  String get errNoPermEditNote;

  /// No description provided for @errNoPermEditTemplate.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền sửa mẫu'**
  String get errNoPermEditTemplate;

  /// No description provided for @errOnlyTeamTemplates.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ sửa được mẫu của team'**
  String get errOnlyTeamTemplates;

  /// No description provided for @errActionFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thực hiện được. Kiểm tra mạng rồi thử lại.'**
  String get errActionFailed;

  /// No description provided for @errCannotShareNote.
  ///
  /// In vi, this message translates to:
  /// **'Không chia sẻ được ghi chú này'**
  String get errCannotShareNote;

  /// No description provided for @errPublicLinkOnPerm.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ Chủ sở hữu hoặc Quản trị viên mới bật được liên kết công khai'**
  String get errPublicLinkOnPerm;

  /// No description provided for @errPublicLinkOnNet.
  ///
  /// In vi, this message translates to:
  /// **'Cần mạng để bật liên kết công khai'**
  String get errPublicLinkOnNet;

  /// No description provided for @errPublicLinkOffPerm.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ Chủ sở hữu hoặc Quản trị viên mới tắt được liên kết công khai'**
  String get errPublicLinkOffPerm;

  /// No description provided for @errLinkCreateNet.
  ///
  /// In vi, this message translates to:
  /// **'Cần mạng để tạo liên kết'**
  String get errLinkCreateNet;

  /// No description provided for @errPublicLinkOffNet.
  ///
  /// In vi, this message translates to:
  /// **'Cần mạng để tắt liên kết công khai'**
  String get errPublicLinkOffNet;

  /// No description provided for @errNoPermEditFolder.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền sửa thư mục'**
  String get errNoPermEditFolder;

  /// No description provided for @errNoPermEditTag.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền sửa thẻ'**
  String get errNoPermEditTag;

  /// No description provided for @errTagMergeFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không gộp được thẻ này'**
  String get errTagMergeFailed;

  /// No description provided for @errNoPermEditTask.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền sửa việc'**
  String get errNoPermEditTask;

  /// No description provided for @errTasksNotLoaded.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách việc chưa tải xong, thử lại sau giây lát.'**
  String get errTasksNotLoaded;

  /// No description provided for @errTaskSaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được việc. Kiểm tra mạng rồi thử lại.'**
  String get errTaskSaveFailed;

  /// No description provided for @errNoPermAssignTask.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền giao việc'**
  String get errNoPermAssignTask;

  /// No description provided for @errTaskNotFoundDeleted.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy việc (có thể đã bị xóa).'**
  String get errTaskNotFoundDeleted;

  /// No description provided for @errNoPermWriteMeeting.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền ghi vào ghi chú họp'**
  String get errNoPermWriteMeeting;

  /// No description provided for @errNoteEditedElsewhereRetry.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú vừa được sửa ở nơi khác. Hãy thử lại.'**
  String get errNoteEditedElsewhereRetry;

  /// No description provided for @errSaveRetryOnline.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được. Thử lại khi có mạng.'**
  String get errSaveRetryOnline;

  /// No description provided for @errDeleteForeverNet.
  ///
  /// In vi, this message translates to:
  /// **'Cần có mạng để xóa vĩnh viễn'**
  String get errDeleteForeverNet;

  /// No description provided for @errUndoFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không hoàn tác được. Kiểm tra mạng rồi thử lại.'**
  String get errUndoFailed;

  /// No description provided for @errMemberGone.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên này không còn trong không gian làm việc'**
  String get errMemberGone;

  /// No description provided for @errCannotChangeOwnRole.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không thể đổi vai trò của chính mình'**
  String get errCannotChangeOwnRole;

  /// No description provided for @errNoPermSetRole.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền đặt vai trò này'**
  String get errNoPermSetRole;

  /// No description provided for @errRoleChangeFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không đổi được vai trò. Kiểm tra mạng rồi thử lại.'**
  String get errRoleChangeFailed;

  /// No description provided for @errNoPermRemoveMember.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền xóa thành viên này'**
  String get errNoPermRemoveMember;

  /// No description provided for @errMemberRemoveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không xóa được thành viên. Kiểm tra mạng rồi thử lại.'**
  String get errMemberRemoveFailed;

  /// No description provided for @errAttachViewOnly.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem nên không thêm hay gỡ tệp được'**
  String get errAttachViewOnly;

  /// No description provided for @errTaskEditedElsewhere.
  ///
  /// In vi, this message translates to:
  /// **'Việc đã được sửa ở nơi khác'**
  String get errTaskEditedElsewhere;

  /// No description provided for @errNoteEditedElsewhere.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú đã được sửa ở nơi khác'**
  String get errNoteEditedElsewhere;

  /// No description provided for @errEventEditedElsewhere.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện đã được sửa ở nơi khác'**
  String get errEventEditedElsewhere;

  /// No description provided for @errEventNotFoundElsewhere.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy sự kiện (có thể đã bị xóa ở nơi khác).'**
  String get errEventNotFoundElsewhere;

  /// No description provided for @errNoteNotFoundDeleted.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy ghi chú (có thể đã bị xóa).'**
  String get errNoteNotFoundDeleted;

  /// No description provided for @errNoteNotFoundElsewhere.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy ghi chú (có thể đã bị xóa ở nơi khác).'**
  String get errNoteNotFoundElsewhere;

  /// No description provided for @errTaskNotFoundElsewhere.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy việc (có thể đã bị xóa ở nơi khác).'**
  String get errTaskNotFoundElsewhere;

  /// No description provided for @errAgendaNeedsItem.
  ///
  /// In vi, this message translates to:
  /// **'Chương trình họp cần ít nhất một mục'**
  String get errAgendaNeedsItem;

  /// No description provided for @errConflictNoLonger.
  ///
  /// In vi, this message translates to:
  /// **'Xung đột này không còn cần xử lý.'**
  String get errConflictNoLonger;

  /// No description provided for @errServerUnreachable.
  ///
  /// In vi, this message translates to:
  /// **'Không kết nối được máy chủ'**
  String get errServerUnreachable;

  /// No description provided for @errFeatureUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Tính năng này chưa khả dụng ở bản này.'**
  String get errFeatureUnavailable;

  /// No description provided for @errNotRejectedAnymore.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi này không còn bị từ chối.'**
  String get errNotRejectedAnymore;

  /// No description provided for @errCalendarLoadFail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được lịch. Thử lại khi có mạng.'**
  String get errCalendarLoadFail;

  /// No description provided for @errNoPermViewCalendar.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa có quyền xem lịch của không gian này'**
  String get errNoPermViewCalendar;

  /// No description provided for @errTemplatesLoadFail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được mẫu. Thử lại khi có mạng.'**
  String get errTemplatesLoadFail;

  /// No description provided for @errTagsLoadFail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được thẻ. Thử lại khi có mạng.'**
  String get errTagsLoadFail;

  /// No description provided for @errMembersLoadFail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được danh sách thành viên. Thử lại khi có mạng.'**
  String get errMembersLoadFail;

  /// No description provided for @errTrashLoadFail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được thùng rác. Thử lại khi có mạng.'**
  String get errTrashLoadFail;

  /// No description provided for @errFoldersLoadFail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được thư mục. Thử lại khi có mạng.'**
  String get errFoldersLoadFail;

  /// No description provided for @errInviteLoadFail.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được lời mời. Kiểm tra mạng rồi thử lại.'**
  String get errInviteLoadFail;

  /// No description provided for @errWorkspaceCreateFail.
  ///
  /// In vi, this message translates to:
  /// **'Không tạo được không gian. Kiểm tra mạng rồi thử lại.'**
  String get errWorkspaceCreateFail;

  /// No description provided for @errLocalDataOk.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu đã lưu trên máy vẫn dùng được. Thử lại khi có mạng.'**
  String get errLocalDataOk;

  /// No description provided for @errWeakNetLocalSafe.
  ///
  /// In vi, this message translates to:
  /// **'Có thể do mạng yếu. Bản đã lưu trên máy không bị mất. Thử lại khi có mạng.'**
  String get errWeakNetLocalSafe;

  /// No description provided for @errNoPermViewNote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền xem ghi chú này'**
  String get errNoPermViewNote;

  /// No description provided for @errSaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được'**
  String get errSaveFailed;

  /// No description provided for @errShareStateLoadFail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được trạng thái chia sẻ. Thử lại khi có mạng.'**
  String get errShareStateLoadFail;

  /// No description provided for @errRoleChangedElsewhere.
  ///
  /// In vi, this message translates to:
  /// **'Vai trò của {name} vừa được đổi thành {role}'**
  String errRoleChangedElsewhere(String name, String role);

  /// No description provided for @repCustom.
  ///
  /// In vi, this message translates to:
  /// **'Lặp theo luật tùy chỉnh'**
  String get repCustom;

  /// No description provided for @repNone.
  ///
  /// In vi, this message translates to:
  /// **'Không lặp'**
  String get repNone;

  /// No description provided for @repEveryNDays.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi {n} ngày'**
  String repEveryNDays(int n);

  /// No description provided for @repEveryDay.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi ngày'**
  String get repEveryDay;

  /// No description provided for @repWeekdays.
  ///
  /// In vi, this message translates to:
  /// **'Các ngày trong tuần'**
  String get repWeekdays;

  /// No description provided for @repEveryNWeeks.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi {n} tuần vào {names}'**
  String repEveryNWeeks(int n, String names);

  /// No description provided for @repEveryWeek.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi {names}'**
  String repEveryWeek(String names);

  /// No description provided for @repEveryNMonths.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi {n} tháng vào ngày {day}'**
  String repEveryNMonths(int n, int day);

  /// No description provided for @repEveryMonth.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi tháng vào ngày {day}'**
  String repEveryMonth(int day);

  /// No description provided for @repUntil.
  ///
  /// In vi, this message translates to:
  /// **', đến {date}'**
  String repUntil(String date);

  /// No description provided for @repCount.
  ///
  /// In vi, this message translates to:
  /// **', {n} lần'**
  String repCount(int n);

  /// No description provided for @repListSep.
  ///
  /// In vi, this message translates to:
  /// **', '**
  String get repListSep;

  /// No description provided for @wsfDangerHoldHint.
  ///
  /// In vi, this message translates to:
  /// **'Giữ để xác nhận'**
  String get wsfDangerHoldHint;

  /// No description provided for @settingsMoreLabelNotesFolder.
  ///
  /// In vi, this message translates to:
  /// **'Thư mục mặc định cho ghi chú mới'**
  String get settingsMoreLabelNotesFolder;

  /// No description provided for @settingsMoreLabelNotesFontScale.
  ///
  /// In vi, this message translates to:
  /// **'Cỡ chữ trình soạn thảo'**
  String get settingsMoreLabelNotesFontScale;

  /// No description provided for @settingsMoreLabelNotesLineHeight.
  ///
  /// In vi, this message translates to:
  /// **'Giãn dòng'**
  String get settingsMoreLabelNotesLineHeight;

  /// No description provided for @settingsMoreLabelNotesAutoChecklist.
  ///
  /// In vi, this message translates to:
  /// **'Gõ [] thành checklist'**
  String get settingsMoreLabelNotesAutoChecklist;

  /// No description provided for @settingsMoreLabelNotesSpell.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra chính tả'**
  String get settingsMoreLabelNotesSpell;

  /// No description provided for @settingsMoreLabelNotesOpenLast.
  ///
  /// In vi, this message translates to:
  /// **'Mở lại ghi chú đang sửa dở'**
  String get settingsMoreLabelNotesOpenLast;

  /// No description provided for @settingsMoreLabelGestSwipeL.
  ///
  /// In vi, this message translates to:
  /// **'Vuốt trái trên ghi chú'**
  String get settingsMoreLabelGestSwipeL;

  /// No description provided for @settingsMoreLabelGestSwipeR.
  ///
  /// In vi, this message translates to:
  /// **'Vuốt phải trên ghi chú'**
  String get settingsMoreLabelGestSwipeR;

  /// No description provided for @settingsMoreLabelGestLong.
  ///
  /// In vi, this message translates to:
  /// **'Nhấn giữ một ghi chú'**
  String get settingsMoreLabelGestLong;

  /// No description provided for @settingsMoreLabelGestFab.
  ///
  /// In vi, this message translates to:
  /// **'Nút + chạm một lần'**
  String get settingsMoreLabelGestFab;

  /// No description provided for @settingsMoreLabelFbHaptics.
  ///
  /// In vi, this message translates to:
  /// **'Rung phản hồi'**
  String get settingsMoreLabelFbHaptics;

  /// No description provided for @settingsMoreLabelFbSounds.
  ///
  /// In vi, this message translates to:
  /// **'Âm thanh thao tác'**
  String get settingsMoreLabelFbSounds;

  /// No description provided for @settingsMoreLabelLookAccent.
  ///
  /// In vi, this message translates to:
  /// **'Màu nhấn'**
  String get settingsMoreLabelLookAccent;

  /// No description provided for @settingsMoreLabelLookDensity.
  ///
  /// In vi, this message translates to:
  /// **'Mật độ'**
  String get settingsMoreLabelLookDensity;

  /// No description provided for @settingsMoreLabelLookRadius.
  ///
  /// In vi, this message translates to:
  /// **'Độ bo góc'**
  String get settingsMoreLabelLookRadius;

  /// No description provided for @settingsMoreLabelLookTouch.
  ///
  /// In vi, this message translates to:
  /// **'Vùng chạm tối thiểu'**
  String get settingsMoreLabelLookTouch;

  /// No description provided for @settingsMoreLabelLookHand.
  ///
  /// In vi, this message translates to:
  /// **'Tay thuận'**
  String get settingsMoreLabelLookHand;

  /// No description provided for @settingsMoreLabelLookReach.
  ///
  /// In vi, this message translates to:
  /// **'Tầm với của ngón cái'**
  String get settingsMoreLabelLookReach;

  /// No description provided for @settingsMoreLabelLookOnehand.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ một tay'**
  String get settingsMoreLabelLookOnehand;

  /// No description provided for @settingsMoreLabelSetupDone.
  ///
  /// In vi, this message translates to:
  /// **'Tùy chỉnh lần đầu'**
  String get settingsMoreLabelSetupDone;

  /// No description provided for @settingsMoreLabelSetupOffered.
  ///
  /// In vi, this message translates to:
  /// **'Đã gợi ý tùy chỉnh lần đầu'**
  String get settingsMoreLabelSetupOffered;

  /// No description provided for @settingsMoreLabelWeekDragHint.
  ///
  /// In vi, this message translates to:
  /// **'Đã xem gợi ý kéo để tạo (lịch tuần)'**
  String get settingsMoreLabelWeekDragHint;

  /// No description provided for @settingsMoreLabelNotesFabHint.
  ///
  /// In vi, this message translates to:
  /// **'Đã xem gợi ý giữ nút + chọn mẫu'**
  String get settingsMoreLabelNotesFabHint;

  /// No description provided for @smartDefaultTodo.
  ///
  /// In vi, this message translates to:
  /// **'Việc cần làm'**
  String get smartDefaultTodo;

  /// No description provided for @smartDefaultWeek.
  ///
  /// In vi, this message translates to:
  /// **'Mới sửa tuần này'**
  String get smartDefaultWeek;

  /// No description provided for @noteTimeWd1.
  ///
  /// In vi, this message translates to:
  /// **'T2'**
  String get noteTimeWd1;

  /// No description provided for @noteTimeWd2.
  ///
  /// In vi, this message translates to:
  /// **'T3'**
  String get noteTimeWd2;

  /// No description provided for @noteTimeWd3.
  ///
  /// In vi, this message translates to:
  /// **'T4'**
  String get noteTimeWd3;

  /// No description provided for @noteTimeWd4.
  ///
  /// In vi, this message translates to:
  /// **'T5'**
  String get noteTimeWd4;

  /// No description provided for @noteTimeWd5.
  ///
  /// In vi, this message translates to:
  /// **'T6'**
  String get noteTimeWd5;

  /// No description provided for @noteTimeWd6.
  ///
  /// In vi, this message translates to:
  /// **'T7'**
  String get noteTimeWd6;

  /// No description provided for @noteTimeWd7.
  ///
  /// In vi, this message translates to:
  /// **'CN'**
  String get noteTimeWd7;

  /// No description provided for @settingsLogDays.
  ///
  /// In vi, this message translates to:
  /// **'{n} ngày'**
  String settingsLogDays(int n);

  /// No description provided for @tplMeetName.
  ///
  /// In vi, this message translates to:
  /// **'Họp'**
  String get tplMeetName;

  /// No description provided for @tplMeetDesc.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian, người dự, chương trình, quyết định và công việc.'**
  String get tplMeetDesc;

  /// No description provided for @tplMeetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Họp: [Chủ đề]'**
  String get tplMeetTitle;

  /// No description provided for @tplMeetTime.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian'**
  String get tplMeetTime;

  /// No description provided for @tplMeetTimeBody.
  ///
  /// In vi, this message translates to:
  /// **'[Ngày] · [Giờ] · [Phòng]'**
  String get tplMeetTimeBody;

  /// No description provided for @tplMeetAttendees.
  ///
  /// In vi, this message translates to:
  /// **'Người tham dự'**
  String get tplMeetAttendees;

  /// No description provided for @tplMeetAttendeesBody.
  ///
  /// In vi, this message translates to:
  /// **'[@người tham dự]'**
  String get tplMeetAttendeesBody;

  /// No description provided for @tplMeetAgenda.
  ///
  /// In vi, this message translates to:
  /// **'Chương trình'**
  String get tplMeetAgenda;

  /// No description provided for @tplMeetAgenda1.
  ///
  /// In vi, this message translates to:
  /// **'1. Cập nhật tiến độ'**
  String get tplMeetAgenda1;

  /// No description provided for @tplMeetAgenda2.
  ///
  /// In vi, this message translates to:
  /// **'2. Vấn đề cần quyết'**
  String get tplMeetAgenda2;

  /// No description provided for @tplMeetDecisions.
  ///
  /// In vi, this message translates to:
  /// **'Quyết định'**
  String get tplMeetDecisions;

  /// No description provided for @tplDash.
  ///
  /// In vi, this message translates to:
  /// **'—'**
  String get tplDash;

  /// No description provided for @tplMeetTasks.
  ///
  /// In vi, this message translates to:
  /// **'Công việc'**
  String get tplMeetTasks;

  /// No description provided for @tplMeetTaskBody.
  ///
  /// In vi, this message translates to:
  /// **'[Việc] — @người — hạn'**
  String get tplMeetTaskBody;

  /// No description provided for @tplRetroName.
  ///
  /// In vi, this message translates to:
  /// **'Retro'**
  String get tplRetroName;

  /// No description provided for @tplRetroDesc.
  ///
  /// In vi, this message translates to:
  /// **'Nhìn lại sprint: điều tốt, điều cần cải thiện, hành động.'**
  String get tplRetroDesc;

  /// No description provided for @tplRetroTitle.
  ///
  /// In vi, this message translates to:
  /// **'Retro sprint [số]'**
  String get tplRetroTitle;

  /// No description provided for @tplRetroGood.
  ///
  /// In vi, this message translates to:
  /// **'Tốt'**
  String get tplRetroGood;

  /// No description provided for @tplBullet.
  ///
  /// In vi, this message translates to:
  /// **'• '**
  String get tplBullet;

  /// No description provided for @tplRetroImprove.
  ///
  /// In vi, this message translates to:
  /// **'Cần cải thiện'**
  String get tplRetroImprove;

  /// No description provided for @tplRetroTry.
  ///
  /// In vi, this message translates to:
  /// **'Thử nghiệm'**
  String get tplRetroTry;

  /// No description provided for @tplRetroActions.
  ///
  /// In vi, this message translates to:
  /// **'Hành động'**
  String get tplRetroActions;

  /// No description provided for @tplRetroActionBody.
  ///
  /// In vi, this message translates to:
  /// **'[Hành động] — @người'**
  String get tplRetroActionBody;

  /// No description provided for @tplTodoName.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách công việc'**
  String get tplTodoName;

  /// No description provided for @tplTodoDesc.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách ô tích gọn cho một ngày hoặc một tuần.'**
  String get tplTodoDesc;

  /// No description provided for @tplTodoTitle.
  ///
  /// In vi, this message translates to:
  /// **'Công việc tuần này'**
  String get tplTodoTitle;

  /// No description provided for @tplTodoPriority.
  ///
  /// In vi, this message translates to:
  /// **'Ưu tiên'**
  String get tplTodoPriority;

  /// No description provided for @tplTodoFirst.
  ///
  /// In vi, this message translates to:
  /// **'[Việc quan trọng nhất]'**
  String get tplTodoFirst;

  /// No description provided for @tplTodoSecond.
  ///
  /// In vi, this message translates to:
  /// **'[Việc thứ hai]'**
  String get tplTodoSecond;

  /// No description provided for @tplTodoOther.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get tplTodoOther;

  /// No description provided for @tplMinName.
  ///
  /// In vi, this message translates to:
  /// **'Biên bản họp'**
  String get tplMinName;

  /// No description provided for @tplMinDesc.
  ///
  /// In vi, this message translates to:
  /// **'Biên bản chuẩn song ngữ Việt–Nhật: 議事録.'**
  String get tplMinDesc;

  /// No description provided for @tplMinTitle.
  ///
  /// In vi, this message translates to:
  /// **'議事録 / Biên bản'**
  String get tplMinTitle;

  /// No description provided for @tplMinWhen.
  ///
  /// In vi, this message translates to:
  /// **'日時 · Thời gian'**
  String get tplMinWhen;

  /// No description provided for @tplMinDateBody.
  ///
  /// In vi, this message translates to:
  /// **'[2026/__/__] [__:__]'**
  String get tplMinDateBody;

  /// No description provided for @tplMinWho.
  ///
  /// In vi, this message translates to:
  /// **'出席者 · Người dự'**
  String get tplMinWho;

  /// No description provided for @tplMinWhoBody.
  ///
  /// In vi, this message translates to:
  /// **'[Tên những người có mặt]'**
  String get tplMinWhoBody;

  /// No description provided for @tplMinTopics.
  ///
  /// In vi, this message translates to:
  /// **'議題 · Nội dung'**
  String get tplMinTopics;

  /// No description provided for @tplMinNum.
  ///
  /// In vi, this message translates to:
  /// **'1. '**
  String get tplMinNum;

  /// No description provided for @tplMinDecisions.
  ///
  /// In vi, this message translates to:
  /// **'決定事項 · Quyết định'**
  String get tplMinDecisions;

  /// No description provided for @tplMinNext.
  ///
  /// In vi, this message translates to:
  /// **'次回 · Lần họp sau'**
  String get tplMinNext;

  /// No description provided for @tplMinNextBody.
  ///
  /// In vi, this message translates to:
  /// **'[日付]'**
  String get tplMinNextBody;

  /// No description provided for @lockRelockImmediately.
  ///
  /// In vi, this message translates to:
  /// **'Ngay'**
  String get lockRelockImmediately;

  /// No description provided for @lockRelockOneMinute.
  ///
  /// In vi, this message translates to:
  /// **'1 phút'**
  String get lockRelockOneMinute;

  /// No description provided for @lockRelockFiveMinutes.
  ///
  /// In vi, this message translates to:
  /// **'5 phút'**
  String get lockRelockFiveMinutes;

  /// No description provided for @errRuleOnlyOwnerTransfer.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ Chủ sở hữu mới chuyển được quyền sở hữu.'**
  String get errRuleOnlyOwnerTransfer;

  /// No description provided for @errRuleAlreadyOwner.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang là Chủ sở hữu rồi. Hãy chọn một thành viên khác.'**
  String get errRuleAlreadyOwner;

  /// No description provided for @errRuleRecipientNotMember.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận phải đang là thành viên của không gian này.'**
  String get errRuleRecipientNotMember;

  /// No description provided for @errRuleYouNotMember.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không còn là thành viên của không gian này.'**
  String get errRuleYouNotMember;

  /// No description provided for @errRuleOnlyMemberDelete.
  ///
  /// In vi, this message translates to:
  /// **'Bạn là thành viên duy nhất. Muốn bỏ không gian này, hãy xóa nó.'**
  String get errRuleOnlyMemberDelete;

  /// No description provided for @errRuleOwnerMustTransfer.
  ///
  /// In vi, this message translates to:
  /// **'Hãy chuyển quyền Chủ sở hữu cho người khác trước khi rời.'**
  String get errRuleOwnerMustTransfer;

  /// No description provided for @errRulePersonGone.
  ///
  /// In vi, this message translates to:
  /// **'Người này không còn trong không gian.'**
  String get errRulePersonGone;

  /// No description provided for @errRuleUseLeaveInstead.
  ///
  /// In vi, this message translates to:
  /// **'Muốn tự rời, hãy dùng \"Rời không gian\".'**
  String get errRuleUseLeaveInstead;

  /// No description provided for @errRuleNoPermRemove.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền xóa thành viên.'**
  String get errRuleNoPermRemove;

  /// No description provided for @errRuleNoPermRemoveThis.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền xóa thành viên này.'**
  String get errRuleNoPermRemoveThis;

  /// No description provided for @errRuleOnlyOwnerDelete.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ Chủ sở hữu mới xóa được không gian làm việc.'**
  String get errRuleOnlyOwnerDelete;

  /// No description provided for @errRuleNameMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Tên bạn gõ chưa khớp với tên không gian.'**
  String get errRuleNameMismatch;

  /// No description provided for @errEventTitleEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tên sự kiện trước khi lưu.'**
  String get errEventTitleEmpty;

  /// No description provided for @errTaskTitleEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tên việc trước khi thêm.'**
  String get errTaskTitleEmpty;

  /// No description provided for @errTagNameEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Hãy nhập tên thẻ'**
  String get errTagNameEmpty;

  /// No description provided for @errFolderNameEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Hãy nhập tên thư mục'**
  String get errFolderNameEmpty;

  /// No description provided for @errTemplateNameEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Hãy nhập tên mẫu'**
  String get errTemplateNameEmpty;

  /// No description provided for @errTagTaken.
  ///
  /// In vi, this message translates to:
  /// **'Đã có thẻ này'**
  String get errTagTaken;

  /// No description provided for @errFolderNameTaken.
  ///
  /// In vi, this message translates to:
  /// **'Đã có thư mục tên này'**
  String get errFolderNameTaken;

  /// No description provided for @errTemplateNameTaken.
  ///
  /// In vi, this message translates to:
  /// **'Đã có mẫu tên này'**
  String get errTemplateNameTaken;

  /// No description provided for @wsUndoLeftDays.
  ///
  /// In vi, this message translates to:
  /// **'còn {n} ngày'**
  String wsUndoLeftDays(int n);

  /// No description provided for @wsUndoLeftHours.
  ///
  /// In vi, this message translates to:
  /// **'còn {n} giờ'**
  String wsUndoLeftHours(int n);

  /// No description provided for @wsUndoLeftMinutes.
  ///
  /// In vi, this message translates to:
  /// **'còn {n} phút'**
  String wsUndoLeftMinutes(int n);

  /// No description provided for @wsUndoLeftSoon.
  ///
  /// In vi, this message translates to:
  /// **'sắp hết hạn'**
  String get wsUndoLeftSoon;

  /// No description provided for @authReasonUnlockApp.
  ///
  /// In vi, this message translates to:
  /// **'Mở khóa {app}'**
  String authReasonUnlockApp(String app);

  /// No description provided for @authReasonEnableLock.
  ///
  /// In vi, this message translates to:
  /// **'Bật khóa ứng dụng'**
  String get authReasonEnableLock;

  /// No description provided for @authReasonDisableLock.
  ///
  /// In vi, this message translates to:
  /// **'Tắt khóa ứng dụng'**
  String get authReasonDisableLock;

  /// No description provided for @authReasonOpenNote.
  ///
  /// In vi, this message translates to:
  /// **'Mở ghi chú đã khóa'**
  String get authReasonOpenNote;

  /// No description provided for @errEventLocationTooLong.
  ///
  /// In vi, this message translates to:
  /// **'Địa điểm tối đa {max} ký tự.'**
  String errEventLocationTooLong(int max);

  /// No description provided for @errNoteLinkSaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được liên kết ghi chú'**
  String get errNoteLinkSaveFailed;

  /// No description provided for @routeNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy: {uri}'**
  String routeNotFound(String uri);

  /// No description provided for @syncRejFallbackTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi'**
  String get syncRejFallbackTitle;

  /// No description provided for @presenceLabelOne.
  ///
  /// In vi, this message translates to:
  /// **'Đang xem: {names}'**
  String presenceLabelOne(String names);

  /// No description provided for @presenceLabelMore.
  ///
  /// In vi, this message translates to:
  /// **'Đang xem: {names} và {extra} người khác'**
  String presenceLabelMore(String names, int extra);

  /// No description provided for @calQuickRepeatDaily.
  ///
  /// In vi, this message translates to:
  /// **'Lặp lại hằng ngày'**
  String get calQuickRepeatDaily;

  /// No description provided for @calQuickRepeatWeekly.
  ///
  /// In vi, this message translates to:
  /// **'Lặp lại hằng tuần'**
  String get calQuickRepeatWeekly;

  /// No description provided for @calQuickRepeatMonthly.
  ///
  /// In vi, this message translates to:
  /// **'Lặp lại hằng tháng'**
  String get calQuickRepeatMonthly;

  /// No description provided for @calQuickRepeatYearly.
  ///
  /// In vi, this message translates to:
  /// **'Lặp lại hằng năm'**
  String get calQuickRepeatYearly;

  /// No description provided for @storedCopyWord.
  ///
  /// In vi, this message translates to:
  /// **'bản sao'**
  String get storedCopyWord;

  /// No description provided for @storedTeamTemplateDesc.
  ///
  /// In vi, this message translates to:
  /// **'Mẫu của team.'**
  String get storedTeamTemplateDesc;

  /// No description provided for @storedSmartFolderFallback.
  ///
  /// In vi, this message translates to:
  /// **'Thư mục thông minh'**
  String get storedSmartFolderFallback;

  /// No description provided for @crashBlockTitle.
  ///
  /// In vi, this message translates to:
  /// **'Có lỗi xảy ra'**
  String get crashBlockTitle;

  /// No description provided for @crashBlockText.
  ///
  /// In vi, this message translates to:
  /// **'Màn này gặp sự cố nên không hiển thị được. Hãy thử lại, hoặc quay về Ghi chú.'**
  String get crashBlockText;

  /// No description provided for @crashBlockRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get crashBlockRetry;

  /// No description provided for @crashBlockHome.
  ///
  /// In vi, this message translates to:
  /// **'Về Ghi chú'**
  String get crashBlockHome;

  /// No description provided for @exportEstimateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Dung lượng ước tính'**
  String get exportEstimateLabel;

  /// No description provided for @exportEstimateNone.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chọn gì'**
  String get exportEstimateNone;

  /// No description provided for @unreadBadgeLabel.
  ///
  /// In vi, this message translates to:
  /// **'{count} chưa đọc'**
  String unreadBadgeLabel(int count);

  /// No description provided for @unreadElsewhereLabel.
  ///
  /// In vi, this message translates to:
  /// **'{count} chưa đọc ở không gian khác'**
  String unreadElsewhereLabel(int count);

  /// No description provided for @errExportWriteFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tạo được tệp để chia sẻ. Hãy kiểm tra dung lượng trống rồi thử lại.'**
  String get errExportWriteFailed;

  /// No description provided for @wsDefaultName.
  ///
  /// In vi, this message translates to:
  /// **'Không gian của tôi'**
  String get wsDefaultName;

  /// No description provided for @authChooseLocalUser.
  ///
  /// In vi, this message translates to:
  /// **'Người dùng trên máy này'**
  String get authChooseLocalUser;

  /// No description provided for @authProfileEmailLocal.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu nằm trên máy này, chưa gắn với tài khoản nào.'**
  String get authProfileEmailLocal;

  /// No description provided for @settingsCalOpenWith.
  ///
  /// In vi, this message translates to:
  /// **'Khi mở lịch'**
  String get settingsCalOpenWith;

  /// No description provided for @settingsCalView.
  ///
  /// In vi, this message translates to:
  /// **'Kiểu xem mặc định'**
  String get settingsCalView;

  /// No description provided for @settingsCalViewHint.
  ///
  /// In vi, this message translates to:
  /// **'Lịch mở ở kiểu này lần đầu mỗi lần vào app; vẫn đổi nhanh được trong lịch.'**
  String get settingsCalViewHint;

  /// No description provided for @settingsCalViewMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng'**
  String get settingsCalViewMonth;

  /// No description provided for @settingsCalViewWeek.
  ///
  /// In vi, this message translates to:
  /// **'Tuần'**
  String get settingsCalViewWeek;

  /// No description provided for @settingsCalViewDay.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get settingsCalViewDay;

  /// No description provided for @settingsCalViewList.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách'**
  String get settingsCalViewList;

  /// No description provided for @authLoginEmailLabel.
  ///
  /// In vi, this message translates to:
  /// **'Email'**
  String get authLoginEmailLabel;

  /// No description provided for @authLoginPasswordLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu'**
  String get authLoginPasswordLabel;

  /// No description provided for @authLoginSubmitIn.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get authLoginSubmitIn;

  /// No description provided for @authLoginSubmitUp.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản'**
  String get authLoginSubmitUp;

  /// No description provided for @authLoginToggleToUp.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tài khoản? Đăng ký'**
  String get authLoginToggleToUp;

  /// No description provided for @authLoginToggleToIn.
  ///
  /// In vi, this message translates to:
  /// **'Đã có tài khoản? Đăng nhập'**
  String get authLoginToggleToIn;

  /// No description provided for @authLoginForgot.
  ///
  /// In vi, this message translates to:
  /// **'Quên mật khẩu?'**
  String get authLoginForgot;

  /// No description provided for @authLoginResetSent.
  ///
  /// In vi, this message translates to:
  /// **'Nếu email này có tài khoản, chúng tôi đã gửi thư đặt lại mật khẩu. Hãy kiểm tra hộp thư.'**
  String get authLoginResetSent;

  /// No description provided for @authLoginErrEmail.
  ///
  /// In vi, this message translates to:
  /// **'Email chưa đúng định dạng.'**
  String get authLoginErrEmail;

  /// No description provided for @authLoginErrPasswordShort.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu cần ít nhất 6 ký tự.'**
  String get authLoginErrPasswordShort;

  /// No description provided for @authLoginErrWrong.
  ///
  /// In vi, this message translates to:
  /// **'Email hoặc mật khẩu chưa đúng.'**
  String get authLoginErrWrong;

  /// No description provided for @authLoginErrEmailInUse.
  ///
  /// In vi, this message translates to:
  /// **'Email này đã có tài khoản. Hãy đăng nhập.'**
  String get authLoginErrEmailInUse;

  /// No description provided for @authLoginErrWeak.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu quá yếu. Hãy dùng ít nhất 6 ký tự.'**
  String get authLoginErrWeak;

  /// No description provided for @authLoginErrTooMany.
  ///
  /// In vi, this message translates to:
  /// **'Thử quá nhiều lần. Hãy đợi một lúc rồi thử lại.'**
  String get authLoginErrTooMany;

  /// No description provided for @authLoginErrDisabled.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản này đã bị khóa.'**
  String get authLoginErrDisabled;

  /// No description provided for @settingsAccountViaEmail.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập bằng email'**
  String get settingsAccountViaEmail;

  /// No description provided for @syncHeadDisabled.
  ///
  /// In vi, this message translates to:
  /// **'Chưa bật đồng bộ'**
  String get syncHeadDisabled;

  /// No description provided for @syncHeadDisabledText.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú, lịch và việc của bạn đang được lưu an toàn trên máy này. Bật đồng bộ để dùng trên nhiều máy.'**
  String get syncHeadDisabledText;

  /// No description provided for @syncHeadDisabledAccountText.
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ cần đăng nhập bằng tài khoản. Hiện bạn đang dùng bản lưu trên máy này.'**
  String get syncHeadDisabledAccountText;

  /// No description provided for @syncHeadDisabledConsentText.
  ///
  /// In vi, this message translates to:
  /// **'Cần đồng ý các điều khoản trước khi đồng bộ.'**
  String get syncHeadDisabledConsentText;

  /// No description provided for @syncHeadDisabledNoServerText.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kết nối được máy chủ nên chưa đồng bộ được. Dữ liệu vẫn an toàn trên máy.'**
  String get syncHeadDisabledNoServerText;

  /// No description provided for @syncEnableBtn.
  ///
  /// In vi, this message translates to:
  /// **'Bật đồng bộ'**
  String get syncEnableBtn;

  /// No description provided for @syncChipDisabled.
  ///
  /// In vi, this message translates to:
  /// **'Chưa bật đồng bộ'**
  String get syncChipDisabled;

  /// No description provided for @syncAccountTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ lên tài khoản'**
  String get syncAccountTitle;

  /// No description provided for @syncAccountSubOn.
  ///
  /// In vi, this message translates to:
  /// **'Đang đồng bộ ghi chú, lịch và việc với tài khoản của bạn'**
  String get syncAccountSubOn;

  /// No description provided for @syncAccountSubOff.
  ///
  /// In vi, this message translates to:
  /// **'Đang tắt: dữ liệu chỉ ở trên máy này'**
  String get syncAccountSubOff;

  /// No description provided for @syncAccountNeedAccount.
  ///
  /// In vi, this message translates to:
  /// **'Cần đăng nhập bằng tài khoản email để dùng'**
  String get syncAccountNeedAccount;

  /// No description provided for @syncAccountNeedConsent.
  ///
  /// In vi, this message translates to:
  /// **'Cần đồng ý các điều khoản trước'**
  String get syncAccountNeedConsent;

  /// No description provided for @syncAccountNoServer.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kết nối được máy chủ'**
  String get syncAccountNoServer;

  /// No description provided for @syncOptInTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ lên tài khoản của bạn?'**
  String get syncOptInTitle;

  /// No description provided for @syncOptInText.
  ///
  /// In vi, this message translates to:
  /// **'Nếu bật, ghi chú, lịch và việc của bạn được lưu thêm trên máy chủ Google Cloud (Firebase, Đài Loan), gắn với tài khoản của bạn, để dùng trên nhiều máy. Ghi chú đang khóa không bao giờ rời khỏi máy này. Bạn có thể tắt bất cứ lúc nào trong Cài đặt › Đồng bộ.'**
  String get syncOptInText;

  /// No description provided for @syncOptInEnable.
  ///
  /// In vi, this message translates to:
  /// **'Bật đồng bộ'**
  String get syncOptInEnable;

  /// No description provided for @syncOptInLater.
  ///
  /// In vi, this message translates to:
  /// **'Để sau, chỉ lưu trên máy'**
  String get syncOptInLater;

  /// No description provided for @syncLocalOnly.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ ở máy này'**
  String get syncLocalOnly;

  /// No description provided for @syncLocalOnlyHint.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú đang khóa không được đồng bộ lên tài khoản.'**
  String get syncLocalOnlyHint;

  /// No description provided for @syncHeadErrorPermissionText.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa cho phép đồng bộ (cấu hình phía máy chủ chưa sẵn sàng). Thay đổi của bạn vẫn an toàn trên máy và sẽ được gửi khi máy chủ sẵn sàng.'**
  String get syncHeadErrorPermissionText;

  /// No description provided for @authDelConfirmPasswordHint.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu'**
  String get authDelConfirmPasswordHint;

  /// No description provided for @authDelConfirmVerifyBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xác minh mật khẩu'**
  String get authDelConfirmVerifyBtn;

  /// No description provided for @authDelRunning.
  ///
  /// In vi, this message translates to:
  /// **'Đang xóa dữ liệu của tài khoản trên máy chủ…'**
  String get authDelRunning;

  /// No description provided for @authDelErrCloudNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Mất kết nối giữa chừng nên mới xóa được một phần. Nối lại mạng rồi chạm Thử lại để xóa tiếp. Mở app lần sau, việc xóa cũng tự tiếp tục.'**
  String get authDelErrCloudNetwork;

  /// No description provided for @authDelErrCloudPermission.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ từ chối thao tác xóa (cấu hình phía máy chủ chưa sẵn sàng). Chưa xóa gì thêm; dữ liệu trên máy vẫn nguyên.'**
  String get authDelErrCloudPermission;

  /// No description provided for @authDelRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get authDelRetry;

  /// No description provided for @authDelDoneCloud1.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu của tài khoản đã được xóa khỏi máy chủ'**
  String get authDelDoneCloud1;

  /// No description provided for @authDelDoneCloud2.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản đăng nhập đã bị xóa; không đăng nhập lại bằng tài khoản này được'**
  String get authDelDoneCloud2;

  /// No description provided for @authDelDoneCloud3.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu đang có trên máy này được giữ nguyên'**
  String get authDelDoneCloud3;

  /// No description provided for @syncErrorDetailLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết kỹ thuật'**
  String get syncErrorDetailLabel;

  /// No description provided for @syncHeadDisabledFirebaseText.
  ///
  /// In vi, this message translates to:
  /// **'Firebase chưa khởi tạo được nên chưa có tài khoản thật và chưa đồng bộ được. Dữ liệu vẫn an toàn trên máy.'**
  String get syncHeadDisabledFirebaseText;

  /// No description provided for @dailyBannerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Một ghi chú chung cho cả không gian'**
  String get dailyBannerTitle;

  /// No description provided for @dailyBannerSub.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi ngày chỉ có một ghi chú; ai trong không gian mở cũng vào cùng bản này.'**
  String get dailyBannerSub;

  /// No description provided for @dailyGhostTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ghi chú cho {dm}'**
  String dailyGhostTitle(String dm);

  /// No description provided for @dailyGhostText.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu gõ hoặc chạm bên dưới để tạo. Cả team sẽ thấy cùng một ghi chú.'**
  String get dailyGhostText;

  /// No description provided for @dailyGhostTextSolo.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu gõ hoặc chạm bên dưới để tạo.'**
  String get dailyGhostTextSolo;

  /// No description provided for @dailyGhostViewOnly.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem nên không tạo được ghi chú mới.'**
  String get dailyGhostViewOnly;

  /// No description provided for @dailyCreate.
  ///
  /// In vi, this message translates to:
  /// **'Tạo ghi chú'**
  String get dailyCreate;

  /// No description provided for @dailyHint.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu gõ…'**
  String get dailyHint;

  /// No description provided for @dailyTemplateBtn.
  ///
  /// In vi, this message translates to:
  /// **'Chèn mẫu theo ngày'**
  String get dailyTemplateBtn;

  /// No description provided for @dailyTplGoals.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu hôm nay'**
  String get dailyTplGoals;

  /// No description provided for @dailyTplDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã làm'**
  String get dailyTplDone;

  /// No description provided for @dailyTplBlockers.
  ///
  /// In vi, this message translates to:
  /// **'Vướng mắc'**
  String get dailyTplBlockers;

  /// No description provided for @dailyTplTomorrow.
  ///
  /// In vi, this message translates to:
  /// **'Việc ngày mai'**
  String get dailyTplTomorrow;

  /// No description provided for @dailyTasksTitle.
  ///
  /// In vi, this message translates to:
  /// **'Việc từ ghi chú này'**
  String get dailyTasksTitle;

  /// No description provided for @dailyTasksNone.
  ///
  /// In vi, this message translates to:
  /// **'Ngày này chưa có công việc nào gắn với ghi chú hằng ngày.'**
  String get dailyTasksNone;

  /// No description provided for @dailyToCalendar.
  ///
  /// In vi, this message translates to:
  /// **'Xem cả ngày trên lịch'**
  String get dailyToCalendar;

  /// No description provided for @dailySwipeHint.
  ///
  /// In vi, this message translates to:
  /// **'Vuốt ngang để đổi ngày'**
  String get dailySwipeHint;

  /// No description provided for @dailySaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu'**
  String get dailySaved;

  /// No description provided for @dailySavedOffline.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu trên máy · chưa đồng bộ'**
  String get dailySavedOffline;

  /// No description provided for @dailySaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu được, thử lại sau'**
  String get dailySaveFailed;

  /// No description provided for @dailyEditorLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung ghi chú hằng ngày'**
  String get dailyEditorLabel;

  /// No description provided for @localMigTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đưa dữ liệu trên máy này vào tài khoản?'**
  String get localMigTitle;

  /// No description provided for @localMigText.
  ///
  /// In vi, this message translates to:
  /// **'Đây là dữ liệu bạn tạo khi chưa đăng nhập. Đưa vào tài khoản để dùng ở mọi thiết bị.'**
  String get localMigText;

  /// No description provided for @localMigCounts.
  ///
  /// In vi, this message translates to:
  /// **'{notes} ghi chú · {tasks} việc · {events} sự kiện'**
  String localMigCounts(int notes, int tasks, int events);

  /// No description provided for @localMigKeepNote.
  ///
  /// In vi, this message translates to:
  /// **'Dù chọn gì, dữ liệu trên máy này không bị xóa. Ghi chú đã khóa vẫn chỉ ở máy này, không đồng bộ.'**
  String get localMigKeepNote;

  /// No description provided for @localMigDo.
  ///
  /// In vi, this message translates to:
  /// **'Đưa vào tài khoản'**
  String get localMigDo;

  /// No description provided for @localMigLater.
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get localMigLater;

  /// No description provided for @localMigNever.
  ///
  /// In vi, this message translates to:
  /// **'Không đưa'**
  String get localMigNever;

  /// No description provided for @localMigRunning.
  ///
  /// In vi, this message translates to:
  /// **'Đang đưa dữ liệu vào…'**
  String get localMigRunning;

  /// No description provided for @localMigProgress.
  ///
  /// In vi, this message translates to:
  /// **'{done}/{total}'**
  String localMigProgress(int done, int total);

  /// No description provided for @localMigDoneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã đưa xong'**
  String get localMigDoneTitle;

  /// No description provided for @localMigDoneText.
  ///
  /// In vi, this message translates to:
  /// **'Đã đưa {notes} ghi chú, {tasks} việc, {events} sự kiện vào tài khoản.'**
  String localMigDoneText(int notes, int tasks, int events);

  /// No description provided for @localMigLockedNote.
  ///
  /// In vi, this message translates to:
  /// **'{n} ghi chú khóa vẫn chỉ ở máy này, không đồng bộ.'**
  String localMigLockedNote(int n);

  /// No description provided for @localMigBroken.
  ///
  /// In vi, this message translates to:
  /// **'{n} mục không đọc được nên đã bỏ qua.'**
  String localMigBroken(int n);

  /// No description provided for @localMigFailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đưa xong'**
  String get localMigFailTitle;

  /// No description provided for @localMigFailText.
  ///
  /// In vi, this message translates to:
  /// **'Phần đã đưa được vẫn giữ nguyên. Bạn có thể thử lại ngay, hoặc app sẽ hỏi tiếp lần mở sau.'**
  String get localMigFailText;

  /// No description provided for @localMigRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get localMigRetry;

  /// No description provided for @localMigClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get localMigClose;

  /// No description provided for @localDataTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu trên máy này'**
  String get localDataTitle;

  /// No description provided for @localDataLead.
  ///
  /// In vi, this message translates to:
  /// **'Những gì bạn tạo trước khi đăng nhập vẫn nằm trên máy này. Bạn có thể đưa vào tài khoản bất cứ lúc nào; không có gì bị xóa khỏi máy.'**
  String get localDataLead;

  /// No description provided for @localDataNone.
  ///
  /// In vi, this message translates to:
  /// **'Máy này không có dữ liệu chưa đăng nhập, hoặc bạn chưa đăng nhập tài khoản thật nên chưa thể đưa vào.'**
  String get localDataNone;

  /// No description provided for @localDataStateNever.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đưa vào tài khoản'**
  String get localDataStateNever;

  /// No description provided for @localDataStateDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã đưa vào tài khoản'**
  String get localDataStateDone;

  /// No description provided for @localDataStateInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang đưa dở, chưa xong'**
  String get localDataStateInProgress;

  /// No description provided for @localDataMove.
  ///
  /// In vi, this message translates to:
  /// **'Đưa vào tài khoản'**
  String get localDataMove;

  /// No description provided for @localDataResume.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục đưa'**
  String get localDataResume;

  /// No description provided for @localDataUndoInfo.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể hoàn tác trong {days, plural, other{{days} ngày}} nữa. Chỉ gỡ bản ghi do lần đưa tạo mà bạn chưa sửa.'**
  String localDataUndoInfo(int days);

  /// No description provided for @localDataUndo.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác lần đưa'**
  String get localDataUndo;

  /// No description provided for @localDataUndoAskTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gỡ những gì vừa đưa khỏi tài khoản?'**
  String get localDataUndoAskTitle;

  /// No description provided for @localDataUndoAskText.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ gỡ bản ghi do lần đưa tạo mà bạn chưa sửa. Bản gốc trên máy này không bị đụng tới và bạn có thể đưa lại sau.'**
  String get localDataUndoAskText;

  /// No description provided for @localDataUndoConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get localDataUndoConfirm;

  /// No description provided for @localDataUndoCancel.
  ///
  /// In vi, this message translates to:
  /// **'Giữ lại'**
  String get localDataUndoCancel;

  /// No description provided for @localDataUndoResult.
  ///
  /// In vi, this message translates to:
  /// **'Đã gỡ {removed, plural, other{{removed} bản ghi}} khỏi tài khoản.'**
  String localDataUndoResult(int removed);

  /// No description provided for @localDataUndoKept.
  ///
  /// In vi, this message translates to:
  /// **'Giữ lại {kept, plural, other{{kept} bản ghi}} bạn đã sửa hoặc còn đang dùng.'**
  String localDataUndoKept(int kept);

  /// No description provided for @localMigPausedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạm dừng'**
  String get localMigPausedTitle;

  /// No description provided for @localMigPausedText.
  ///
  /// In vi, this message translates to:
  /// **'Hàng đợi gửi đang đầy hoặc đã chạm hạn mức. Những gì đã đưa được giữ nguyên; bấm Tiếp tục sau ít phút hoặc ngày mai.'**
  String get localMigPausedText;

  /// No description provided for @localMigResume.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get localMigResume;

  /// No description provided for @settingsCatItemLocalDataTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu trên máy này'**
  String get settingsCatItemLocalDataTitle;

  /// No description provided for @settingsCatItemLocalDataDesc.
  ///
  /// In vi, this message translates to:
  /// **'Đưa vào tài khoản, hoàn tác trong 7 ngày'**
  String get settingsCatItemLocalDataDesc;

  /// No description provided for @authLoginOr.
  ///
  /// In vi, this message translates to:
  /// **'hoặc'**
  String get authLoginOr;

  /// No description provided for @authProviderUnavailableNotBuilt.
  ///
  /// In vi, this message translates to:
  /// **'Chưa khả dụng trong bản này'**
  String get authProviderUnavailableNotBuilt;

  /// No description provided for @authProviderUnavailableNotConfigured.
  ///
  /// In vi, this message translates to:
  /// **'Chưa cấu hình cho bản này'**
  String get authProviderUnavailableNotConfigured;

  /// No description provided for @authProviderUnavailablePlatform.
  ///
  /// In vi, this message translates to:
  /// **'Chưa hỗ trợ trên thiết bị này'**
  String get authProviderUnavailablePlatform;

  /// No description provided for @authLoginErrNotConfigured.
  ///
  /// In vi, this message translates to:
  /// **'Cách đăng nhập này chưa được cấu hình. Hãy dùng email hoặc thử lại sau.'**
  String get authLoginErrNotConfigured;

  /// No description provided for @authLoginErrAccountExists.
  ///
  /// In vi, this message translates to:
  /// **'Email này đã có tài khoản đăng ký bằng cách khác. Hãy đăng nhập bằng cách đó trước, tài khoản sẽ được liên kết tự động.'**
  String get authLoginErrAccountExists;

  /// No description provided for @wsLostNotice.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không còn ở “{name}” nên đã chuyển về không gian cá nhân'**
  String wsLostNotice(String name);

  /// No description provided for @wsLostNoticeUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không còn ở không gian vừa mở nên đã chuyển về không gian cá nhân'**
  String get wsLostNoticeUnknown;

  /// No description provided for @reminderWorkspaceGone.
  ///
  /// In vi, this message translates to:
  /// **'Lời nhắc này thuộc một không gian bạn không còn ở nên không mở được'**
  String get reminderWorkspaceGone;

  /// No description provided for @reminderWorkspaceUnreachable.
  ///
  /// In vi, this message translates to:
  /// **'Chưa mở được không gian của lời nhắc này. Kiểm tra mạng rồi thử lại.'**
  String get reminderWorkspaceUnreachable;

  /// No description provided for @authLoginErrRevoke.
  ///
  /// In vi, this message translates to:
  /// **'Không thu hồi được quyền đăng nhập Apple nên chưa xóa gì. Hãy thử lại.'**
  String get authLoginErrRevoke;

  /// No description provided for @authDelConfirmVerifyGoogle.
  ///
  /// In vi, this message translates to:
  /// **'Xác minh bằng Google'**
  String get authDelConfirmVerifyGoogle;

  /// No description provided for @authDelConfirmVerifyApple.
  ///
  /// In vi, this message translates to:
  /// **'Xác minh bằng Apple'**
  String get authDelConfirmVerifyApple;

  /// No description provided for @authDelAppleByHand.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cũng đăng nhập bằng Apple. Máy này không gỡ được quyền đó: sau khi xóa, hãy vào Cài đặt trên thiết bị Apple, mở tên bạn, chọn Đăng nhập bằng Apple rồi gỡ ứng dụng này.'**
  String get authDelAppleByHand;

  /// No description provided for @authDelAppleOtherDevice.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản này chỉ đăng nhập bằng Apple nên cần xác minh trên iPhone hoặc iPad. Hãy mở ứng dụng ở đó để xóa tài khoản.'**
  String get authDelAppleOtherDevice;

  /// No description provided for @authErrWrongAccount.
  ///
  /// In vi, this message translates to:
  /// **'Đây không phải tài khoản đang đăng nhập. Hãy chọn đúng tài khoản.'**
  String get authErrWrongAccount;

  /// No description provided for @inviteLinkHint.
  ///
  /// In vi, this message translates to:
  /// **'Hoặc gửi liên kết: bấm vào là mở thẳng lời mời trong app (chỉ xem trước, chưa tham gia)'**
  String get inviteLinkHint;

  /// No description provided for @inviteLinkCopy.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép liên kết'**
  String get inviteLinkCopy;

  /// No description provided for @inviteLinkCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép liên kết'**
  String get inviteLinkCopied;

  /// No description provided for @inviteLinkSend.
  ///
  /// In vi, this message translates to:
  /// **'Gửi liên kết'**
  String get inviteLinkSend;

  /// No description provided for @inviteLinkShareText.
  ///
  /// In vi, this message translates to:
  /// **'Lời mời vào không gian trong {app}'**
  String inviteLinkShareText(String app);

  /// No description provided for @reauthTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác minh lại để tiếp tục'**
  String get reauthTitle;

  /// No description provided for @reauthText.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác này cần bạn vừa đăng nhập. Xác minh xong, app làm tiếp ngay; bạn không bị đăng xuất.'**
  String get reauthText;

  /// No description provided for @reauthAppleOtherDevice.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản này chỉ đăng nhập bằng Apple nên cần xác minh trên iPhone hoặc iPad. Hãy làm thao tác này trên thiết bị đó.'**
  String get reauthAppleOtherDevice;

  /// No description provided for @authProfileEmailApple.
  ///
  /// In vi, this message translates to:
  /// **'Lấy từ tài khoản Apple (có thể là email ẩn do Apple tạo), không sửa ở đây.'**
  String get authProfileEmailApple;

  /// No description provided for @authProfileEmailPassword.
  ///
  /// In vi, this message translates to:
  /// **'Email bạn dùng để đăng nhập, không sửa ở đây.'**
  String get authProfileEmailPassword;

  /// No description provided for @memberUnnamed.
  ///
  /// In vi, this message translates to:
  /// **'thành viên này'**
  String get memberUnnamed;

  /// No description provided for @wsTransferTargetHead.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận quyền chủ'**
  String get wsTransferTargetHead;

  /// No description provided for @wsTransferAmbiguous.
  ///
  /// In vi, this message translates to:
  /// **'Có nhiều thành viên chưa đặt tên nên không phân biệt được. Hãy nhờ người này đặt tên trong Hồ sơ trước.'**
  String get wsTransferAmbiguous;

  /// No description provided for @authDelOwnerLoadFail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kiểm tra được không gian bạn đang làm chủ. Cần có mạng để tiếp tục.'**
  String get authDelOwnerLoadFail;

  /// No description provided for @offlineLocalOnly.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — thay đổi lưu trên máy này'**
  String get offlineLocalOnly;

  /// No description provided for @savedLocalOnly.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu trên máy này.'**
  String get savedLocalOnly;

  /// No description provided for @settingsMoreOfflineLeadLocal.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú, sự kiện và việc của bạn nằm trên máy này nên đọc và sửa được khi không có mạng.'**
  String get settingsMoreOfflineLeadLocal;

  /// No description provided for @connectivityResultNowLocal.
  ///
  /// In vi, this message translates to:
  /// **'Làm được ngay. Thay đổi lưu trên máy này.'**
  String get connectivityResultNowLocal;

  /// No description provided for @settingsSyncRuleNoneLocal.
  ///
  /// In vi, this message translates to:
  /// **'Giữ lại trên máy này.'**
  String get settingsSyncRuleNoneLocal;

  /// No description provided for @shareSendFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gửi được. Bạn vẫn sao chép được.'**
  String get shareSendFailed;

  /// No description provided for @findReplaceToggle.
  ///
  /// In vi, this message translates to:
  /// **'Thay thế'**
  String get findReplaceToggle;

  /// No description provided for @findReplaceHint.
  ///
  /// In vi, this message translates to:
  /// **'Thay bằng…'**
  String get findReplaceHint;

  /// No description provided for @findReplaceOne.
  ///
  /// In vi, this message translates to:
  /// **'Thay'**
  String get findReplaceOne;

  /// No description provided for @findReplaceAll.
  ///
  /// In vi, this message translates to:
  /// **'Thay tất cả'**
  String get findReplaceAll;

  /// No description provided for @findReplaced.
  ///
  /// In vi, this message translates to:
  /// **'Đã thay {n} chỗ'**
  String findReplaced(int n);

  /// No description provided for @findReplaceMarksHint.
  ///
  /// In vi, this message translates to:
  /// **'Khi thay thế, chữ phải khớp đúng dấu.'**
  String get findReplaceMarksHint;

  /// No description provided for @findReplaceFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thay được. Mở lại ghi chú rồi thử lại.'**
  String get findReplaceFailed;

  /// No description provided for @trashDeletedAt.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa · {when}'**
  String trashDeletedAt(String when);

  /// No description provided for @tplSaveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thành mẫu'**
  String get tplSaveTitle;

  /// No description provided for @tplSaveName.
  ///
  /// In vi, this message translates to:
  /// **'Tên mẫu'**
  String get tplSaveName;

  /// No description provided for @tplSaveDropped.
  ///
  /// In vi, this message translates to:
  /// **'Không kèm tệp đính kèm, bình luận và người được giao.'**
  String get tplSaveDropped;

  /// No description provided for @tplSaveAction.
  ///
  /// In vi, this message translates to:
  /// **'Lưu mẫu'**
  String get tplSaveAction;

  /// No description provided for @tplSavedFromNote.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu thành mẫu'**
  String get tplSavedFromNote;

  /// No description provided for @tplSavedView.
  ///
  /// In vi, this message translates to:
  /// **'Xem mẫu'**
  String get tplSavedView;

  /// No description provided for @settingsCalReminder.
  ///
  /// In vi, this message translates to:
  /// **'Lời nhắc mặc định'**
  String get settingsCalReminder;

  /// No description provided for @settingsCalReminderHint.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ áp cho sự kiện tạo mới. Vẫn sửa riêng từng sự kiện được.'**
  String get settingsCalReminderHint;

  /// No description provided for @settingsCalReminderTimed.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện có giờ'**
  String get settingsCalReminderTimed;

  /// No description provided for @settingsCalReminderAllDay.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện cả ngày (nhắc theo mốc 9:00)'**
  String get settingsCalReminderAllDay;

  /// No description provided for @settingsCalReminderSameDay.
  ///
  /// In vi, this message translates to:
  /// **'9:00 cùng ngày'**
  String get settingsCalReminderSameDay;

  /// No description provided for @wsfAskNewLinkPlain.
  ///
  /// In vi, this message translates to:
  /// **'Nhắn người mời xin liên kết mới'**
  String get wsfAskNewLinkPlain;

  /// No description provided for @wsfAskNewInvitePlain.
  ///
  /// In vi, this message translates to:
  /// **'Nhắn người mời xin lời mời mới'**
  String get wsfAskNewInvitePlain;

  /// No description provided for @wsfInviteExpiredTextPlain.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết mời này đã hết hạn. Hãy xin người mời một liên kết mới.'**
  String get wsfInviteExpiredTextPlain;

  /// No description provided for @wsfWrongAccountPlain.
  ///
  /// In vi, this message translates to:
  /// **'Lời mời này gửi tới một tài khoản khác. Hãy đăng nhập đúng tài khoản.'**
  String get wsfWrongAccountPlain;

  /// No description provided for @wsfAskShared.
  ///
  /// In vi, this message translates to:
  /// **'Đã chia sẻ lời nhắn'**
  String get wsfAskShared;

  /// No description provided for @wsfAskShareText.
  ///
  /// In vi, this message translates to:
  /// **'Lời mời bạn gửi mình không còn dùng được. Bạn gửi giúp mình một lời mời mới nhé.'**
  String get wsfAskShareText;

  /// No description provided for @edGoneTrashed.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú này đang ở thùng rác. Chữ bạn vừa gõ chưa được lưu. Khôi phục để soạn tiếp.'**
  String get edGoneTrashed;

  /// No description provided for @edGoneTrashedClean.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú này đang ở thùng rác. Khôi phục để soạn tiếp.'**
  String get edGoneTrashedClean;

  /// No description provided for @edGoneTrashedView.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú này đang ở thùng rác.'**
  String get edGoneTrashedView;

  /// No description provided for @edGonePurged.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú này đã bị xóa hẳn ở nơi khác. Giữ nội dung thành ghi chú mới để không mất.'**
  String get edGonePurged;

  /// No description provided for @edGonePurgedView.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú này đã bị xóa hẳn.'**
  String get edGonePurgedView;

  /// No description provided for @edGoneRestore.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục'**
  String get edGoneRestore;

  /// No description provided for @edGoneKeep.
  ///
  /// In vi, this message translates to:
  /// **'Giữ thành ghi chú mới'**
  String get edGoneKeep;

  /// No description provided for @edGoneClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get edGoneClose;

  /// No description provided for @edGoneFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa làm được. Chữ vẫn còn trên màn hình, hãy thử lại.'**
  String get edGoneFailed;

  /// No description provided for @syncHeadFirstDownload.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải dữ liệu lần đầu'**
  String get syncHeadFirstDownload;

  /// No description provided for @syncHeadFirstDownloadText.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú, lịch và việc đang được tải về máy này. Bạn cứ dùng app bình thường.'**
  String get syncHeadFirstDownloadText;

  /// No description provided for @notifMarkRead.
  ///
  /// In vi, this message translates to:
  /// **'Đánh dấu đã đọc'**
  String get notifMarkRead;

  /// No description provided for @prefsSaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu được cài đặt trên máy này. Lần mở ứng dụng sau có thể trở lại như cũ.'**
  String get prefsSaveFailed;

  /// No description provided for @reminderScheduleFailed.
  ///
  /// In vi, this message translates to:
  /// **'Một số lời nhắc chưa đặt được trên máy này.'**
  String get reminderScheduleFailed;

  /// No description provided for @imagePanLeft.
  ///
  /// In vi, this message translates to:
  /// **'Xem phần bên trái'**
  String get imagePanLeft;

  /// No description provided for @imagePanRight.
  ///
  /// In vi, this message translates to:
  /// **'Xem phần bên phải'**
  String get imagePanRight;

  /// No description provided for @imagePanUp.
  ///
  /// In vi, this message translates to:
  /// **'Xem phần phía trên'**
  String get imagePanUp;

  /// No description provided for @imagePanDown.
  ///
  /// In vi, this message translates to:
  /// **'Xem phần phía dưới'**
  String get imagePanDown;

  /// No description provided for @wsLostNoticeUnsent.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không còn ở “{name}” nên đã chuyển về không gian cá nhân. {n} thay đổi chưa gửi không được giữ lại.'**
  String wsLostNoticeUnsent(String name, int n);

  /// No description provided for @wsLostNoticeUnknownUnsent.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không còn ở không gian vừa mở nên đã chuyển về không gian cá nhân. {n} thay đổi chưa gửi không được giữ lại.'**
  String wsLostNoticeUnknownUnsent(int n);

  /// No description provided for @wsLostUnsentElsewhere.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không còn ở một không gian chung. {n} thay đổi chưa gửi ở đó không được giữ lại.'**
  String wsLostUnsentElsewhere(int n);

  /// No description provided for @edSizeNear.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú sắp quá mức đồng bộ được (khoảng 900 KB). Hãy tách bớt sang ghi chú khác.'**
  String get edSizeNear;

  /// No description provided for @edSizeOver.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú quá lớn nên chưa đồng bộ được. Chữ vẫn còn đủ trên máy này; cắt bớt hoặc tách ghi chú để đồng bộ lại.'**
  String get edSizeOver;

  /// No description provided for @dbFailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa mở được dữ liệu trên máy'**
  String get dbFailTitle;

  /// No description provided for @dbFailNewer.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu này do bản app mới hơn tạo ra. Hãy cập nhật app. Dữ liệu vẫn còn nguyên.'**
  String get dbFailNewer;

  /// No description provided for @dbFailCorrupt.
  ///
  /// In vi, this message translates to:
  /// **'Tệp dữ liệu bị hỏng nên chưa đọc được. App giữ nguyên tệp, không xóa. Đừng gỡ app vì gỡ là mất tệp này.'**
  String get dbFailCorrupt;

  /// No description provided for @dbFailFull.
  ///
  /// In vi, this message translates to:
  /// **'Máy không còn đủ chỗ trống. Hãy giải phóng dung lượng rồi thử lại. Dữ liệu vẫn còn nguyên.'**
  String get dbFailFull;

  /// No description provided for @dbFailOther.
  ///
  /// In vi, this message translates to:
  /// **'Có lỗi khi mở dữ liệu. App giữ nguyên tệp, không xóa. Hãy thử lại.'**
  String get dbFailOther;

  /// No description provided for @dbFailRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get dbFailRetry;

  /// No description provided for @edBlockNewer.
  ///
  /// In vi, this message translates to:
  /// **'Khối từ phiên bản app mới hơn, chỉ đọc. Cập nhật app để sửa.'**
  String get edBlockNewer;

  /// No description provided for @importProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang nhập {done}/{total}'**
  String importProgress(int done, int total);

  /// No description provided for @importStop.
  ///
  /// In vi, this message translates to:
  /// **'Dừng nhập'**
  String get importStop;

  /// No description provided for @importStopped.
  ///
  /// In vi, this message translates to:
  /// **'Đã dừng. Chưa có gì được nhập.'**
  String get importStopped;

  /// No description provided for @settingsPrefsExportReimport.
  ///
  /// In vi, this message translates to:
  /// **'Muốn nhập lại vào app, chọn định dạng có dữ liệu JSON. Bản nhập lại không gồm bình luận, tệp đính kèm, lịch sử phiên bản, ghi chú trong thùng rác và ghi chú lớn hơn 900 KB. Khi đồng bộ, máy khác không nhận ghim và thấy ngày nhập.'**
  String get settingsPrefsExportReimport;

  /// No description provided for @settingsPrefsExportTooBig.
  ///
  /// In vi, this message translates to:
  /// **'Bản này lớn hơn {mb} MB nên app chưa nhập lại được. Hãy bỏ bớt phần dữ liệu.'**
  String settingsPrefsExportTooBig(int mb);

  /// No description provided for @dbRescue.
  ///
  /// In vi, this message translates to:
  /// **'Lưu phần còn đọc được'**
  String get dbRescue;

  /// No description provided for @dbRescueBusy.
  ///
  /// In vi, this message translates to:
  /// **'Đang đọc dữ liệu…'**
  String get dbRescueBusy;

  /// No description provided for @dbRescueDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã đóng gói {notes} ghi chú, {events} sự kiện, {tasks} việc. Tệp đính kèm không có trong bản này.'**
  String dbRescueDone(int notes, int events, int tasks);

  /// No description provided for @dbRescueLost.
  ///
  /// In vi, this message translates to:
  /// **'{count} mục không đọc được.'**
  String dbRescueLost(int count);

  /// No description provided for @dbRescueLostUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Có phần không đọc được, không rõ bao nhiêu.'**
  String get dbRescueLostUnknown;

  /// No description provided for @dbRescuePartial.
  ///
  /// In vi, this message translates to:
  /// **'{count} ghi chú chỉ lấy được một phần.'**
  String dbRescuePartial(int count);

  /// No description provided for @dbRescueLocked.
  ///
  /// In vi, this message translates to:
  /// **'{count} mục của ghi chú đang khóa không được đưa vào.'**
  String dbRescueLocked(int count);

  /// No description provided for @dbRescueNothing.
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được mục nào từ tệp này.'**
  String get dbRescueNothing;

  /// No description provided for @dbRescueCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu. Bấm lại để chọn nơi lưu.'**
  String get dbRescueCancelled;

  /// No description provided for @dbRescueFail.
  ///
  /// In vi, this message translates to:
  /// **'Không tạo được tệp. Có thể máy không còn đủ chỗ trống.'**
  String get dbRescueFail;

  /// No description provided for @dbFresh.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu với dữ liệu trống'**
  String get dbFresh;

  /// No description provided for @dbFreshConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Tệp hỏng được đổi tên và giữ lại trên máy, app không xóa. App sẽ tạo tệp dữ liệu mới, trống.'**
  String get dbFreshConfirm;

  /// No description provided for @dbFreshUnsent.
  ///
  /// In vi, this message translates to:
  /// **'{count} thay đổi chưa gửi sẽ không lên máy chủ.'**
  String dbFreshUnsent(int count);

  /// No description provided for @dbFreshUnsentUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Không rõ còn bao nhiêu thay đổi chưa gửi. Chúng sẽ không lên máy chủ.'**
  String get dbFreshUnsentUnknown;

  /// No description provided for @dbFreshLocked.
  ///
  /// In vi, this message translates to:
  /// **'{count} mục của ghi chú đang khóa không có trong tệp đã lưu và sẽ không hiện lại.'**
  String dbFreshLocked(int count);

  /// No description provided for @dbFreshThenSync.
  ///
  /// In vi, this message translates to:
  /// **'Sau đó dữ liệu được tải lại từ máy chủ.'**
  String get dbFreshThenSync;

  /// No description provided for @dbFreshThenImport.
  ///
  /// In vi, this message translates to:
  /// **'Sau đó app mở màn Nhập để bạn nhập lại tệp vừa lưu.'**
  String get dbFreshThenImport;

  /// No description provided for @dbFreshYes.
  ///
  /// In vi, this message translates to:
  /// **'Tạo dữ liệu trống'**
  String get dbFreshYes;

  /// No description provided for @dbFreshNo.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get dbFreshNo;

  /// No description provided for @dbFreshFail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tạo được dữ liệu mới. Tệp cũ còn nguyên, hãy thử lại.'**
  String get dbFreshFail;

  /// No description provided for @keptHead.
  ///
  /// In vi, this message translates to:
  /// **'Bản dữ liệu hỏng đang giữ lại'**
  String get keptHead;

  /// No description provided for @keptInfo.
  ///
  /// In vi, this message translates to:
  /// **'Những bản này còn nằm trên máy cho tới khi bạn xóa. App không tự xóa.'**
  String get keptInfo;

  /// No description provided for @keptDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa bản này'**
  String get keptDelete;

  /// No description provided for @keptDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa hẳn bản này?'**
  String get keptDeleteTitle;

  /// No description provided for @keptDeleteText.
  ///
  /// In vi, this message translates to:
  /// **'Không lấy lại được. Nếu còn cần, hãy lưu phần còn đọc được trước.'**
  String get keptDeleteText;

  /// No description provided for @keptDeleteYes.
  ///
  /// In vi, this message translates to:
  /// **'Xóa hẳn'**
  String get keptDeleteYes;

  /// No description provided for @keptDeleteNo.
  ///
  /// In vi, this message translates to:
  /// **'Giữ lại'**
  String get keptDeleteNo;

  /// No description provided for @keptDeleteFail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xóa được. Bản này còn trên máy, hãy thử lại.'**
  String get keptDeleteFail;

  /// No description provided for @keptMoving.
  ///
  /// In vi, this message translates to:
  /// **'Bản này đang chuyển dở. Mở lại app để làm nốt rồi mới xóa được.'**
  String get keptMoving;

  /// No description provided for @exportLimitNotes.
  ///
  /// In vi, this message translates to:
  /// **'Có {count} ghi chú, quá mức {max} mỗi lần nhập: tệp này sẽ không nhập lại được.'**
  String exportLimitNotes(int count, int max);

  /// No description provided for @exportLimitEvents.
  ///
  /// In vi, this message translates to:
  /// **'Có {count} sự kiện, quá mức {max} mỗi lần nhập: tệp này sẽ không nhập lại được.'**
  String exportLimitEvents(int count, int max);

  /// No description provided for @exportLimitTasks.
  ///
  /// In vi, this message translates to:
  /// **'Có {count} việc, quá mức {max} mỗi lần nhập: tệp này sẽ không nhập lại được.'**
  String exportLimitTasks(int count, int max);

  /// No description provided for @exportLimitTemplates.
  ///
  /// In vi, this message translates to:
  /// **'Có {count} mẫu, quá mức {max} mỗi lần nhập: tệp này sẽ không nhập lại được.'**
  String exportLimitTemplates(int count, int max);

  /// No description provided for @exportLimitFiles.
  ///
  /// In vi, this message translates to:
  /// **'Gói có {count} tệp, quá mức {max} mỗi lần nhập: tệp này sẽ không nhập lại được.'**
  String exportLimitFiles(int count, int max);

  /// No description provided for @exportLimitHuge.
  ///
  /// In vi, this message translates to:
  /// **'{count} ghi chú lớn hơn {max} KB sẽ bị bỏ qua khi nhập lại.'**
  String exportLimitHuge(int count, int max);

  /// No description provided for @exportLimitKeep.
  ///
  /// In vi, this message translates to:
  /// **'Bạn vẫn tạo được tệp để lưu giữ.'**
  String get exportLimitKeep;

  /// No description provided for @exportLimitUnzipped.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu trong tệp nặng {count} MB khi giải nén, quá mức {max} MB: tệp này sẽ không nhập lại được.'**
  String exportLimitUnzipped(int count, int max);

  /// No description provided for @dbWriteFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu được thay đổi vào máy. Hãy thử lại.'**
  String get dbWriteFailed;

  /// No description provided for @errDiskFull.
  ///
  /// In vi, this message translates to:
  /// **'Máy không còn đủ chỗ trống. Hãy giải phóng dung lượng rồi thử lại. Dữ liệu vẫn còn nguyên.'**
  String get errDiskFull;

  /// No description provided for @syncQueueMore.
  ///
  /// In vi, this message translates to:
  /// **'Còn {count} thay đổi nữa'**
  String syncQueueMore(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
