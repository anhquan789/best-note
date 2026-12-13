import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/router/guards.dart';
import '../../core/state/prefs.dart';

const _recentKey = 'pref.recentSearches';
const _recentMax = 10;

/// Câu tìm được phép nhớ trong lịch sử: 2 đến 60 ký tự, không giống thư điện tử, liên kết hay dãy từ 6 chữ số liền nhau (mã, số điện thoại, thẻ).
/// Lịch sử chỉ nằm trên máy, nhưng vẫn không nhớ những câu có thể là bí mật hay dữ liệu cá nhân.
bool isSafeRecentQuery(String q) {
  final s = q.trim();
  if (s.length < 2 || s.length > 60) return false;
  if (s.contains('@') || s.contains('://')) return false;
  if (RegExp(r'\d{6,}').hasMatch(s.replaceAll(RegExp(r'[\s.\-]'), ''))) return false;
  return true;
}

/// Từ khóa tìm gần đây, mới nhất đứng đầu, tối đa 10, chỉ các câu "an toàn" ([isSafeRecentQuery]). Lưu cục bộ bằng shared_preferences
/// (không gửi đi đâu) và bị xóa khi đăng xuất. Không có kho tùy chọn (như trong test) thì chỉ giữ trong bộ nhớ.
class RecentSearchesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() {
    // Chỉ xóa khi chuyển từ đã đăng nhập sang đăng xuất (không xóa lúc khởi động khi phiên chưa kịp khôi phục).
    ref.listen(sessionProvider.select((s) => s.signedIn), (prev, next) {
      if (prev == true && !next) clear();
    });
    final raw = ref.read(sharedPreferencesProvider)?.getStringList(_recentKey) ?? const <String>[];
    final out = <String>[];
    for (final s in raw) {
      final t = s.trim();
      if (isSafeRecentQuery(t) && !out.contains(t)) out.add(t);
    }
    return out.take(_recentMax).toList();
  }

  void add(String q) {
    final s = q.trim();
    if (!isSafeRecentQuery(s)) return;
    _set([s, ...state.where((x) => x != s)].take(_recentMax).toList());
  }

  void remove(String q) => _set([...state.where((x) => x != q)]);

  void clear() => _set(const []);

  void _set(List<String> v) {
    state = v;
    final SharedPreferences? p = ref.read(sharedPreferencesProvider);
    try {
      if (v.isEmpty) {
        p?.remove(_recentKey);
      } else {
        p?.setStringList(_recentKey, v);
      }
    } catch (_) {
      // Không lưu được thì vẫn dùng trong phiên này.
    }
  }
}

final recentSearchesProvider = NotifierProvider<RecentSearchesNotifier, List<String>>(RecentSearchesNotifier.new);
