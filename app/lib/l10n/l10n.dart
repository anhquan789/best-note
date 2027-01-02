import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

/// Chuỗi theo ngôn ngữ hiện tại. Không có delegate (widget ngoài app, test) hoặc ngôn ngữ lạ thì rơi về TIẾNG VIỆT, không sập.
extension L10nX on BuildContext {
  AppLocalizations get l10n => Localizations.of<AppLocalizations>(this, AppLocalizations) ?? lookupAppLocalizations(const Locale('vi'));
}

/// Bản tiếng Việt cho nơi không có BuildContext (lớp dữ liệu, thông báo hệ thống) khi chưa biết ngôn ngữ đang chọn.
AppLocalizations viLocalizations() => lookupAppLocalizations(const Locale('vi'));
