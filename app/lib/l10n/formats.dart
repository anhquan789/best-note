import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'app_localizations.dart';

/// Nạp dữ liệu định dạng ngày cho mọi ngôn ngữ hỗ trợ (gọi một lần lúc khởi động; test gọi trong setUpAll).
Future<void> initFormats() async {
  for (final l in AppLocalizations.supportedLocales) {
    await initializeDateFormatting(l.languageCode);
  }
}

String _code(Locale l) => AppLocalizations.supportedLocales.any((s) => s.languageCode == l.languageCode) ? l.languageCode : 'vi';

/// Ngày đầy đủ theo ngôn ngữ: 7 tháng 12, 2026 · December 7, 2026 · 2026年12月7日.
String formatDate(Locale l, DateTime d) {
  try {
    return DateFormat.yMMMMd(_code(l)).format(d);
  } on Exception {
    return DateFormat('yyyy-MM-dd').format(d); // dữ liệu ngày chưa nạp (ví dụ widget ngoài app): dùng dạng trung tính, không sập
  }
}

/// Số theo ngôn ngữ (dấu nghìn và thập phân đúng thói quen).
String formatNumber(Locale l, num n) => NumberFormat.decimalPattern(_code(l)).format(n);
