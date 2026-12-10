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

String _lang(String code) => AppLocalizations.supportedLocales.any((s) => s.languageCode == code) ? code : 'vi';

String _two(int n) => n.toString().padLeft(2, '0');

/// Giờ 24 giờ "09:05" theo ngôn ngữ [lang] ("vi", "en", "ja"); ngôn ngữ lạ dùng vi.
String formatClock(String lang, int hour, int minute) {
  try {
    return DateFormat('HH:mm', _lang(lang)).format(DateTime(2000, 1, 1, hour, minute));
  } on Exception {
    return '${_two(hour)}:${_two(minute)}'; // dữ liệu ngày chưa nạp: dạng trung tính, không sập
  }
}

/// Ngày/tháng gọn đúng thứ tự của ngôn ngữ: vi "5/12", en "12/5", ja "12/5".
String formatMonthDay(String lang, DateTime d) {
  try {
    return DateFormat.Md(_lang(lang)).format(d);
  } on Exception {
    return '${d.month}/${d.day}';
  }
}

/// Ngày đầy đủ dạng số theo ngôn ngữ: vi "5/12/2026", en "12/5/2026", ja "2026/12/5".
String formatNumericDate(String lang, DateTime d) {
  try {
    return DateFormat.yMd(_lang(lang)).format(d);
  } on Exception {
    return '${d.year}-${_two(d.month)}-${_two(d.day)}';
  }
}

/// Số thập phân tối đa [digits] chữ số lẻ, bỏ số 0 thừa; dấu thập phân và nghìn theo ngôn ngữ ("4,5" ở vi, "4.5" ở en/ja).
String formatDecimal(String lang, num v, {int digits = 1, bool fixed = false, bool grouping = true}) {
  try {
    return NumberFormat('${grouping ? '#,##0' : '0'}.${(fixed ? '0' : '#') * digits}', _lang(lang)).format(v);
  } on Exception {
    return v.toStringAsFixed(digits);
  }
}

/// Dung lượng ngắn, một chữ số thập phân: "512 B", "1,5 KB", "3,0 MB", "2,1 GB" (dấu thập phân theo ngôn ngữ).
String formatByteSize(String lang, int bytes) {
  const kb = 1024, mb = 1024 * 1024, gb = 1024 * 1024 * 1024;
  if (bytes < kb) return '$bytes B';
  if (bytes < mb) return '${formatDecimal(lang, bytes / kb, fixed: true, grouping: false)} KB';
  if (bytes < gb) return '${formatDecimal(lang, bytes / mb, fixed: true, grouping: false)} MB';
  return '${formatDecimal(lang, bytes / gb, fixed: true, grouping: false)} GB';
}
