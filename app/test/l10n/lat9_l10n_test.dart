import 'dart:ui' show Locale;

import 'package:best_note/data/calendar/event_fields.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/error_l10n.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q61 lát 9: lỗi độ dài địa điểm, trang "không tìm thấy" và tiêu đề dự phòng của thay đổi bị từ chối theo ngôn ngữ.
void main() {
  final vi = lookupAppLocalizations(const Locale('vi')), en = lookupAppLocalizations(const Locale('en')), ja = lookupAppLocalizations(const Locale('ja'));

  test('địa điểm quá dài: vi giữ nguyên, en/ja dịch', () {
    final m = validateEventLocation('a' * (maxEventLocation + 1))!;
    expect(m, 'Địa điểm tối đa $maxEventLocation ký tự.');
    expect(vi.errMsg(m), m);
    expect(en.errMsg(m), en.errEventLocationTooLong(maxEventLocation));
    expect(ja.errMsg(m), ja.errEventLocationTooLong(maxEventLocation));
    expect(en.errMsg(m), isNot(m));
    expect(validateEventLocation('Phòng 3'), isNull);
  });

  test('trang không tìm thấy và tiêu đề dự phòng có chữ ở cả ba ngôn ngữ', () {
    expect(vi.routeNotFound('/x'), 'Không tìm thấy: /x');
    expect(en.routeNotFound('/x'), isNot(vi.routeNotFound('/x')));
    expect(ja.routeNotFound('/x'), contains('/x'));
    expect([vi.syncRejFallbackTitle, en.syncRejFallbackTitle, ja.syncRejFallbackTitle].toSet().length, 3);
  });
}
