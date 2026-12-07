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
  /// **'© 2026 Team Calendar Notes'**
  String get aboutCopyright;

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

  /// No description provided for @languageScope.
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng ngay cho Giới thiệu, Trợ giúp, Ngôn ngữ và lịch; các màn khác sẽ được dịch dần ở các bước sau.'**
  String get languageScope;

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

  /// No description provided for @noteActLockedHint.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có quyền xem nên Di chuyển, Gắn thẻ, Nhân đôi và Xóa bị khóa. Ghim vẫn dùng được.'**
  String get noteActLockedHint;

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

  /// No description provided for @noteActSemanticsLocked.
  ///
  /// In vi, this message translates to:
  /// **'{label} (bị khóa vì chỉ có quyền xem)'**
  String noteActSemanticsLocked(String label);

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

  /// No description provided for @notesCreate.
  ///
  /// In vi, this message translates to:
  /// **'Tạo ghi chú'**
  String get notesCreate;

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
  /// **'Vai trò hiện tại của bạn ở Studio Hoa Mai chưa cho tạo ghi chú. Nhờ Quản trị viên nâng quyền, hoặc chuyển sang không gian làm việc khác.'**
  String get newNoteViewOnlyText;

  /// No description provided for @notesSwitchWorkspace.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển không gian làm việc'**
  String get notesSwitchWorkspace;

  /// No description provided for @notesSwitchSoon.
  ///
  /// In vi, this message translates to:
  /// **'Màn chuyển không gian sẽ có ở bước sau'**
  String get notesSwitchSoon;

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

  /// No description provided for @notesSoon.
  ///
  /// In vi, this message translates to:
  /// **'Màn này sẽ có ở bước sau'**
  String get notesSoon;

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
