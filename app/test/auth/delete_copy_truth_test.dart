import 'dart:ui';

import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q339: lời trên màn "Trước khi xóa" và màn xong phải khớp với mã: xóa tài khoản KHÔNG đụng dữ liệu trên máy
/// (`AccountDeleter`), chỉ Apple được thu hồi quyền, và không có đẩy thông báo/lịch Google bị ngắt ở luồng này.
void main() {
  const erase = r'dữ liệu trên máy bị xóa|data on the device is erased|erased from|端末内のデータが消去|端末から削除|removed from this device|đã bị xóa khỏi thiết bị';
  for (final lang in ['vi', 'en', 'ja']) {
    final l = lookupAppLocalizations(Locale(lang));
    test('$lang: màn thông tin không nói dữ liệu trên máy bị xóa (mâu thuẫn với màn xong)', () {
      expect(l.authDelInfo5Text, isNot(matches(RegExp(erase, caseSensitive: false))));
      expect(l.authDelInfo5Title, isNot(matches(RegExp('thông báo|notification|通知'))));
    });
    test('$lang: bản thử (không có đám mây) không tuyên bố đã xóa dữ liệu máy hay thu hồi Google', () {
      expect(l.authDelDone1, isNot(matches(RegExp(erase, caseSensitive: false))));
      expect(l.authDelDone2, isNot(matches(RegExp('Google'))));
    });
    test('$lang: ghi chú nội bộ "chờ duyệt" không lọt vào chữ người dùng đọc', () {
      for (final text in [l.authDelInfo4Text, l.authDelInfo5Text, l.authDelDone1, l.authDelDone2]) {
        expect(text, isNot(matches(RegExp('chờ duyệt|awaiting review|レビュー待ち', caseSensitive: false))));
      }
    });
    test('$lang: không hứa thu hồi Google hay ngắt Lịch Google khi chỉ Apple được thu hồi', () {
      expect(l.authDelInfo4Text, isNot(matches(RegExp('Lịch Google|Google Calendar|Googleカレンダー'))));
      expect(l.authDelInfo4Text, isNot(matches(RegExp('Google/Apple|Google・Apple|Google/Apple'))));
    });
  }
}
