import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/router/guards.dart';

/// Từ khóa tìm gần đây, mới nhất đứng đầu, tối đa 5. Là dữ liệu cá nhân nên mặc định rỗng và
/// bị xóa khi đăng xuất (build chạy lại khi trạng thái đăng nhập đổi).
/// TODO(M2): lưu bền theo tài khoản (shared_preferences/Drift) và xóa theo tài khoản.
class RecentSearchesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() {
    ref.watch(sessionProvider.select((s) => s.signedIn));
    return const [];
  }

  void add(String q) {
    final s = q.trim();
    if (s.isEmpty) return;
    state = [s, ...state.where((x) => x != s)].take(5).toList();
  }

  void clear() => state = const [];
}

final recentSearchesProvider = NotifierProvider<RecentSearchesNotifier, List<String>>(RecentSearchesNotifier.new);
