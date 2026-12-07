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
