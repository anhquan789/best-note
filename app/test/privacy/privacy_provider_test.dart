import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/privacy/privacy_state.dart';
import 'package:best_note/data/providers/privacy_providers.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

DateTime t = DateTime.utc(2026, 12, 3, 9);

Future<ProviderContainer> make([Map<String, Object> saved = const {}]) async {
  SharedPreferences.setMockInitialValues(saved);
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [
    sharedPreferencesProvider.overrideWithValue(prefs),
    clockProvider.overrideWithValue(() => t),
    privacyPolicyVersionProvider.overrideWithValue(3),
  ]);
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('chưa chọn: version null, cần hỏi, không gửi gì', () async {
    final c = await make();
    final s = c.read(privacyProvider);
    expect(s.version, isNull);
    expect(s.shareUsage, isFalse);
    expect(needsChoice(s, currentVersion: 3), isTrue);
  });

  test('choose ghi phiên bản chính sách hiện hành và thêm một mục lịch sử theo đồng hồ', () async {
    final c = await make();
    c.read(privacyProvider.notifier).choose(shareUsage: true, crashReports: false);
    final s = c.read(privacyProvider);
    expect([s.version, s.shareUsage, s.crashReports], [3, true, false]);
    expect(s.history, hasLength(1));
    expect(s.history.single.at, t);
    expect(needsChoice(s, currentVersion: 3), isFalse);
  });

  test('báo lỗi chỉ có thể bật khi đã chia sẻ dữ liệu (tắt chia sẻ thì tắt luôn báo lỗi)', () async {
    final c = await make();
    final n = c.read(privacyProvider.notifier);
    n.choose(shareUsage: false, crashReports: true);
    expect(c.read(privacyProvider).crashReports, isFalse);
    n.choose(shareUsage: true, crashReports: true);
    expect(c.read(privacyProvider).crashReports, isTrue);
    n.choose(shareUsage: false, crashReports: true);
    expect([c.read(privacyProvider).shareUsage, c.read(privacyProvider).crashReports], [false, false]);
    expect(c.read(privacyProvider).history, hasLength(3));
  });

  test('lưu bền: container mới đọc lại đúng lựa chọn và lịch sử', () async {
    final c = await make();
    c.read(privacyProvider.notifier).choose(shareUsage: true, crashReports: true);
    await Future<void>.delayed(Duration.zero);
    final prefs = await SharedPreferences.getInstance();
    final c2 = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs), clockProvider.overrideWithValue(() => t), privacyPolicyVersionProvider.overrideWithValue(3)]);
    addTearDown(c2.dispose);
    final s = c2.read(privacyProvider);
    expect([s.version, s.shareUsage, s.crashReports, s.history.length], [3, true, true, 1]);
  });

  test('dữ liệu lưu hỏng: về trạng thái an toàn (chưa chọn), không ném lỗi', () async {
    final c = await make({'pref.privacy': '{không phải json'});
    expect(c.read(privacyProvider).version, isNull);
  });

  test('chính sách lên phiên bản mới hơn lựa chọn đã lưu thì cần hỏi lại', () async {
    final c = await make();
    c.read(privacyProvider.notifier).choose(shareUsage: true, crashReports: false);
    expect(needsChoice(c.read(privacyProvider), currentVersion: 4), isTrue);
  });
}
