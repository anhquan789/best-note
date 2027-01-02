import 'package:best_note/data/presence/presence.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mọi chỗ khác dựng `PresenceEntry` bằng `const` nên constructor chạy lúc biên dịch; test này dựng lúc chạy để cổng độ phủ thấy dòng đó.
void main() {
  test('PresenceEntry giữ mã thành viên và trạng thái khi dựng lúc chạy', () {
    final id = ['u2'].first;
    final e = PresenceEntry(id, PresenceActivity.typing);
    expect(e.memberId, 'u2');
    expect(e.activity, PresenceActivity.typing);
  });
}
