import 'dart:ui' show Locale;

import '../../l10n/app_localizations.dart';

/// Độ dài tối đa của địa điểm (ký tự).
const maxEventLocation = 200;

/// Kiểm địa điểm sau khi cắt khoảng trắng đầu/cuối: rỗng hợp lệ, tối đa [maxEventLocation] ký tự (đếm theo ký tự). null = hợp lệ.
String? validateEventLocation(String raw) => raw.trim().runes.length > maxEventLocation ? lookupAppLocalizations(const Locale('vi')).errEventLocationTooLong(maxEventLocation) : null;

/// Các mã trong [attendees] KHÔNG phải thành viên ([memberIds]); giữ thứ tự, không lặp.
List<String> invalidAttendees(List<String> attendees, Set<String> memberIds) {
  final seen = <String>{};
  return [
    for (final a in attendees)
      if (!memberIds.contains(a) && seen.add(a)) a,
  ];
}

/// Bỏ mã rỗng/khoảng trắng và mã trùng, giữ thứ tự xuất hiện đầu tiên.
List<String> normalizeAttendees(List<String> attendees) {
  final seen = <String>{};
  return [
    for (final a in attendees)
      if (a.trim().isNotEmpty && seen.add(a)) a,
  ];
}
