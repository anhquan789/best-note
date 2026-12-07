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

  /// No description provided for @calSearchSoon.
  ///
  /// In vi, this message translates to:
  /// **'Tìm sự kiện sẽ có ở bước sau'**
  String get calSearchSoon;

  /// No description provided for @calMoreSoon.
  ///
  /// In vi, this message translates to:
  /// **'Màn này sẽ có ở bước sau'**
  String get calMoreSoon;

  /// No description provided for @calOfflineDetailsSoon.
  ///
  /// In vi, this message translates to:
  /// **'Màn xem khi ngoại tuyến sẽ có ở bước sau'**
  String get calOfflineDetailsSoon;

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

  /// No description provided for @calQuickDetailSoon.
  ///
  /// In vi, this message translates to:
  /// **'Màn chi tiết sự kiện (lặp, mời, địa điểm…) sẽ có ở bước sau'**
  String get calQuickDetailSoon;

  /// No description provided for @calQuickTimeSoon.
  ///
  /// In vi, this message translates to:
  /// **'Chọn giờ và múi giờ chi tiết sẽ có ở bước sau'**
  String get calQuickTimeSoon;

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

  /// No description provided for @calShareSoon.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ sự kiện sẽ có ở bước sau'**
  String get calShareSoon;

  /// No description provided for @calMore.
  ///
  /// In vi, this message translates to:
  /// **'Thêm'**
  String get calMore;

  /// No description provided for @calDuplicateSoon.
  ///
  /// In vi, this message translates to:
  /// **'Nhân bản sự kiện sẽ có ở bước sau'**
  String get calDuplicateSoon;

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

  /// No description provided for @calNoteSoon.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú sự kiện sẽ có ở bước sau'**
  String get calNoteSoon;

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

  /// No description provided for @calOngoing.
  ///
  /// In vi, this message translates to:
  /// **'Đang diễn ra'**
  String get calOngoing;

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

  /// No description provided for @calDeletedNoUndo.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa'**
  String get calDeletedNoUndo;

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
  /// **'Địa điểm chỉ là chữ (chưa có bản đồ). Liên kết web sẽ hỏi xác nhận trước khi mở.'**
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

  /// No description provided for @dayDailySoon.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú hằng ngày sẽ có ở bước sau'**
  String get dayDailySoon;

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

  /// No description provided for @dayRemoveTime.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ giờ (chỉ giữ ngày hạn)'**
  String get dayRemoveTime;

  /// No description provided for @dayOfflineBanner.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến — hiện dữ liệu đã tải; thay đổi sẽ đồng bộ sau'**
  String get dayOfflineBanner;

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

  /// No description provided for @meetingQuickLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhanh cho {title}'**
  String meetingQuickLabel(String title);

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

  /// No description provided for @calWidget.
  ///
  /// In vi, this message translates to:
  /// **'Widget lịch'**
  String get calWidget;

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

  /// No description provided for @taskDoneDocTitle.
  ///
  /// In vi, this message translates to:
  /// **'Họp kế hoạch quý 4'**
  String get taskDoneDocTitle;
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
