import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/features/search/search_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SignedIn extends SessionNotifier {
  @override
  SessionState build() => const SessionState(signedIn: true, consented: true, workspaceChosen: true);
}

Future<ProviderContainer> make({Map<String, Object> prefs = const {}, bool withPrefs = true}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [
    if (withPrefs) sharedPreferencesProvider.overrideWithValue(sp),
    sessionProvider.overrideWith(_SignedIn.new),
  ]);
  addTearDown(c.dispose);
  return c;
}

/// Q119: lịch sử tìm gần đây lưu cục bộ, chỉ các câu an toàn, tối đa 10, xóa từng mục hoặc xóa hết, xóa khi đăng xuất.
void main() {
  group('isSafeRecentQuery', () {
    test('câu thường được nhận', () {
      for (final q in ['hop nhom', 'họp nhóm', '議事録', 'ke hoach 15/12', 'Q4']) {
        expect(isSafeRecentQuery(q), isTrue, reason: q);
      }
    });
    test('câu có thể là bí mật hoặc dữ liệu cá nhân thì không nhớ', () {
      for (final q in ['a', '', '   ', 'linh@example.com', 'https://teamnotes.example/n/abc', 'mã 123456', '0912345678', 'x' * 61]) {
        expect(isSafeRecentQuery(q), isFalse, reason: q);
      }
    });
  });

  group('RecentSearchesNotifier', () {
    test('thêm: bỏ khoảng trắng thừa, đưa lên đầu, không trùng, tối đa 10', () async {
      final c = await make();
      final n = c.read(recentSearchesProvider.notifier);
      for (var i = 0; i < 12; i++) {
        n.add('từ khóa $i');
      }
      expect(c.read(recentSearchesProvider), hasLength(10));
      expect(c.read(recentSearchesProvider).first, 'từ khóa 11');
      n.add('  từ khóa 5 ');
      expect(c.read(recentSearchesProvider).first, 'từ khóa 5');
      expect(c.read(recentSearchesProvider).where((e) => e == 'từ khóa 5'), hasLength(1));
    });

    test('câu không an toàn bị bỏ qua', () async {
      final c = await make();
      c.read(recentSearchesProvider.notifier).add('linh@example.com');
      c.read(recentSearchesProvider.notifier).add('họp');
      expect(c.read(recentSearchesProvider), ['họp']);
    });

    test('xóa từng mục và xóa hết', () async {
      final c = await make();
      final n = c.read(recentSearchesProvider.notifier);
      n.add('một');
      n.add('hai');
      n.add('ba');
      n.remove('hai');
      expect(c.read(recentSearchesProvider), ['ba', 'một']);
      n.clear();
      expect(c.read(recentSearchesProvider), isEmpty);
    });

    test('lưu cục bộ: lần mở sau đọc lại đúng thứ tự; xóa cũng được lưu', () async {
      final c = await make();
      c.read(recentSearchesProvider.notifier)
        ..add('một')
        ..add('hai');
      final saved = (await SharedPreferences.getInstance()).getStringList('pref.recentSearches');
      expect(saved, ['hai', 'một']);
      final c2 = await make(prefs: {'pref.recentSearches': saved!});
      expect(c2.read(recentSearchesProvider), ['hai', 'một']);
      c2.read(recentSearchesProvider.notifier).remove('hai');
      expect((await SharedPreferences.getInstance()).getStringList('pref.recentSearches'), ['một']);
    });

    test('dữ liệu lưu hỏng hoặc không an toàn thì bỏ qua khi đọc', () async {
      final c = await make(prefs: {'pref.recentSearches': ['họp', 'linh@example.com', '', 'họp', 'x' * 100]});
      expect(c.read(recentSearchesProvider), ['họp']);
    });

    test('đăng xuất xóa lịch sử (cả bản đã lưu)', () async {
      final c = await make();
      c.read(recentSearchesProvider.notifier).add('họp');
      expect(c.read(recentSearchesProvider), ['họp']);
      c.read(sessionProvider.notifier).signOut();
      expect(c.read(recentSearchesProvider), isEmpty);
      expect((await SharedPreferences.getInstance()).getStringList('pref.recentSearches') ?? const [], isEmpty);
    });

    test('không có kho tùy chọn (như trong test): chỉ giữ trong bộ nhớ', () async {
      final c = await make(withPrefs: false);
      c.read(recentSearchesProvider.notifier).add('họp');
      expect(c.read(recentSearchesProvider), ['họp']);
    });
  });
}
