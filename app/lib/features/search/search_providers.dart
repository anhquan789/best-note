import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Từ khóa tìm gần đây, mới nhất đứng đầu, tối đa 5.
/// TODO(M2): lưu bền vào máy (shared_preferences/Drift); hiện chỉ giữ trong phiên.
class RecentSearchesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => const ['hop nhom', '会議', 'ke hoach'];

  void add(String q) {
    final s = q.trim();
    if (s.isEmpty) return;
    state = [s, ...state.where((x) => x != s)].take(5).toList();
  }

  void clear() => state = const [];
}

final recentSearchesProvider = NotifierProvider<RecentSearchesNotifier, List<String>>(RecentSearchesNotifier.new);
