import 'package:best_note/l10n/l10n.dart' show viLocalizations;
import 'package:best_note/features/settings/release_notes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('chỉ có bản 0.1.0 (không còn lịch sử phát hành bịa như 1.0.0, 0.9.0)', () {
    expect([for (final r in releaseNotes) r.version], ['0.1.0']);
  });

  test('ngày phát hành là ngày thật của PR release v0.1.0 (03/12/2026), không phải ngày bịa', () {
    expect(releaseNotes.first.date, DateTime(2026, 12, 3));
  });

  test('không khoe chức năng chưa chạy ở bản release (sinh trắc học, đồng bộ lên máy chủ, mời bằng liên kết)', () {
    const chuaCo = ['sinh trắc', 'Face ID', 'vân tay', 'máy chủ', 'đồng bộ', 'liên kết mời', 'Wi-Fi'];
    for (final r in releaseNotes) {
      for (final item in r.items(viLocalizations())) {
        for (final tu in chuaCo) {
          expect(item.contains(tu), isFalse, reason: '"$tu" trong "$item"');
        }
      }
    }
  });
}
